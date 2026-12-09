import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { ZONE_CATEGORIES, type ZoneNavCategory } from "@/lib/zone-categories";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const EXPECTED_KEYS: ZoneNavCategory[] = [
  "listening",
  "vocab",
  "reading",
  "voa",
  "speaking",
  "pk",
  "sharing",
];

describe("zone category definitions (single source of truth)", () => {
  it("has exactly the 7 home categories, in order", () => {
    expect(ZONE_CATEGORIES.map((c) => c.key)).toEqual(EXPECTED_KEYS);
  });

  it("every category has a label, a short label and an icon", () => {
    for (const category of ZONE_CATEGORIES) {
      expect(category.label.length, category.key).toBeGreaterThan(0);
      expect(category.shortLabel.length, category.key).toBeGreaterThan(0);
      expect(category.icon.length, category.key).toBeGreaterThan(0);
    }
  });

  it("every category icon exists in the Symbol icon set", () => {
    const symbolSrc = read("src/components/Symbol.tsx");
    const union = symbolSrc.match(/export type SymbolName = ([^;]+);/)?.[1] ?? "";
    const names = new Set(union.match(/"[^"]+"/g)?.map((s) => s.slice(1, -1)) ?? []);
    expect(names.size).toBeGreaterThan(20);
    for (const category of ZONE_CATEGORIES) {
      expect(names.has(category.icon), `icon "${category.icon}" for ${category.key}`).toBe(true);
    }
    // The bottom-nav extras (assistant coach icons, back) exist too.
    for (const name of ["ielts-coach", "toeic-coach", "home"]) {
      expect(names.has(name), `icon "${name}"`).toBe(true);
    }
  });

  it("keeps the real counts visible on the switcher (listening / vocab / reading / VOA)", () => {
    const counts = { listening: 24, vocab: 7298, reading: 12, voa: 14 };
    const byKey = Object.fromEntries(ZONE_CATEGORIES.map((c) => [c.key, c.meta(counts)]));
    expect(byKey.listening).toBe("24 份練習");
    expect(byKey.vocab).toBe("7,298 字");
    expect(byKey.reading).toBe("12 篇文章");
    expect(byKey.voa).toBe("14 篇故事");
  });
});

describe("desktop tab bar and mobile bottom nav agree on the active category", () => {
  it("the tab bar renders the same categories with the same icons", () => {
    const tabs = read("src/components/ZoneCategoryTabs.tsx");
    expect(tabs).toContain("ZONE_CATEGORIES");
    expect(tabs).toContain("SymbolIcon");
    expect(tabs).toContain("sticky");
    expect(tabs).toContain("hidden");
    expect(tabs).toContain("md:block");
    expect(tabs).toContain("category.meta(counts)");
  });

  it("the bottom nav renders every category item with an icon, plus assistant and back", () => {
    const nav = read("src/components/ZoneBottomNav.tsx");
    expect(nav).toContain("ZONE_CATEGORIES");
    expect(nav).toContain("SymbolIcon");
    // One SymbolIcon per category item + one for 助手 + one for 返回.
    expect(nav).toContain("item.icon");
    expect(nav).toContain('name="home"');
    expect(nav).toContain("onSelect(item.key)");
    expect(nav).toContain("aria-current");
  });

  it("both zone pages drive tab bar and bottom nav from the same state", () => {
    for (const page of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(page);
      expect(src).toContain("<ZoneCategoryTabs");
      expect(src).toContain("active={selectedCategory}");
      expect(src).toContain("<ZoneBottomNav");
      expect(src).toContain("onSelect={selectCategory}");
      // Home root must not clip sticky positioning.
      expect(src).not.toMatch(/space-y-5 overflow-hidden px-4 pb-28/);
    }
  });

  it("home shows one category at a time (all 7 panels are conditional)", () => {
    for (const page of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(page);
      for (const key of EXPECTED_KEYS) {
        expect(src, `${page} missing ${key} panel`).toContain(`{selectedCategory === "${key}" && (`);
      }
      // The old stacked layout is gone: no overview grid, no "選擇你要練的項目" section.
      // (The file path "@/components/ZoneOverview" still appears — ZoneSection lives there.)
      expect(src).not.toContain("<ZoneOverview");
      expect(src).not.toContain("選擇你要練的項目");
    }
  });

  it("the formal test area has no nav, no tab bar and no floating assistant", () => {
    for (const page of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(page);
      const examView = src.slice(src.indexOf("if (examView)"), src.indexOf("return (\n    <div className="));
      expect(examView).not.toContain("ZoneCategoryTabs");
      expect(examView).not.toContain("ZoneBottomNav");
      expect(examView).not.toContain("ZoneAssistantFab");
    }
  });

  it("intro animation and invite-before-entering screen are untouched", () => {
    for (const page of ["src/app/(zones)/ielts/page.tsx", "src/app/(zones)/toeic/page.tsx"]) {
      const src = read(page);
      expect(src).toContain("<ZoneIntro");
      expect(src).toContain("<ZoneInvite");
      expect(src).toContain("if (!introDone)");
      expect(src).toContain('if (entered === "no")');
    }
  });
});

describe("reading empty state (migration 0157 not run yet)", () => {
  it("shows an honest empty state instead of a blank or technical error area", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain("目前沒有閱讀文章");
    expect(section).toContain("isMissingTableError");
    // No SQL or migration instructions leak to students (comments excluded —
    // the header comment documents the migration for developers).
    const code = section.replace(/\/\*[\s\S]*?\*\//g, "").replace(/\/\/.*$/gm, "");
    expect(code).not.toMatch(/migration 0157|0157|SQL|Neon|資料表不存在/);
  });
});
