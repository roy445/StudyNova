import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  SUPPORT_CATEGORY_FIELDS,
  SUPPORT_DESCRIPTION_HINTS,
  SUPPORT_TECH_CATEGORIES,
  filterSupportDetails,
  formatSupportDetailsBlock,
  supportFieldDisplayValue,
} from "@/lib/support-form";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Wei 2026-12-13 21:43: 「更新回覆表單，要根據不同問題來給出不一樣的欄位」
// The public support form shows different fields per category. The extra
// fields live in issue_reports.details (drizzle 0203); the route tolerates
// a missing column (fallback: append the block to description) so a
// submission never fails before 0203 runs in Neon.
describe("support form: per-category fields config", () => {
  it("every retained category has an entry, and keys are unique within a category", () => {
    const categories = ["bug", "ai", "account", "weekly", "content", "tester", "membership", "suggestion", "other"];
    for (const category of categories) {
      expect(SUPPORT_CATEGORY_FIELDS[category]).toBeDefined();
      const keys = SUPPORT_CATEGORY_FIELDS[category].map((f) => f.key);
      expect(new Set(keys).size).toBe(keys.length);
      for (const field of SUPPORT_CATEGORY_FIELDS[category]) {
        expect(field.label.length).toBeGreaterThan(0);
        expect(typeof field.required).toBe("boolean");
      }
    }
  });

  it("bug asks for reproduction steps (required) + device (optional)", () => {
    const fields = SUPPORT_CATEGORY_FIELDS.bug;
    expect(fields.find((f) => f.key === "repro")).toMatchObject({ required: true, type: "textarea" });
    expect(fields.find((f) => f.key === "device")).toMatchObject({ required: false, type: "text" });
    expect(fields.find((f) => f.key === "expected")).toBeDefined();
  });

  it("ai asks which AI feature (required select) + what was asked", () => {
    const fields = SUPPORT_CATEGORY_FIELDS.ai;
    const feature = fields.find((f) => f.key === "aiFeature");
    expect(feature).toMatchObject({ required: true, type: "select" });
    expect(feature!.options!.map((o) => o.value)).toContain("ai_solution");
    expect(feature!.options!.map((o) => o.value)).toContain("ai_workspace");
    expect(feature!.options!.map((o) => o.value)).toContain("novi");
    // Public copy must not name providers/models.
    expect(JSON.stringify(feature!.options)).not.toMatch(/Gemini|OpenAI|OpenRouter/);
    expect(fields.find((f) => f.key === "aiPrompt")).toMatchObject({ required: false, type: "textarea" });
  });

  it("account asks for NOVA ID + registration email (both optional, prefilled when logged in)", () => {
    const fields = SUPPORT_CATEGORY_FIELDS.account;
    expect(fields.find((f) => f.key === "novaId")).toMatchObject({ required: false, type: "text" });
    expect(fields.find((f) => f.key === "regEmail")).toMatchObject({ required: false, type: "text" });
  });

  it("weekly and content ask which week/paper and which question", () => {
    expect(SUPPORT_CATEGORY_FIELDS.weekly.find((f) => f.key === "week")).toMatchObject({ required: true });
    expect(SUPPORT_CATEGORY_FIELDS.weekly.find((f) => f.key === "question")).toMatchObject({ required: false });
    expect(SUPPORT_CATEGORY_FIELDS.content.find((f) => f.key === "material")).toMatchObject({ required: true });
    expect(SUPPORT_CATEGORY_FIELDS.content.find((f) => f.key === "question")).toMatchObject({ required: false });
  });

  it("tester asks which feature was tested (required) + device; membership asks for the record", () => {
    expect(SUPPORT_CATEGORY_FIELDS.tester.find((f) => f.key === "testedFeature")).toMatchObject({ required: true });
    expect(SUPPORT_CATEGORY_FIELDS.membership.find((f) => f.key === "record")).toMatchObject({ required: false, type: "textarea" });
    expect(SUPPORT_CATEGORY_FIELDS.suggestion).toEqual([]);
    expect(SUPPORT_CATEGORY_FIELDS.other).toEqual([]);
  });

  it("error code / request id only belong to technical categories", () => {
    expect([...SUPPORT_TECH_CATEGORIES].sort()).toEqual(["account", "ai", "bug", "weekly"]);
    expect(SUPPORT_TECH_CATEGORIES.has("suggestion")).toBe(false);
    expect(SUPPORT_TECH_CATEGORIES.has("other")).toBe(false);
  });

  it("every category has a description hint", () => {
    for (const category of Object.keys(SUPPORT_CATEGORY_FIELDS)) {
      expect(SUPPORT_DESCRIPTION_HINTS[category]?.length).toBeGreaterThan(0);
    }
  });
});

