import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";

/**
 * Campus redesign (2026-12-10): the rotating dashboard hero carousel was
 * removed. The dashboard hero is now a single static "今日主行動" card with
 * one 開始模考 CTA; the IELTS / TOEIC zone entries live in the dashboard
 * feature grid (admin-only while unfinished, greyed + 尚未完成 for
 * non-admins — see zone-closed-to-non-admin.test.ts). Zone promo copy with
 * real counts (24 sets, real vocab sizes) still lives on the Features page
 * and in the zone pages themselves.
 */
describe("dashboard hero: IELTS / TOEIC zone entries (campus redesign)", () => {
  const source = readFileSync("src/app/(app)/dashboard/page.tsx", "utf8");

  it("has no rotating hero carousel or heroSlides array", () => {
    expect(source).not.toContain("heroSlides");
    expect(source).not.toContain("heroIndex");
    expect(source).not.toContain("setInterval");
    expect(source).not.toContain('aria-label="StudyNova 主打公告"');
    expect(source).not.toContain('aria-label="上一則公告"');
  });

  it("has a single static hero action: 開始模考", () => {
    expect(source).toContain('aria-label="今日主行動"');
    expect(source).toContain("開始模考");
    expect(source).toContain("mockHref");
  });

  it("keeps the zone entries in the feature grid with logos, links and zone colours", () => {
    for (const zone of ["ielts", "toeic"]) {
      const at = source.indexOf(`href="/${zone}"`);
      expect(at).toBeGreaterThan(-1);
      const card = source.slice(at, source.indexOf("</Link>", at));
      expect(card).toContain(`SymbolIcon name="${zone}"`);
      expect(card).toContain("尚未完成");
    }
    expect(source).toContain("IELTS 專區");
    expect(source).toContain("TOEIC 專區");
  });

  it("shows top announcements as static links under the hero, not slides", () => {
    expect(source).toContain("topAnnouncements");
    expect(source).toContain('href={`/announcements/${announcement.id}`}');
    expect(source).not.toContain("AnnouncementCarousel");
  });

  it("the zone LOGO files exist in public/", () => {
    expect(existsSync("public/ielts-zone-logo.webp")).toBe(true);
    expect(existsSync("public/toeic-zone-logo.webp")).toBe(true);
  });
});
