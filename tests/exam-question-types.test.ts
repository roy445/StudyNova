import { describe, expect, it, vi } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  fillBlanksFromMetadata,
  parseFillBlanks,
  scoreTimedQuestion,
  translationMaxPoints,
  translationReferenceAnswer,
} from "@/server/exam-scoring";
import {
  judgeTranslation,
  parseJudgmentJson,
  validateTranslationJudgment,
} from "@/server/translation-judging";
import { FILL_BLANK_MARKER } from "@/lib/question-types";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
const prepPage = read("src/app/(app)/exam-prep/[id]/page.tsx");
const hubRoutes = read("src/server/routes/exam-hub-routes.ts");
const prepRoutes = read("src/server/routes/exam-prep-routes.ts");
const judgingModule = read("src/server/translation-judging.ts");

// --- The 113-1 paper's real questions (the import coordinator writes these
// into the migration SQLs; the shapes below are the storage format). ---

const q60Multiple = {
  type: "multiple",
  points: 2,
  answer: ["C", "E"],
  options: ["A", "B", "C", "D", "E"],
  metadata: { pickCount: 2, paperNumber: "113-1", paper: "English Final" },
};

const q61Fill = {
  type: "fill",
  points: 4,
  answer: [],
  options: [],
  metadata: {
    blanks: [
      { hint: "d_______", points: 2, answers: ["detailed", "specific", "accurate"] },
      { hint: "c_______", points: 2, answers: ["correct"] },
    ],
    paperNumber: "113-1",
    paper: "English Final",
  },
};

const spellingFill = {
  type: "fill",
  points: 1,
  answer: ["triumph"],
  options: [],
  metadata: { paperNumber: "113-1", paper: "English Final" },
};

const translationQ = {
  type: "translation",
  points: 0,
  answer: [],
  options: [],
  metadata: {
    referenceAnswer: "The longer people stay in a convenience store, the more likely they are to buy extra snacks.",
    maxPoints: 4,
    paperNumber: "113-1",
    paper: "English Final",
  },
  explanation: "The longer people stay in a convenience store, the more likely they are to buy extra snacks.",
};

describe("timed-exam scoring: multi-select (Wei 2026-12-12)", () => {
  it("scores only the exact set (Q60, key CE)", () => {
    expect(scoreTimedQuestion(q60Multiple, ["C", "E"])).toEqual({ earnedPoints: 2, fullyCorrect: true, answered: true });
    // Order does not matter.
    expect(scoreTimedQuestion(q60Multiple, ["E", "C"]).fullyCorrect).toBe(true);
  });

  it("a subset scores 0 (全對才給分）", () => {
    expect(scoreTimedQuestion(q60Multiple, ["C"])).toEqual({ earnedPoints: 0, fullyCorrect: false, answered: true });
  });

  it("a superset scores 0", () => {
    expect(scoreTimedQuestion(q60Multiple, ["C", "E", "A"]).fullyCorrect).toBe(false);
  });

  it("a wrong set scores 0", () => {
    expect(scoreTimedQuestion(q60Multiple, ["A", "B"]).fullyCorrect).toBe(false);
  });

  it("an unselected multi-select is unanswered, never skipped", () => {
    expect(scoreTimedQuestion(q60Multiple, [])).toEqual({ earnedPoints: 0, fullyCorrect: false, answered: false });
    expect(scoreTimedQuestion(q60Multiple, undefined).answered).toBe(false);
  });

  it("duplicate selections do not count twice", () => {
    expect(scoreTimedQuestion(q60Multiple, ["C", "E", "C"]).fullyCorrect).toBe(true);
  });
});

