import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { buildLevels, levelState, orderLevels, type LevelHub } from "@/lib/level-map";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

function hub(over: Partial<LevelHub> & { subject?: string }): LevelHub {
  return {
    id: over.id ?? "hub-1",
    name: over.name ?? "高一三段・公民",
    examNumber: over.examNumber ?? "第三次段考",
    closeAt: null,
    formalScope: { subject: over.subject ?? "公民", chapters: [], units: [] },
    questionCount: over.questionCount ?? 50,
    targetScore: over.targetScore ?? 60,
    myProgress: over.myProgress ?? null,
  };
}

describe("level map: ordering", () => {
  it("orders 公民 → 地理 → 歷史, then examNumber within a subject", () => {
    const ordered = orderLevels([
      hub({ id: "h", subject: "歷史", name: "歷史段考" }),
      hub({ id: "g", subject: "地理", name: "地理段考" }),
      hub({ id: "c2", subject: "公民", examNumber: "第二次段考" }),
      hub({ id: "c1", subject: "公民", examNumber: "第一次段考" }),
    ]);
    expect(ordered.map((h) => h.id)).toEqual(["c1", "c2", "g", "h"]);
  });
});

describe("level map: honest state", () => {
  it("coming-soon when the hub has no published questions", () => {
    expect(levelState(hub({ questionCount: 0 }), "progress")).toBe("coming-soon");
    expect(levelState(hub({ questionCount: 0 }), "availability")).toBe("coming-soon");
  });
  it("availability mode never implies completion", () => {
    const done = hub({ myProgress: { timedCompleted: true, bestScore: 100, bestTotal: 100, started: true, wordProgress: true } });
    expect(levelState(done, "availability")).toBe("available");
  });
  it("done only at/above the hub's own targetScore", () => {
    const at = hub({ targetScore: 60, myProgress: { timedCompleted: true, bestScore: 60, bestTotal: 100, started: true, wordProgress: false } });
    const below = hub({ targetScore: 60, myProgress: { timedCompleted: true, bestScore: 59, bestTotal: 100, started: true, wordProgress: false } });
    expect(levelState(at, "progress")).toBe("done");
    expect(levelState(below, "progress")).toBe("in-progress");
  });
  it("in-progress from a started session, a word attempt, or word progress", () => {
    expect(levelState(hub({ myProgress: { timedCompleted: false, bestScore: null, bestTotal: null, started: true, wordProgress: false } }), "progress")).toBe("in-progress");
    expect(levelState(hub({ myProgress: { timedCompleted: false, bestScore: null, bestTotal: null, started: false, wordProgress: true } }), "progress")).toBe("in-progress");
    expect(levelState(hub({ myProgress: null }), "progress")).toBe("available");
  });
  it("buildLevels labels Level N by subject, never invented names", () => {
    const levels = buildLevels([hub({ subject: "公民" }), hub({ subject: "地理", questionCount: 0 })], "progress");
    expect(levels.map((l) => l.label)).toEqual(["Level 1・公民", "Level 2・地理"]);
    expect(levels[1].state).toBe("coming-soon");
  });
});

describe("level map: backend contract", () => {
  it("GET /exam-hubs/available includes per-hub myProgress (no migration)", () => {
    const src = read("src/server/routes/exam-hub-routes.ts");
    expect(src).toContain("myProgress");
    expect(src).toContain("examHubUsageLogs");
    expect(src).toContain("examHubAttempts");
    expect(src).toContain("examHubWordProgress");
  });
  it("dashboard renders the map in progress mode from the same fetch", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).toContain("<LevelMap");
    expect(src).toContain('mode="progress"');
    // No new entry-critical fetch: achievements are lazy, hubs reuse the
    // dashboard's existing /exam-hubs/available call.
    expect(src).toContain("AchievementBadges");
    expect(src).not.toContain('useApi("/achievements"');
  });
  it("game tokens exist and gold is the real star gold, not the coral alias", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain("--game-gold: #ffc53d");
    expect(css).toContain(".game-card");
    expect(css).toContain(".game-novi-banner");
    expect(css).toContain(".game-star");
  });
});
