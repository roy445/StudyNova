import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";

/**
 * Campus redesign (2026-12-10): the rotating dashboard hero carousel was
 * removed. The dashboard hero is now a single static "今日主行動" card with
 * a 開始刷題 CTA and a gold 背單字 CTA (restored 2026-12-12 — Wei: 單字總匯
 * 要留著；it was hidden earlier the same day, then kept).
 * Pivot 2026-12-12 (Wei): 開始模考 hero button gone (mock exams live inside
 * the question bank); the hero primary CTA is 開始刷題 → /question-bank.
 * The 公民 hub is hidden from the dashboard entirely now — no LevelMap node
 * for it (the server-filtered /exam-hubs/available returns no civics hub)
 * and no recommendation line. 地理/歷史 (and 公民) have no map node at all —
 * groupTracks only yields 英文 tracks (Wei 2026-12-12: 兩個都藏).
 * Zone promo copy with real counts (24 sets, real vocab sizes) still lives
 * on the Features page and in the zone pages themselves.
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

  it("has a single static hero action: 開始刷題", () => {
    expect(source).toContain('aria-label="今日主行動"');
    expect(source).toContain("開始刷題");
    expect(source).toContain('href="/question-bank"');
    expect(source).not.toContain("開始模考 →");
    expect(source).not.toContain("mockHref");
  });

  it("hero CTAs are 開始刷題 + gold 背單字, no link to /features (vocab restored 2026-12-12)", () => {
    expect(source).toContain("背單字 →");
    expect(source).toContain('href="/exam-vocabulary"');
    expect(source).toContain('variant="game-gold"');
    expect(source).not.toContain('href="/features"');
    expect(source).not.toContain("看看其他功能");
  });

  it("has no zone entries in a dashboard feature grid — zones live in the reserved area now", () => {
    // Mint rebuild (plan §2.1): the dashboard feature grid is gone. The
    // homepage shows 刷題 + 社會科 only; IELTS / TOEIC zone entries live on
    // the features page (reserved area), role-gated there — see
    // zone-closed-to-non-admin.test.ts. Pivot 2026-12-12 (Wei: 全心全力做英文):
    // the 公民 hub is hidden from the dashboard entirely — no recommendation
    // line, no civicsHub lookup. The hub itself is still student-reachable
    // through the question bank's server-filtered list (which excludes it)
    // only by direct link; the dashboard never names it.
    expect(source).not.toContain("IELTS 專區{!isAdmin &&");
    expect(source).not.toContain("TOEIC 專區{!isAdmin &&");
    expect(source).not.toContain('href="/ielts"');
    expect(source).not.toContain('href="/toeic"');
    expect(source).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(source).not.toContain('hub.formalScope?.subject === "公民"');
    expect(source).not.toContain("civicsHub");
    expect(source).not.toContain("今天不如來刷點");
    // Fix batch 9: the subject grid is gone — no 科目複習 section, no
    // per-subject card divs, no "題目準備中" copy on this page.
    expect(source).not.toContain('aria-label="科目複習"');
    expect(source).not.toContain('<div key={subject.name}');
    expect(source).not.toContain('"題目準備中"');
    // Coming-soon (an 英文 hub with no questions yet) lives in the map, not in cards on this page.
    const levelMap = readFileSync("src/components/LevelMap.tsx", "utf8");
    expect(levelMap).toContain('"題目準備中"');
    expect(levelMap).toContain("coming-soon");
  });

  it("shows top announcements as a marquee under the hero, not slides (Wei 2026-12-13 21:09)", () => {
    expect(source).toContain("topAnnouncements");
    expect(source).toContain('aria-label="最新公告"');
    expect(source).toContain("AnnouncementMarquee");
    expect(source).not.toContain("AnnouncementCarousel");
  });

  it("the zone LOGO files exist in public/", () => {
    expect(existsSync("public/ielts-zone-logo.webp")).toBe(true);
    expect(existsSync("public/toeic-zone-logo.webp")).toBe(true);
  });
});
