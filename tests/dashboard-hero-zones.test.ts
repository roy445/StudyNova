import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";

/**
 * Dashboard big hero ("StudyNova 主打公告"): IELTS / TOEIC zone promo slides.
 *
 * The zone slides are built-in literals in the heroSlides array — no DB
 * step, no admin announcement needed — so they render on the dashboard
 * right after deploy, sit alongside admin-managed announcement slides,
 * and keep the hero alive when there are zero admin announcements.
 * The compact AnnouncementCarousel stays landing-page-only.
 */
describe("dashboard hero: IELTS / TOEIC zone promo slides", () => {
  const source = readFileSync("src/app/(app)/dashboard/page.tsx", "utf8");

  it("adds unconditional zone slides to the heroSlides array", () => {
    // Standalone literals (not inside a conditional spread), so they exist
    // even when data.announcements is empty.
    expect(source).toMatch(/^\s+\{ kind: "zone" as const, id: "ielts" \},$/m);
    expect(source).toMatch(/^\s+\{ kind: "zone" as const, id: "toeic" \},$/m);
    expect(source).toContain('kind: "zone"');
  });

  it("places the zone slides right after the admin announcement slides", () => {
    const heroStart = source.indexOf("const heroSlides = [");
    expect(heroStart).toBeGreaterThan(-1);
    const heroEnd = source.indexOf("];", heroStart);
    const hero = source.slice(heroStart, heroEnd);
    const announcementAt = hero.indexOf('kind: "announcement"');
    const ieltsAt = hero.indexOf('id: "ielts"');
    const toeicAt = hero.indexOf('id: "toeic"');
    const hubAt = hero.indexOf('kind: "hub"');
    expect(announcementAt).toBeGreaterThan(-1);
    expect(ieltsAt).toBeGreaterThan(announcementAt);
    expect(toeicAt).toBeGreaterThan(ieltsAt);
    // Zone slides come before the conditional hub/prep/vocab slides.
    expect(hubAt).toBeGreaterThan(toeicAt);
  });

  it("renders each zone slide with its LOGO, link and zone colour", () => {
    const ieltsAt = source.indexOf('active.id === "ielts"');
    const toeicAt = source.indexOf('active.id === "toeic"');
    expect(ieltsAt).toBeGreaterThan(-1);
    expect(toeicAt).toBeGreaterThan(-1);
    const ieltsSlide = source.slice(ieltsAt, toeicAt);
    const toeicSlide = source.slice(toeicAt, source.indexOf('active.kind === "announcement"', toeicAt));
    expect(ieltsSlide).toContain('href="/ielts"');
    expect(ieltsSlide).toContain('src="/ielts-zone-logo.webp"');
    expect(ieltsSlide).toContain('alt="IELTS 專區"');
    expect(ieltsSlide).toContain("border-cyan-300");
    expect(toeicSlide).toContain('href="/toeic"');
    expect(toeicSlide).toContain('src="/toeic-zone-logo.webp"');
    expect(toeicSlide).toContain('alt="TOEIC 專區"');
    expect(toeicSlide).toContain("border-violet-300");
  });

  it("uses only real counts on the slides (24 sets per zone, real vocab sizes)", () => {
    expect(source).toContain("24 組聽力練習，涵蓋 Part 1–4，搭配 7,298 個核心單字");
    expect(source).toContain("24 組聽力練習，涵蓋 Part 1–4，搭配 4,062 個核心單字");
    expect(source).toContain("IELTS 雅思聽力專區");
    expect(source).toContain("TOEIC 多益聽力專區");
    expect(source).toContain("進入 IELTS 專區 →");
    expect(source).toContain("進入 TOEIC 專區 →");
  });

  it("keeps the admin announcement slides working alongside the zone slides", () => {
    expect(source).toContain('kind: "announcement" as const');
    expect(source).toContain("announcement.importance === \"high\"");
    expect(source).toContain('href={`/announcements/${active.id}`}');
    // The hero still renders when the announcement list is empty: the
    // zone literals keep heroSlides non-empty (no early return on empty
    // announcements, and no AnnouncementCarousel on the dashboard).
    expect(source).not.toContain("AnnouncementCarousel");
    expect(source).toContain('aria-label="StudyNova 主打公告"');
  });

  it("the zone LOGO files exist in public/", () => {
    expect(existsSync("public/ielts-zone-logo.webp")).toBe(true);
    expect(existsSync("public/toeic-zone-logo.webp")).toBe(true);
  });
});
