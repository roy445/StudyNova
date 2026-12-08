import { describe, expect, it } from "vitest";
import { dayOfYear, scoreListeningAnswers, voaStoryIndexForDate, type ListeningQuestionInput } from "../src/server/listening";
import { canPlayListening } from "../src/components/ListeningPlayer";

const QUESTIONS: ListeningQuestionInput[] = [
  { qIndex: 0, answer: "goes", explanation: "Third-person singular takes goes." },
  { qIndex: 1, answer: "on", explanation: "Use on for a specific day." },
  { qIndex: 2, answer: "slowly", explanation: "gradually means slowly." },
];

describe("scoreListeningAnswers", () => {
  it("scores all correct", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["goes", "on", "slowly"]);
    expect(result.score).toBe(3);
    expect(result.total).toBe(3);
    expect(result.results.every((r) => r.correct)).toBe(true);
  });

  it("scores a partial attempt", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["goes", "in", "slowly"]);
    expect(result.score).toBe(2);
    expect(result.total).toBe(3);
    expect(result.results[1].correct).toBe(false);
    expect(result.results[1].correctAnswer).toBe("on");
    expect(result.results[1].explanation).toBe("Use on for a specific day.");
  });

  it("scores all wrong as zero", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["go", "at", "suddenly"]);
    expect(result.score).toBe(0);
    expect(result.results.map((r) => r.qIndex)).toEqual([0, 1, 2]);
  });

  it("treats missing answers as wrong, not as errors", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["goes"]);
    expect(result.score).toBe(1);
    expect(result.total).toBe(3);
    expect(result.results[1].correct).toBe(false);
    expect(result.results[2].correct).toBe(false);
  });

  it("ignores answers beyond the question count", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["goes", "on", "slowly", "extra"]);
    expect(result.score).toBe(3);
    expect(result.total).toBe(3);
  });

  it("trims surrounding whitespace before comparing", () => {
    const result = scoreListeningAnswers(QUESTIONS, ["  goes ", "on", "slowly"]);
    expect(result.score).toBe(3);
  });

  it("returns an empty result set for an empty question list", () => {
    const result = scoreListeningAnswers([], []);
    expect(result).toEqual({ score: 0, total: 0, results: [] });
  });

  it("orders results by qIndex even when questions arrive unsorted", () => {
    const shuffled = [QUESTIONS[2], QUESTIONS[0], QUESTIONS[1]];
    const result = scoreListeningAnswers(shuffled, ["goes", "on", "slowly"]);
    expect(result.results.map((r) => r.qIndex)).toEqual([0, 1, 2]);
    expect(result.score).toBe(3);
  });
});

describe("VOA day rotation", () => {
  it("is deterministic for a given date", () => {
    const date = new Date("2026-12-07T00:00:00Z");
    expect(voaStoryIndexForDate(date, 7)).toBe(voaStoryIndexForDate(new Date("2026-12-07T12:00:00Z"), 7));
  });

  it("maps Jan 1 to index 0 and advances one story per day", () => {
    expect(dayOfYear(new Date("2026-01-01T00:00:00Z"))).toBe(1);
    expect(voaStoryIndexForDate(new Date("2026-01-01T00:00:00Z"), 5)).toBe(0);
    expect(voaStoryIndexForDate(new Date("2026-01-02T00:00:00Z"), 5)).toBe(1);
    expect(voaStoryIndexForDate(new Date("2026-01-06T00:00:00Z"), 5)).toBe(0);
  });

  it("returns -1 when there are no stories", () => {
    expect(voaStoryIndexForDate(new Date("2026-12-07T00:00:00Z"), 0)).toBe(-1);
  });

  it("wraps around at the end of the year", () => {
    // 2026 is not a leap year: Dec 31 is day 365 -> index (365-1) % 7 = 0.
    expect(dayOfYear(new Date("2026-12-31T00:00:00Z"))).toBe(365);
    expect(voaStoryIndexForDate(new Date("2026-12-31T00:00:00Z"), 7)).toBe(0);
  });
});

describe("exam-mode single-play rule", () => {
  it("allows the first play in exam mode", () => {
    expect(canPlayListening("exam", false)).toBe(true);
  });

  it("blocks replay in exam mode after playback has started", () => {
    expect(canPlayListening("exam", true)).toBe(false);
  });

  it("always allows replay in training mode", () => {
    expect(canPlayListening("training", false)).toBe(true);
    expect(canPlayListening("training", true)).toBe(true);
  });
});
