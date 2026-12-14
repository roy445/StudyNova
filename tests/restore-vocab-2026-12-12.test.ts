import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Restore 單字總匯 (2026-12-12, Wei: 「單字總匯要留著阿」).
 * Reverses the vocabulary hiding from the 12:05 batch (same day) — the
 * 單字總匯三明治 stays visible as its own area — but NOT the question-bank
 * rule: the question bank stays papers-only (Wei: 題庫只開放我給的）.
 * /study personal vocab panels (hidden 16:11) and LevelMap non-English
 * nodes (hidden 16:11) stay hidden; this file does not touch them.
 */

describe("restore 單字總匯: visible again on student surfaces", () => {
  it("the student nav lists 單字總匯三明治 (sidebar + bottom nav share the list)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('{ href: "/exam-vocabulary", label: "單字總匯三明治", icon: "tag" }');
  });

  it("the dashboard hero has the gold 背單字 button next to 開始刷題", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).toContain('href="/exam-vocabulary"');
    expect(dashboard).toContain('variant="game-gold"');
    expect(dashboard).toContain("背單字 →");
    expect(dashboard).toContain("開始刷題 →");
  });

  it("the dashboard shows the 單字總匯三明治 section below the announcements (map removed 2026-12-13)", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).toContain("ExamVocabularyReviewSection");
    expect(dashboard).toContain('import { ExamVocabularyReviewSection } from "@/features/study/exam-vocabulary-review-section"');
    // The level map is gone from the dashboard (Wei 2026-12-13), so the
    // vocab section now follows the announcement list instead.
    expect(dashboard).not.toContain("<LevelMap");
    const annAt = dashboard.indexOf('aria-label="最新公告"');
    const sectionAt = dashboard.indexOf("<ExamVocabularyReviewSection />");
    expect(annAt).toBeGreaterThan(-1);
    expect(sectionAt).toBeGreaterThan(annAt);
  });

  it("the features page lists 單字區 next to 題庫大雜燴", () => {
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).toContain('{ href: "/exam-vocabulary", icon: "tag", title: "單字區"');
    expect(features).toContain("目前開放題庫大雜燴與單字區");
  });

  it("the guest landing lists 單字區 and covers 刷題 + 背單字 in hero, steps, preview and CTA", () => {
    const landing = read("src/app/LandingPageClient.tsx");
    expect(landing).toContain('id: "vocabulary"');
    expect(landing).toContain('title: "單字區"');
    expect(landing).toContain('href: "/login?next=%2Fexam-vocabulary"');
    expect(landing).toContain("照 FSRS 排程複習");
    expect(landing).toContain("刷題、背單字。");
    expect(landing).toContain("選年級，開始刷題或背單字");
    expect(landing).toContain("還是背單字？不會的問我。");
    expect(landing).toContain("先專注這三件事");
    expect(landing).toContain("從今天的英文試卷和單字開始。");
  });

  it("the question bank still lists only Wei's English papers — no vocab sets section", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).not.toContain("/exam-vocabulary/catalog");
    expect(page).not.toContain("單字模擬考");
    expect(page).not.toContain("vocabSets");
    expect(page).not.toContain("`/exam-vocabulary?set=${set.id}`");
  });

  it("the /study personal vocab panels and LevelMap non-English nodes stay hidden", () => {
    const study = read("src/app/(app)/study/page.tsx");
    expect(study).not.toContain("MyVocabularyPanel");
    expect(study).not.toContain("WordLibraryPanel");
    expect(study).not.toContain("WordsPanel");
    const levelMap = read("src/lib/level-map.ts");
    expect(levelMap).toContain('(hub.formalScope?.subject ?? "").trim() === "英文"');
  });
});
