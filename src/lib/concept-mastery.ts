/**
 * Per-concept mastery display (Sift "echoes" generalization, display only).
 *
 * StudyNova already stores FSRS state per review item (`reviewItems`:
 * stability / difficulty / retrievability / reps / lapses). This module
 * aggregates those rows per `conceptId` into a 0-100 mastery score for
 * display. It creates no table and changes no schema.
 *
 * Honesty rules:
 * - Only items with `reps > 0` (actually reviewed at least once) count.
 *   Items never reviewed carry no evidence and are ignored.
 * - Concepts with no reviewed items are omitted entirely — never shown
 *   as 0 or any invented score.
 * - `retrievability` is the FSRS predicted recall probability, not a
 *   grade; the score discounts it by how much evidence backs it (reps),
 *   by lapses, and by stability, so one lucky review can never read as
 *   "mastered".
 */

export type ReviewItemMasteryInput = {
  conceptId: string | null;
  stability: number;
  difficulty: number;
  retrievability: number;
  reps: number;
  lapses: number;
  lastReviewedAt: string | Date | null;
};

export type ConceptMastery = {
  conceptId: string;
  /** 0-100 display score, derived only from reviewed items. */
  mastery: number;
  /** Number of reviewed items feeding this score. */
  itemCount: number;
  totalReps: number;
  totalLapses: number;
  /** Reps-weighted mean predicted recall, 0-1. */
  avgRetrievability: number;
  /** ISO timestamp of the most recent review, or null. */
  lastReviewedAt: string | null;
};

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}

/**
 * One reviewed item's 0-100 contribution.
 *
 * - `recall`: FSRS retrievability (0-1) as a 0-100 base.
 * - `evidence`: reps / (reps + 3); 0.25 after one rep, 0.5 after three,
 *   ~0.77 after ten. A single review caps the item well below its recall.
 * - `lapseFactor`: 1 / (1 + 0.5 * lapses); repeated forgetting drags the
 *   score down even when the latest recall looks fine.
 * - `durability`: stability (days) capped at 30; a small 0.90-1.00 factor
 *   rewarding memory that has already survived a while.
 */
export function itemMasteryScore(item: ReviewItemMasteryInput): number {
  const recall = clamp(item.retrievability, 0, 1) * 100;
  const reps = Math.max(0, item.reps);
  const lapses = Math.max(0, item.lapses);
  const evidence = reps / (reps + 3);
  const lapseFactor = 1 / (1 + 0.5 * lapses);
  const durability = clamp(item.stability, 0, 30) / 30;
  const score = recall * (0.55 + 0.45 * evidence) * lapseFactor * (0.9 + 0.1 * durability);
  return Math.round(clamp(score, 0, 100));
}

/** Plain-language band for a 0-100 mastery score. */
export function masteryLabel(mastery: number): string {
  if (mastery >= 80) return "紮實";
  if (mastery >= 60) return "穩定";
  if (mastery >= 40) return "進行中";
  return "需加強";
}

function toIso(value: string | Date | null): string | null {
  if (!value) return null;
  if (value instanceof Date) return Number.isNaN(value.getTime()) ? null : value.toISOString();
  const parsed = new Date(value);
  return Number.isNaN(parsed.getTime()) ? null : parsed.toISOString();
}

/**
 * Aggregate reviewed items into one mastery entry per concept.
 * Items with `reps <= 0` or a null `conceptId` are ignored. Returns
 * entries sorted weakest-first (most actionable on top). An empty input
 * returns an empty array — the caller renders an empty state, never
 * zero-filled scores.
 */
export function aggregateConceptMastery(items: ReviewItemMasteryInput[]): ConceptMastery[] {
  const groups = new Map<string, { scores: Array<{ score: number; weight: number }>; totalReps: number; totalLapses: number; retrievabilitySum: number; retrievabilityWeight: number; lastReviewedAt: string | null }>();
  for (const item of items) {
    if (!item.conceptId || item.reps <= 0) continue;
    const current = groups.get(item.conceptId) ?? { scores: [], totalReps: 0, totalLapses: 0, retrievabilitySum: 0, retrievabilityWeight: 0, lastReviewedAt: null };
    const weight = Math.max(1, item.reps);
    current.scores.push({ score: itemMasteryScore(item), weight });
    current.totalReps += item.reps;
    current.totalLapses += Math.max(0, item.lapses);
    current.retrievabilitySum += clamp(item.retrievability, 0, 1) * weight;
    current.retrievabilityWeight += weight;
    const reviewedAt = toIso(item.lastReviewedAt);
    if (reviewedAt && (!current.lastReviewedAt || reviewedAt > current.lastReviewedAt)) current.lastReviewedAt = reviewedAt;
    groups.set(item.conceptId, current);
  }
  return [...groups.entries()]
    .map(([conceptId, group]) => {
      const weightSum = group.scores.reduce((sum, entry) => sum + entry.weight, 0);
      const mastery = Math.round(group.scores.reduce((sum, entry) => sum + entry.score * entry.weight, 0) / Math.max(1, weightSum));
      return {
        conceptId,
        mastery: clamp(mastery, 0, 100),
        itemCount: group.scores.length,
        totalReps: group.totalReps,
        totalLapses: group.totalLapses,
        avgRetrievability: group.retrievabilityWeight > 0 ? group.retrievabilitySum / group.retrievabilityWeight : 0,
        lastReviewedAt: group.lastReviewedAt,
      };
    })
    .sort((a, b) => a.mastery - b.mastery || b.totalReps - a.totalReps);
}
