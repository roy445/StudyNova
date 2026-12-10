"use client";

import type { ReactNode } from "react";

/**
 * 段考單字記憶卡：真正的翻面卡片。
 * 正面是提示（英文單字或中文提示），背面是答案（中文意思或英文單字），
 * 點一下以 3D 翻面切換。兩面放在同一個 grid 儲存格，卡片高度取兩面較高者，
 * 翻面時不會跳動。薄荷配色：正面淺薄荷、背面薄荷色塊。
 */
export function ExamVocabularyFlashcard({
  front,
  back,
  flipped,
  onFlip,
  frontHint = "點一下翻面看答案",
  backHint = "點一下翻回提示",
  label,
}: {
  front: ReactNode;
  back: ReactNode;
  flipped: boolean;
  onFlip: () => void;
  frontHint?: string;
  backHint?: string;
  label: string;
}) {
  return (
    <button
      type="button"
      onClick={onFlip}
      aria-pressed={flipped}
      aria-label={label}
      className="block w-full text-left [perspective:1200px]"
    >
      <span
        className={`relative grid w-full transition-transform duration-500 [transform-style:preserve-3d] motion-reduce:transition-none ${
          flipped ? "[transform:rotateY(180deg)]" : ""
        }`}
      >
        <span className="col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center rounded-[2rem] border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-softer)] p-7 shadow-[0_2px_0_var(--mint-line)] transition hover:border-[var(--mint-teal)] [backface-visibility:hidden] sm:min-h-[320px] sm:p-10">
          {front}
          <span className="mt-8 text-center text-xs text-muted">{frontHint}</span>
        </span>
        <span className="col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center rounded-[2rem] border border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] p-7 shadow-[0_2px_0_var(--mint-line)] transition hover:border-[var(--mint-teal)] [backface-visibility:hidden] [transform:rotateY(180deg)] sm:min-h-[320px] sm:p-10">
          {back}
          <span className="mt-8 text-center text-xs text-muted">{backHint}</span>
        </span>
      </span>
    </button>
  );
}
