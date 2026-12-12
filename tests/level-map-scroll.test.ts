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

describe("level map: horizontal scroll (Wei 2026-12-12: 首頁學習地圖要可以滑動)", () => {
  it("the track row is a contained horizontal scroller: swipe on touch, drag on mouse, keyboard-focusable", () => {
    const src = read("src/components/LevelMap.tsx");
    const css = read("src/app/globals.css");
    // Scroll container, not the page.
    expect(src).toContain("level-map-scroll");
    expect(src).toContain("tabIndex={0}");
    expect(src).toContain('role="region"');
    expect(src).toContain("可左右滑動");
    // CSS: horizontal only, snap, touch pan-x, scrollbar hidden.
    expect(rule(css, "level-map-scroll")).toContain("overflow-x: auto");
    expect(rule(css, "level-map-scroll")).toContain("scroll-snap-type: x proximity");
    expect(rule(css, "level-map-scroll")).toContain("touch-action: pan-x");
    expect(rule(css, "level-map-scroll")).toContain("scrollbar-width: none");
    expect(css).toContain(".level-map-scroll::-webkit-scrollbar");
    // Mouse drag + click suppression so a swipe never opens a hub.
    expect(src).toContain("onPointerDown");
    expect(src).toContain("onClickCapture");
    expect(src).toContain("pointerType");
    expect(src).toContain("cursor-grab");
    // Edge fades + hint, only when the row actually overflows.
    expect(src).toContain("level-map-fade-left");
    expect(src).toContain("level-map-fade-right");
    expect(src).toContain("左右滑動查看更多");
    // Fixed-width nodes with snap so about two peek at 390px.
    expect(src).toContain("w-36");
    expect(src).toContain("snap-start");
  });

  it("completed nodes are teal-filled with a check; incomplete nodes are not", () => {
    const src = read("src/components/LevelMap.tsx");
    const css = read("src/app/globals.css");
    // Done branch: teal check icon + tinted card, only when state is done.
    expect(src).toContain("game-node-done");
    expect(src).toContain("✓");
    expect(src).toContain('state === "done" ? "level-node-done" : ""');
    // Other states keep their own icons — no check, no tint.
    expect(src).toContain("game-node-teal");
    expect(src).toContain("game-node-white");
    expect(src).toContain("game-lock");
    // CSS: done icon is teal fill with a white check; done card is teal-tinted.
    expect(rule(css, "game-node-done")).toContain("background: #0e9f8a");
    expect(rule(css, "game-node-done")).toContain("color: #ffffff");
    expect(rule(css, "level-node-done")).toContain("background: #d9f2ee");
    expect(rule(css, "level-node-done")).toContain("border: 2px solid #0e9f8a");
    // The done state uses the site teal, never the gold star.
    expect(src).not.toContain("game-star");
  });

  it("no vertical zig-zag remains; the row is the only track layout", () => {
    const src = read("src/components/LevelMap.tsx");
    expect(src).not.toContain("sm:hidden");
    expect(src).not.toContain("hidden sm:block");
    expect(src).not.toContain("game-path-vertical");
    expect(src).toContain("level-map-scroll");
  });
});
