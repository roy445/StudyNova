// AI judging for translation questions (Wei 2026-12-12).
// The student writes their translation in their own words; the AI judges
// MEANING against the official reference answer from Wei's answer key —
// never the wording. Full marks when the direction and meaning are similar
// or the same, even when the words differ. Each missing key meaning, each
// mistranslated key word, and each meaning-changing grammar error deducts
// 0.5 points. Scores run in 0.5-point steps (each translation is worth 4).
//
// The judgment also returns, in Traditional Chinese: a short reason, an
// overall 評語， the specific 錯字 (each with its correct form), and
// 專屬化建議 — suggestions tied to what THIS student actually wrote,
// never generic tips. Student-facing text never mentions a model or
// provider name.
//
// Failure is explicit, never invented: when the AI call fails, or the
// reply is unusable, the judgment is "unjudged" with no score and no
// feedback — the result page then shows the reference answer with
// 未評分 / 請自行對照.

import { runAi } from "./ai";

export const TRANSLATION_JUDGING_FEATURE = "translation_judging" as const;

export type TranslationWrongWord = { written: string; correct: string };

export type TranslationJudgmentStatus = "judged" | "unjudged" | "unanswered";

export type TranslationJudgment = {
  questionId: string;
  studentAnswer: string;
  referenceAnswer: string;
  maxPoints: number;
  score: number | null;
  reason: string | null;
  comment: string | null;
  wrongWords: TranslationWrongWord[];
  suggestions: string[];
  status: TranslationJudgmentStatus;
};

export type TranslationJudgmentContent = {
  score: number;
  reason: string;
  comment: string;
  wrongWords: TranslationWrongWord[];
  suggestions: string[];
};

/**
 * Validate + normalize raw AI JSON. Returns null when the score or the
 * reason is unusable — the caller then falls back to 未評分, never a
 * made-up score. Score is clamped to [0, maxPoints] and rounded to the
 * nearest 0.5. Malformed 錯字 / 建議 entries are dropped, not kept.
 */
export function validateTranslationJudgment(
  raw: unknown,
  maxPoints: number,
): TranslationJudgmentContent | null {
  if (!raw || typeof raw !== "object") return null;
  const rec = raw as Record<string, unknown>;
  const scoreRaw = typeof rec.score === "number" ? rec.score : Number(rec.score);
  if (!Number.isFinite(scoreRaw)) return null;
  const score = Math.round(Math.min(Math.max(scoreRaw, 0), maxPoints) * 2) / 2;
  const reason = typeof rec.reason === "string" ? rec.reason.trim() : "";
  if (!reason) return null;
  const comment = typeof rec.comment === "string" ? rec.comment.trim() : "";
  const wrongWords: TranslationWrongWord[] = [];
  if (Array.isArray(rec.wrongWords)) {
    for (const item of rec.wrongWords) {
      if (!item || typeof item !== "object") continue;
      const w = item as Record<string, unknown>;
      const written = typeof w.written === "string" ? w.written.trim() : "";
      const correct = typeof w.correct === "string" ? w.correct.trim() : "";
      if (written && correct) wrongWords.push({ written, correct });
    }
  }
  const suggestions: string[] = [];
  if (Array.isArray(rec.suggestions)) {
    for (const item of rec.suggestions) {
      if (typeof item === "string" && item.trim()) suggestions.push(item.trim());
    }
  }
  return { score, reason, comment, wrongWords, suggestions };
}

/** Pull a JSON object out of an AI reply (JSON mode, with a tolerant fallback). */
export function parseJudgmentJson(text: string): unknown {
  const trimmed = text.trim();
  try {
    return JSON.parse(trimmed);
  } catch {
    const start = trimmed.indexOf("{");
    const end = trimmed.lastIndexOf("}");
    if (start < 0 || end <= start) return null;
    try {
      return JSON.parse(trimmed.slice(start, end + 1));
    } catch {
      return null;
    }
  }
}

