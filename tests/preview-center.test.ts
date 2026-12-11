import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { PREVIEW_PRESET_GROUPS, buildPreviewSrc } from "@/lib/preview-presets";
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

  it("buildPreviewSrc returns the path unchanged (festival themes deleted 2026-12-11)", () => {
    expect(buildPreviewSrc("/dashboard")).toBe("/dashboard");
    expect(buildPreviewSrc("/announcements?page=2")).toBe("/announcements?page=2");
  });
});
