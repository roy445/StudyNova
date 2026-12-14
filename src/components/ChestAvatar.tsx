"use client";

import { useId } from "react";

/**
 * 寶箱專屬 Novi 頭像（Wei 2026-12-14 專屬化修正）。
 *
 * 舊版只是「預設機器人 + 漸層底 + emoji 徽章」，和任何人都能用的
 * 預設 3 隻機器人幾乎一樣，專屬感是假的。這裡改成三隻真正不同的
 * Novi：輪廓、配件、臉型、配色全部不同，小尺寸（38px 導覽列）也
 * 一眼分得出來：
 * - chest-silver-novi 銀月 Novi：尖頂月亮兜帽 + 銀色鎧甲 + 月亮耳環，瞇瞇彎月眼。
 * - chest-aurora-novi 極光 Novi：極光緞帶髮 + 傾斜光環，星星眼。
 * - chest-legend-novi 傳說 Novi：金色皇冠 + 紅披風 + 王座，銳利琥珀眼。
 *
 * 只能開寶箱取得（不在商店可購買目錄），裝備仍走原本的
 * owned-only 流程，這個元件只負責「長什麼樣」。
 * 動畫是輕微的（漂浮／耳環擺動／緞帶流動／皇冠微光），
 * 並尊重 prefers-reduced-motion。
 */

export const CHEST_AVATAR_CODES = ["chest-silver-novi", "chest-aurora-novi", "chest-legend-novi"] as const;
export type ChestAvatarCode = (typeof CHEST_AVATAR_CODES)[number];

export const CHEST_AVATAR_LABELS: Record<ChestAvatarCode, string> = {
  "chest-silver-novi": "銀月 Novi",
  "chest-aurora-novi": "極光 Novi",
  "chest-legend-novi": "傳說 Novi",
};

export function isChestAvatarCode(code: string | null | undefined): code is ChestAvatarCode {
  return code != null && (CHEST_AVATAR_CODES as readonly string[]).includes(code);
}

/** 動畫樣式自帶在元件裡（不依賴 globals.css），reduced-motion 時全部停下。 */
const CHEST_AVATAR_CSS = `
.ca-bob{animation:ca-bob 3.6s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
.ca-swing{animation:ca-swing 2.8s ease-in-out infinite;transform-box:fill-box;transform-origin:top center}
.ca-drift{animation:ca-drift 5s ease-in-out infinite alternate}
.ca-drift-slow{animation:ca-drift 7s ease-in-out infinite alternate-reverse}
.ca-halo{animation:ca-halo 3.2s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
.ca-shine{animation:ca-shine 2.6s ease-in-out infinite}
.ca-gem{animation:ca-gem 2.4s ease-in-out infinite;transform-box:fill-box;transform-origin:center}
@keyframes ca-bob{0%,100%{transform:translateY(0)}50%{transform:translateY(-1.6px)}}
@keyframes ca-swing{0%,100%{transform:rotate(-9deg)}50%{transform:rotate(9deg)}}
@keyframes ca-drift{from{transform:translateX(-2.4px)}to{transform:translateX(2.4px)}}
@keyframes ca-halo{0%,100%{transform:translateY(0) scale(1);opacity:.95}50%{transform:translateY(-1.8px) scale(1.05);opacity:1}}
@keyframes ca-shine{0%,100%{opacity:.25}50%{opacity:.95}}
@keyframes ca-gem{0%,100%{transform:scale(1)}50%{transform:scale(1.14)}}
@media (prefers-reduced-motion: reduce){
.ca-bob,.ca-swing,.ca-drift,.ca-drift-slow,.ca-halo,.ca-shine,.ca-gem{animation:none}
}
`;

