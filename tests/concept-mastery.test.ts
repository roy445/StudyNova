import { describe, expect, it } from "vitest";
import { aggregateConceptMastery, itemMasteryScore, masteryLabel, type ReviewItemMasteryInput } from "@/lib/concept-mastery";

const base: ReviewItemMasteryInput = {
  conceptId: "concept-a",
  stability: 10,
  difficulty: 5,
  retrievability: 0.9,
  reps: 5,
  lapses: 0,
  lastReviewedAt: "2026-12-05T10:00:00.000Z",
};

describe("itemMasteryScore", () => {
  it("stays within 0-100 and rewards strong, well-practiced recall", () => {
    const score = itemMasteryScore({ ...base, reps: 10, stability: 30, retrievability: 0.95 });
    expect(score).toBeGreaterThanOrEqual(80);
    expect(score).toBeLessThanOrEqual(100);
  });

  it("caps a single review well below its raw recall", () => {
    // One review at 90% recall must not read as mastered.
    expect(itemMasteryScore({ ...base, reps: 1, stability: 1 })).toBeLessThan(60);
  });

  it("penalizes repeated lapses even when recall looks fine", () => {
    const clean = itemMasteryScore({ ...base, lapses: 0 });
    const lapsed = itemMasteryScore({ ...base, lapses: 4 });
    expect(lapsed).toBeLessThan(clean);
    expect(lapsed).toBeLessThan(40);
  });

  it("clamps out-of-range FSRS values instead of producing NaN or >100", () => {
    expect(itemMasteryScore({ ...base, retrievability: 1.8 })).toBeLessThanOrEqual(100);
    expect(itemMasteryScore({ ...base, retrievability: -0.5 })).toBe(0);
    expect(itemMasteryScore({ ...base, stability: -4 })).toBe(itemMasteryScore({ ...base, stability: 0 }));
  });

  it("rewards durable stability over fresh stability at equal recall", () => {
    const fresh = itemMasteryScore({ ...base, stability: 0.5 });
    const durable = itemMasteryScore({ ...base, stability: 30 });
    expect(durable).toBeGreaterThan(fresh);
  });
});

describe("masteryLabel", () => {
  it("bands scores into plain-language labels", () => {
    expect(masteryLabel(90)).toBe("紮實");
    expect(masteryLabel(70)).toBe("穩定");
    expect(masteryLabel(50)).toBe("進行中");
    expect(masteryLabel(20)).toBe("需加強");
  });
});

describe("aggregateConceptMastery", () => {
  it("aggregates reviewed items per concept, weakest first", () => {
    const result = aggregateConceptMastery([
      { ...base, conceptId: "strong", retrievability: 0.95, reps: 10, stability: 30 },
      { ...base, conceptId: "strong", retrievability: 0.9, reps: 8, stability: 20, lastReviewedAt: "2026-12-06T10:00:00.000Z" },
      { ...base, conceptId: "weak", retrievability: 0.4, reps: 2, lapses: 2 },
    ]);
    expect(result.map((entry) => entry.conceptId)).toEqual(["weak", "strong"]);
    const strong = result.find((entry) => entry.conceptId === "strong")!;
    expect(strong.itemCount).toBe(2);
    expect(strong.totalReps).toBe(18);
    expect(strong.mastery).toBeGreaterThan(70);
    expect(strong.lastReviewedAt).toBe("2026-12-06T10:00:00.000Z");
    const weak = result.find((entry) => entry.conceptId === "weak")!;
    expect(weak.mastery).toBeLessThan(40);
    expect(weak.totalLapses).toBe(2);
  });

  it("ignores never-reviewed items and null conceptIds", () => {
    const result = aggregateConceptMastery([
      { ...base, reps: 0 },
      { ...base, conceptId: null, reps: 5 },
    ]);
    expect(result).toEqual([]);
  });

  it("returns an empty array when there is no review data at all", () => {
    expect(aggregateConceptMastery([])).toEqual([]);
  });

  it("weights well-practiced items more than barely-practiced ones", () => {
    const result = aggregateConceptMastery([
      { ...base, retrievability: 0.95, reps: 20, stability: 30 },
      { ...base, retrievability: 0.2, reps: 1, lapses: 0, stability: 1 },
    ]);
    expect(result).toHaveLength(1);
    expect(result[0]!.mastery).toBeGreaterThan(70);
    expect(result[0]!.avgRetrievability).toBeGreaterThan(0.85);
  });
});
