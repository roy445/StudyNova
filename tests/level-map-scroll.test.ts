import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// One CSS rule block, e.g. `.game-node-done { ... }`.
const rule = (css: string, name: string) => {
  const m = css.match(new RegExp(`\\.${name}\\s*\\{[^}]*\\}`));
  return m ? m[0] : "";
};

describe("level map: grade-scoped vertical list (Wei 2026-12-12: 一張地圖沒辦法鎖定受眾)", () => {
  it("no horizontal swipe row any more — the list is vertical, nothing hides off-screen", () => {
    const src = read("src/components/LevelMap.tsx");
    const css = read("src/app/globals.css");
    expect(src).not.toContain("level-map-scroll");
    expect(src).not.toContain("snap-start");
    expect(src).not.toContain("cursor-grab");
    expect(src).not.toContain("左右滑動");
    expect(src).not.toContain("onPointerDown");
    expect(src).not.toContain("onClickCapture");
    expect(src).not.toContain("level-map-fade-left");
    expect(src).not.toContain("level-map-fade-right");
    expect(src).not.toContain("w-36");
    // Papers render as a vertical list, one section per grade.
    expect(src).toContain("gradeGroups");
    expect(src).toContain("<ul");
    // Mobile-safe: no fixed pixel widths, titles wrap.
    expect(src).not.toMatch(/w-\[\d+px\]/);
    expect(src).not.toMatch(/min-w-\[\d+px\]/);
    expect(src).toContain("break-words");
    expect(src).toContain("min-w-0");
    // The old scroller CSS is gone with the swipe row — no dead rules left.
    expect(rule(css, "level-map-scroll")).toBe("");
    expect(css).not.toContain("level-map-fade-left");
    expect(css).not.toContain("level-map-fade-right");
  });

  it("the map is grade-scoped: one section per grade, recommendation + progress per grade", () => {
    const src = read("src/components/LevelMap.tsx");
    // Grouped by the hub's real grade — different grades never share one list.
    expect(src).toContain("byGrade");
    expect(src).toContain("hubGrade(level.hub)");
    expect(src).toContain("份試卷");
    // Next-paper pick from real state, never invented.
    expect(src).toContain("下一份試卷");
    expect(src).toContain('state === "in-progress"');
    expect(src).toContain('state === "available"');
    expect(src).toContain("開始刷題 →");
    // Real progress bar + real streak (passed in from the dashboard).
    expect(src).toContain("已完成 {doneCount} / {total} 份");
    expect(src).toContain("role=\"progressbar\"");
    expect(src).toContain("連續學習");
    // Best score shows only when a real timed attempt exists.
    expect(src).toContain("最佳 ${hub.myProgress.bestScore}/${hub.myProgress.bestTotal}");
  });

  it("completed rows are teal-filled with a check; incomplete rows are not", () => {
    const src = read("src/components/LevelMap.tsx");
    const css = read("src/app/globals.css");
    // Done branch: teal check icon + tinted row, only when state is done.
    expect(src).toContain("game-node-done");
    expect(src).toContain("✓");
    expect(src).toContain('state === "done" ? "level-node-done" : ""');
    // Other states keep their own icons — no check, no tint.
    expect(src).toContain("game-node-teal");
    expect(src).toContain("game-node-white");
    expect(src).toContain("game-lock");
    // CSS: done icon is teal fill with a white check; done row is teal-tinted.
    expect(rule(css, "game-node-done")).toContain("background: #0e9f8a");
    expect(rule(css, "game-node-done")).toContain("color: #ffffff");
    expect(rule(css, "level-node-done")).toContain("background: #d9f2ee");
    expect(rule(css, "level-node-done")).toContain("border: 2px solid #0e9f8a");
    // The done state uses the site teal, never the gold star.
    expect(src).not.toContain("game-star");
  });

  it("no vertical zig-zag remains; the grade sections are the only layout", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("sm:hidden");
    expect(src).not.toContain("hidden sm:block");
    expect(src).not.toContain("game-path-vertical");
    expect(src).not.toContain("level-map-scroll");
  });
});
