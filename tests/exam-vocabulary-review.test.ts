import { describe, expect, it } from "vitest";
import {
  flashcardFaces,
  isCatalogReady,
  resolveReviewSetId,
  summarizeSetProgress,
  type ExamVocabCatalog,
  type ExamVocabProgress,
} from "@/lib/exam-vocabulary-review";
import type { VocabReviewProgress } from "@/lib/vocab-review";

const SETS: ExamVocabCatalog["sets"] = [
  { id: "11111111-1111-1111-1111-111111111111", title: "高一一段英文單字（總）", description: "", examLabel: "高一一段", itemCount: 302, unitCount: 3 },
  { id: "22222222-2222-2222-2222-222222222222", title: "高一三段英文總單字", description: "", examLabel: "高一三段", itemCount: 44, unitCount: 1 },
];

function progressEntry(overrides: Partial<VocabReviewProgress> = {}): VocabReviewProgress {
  return {
    dueAt: null,
    state: "review",
    reps: 1,
    lapses: 0,
    lastRating: "good",
    lastReviewedAt: "2026-12-09T00:00:00.000Z",
    ...overrides,
  };
}

describe("resolveReviewSetId (?set= deep link)", () => {
  it("adopts the param only when it matches a real set in the catalog", () => {
    expect(resolveReviewSetId(SETS[0].id, SETS)).toBe(SETS[0].id);
    expect(resolveReviewSetId(SETS[1].id, SETS)).toBe(SETS[1].id);
  });

  it("ignores unknown, empty, or missing params so the page keeps its honest empty state", () => {
    expect(resolveReviewSetId("33333333-3333-3333-3333-333333333333", SETS)).toBeNull();
    expect(resolveReviewSetId("", SETS)).toBeNull();
    expect(resolveReviewSetId(null, SETS)).toBeNull();
    expect(resolveReviewSetId(undefined, SETS)).toBeNull();
    expect(resolveReviewSetId(SETS[0].id, [])).toBeNull();
  });
});

describe("isCatalogReady", () => {
  it("is ready when the catalog is enabled with real sets and words", () => {
    const catalog: ExamVocabCatalog = { enabled: true, totalItems: 346, sets: SETS };
    expect(isCatalogReady(catalog)).toBe(true);
  });

  it("is not ready when disabled, empty, or wordless — the dashboard shows an honest empty state instead", () => {
    expect(isCatalogReady({ enabled: false, totalItems: 346, sets: SETS })).toBe(false);
    expect(isCatalogReady({ enabled: true, totalItems: 0, sets: [] })).toBe(false);
    expect(isCatalogReady({ enabled: true, totalItems: 0, sets: [{ ...SETS[0], itemCount: 0, unitCount: 0 }] })).toBe(false);
    expect(isCatalogReady(null)).toBe(false);
    expect(isCatalogReady(undefined)).toBe(false);
  });
});

describe("summarizeSetProgress (real FSRS data only)", () => {
  it("counts reviewed words and percent from the real 302-word set", () => {
    const progress: ExamVocabProgress = {
      progress: {
        "word-a": progressEntry(),
        "word-b": progressEntry(),
        "word-c": progressEntry(),
      },
      dueCount: 299,
    };
    const summary = summarizeSetProgress(progress, 302);
    expect(summary.reviewed).toBe(3);
    expect(summary.total).toBe(302);
    expect(summary.due).toBe(299);
    expect(summary.mistakes).toBe(0);
    expect(summary.percent).toBe(1);
  });

  it("counts mistakes from lastRating again and from lapses", () => {
    const progress: ExamVocabProgress = {
      progress: {
        "word-a": progressEntry({ lastRating: "again" }),
        "word-b": progressEntry({ lastRating: "good", lapses: 2 }),
        "word-c": progressEntry({ lastRating: "good" }),
      },
      dueCount: 1,
    };
    const summary = summarizeSetProgress(progress, 44);
    expect(summary.reviewed).toBe(3);
    expect(summary.mistakes).toBe(2);
    expect(summary.percent).toBe(7);
  });

  it("treats every word as due before any progress has loaded, and 0 words as 0%", () => {
    expect(summarizeSetProgress(null, 44)).toEqual({ reviewed: 0, total: 44, due: 44, mistakes: 0, percent: 0 });
    expect(summarizeSetProgress(undefined, 0)).toEqual({ reviewed: 0, total: 0, due: 0, mistakes: 0, percent: 0 });
  });

  it("reports 100% once every word in a set has been reviewed", () => {
    const progress: ExamVocabProgress = {
      progress: Object.fromEntries(Array.from({ length: 44 }, (_, i) => [`word-${i}`, progressEntry()])),
      dueCount: 0,
    };
    expect(summarizeSetProgress(progress, 44).percent).toBe(100);
  });
});

describe("flashcardFaces (word one side, meaning the other)", () => {
  const item = { word: "cooperation", meaning: "合作" };

  it("shows the English word on the front and the Chinese meaning on the back for cards and memory modes", () => {
    expect(flashcardFaces(item, "cards")).toEqual({ front: "cooperation", back: "合作", frontLabel: "ENGLISH WORD", backLabel: "中文意思" });
    expect(flashcardFaces(item, "memory")).toEqual({ front: "cooperation", back: "合作", frontLabel: "ENGLISH WORD", backLabel: "中文意思" });
  });

  it("flips the sides for 中翻英: Chinese prompt on the front, English answer on the back", () => {
    expect(flashcardFaces(item, "zh2en")).toEqual({ front: "合作", back: "cooperation", frontLabel: "中文提示", backLabel: "英文單字" });
  });

  it("keeps English on the front for 英翻中", () => {
    expect(flashcardFaces(item, "en2zh")).toEqual({ front: "cooperation", back: "合作", frontLabel: "ENGLISH WORD", backLabel: "中文意思" });
  });
});
