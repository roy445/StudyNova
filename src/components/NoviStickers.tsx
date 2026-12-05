"use client";

import { useId } from "react";

/**
 * Novi IP 貼圖：以 NoviAvatar（brand.tsx）的經典 SVG 造型為準——
 * 白色圓潤機身、深色臉部面板、青色發光眼睛、頭頂天線、底部光圈，絕不是人形。
 * 貼圖是裝飾用的靜態 SVG，不代表任何 AI 能力；出現時機一律綁真實事件
 * （打招呼、思考中、套用成功、發生錯誤、深夜）。
 *
 * 手寫字體：站內視覺筆記用的是 Noto Sans CJK（不是手寫體），
 * 所以這裡改用 Google Fonts 的 Ma Shan Zheng（中文毛筆手寫）＋ Caveat（拉丁手寫），
 * 以 <style> @import 在執行期載入（不動 globals.css）；載入失敗時退回 cursive，
 * 不影響功能。
 */

export type NoviStickerKind = "hello" | "thinking" | "great" | "cheer" | "confused" | "night";

export const HANDWRITING_FONT_FAMILY = "'Ma Shan Zheng', 'Caveat', 'Comic Sans MS', 'Chalkboard SE', cursive";

const STICKER_LABEL: Record<NoviStickerKind, string> = {
  hello: "Novi 打招呼",
  thinking: "Novi 思考中",
  great: "Novi 稱讚你做得很好",
  cheer: "Novi 為你加油",
  confused: "Novi 有點困惑",
  night: "Novi 提醒你夜深了",
};

/** 在頁面掛載一次即可：載入手寫字體（Ma Shan Zheng＋Caveat）。 */
export function HandwritingFontLoader() {
  return (
    <style>{`@import url('https://fonts.googleapis.com/css2?family=Ma+Shan+Zheng&family=Caveat:wght@600&display=swap');`}</style>
  );
}

/** 手寫風格小字（問候、鼓勵等），字體載入前後都能正常顯示。 */
export function HandwrittenNote({ children, className = "" }: { children: React.ReactNode; className?: string }) {
  return (
    <span
      className={className}
      style={{ fontFamily: HANDWRITING_FONT_FAMILY, display: "inline-block", transform: "rotate(-1.2deg)" }}
    >
      {children}
    </span>
  );
}

function Sparkle({ x, y, s = 1, fill = "#ffc857" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <path
      d={`M0 ${-5 * s} L${1.5 * s} ${-1.5 * s} L${5 * s} 0 L${1.5 * s} ${1.5 * s} L0 ${5 * s} L${-1.5 * s} ${1.5 * s} L${-5 * s} 0 L${-1.5 * s} ${-1.5 * s} Z`}
      transform={`translate(${x} ${y})`}
      fill={fill}
      stroke="#fff"
      strokeWidth="0.8"
    />
  );
}

