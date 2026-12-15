"use client";

import type { ReactNode } from "react";

/**
 * 段考單字翻面卡片。翻面行為（3D rotateY、perspective、onFlip、front/back
 * 內容）與資料接線原封不動；`variant` 只分支「裝飾」：
 *
 * - `vocab`（單字卡，預設）：乾淨簡單 — 白底／淺薄荷底、2px 邊框、沒有
 *   貼紙、沒有 Novi 探頭。專心認字，不搶戲。
 * - `memory`（記憶卡）：可愛薄荷風 Style B — 薄荷／金黃卡面、3px 邊框、
 *   圓點裝飾、三張貼紙（會輕輕搖）、Novi 從右下角探頭（會輕輕浮動）。
 *   兩種模式一眼就能分清楚，這就是 Wei 2026-12-11 要的差異。
 *
 * 貼紙與頭像皆為 pointer-events-none / aria-hidden，不影響點擊與無障礙；
 * 翻面動畫沿用 motion-reduce:transition-none，貼紙／Novi 的浮動動畫由
 * globals.css 的全域 reduced-motion 開關一併關掉。
 */
export function ExamVocabularyFlashcard({
  front,
  back,
  flipped,
  onFlip,
  frontHint = "點一下翻面看答案",
  backHint = "點一下翻回提示",
  label,
  variant = "vocab",
}: {
  front: ReactNode;
  back: ReactNode;
  flipped: boolean;
  onFlip: () => void;
  frontHint?: string;
  backHint?: string;
  label: string;
  variant?: "vocab" | "memory";
}) {
  const isMemory = variant === "memory";
  const frontBg = isMemory ? "bg-[#d9f2ee]" : "bg-white";
  const backBg = isMemory ? "bg-[#fef3c7]" : "bg-[#eaf7f5]";
  const border = isMemory ? "border-[3px]" : "border-2";
  return (
    <div className="relative" data-variant={variant}>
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
          <span className={`relative col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center overflow-hidden rounded-[28px] ${border} border-[#1e293b] ${frontBg} p-7 shadow-[0_4px_0_#1e293b] transition [backface-visibility:hidden] sm:min-h-[320px] sm:p-10`}>
            {isMemory && (
              <>
                <span
                  aria-hidden="true"
                  className="pointer-events-none absolute -left-8 -top-8 h-32 w-32 rounded-full opacity-60 [background-image:radial-gradient(rgba(14,159,138,0.35)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
                />
                <span
                  aria-hidden="true"
                  className="pointer-events-none absolute -bottom-10 -right-10 h-36 w-36 rounded-full opacity-50 [background-image:radial-gradient(rgba(14,159,138,0.3)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
                />
              </>
            )}
            <span className="relative">{front}</span>
            <span className="relative mt-8 self-center rounded-full border border-[var(--mint-teal)]/25 bg-white/85 px-4 py-1.5 text-center text-xs font-semibold text-[var(--mint-teal-dark)] shadow-sm">
              <span aria-hidden="true">{"\u21bb "}</span>
              {frontHint}
            </span>
          </span>
          <span className={`relative col-start-1 row-start-1 flex min-h-[280px] flex-col justify-center overflow-hidden rounded-[28px] ${border} border-[#1e293b] ${backBg} p-7 shadow-[0_4px_0_#1e293b] transition [backface-visibility:hidden] [transform:rotateY(180deg)] sm:min-h-[320px] sm:p-10`}>
            {isMemory && (
              <>
                <span
                  aria-hidden="true"
                  className="pointer-events-none absolute -left-8 -top-8 h-32 w-32 rounded-full opacity-60 [background-image:radial-gradient(rgba(14,159,138,0.35)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
                />
                <span
                  aria-hidden="true"
                  className="pointer-events-none absolute -bottom-10 -right-10 h-36 w-36 rounded-full opacity-50 [background-image:radial-gradient(rgba(14,159,138,0.3)_1.2px,transparent_1.6px)] [background-size:12px_12px]"
                />
              </>
            )}
            <span className="relative">{back}</span>
            <span className="relative mt-8 self-center rounded-full border border-[var(--mint-teal)]/25 bg-white/85 px-4 py-1.5 text-center text-xs font-semibold text-[var(--mint-teal-dark)] shadow-sm">
              <span aria-hidden="true">{"\u21bb "}</span>
              {backHint}
            </span>
          </span>
        </span>
      </button>
      {isMemory && (
        <>
          {/* 貼紙裝飾：固定在卡片四角，翻面時不跟著轉，會輕輕搖 */}
          <span
            aria-hidden="true"
            className="flashcard-memory-sticker pointer-events-none absolute left-3 top-3 z-10 grid h-9 w-9 rotate-[-12deg] place-items-center rounded-full border-2 border-[#1e293b] bg-white/95 text-lg text-amber-400 shadow-[0_3px_0_#1e293b]"
          >
            {"\u2726"}
          </span>
          <span
            aria-hidden="true"
            className="flashcard-memory-sticker pointer-events-none absolute right-3 top-3 z-10 grid h-8 w-8 rotate-[10deg] place-items-center rounded-full border-2 border-[#1e293b] bg-white/95 text-base text-emerald-500 shadow-[0_3px_0_#1e293b]"
            style={{ animationDelay: "0.7s" }}
          >
            {"\u2740"}
          </span>
          <span
            aria-hidden="true"
            className="flashcard-memory-sticker pointer-events-none absolute bottom-3 left-3 z-10 grid h-8 w-8 rotate-[-8deg] place-items-center rounded-full border-2 border-[#1e293b] bg-white/95 text-base text-orange-400 shadow-[0_3px_0_#1e293b]"
            style={{ animationDelay: "1.4s" }}
          >
            {"\u270e"}
          </span>
          {/* Novi 從右下角探頭：放在翻面容器外，翻面時保持不動、不鏡像。
              手寫 /_next/image 的 w 必須是 next.config images 允許的尺寸
              （imageSizes/deviceSizes），寫 160 會被 optimizer 回 400、
              只剩白色 ring 看不到圖（Wei 2026-12-15 截圖）；64–80px
              顯示用 w=256（retina 清楚且在允許清單內）。 */}
          <img
            src="/_next/image?url=%2Fbrand%2Fnovi-stellar-avatar.png&w=256&q=75" loading="lazy" decoding="async"
            alt=""
            aria-hidden="true"
            className="flashcard-memory-novi pointer-events-none absolute -bottom-2 -right-2 z-10 h-16 w-16 rotate-6 rounded-full bg-white object-cover shadow-lg ring-4 ring-white sm:h-20 sm:w-20"
          />
        </>
      )}
    </div>
  );
}
