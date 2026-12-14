import { describe, expect, it } from "vitest";
import { perQuestionStats, summarizeAttempts, typeBreakdown } from "../src/server/question-bank-analytics";

describe("題庫分析統計 (Wei 2026-12-14)", () => {
  it("summarizes median/sd/pass/high/abandon/time honestly", () => {
    const rows = [40, 60, 80, 100].map((score, i) => ({
      userId: `u${i}`, action: "completed", score, total: 100,
      durationSeconds: 600 * (i + 1), startedAt: new Date(), completedAt: new Date(),
    }));
    rows.push({ userId: "u9", action: "started", score: null as never, total: null as never, durationSeconds: 0, startedAt: new Date(), completedAt: null as never });
    const s = summarizeAttempts(rows);
    expect(s.attempts).toBe(5);
    expect(s.completions).toBe(4);
    expect(s.abandoned).toBe(1);
    expect(s.medianPercent).toBe(70);
    expect(s.passRate).toBe(75);
    expect(s.highScoreRate).toBe(50);
    expect(s.fastestSeconds).toBe(600);
    expect(s.slowestSeconds).toBe(2400);
    expect(s.stdDevPercent).toBeGreaterThan(0);
  });

  it("empty data stays null, never fake", () => {
    const s = summarizeAttempts([]);
    expect(s.averagePercent).toBeNull();
    expect(s.medianPercent).toBeNull();
    expect(s.completionRate).toBeNull();
  });

  it("per-question correct rate, option distribution, discrimination needs 10+", () => {
    const attempts = Array.from({ length: 10 }, (_, i) => ({
      percent: 100 - i * 10,
      questions: [{ number: 1, questionId: "q1", type: "single", answered: true, correct: i < 5, studentAnswer: i < 5 ? "apple" : "banana", correctAnswer: ["apple"] }],
    }));
    const stats = perQuestionStats(attempts, new Map([["q1", ["apple", "banana", "cat", "dog"]]]));
    expect(stats[0].correctRate).toBe(50);
    expect(stats[0].optionDistribution).toEqual([
      { letter: "A", count: 5, isCorrect: true },
      { letter: "B", count: 5, isCorrect: false },
    ]);
    expect(stats[0].discrimination).toBe(1);
    const few = perQuestionStats(attempts.slice(0, 3), new Map([["q1", ["apple", "banana"]]]));
    expect(few[0].discrimination).toBeNull();
    expect(typeBreakdown(attempts)[0].correctRate).toBe(50);
  });
});
