import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";

/**
 * Campus redesign (2026-12-10): the rotating dashboard hero carousel was
 * removed. The dashboard hero is now a single static "今日主行動" card with
 * a 開始模考 CTA (plus a 背單字 CTA since the 2026-12-10 hide-features
 * batch — the hero points only to 刷題 / 單字, never to /features).
 *
 * Mint rebuild (2026-12-10): the dashboard feature grid is gone too — the
 * homepage shows 刷題 + 社會科 only. The IELTS / TOEIC zone entries live
 * on the Features page (reserved area; admin-only while unfinished, greyed
 * + 尚未完成 for non-admins — see zone-closed-to-non-admin.test.ts).
 * Fix batch 9 (2026-12-11): the dashboard's 科目複習 subject grid is gone
 * too — the 公民 hub is now presented once, as the LevelMap node, plus one
 * compact recommendation line under the map. 地理/歷史 are the map's
 * coming-soon nodes. The sprint hub (migration 0163) is still
 * student-visible — no admin-only reading API any more.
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

  it("has a single static hero action: 開始模考", () => {
    expect(source).toContain('aria-label="今日主行動"');
    expect(source).toContain("開始模考");
    expect(source).toContain("mockHref");
  });

  it("hero CTAs point only to 刷題 / 單字 — no link to /features (hide-features batch 2026-12-10)", () => {
    expect(source).toContain("背單字");
    expect(source).toContain('href="/exam-vocabulary"');
    expect(source).not.toContain('href="/features"');
    expect(source).not.toContain("看看其他功能");
  });

  it("has no zone entries in a dashboard feature grid — zones live in the reserved area now", () => {
    // Mint rebuild (plan §2.1): the dashboard feature grid is gone. The
    // homepage shows 刷題 + 社會科 only; IELTS / TOEIC zone entries live on
    // the features page (reserved area), role-gated there — see
    // zone-closed-to-non-admin.test.ts. The dashboard's only zone-adjacent
    // surface is the 公民 subject card, which links to its sprint hub
    // (/exam-hubs/<id>, migration 0163) when /exam-hubs/available returns
    // the 公民 hub with questionCount > 0. No reading API is called: the
    // sprint bank is student-visible, so no 403 can close the card.
    expect(source).not.toContain("IELTS 專區{!isAdmin &&");
    expect(source).not.toContain("TOEIC 專區{!isAdmin &&");
    expect(source).not.toContain('href="/ielts"');
    expect(source).not.toContain('href="/toeic"');
    expect(source).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(source).toContain('hub.formalScope?.subject === "公民"');
    expect(source).toContain("`/exam-hubs/${civicsHub.id}`");
    // Fix batch 9: the subject grid is gone — no 科目複習 section, no
    // per-subject card divs, no "題目準備中" copy on this page. The hub's
    // single presentation is the LevelMap node + one recommendation line.
    expect(source).not.toContain('aria-label="科目複習"');
    expect(source).not.toContain('<div key={subject.name}');
    expect(source).not.toContain('"題目準備中"');
    expect(source).toContain("今天不如來刷點");
    // Coming-soon subjects live in the map, not in cards on this page.
    const levelMap = readFileSync("src/components/LevelMap.tsx", "utf8");
    expect(levelMap).toContain('"題目準備中"');
    expect(levelMap).toContain("coming-soon");
  });

  it("shows top announcements as a single-line marquee under the hero, not slides", () => {
    expect(source).toContain("topAnnouncements");
    expect(source).toContain("<AnnouncementMarquee announcements={topAnnouncements} />");
    expect(source).not.toContain("AnnouncementCarousel");
  });

  it("the zone LOGO files exist in public/", () => {
    expect(existsSync("public/ielts-zone-logo.webp")).toBe(true);
    expect(existsSync("public/toeic-zone-logo.webp")).toBe(true);
  });
});