function SilverMoonNovi({ uid }: { uid: string }) {
  return (
    <g>
      <defs>
        <radialGradient id={`${uid}-bg`} cx="50%" cy="38%" r="75%">
          <stop offset="0%" stopColor="#475569" />
          <stop offset="55%" stopColor="#1e293b" />
          <stop offset="100%" stopColor="#0b1120" />
        </radialGradient>
        <linearGradient id={`${uid}-silver`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#f8fafc" />
          <stop offset="45%" stopColor="#cbd5e1" />
          <stop offset="100%" stopColor="#7d8ea8" />
        </linearGradient>
        <linearGradient id={`${uid}-hood`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#e8eef7" />
          <stop offset="100%" stopColor="#8fa3bf" />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill={`url(#${uid}-bg)`} />
      {/* 夜空星點 + 背景大彎月 */}
      <path d="M84 6a13 13 0 1 0 9 22A16 16 0 0 1 84 6z" fill="#e2e8f0" opacity="0.28" />
      <circle cx="14" cy="16" r="1.8" fill="#fff" opacity="0.9" />
      <circle cx="24" cy="8" r="1.3" fill="#fff" opacity="0.7" />
      <circle cx="90" cy="44" r="1.6" fill="#fff" opacity="0.8" />
      <circle cx="8" cy="52" r="1.4" fill="#fff" opacity="0.6" />
      <path className="ca-shine" d="M16 30l1.2 3 3 1.2-3 1.2L16 38.4l-1.2-3-3-1.2 3-1.2z" fill="#fde68a" />
      <g className="ca-bob">
        {/* 尖頂月亮兜帽：和預設機器人的圓頭完全不同的輪廓 */}
        <path
          data-chest-part="crescent-hood"
          d="M50 3 L79 33 C85 52 81 72 69 84 L31 84 C19 72 15 52 21 33 Z"
          fill={`url(#${uid}-hood)`}
          stroke="#f1f5f9"
          strokeWidth="2.5"
          strokeLinejoin="round"
        />
        {/* 兜帽內側陰影開口 */}
        <path d="M50 16 L70 37 C74 52 70 67 61 75 L39 75 C30 67 26 52 30 37 Z" fill="#334155" />
        {/* 帽尖垂下的小彎月墜飾 */}
        <g className="ca-swing">
          <path d="M50 3v7" stroke="#fde68a" strokeWidth="2" strokeLinecap="round" />
          <path data-chest-part="hood-moon-charm" d="M54 9a6.5 6.5 0 1 0 4 11A8 8 0 0 1 54 9z" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.4" strokeLinejoin="round" />
        </g>
        {/* 盾形臉（尖下巴），不是預設的圓角矩形 */}
        <path
          data-chest-part="shield-face"
          d="M33 38 C33 31 67 31 67 38 C67 57 60 69 50 73 C40 69 33 57 33 38 Z"
          fill="#16233a"
          stroke="#cbd5e1"
          strokeWidth="2.5"
          strokeLinejoin="round"
        />
        {/* 瞇瞇彎月眼 + 小圓嘴 */}
        <path d="M37 48c2.4-3.2 6.6-3.2 9 0" fill="none" stroke="#e2e8f0" strokeWidth="3.4" strokeLinecap="round" />
        <path d="M54 48c2.4-3.2 6.6-3.2 9 0" fill="none" stroke="#e2e8f0" strokeWidth="3.4" strokeLinecap="round" />
        <circle cx="50" cy="59" r="2.6" fill="none" stroke="#fda4af" strokeWidth="2.4" />
        <circle cx="38" cy="56" r="3.6" fill="#a5b4fc" opacity="0.65" />
        <circle cx="62" cy="56" r="3.6" fill="#a5b4fc" opacity="0.65" />
        {/* 銀色耳罩 */}
        <circle cx="30" cy="52" r="5" fill={`url(#${uid}-silver)`} stroke="#f8fafc" strokeWidth="2" />
        <circle cx="70" cy="52" r="5" fill={`url(#${uid}-silver)`} stroke="#f8fafc" strokeWidth="2" />
        {/* 月亮耳環：右耳垂下，輕輕擺動 */}
        <g className="ca-swing" data-chest-part="moon-earring">
          <path d="M70 57v6" stroke="#fde68a" strokeWidth="2" strokeLinecap="round" strokeDasharray="0.5 3.4" />
          <path d="M74.5 61a7 7 0 1 0 4.4 12A8.6 8.6 0 0 1 74.5 61z" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.5" strokeLinejoin="round" />
        </g>
        {/* 銀色鎧甲：肩甲 + 胸甲 + 彎月徽記 */}
        <g data-chest-part="silver-armor">
          <ellipse cx="23" cy="88" rx="13" ry="10" fill={`url(#${uid}-silver)`} stroke="#f8fafc" strokeWidth="2.5" />
          <ellipse cx="77" cy="88" rx="13" ry="10" fill={`url(#${uid}-silver)`} stroke="#f8fafc" strokeWidth="2.5" />
          <circle cx="20" cy="85" r="1.8" fill="#64748b" />
          <circle cx="80" cy="85" r="1.8" fill="#64748b" />
          <path d="M36 78 L64 78 L70 100 L30 100 Z" fill={`url(#${uid}-silver)`} stroke="#f8fafc" strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M50 82v18" stroke="#94a3b8" strokeWidth="2" strokeLinecap="round" />
          <path className="ca-gem" d="M54 84a6 6 0 1 0 3.8 10.4A7.4 7.4 0 0 1 54 84z" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.3" strokeLinejoin="round" />
        </g>
      </g>
    </g>
  );
}

function AuroraNovi({ uid }: { uid: string }) {
  return (
    <g>
      <defs>
        <linearGradient id={`${uid}-bg`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#042f2e" />
          <stop offset="55%" stopColor="#1e1b4b" />
          <stop offset="100%" stopColor="#3b0764" />
        </linearGradient>
        <linearGradient id={`${uid}-ribbon`} x1="0" y1="0" x2="1" y2="0">
          <stop offset="0%" stopColor="#2dd4bf" />
          <stop offset="50%" stopColor="#818cf8" />
          <stop offset="100%" stopColor="#e879f9" />
        </linearGradient>
        <linearGradient id={`${uid}-hair`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#5eead4" />
          <stop offset="55%" stopColor="#38bdf8" />
          <stop offset="100%" stopColor="#a78bfa" />
        </linearGradient>
        <linearGradient id={`${uid}-shell`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#ccfbf1" />
          <stop offset="55%" stopColor="#a5b4fc" />
          <stop offset="100%" stopColor="#c084fc" />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill={`url(#${uid}-bg)`} />
      {/* 背景極光緞帶（流動） */}
      <g data-chest-part="aurora-ribbons" fill="none" strokeLinecap="round">
        <path className="ca-drift" d="M-6 20 C22 6 44 30 70 16 C86 8 98 14 108 8" stroke={`url(#${uid}-ribbon)`} strokeWidth="9" opacity="0.55" />
        <path className="ca-drift-slow" d="M-8 34 C20 20 46 42 72 28 C88 20 100 26 110 20" stroke={`url(#${uid}-ribbon)`} strokeWidth="6" opacity="0.4" />
        <path className="ca-drift" d="M-6 8 C24 -4 48 16 74 4 C90 -3 100 2 108 -2" stroke="#5eead4" strokeWidth="4" opacity="0.5" />
      </g>
      <circle cx="12" cy="58" r="1.7" fill="#fff" opacity="0.85" />
      <circle cx="90" cy="62" r="1.5" fill="#fff" opacity="0.75" />
      <circle cx="84" cy="44" r="1.2" fill="#fff" opacity="0.7" />
      <path className="ca-shine" d="M88 76l1.3 3.2 3.2 1.3-3.2 1.3L88 85l-1.3-3.2-3.2-1.3 3.2-1.3z" fill="#a5f3fc" />
      <g className="ca-bob">
        {/* 兩側長緞帶髮：垂到畫面底部，輪廓和預設機器人完全不同 */}
        <path
          data-chest-part="ribbon-hair"
          d="M28 34 C16 48 20 66 12 84 C10 90 14 96 19 94 C28 90 30 76 29 62 C28 50 30 42 34 36 Z"
          fill={`url(#${uid}-hair)`}
          opacity="0.95"
        />
        <path
          d="M72 34 C84 48 80 66 88 84 C90 90 86 96 81 94 C72 90 70 76 71 62 C72 50 70 42 66 36 Z"
          fill={`url(#${uid}-hair)`}
          opacity="0.95"
        />
        {/* 傾斜光環 */}
        <g className="ca-halo" data-chest-part="aurora-halo">
          <ellipse cx="50" cy="15" rx="21" ry="6.5" fill="none" stroke={`url(#${uid}-ribbon)`} strokeWidth="4.5" transform="rotate(-9 50 15)" />
          <ellipse cx="50" cy="15" rx="21" ry="6.5" fill="none" stroke="#ffffff" strokeWidth="1.4" opacity="0.75" transform="rotate(-9 50 15)" />
        </g>
        {/* 高橢圓頭殼 */}
        <ellipse cx="50" cy="50" rx="25" ry="29" fill={`url(#${uid}-shell)`} stroke="#ffffff" strokeWidth="3" />
        {/* 額頭寶石 */}
        <path className="ca-gem" data-chest-part="forehead-gem" d="M50 25l5 7-5 7-5-7z" fill="#2dd4bf" stroke="#ffffff" strokeWidth="1.8" strokeLinejoin="round" />
        {/* 深色橢圓臉 */}
        <ellipse cx="50" cy="55" rx="18.5" ry="20" fill="#141b3d" />
        {/* 星星眼 */}
        <path data-chest-part="star-eyes" d="M41 47l1.9 4.6 4.6 1.9-4.6 1.9L41 60l-1.9-4.6-4.6-1.9 4.6-1.9z" fill="#67e8f9" />
        <path d="M59 47l1.9 4.6 4.6 1.9-4.6 1.9L59 60l-1.9-4.6-4.6-1.9 4.6-1.9z" fill="#f0abfc" />
        <path d="M44 67c2 2.4 4 1.2 6 2.6 2-1.4 4-.2 6-2.6" fill="none" stroke="#ffffff" strokeWidth="2.8" strokeLinecap="round" />
        <circle cx="37" cy="63" r="3.8" fill="#f9a8d4" opacity="0.8" />
        <circle cx="63" cy="63" r="3.8" fill="#f9a8d4" opacity="0.8" />
        {/* 長袍 + 極光斜肩帶 */}
        <g data-chest-part="aurora-robe">
          <path d="M34 80 C40 75 60 75 66 80 L72 100 L28 100 Z" fill="#312e81" stroke="#a5b4fc" strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M34 82 L68 96 L66 100 L32 87 Z" fill={`url(#${uid}-ribbon)`} opacity="0.9" />
          <path className="ca-gem" d="M50 84l4.4 5.6L50 95l-4.4-5.4z" fill="#5eead4" stroke="#ffffff" strokeWidth="1.6" strokeLinejoin="round" />
        </g>
      </g>
    </g>
  );
}

function LegendNovi({ uid }: { uid: string }) {
  return (
    <g>
      <defs>
        <radialGradient id={`${uid}-bg`} cx="50%" cy="34%" r="78%">
          <stop offset="0%" stopColor="#92400e" />
          <stop offset="55%" stopColor="#571c12" />
          <stop offset="100%" stopColor="#2a0a08" />
        </radialGradient>
        <linearGradient id={`${uid}-gold`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#fef3c7" />
          <stop offset="45%" stopColor="#fbbf24" />
          <stop offset="100%" stopColor="#b45309" />
        </linearGradient>
        <linearGradient id={`${uid}-cape`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="#dc2626" />
          <stop offset="100%" stopColor="#7f1d1d" />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill={`url(#${uid}-bg)`} />
      {/* 王座背板：高拱門 + 雙柱 + 頂端寶石 */}
      <g data-chest-part="throne">
        <path d="M22 100 L22 38 C22 18 78 18 78 38 L78 100 Z" fill="#4c0519" stroke={`url(#${uid}-gold)`} strokeWidth="3.5" strokeLinejoin="round" />
        <path d="M29 100 L29 42 C29 26 71 26 71 42 L71 100" fill="none" stroke="#f59e0b" strokeWidth="1.8" opacity="0.65" />
        <rect x="14" y="34" width="9" height="66" rx="3" fill="#7f1d1d" stroke={`url(#${uid}-gold)`} strokeWidth="2.5" />
        <rect x="77" y="34" width="9" height="66" rx="3" fill="#7f1d1d" stroke={`url(#${uid}-gold)`} strokeWidth="2.5" />
        <circle cx="18.5" cy="30" r="5" fill={`url(#${uid}-gold)`} stroke="#fff7ed" strokeWidth="1.8" />
        <circle cx="81.5" cy="30" r="5" fill={`url(#${uid}-gold)`} stroke="#fff7ed" strokeWidth="1.8" />
        <path className="ca-gem" d="M50 8l5.5 7L50 22l-5.5-7z" fill="#ef4444" stroke="#fde68a" strokeWidth="2" strokeLinejoin="round" />
      </g>
      <g className="ca-bob">
        {/* 紅披風：從肩膀向兩側展開到畫面邊緣 */}
        <path
          data-chest-part="cape"
          d="M32 66 C18 72 10 86 8 100 L34 100 C32 88 31 76 32 66 Z"
          fill={`url(#${uid}-cape)`}
          stroke="#fbbf24"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        <path
          d="M68 66 C82 72 90 86 92 100 L66 100 C68 88 69 76 68 66 Z"
          fill={`url(#${uid}-cape)`}
          stroke="#fbbf24"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        {/* 六角形頭殼（寬下顎），和預設圓角矩形不同 */}
        <path
          data-chest-part="hex-head"
          d="M31 34 L69 34 L75 52 L65 71 L35 71 L25 52 Z"
          fill={`url(#${uid}-gold)`}
          stroke="#fff7ed"
          strokeWidth="3"
          strokeLinejoin="round"
        />
        <path d="M35 40 L65 40 L69 52 L62 65 L38 65 L31 52 Z" fill="#2b1608" />
        {/* 銳利眉 + 琥珀眼 + 自信挑嘴 */}
        <path d="M36 46 L46 49" stroke="#fbbf24" strokeWidth="3.4" strokeLinecap="round" />
        <path d="M64 46 L54 49" stroke="#fbbf24" strokeWidth="3.4" strokeLinecap="round" />
        <path data-chest-part="amber-eyes" d="M41 50l3.4 4L41 58l-3.4-4z" fill="#fbbf24" />
        <path d="M59 50l3.4 4L59 58l-3.4-4z" fill="#fbbf24" />
        <path d="M43 62c4 2.6 9.4 2.2 13-1.4" fill="none" stroke="#ffffff" strokeWidth="3" strokeLinecap="round" />
        {/* 金色皇冠：三尖 + 三顆寶石，輕微閃光 */}
        <g data-chest-part="gold-crown">
          <path
            d="M27 37 L22 13 L39 25 L50 7 L61 25 L78 13 L73 37 Z"
            fill={`url(#${uid}-gold)`}
            stroke="#fff7ed"
            strokeWidth="2.8"
            strokeLinejoin="round"
          />
          <rect x="27" y="33" width="46" height="6" rx="3" fill="#d97706" stroke="#fff7ed" strokeWidth="1.6" />
          <circle cx="22" cy="11" r="3.6" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.6" />
          <circle cx="50" cy="5.5" r="4" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.6" />
          <circle cx="78" cy="11" r="3.6" fill="#fde68a" stroke="#fff7ed" strokeWidth="1.6" />
          <circle cx="38" cy="29" r="3.2" fill="#2dd4bf" stroke="#ffffff" strokeWidth="1.4" />
          <circle cx="50" cy="27" r="3.8" fill="#ef4444" stroke="#ffffff" strokeWidth="1.4" />
          <circle cx="62" cy="29" r="3.2" fill="#a78bfa" stroke="#ffffff" strokeWidth="1.4" />
          <path className="ca-shine" d="M66 16l1.4 3.4 3.4 1.4-3.4 1.4L66 25.6l-1.4-3.4-3.4-1.4 3.4-1.4z" fill="#ffffff" />
        </g>
        {/* 金色肩甲 + 胸甲 + 王座大寶石 */}
        <g data-chest-part="gold-armor">
          <ellipse cx="27" cy="82" rx="12" ry="9" fill={`url(#${uid}-gold)`} stroke="#fff7ed" strokeWidth="2.5" />
          <ellipse cx="73" cy="82" rx="12" ry="9" fill={`url(#${uid}-gold)`} stroke="#fff7ed" strokeWidth="2.5" />
          <path d="M36 74 L64 74 L69 100 L31 100 Z" fill={`url(#${uid}-gold)`} stroke="#fff7ed" strokeWidth="2.5" strokeLinejoin="round" />
          <path className="ca-gem" data-chest-part="throne-gem" d="M50 79l6.5 8L50 96l-6.5-9z" fill="#ef4444" stroke="#ffffff" strokeWidth="2" strokeLinejoin="round" />
          <path d="M50 79l6.5 8H43.5z" fill="#fca5a5" opacity="0.85" />
        </g>
      </g>
    </g>
  );
}

/**
 * 寶箱專屬頭像本體。code 不是三款之一時回 null，
 * 讓 UserAvatar 落回上傳頭像／預設機器人的原本邏輯。
 */
export function ChestAvatar({ code, size = 40 }: { code: string | null | undefined; size?: number }) {
  const rawId = useId().replace(/[^a-zA-Z0-9]/g, "");
  if (!isChestAvatarCode(code)) return null;
  const uid = `chest-${code.replace(/[^a-z]/g, "")}-${rawId}`;
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 100 100"
      width={size}
      height={size}
      className="block h-full w-full"
      data-chest-avatar={code}
      role="presentation"
    >
      <style>{CHEST_AVATAR_CSS}</style>
      {code === "chest-silver-novi" && <SilverMoonNovi uid={uid} />}
      {code === "chest-aurora-novi" && <AuroraNovi uid={uid} />}
      {code === "chest-legend-novi" && <LegendNovi uid={uid} />}
    </svg>
  );
}
