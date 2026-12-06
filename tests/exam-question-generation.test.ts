import { describe, expect, it } from "vitest";
import { qualityCheckDraft } from "../src/server/exam-question-generation";

const requirements = { educationLevel: "senior", schoolName: "", grade: 1, subject: "英文", examNumber: "第一次段考", chapters: [], units: ["Unit 1"], vocabularyRange: [], questionTypes: ["single"], difficulty: "normal" };

describe("exam question generation quality gate", () => {
  it("rejects duplicated choices and missing deep analysis", () => {
    const result = qualityCheckDraft({ subject: "英文", type: "single", stem: "Choose the best answer.", options: ["go", "go", "leave", "stay"], answer: ["go"], explanation: "Explanation", learningPoint: "Context", analysis: {} }, requirements);
    expect(result.passed).toBe(false);
    expect(result.failed).toContain("options_unique");
    expect(result.failed).toContain("deep_analysis");
  });
  it("accepts a scoped, individually analyzed question", () => {
    const result = qualityCheckDraft({ subject: "英文", type: "single", stem: "She ___ to school every day.", options: ["go", "goes", "going", "gone"], answer: ["goes"], explanation: "The third-person singular subject requires goes.", learningPoint: "Subject-verb agreement", analysis: { grammar: "present simple", context: "habit", optionAnalysis: ["go", "going", "gone"] }, difficulty: "normal" }, requirements);
    expect(result.passed).toBe(true);
    expect(result.score).toBeGreaterThanOrEqual(90);
  });
});

import { checkSourceSupport, parseExamQuestionDraft } from "../src/server/exam-question-generation";

const validDraft = {
  subject: "英文",
  type: "single",
  stem: "She ___ to school every day.",
  options: ["go", "goes", "going", "gone"],
  answer: ["goes"],
  explanation: "The third-person singular subject requires goes.",
  learningPoint: "Subject-verb agreement",
  analysis: { grammar: "present simple", context: "habit", optionAnalysis: ["go", "going", "gone"] },
  difficulty: "normal",
};

describe("exam question draft zod schema", () => {
  it("accepts a complete draft and fills optional fields with defaults", () => {
    const result = parseExamQuestionDraft(validDraft);
    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.draft.stem).toBe("She ___ to school every day.");
      expect(result.draft.acceptedAnswers).toEqual([]);
      expect(result.draft.synonyms).toEqual([]);
      expect(result.draft.sourceMetadata).toEqual({});
    }
  });
  it("rejects a missing stem with a precise field error", () => {
    const result = parseExamQuestionDraft({ ...validDraft, stem: undefined });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.errors).toContain("stem");
  });
  it("rejects a missing subject and type with precise field errors", () => {
    const result = parseExamQuestionDraft({ stem: "Some stem.", options: ["a", "b", "c", "d"], answer: ["a"] });
    expect(result.ok).toBe(false);
    if (!result.ok) {
      expect(result.errors).toContain("subject");
      expect(result.errors).toContain("type");
    }
  });
  it("rejects a single-choice draft with fewer than four options", () => {
    const result = parseExamQuestionDraft({ ...validDraft, options: ["go", "goes"] });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.errors).toContain("options");
  });
  it("rejects a non-array options field with a precise field error", () => {
    const result = parseExamQuestionDraft({ ...validDraft, options: "go, goes, going, gone" });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.errors).toContain("options");
  });
  it("rejects non-object replies", () => {
    expect(parseExamQuestionDraft(null).ok).toBe(false);
    expect(parseExamQuestionDraft("not json").ok).toBe(false);
    expect(parseExamQuestionDraft({}).ok).toBe(false);
  });
  it("tolerates a wrong-typed optional field by falling back to its default", () => {
    const result = parseExamQuestionDraft({ ...validDraft, explanation: 42, aiConfidence: "0.9" });
    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.draft.explanation).toBe("");
      expect(result.draft.aiConfidence).toBe(0.9);
    }
  });
});

describe("source citation check", () => {
  const draft = { subject: "英文", type: "single", stem: "She ___ to school.", options: ["go", "goes", "going", "gone"], answer: ["goes"], explanation: "x", learningPoint: "y" };
  it("marks answers found in the material as supported", () => {
    const result = checkSourceSupport(draft, "She goes to school every day.", []);
    expect(result.status).toBe("supported");
    expect(result.sources).toContain("material");
    expect(result.supportedAnswers).toBe(1);
  });
  it("marks answers found only in a bank question as supported", () => {
    const result = checkSourceSupport(draft, "", [{ stem: "She goes to school.", answer: ["goes"] }]);
    expect(result.status).toBe("supported");
    expect(result.sources).toContain("bank");
    expect(result.sources).not.toContain("material");
  });
  it("flags answers found in neither source as unsupported", () => {
    const result = checkSourceSupport(draft, "The cat sits on the mat.", [{ stem: "Unrelated.", answer: ["other"] }]);
    expect(result.status).toBe("unsupported");
    expect(result.unsupportedAnswers).toContain("goes");
    expect(result.supportedAnswers).toBe(0);
  });
  it("reports unchecked when no source material exists", () => {
    const result = checkSourceSupport(draft, "", []);
    expect(result.status).toBe("unchecked");
    expect(result.checkedAnswers).toBe(0);
  });
  it("reports unchecked for option-letter answers", () => {
    const result = checkSourceSupport({ ...draft, answer: ["B"], acceptedAnswers: [] }, "Some material text here.", []);
    expect(result.status).toBe("unchecked");
  });
  it("matches Chinese answers ignoring punctuation and whitespace", () => {
    const result = checkSourceSupport({ ...draft, answer: ["光合作用"] }, "植物透過光合作用製造養分。", []);
    expect(result.status).toBe("supported");
    expect(result.sources).toContain("material");
  });
});
