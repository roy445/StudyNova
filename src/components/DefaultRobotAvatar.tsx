"use client";

import { useId } from "react";
import { defaultRobotVariant, type DefaultRobotVariant } from "@/lib/default-robot";

const PALETTES: Record<DefaultRobotVariant, { bg1: string; bg2: string; body: string; face: string; accent: string; cheek: string }> = {
  "mint-star": { bg1: "#d9f2ee", bg2: "#a7e8dc", body: "#e8fffb", face: "#173f3a", accent: "#0e9f8a", cheek: "#f9a8d4" },
  "blue-headphones": { bg1: "#dbeafe", bg2: "#bfdbfe", body: "#eff6ff", face: "#1e3a5f", accent: "#3b82f6", cheek: "#fda4af" },
  "cream-leaf": { bg1: "#fff7ed", bg2: "#fde68a", body: "#fffbeb", face: "#57351a", accent: "#f59e0b", cheek: "#fb923c" },
};

/**
 * 預設機器人頭像：3 種簡單款式依 seed 固定分配，不可選。
 * 純 SVG，不用圖片檔；小尺寸只保留臉與主要配件。
 */
export function DefaultRobotAvatar({ seed, size = 40 }: { seed?: string | null; size?: number }) {
  const variant = defaultRobotVariant(seed);
  const p = PALETTES[variant];
  const rawId = useId().replace(/[^a-zA-Z0-9]/g, "");
  const gradId = `robot-bg-${rawId}`;
  return (
    <svg aria-hidden="true" viewBox="0 0 100 100" width={size} height={size} className="block h-full w-full" data-default-robot={variant}>
      <defs>
        <linearGradient id={gradId} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor={p.bg1} />
          <stop offset="100%" stopColor={p.bg2} />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill={`url(#${gradId})`} />
      <circle cx="18" cy="20" r="3" fill="#ffffff" opacity="0.75" />
      <circle cx="84" cy="26" r="2.4" fill="#ffffff" opacity="0.8" />
      <circle cx="78" cy="82" r="3.4" fill="#ffffff" opacity="0.55" />
      {variant === "mint-star" && (
        <g>
          <path d="M50 8v12" stroke={p.accent} strokeWidth="4" strokeLinecap="round" />
          <path d="M50 2l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-3-5.4 3 1.1-6-4.5-4.2 6.1-.8z" fill="#facc15" stroke="#ffffff" strokeWidth="2" strokeLinejoin="round" />
        </g>
      )}
      {variant === "cream-leaf" && (
        <g>
          <path d="M50 18c1-8 8-13 16-13-1 9-7 14-16 13z" fill="#22c55e" stroke="#ffffff" strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M51 17c4-4 8-7 13-9" fill="none" stroke="#15803d" strokeWidth="2" strokeLinecap="round" />
        </g>
      )}
      <rect x="22" y="24" width="56" height="48" rx="20" fill={p.body} stroke="#ffffff" strokeWidth="4" />
      <rect x="30" y="33" width="40" height="30" rx="14" fill={p.face} />
      <circle cx="42" cy="47" r="4.2" fill="#ffffff" />
      <circle cx="58" cy="47" r="4.2" fill="#ffffff" />
      <circle cx="43.4" cy="45.6" r="1.3" fill={p.face} />
      <circle cx="59.4" cy="45.6" r="1.3" fill={p.face} />
      <path d="M44 56c3.5 3 8.5 3 12 0" fill="none" stroke="#ffffff" strokeWidth="3" strokeLinecap="round" />
      <circle cx="34" cy="57" r="4" fill={p.cheek} opacity="0.75" />
      <circle cx="66" cy="57" r="4" fill={p.cheek} opacity="0.75" />
      {variant === "blue-headphones" ? (
        <g>
          <path d="M24 48c0-17 12-27 26-27s26 10 26 27" fill="none" stroke={p.accent} strokeWidth="7" strokeLinecap="round" />
          <rect x="15" y="43" width="13" height="22" rx="6" fill={p.accent} stroke="#ffffff" strokeWidth="3" />
          <rect x="72" y="43" width="13" height="22" rx="6" fill={p.accent} stroke="#ffffff" strokeWidth="3" />
        </g>
      ) : (
        <g>
          <rect x="14" y="43" width="10" height="18" rx="5" fill={p.accent} stroke="#ffffff" strokeWidth="3" />
          <rect x="76" y="43" width="10" height="18" rx="5" fill={p.accent} stroke="#ffffff" strokeWidth="3" />
        </g>
      )}
      <rect x="38" y="73" width="24" height="15" rx="7" fill={p.body} stroke="#ffffff" strokeWidth="3" />
      <circle cx="50" cy="80.5" r="4" fill={p.accent} />
    </svg>
  );
}
