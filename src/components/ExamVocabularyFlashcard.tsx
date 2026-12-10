"use client";

import type { ReactNode } from "react";

/**
 * 段考單字記憶卡：真正的翻面卡片（可愛薄荷風 Style B）。
 * 正面是提示（英文單字或中文提示），背面是答案（中文意思或英文單字），
 * 點一下以 3D 翻面切換。兩面放在同一個 grid 儲存格，卡片高度取兩面較高者，
 * 翻面時不會跳動。
 *
 * 視覺（Style B）：薄荷漸層卡面、圓角貼紙裝飾、Novi 頭像從右下角探頭、
 * 圓角膠囊提示。翻面行為與傳入的 front/back 內容原封不動，只改外觀。
 * 貼紙與頭像皆為 pointer-events-none / aria-hidden，不影響點擊與無障礙；
 * 翻面動畫沿用 motion-reduce:transition-none，尊重 prefers-reduced-motion。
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
    <div className="relative">
      <button
        type="button"
        onClick={onFlip}
        aria-pressed={flipped}
        aria-label={label}
        className="block w-full select-none text-left [perspective:1200px]"
      >
        <span
          className={`relative grid w-full transition-transform duration-500 [transform-style:preserve-3d] motion-reduce:transition-none ${
            flipped ? "[transform:rotateY(180deg)]" : ""
          }`}
        >
          <span className="relative col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center overflow-hidden rounded-[2rem] border border-white/80 bg-[linear-gradient(165deg,#bdf0e3_0%,var(--mint-teal-softer)_55%,#ffffff_100%)] p-7 shadow-[0_14px_32px_-14px_rgba(11,122,107,0.45)] transition hover:border-[var(--mint-teal)] [backface-visibility:hidden] sm:min-h-[320px] sm:p-10">
            <span
              aria-hidden="true"
              className="pointer-events-none absolute -left-8 -top-8 h-32 w-32 rounded-full opacity-60 [background-image:radial-gradient(rgba(14,159,138,0.35)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
            />
            <span
              aria-hidden="true"
              className="pointer-events-none absolute -bottom-10 -right-10 h-36 w-36 rounded-full opacity-50 [background-image:radial-gradient(rgba(14,159,138,0.3)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
            />
            <span className="relative">{front}</span>
            <span className="relative mt-8 self-center rounded-full border border-[var(--mint-teal)]/25 bg-white/85 px-4 py-1.5 text-center text-xs font-semibold text-[var(--mint-teal-dark)] shadow-sm">
              <span aria-hidden="true">{"\u21bb "}</span>
              {frontHint}
            </span>
          </span>
          <span className="relative col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center overflow-hidden rounded-[2rem] border border-white/80 bg-[linear-gradient(165deg,#9fe6d2_0%,var(--mint-teal-soft)_55%,#eaf7f5_100%)] p-7 shadow-[0_14px_32px_-14px_rgba(11,122,107,0.45)] transition hover:border-[var(--mint-teal)] [backface-visibility:hidden] [transform:rotateY(180deg)] sm:min-h-[320px] sm:p-10">
            <span
              aria-hidden="true"
              className="pointer-events-none absolute -left-8 -top-8 h-32 w-32 rounded-full opacity-60 [background-image:radial-gradient(rgba(14,159,138,0.35)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
            />
            <span
              aria-hidden="true"
              className="pointer-events-none absolute -bottom-10 -right-10 h-36 w-36 rounded-full opacity-50 [background-image:radial-gradient(rgba(14,159,138,0.3)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
            />
            <span className="relative">{back}</span>
            <span className="relative mt-8 self-center rounded-full border border-[var(--mint-teal)]/25 bg-white/85 px-4 py-1.5 text-center text-xs font-semibold text-[var(--mint-teal-dark)] shadow-sm">
              <span aria-hidden="true">{"\u21bb "}</span>
              {backHint}
            </span>
          </span>
        </span>
      </button>
      {/* 貼紙裝飾：固定在卡片四角，翻面時不跟著轉 */}
      <span
        aria-hidden="true"
        className="pointer-events-none absolute left-3 top-3 z-10 grid h-9 w-9 rotate-[-12deg] place-items-center rounded-full bg-white/95 text-lg text-amber-400 shadow-md ring-1 ring-black/5"
      >
        {"\u2726"}
      </span>
      <span
        aria-hidden="true"
        className="pointer-events-none absolute right-3 top-3 z-10 grid h-8 w-8 rotate-[10deg] place-items-center rounded-full bg-white/95 text-base text-emerald-500 shadow-md ring-1 ring-black/5"
      >
        {"\u2740"}
      </span>
      <span
        aria-hidden="true"
        className="pointer-events-none absolute bottom-3 left-3 z-10 grid h-8 w-8 rotate-[-8deg] place-items-center rounded-full bg-white/95 text-base text-orange-400 shadow-md ring-1 ring-black/5"
      >
        {"\u270e"}
      </span>
      {/* Novi 從右下角探頭：放在翻面容器外，翻面時保持不動、不鏡像 */}
      <img
        src="/brand/novi-stellar-avatar.png"
        alt=""
        aria-hidden="true"
        className="pointer-events-none absolute -bottom-2 -right-2 z-10 h-16 w-16 rotate-6 rounded-full object-cover shadow-lg ring-4 ring-white sm:h-20 sm:w-20"
      />
    </div>
  );
}
