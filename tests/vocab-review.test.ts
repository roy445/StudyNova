import { describe, expect, it } from "vitest";
import { ratingForVocabAnswer, sortVocabItemsByDue, type VocabReviewProgress } from "@/lib/vocab-review";
import { initialReviewState, scheduleReview } from "@/server/review-scheduler";

function progressEntry(dueAt: string | null, lastRating = ""): VocabReviewProgress {
  return { dueAt, state: "review", reps: 1, lapses: 0, lastRating, lastReviewedAt: "2026-12-05T00:00:00.000Z" };
}

describe("ratingForVocabAnswer", () => {
  it("maps correct to good and wrong to again", () => {
    expect(ratingForVocabAnswer(true)).toBe("good");
    expect(ratingForVocabAnswer(false)).toBe("again");
  });

  it("lets an explicit self-rating win over the correct flag", () => {
    expect(ratingForVocabAnswer(true, "easy")).toBe("easy");
    expect(ratingForVocabAnswer(false, "hard")).toBe("hard");
    expect(ratingForVocabAnswer(true, null)).toBe("good");
  });
});

describe("sortVocabItemsByDue", () => {
  const now = new Date("2026-12-06T12:00:00.000Z");
  const items = [{ id: "a" }, { id: "b" }, { id: "c" }, { id: "d" }, { id: "e" }];

  it("orders overdue first, then never-reviewed, then not-yet-due by due date", () => {
    const progress: Record<string, VocabReviewProgress> = {
      a: progressEntry("2026-12-07T12:00:00.000Z"), // due tomorrow
      b: progressEntry("2026-12-06T10:00:00.000Z"), // overdue by 2h
      d: progressEntry("2026-12-06T18:00:00.000Z"), // due later today
    };
    // c and e were never reviewed -> due now, after the overdue item, before future ones
    expect(sortVocabItemsByDue(items, progress, now).map((item) => item.id)).toEqual(["b", "c", "e", "d", "a"]);
  });

  it("treats a null or unparseable due date as due now and keeps ties stable", () => {
    const progress: Record<string, VocabReviewProgress> = {
      a: progressEntry(null),
      b: progressEntry("not-a-date"),
    };
    expect(sortVocabItemsByDue(items, progress, now).map((item) => item.id)).toEqual(["a", "b", "c", "d", "e"]);
  });

  it("keeps the original order when nothing has been reviewed", () => {
    expect(sortVocabItemsByDue(items, {}, now).map((item) => item.id)).toEqual(["a", "b", "c", "d", "e"]);
  });
});

describe("FSRS due dates (the single scheduler wordProgress now mirrors)", () => {
  it("schedules again sooner than good, and good sooner than easy, for a new card", () => {
    const now = new Date("2026-12-06T12:00:00.000Z");
    const again = scheduleReview(initialReviewState(now), "again", now);
    const good = scheduleReview(initialReviewState(now), "good", now);
    const easy = scheduleReview(initialReviewState(now), "easy", now);
    expect(again.dueAt.getTime()).toBeGreaterThan(now.getTime());
    expect(again.dueAt.getTime()).toBeLessThan(good.dueAt.getTime());
    expect(good.dueAt.getTime()).toBeLessThan(easy.dueAt.getTime());
  });

  it("a wrong answer on a graduated card sends it to relearning with a sooner due date", () => {
    const now = new Date("2026-12-06T12:00:00.000Z");
    const reviewed = scheduleReview(initialReviewState(now), "easy", now);
    expect(reviewed.state).toBe("review");
    const lapsed = scheduleReview(reviewed, "again", now);
    expect(lapsed.state).toBe("relearning");
    expect(lapsed.dueAt.getTime()).toBeLessThan(reviewed.dueAt.getTime());
  });
});
