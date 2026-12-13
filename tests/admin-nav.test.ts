import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { NAV_GROUPS, PINNED_NAV, filterAdminSections } from "@/app/admin/nav-sections";

const repoRoot = process.cwd();

function extractSymbolNames(source: string): string[] {
  const match = source.match(/const paths: Record<SymbolName, string> = \{([\s\S]*?)\n\};/);
  if (!match) throw new Error("could not find Symbol paths record");
  return [...match[1].matchAll(/^\s{2}"?([\w-]+)"?:/gm)].map((m) => m[1]);
}

function extractFeatureIcons(source: string): string[] {
  return [...source.matchAll(/icon: "(\w+)"/g)].map((m) => m[1]);
}

describe("admin navigation", () => {
  it("has 6 plain-language groups and every item has a label, description and icon", () => {
    expect(NAV_GROUPS).toHaveLength(6);
    for (const group of NAV_GROUPS) {
      expect(group.label.trim().length).toBeGreaterThan(0);
      expect(group.description.trim().length).toBeGreaterThan(0);
      expect(group.items.length).toBeGreaterThan(0);
      for (const item of group.items) {
        expect(item.href.startsWith("/admin")).toBe(true);
        expect(item.label.trim().length).toBeGreaterThan(0);
        expect(item.description?.trim().length).toBeGreaterThan(0);
        expect(item.icon.trim().length).toBeGreaterThan(0);
      }
    }
  });

  it("has no duplicate hrefs", () => {
    const hrefs = NAV_GROUPS.flatMap((group) => group.items.map((item) => item.href));
    expect(new Set(hrefs).size).toBe(hrefs.length);
  });

  it("gives every admin section a dedicated icon (no icon reused)", () => {
    const icons = NAV_GROUPS.flatMap((group) => group.items.map((item) => item.icon));
    expect(new Set(icons).size).toBe(icons.length);
  });

  it("links only to admin pages that exist on disk", () => {
    for (const group of NAV_GROUPS) {
      for (const item of group.items) {
        const relative = item.href.replace(/^\/admin\/?/, "");
        const pagePath = join(repoRoot, "src", "app", "admin", relative, "page.tsx");
        expect(existsSync(pagePath), `${item.href} should have ${pagePath}`).toBe(true);
      }
    }
  });

  it("uses only icons that exist in the Symbol system", () => {
    const symbolSource = readFileSync(join(repoRoot, "src", "components", "Symbol.tsx"), "utf8");
    const known = new Set(extractSymbolNames(symbolSource));
    for (const group of NAV_GROUPS) {
      for (const item of group.items) {
        expect(known.has(item.icon), `unknown symbol "${item.icon}" for ${item.href}`).toBe(true);
      }
    }
  });

  it("lists 寄件專區 under 會員與客服 with the inbox icon", () => {
    const group = NAV_GROUPS.find((g) => g.label === "會員與客服");
    expect(group).toBeDefined();
    const item = group?.items.find((i) => i.href === "/admin/mailing");
    expect(item).toBeDefined();
    expect(item?.label).toBe("寄件專區");
    expect(item?.icon).toBe("inbox");
    const membersIndex = group?.items.findIndex((i) => i.href === "/admin/members") ?? -1;
    const mailingIndex = group?.items.findIndex((i) => i.href === "/admin/mailing") ?? -1;
    expect(mailingIndex).toBeGreaterThan(membersIndex);
  });

  it("gives every user-facing feature on 功能總覽 a dedicated existing icon", () => {
    const symbolSource = readFileSync(join(repoRoot, "src", "components", "Symbol.tsx"), "utf8");
    const known = new Set(extractSymbolNames(symbolSource));
    const featuresSource = readFileSync(join(repoRoot, "src", "app", "(app)", "features", "page.tsx"), "utf8");
    const icons = extractFeatureIcons(featuresSource);
    expect(icons.length).toBeGreaterThan(0);
    expect(new Set(icons).size).toBe(icons.length);
    for (const icon of icons) {
      expect(known.has(icon), `unknown symbol "${icon}" on features page`).toBe(true);
    }
  });
});

describe("pinned admin navigation (Wei 2026-12-13: sidebar selection shows only that section)", () => {
  it("pins exactly the four most-used functions, each with a label, description and icon", () => {
    expect(PINNED_NAV.map((i) => i.label)).toEqual(["AI 服務", "優惠碼", "促銷總覽", "題庫管理"]);
    for (const item of PINNED_NAV) {
      expect(item.href.startsWith("/admin")).toBe(true);
      expect(item.label.trim().length).toBeGreaterThan(0);
      expect(item.description?.trim().length).toBeGreaterThan(0);
      expect(item.icon.trim().length).toBeGreaterThan(0);
    }
  });

  it("has no duplicate hrefs and does not repeat any NAV_GROUPS href", () => {
    const hrefs = PINNED_NAV.map((i) => i.href);
    expect(new Set(hrefs).size).toBe(hrefs.length);
    const groupHrefs = new Set(NAV_GROUPS.flatMap((g) => g.items.map((i) => i.href)));
    for (const href of hrefs) expect(groupHrefs.has(href)).toBe(false);
  });

  it("links only to admin pages that exist on disk", () => {
    for (const item of PINNED_NAV) {
      const relative = item.href.replace(/^\/admin\/?/, "");
      const pagePath = join(repoRoot, "src", "app", "admin", relative, "page.tsx");
      expect(existsSync(pagePath), `${item.href} should have ${pagePath}`).toBe(true);
    }
  });

  it("uses only icons that exist in the Symbol system and reuses no NAV_GROUPS icon", () => {
    const symbolSource = readFileSync(join(repoRoot, "src", "components", "Symbol.tsx"), "utf8");
    const known = new Set(extractSymbolNames(symbolSource));
    const groupIcons = new Set(NAV_GROUPS.flatMap((g) => g.items.map((i) => i.icon)));
    for (const item of PINNED_NAV) {
      expect(known.has(item.icon), `unknown symbol "${item.icon}" for ${item.href}`).toBe(true);
      expect(groupIcons.has(item.icon), `pinned icon "${item.icon}" is also used in NAV_GROUPS`).toBe(false);
    }
  });

  it("includes the error log in the system group (Wei 2026-12-13: add it back)", () => {
    const group = NAV_GROUPS.find((g) => g.label === "系統");
    expect(group).toBeDefined();
    const item = group?.items.find((i) => i.href === "/admin/error-logs");
    expect(item).toBeDefined();
    expect(item?.label).toBe("錯誤日誌");
    expect(item?.icon).toBe("alert");
  });
});

describe("filterAdminSections", () => {
  it("returns everything for an empty query", () => {
    expect(filterAdminSections(NAV_GROUPS, "")).toEqual(NAV_GROUPS);
    expect(filterAdminSections(NAV_GROUPS, "   ")).toEqual(NAV_GROUPS);
  });

  it("matches by section name, description, or group name", () => {
    const byName = filterAdminSections(NAV_GROUPS, "段考");
    expect(byName.flatMap((g) => g.items.map((i) => i.label))).toContain("段考專區");
    const byDescription = filterAdminSections(NAV_GROUPS, "用量");
    expect(byDescription.flatMap((g) => g.items.map((i) => i.label))).toContain("用量限制");
    const byGroup = filterAdminSections(NAV_GROUPS, "考試與段考");
    expect(byGroup).toHaveLength(1);
    expect(byGroup[0].items.length).toBeGreaterThan(0);
  });

  it("returns no groups when nothing matches", () => {
    expect(filterAdminSections(NAV_GROUPS, "不存在的功能zzz")).toEqual([]);
  });
});