describe("timed-exam scoring: fill-in (Wei 2026-12-12)", () => {
  it("accepts the word case-insensitively and trims whitespace", () => {
    expect(scoreTimedQuestion(spellingFill, ["triumph"]).fullyCorrect).toBe(true);
    expect(scoreTimedQuestion(spellingFill, ["Triumph"]).fullyCorrect).toBe(true);
    expect(scoreTimedQuestion(spellingFill, ["  TRIUMPH  "]).fullyCorrect).toBe(true);
  });

  it("rejects wrong words", () => {
    expect(scoreTimedQuestion(spellingFill, ["triumphs"]).fullyCorrect).toBe(false);
    expect(scoreTimedQuestion(spellingFill, ["horror"]).fullyCorrect).toBe(false);
  });

  it("an empty fill-in is unanswered, never skipped", () => {
    expect(scoreTimedQuestion(spellingFill, [""]).answered).toBe(false);
    expect(scoreTimedQuestion(spellingFill, undefined).answered).toBe(false);
  });

  it("Q61 blank 1 accepts any listed answer (detailed / specific / accurate)", () => {
    for (const word of ["detailed", "specific", "accurate", "Detailed"]) {
      expect(scoreTimedQuestion(q61Fill, [word, "correct"]).earnedPoints).toBe(4);
    }
  });

  it("Q61 per-blank points: one blank right scores 2, both right scores 4", () => {
    expect(scoreTimedQuestion(q61Fill, ["detailed", "wrong"])).toEqual({ earnedPoints: 2, fullyCorrect: false, answered: true });
    expect(scoreTimedQuestion(q61Fill, ["wrong", "correct"])).toEqual({ earnedPoints: 2, fullyCorrect: false, answered: true });
    expect(scoreTimedQuestion(q61Fill, ["specific", "correct"])).toEqual({ earnedPoints: 4, fullyCorrect: true, answered: true });
  });

  it("Q61 with only one blank answered counts as answered", () => {
    expect(scoreTimedQuestion(q61Fill, ["", "correct"]).answered).toBe(true);
    expect(scoreTimedQuestion(q61Fill, ["", ""]).answered).toBe(false);
  });

  it("a fill-in with no per-blank metadata falls back to the flat answer list", () => {
    const noMeta = { ...spellingFill, metadata: {} };
    expect(scoreTimedQuestion(noMeta, ["triumph"]).fullyCorrect).toBe(true);
    expect(scoreTimedQuestion(noMeta, ["horror"]).fullyCorrect).toBe(false);
  });

  it("the stem marker splits into segments (one marker per blank)", () => {
    const stem = `her moment of ${FILL_BLANK_MARKER}, a reward for years of ${FILL_BLANK_MARKER}`;
    const { segments, blankCount } = parseFillBlanks(stem);
    expect(blankCount).toBe(2);
    expect(segments).toHaveLength(3);
    expect(segments[0]).toBe("her moment of ");
  });

  it("metadata blanks are validated (missing answers or points are rejected)", () => {
    expect(fillBlanksFromMetadata({ blanks: [{ hint: "x", points: 2, answers: [] }] })).toBeNull();
    expect(fillBlanksFromMetadata({ blanks: [{ hint: "x", answers: ["a"] }] })).toBeNull();
    expect(fillBlanksFromMetadata({})).toBeNull();
  });
});

describe("timed-exam scoring: single-choice with two acceptable answers (Q35, Wei 2026-12-12)", () => {
  // 0168 Q35: "Elephants are forced into a life of slavery __35__ they are
  // tamed." (A) once (B) in the meantime (C) while (D) since. Wei decided
  // 「AC都給對」 — the student picks ONE option; either A or C is correct.
  // Stored exactly like any single-choice question, except the answer
  // array holds BOTH acceptable option texts. No code change was needed:
  // the single-choice scorer has always checked the whole answer list.
  const q35 = {
    type: "single",
    points: 1,
    answer: ["once", "while"],
    options: ["once", "in the meantime", "while", "since"],
    metadata: { paperNumber: "0168", paper: "Mazu Pilgrimage" },
  };

  it("scores correct on A (once)", () => {
    expect(scoreTimedQuestion(q35, ["once"])).toEqual({ earnedPoints: 1, fullyCorrect: true, answered: true });
  });

  it("scores correct on C (while)", () => {
    expect(scoreTimedQuestion(q35, ["while"])).toEqual({ earnedPoints: 1, fullyCorrect: true, answered: true });
  });

  it("scores wrong on B and D", () => {
    expect(scoreTimedQuestion(q35, ["in the meantime"]).fullyCorrect).toBe(false);
    expect(scoreTimedQuestion(q35, ["since"]).fullyCorrect).toBe(false);
  });

  it("an unanswered Q35 is unanswered, never skipped", () => {
    expect(scoreTimedQuestion(q35, undefined).answered).toBe(false);
  });
});

