"use client";

import Image from "next/image";

/**
 * Novi IP 貼圖：以新版小機器人（/brand/novi-stellar-avatar.png）為準——
 * 全站只有這一個 Novi 外觀，貼圖也一樣；表情靠周圍的配件表達
 * （打招呼的「嗨」泡泡、思考的問號、稱讚的星星、加油的彩帶、困惑的問號、深夜的月亮），
 * 不是換一張臉。貼圖是裝飾用的靜態圖，不代表任何 AI 能力；出現時機一律綁真實事件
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

function Sparkle({ x, y, s = 1, fill = "#EAB308" }: { x: number; y: number; s?: number; fill?: string }) {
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

/**
 * Novi 貼圖：中央是小機器人圓形頭像，周圍的配件表示情緒。
 * 配件座標沿用 120x120 的貼圖座標空間，泡泡／星星／彩帶／月亮都貼在頭像邊緣。
 */
export function NoviSticker({ kind, size = 72, className = "" }: { kind: NoviStickerKind; size?: number; className?: string }) {
  const tilted = kind === "confused";
  return (
    <div
      role="img"
      aria-label={STICKER_LABEL[kind]}
      className={className}
      style={{ position: "relative", width: size, height: size, flex: "none", transform: tilted ? "rotate(-7deg)" : undefined, filter: "drop-shadow(0 4px 8px rgba(2,6,23,.45))" }}
    >
      <Image src="/brand/novi-stellar-avatar.png" width={size} height={size} sizes={`${size}px`} alt="" className="h-full w-full rounded-full object-cover" />
      <svg
        width={size}
        height={size}
        viewBox="0 0 120 120"
        fill="none"
        aria-hidden="true"
        className="absolute inset-0"
        style={{ fontFamily: HANDWRITING_FONT_FAMILY, pointerEvents: "none" }}
      >
        {/* 表情配件 */}
        {kind === "hello" && (
          <g>
            <circle cx="34" cy="38" r="2.5" fill="#fff" stroke="#1cb0f6" strokeWidth="1" />
            <circle cx="40" cy="44" r="1.8" fill="#fff" stroke="#1cb0f6" strokeWidth="1" />
            <circle cx="25" cy="24" r="11" fill="#fff" stroke="#1cb0f6" strokeWidth="1.5" />
            <text x="25" y="29" textAnchor="middle" fontSize="13" fill="#1E293B">嗨</text>
          </g>
        )}
        {kind === "thinking" && (
          <g>
            <circle cx="84" cy="40" r="3.5" fill="#fff" stroke="#8b5cf6" strokeWidth="1" />
            <circle cx="77" cy="48" r="2.5" fill="#fff" stroke="#8b5cf6" strokeWidth="1" />
            <circle cx="94" cy="26" r="12" fill="#fff" stroke="#8b5cf6" strokeWidth="1.5" />
            <text x="94" y="31" textAnchor="middle" fontSize="14" fill="#8b5cf6">？</text>
          </g>
        )}
        {kind === "great" && (
          <g>
            <Sparkle x={24} y={20} />
            <Sparkle x={97} y={18} s={0.8} fill="#0b6fa4" />
          </g>
        )}
        {kind === "cheer" && (
          <g>
            <rect x="18" y="30" width="6" height="3" rx="1" fill="#ff7ab8" transform="rotate(30 21 31)" />
            <rect x="96" y="34" width="6" height="3" rx="1" fill="#EAB308" transform="rotate(-25 99 35)" />
            <rect x="90" y="14" width="5" height="3" rx="1" fill="#8b5cf6" transform="rotate(15 92 15)" />
            <circle cx="14" cy="54" r="2.5" fill="#1cb0f6" />
            <circle cx="106" cy="58" r="2.5" fill="#0E9F8A" />
            <circle cx="24" cy="16" r="2" fill="#ff7ab8" />
          </g>
        )}
        {kind === "confused" && (
          <g>
            <circle cx="94" cy="28" r="10" fill="#fff" stroke="#B45309" strokeWidth="1.5" />
            <text x="94" y="33" textAnchor="middle" fontSize="12" fill="#B45309">？</text>
          </g>
        )}
        {kind === "night" && (
          <g>
            <path d="M96 10a9 9 0 1 0 3 17 7.2 7.2 0 1 1 -3 -17Z" fill="#EAB308" stroke="#fff" strokeWidth="1" />
            <text x="18" y="32" fontSize="14" fill="#b9cde5">Z</text>
            <text x="29" y="24" fontSize="10" fill="#b9cde5">z</text>
          </g>
        )}
      </svg>
    </div>
  );
}
