import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const dashboard = read("src/app/(app)/dashboard/page.tsx");
const landing = read("src/app/LandingPageClient.tsx");

// Wei 2026-12-13: the big announcement banner was replaced by a one-line
// format — each announcement is a single line, but still prominent.
// Important announcements (pinned, or high/critical importance) get a red
// row; normal ones get a teal row. This supersedes the same-day big-card
// banner, which superseded the 2026-12-11 marquee. The AnnouncementMarquee
// component file is left in place but the dashboard no longer uses it.
describe("Dashboard announcements: one line each, important in red (Wei 2026-12-13)", () => {
  it("dashboard renders announcements as a compact one-line list", () => {
    expect(dashboard).toContain('aria-label="最新公告"');
    expect(dashboard).toContain("topAnnouncements");
    expect(dashboard).toContain("slice(0, 4)");
    // One line per announcement: title truncated, no body excerpt.
    expect(dashboard).toContain("truncate");
    expect(dashboard).not.toContain("line-clamp-2");
    expect(dashboard).not.toContain("topAnnouncements[0].body");
    expect(dashboard).not.toContain("topAnnouncements[0].title");
  });

  it("important announcements (pinned or high/critical) get a different colour from normal ones", () => {
    // The important rule matches the filter: pinned, high, or critical.
    expect(dashboard).toContain('announcement.importance === "high"');
    expect(dashboard).toContain('announcement.importance === "critical"');
    expect(dashboard).toContain("announcement.pinned");
    // Red row + red badge + red title for important; teal for normal.
    expect(dashboard).toContain("bg-[#FDECEC]");
    expect(dashboard).toContain("bg-[#DC2626]");
    expect(dashboard).toContain("text-[#991B1B]");
    expect(dashboard).toContain("bg-[#EAF7F4]");
    expect(dashboard).toContain("bg-[#0E9F8A]");
    expect(dashboard).toContain("重要");
  });

  it("each one-line announcement links to its detail page, and the list links to all announcements", () => {
    expect(dashboard).toContain("topAnnouncements.map((announcement)");
    expect(dashboard).toContain("查看詳情 →");
    expect(dashboard).toContain("查看全部公告 →");
    expect(dashboard).toContain('href="/announcements"');
    expect(dashboard).toContain("href={`/announcements/${announcement.id}`}");
  });

  it("dashboard no longer uses the marquee or the big card banner", () => {
    expect(dashboard).not.toContain("AnnouncementMarquee");
    expect(dashboard).not.toContain("marquee-shell");
    expect(dashboard).not.toContain("marquee-track");
    expect(dashboard).not.toContain("game-card overflow-hidden");
  });

  it("banner renders nothing when there are no top announcements", () => {
    expect(dashboard).toContain("topAnnouncements.length > 0");
  });

  it("landing page carousel and announcements list page are untouched", () => {
    expect(landing).toContain("AnnouncementCarousel");
  });
});
