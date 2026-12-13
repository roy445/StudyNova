// Timed-exam scoring for the new question types (Wei 2026-12-12).
// Pure functions: no DB, no AI — unit-tested in tests/exam-question-types.test.ts.
//
// Rules (from the paper's own marking):
// - "multiple": correct ONLY when the selected set exactly equals the
//   correct set (全對才給分）. Order does not matter; duplicates do not count.
// - "fill": case-insensitive, whitespace-trimmed; each blank is scored
//   separately against its own list of accepted answers; a blank is worth
//   its own points (Q61: 2 blanks × 2 points).
// - "translation": NEVER auto-scored here — it is AI-judged on meaning by
//   src/server/translation-judging.ts. This scorer only reports whether the
//   student wrote anything (for answered/unanswered counts).
// - "single" (and any unknown choice type): the old rule — one string that
//   must match one expected answer, case-insensitive.

import { FILL_BLANK_MARKER } from "@/lib/question-types";

export type FillBlank = { hint: string; points: number; answers: string[] };

export function normalizeFillAnswer(value: string): string {
  return value.trim().toLocaleLowerCase("en-US").replace(/\s+/g, " ");
}

/** Split a stem on the blank marker. segments.length - 1 is the blank count. */
export function parseFillBlanks(stem: string): { segments: string[]; blankCount: number } {
  const segments = stem.split(FILL_BLANK_MARKER);
  return { segments, blankCount: segments.length - 1 };
}

/**
 * Read per-blank data from question.metadata.blanks:
 * [{ hint, points, answers: string[] }]. Returns null when the data is
 * missing or malformed — the caller then falls back to the flat answer
 * list (single blank only) instead of crashing.
 */
export function fillBlanksFromMetadata(metadata: unknown): FillBlank[] | null {
  if (!metadata || typeof metadata !== "object") return null;
  const blanks = (metadata as Record<string, unknown>).blanks;
  if (!Array.isArray(blanks) || !blanks.length) return null;
  const parsed: FillBlank[] = [];
  for (const raw of blanks) {
    if (!raw || typeof raw !== "object") return null;
    const rec = raw as Record<string, unknown>;
    const answers = Array.isArray(rec.answers)
      ? rec.answers.map((a) => normalizeFillAnswer(String(a ?? ""))).filter(Boolean)
      : [];
    const points = Number(rec.points);
    if (!answers.length || !Number.isFinite(points) || points < 0) return null;
    parsed.push({ hint: typeof rec.hint === "string" ? rec.hint : "", points, answers });
  }
  return parsed;
}

export type TimedQuestionInput = {
  type: string;
  points?: number | null;
  answer?: string[];
  options?: string[];
  metadata?: Record<string, unknown> | null;
};

export type TimedScore = { earnedPoints: number; fullyCorrect: boolean; answered: boolean };

