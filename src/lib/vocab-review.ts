import type { ReviewRating } from "@/server/review-scheduler";

/** One row of FSRS review state for a vocabulary item, as served by the progress endpoints. */
export type VocabReviewProgress = {
  dueAt: string | null;
  state: string;
  reps: number;
  lapses: number;
  lastRating: string;
  lastReviewedAt: string | null;
};

/**
 * Map a flashcard answer to an FSRS rating. An explicit self-rating wins;
 * otherwise a correct answer is "good" and a wrong one is "again".
 * Shared by the daily-words route and the exam-vocabulary review endpoint so
 * both schedulers agree on what an answer means.
 */
export function ratingForVocabAnswer(correct: boolean, selfRating?: ReviewRating | null): ReviewRating {
  if (selfRating) return selfRating;
  return correct ? "good" : "again";
}

/**
 * Order flashcard items due-first by their FSRS due date. Items never
 * reviewed count as due now; overdue items come first, then never-reviewed,
 * then not-yet-due items ordered by due date. Stable for equal due dates so
 * the original set order is kept as a tie-break.
 */
export function sortVocabItemsByDue<T extends { id: string }>(
  items: readonly T[],
  progress: Record<string, VocabReviewProgress | undefined>,
  now = new Date(),
): T[] {
  const nowMs = now.getTime();
  const dueMs = (id: string): number => {
    const raw = progress[id]?.dueAt;
    const parsed = raw ? new Date(raw).getTime() : Number.NaN;
    return Number.isFinite(parsed) ? parsed : nowMs;
  };
  return items
    .map((item, index) => ({ item, index, due: dueMs(item.id) }))
    .sort((a, b) => a.due - b.due || a.index - b.index)
    .map(({ item }) => item);
}

/* --- Cloze (fill-in-the-blank) question builder --- */

export type ClozeOptionKind = "word" | "meaning";

export type ClozeSourceItem = {
  id: string;
  word: string;
  meaning: string;
  example: string;
  exampleZh?: string;
  partOfSpeech?: string;
  /** Words the student confuses this one with; used as distractors first. */
  confusions?: string[];
  synonyms?: string[];
};

export type ClozeQuestion = {
  itemId: string;
  word: string;
  meaning: string;
  kind: ClozeOptionKind;
  /** Example sentence with the word replaced by CLOZE_BLANK. */
  sentence: string;
  sentenceZh: string;
  options: string[];
  answerIndex: number;
  answer: string;
};

export const CLOZE_BLANK = "＿＿＿＿";
export const CLOZE_OPTION_COUNT = 4;

type Rng = () => number;

function escapeRegExp(value: string) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/**
 * Blank the word inside its example sentence. Matches the first whole-word,
 * case-insensitive occurrence (a multi-word phrase matches literally).
 * Returns null when the sentence is empty or does not contain the word, so
 * the caller can skip that item instead of showing a cloze with no blank.
 */
export function blankWordInSentence(sentence: string, word: string): string | null {
  const text = String(sentence ?? "").trim();
  const target = String(word ?? "").trim();
  if (!text || !target) return null;
  const pattern = new RegExp(`\\b${escapeRegExp(target)}\\b`, "i");
  if (!pattern.test(text)) return null;
  return text.replace(pattern, CLOZE_BLANK);
}

/** Fisher-Yates shuffle with an injectable rng so tests stay deterministic. */
export function shuffleWith<T>(items: readonly T[], rng: Rng = Math.random): T[] {
  const result = [...items];
  for (let i = result.length - 1; i > 0; i -= 1) {
    const j = Math.floor(rng() * (i + 1));
    [result[i], result[j]] = [result[j], result[i]];
  }
  return result;
}

function normalizeOption(value: string) {
  return String(value ?? "").normalize("NFKC").trim().toLocaleLowerCase();
}

/**
 * Pick up to `count` distractors from `candidates` (already priority-ordered):
 * de-duplicated case-insensitively, never equal to the correct option, and
 * never repeated within the returned list.
 */
export function pickDistractors(correct: string, candidates: readonly string[], count: number): string[] {
  const correctKey = normalizeOption(correct);
  const seen = new Set<string>([correctKey]);
  const picked: string[] = [];
  for (const candidate of candidates) {
    if (picked.length >= count) break;
    const text = String(candidate ?? "").trim();
    const key = normalizeOption(text);
    if (!text || seen.has(key)) continue;
    seen.add(key);
    picked.push(text);
  }
  return picked;
}