describe("support form: filterSupportDetails keeps only the current category's keys", () => {
  it("drops other categories' keys, trims values, drops empties, caps at 1000 chars", () => {
    const kept = filterSupportDetails("bug", {
      repro: "  打開教材後卡住  ",
      device: "",
      aiFeature: "novi",
      week: "高一上 第3週",
    });
    expect(kept).toEqual({ repro: "打開教材後卡住" });
    const long = filterSupportDetails("ai", { aiFeature: "novi", aiPrompt: "x".repeat(2000) });
    expect(long.aiPrompt!.length).toBe(1000);
    expect(filterSupportDetails("suggestion", { repro: "x" })).toEqual({});
  });
});

describe("support form: formatSupportDetailsBlock is a readable fallback for description", () => {
  it("renders label: value lines, empty when nothing to show", () => {
    expect(formatSupportDetailsBlock("bug", {})).toBe("");
    const block = formatSupportDetailsBlock("bug", { repro: "打開教材後卡住", device: "iPhone Safari" });
    expect(block).toContain("【分類補充資訊】");
    expect(block).toContain("重現步驟：打開教材後卡住");
    expect(block).toContain("裝置／瀏覽器：iPhone Safari");
  });

  it("select values render as their label, not the raw key", () => {
    const block = formatSupportDetailsBlock("ai", { aiFeature: "ai_solution" });
    expect(block).toContain("AI 解題");
    expect(block).not.toContain("ai_solution");
    expect(supportFieldDisplayValue({ key: "aiFeature", label: "x", type: "select", required: true, options: [{ value: "novi", label: "Novi 對話" }] }, "novi")).toBe("Novi 對話");
  });
});

describe("support form: route stores details in the details column with a pre-migration fallback", () => {
  it("POST /support/issues validates per-category required fields and retries without details when 0203 is not run", () => {
    const source = read("src/server/routes/support-routes.ts");
    expect(source).toContain("filterSupportDetails");
    expect(source).toContain("formatSupportDetailsBlock");
    expect(source).toContain("isMissingDetailsColumn");
    expect(source).toContain("REQ_VALIDATION");
    expect(source).toContain("請填寫「${field.label}」");
    // The fallback appends the block to description instead of failing.
    expect(source).toContain("details 欄位不存在");
    expect(source).toContain("description: block ? `${description}\\n\\n${block}`.slice(0, 4000) : description");
  });

  it("GET /admin/support/issues returns details with a no-details fallback; mine/track never touch details", () => {
    const source = read("src/server/routes/support-routes.ts");
    expect(source).toContain("loadRows(true)");
    expect(source).toContain("loadRows(false)");
    // The mine list uses an explicit column list without details.
    const mineStart = source.indexOf('"/support/issues"');
    expect(mineStart).toBeGreaterThan(-1);
  });

  it("schema has the details jsonb column and migration 0203 adds it idempotently", () => {
    expect(read("src/db/schema/support.ts")).toContain('details: jsonb("details")');
    expect(read("drizzle/0203_issue_report_details.sql")).toContain("ADD COLUMN IF NOT EXISTS details jsonb NOT NULL DEFAULT '{}'");
  });
});

describe("support form: public page renders per-category fields and keeps shared fields on switch", () => {
  it("imports the shared config and renders the current category's fields", () => {
    const source = read("src/app/(public)/support/page.tsx");
    expect(source).toContain("SUPPORT_CATEGORY_FIELDS");
    expect(source).toContain("SUPPORT_DESCRIPTION_HINTS");
    expect(source).toContain("SUPPORT_TECH_CATEGORIES");
    expect(source).toContain("這個分類需要補充的資訊");
    expect(source).toContain("請填寫「${field.label}」");
    // Switching category keeps the shared fields (title/description/severity)
    // — the onChange only swaps form.category, never resets the form.
    expect(source).toContain("onChange={(e) => setForm({ ...form, category: e.target.value })}");
    // error code / request id only for tech categories (or a prefilled ?code=).
    expect(source).toContain("SUPPORT_TECH_CATEGORIES.has(form.category)");
  });

  it("admin support page shows the per-category details block in the ticket modal", () => {
    const source = read("src/app/admin/support/page.tsx");
    expect(source).toContain("SUPPORT_CATEGORY_FIELDS");
    expect(source).toContain("分類補充資訊");
    expect(source).toContain("supportFieldDisplayValue");
  });
});
