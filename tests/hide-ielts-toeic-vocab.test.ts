import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  isBuiltFromWeisPaper,
  isWeisPaperHub,
  paperBankIds,
} from "@/lib/question-bank";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Hide batch (2026-12-12, Wei: 「多義和雅題目都先隱藏，單字也是，題庫只開放我給的」).
 * - TOEIC / IELTS questions hidden from every student surface.
 * - Vocabulary （單字總匯三明治） hidden from every student surface.
 * - The question bank lists ONLY Wei's papers: the nine English papers
 *   (formalScope.subject === "英文", SQLs 0164–0172); the civics hub stays
 *   hidden; prep activities only if built from one of Wei's paper banks.
 * - English-only (Wei 2026-12-12: whole site is English now): no subject
 *   sections or subject filters in the question bank.
 * Hide, not delete: /exam-vocabulary route + data + admin page stay,
 * the zones stay admin-gated, /review still loads vocab detail for past
 * vocab-quiz mistakes.
 */

describe("hide IELTS/TOEIC: no zone entry on any student surface", () => {
  it("the student nav has no IELTS/TOEIC entry", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).not.toContain('"/ielts"');
    expect(shell).not.toContain('"/toeic"');
    expect(shell).not.toContain("IELTS 專區");
    expect(shell).not.toContain("TOEIC 專區");
  });

  it("the dashboard has no IELTS/TOEIC entry", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain('href="/ielts"');
    expect(dashboard).not.toContain('href="/toeic"');
    expect(dashboard).not.toContain("IELTS 專區");
    expect(dashboard).not.toContain("TOEIC 專區");
  });

  it("the features page has no IELTS/TOEIC entry at all", () => {
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).not.toContain("IELTS");
    expect(features).not.toContain("TOEIC");
    expect(features).not.toContain("多益");
    expect(features).not.toContain("雅思");
  });

  it("the guest landing has no IELTS/TOEIC entry at all", () => {
    const landing = read("src/app/LandingPageClient.tsx");
    expect(landing).not.toContain("IELTS");
    expect(landing).not.toContain("TOEIC");
    expect(landing).not.toContain("多益");
    expect(landing).not.toContain("雅思");
  });

  it("the question bank has no IELTS/TOEIC entry", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).not.toContain('"/ielts"');
    expect(page).not.toContain('"/toeic"');
    // The header comment names the zones only to say they are hidden;
    // no zone card or link is rendered (the data filters below prove it).
    expect(page).not.toContain("多益");
    expect(page).not.toContain("雅思");
  });

  it("the /study page has no IELTS/TOEIC entry at all", () => {
    const study = read("src/app/(app)/study/page.tsx");
    expect(study).not.toContain("IELTS");
    expect(study).not.toContain("TOEIC");
    expect(study).not.toContain("多益");
    expect(study).not.toContain("雅思");
  });
});

describe("restore vocabulary (2026-12-12, Wei: 單字總匯要留著）: 單字總匯 is visible again as its own area", () => {
  it("the student nav lists 單字總匯三明治 again (route and data stay, nav restored)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('label: "單字總匯三明治"');
    expect(shell).toContain('href: "/exam-vocabulary"');
    // The shell still does not fetch the vocab catalog itself.
    expect(shell).not.toContain("/exam-vocabulary/catalog");
  });

  it("the dashboard shows the vocab section and the 背單字 button again", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).toContain("ExamVocabularyReviewSection");
    expect(dashboard).toContain("背單字 →");
    expect(dashboard).toContain('href="/exam-vocabulary"');
    expect(dashboard).toContain('variant="game-gold"');
  });

  it("the features page shows 題庫大雜燴 and 單字區", () => {
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).toContain('title: "題庫大雜燴"');
    expect(features).toContain('title: "單字區"');
    expect(features).toContain("/exam-vocabulary");
    expect(features).toContain("目前開放題庫大雜燴與單字區");
  });

  it("the guest landing has the vocab card and 背單字 copy again", () => {
    const landing = read("src/app/LandingPageClient.tsx");
    // Guest cards link through login (URL-encoded href), not directly.
    expect(landing).toContain('href: "/login?next=%2Fexam-vocabulary"');
    expect(landing).toContain("背單字");
    expect(landing).toContain("單字模擬考");
    expect(landing).toContain('id: "vocabulary"');
    expect(landing).toContain('title: "單字區"');
    expect(landing).toContain("先專注這三件事");
  });

  it("the question bank STILL does not fetch or list vocab sets (papers-only, Wei: 題庫只開放我給的）", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).not.toContain("/exam-vocabulary/catalog");
    expect(page).not.toContain("單字模擬考");
    expect(page).not.toContain("vocabSets");
  });

  it("the shell no longer shares a vocab catalog (the review section fetches its own)", () => {
    const shellData = read("src/lib/shell-data.tsx");
    expect(shellData).not.toContain("examVocabulary");
    const section = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(section).toContain('useApi<ExamVocabCatalog>("/exam-vocabulary/catalog")');
  });

  it("the vocab route, data and admin page still exist (hide, not delete)", () => {
    expect(read("src/app/(app)/exam-vocabulary/page.tsx")).toContain("單字總匯三明治");
    expect(read("src/db/schema/exam-vocabulary.ts")).toContain("examVocabularySets");
  });
});