describe("timed-exam scoring: translation is never auto-scored", () => {
  it("earnedPoints is always 0; answered only when text was typed", () => {
    expect(scoreTimedQuestion(translationQ, ["Some translation."])).toEqual({ earnedPoints: 0, fullyCorrect: false, answered: true });
    expect(scoreTimedQuestion(translationQ, ["   "]).answered).toBe(false);
    expect(scoreTimedQuestion(translationQ, undefined).answered).toBe(false);
  });

  it("max points default to 4 when metadata has none", () => {
    expect(translationMaxPoints(translationQ)).toBe(4);
    expect(translationMaxPoints({ type: "translation", metadata: {} })).toBe(4);
    expect(translationMaxPoints({ type: "translation", metadata: { maxPoints: 2 } })).toBe(2);
  });

  it("the reference answer comes from metadata, falling back to explanation", () => {
    expect(translationReferenceAnswer(translationQ)).toContain("The longer people stay");
    expect(translationReferenceAnswer({ type: "translation", metadata: {} }, "fallback text")).toBe("fallback text");
  });
});

describe("translation judgment validation (Wei 2026-12-12)", () => {
  it("passes a complete judgment through (score, reason, 評語， 錯字， 建議）", () => {
    const content = validateTranslationJudgment(
      {
        score: 3.5,
        reason: "意思大抵正確，但漏了 extra 這個關鍵字。",
        comment: "整體流暢，意思掌握得不錯，只差一個細節。",
        wrongWords: [{ written: "recieve", correct: "receive" }],
        suggestions: ["「more likely they are to」後面要接動詞原形，你寫的 buy 是對的。"],
      },
      4,
    );
    expect(content).not.toBeNull();
    expect(content?.score).toBe(3.5);
    expect(content?.comment).toContain("整體流暢");
    expect(content?.wrongWords).toEqual([{ written: "recieve", correct: "receive" }]);
    expect(content?.suggestions).toHaveLength(1);
  });

  it("rounds the score to 0.5-point steps and clamps it to [0, maxPoints]", () => {
    expect(validateTranslationJudgment({ score: 3.7, reason: "x" }, 4)?.score).toBe(3.5);
    expect(validateTranslationJudgment({ score: 4.6, reason: "x" }, 4)?.score).toBe(4);
    expect(validateTranslationJudgment({ score: -1, reason: "x" }, 4)?.score).toBe(0);
  });

  it("rejects a judgment with no usable score or reason (never a made-up score)", () => {
    expect(validateTranslationJudgment({ reason: "x" }, 4)).toBeNull();
    expect(validateTranslationJudgment({ score: 3, reason: "  " }, 4)).toBeNull();
    expect(validateTranslationJudgment("not json", 4)).toBeNull();
    expect(validateTranslationJudgment(null, 4)).toBeNull();
  });

  it("drops malformed 錯字 / 建議 entries instead of keeping them", () => {
    const content = validateTranslationJudgment(
      { score: 4, reason: "x", wrongWords: [{ written: "a" }, "nope", { written: "b", correct: "c" }], suggestions: ["good", "  ", 42] },
      4,
    );
    expect(content?.wrongWords).toEqual([{ written: "b", correct: "c" }]);
    expect(content?.suggestions).toEqual(["good"]);
  });

  it("parses JSON even when the reply has surrounding text", () => {
    expect(parseJudgmentJson('{"score": 3, "reason": "ok"}')).toEqual({ score: 3, reason: "ok" });
    expect(parseJudgmentJson('Here it is:\n{"score": 2.5, "reason": "ok"}\nDone.')).toEqual({ score: 2.5, reason: "ok" });
    expect(parseJudgmentJson("no json here")).toBeNull();
  });
});

