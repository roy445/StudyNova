import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const dashboard = read("src/app/(app)/dashboard/page.tsx");
const landing = read("src/app/LandingPageClient.tsx");
const marquee = read("src/components/AnnouncementMarquee.tsx");

// Wei 2026-12-13 21:09: 「公告是要跑馬燈，重要的要整行變紅色」。
// The dashboard announcement area is a MARQUEE (scrolling ticker), not
// static one-line rows. This supersedes the same-day one-line-row decision
// (which had superseded the 2026-12-11 marquee). The red treatment for
// important announcements (pinned, or high/critical importance) now lives
// inside the AnnouncementMarquee component: the whole item row turns red.
describe("Dashboard announcements: marquee, important items red (Wei 2026-12-13 21:09)", () => {
  it("dashboard renders announcements through the marquee component", () => {
    expect(dashboard).toContain('aria-label="最新公告"');
    expect(dashboard).toContain("topAnnouncements");
    expect(dashboard).toContain("slice(0, 4)");
    expect(dashboard).toContain("AnnouncementMarquee");
    expect(dashboard).toContain("<AnnouncementMarquee announcements={topAnnouncements} />");
    // No static one-line rows any more (the marquee owns the rows).
    expect(dashboard).not.toContain("topAnnouncements.map((announcement)");
    // (The page still has an unrelated "truncate" in the leaderboard card.)
  });

  it("important announcements (pinned or high/critical) turn the whole row red inside the marquee", () => {
    // The important rule matches the filter: pinned, high, or critical.
    expect(marquee).toContain("pinned");
    expect(marquee).toContain('"high"');
    expect(marquee).toContain('"critical"');
    // Red row + red badge + red title for important; teal badge for normal
    // (normal items have no teal row background in the marquee, only the badge).
    expect(marquee).toContain("bg-[#FDECEC]");
    expect(marquee).toContain("bg-[#DC2626]");
    expect(marquee).toContain("text-[#991B1B]");
    expect(marquee).toContain("bg-[#0E9F8A]");
    expect(marquee).toContain("重要");
  });

  it("the marquee links each item to its detail page, and the dashboard footer links to all announcements", () => {
    expect(marquee).toContain("href={`/announcements/${announcement.id}`}");
    expect(dashboard).toContain("查看全部公告 →");
    expect(dashboard).toContain('href="/announcements"');
  });

  it("marquee renders nothing when there are no top announcements", () => {
    expect(dashboard).toContain("topAnnouncements.length > 0");
  });

  it("landing page carousel is untouched", () => {
    expect(landing).toContain("AnnouncementCarousel");
  });
});
