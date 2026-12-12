import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { compressScope, examRank, gradeLabel, groupTracks, hubGrade, levelState, type LevelHub } from "@/lib/level-map";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

function hub(over: Partial<LevelHub> & { subject?: string; formalScope?: LevelHub["formalScope"] }): LevelHub {
  return {
    id: over.id ?? "hub-1",
    name: over.name ?? "高一三段・公民",
    examNumber: over.examNumber ?? "第三次段考",
    closeAt: null,
    grade: over.grade,
    formalScope: over.formalScope !== undefined ? over.formalScope : { subject: over.subject ?? "公民", chapters: [], units: [] },
    questionCount: over.questionCount ?? 50,
    targetScore: over.targetScore ?? 60,
    myProgress: over.myProgress ?? null,
  };
}

describe("level map: per-subject tracks", () => {
  it("hubs of different subjects produce SEPARATE tracks, never one flat list", () => {
    const tracks = groupTracks([
      hub({ id: "h", subject: "歷史", name: "歷史段考" }),
      hub({ id: "g", subject: "地理", name: "地理段考" }),
      hub({ id: "c", subject: "公民", name: "公民段考" }),
    ], "progress");
    expect(tracks.map((t) => t.subject)).toEqual(["公民", "地理", "歷史"]);
    expect(tracks.map((t) => t.levels.length)).toEqual([1, 1, 1]);
    // Numbering restarts per track — no global Level N.
    expect(tracks.every((t) => t.levels[0].label === "第 1 關")).toBe(true);
  });

  it("within one subject hubs order by grade, then exam number — 期末考 after 第三次段考", () => {
    const tracks = groupTracks([
      hub({ id: "c-final", subject: "公民", grade: 1, examNumber: "期末考" }),
      hub({ id: "c-3", subject: "公民", grade: 1, examNumber: "第三次段考" }),
      hub({ id: "c-1", subject: "公民", grade: 1, examNumber: "第一次段考" }),
      hub({ id: "c-g2", subject: "公民", grade: 2, examNumber: "第一次段考" }),
    ], "progress");
    expect(tracks).toHaveLength(1);
    expect(tracks[0].levels.map((l) => l.hub.id)).toEqual(["c-1", "c-3", "c-final", "c-g2"]);
    expect(tracks[0].levels.map((l) => l.label)).toEqual(["第 1 關", "第 2 關", "第 3 關", "第 4 關"]);
  });

  it("unknown subjects sort after 公民/地理/歷史, by name; missing subject falls back to 段考", () => {
    const tracks = groupTracks([
      hub({ id: "math", subject: "數學" }),
      hub({ id: "civics", subject: "公民" }),
      hub({ id: "nosub", formalScope: null }),
      hub({ id: "eng", subject: "英文" }),
    ], "progress");
    expect(tracks.map((t) => t.subject)).toEqual(["公民", "段考", "英文", "數學"]);
    expect(tracks[1].levels[0].hub.id).toBe("nosub");
  });

  it("a hub with no subject and no scope still lands in the 段考 track, never an invented name", () => {
    const tracks = groupTracks([hub({ formalScope: { subject: "", chapters: [], units: [] } })], "progress");
    expect(tracks).toHaveLength(1);
    expect(tracks[0].subject).toBe("段考");
  });
});

describe("level map: grade + exam order helpers", () => {
  it("gradeLabel maps 1/2/3 to 高一/高二/高三 and nothing else", () => {
    expect(gradeLabel(1)).toBe("高一");
    expect(gradeLabel(2)).toBe("高二");
    expect(gradeLabel(3)).toBe("高三");
    expect(gradeLabel(undefined)).toBeNull();
    expect(gradeLabel(null)).toBeNull();
    expect(gradeLabel(4)).toBeNull();
  });
  it("examRank puts 期末考 after 第三次段考 without localeCompare", () => {
    expect([examRank("第一次段考"), examRank("第二次段考"), examRank("第三次段考"), examRank("期末考")]).toEqual([1, 2, 3, 4]);
    expect(examRank("期中考")).toBe(5);
    expect(examRank(undefined)).toBe(5);
  });
  it("hubGrade prefers the DB column, falls back to the formal scope", () => {
    expect(hubGrade(hub({ grade: 2 }))).toBe(2);
    expect(hubGrade(hub({ formalScope: { subject: "公民", grade: 3 } }))).toBe(3);
    expect(hubGrade(hub({}))).toBeNull();
  });
  it("compressScope only strips a shared prefix, never rewrites text", () => {
    expect(compressScope(["B1L2", "B1L5", "B1L6", "B1L7"])).toBe("B1L2、5、6、7");
    expect(compressScope(["公民第一章", "地理第二章"])).toBe("公民第一章、地理第二章");
    expect(compressScope([])).toBe("");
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
  it("groupTracks labels 第 N 關 per track, never invented names", () => {
    const tracks = groupTracks([hub({ subject: "公民" }), hub({ subject: "地理", questionCount: 0 })], "progress");
    expect(tracks.map((t) => t.levels.map((l) => l.label))).toEqual([["第 1 關"], ["第 1 關"]]);
    expect(tracks[1].levels[0].state).toBe("coming-soon");
  });
});

describe("level map: component (per-subject tracks, no global total)", () => {
  it("the global Novi banner is gone; each track renders its own heading + per-track Novi line", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("你已完成");
    expect(src).not.toContain("buildLevels");
    expect(src).not.toContain("orderLevels");
    expect(src).toContain("groupTracks");
    expect(src).toContain("TrackCard");
    // Per-track heading: subject + its own count, e.g. 公民 • 2 關.
    expect(src).toContain("• {levels.length} 關");
    // Per-track Novi line, never a cross-subject total.
    expect(src).toContain("Novi 說：{subject}已完成 {doneCount}/{levels.length} 關！");
    expect(src).toContain("coming-soon");
    expect(src).toContain('"題目準備中"');
    expect(src).toContain("opacity-90");
    expect(src).toContain("level-node");
  });
  it("mobile: one track card per subject, vertical zig-zag under sm, no fixed widths", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).toContain("hidden sm:block");
    expect(src).toContain("sm:hidden");
    expect(src).not.toMatch(/w-\[\d+px\]/);
    expect(src).not.toMatch(/min-w-\[\d+px\]/);
    // Scope/grade wrap instead of overflowing the narrow mobile node.
    expect(src).toContain("break-words");
  });
});

describe("level map: backend contract", () => {
  it("GET /exam-hubs/available includes per-hub myProgress and the grade column (no migration)", () => {
    const src = read("src/server/routes/exam-hub-routes.ts");
    expect(src).toContain("myProgress");
    expect(src).toContain("examHubUsageLogs");
    expect(src).toContain("examHubAttempts");
    expect(src).toContain("examHubWordProgress");
    // The whole DB row is spread into the response, so exam_hubs.grade rides along.
    expect(src).toContain("...hub, questionCount");
    expect(read("src/lib/level-map.ts")).toContain("grade?: number");
  });
  it("dashboard renders the map in progress mode from the same fetch", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    expect(src).toContain("<LevelMap");
    expect(src).toContain('mode="progress"');
    // No new entry-critical fetch: hubs reuse the dashboard's existing
    // /exam-hubs/available call. Achievement badges were removed
    // (2026-12-12, Wei) — the dashboard must not render them at all.
    expect(src).not.toContain("AchievementBadges");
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
