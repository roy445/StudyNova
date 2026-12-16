import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import {
  buildMailingVariables,
  extractTemplateVariables,
  mailingTemplateFields,
  manualMailingFields,
} from "../src/lib/mailing-template-fields";
import { DEFAULT_TEMPLATES } from "../src/server/mailing";

const plus = (days: number) => `2026-12-${String(16 + days).padStart(2, "0")}`;

describe("mailing template fields correspond to the selected template", () => {
  it("Pro notice asks Pro days/expiry/login, never grace deadline", () => {
    const pro = DEFAULT_TEMPLATES.find((t) => t.scenario === "pro_notice")!;
    const manual = manualMailingFields(pro.subject, pro.body).map((f) => f.name);
    expect(manual).toEqual(["proDays", "expiryDate", "loginLink"]);
    expect(manual).not.toContain("deadlineDate");
    const labels = manualMailingFields(pro.subject, pro.body).map((f) => f.label);
    expect(labels).toContain("Pro 資格天數");
    expect(labels).toContain("Pro 到期日");
  });

  it("only inactivity warning asks grace deadline", () => {
    for (const template of DEFAULT_TEMPLATES) {
      const manual = manualMailingFields(template.subject, template.body).map((f) => f.name);
      if (template.scenario === "inactivity_warning") expect(manual).toContain("deadlineDate");
      else expect(manual, template.scenario).not.toContain("deadlineDate");
    }
  });

  it("every default template's manual fields match its placeholders", () => {
    const expected: Record<string, string[]> = {
      welcome: ["loginLink"],
      new_paper: ["paperTitle", "paperInfo", "questionBankLink"],
      exam_reminder: ["examName", "examDate", "questionBankLink"],
      study_reminder: ["questionBankLink"],
      maintenance: ["maintenanceDate", "maintenanceWindow"],
      festival: ["festivalName", "loginLink"],
      nova_reward: ["novaAmount", "reason", "loginLink"],
      invite_friends: ["loginLink"],
      redesign_announcement: ["questionBankLink", "loginLink"],
    };
    for (const [scenario, names] of Object.entries(expected)) {
      const template = DEFAULT_TEMPLATES.find((t) => t.scenario === scenario)!;
      expect(manualMailingFields(template.subject, template.body).map((f) => f.name), scenario).toEqual(names);
    }
  });

  it("auto variables are listed but never manual inputs", () => {
    const pro = DEFAULT_TEMPLATES.find((t) => t.scenario === "pro_notice")!;
    const fields = mailingTemplateFields(pro.subject, pro.body);
    expect(fields.find((f) => f.name === "name")?.kind).toBe("auto");
    expect(fields.find((f) => f.name === "supportLink")?.kind).toBe("auto");
  });

  it("buildMailingVariables drops stale values from another template and derives expiry", () => {
    const pro = DEFAULT_TEMPLATES.find((t) => t.scenario === "pro_notice")!;
    const { variables, missing } = buildMailingVariables({
      subject: pro.subject,
      body: pro.body,
      values: { proDays: "30", deadlineDate: "2026-12-23", paperTitle: "舊考卷" },
      origin: "https://example.com",
      todayPlusDays: plus,
    });
    expect(missing).toEqual([]);
    expect(variables).toEqual({
      proDays: "30",
      expiryDate: plus(30),
      loginLink: "https://example.com/login",
    });
  });

  it("missing required fields are reported by Chinese label", () => {
    const paper = DEFAULT_TEMPLATES.find((t) => t.scenario === "new_paper")!;
    const { missing } = buildMailingVariables({
      subject: paper.subject,
      body: paper.body,
      values: {},
      origin: "https://example.com",
      todayPlusDays: plus,
    });
    expect(missing.map((f) => f.label)).toEqual(["考卷名稱"]);
  });

  it("extracts variables in appearance order, deduplicated", () => {
    expect(extractTemplateVariables("{{b}} {{a}}", "{{a}} {{c}}")).toEqual(["b", "a", "c"]);
  });

  it("mailing page has no hard-coded grace/login fields for every template", () => {
    const page = readFileSync("src/app/admin/mailing/page.tsx", "utf8");
    expect(page).not.toContain('<Field label="寬限截止日"');
    expect(page).toContain("manualFields.map");
    expect(page).toContain("linkIsReward");
    // Edited subject/body must actually be sent, not silently ignored.
    expect(page).toContain("subject: emailSubject");
    const routes = readFileSync("src/server/routes/admin-routes.ts", "utf8");
    expect(routes).toContain("subject: body.subject ?? template.subject");
    expect(routes).toContain('"pro_notice"');
  });
});
