import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Daily memory card (MemoryCard.tsx, Wei 2026-12-11 21:41, screenshot):
 * the top-left label "StudyNova / Memory" rendered as "VA / MEMORY" and
 * the card looked bare — a big empty mint oval with no decorations.
 *
 * Root cause (reproduced in a static harness at 1280px and 390px):
 * the gamified-B global `button:not(:disabled) { border-radius: 999px }`
 * beats the card button's `rounded-[28px]` utility (element+pseudo-class
 * (0,1,1) > single class (0,1,0)), turning the card into a pill whose
 * overflow-hidden corners clip the label. Computed border-radius was
 * 999px; elementFromPoint at the label's left part hit the ancestor div,
 * not the label span. The fix restores 28px with higher specificity and
 * the global pill-button rule is untouched.
 *
 * The cute Style-B decorations Wei picked (mint card, stickers, Novi
 * peeking) existed only on ExamVocabularyFlashcard's memory variant;
 * the daily card never got them. This batch adds them to MemoryCard
 * (tap-to-reveal card — no flip behavior added).
 */
describe("daily memory card: label is not clipped by a pill radius", () => {
  it("the global pill-button rule still exists (not removed)", () => {
    expect(read("src/app/globals.css")).toContain("button:not(:disabled) { border-radius: 999px; }");
  });

  it("the memory card restores its own 28px radius with higher specificity", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain("button.memory-card-rainbow:not(:disabled) { border-radius: 28px; }");
  });

  it("the card button still declares rounded-[28px]", () => {
    expect(read("src/components/MemoryCard.tsx")).toContain("rounded-[28px]");
  });

  it("the label stays fully inside the card (left-5 top-5)", () => {
    const src = read("src/components/MemoryCard.tsx");
    expect(src).toContain("StudyNova / Memory");
    expect(src).toContain("absolute left-5 top-5");
  });
});

describe("daily memory card: cute Style-B decorations (Wei 2026-12-11)", () => {
  it("has three stickers reusing the flashcard wiggle class", () => {
    const src = read("src/components/MemoryCard.tsx");
    expect(src.match(/flashcard-memory-sticker/g)?.length).toBeGreaterThanOrEqual(3);
    expect(src).toContain('{"\\u2726"}');
    expect(src).toContain('{"\\u2740"}');
    expect(src).toContain('{"\\u270e"}');
  });

  it("has Novi peeking from the bottom-right corner, outside the button", () => {
    const src = read("src/components/MemoryCard.tsx");
    expect(src).toContain("flashcard-memory-novi");
    expect(src).toContain('src="/brand/novi-stellar-avatar.png"');
    expect(src).toContain("-bottom-2 -right-2");
  });

  it("has halftone dot patches inside the card face", () => {
    const src = read("src/components/MemoryCard.tsx");
    expect(src).toContain("radial-gradient(rgba(14,159,138,0.35)");
    expect(src).toContain("radial-gradient(rgba(14,159,138,0.3)");
  });

  it("decorations are pointer-events-none and aria-hidden (never block taps)", () => {
    const src = read("src/components/MemoryCard.tsx");
    const stickerBlock = src.slice(src.indexOf("貼紙裝飾"));
    expect(stickerBlock).toContain("pointer-events-none");
    expect(stickerBlock).toContain('aria-hidden="true"');
  });

  it("sticker / Novi animations are disabled under reduced-motion", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain(".flashcard-memory-sticker, .flashcard-memory-novi");
    expect(css).toMatch(/@media \(prefers-reduced-motion: reduce\) \{[\s\S]*?\.flashcard-memory-sticker, \.flashcard-memory-novi[\s\S]*?animation: none;/);
  });
});

describe("daily memory card: logic untouched (visual fix only)", () => {
  it("keeps tap-to-reveal, grading, loop, autoplay, favorites and speech", () => {
    const src = read("src/components/MemoryCard.tsx");
    for (const token of [
      "setRevealed", "onRate", "goNext", "goPrevious", "toggleFavorite",
      "全部循環", "連續播放", "熟悉度", "setAutoPlay", "setLoop", "speak(",
    ]) expect(src).toContain(token);
    expect(src).not.toContain("rotateY(180deg)");
  });

  it("does not add flip behavior or change the card structure", () => {
    const src = read("src/components/MemoryCard.tsx");
    expect(src).toContain("點擊卡片查看中文");
    expect(src).toContain("點擊卡片翻面");
    expect(src).toContain('aria-label={revealed ? "隱藏中文" : "顯示中文"}');
  });
});

describe("exam-vocab flashcard memory variant: no same clipping (checked, untouched)", () => {
  it("its labels are in-flow, not absolute, so the pill rule cannot clip them", () => {
    // The visible "ENGLISH WORD" label is an in-flow <p> rendered by the
    // caller from flashcardFaces(...).frontLabel (exam-vocabulary/page.tsx),
    // not an absolute element inside the flashcard component.
    expect(read("src/lib/exam-vocabulary-review.ts")).toContain('frontLabel: "ENGLISH WORD"');
    const component = read("src/components/ExamVocabularyFlashcard.tsx");
    expect(component).not.toContain("absolute left-5 top-5");
    expect(component).not.toContain("StudyNova / Memory");
  });

  it("its memory variant keeps its own stickers + Novi", () => {
    const src = read("src/components/ExamVocabularyFlashcard.tsx");
    expect(src).toContain("flashcard-memory-sticker");
    expect(src).toContain("flashcard-memory-novi");
  });
});