describe("judgeTranslation with an injected AI call (Wei 2026-12-12)", () => {
  const base = {
    questionId: "q-translation-1",
    questionStem: "待在便利商店的時間越長，越可能多買零食。",
    referenceAnswer: "The longer people stay in a convenience store, the more likely they are to buy extra snacks.",
    maxPoints: 4,
    userId: "user-1",
  };

  it("a differently-worded but same-meaning translation scores full", async () => {
    const aiCall = vi.fn(async () => ({
      text: JSON.stringify({
        score: 4,
        reason: "意思與參考答案相同，只是換了說法。",
        comment: "意思完全正確，寫法自然。",
        wrongWords: [],
        suggestions: ["你寫的「the more time people spend in a convenience store」很好，意思和參考答案的 the longer people stay 相同，繼續這樣用自己的話寫。"],
      }),
    }));
    const result = await judgeTranslation({
      ...base,
      studentAnswer: "The more time people spend in a convenience store, the more likely they are to buy extra snacks.",
      aiCall,
    });
    expect(result.status).toBe("judged");
    expect(result.score).toBe(4);
    expect(result.comment).toContain("意思完全正確");
  });

  it("a partially-wrong translation loses only part of the points", async () => {
    const aiCall = vi.fn(async () => ({
      text: JSON.stringify({
        score: 2.5,
        reason: "漏了 extra 這個關鍵字，more likely 的意思也寫弱了。",
        comment: "大方向對，但少了一個關鍵細節，意思不完整。",
        wrongWords: [{ written: "recieve", correct: "receive" }],
        suggestions: ["你寫的「they will buy snacks」漏了 extra，參考答案是 buy extra snacks，記得把「額外」這個意思寫出來。"],
      }),
    }));
    const result = await judgeTranslation({ ...base, studentAnswer: "The longer people stay in a convenience store, the more likely they recieve snacks.", aiCall });
    expect(result.status).toBe("judged");
    expect(result.score).toBe(2.5);
    expect(result.wrongWords).toEqual([{ written: "recieve", correct: "receive" }]);
    // The suggestions are specific to what THIS student wrote — not generic.
    expect(result.suggestions[0]).toContain("they will buy snacks");
    expect(result.suggestions[0]).toContain("extra");
  });

  it("a completely wrong translation scores 0", async () => {
    const aiCall = vi.fn(async () => ({
      text: JSON.stringify({
        score: 0,
        reason: "意思完全錯誤，和參考答案無關。",
        comment: "這題的意思完全走偏了，請重新對照參考答案。",
        wrongWords: [],
        suggestions: ["你寫的句子在說另一件事，先把「待得越久、越可能多買」這個因果關係寫出來。"],
      }),
    }));
    const result = await judgeTranslation({ ...base, studentAnswer: "I like to eat snacks at home.", aiCall });
    expect(result.status).toBe("judged");
    expect(result.score).toBe(0);
  });

  it("personalized suggestions are passed through verbatim (never generic tips)", async () => {
    const suggestion = "你寫的「more likely they are to」後面接了 buy extra snacks，這個結構是對的；下次遇到 the longer…the more… 句型，記得兩邊都要用比較級。";
    const aiCall = vi.fn(async () => ({
      text: JSON.stringify({ score: 4, reason: "意思正確。", comment: "很好。", wrongWords: [], suggestions: [suggestion] }),
    }));
    const result = await judgeTranslation({ ...base, studentAnswer: "The longer people stay in a convenience store, the more likely they are to buy extra snacks.", aiCall });
    expect(result.suggestions).toEqual([suggestion]);
    expect(result.suggestions[0]).toContain("more likely they are to");
  });

  it("an AI failure falls back to no-score self-comparison (never an invented score)", async () => {
    const aiCall = vi.fn(async () => {
      throw new Error("network down");
    });
    const result = await judgeTranslation({ ...base, studentAnswer: "The longer people stay in a convenience store, the more likely they are to buy extra snacks.", aiCall });
    expect(result.status).toBe("unjudged");
    expect(result.score).toBeNull();
    expect(result.reason).toBeNull();
    expect(result.comment).toBeNull();
    expect(result.suggestions).toEqual([]);
    expect(result.referenceAnswer).toBe(base.referenceAnswer);
  });

  it("an unusable AI reply (no score) also falls back to unjudged", async () => {
    const aiCall = vi.fn(async () => ({ text: '{"reason": "no score here"}' }));
    const result = await judgeTranslation({ ...base, studentAnswer: "Some translation.", aiCall });
    expect(result.status).toBe("unjudged");
    expect(result.score).toBeNull();
  });

  it("a blank translation is unanswered and never calls the AI", async () => {
    const aiCall = vi.fn(async () => ({ text: "{}" }));
    const result = await judgeTranslation({ ...base, studentAnswer: "   ", aiCall });
    expect(result.status).toBe("unanswered");
    expect(aiCall).not.toHaveBeenCalled();
  });

  it("a missing reference answer never calls the AI", async () => {
    const aiCall = vi.fn(async () => ({ text: "{}" }));
    const result = await judgeTranslation({ ...base, referenceAnswer: "", studentAnswer: "Some translation.", aiCall });
    expect(result.status).toBe("unjudged");
    expect(aiCall).not.toHaveBeenCalled();
  });
});

