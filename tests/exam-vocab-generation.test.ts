import { describe, expect, it } from "vitest";
import {
  buildVocabDraft,
  planVocabGeneration,
  validateVocabDraft,
  type VocabGenerationContext,
  type VocabWordInput,
} from "../src/server/exam-vocab-generation";

const requirements = {
  educationLevel: "senior",
  schoolName: "",
  grade: 1,
  subject: "英文",
  examNumber: "第一次段考",
  chapters: [],
  units: ["Unit 1"],
  vocabularyRange: ["高一上英文單字"],
  questionTypes: ["single"],
  difficulty: "normal",
};

const context: VocabGenerationContext = {
  setId: "00000000-0000-0000-0000-000000000001",
  setTitle: "高一上英文單字",
  unitIds: ["00000000-0000-0000-0000-000000000101"],
  unitTitles: ["Unit 1"],
  examHubId: "00000000-0000-0000-0000-000000000201",
};

const words: VocabWordInput[] = [
  { id: "w1", word: "abandon", meaning: "放棄", partOfSpeech: "v.", example: "He decided to abandon the plan.", exampleZh: "他決定放棄這個計畫。" },
  { id: "w2", word: "benefit", meaning: "利益；好處", partOfSpeech: "n.", example: "Regular exercise has many benefits.", exampleZh: "規律運動有很多好處。" },
  { id: "w3", word: "courage", meaning: "勇氣", partOfSpeech: "n.", example: "", exampleZh: "" },
  { id: "w4", word: "diligent", meaning: "勤奮的", partOfSpeech: "adj.", example: "She is a diligent student.", exampleZh: "她是個勤奮的學生。" },
  { id: "w5", word: "eager", meaning: "渴望的", partOfSpeech: "adj.", example: "The students are eager to learn.", exampleZh: "學生們渴望學習。" },
  { id: "w6", word: "fragile", meaning: "易碎的", partOfSpeech: "adj.", example: "This vase is fragile.", exampleZh: "這個花瓶易碎。" },
];

const wordsById = new Map(words.map((word) => [word.id, word]));

describe("vocab generation plan", () => {
  it("only targets and distracts with words from the selected range", () => {
    const plan = planVocabGeneration(words, { count: 6, types: ["word_to_meaning", "meaning_to_word"] });
    expect(plan).toHaveLength(6);
    const ids = new Set(words.map((word) => word.id));
    for (const item of plan) {
      expect(ids.has(item.targetWordId)).toBe(true);
      expect(item.distractorWordIds).toHaveLength(3);
      for (const id of item.distractorWordIds) expect(ids.has(id)).toBe(true);
      expect(item.distractorWordIds).not.toContain(item.targetWordId);
    }
    // No (word, type) pair repeats, so no duplicate stems can reach review.
    const pairs = plan.map((item) => `${item.targetWordId}:${item.type}`);
    expect(new Set(pairs).size).toBe(pairs.length);
  });

  it("assigns sentence cloze only to words whose stored example contains the word", () => {
    const plan = planVocabGeneration(words, { count: 6, types: ["sentence_cloze", "word_to_meaning"] });
    for (const item of plan) {
      if (item.type === "sentence_cloze") {
        const target = wordsById.get(item.targetWordId)!;
        expect(new RegExp(`\\b${target.word}\\b`, "i").test(target.example)).toBe(true);
      }
    }
    // "courage" has no example, so it never gets a cloze item.
    expect(plan.filter((item) => item.type === "sentence_cloze").map((item) => item.targetWordId)).not.toContain("w3");
  });

  it("refuses cloze-only generation when no word has a usable example", () => {
    const noExamples = words.map((word) => ({ ...word, example: "" }));
    expect(() => planVocabGeneration(noExamples, { count: 2, types: ["sentence_cloze"] })).toThrow("例句");
  });

  it("refuses ranges too small for four-choice questions", () => {
    expect(() => planVocabGeneration(words.slice(0, 3), { count: 2, types: ["word_to_meaning"] })).toThrow("至少需要 4 個");
  });

  it("caps the count at words × types so no question repeats", () => {
    expect(() => planVocabGeneration(words, { count: 13, types: ["word_to_meaning", "meaning_to_word"] })).toThrow();
    expect(planVocabGeneration(words, { count: 12, types: ["word_to_meaning", "meaning_to_word"] })).toHaveLength(12);
  });
});