export function scoreTimedQuestion(
  question: TimedQuestionInput,
  response: string | string[] | undefined,
): TimedScore {
  const points = question.points || 0;
  const norm = (v: string) => v.trim().toLocaleLowerCase();

  // Free point (送分, Wei 2026-12-12): a question whose metadata marks it
  // freePoint is always awarded its full points, whatever the student
  // answered (including blank or skipped). Only Q88 (0170) uses this —
  // the key marks it 送分 with no letter, and Wei delegated the correct
  // answer B "agreed". No other question's scoring changes.
  if (question.metadata?.freePoint === true) {
    return { earnedPoints: points, fullyCorrect: true, answered: true };
  }

  if (question.type === "translation") {
    const text = Array.isArray(response) ? response.join(" ") : (response ?? "");
    return { earnedPoints: 0, fullyCorrect: false, answered: Boolean(text.trim()) };
  }

  // Essay (作文, GSAT 2026-12-13): never auto-scored — there is no model
  // answer, only the scoring guide's rubric (shown with the result for
  // self-review). Points are 0 and the question is excluded from the auto
  // total by the timed-attempt handler, like translations.
  if (question.type === "essay") {
    const text = Array.isArray(response) ? response.join(" ") : (response ?? "");
    return { earnedPoints: 0, fullyCorrect: false, answered: Boolean(text.trim()) };
  }

  if (question.type === "multiple") {
    const got = (Array.isArray(response) ? response : response ? [response] : [])
      .map(norm)
      .filter(Boolean);
    const expected = [...new Set((question.answer ?? []).map(norm).filter(Boolean))].sort();
    const actual = [...new Set(got)].sort();
    const correct =
      expected.length > 0 &&
      actual.length === expected.length &&
      actual.every((v, i) => v === expected[i]);
    return { earnedPoints: correct ? points : 0, fullyCorrect: correct, answered: actual.length > 0 };
  }

  if (question.type === "fill") {
    const blanks = fillBlanksFromMetadata(question.metadata);
    const got = Array.isArray(response) ? response : response !== undefined ? [response] : [];
    if (!blanks) {
      // No per-blank data: fall back to the flat answer list (single blank).
      const typed = normalizeFillAnswer(got[0] ?? "");
      const expected = (question.answer ?? []).map(normalizeFillAnswer).filter(Boolean);
      const correct = Boolean(typed) && expected.includes(typed);
      return { earnedPoints: correct ? points : 0, fullyCorrect: correct, answered: Boolean(typed) };
    }
    let earned = 0;
    let allCorrect = true;
    let anyAnswered = false;
    blanks.forEach((blank, i) => {
      const typed = normalizeFillAnswer(got[i] ?? "");
      if (typed) anyAnswered = true;
      if (typed && blank.answers.includes(typed)) earned += blank.points;
      else allCorrect = false;
    });
    return { earnedPoints: earned, fullyCorrect: allCorrect && blanks.length > 0, answered: anyAnswered };
  }

  // "single" (and any unknown choice type): one string, must match one
  // expected answer — the rule the timed exam has always used.
  const actual = Array.isArray(response) ? (response[0] ?? "") : (response ?? "");
  const expected = (question.answer ?? []).map(norm).filter(Boolean);
  const correct = Boolean(actual.trim()) && expected.includes(norm(actual));
  return { earnedPoints: correct ? points : 0, fullyCorrect: correct, answered: Boolean(actual.trim()) };
}

/** The scale the AI judges a translation on. The paper gives 4 points per translation. */
export function translationMaxPoints(question: TimedQuestionInput): number {
  const raw = question.metadata?.maxPoints;
  const value = typeof raw === "number" ? raw : Number(raw);
  return Number.isFinite(value) && value > 0 ? value : 4;
}

/** The scale the paper gives an essay. GSAT English essays are 20 points. */
export function essayMaxPoints(question: TimedQuestionInput): number {
  const raw = question.metadata?.maxPoints;
  const value = typeof raw === "number" ? raw : Number(raw);
  return Number.isFinite(value) && value > 0 ? value : 20;
}

/**
 * The essay's scoring rubric, quoted from the paper's scoring guide.
 * Canonical store is metadata.rubric; empty when the guide gives none.
 * Never invented — the result shows this text for self-review only.
 */
export function essayRubric(question: TimedQuestionInput): string {
  const ref = question.metadata?.rubric;
  if (typeof ref === "string" && ref.trim()) return ref.trim();
  return "";
}

/**
 * The official reference answer for a translation question, from the
 * paper's answer key. Canonical store is metadata.referenceAnswer; the
 * explanation column is the fallback (the import writes the same text
 * into both). Never invented — empty when the key has no answer.
 */
export function translationReferenceAnswer(
  question: TimedQuestionInput,
  explanation?: string,
): string {
  const ref = question.metadata?.referenceAnswer;
  if (typeof ref === "string" && ref.trim()) return ref.trim();
  return (explanation ?? "").trim();
}
