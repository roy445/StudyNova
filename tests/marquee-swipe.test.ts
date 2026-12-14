import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";

const read = (p: string) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");

describe("marquee overflow text", () => {
  it("only scrolls when measured overflowing, pauses, reduced-motion fallback", () => {
    const src = read("src/components/MarqueeText.tsx");
    expect(src).toContain("scrollWidth > box.clientWidth");
    expect(src).toContain("ResizeObserver");
    expect(src).toContain("aria-label={text}");
    const css = read("src/app/globals.css");
    expect(css).toContain("marquee-text-scroll");
    expect(css).toContain("animation-play-state: paused");
    expect(css).toMatch(/prefers-reduced-motion[\s\S]*marquee-text-track/);
  });
  it("used for vocab set titles on zone page and homepage card", () => {
    expect(read("src/app/(app)/exam-vocabulary/page.tsx")).toContain("<MarqueeText text={set.title}");
    expect(read("src/features/study/exam-vocabulary-review-section.tsx")).toContain("<MarqueeText text={set.title}");
  });
});

describe("homepage sandwich deck", () => {
  it("real stacked deck: drag follows finger, layers rise, snap back, buttons/keyboard", () => {
    const src = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(src).toContain("onPointerMove");
    expect(src).toContain("setPointerCapture");
    expect(src).toContain("Math.abs(delta) >= 72");
    expect(src).toContain("data-deck-position");
    expect(src).toContain("DECK_POSITIONS");
    expect(src).toContain("lerp(from.y, to.y, progress)");
    expect(src).toContain("上一集");
    expect(src).toContain("下一集");
    expect(src).toContain("ArrowRight");
    expect(src).toContain("{safeIndex + 1} / {sets.length}");
    expect(src).not.toContain("sandwich-card-enter");
    const css = read("src/app/globals.css");
    expect(css).toContain("sandwich-deck-card");
    expect(css).toContain('[data-deck-phase="dragging"]');
    expect(css).toMatch(/prefers-reduced-motion[\s\S]*sandwich-deck-card/);
  });
});

describe("announcement hero clipping", () => {
  it("stacks on mobile, logo capped, text min-w-0", () => {
    const src = read("src/components/AnnouncementList.tsx");
    expect(src).toContain("flex-col");
    expect(src).toContain("max-w-[220px]");
    expect(src).toContain("min-w-0");
    expect(read("src/app/(app)/updates/page.tsx")).toContain("max-w-[220px]");
  });
});