describe("question bank: only Wei's English papers", () => {
  it("the server hub list keeps only Wei's English papers", () => {
    const src = read("src/server/routes/exam-hub-routes.ts");
    expect(src).toContain("isWeisPaperHub(hub)");
  });

  it("the server prep list keeps only activities built from Wei's paper banks", () => {
    const src = read("src/server/routes/exam-prep-routes.ts");
    expect(src).toContain("paperBankIds");
    expect(src).toContain("visibleRows");
    expect(src).toContain('=== "英文"');
  });

  it("the question bank page filters hubs and activities to Wei's papers", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).toContain("isWeisPaperHub(hub)");
    expect(page).toContain("isBuiltFromWeisPaper(activity, paperBanks)");
    expect(page).toContain("paperBankIds(hubs)");
  });

  it("grade cards and headers read '{grade}英文題庫'", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).toContain("{gradeLabel(g)}英文題庫");
    expect(page).toContain("{gradeLabel(grade)}英文題庫");
    expect(page).toContain("{gradeSemesterTitle}英文題庫");
  });

  it("there is no subject section or subject filter in the question bank", () => {
    const page = read("src/app/(app)/question-bank/page.tsx");
    expect(page).not.toContain("科目篩選");
    expect(page).not.toContain("subjectFilter");
    expect(page).not.toContain("依科目");
  });

  it("isWeisPaperHub: only formalScope.subject === '英文' counts", () => {
    expect(isWeisPaperHub({ formalScope: { subject: "英文" } })).toBe(true);
    expect(isWeisPaperHub({ formalScope: { subject: "公民" } })).toBe(false);
    expect(isWeisPaperHub({ formalScope: { subject: "數學" } })).toBe(false);
    expect(isWeisPaperHub({ formalScope: { subject: " 英文 " } })).toBe(true);
    expect(isWeisPaperHub({ formalScope: {} })).toBe(false);
    expect(isWeisPaperHub({ formalScope: null })).toBe(false);
    expect(isWeisPaperHub({})).toBe(false);
  });

  it("paperBankIds collects the paper banks of Wei's hubs", () => {
    expect(paperBankIds([
      { questionBankId: "bank-1" },
      { questionBankId: null },
      { questionBankId: "bank-2" },
      {},
    ])).toEqual(new Set(["bank-1", "bank-2"]));
    expect(paperBankIds([])).toEqual(new Set());
  });

  it("isBuiltFromWeisPaper: only activities whose bank is one of Wei's paper banks", () => {
    const banks = new Set(["bank-1", "bank-2"]);
    const base = { questionBankId: null as string | null, subjects: [] as Array<{ questionBankId?: string | null }> };
    // Own bank is a paper bank.
    expect(isBuiltFromWeisPaper({ ...base, questionBankId: "bank-1" }, banks)).toBe(true);
    // A subject bank is a paper bank.
    expect(isBuiltFromWeisPaper({ ...base, subjects: [{ questionBankId: "bank-2" }] }, banks)).toBe(true);
    // No bank at all: no questions to practise, hidden.
    expect(isBuiltFromWeisPaper(base, banks)).toBe(false);
    // Bank is not one of Wei's papers (e.g. a civics bank): hidden.
    expect(isBuiltFromWeisPaper({ ...base, questionBankId: "bank-other" }, banks)).toBe(false);
    expect(isBuiltFromWeisPaper({ ...base, subjects: [{ questionBankId: "bank-other" }] }, banks)).toBe(false);
    // No published English papers at all: nothing passes.
    expect(isBuiltFromWeisPaper({ ...base, questionBankId: "bank-1" }, new Set())).toBe(false);
  });
});