export function NoviSticker({ kind, size = 72, className = "" }: { kind: NoviStickerKind; size?: number; className?: string }) {
  const uid = useId().replace(/:/g, "");
  const bodyId = `novi-sticker-body-${uid}`;
  const panelId = `novi-sticker-panel-${uid}`;
  const tilted = kind === "confused";
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 120 120"
      fill="none"
      role="img"
      aria-label={STICKER_LABEL[kind]}
      className={className}
      style={{ fontFamily: HANDWRITING_FONT_FAMILY, filter: "drop-shadow(0 4px 8px rgba(2,6,23,.45))", flex: "none" }}
    >
      <defs>
        <radialGradient id={bodyId} cx="35%" cy="22%" r="82%">
          <stop offset="0%" stopColor="#ffffff" />
          <stop offset="55%" stopColor="#e8f4ff" />
          <stop offset="83%" stopColor="#b9cde5" />
          <stop offset="100%" stopColor="#7895b8" />
        </radialGradient>
        <linearGradient id={panelId} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#172b45" />
          <stop offset="50%" stopColor="#061020" />
          <stop offset="100%" stopColor="#020711" />
        </linearGradient>
      </defs>
      <g transform={tilted ? "rotate(-7 60 65)" : undefined}>
        {/* 底部光圈 */}
        <ellipse cx="60" cy="106" rx="14" ry="3.2" fill="#061a32" stroke="#66e0ff" strokeWidth="1.2" />
        <ellipse cx="60" cy="105" rx="8" ry="1.8" fill="#66e0ff" opacity="0.85" />
        {/* 打招呼的手 */}
        {kind === "hello" && (
          <>
            <path d="M81 60 q9 -6 8 -16" stroke="#d8edff" strokeWidth="5.5" strokeLinecap="round" fill="none" />
            <circle cx="89" cy="42" r="4" fill="#e8f4ff" stroke="#d8edff" strokeWidth="1.5" />
          </>
        )}
        {/* 天線 */}
        <path d="M60 32V22" stroke="#b9cde5" strokeWidth="3" strokeLinecap="round" />
        <circle cx="60" cy="19" r="4.5" fill="#dff7ff" stroke="#66e0ff" strokeWidth="2" />
        <circle cx="60" cy="19" r="1.8" fill="#08bfff" />
        {/* 機身（白色粗邊＝貼圖裁切邊） */}
        <path
          d="M38 58C38 40 48 32 60 32c12 0 22 8 22 26v18c0 14-10 20-22 20S38 90 38 76V58Z"
          fill={`url(#${bodyId})`}
          stroke="#ffffff"
          strokeWidth="5"
          strokeLinejoin="round"
          style={{ paintOrder: "stroke" }}
        />
        {/* 臉部面板 */}
        <rect x="44" y="50" width="32" height="24" rx="11" fill={`url(#${panelId})`} stroke="#66e0ff" strokeOpacity="0.72" strokeWidth="1.6" />
        {/* 眼睛 */}
        {kind === "great" || kind === "cheer" ? (
          <>
            <path d="M50 62q2.5 -4.5 5 0M65 62q2.5 -4.5 5 0" stroke="#ffc857" strokeWidth="2.2" strokeLinecap="round" fill="none" />
          </>
        ) : kind === "thinking" ? (
          <>
            <ellipse cx="55" cy="58" rx="3" ry="4.5" fill="#7c5cff" />
            <ellipse cx="65" cy="58" rx="3" ry="4.5" fill="#7c5cff" />
          </>
        ) : kind === "night" ? (
          <>
            <path d="M50 61q2.5 3.5 5 0M65 61q2.5 3.5 5 0" stroke="#66e0ff" strokeWidth="2" strokeLinecap="round" fill="none" />
          </>
        ) : kind === "confused" ? (
          <>
            <circle cx="55" cy="61" r="3.5" fill="#66e0ff" />
            <text x="66" y="66" textAnchor="middle" fontSize="13" fill="#66e0ff">?</text>
          </>
        ) : (
          <>
            <ellipse cx="55" cy="61" rx="3.8" ry="6.5" fill="#66e0ff" />
            <ellipse cx="65" cy="61" rx="3.8" ry="6.5" fill="#66e0ff" />
          </>
        )}
        {/* 嘴巴 */}
        {kind === "great" || kind === "cheer" ? (
          <ellipse cx="60" cy="82" rx="4.5" ry="3" fill="#06213c" stroke="#66e0ff" strokeWidth="1.2" />
        ) : kind === "thinking" ? (
          <path d="M55 82h10" stroke="#7c5cff" strokeWidth="1.8" strokeLinecap="round" />
        ) : kind === "confused" ? (
          <circle cx="60" cy="82" r="2.2" fill="none" stroke="#66e0ff" strokeWidth="1.5" />
        ) : (
          <path d="M55 81q5 4 10 0" stroke="#7592b3" strokeWidth="1.8" strokeLinecap="round" fill="none" />
        )}
      </g>
      {/* 表情配件 */}
      {kind === "hello" && (
        <g>
          <circle cx="34" cy="38" r="2.5" fill="#fff" stroke="#66e0ff" strokeWidth="1" />
          <circle cx="40" cy="44" r="1.8" fill="#fff" stroke="#66e0ff" strokeWidth="1" />
          <circle cx="25" cy="24" r="11" fill="#fff" stroke="#66e0ff" strokeWidth="1.5" />
          <text x="25" y="29" textAnchor="middle" fontSize="13" fill="#0a2540">嗨</text>
        </g>
      )}
      {kind === "thinking" && (
        <g>
          <circle cx="84" cy="40" r="3.5" fill="#fff" stroke="#7c5cff" strokeWidth="1" />
          <circle cx="77" cy="48" r="2.5" fill="#fff" stroke="#7c5cff" strokeWidth="1" />
          <circle cx="94" cy="26" r="12" fill="#fff" stroke="#7c5cff" strokeWidth="1.5" />
          <text x="94" y="31" textAnchor="middle" fontSize="14" fill="#7c5cff">？</text>
        </g>
      )}
      {kind === "great" && (
        <g>
          <Sparkle x={24} y={20} />
          <Sparkle x={97} y={18} s={0.8} fill="#7dd3fc" />
        </g>
      )}
      {kind === "cheer" && (
        <g>
          <rect x="18" y="30" width="6" height="3" rx="1" fill="#ff7ab8" transform="rotate(30 21 31)" />
          <rect x="96" y="34" width="6" height="3" rx="1" fill="#ffc857" transform="rotate(-25 99 35)" />
          <rect x="90" y="14" width="5" height="3" rx="1" fill="#7c5cff" transform="rotate(15 92 15)" />
          <circle cx="14" cy="54" r="2.5" fill="#37d3ff" />
          <circle cx="106" cy="58" r="2.5" fill="#4ade80" />
          <circle cx="24" cy="16" r="2" fill="#ff7ab8" />
        </g>
      )}
      {kind === "confused" && (
        <g>
          <circle cx="94" cy="28" r="10" fill="#fff" stroke="#f59e0b" strokeWidth="1.5" />
          <text x="94" y="33" textAnchor="middle" fontSize="12" fill="#f59e0b">？</text>
        </g>
      )}
      {kind === "night" && (
        <g>
          <path d="M96 10a9 9 0 1 0 3 17 7.2 7.2 0 1 1 -3 -17Z" fill="#ffc857" stroke="#fff" strokeWidth="1" />
          <text x="18" y="32" fontSize="14" fill="#b9cde5">Z</text>
          <text x="29" y="24" fontSize="10" fill="#b9cde5">z</text>
        </g>
      )}
    </svg>
  );
}