describe("vocab draft grounding and validation", () => {
  it("builds word→meaning questions only from stored words and meanings", () => {
    const plan = planVocabGeneration(words, { count: 6, types: ["word_to_meaning"] });
    const storedMeanings = new Set(words.map((word) => word.meaning));
    for (const item of plan) {
      const draft = buildVocabDraft(item, wordsById, requirements, context);
      expect(draft.options).toHaveLength(4);
      for (const option of draft.options) expect(storedMeanings.has(option)).toBe(true);
      expect(storedMeanings.has(draft.answer[0])).toBe(true);
      const validation = validateVocabDraft(draft, [wordsById.get(item.targetWordId)!, ...item.distractorWordIds.map((id) => wordsById.get(id)!)], requirements);
      expect(validation.ok).toBe(true);
      if (validation.ok) {
        expect(validation.quality.passed).toBe(true);
        expect(validation.sourceSupport.status).toBe("supported");
      }
    }
  });

  it("builds meaning→word questions whose options are stored words only", () => {
    const plan = planVocabGeneration(words, { count: 3, types: ["meaning_to_word"] });
    const storedWords = new Set(words.map((word) => word.word));
    for (const item of plan) {
      const draft = buildVocabDraft(item, wordsById, requirements, context);
      expect(draft.options.every((option) => storedWords.has(option))).toBe(true);
      expect(storedWords.has(draft.answer[0])).toBe(true);
      expect(validateVocabDraft(draft, [wordsById.get(item.targetWordId)!, ...item.distractorWordIds.map((id) => wordsById.get(id)!)], requirements).ok).toBe(true);
    }
  });

  it("builds cloze stems by blanking the stored example, never writing a new sentence", () => {
    const plan = planVocabGeneration(words, { count: 6, types: ["sentence_cloze", "word_to_meaning"] });
    const cloze = plan.filter((item) => item.type === "sentence_cloze");
    expect(cloze.length).toBeGreaterThan(0);
    for (const item of cloze) {
      const target = wordsById.get(item.targetWordId)!;
      const draft = buildVocabDraft(item, wordsById, requirements, context);
      expect(draft.stem).toContain("____");
      expect(draft.stem).toContain(target.example.replace(new RegExp(`\\b${target.word}\\b`, "i"), "____"));
      expect(draft.answer).toEqual([target.word]);
      expect(validateVocabDraft(draft, [target, ...item.distractorWordIds.map((id) => wordsById.get(id)!)], requirements).ok).toBe(true);
    }
  });

  it("fails source-support validation for a draft with an invented meaning", () => {
    const plan = planVocabGeneration(words, { count: 1, types: ["word_to_meaning"] });
    const draft = buildVocabDraft(plan[0], wordsById, requirements, context);
    const tampered = { ...draft, options: ["憑空捏造的意思", ...draft.options.slice(1)], answer: ["憑空捏造的意思"] };
    const validation = validateVocabDraft(tampered, [wordsById.get(plan[0].targetWordId)!, ...plan[0].distractorWordIds.map((id) => wordsById.get(id)!)], requirements);
    expect(validation.ok).toBe(false);
    // The tampered answer is not in the selected words, so source support must fail.
    expect("sourceSupport" in validation && validation.sourceSupport?.status).toBe("unsupported");
  });

  it("keeps distractor meanings distinct so options never repeat", () => {
    const duplicated = [...words, { id: "w7", word: "zeal", meaning: "放棄", partOfSpeech: "n.", example: "", exampleZh: "" }];
    const plan = planVocabGeneration(duplicated, { count: 6, types: ["word_to_meaning"] });
    for (const item of plan) {
      const draft = buildVocabDraft(item, new Map(duplicated.map((word) => [word.id, word])), requirements, context);
      expect(new Set(draft.options).size).toBe(4);
    }
  });
});