describe("exam-hub routes: the new types are wired through (Wei 2026-12-12)", () => {
  it("timed-attempt scores through the shared scorer and returns translations for judging", () => {
    expect(hubRoutes).toContain("scoreTimedQuestion(question, body.answers[question.id])");
    expect(hubRoutes).toContain("question.type === \"translation\"");
    expect(hubRoutes).toContain("translations, translationTotal");
  });

  it("the questions endpoint sends pickCount for multi-select and hint-only blanks for fill-in (never answers)", () => {
    expect(hubRoutes).toContain("pickCount");
    expect(hubRoutes).toContain("fillBlanksFromMetadata(meta)?.map((blank) => ({ hint: blank.hint, points: blank.points }))");
  });

  it("a dedicated timed-judge endpoint exists, counts against the ask-AI quota, and never charges Nova", () => {
    expect(hubRoutes).toContain('"/exam-hubs/:id/timed-judge"');
    expect(hubRoutes).toContain("consumeFeature(user.userId, AI_SOLUTION_FEATURE, 1, `translation-judge:${body.sessionId}:${item.questionId}`, { chargeNova: false })");
    expect(hubRoutes).toContain("translationJudgments");
    expect(hubRoutes).toContain("combinedScore");
  });

  it("judging is idempotent: already-judged questions are returned from storage, not re-judged", () => {
    expect(hubRoutes).toContain('if (existing?.status === "judged") { judgments.push(existing); continue; }');
  });

  it("a quota failure on one question marks only that question unjudged (never the whole endpoint)", () => {
    expect(hubRoutes).toContain("judgments.push(unjudged(item.questionId, studentAnswer, referenceAnswer, maxPoints));");
  });
});

describe("exam-hub page: the new types render and the translation review is its own section", () => {
  it("multi-select renders as toggles with a pick count and the 全對才給分 rule", () => {
    expect(hubPage).toContain("question.type === \"multiple\"");
    expect(hubPage).toContain("多選題・請選出");
    expect(hubPage).toContain("全對才給分");
    expect(hubPage).toContain("已選");
    expect(hubPage).toContain("aria-pressed={isSelected}");
  });

  it("fill-in renders inline inputs with the paper's letter hint as placeholder", () => {
    expect(hubPage).toContain("FILL_BLANK_MARKER");
    expect(hubPage).toContain("填空題・在空格內填入單字");
    expect(hubPage).toContain("question.blanks?.[index]?.hint");
  });

  it("translation renders a textarea labelled as AI-judged on meaning", () => {
    expect(hubPage).toContain("question.type === \"translation\"");
    expect(hubPage).toContain("翻譯題・AI 依意思評分");
    expect(hubPage).toContain("可以用自己的話寫，意思相近就算對");
  });

  it("the result has a dedicated 翻譯批改 section with score, 評語， 錯字， and 專屬化建議", () => {
    expect(hubPage).toContain("翻譯批改");
    expect(hubPage).toContain("TranslationReviewSection");
    expect(hubPage).toContain("評語");
    expect(hubPage).toContain("錯字");
    expect(hubPage).toContain("專屬化建議");
    expect(hubPage).toContain("官方參考答案");
    expect(hubPage).toContain("得分 {item.score} / {item.maxPoints} 分");
  });

  it("while judging, the section shows an honest 翻譯評分中 state — never a fake score", () => {
    expect(hubPage).toContain("翻譯評分中…請稍候。");
    expect(hubPage).toContain('status === "judging"');
  });

  it("an unjudged translation shows 未評分 / 請自行對照 with no score and a retry", () => {
    expect(hubPage).toContain("未評分・請自行對照下方參考答案。");
    expect(hubPage).toContain("重新評分翻譯");
  });

  it("the combined total only shows when every translation is judged", () => {
    expect(hubPage).toContain("總分（含翻譯）");
    expect(hubPage).toContain("allTranslationsJudged");
    expect(hubPage).toContain("有翻譯題未評分，總分不含翻譯題");
  });

  it("untouched new-type questions count as unanswered (the shared hasAnswer covers arrays)", () => {
    expect(hubPage).toContain("if (Array.isArray(value)) return value.some((item) => item.trim() !== \"\");");
  });
});

describe("exam-prep: new types are handled defensively", () => {
  it("translation questions are filtered out of quiz creation (never marked wrong)", () => {
    expect(prepRoutes).toContain('if (question.type === "translation") return false;');
  });

  it("the mastery + flow modes render multi-select toggles and a fill-in input", () => {
    expect(prepPage).toContain("ExamPrepAnswerControls");
    expect(prepPage).toContain("question.type === \"multiple\"");
    expect(prepPage).toContain("question.type === \"fill\"");
    expect(prepPage).toContain("翻譯題由 AI 依意思評分，請到限時段考作答。");
  });
});

