import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { compressScope, examRank, gradeLabel, groupTracks, hubGrade, levelState, type LevelHub } from "@/lib/level-map";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

function hub(over: Partial<LevelHub> & { subject?: string; formalScope?: LevelHub["formalScope"] }): LevelHub {
  return {
    id: over.id ?? "hub-1",
    name: over.name ?? "高一 英文 練習題1",
    examNumber: over.examNumber ?? "第三次段考",
    closeAt: null,
    grade: over.grade,
    formalScope: over.formalScope !== undefined ? over.formalScope : { subject: over.subject ?? "英文", chapters: [], units: [] },
    questionCount: over.questionCount ?? 50,
    targetScore: over.targetScore ?? 60,
    myProgress: over.myProgress ?? null,
  };
}

describe("level map: English-only tracks (Wei 2026-12-12: 兩個都藏)", () => {
  it("only 英文 hubs get a track; 公民 / 地理 / 歷史 hubs are dropped entirely", () => {
    const tracks = groupTracks([
      hub({ id: "h", subject: "歷史", name: "歷史段考" }),
      hub({ id: "g", subject: "地理", name: "地理段考" }),
      hub({ id: "c", subject: "公民", name: "公民段考" }),
      hub({ id: "e", subject: "英文", name: "高一 英文 練習題1" }),
    ], "progress");
    expect(tracks.map((t) => t.subject)).toEqual(["英文"]);
    expect(tracks[0].levels.map((l) => l.hub.id)).toEqual(["e"]);
    expect(tracks[0].levels[0].label).toBe("第 1 關");
  });

  it("a hub with no subject (or an empty subject, or another subject) is dropped, never a fallback track", () => {
    const tracks = groupTracks([
      hub({ id: "nosub", formalScope: null }),
      hub({ id: "empty", formalScope: { subject: "", chapters: [], units: [] } }),
      hub({ id: "math", subject: "數學" }),
      hub({ id: "e", subject: "英文", name: "高一 英文 練習題1" }),
    ], "progress");
    expect(tracks.map((t) => t.subject)).toEqual(["英文"]);
    expect(tracks[0].levels.map((l) => l.hub.id)).toEqual(["e"]);
  });

  it("within the 英文 track hubs order by grade, then exam number — 期末考 after 第三次段考", () => {
    const tracks = groupTracks([
      hub({ id: "e-final", subject: "英文", grade: 1, examNumber: "期末考", name: "高一 英文 練習題3" }),
      hub({ id: "e-3", subject: "英文", grade: 1, examNumber: "第三次段考", name: "高一 英文 練習題2" }),
      hub({ id: "e-1", subject: "英文", grade: 1, examNumber: "第一次段考", name: "高一 英文 練習題1" }),
      hub({ id: "e-g2", subject: "英文", grade: 2, examNumber: "第一次段考", name: "高二 英文 練習題1" }),
    ], "progress");
    expect(tracks).toHaveLength(1);
    expect(tracks[0].subject).toBe("英文");
    expect(tracks[0].levels.map((l) => l.hub.id)).toEqual(["e-1", "e-3", "e-final", "e-g2"]);
    expect(tracks[0].levels.map((l) => l.label)).toEqual(["第 1 關", "第 2 關", "第 3 關", "第 4 關"]);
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
    expect(hubGrade(hub({ formalScope: { subject: "英文", grade: 3 } }))).toBe(3);
    expect(hubGrade(hub({}))).toBeNull();
  });
  it("compressScope only strips a shared prefix, never rewrites text", () => {
    expect(compressScope(["B1L2", "B1L5", "B1L6", "B1L7"])).toBe("B1L2、5、6、7");
    expect(compressScope(["B1L2", "U7"])).toBe("B1L2、U7");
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
  it("groupTracks labels 第 N 關 per track, never invented names; an 英文 hub with no questions is still coming-soon", () => {
    const tracks = groupTracks([hub({ id: "e1", subject: "英文", name: "高一 英文 練習題1" }), hub({ id: "e2", subject: "英文", name: "高一 英文 練習題2", questionCount: 0 })], "progress");
    expect(tracks).toHaveLength(1);
    expect(tracks[0].levels.map((l) => l.label)).toEqual(["第 1 關", "第 2 關"]);
    expect(tracks[0].levels[0].state).toBe("available");
    expect(tracks[0].levels[1].state).toBe("coming-soon");
  });
});

describe("level map: component (grade-scoped, one next paper — Wei 2026-12-12)", () => {
  it("no shared route: one section per grade, a next-paper pick, real progress + streak — never a global total", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("你已完成");
    expect(src).not.toContain("buildLevels");
    expect(src).not.toContain("orderLevels");
    expect(src).toContain("groupTracks");
    // Grade-scoped: papers are grouped by their real grade, one section each.
    expect(src).toContain("byGrade");
    expect(src).toContain("gradeGroups");
    expect(src).toContain("份試卷");
    // The recommendation: first in-progress paper, else first available one.
    expect(src).toContain("下一份試卷");
    expect(src).toContain("開始刷題 →");
    // Real done-vs-not-done progress for this grade, plus the real streak.
    expect(src).toContain("已完成 {doneCount} / {total} 份");
    expect(src).toContain("連續學習");
    expect(src).toContain("level-node");
    // Coming-soon papers stay visible as grey rows, never a fake unlock.
    expect(src).toContain("coming-soon");
    expect(src).toContain('"題目準備中"');
    expect(src).toContain("opacity-90");
    // No scope text on any card (Wei 2026-12-12: 範圍細節不重要）.
    expect(src).not.toContain("compressScope");
    expect(src).not.toContain("hubScopeItems");
    expect(src).not.toContain("gradeScope");
    // No profile grade yet → prompt to set it, not a generic empty map.
    expect(src).toContain("先告訴 Novi 你的年級");
    expect(src).toContain('href="/profile"');
  });
  it("a vertical list, not a horizontal swipe row — nothing hides off-screen", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("level-map-scroll");
    expect(src).not.toContain("snap-start");
    expect(src).not.toContain("cursor-grab");
    expect(src).not.toContain("左右滑動");
    expect(src).not.toContain("onPointerDown");
    expect(src).not.toContain("w-36");
    expect(src).not.toContain("hidden sm:block");
    expect(src).not.toContain("sm:hidden");
    expect(src).not.toContain("game-path-vertical");
    expect(src).not.toMatch(/w-\[\d+px\]/);
    expect(src).not.toMatch(/min-w-\[\d+px\]/);
    // Titles wrap instead of overflowing the narrow row at 390px.
    expect(src).toContain("break-words");
    expect(src).toContain("min-w-0");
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
  it("dashboard no longer renders the map at all (Wei 2026-12-13: it took up too much space)", () => {
    const src = read("src/app/(app)/dashboard/page.tsx");
    // The learning progress map is gone from the homepage entirely: no
    // LevelMap component, no heading, no /exam-hubs/available fetch for it.
    // The map itself still exists for the question bank (LevelMap.tsx and
    // src/lib/level-map.ts are untouched); only the dashboard lost it.
    expect(src).not.toContain("<LevelMap");
    expect(src).not.toContain("LevelMap");
    expect(src).not.toContain("學習進度地圖");
    expect(src).not.toContain("/exam-hubs/available");
    expect(src).not.toContain("streak={data.streak}");
    // Wei 2026-12-13 deleted the "只顯示你這個年級的試卷"
    // sentence from the homepage — it must stay gone.
    expect(src).not.toContain("只顯示你這個年級的試卷");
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

describe("question bank cards: no scope clutter (Wei 2026-12-12)", () => {
  it("HubCard shows only the title + a small question-count label — no scope line", () => {
    const src = read("src/app/(app)/question-bank/page.tsx");
    expect(src).not.toContain("hubScopeText");
    expect(src).not.toContain("compressScope");
    // The count survives as one small label; the title and the exam link stay.
    expect(src).toContain("共 {hub.questionCount} 題");
    expect(src).toContain("開始限時段考 →");
    // Entries themselves are untouched: same list, same links, same titles —
    // now grouped into 一段／二段／三段 subsections (Wei 2026-12-12), with an
    // 未分類 subsection only when a hub has no recognizable section.
    expect(src).toContain("SECTION_CHOICES.map((section)");
    expect(src).toContain("sectionHubs.map((hub) => <HubCard");
    expect(src).toContain("unsectionedHubs.map((hub) => <HubCard");
    expect(src).toContain("ungradedHubs.map((hub) => <HubCard");
    expect(src).toContain("sectionLabel(section)");
  });
});