/**
 * Build one cloze question for an item: blank the word in its example
 * sentence and offer the correct option plus 3 distractors. Word-kind options
 * are English words (the item's confusions/synonyms first, then other words
 * from the set, same part of speech first); meaning-kind options are Chinese
 * meanings of other words from the set. Returns null when the item has no
 * blankable example, no correct option, or the pool cannot supply 3 distinct
 * distractors.
 */
export function buildClozeQuestion(
  item: ClozeSourceItem,
  pool: readonly ClozeSourceItem[],
  kind: ClozeOptionKind,
  rng: Rng = Math.random,
): ClozeQuestion | null {
  const sentence = blankWordInSentence(item.example, item.word);
  if (!sentence) return null;
  const correct = kind === "word" ? item.word : item.meaning;
  if (!String(correct ?? "").trim()) return null;
  const others = pool.filter((entry) => entry.id !== item.id);
  const samePos = others.filter((entry) => item.partOfSpeech && entry.partOfSpeech === item.partOfSpeech);
  const rest = others.filter((entry) => !(item.partOfSpeech && entry.partOfSpeech === item.partOfSpeech));
  const candidates =
    kind === "word"
      ? [...(item.confusions ?? []), ...(item.synonyms ?? []), ...samePos.map((entry) => entry.word), ...rest.map((entry) => entry.word)]
      : [...samePos.map((entry) => entry.meaning), ...rest.map((entry) => entry.meaning)];
  const distractors = pickDistractors(correct, candidates, CLOZE_OPTION_COUNT - 1);
  if (distractors.length < CLOZE_OPTION_COUNT - 1) return null;
  const options = shuffleWith([correct, ...distractors], rng);
  const answerIndex = options.findIndex((option) => normalizeOption(option) === normalizeOption(correct));
  return { itemId: item.id, word: item.word, meaning: item.meaning, kind, sentence, sentenceZh: item.exampleZh ?? "", options, answerIndex, answer: correct };
}

/**
 * Build a cloze queue for a list of items. Kinds alternate word/meaning down
 * the list so one drill covers both cloze types; items that cannot form a
 * question are skipped. Pass a seeded rng in tests.
 */
export function buildClozeQuestions(
  items: readonly ClozeSourceItem[],
  pool: readonly ClozeSourceItem[],
  rng: Rng = Math.random,
): ClozeQuestion[] {
  const questions: ClozeQuestion[] = [];
  for (const item of items) {
    // Alternate by built-question count (not input index) so a skipped item
    // does not break the word/meaning alternation of the queue.
    const question = buildClozeQuestion(item, pool, questions.length % 2 === 0 ? "word" : "meaning", rng);
    if (question) questions.push(question);
  }
  return questions;
}

/**
 * Ids of the words a student should drill in Mistakes mode: anything whose
 * last FSRS rating was "again" (currently failing) or which has ever lapsed,
 * plus any ids the current session just got wrong (the fallback when the
 * persisted progress fetch failed or is still loading).
 */
export function mistakeItemIds(
  progress: Record<string, VocabReviewProgress | undefined>,
  sessionWrongIds: readonly string[] = [],
): string[] {
  const ids = new Set<string>(sessionWrongIds);
  for (const [id, entry] of Object.entries(progress)) {
    if (!entry) continue;
    if (entry.lastRating === "again" || entry.lapses > 0) ids.add(id);
  }
  return [...ids];
}

/* --- Timed mock-exam helpers (pure, so they are unit-testable) --- */

/** One cloze question per 30 seconds, matching the quiz default pace. */
export const EXAM_SECONDS_PER_QUESTION = 30;

export function examDurationSec(questionCount: number): number {
  return Math.max(60, Math.round(questionCount) * EXAM_SECONDS_PER_QUESTION);
}

export function remainingSeconds(deadlineMs: number, nowMs: number): number {
  return Math.max(0, Math.ceil((deadlineMs - nowMs) / 1000));
}

export function formatExamCountdown(totalSeconds: number): string {
  const total = Math.max(0, Math.floor(totalSeconds));
  const minutes = Math.floor(total / 60);
  const seconds = total % 60;
  return `${String(minutes).padStart(2, "0")}:${String(seconds).padStart(2, "0")}`;
}

/** Same 0-100 score scale as the quiz submit path (one decimal place). */
export function scoreExam(correct: number, total: number): { correct: number; total: number; score: number } {
  const safeTotal = Math.max(0, Math.floor(total));
  const safeCorrect = Math.min(safeTotal, Math.max(0, Math.floor(correct)));
  return { correct: safeCorrect, total: safeTotal, score: safeTotal ? Math.round((safeCorrect / safeTotal) * 1000) / 10 : 0 };
}