export function translationJudgingPrompt(args: {
  questionStem: string;
  referenceAnswer: string;
  studentAnswer: string;
  maxPoints: number;
}): { system: string; user: string } {
  const system =
    "你是台灣高中英文老師，正在批改學生的英文翻譯。你只依「意思」評分，不依「用字是否和參考答案相同」。請用繁體中文回答，只輸出 JSON，不要輸出其他文字，也不要提到任何模型或 AI 供應商名稱。";
  const user = [
    "請批改以下翻譯題。",
    `題目：${args.questionStem}`,
    `官方參考答案：${args.referenceAnswer}`,
    `學生翻譯：${args.studentAnswer}`,
    `本題滿分：${args.maxPoints} 分。`,
    "評分規則：",
    "1. 意思與參考答案相同或相近（方向、重點都對），即使寫法不同，也給滿分。",
    "2. 每漏掉一個關鍵意思、翻錯一個關鍵字、或文法錯誤導致意思改變，扣 0.5 分。",
    "3. 意思完全錯誤或文不對題，給 0 分。",
    "4. 分數以 0.5 為單位，介於 0 到滿分之間。",
    "請輸出以下 JSON：",
    '{"score": 分數（數字）, "reason": "一句話說明為什麼是這個分數，哪裡對、哪裡錯", "comment": "一兩句話整體評語，好的地方和弱的地方", "wrongWords": [{"written": "學生寫錯的字", "correct": "正確的寫法"}], "suggestions": ["針對這位學生這次寫的翻譯的具體建議，引用他寫的句子或字，告訴他具體怎麼改、練哪個句型，不要給通用建議"]}',
    "沒有錯字時 wrongWords 為空陣列。suggestions 給 2 到 3 條，每條都要針對這次翻譯的具體內容。",
  ].join("\n");
  return { system, user };
}

type AiCall = (req: {
  feature: string;
  system?: string;
  parts: Array<{ kind: "text"; text: string }>;
  json?: boolean;
  temperature?: number;
  maxOutputTokens?: number;
  userId?: string | null;
}) => Promise<{ text: string }>;

/**
 * Judge one translation. `aiCall` is injectable for tests; by default it
 * is the site's own AI path (runAi — NVIDIA-backed with provider failover,
 * and every call is logged to ai_usage_logs under this feature).
 * Never throws: any failure returns an "unjudged" judgment.
 */
export async function judgeTranslation(args: {
  questionId: string;
  questionStem: string;
  referenceAnswer: string;
  studentAnswer: string;
  maxPoints: number;
  userId: string;
  aiCall?: AiCall;
}): Promise<TranslationJudgment> {
  const base = {
    questionId: args.questionId,
    studentAnswer: args.studentAnswer.trim(),
    referenceAnswer: args.referenceAnswer.trim(),
    maxPoints: args.maxPoints,
  };
  const empty: TranslationJudgment = {
    ...base,
    score: null,
    reason: null,
    comment: null,
    wrongWords: [],
    suggestions: [],
    status: "unjudged",
  };
  if (!base.studentAnswer) return { ...empty, status: "unanswered" };
  if (!base.referenceAnswer) return empty;
  try {
    const { system, user } = translationJudgingPrompt({
      questionStem: args.questionStem,
      referenceAnswer: base.referenceAnswer,
      studentAnswer: base.studentAnswer,
      maxPoints: base.maxPoints,
    });
    const call: AiCall =
      args.aiCall ??
      (async (req) => {
        const out = await runAi(req);
        return { text: out.text };
      });
    const out = await call({
      feature: TRANSLATION_JUDGING_FEATURE,
      system,
      parts: [{ kind: "text", text: user }],
      json: true,
      temperature: 0.1,
      maxOutputTokens: 1200,
      userId: args.userId,
    });
    const content = validateTranslationJudgment(parseJudgmentJson(out.text), base.maxPoints);
    if (!content) return empty;
    return { ...base, ...content, status: "judged" };
  } catch {
    return empty;
  }
}
