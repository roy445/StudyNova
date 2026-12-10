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
 * + 尚未完成 for non-admins — see zone-closed-to-non-admin.test.ts). The
 * dashboard's only zone-adjacent surface is the 公民 subject card, which
 * links to /exam-hubs/<id> when the student-visible sprint hub (migration
 * 0163) has questions — no admin-only reading API any more.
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
    expect(source).toContain("const civicsOpen = Boolean(civicsHub) && civicsCount > 0;");
    expect(source).toContain("`/exam-hubs/${civicsHub.id}`");
    expect(source).toContain('<div key={subject.name} aria-disabled="true"');
    expect(source).toContain('"題目準備中"');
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
