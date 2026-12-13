import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";

const repoRoot = join(__dirname, "..");

function readSource(relativePath: string): string {
  return readFileSync(join(repoRoot, relativePath), "utf-8");
}

describe("AppShell stacked announcements removed", () => {
  it("does not compute or render featureNotices", () => {
    const source = readSource("src/components/AppShell.tsx");
    expect(source).not.toContain("featureNotices");
    expect(source).not.toContain("功能公告");
    expect(source).not.toContain("summary.data?.announcements");
  });

  it("keeps the summary fetch for the features that still need it", () => {
    const source = readSource("src/components/AppShell.tsx");
    expect(source).toContain("const summary = useApi");
    expect(source).toContain("summary.data?.nova");
    // dueWrong went with the Novi dock panel's 最近錯題 chip (Wei 2026-12-12);
    // the summary fetch stays for the header Nova pill.
    expect(source).not.toContain("summary.data?.dueWrong");
  });

  it("keeps featureKey for analytics; the feature usage-guide modal is gone (Wei 2026-12-13)", () => {
    const source = readSource("src/components/AppShell.tsx");
    expect(source).toContain("const featureKey = ");
    expect(source).not.toContain("FEATURE_GUIDANCE");
    expect(source).not.toContain("FEATURE_STEPS");
    expect(source).not.toContain("usageGuideOpen");
    expect(source).not.toContain("使用提醒");
  });

  it("keeps the homepage carousel as the only announcement display", () => {
    expect(existsSync(join(repoRoot, "src/components/AnnouncementCarousel.tsx"))).toBe(true);
    const landing = readSource("src/app/LandingPageClient.tsx");
    expect(landing).toContain('id="announcements"');
    expect(landing).toContain("AnnouncementCarousel");
  });
});
