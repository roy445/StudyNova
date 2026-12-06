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