describe("translation judging: generic wording only (no model/provider names student-facing)", () => {
  it("the judging prompt tells the AI not to mention any model or provider", () => {
    expect(judgingModule).toContain("不要提到任何模型或 AI 供應商名稱");
    expect(judgingModule).toContain("TRANSLATION_JUDGING_FEATURE");
  });

  it("the judgment prompt scores on meaning, in 0.5-point steps", () => {
    expect(judgingModule).toContain("只依「意思」評分");
    expect(judgingModule).toContain("扣 0.5 分");
    expect(judgingModule).toContain("意思與參考答案相同或相近");
  });
});

describe("timed-exam scoring: free-point question 送分 (Q88, Wei 2026-12-12)", () => {
  // 0170 Q88: 'Which of the following is closest in meaning to "concurred"
  // in this passage?' (A) confused (B) agreed (C) questioned (D) declined.
  // The paper's key marks it 送分 with no letter; Wei delegated the correct
  // answer B "agreed" ("concur" = agree) and ordered it back in. It is
  // stored as a normal single-choice question with metadata.freePoint: true.
  const q88 = {
    type: "single",
    points: 1,
    answer: ["agreed"],
    options: ["confused", "agreed", "questioned", "declined"],
    metadata: { freePoint: true, paperNumber: "111-1", paper: "高三 英文 練習題1" },
  };
  const q87Normal = {
    type: "single",
    points: 1,
    answer: ["agreed"],
    options: ["confused", "agreed", "questioned", "declined"],
    metadata: { paperNumber: "111-1", paper: "高三 英文 練習題1" },
  };

  it("awards the point when the student picks the decided answer", () => {
    const result = scoreTimedQuestion(q88, "agreed");
    expect(result.earnedPoints).toBe(1);
    expect(result.fullyCorrect).toBe(true);
  });

  it("awards the point even when the student picks a wrong option", () => {
    expect(scoreTimedQuestion(q88, "confused").earnedPoints).toBe(1);
    expect(scoreTimedQuestion(q88, "declined").earnedPoints).toBe(1);
  });

  it("awards the point even when the student leaves it blank or skips it", () => {
    expect(scoreTimedQuestion(q88, undefined).earnedPoints).toBe(1);
    expect(scoreTimedQuestion(q88, "").earnedPoints).toBe(1);
  });

  it("does not change scoring for a normal single-choice question", () => {
    expect(scoreTimedQuestion(q87Normal, "confused").earnedPoints).toBe(0);
    expect(scoreTimedQuestion(q87Normal, "agreed").earnedPoints).toBe(1);
    expect(scoreTimedQuestion(q87Normal, undefined).earnedPoints).toBe(0);
  });

  it("the 0170 SQL stores Q88 as a free-point single with answer 'agreed'", () => {
    const sql0170 = read("drizzle/0170_minglun_111_1_english_final.sql");
    expect(sql0170).toContain('"freePoint": true');
    expect(sql0170).toContain("此題送分");
    expect(sql0170.match(/INSERT INTO questions /g)?.length).toBe(88);
  });
});

describe("timed exam: word bank display + free-point settlement (Wei 2026-12-12)", () => {
  it("the questions endpoint sends the word bank for fill-in questions that have one (never the answers)", () => {
    expect(hubRoutes).toContain("wordBank");
    expect(hubRoutes).toContain("meta.wordBank");
    expect(hubRoutes).toContain("Display only — the accepted answers are NEVER sent to the client");
  });

  it("the fill-in renderer shows the 單字庫 above the blanks when the question has one", () => {
    expect(hubPage).toContain("單字庫");
    expect(hubPage).toContain("question.wordBank");
  });

  it("the timed-attempt response lists free-point questions for the result card", () => {
    expect(hubRoutes).toContain("freePoints");
    expect(hubRoutes).toContain("freePoint === true");
  });

  it("the result card shows 此題送分 with the decided answer", () => {
    expect(hubPage).toContain("此題送分");
    expect(hubPage).toContain("timedResult.freePoints");
    expect(hubPage).toContain("正確答案");
  });

  it("the 0170 SQL carries a word bank on all 30 fill-in questions", () => {
    const sql0170 = read("drizzle/0170_minglun_111_1_english_final.sql");
    expect(sql0170.match(/"wordBank": \[/g)?.length).toBe(30);
  });
});
