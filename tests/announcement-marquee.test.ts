import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const dashboard = read("src/app/(app)/dashboard/page.tsx");
const landing = read("src/app/LandingPageClient.tsx");

// Wei 2026-12-13: the marquee was not obvious enough, so announcements are
// now a prominent banner under the hero (not a scrolling marquee). This
// supersedes the 2026-12-11 marquee decision. The AnnouncementMarquee
// component file is left in place but the dashboard no longer uses it.
describe("Dashboard announcements: prominent banner, not a marquee (Wei 2026-12-13)", () => {
  it("dashboard renders a prominent announcement banner with the top announcements", () => {
    expect(dashboard).toContain('aria-label="最新公告"');
    expect(dashboard).toContain("topAnnouncements");
    expect(dashboard).toContain("slice(0, 4)");
  });

  it("dashboard no longer uses the marquee", () => {
    expect(dashboard).not.toContain("AnnouncementMarquee");
    expect(dashboard).not.toContain("marquee-shell");
    expect(dashboard).not.toContain("marquee-track");
  });

  it("banner shows the first announcement with title, detail link and pinned chip", () => {
    expect(dashboard).toContain("topAnnouncements[0].title");
    expect(dashboard).toContain("查看詳情 →");
    expect(dashboard).toContain("置頂");
    expect(dashboard).toContain("查看全部公告 →");
    expect(dashboard).toContain('href="/announcements"');
  });

  it("banner shows further announcements as compact rows", () => {
    expect(dashboard).toContain("topAnnouncements.slice(1)");
  });

  it("banner renders nothing when there are no top announcements", () => {
    expect(dashboard).toContain("topAnnouncements.length > 0");
  });

  it("landing page carousel and announcements list page are untouched", () => {
    expect(landing).toContain("AnnouncementCarousel");
  });
});
