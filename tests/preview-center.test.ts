import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { PREVIEW_PRESET_GROUPS, buildPreviewSrc } from "@/lib/preview-presets";
import { previewFestivalFromSearch, themeActiveUrl } from "@/lib/festival-client";
import { resolveReportPageUrl } from "@/lib/report";

const repoRoot = process.cwd();

function pageExists(path: string): boolean {
  const relative = path.replace(/^\//, "");
  const candidates = [
    join(repoRoot, "src", "app", relative, "page.tsx"),
    join(repoRoot, "src", "app", "(public)", relative, "page.tsx"),
    join(repoRoot, "src", "app", "(app)", relative, "page.tsx"),
  ];
  return candidates.some((p) => existsSync(p));
}

describe("preview center presets", () => {
  it("has grouped presets with labels and same-origin paths", () => {
    expect(PREVIEW_PRESET_GROUPS.length).toBeGreaterThanOrEqual(4);
    for (const group of PREVIEW_PRESET_GROUPS) {
      expect(group.label.trim().length).toBeGreaterThan(0);
      expect(group.items.length).toBeGreaterThan(0);
      for (const item of group.items) {
        expect(item.label.trim().length).toBeGreaterThan(0);
        expect(item.path.startsWith("/")).toBe(true);
        expect(item.path.startsWith("//")).toBe(false);
      }
    }
  });

  it("has no duplicate preset paths", () => {
    const paths = PREVIEW_PRESET_GROUPS.flatMap((g) => g.items.map((i) => i.path));
    expect(new Set(paths).size).toBe(paths.length);
  });

  it("every preset page exists on disk", () => {
    for (const group of PREVIEW_PRESET_GROUPS) {
      for (const item of group.items) {
        expect(pageExists(item.path), `${item.path} should have a page.tsx`).toBe(true);
      }
    }
  });

  it("buildPreviewSrc appends the theme preview param only when a festival is chosen", () => {
    expect(buildPreviewSrc("/dashboard", null)).toBe("/dashboard");
    expect(buildPreviewSrc("/dashboard", "default")).toBe("/dashboard");
    expect(buildPreviewSrc("/", "christmas")).toBe("/?previewFestival=christmas");
    expect(buildPreviewSrc("/announcements?page=2", "halloween")).toBe("/announcements?page=2&previewFestival=halloween");
  });
});

describe("theme preview param", () => {
  it("previewFestivalFromSearch accepts only real festival keys", () => {
    expect(previewFestivalFromSearch("?previewFestival=christmas")).toBe("christmas");
    expect(previewFestivalFromSearch("?previewFestival=lunar-new-year")).toBe("lunar-new-year");
    expect(previewFestivalFromSearch("")).toBe(null);
    expect(previewFestivalFromSearch("?previewFestival=not-a-festival")).toBe(null);
    expect(previewFestivalFromSearch("?previewFestival=")).toBe(null);
  });

  it("themeActiveUrl uses the preview endpoint only with a valid festival", () => {
    expect(themeActiveUrl("")).toBe("/theme/active");
    expect(themeActiveUrl("?previewFestival=halloween")).toBe("/theme/active?previewFestival=halloween");
    expect(themeActiveUrl("?previewFestival=bogus")).toBe("/theme/active");
  });

  it("ThemeLayer reads the preview param and /theme/active answers with source preview", () => {
    const themeLayer = readFileSync(join(repoRoot, "src", "components", "ThemeLayer.tsx"), "utf8");
    expect(themeLayer).toContain("themeActiveUrl");
    const routes = readFileSync(join(repoRoot, "src", "server", "routes", "system-routes.ts"), "utf8");
    expect(routes).toContain("previewFestival");
    expect(routes).toContain('"preview"');
    const festival = readFileSync(join(repoRoot, "src", "server", "festival.ts"), "utf8");
    expect(festival).toContain('"preview"');
  });
});

describe("preview center framing", () => {
  it("X-Frame-Options is SAMEORIGIN (not DENY) so the admin can iframe same-origin pages", () => {
    const config = readFileSync(join(repoRoot, "next.config.ts"), "utf8");
    const match = config.match(/key:\s*"X-Frame-Options",\s*value:\s*"([^"]+)"/);
    expect(match?.[1]).toBe("SAMEORIGIN");
  });

  it("the maintenance preview route exists, is admin-gated and renders the real screen", () => {
    const pagePath = join(repoRoot, "src", "app", "admin", "preview", "maintenance", "page.tsx");
    expect(existsSync(pagePath)).toBe(true);
    const source = readFileSync(pagePath, "utf8");
    expect(source).toContain("MaintenanceScreen");
    expect(source).toContain("getMaintenanceState");
    // Under /admin, so the admin layout gates it (getSession + isAdminRole).
    const layout = readFileSync(join(repoRoot, "src", "app", "admin", "layout.tsx"), "utf8");
    expect(layout).toContain("isAdminRole");
  });

  it("the giftbox preview route exists and uses the card in preview mode", () => {
    const pagePath = join(repoRoot, "src", "app", "admin", "preview", "giftbox", "page.tsx");
    expect(existsSync(pagePath)).toBe(true);
    const source = readFileSync(pagePath, "utf8");
    expect(source).toContain("GiftEventCard");
    expect(source).toContain("preview");
  });

  it("the preview page is in the admin nav", () => {
    const nav = readFileSync(join(repoRoot, "src", "app", "admin", "nav-sections.ts"), "utf8");
    expect(nav).toContain('"/admin/preview"');
  });

  it("custom URL input only accepts same-origin paths", () => {
    expect(resolveReportPageUrl("/dashboard")).toBe("/dashboard");
    expect(resolveReportPageUrl("https://evil.example.com/")).toBe(null);
    expect(resolveReportPageUrl("//evil.example.com/")).toBe(null);
    expect(resolveReportPageUrl("javascript:alert(1)")).toBe(null);
  });
});
