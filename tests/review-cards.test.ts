import { describe, expect, it } from "vitest";
import {
  buildReviewCard,
  nextReviewLabel,
  reviewRatingPayload,
  REVIEW_RATINGS,
  type ReviewDueItem,
  type ReviewLookups,
  EMPTY_LOOKUPS,
} from "@/lib/review-cards";

function dueItem(overrides: Partial<ReviewDueItem> = {}): ReviewDueItem {
  return {
    id: "item-1",
    contentType: "vocabulary",
    contentId: "word-1",
    conceptId: null,
    state: "review",
    dueAt: new Date("2026-12-06T00:00:00Z").toISOString(),
    lastReviewedAt: null,
    stability: 1,
    difficulty: 5,
    retrievability: 0.9,
    reps: 3,
    lapses: 0,
    lastRating: "good",
    metadata: {},
    ...overrides,
  };
}

describe("buildReviewCard", () => {
  it("renders a daily word from the words/all lookup", () => {
    const lookups: ReviewLookups = {
      ...EMPTY_LOOKUPS,
      vocabById: new Map([["word-1", { word: "abandon", meaning: "放棄", partOfSpeech: "v.", phonetic: "/əˈbændən/", example: "Don't abandon hope.", exampleZh: "別放棄希望。" }]]),
    };
    const card = buildReviewCard(dueItem(), lookups);
    expect(card.kindLabel).toBe("單字");
    expect(card.front).toBe("abandon");
    expect(card.back).toBe("放棄");
    expect(card.backLines).toContain("Don't abandon hope.（別放棄希望。）");
  });

  it("renders an exam-vocabulary card from its set lookup, with the set title as context", () => {
    const lookups: ReviewLookups = {
      ...EMPTY_LOOKUPS,
      examVocabById: new Map([["exam-1", { word: "diligent", meaning: "勤奮的", partOfSpeech: "adj.", setTitle: "高二段考範圍" }]]),
    };
    const card = buildReviewCard(dueItem({ contentType: "exam_vocabulary", contentId: "exam-1", metadata: { word: "diligent", setId: "set-1" } }), lookups);
    expect(card.kindLabel).toBe("段考單字");
    expect(card.context).toBe("高二段考範圍");
    expect(card.front).toBe("diligent");
    expect(card.back).toBe("勤奮的");
  });

  it("falls back to stored metadata when the exam-vocabulary word row is gone", () => {
    const card = buildReviewCard(dueItem({ contentType: "exam_vocabulary", contentId: "missing", metadata: { word: "resilient", setId: "set-1" } }));
    expect(card.front).toBe("resilient");
    expect(card.back).toContain("自評");
  });

  it("renders a wrong question with stem, options and answer", () => {
    const lookups: ReviewLookups = {
      ...EMPTY_LOOKUPS,
      wrongById: new Map([["wrong-1", { stem: "下列何者正確？", options: ["甲", "乙"], answer: ["乙"], explanation: "因為乙是對的。", subject: "數學", mastery: 40 }]]),
    };
    const card = buildReviewCard(dueItem({ contentType: "wrong_question", contentId: "wrong-1" }), lookups);
    expect(card.kindLabel).toBe("錯題");
    expect(card.front).toBe("下列何者正確？");
    expect(card.frontSub).toContain("A. 甲");
    expect(card.back).toBe("答案：乙");
    expect(card.backLines).toContain("解析：因為乙是對的。");
  });

  it("renders a knowledge point from the graph lookup, or its conceptId", () => {
    const lookups: ReviewLookups = {
      ...EMPTY_LOOKUPS,
      nodeById: new Map([["node-1", { title: "光合作用", description: "植物把光能轉成化學能。", subject: "生物" }]]),
    };
    const card = buildReviewCard(dueItem({ contentType: "knowledge_point", contentId: "gone", conceptId: "node-1" }), lookups);
    expect(card.front).toBe("光合作用");
    expect(card.back).toBe("植物把光能轉成化學能。");
    expect(card.context).toBe("生物");
  });

  it("renders material highlights and sentences from metadata", () => {
    const highlight = buildReviewCard(dueItem({ contentType: "material_highlight", metadata: { text: "牛頓第二定律", note: "F = ma", materialTitle: "物理講義" } }));
    expect(highlight.front).toBe("牛頓第二定律");
    expect(highlight.back).toBe("F = ma");
    expect(highlight.context).toBe("物理講義");
    const sentence = buildReviewCard(dueItem({ contentType: "sentence", metadata: { sentence: "The cat sat.", sentenceZh: "貓坐著。" } }));
    expect(sentence.front).toBe("The cat sat.");
    expect(sentence.back).toBe("貓坐著。");
  });

  it("never renders an empty card for an unknown type", () => {
    const card = buildReviewCard(dueItem({ contentType: "mystery_type", metadata: { title: "???" } }));
    expect(card.front).toBe("???");
    expect(card.back.length).toBeGreaterThan(0);
  });
});

describe("review ratings", () => {
  it("offers all four FSRS ratings, not just good/again", () => {
    expect(REVIEW_RATINGS.map((option) => option.rating)).toEqual(["again", "hard", "good", "easy"]);
  });

  it("builds the rating payload the POST /review/items/:id/review endpoint expects", () => {
    expect(reviewRatingPayload("hard", 1234.6)).toEqual({ rating: "hard", responseTimeMs: 1235, source: "review" });
    expect(reviewRatingPayload("easy", -5)).toEqual({ rating: "easy", responseTimeMs: 0, source: "review" });
  });
});

describe("nextReviewLabel", () => {
  const now = new Date("2026-12-06T12:00:00Z");
  it("labels minutes, hours, tomorrow and days", () => {
    expect(nextReviewLabel(new Date("2026-12-06T12:10:00Z").toISOString(), now)).toBe("10 分鐘後再複習");
    expect(nextReviewLabel(new Date("2026-12-06T15:00:00Z").toISOString(), now)).toBe("3 小時後再複習");
    expect(nextReviewLabel(new Date("2026-12-07T12:00:00Z").toISOString(), now)).toBe("明天再複習");
    expect(nextReviewLabel(new Date("2026-12-09T12:00:00Z").toISOString(), now)).toBe("3 天後再複習");
    expect(nextReviewLabel(new Date("2026-12-06T11:00:00Z").toISOString(), now)).toBe("馬上再複習一次");
    expect(nextReviewLabel(null, now)).toBe("下次複習時間未定");
  });
});
