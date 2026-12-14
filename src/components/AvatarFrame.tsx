"use client";

import { useId, type ReactNode } from "react";
import { frameRankBadge, getAvatarFrame } from "@/lib/avatar-frames";

type AvatarFrameProps = {
  frameCode?: string | null;
  size?: number;
  children: ReactNode;
  className?: string;
};

/** 金屬琺瑯色票：[高光, 主色, 深色, 點綴]，多段漸層才有高級感。 */
const RING: Record<string, [string, string, string, string]> = {
  "mint-ring": ["#d1fae5", "#34d399", "#047857", "#065f46"],
  "gold-ring": ["#fef3c7", "#f59e0b", "#92400e", "#b45309"],
  "sakura-ring": ["#fdf2f8", "#f9a8d4", "#be185d", "#9d174d"],
  "strawberry-sticker": ["#ffe4e6", "#fb7185", "#9f1239", "#881337"],
  "ocean-ring": ["#e0f2fe", "#38bdf8", "#1e40af", "#1e3a8a"],
  "violet-ring": ["#ede9fe", "#a78bfa", "#6d28d9", "#4c1d95"],
  "cat-ears-sticker": ["#fef3c7", "#fbbf24", "#b45309", "#92400e"],
  "bow-ribbon": ["#fdf2f8", "#f472b6", "#be185d", "#831843"],
  shimmer: ["#fdf2f8", "#f9a8d4", "#0284c7", "#7c3aed"],
  "lightning-sticker": ["#fef9c3", "#facc15", "#b45309", "#92400e"],
  "glow-pulse": ["#f0f9ff", "#7dd3fc", "#0369a1", "#075985"],
  "rainbow-flow": ["#fdf2f8", "#e879f9", "#7c3aed", "#db2777"],
  "aurora-crown-sticker": ["#ecfdf5", "#34d399", "#6d28d9", "#065f46"],
  "galaxy-party-sticker": ["#e0f2fe", "#38bdf8", "#db2777", "#4c1d95"],
  "champion-gold": ["#fffbeb", "#f59e0b", "#92400e", "#b45309"],
  "champion-silver": ["#ffffff", "#cbd5e1", "#475569", "#64748b"],
  "champion-bronze": ["#fff7ed", "#d97706", "#7c2d12", "#92400e"],
  "chest-mint-sprout": ["#ecfdf5", "#34d399", "#047857", "#065f46"],
  "chest-silver-bookmark": ["#ffffff", "#cbd5e1", "#475569", "#64748b"],
  "chest-sakura-crown": ["#fdf2f8", "#f9a8d4", "#be185d", "#9d174d"],
  "chest-aurora-crown": ["#ecfdf5", "#34d399", "#6d28d9", "#065f46"],
  "chest-galaxy-throne": ["#e0f2fe", "#38bdf8", "#db2777", "#4c1d95"],
  "chest-legend-throne": ["#fffbeb", "#f59e0b", "#92400e", "#b45309"],
};

function Gem({ x, y, s = 1, fill = "#10b981" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} stroke="#ffffff" strokeWidth="1.8" strokeLinejoin="round">
      <path d="M0-9l7 6-7 12L-7-3z" fill={fill} />
      <path d="M-7-3h14M0-9L-3-3l3 12 3-12z" fill="none" stroke="#ffffff" strokeWidth="1.2" opacity="0.75" />
    </g>
  );
}

function Pearl({ x, y, r = 4.5 }: { x: number; y: number; r?: number }) {
  return (
    <g>
      <circle cx={x} cy={y} r={r} fill="#fff7ed" stroke="#e7c9a9" strokeWidth="1.4" />
      <circle cx={x - r * 0.35} cy={y - r * 0.35} r={r * 0.32} fill="#ffffff" />
    </g>
  );
}

function Flower({ x, y, s = 1, fill = "#f9a8d4" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} stroke="#ffffff" strokeWidth="2.4" strokeLinejoin="round">
      {[0, 72, 144, 216, 288].map((a) => (
        <ellipse key={a} cx="0" cy="-6" rx="4.6" ry="6.4" fill={fill} transform={`rotate(${a})`} />
      ))}
      <circle r="3.4" fill="#fde68a" />
    </g>
  );
}

function Star({ x, y, s = 1, fill = "#facc15", className = "" }: { x: number; y: number; s?: number; fill?: string; className?: string }) {
  return <path className={className} transform={`translate(${x} ${y}) scale(${s})`} d="M0-9l2.6 5.4 5.9.8-4.3 4.1 1 5.8L0 13.3l-5.2 2.8 1-5.8-4.3-4.1 5.9-.8z" fill={fill} stroke="#ffffff" strokeWidth="2.2" strokeLinejoin="round" />;
}

function Cloud({ x, y, s = 1, fill = "#e0f2fe" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} fill={fill} stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round">
      <path d="M-13 6a7 7 0 0 1 1-13.8A10 10 0 0 1 7-11a8 8 0 0 1 7 8 6.5 6.5 0 0 1-3 9z" />
    </g>
  );
}

function Strawberry({ x, y, s = 1, rotate = 0 }: { x: number; y: number; s?: number; rotate?: number }) {
  return (
    <g transform={`translate(${x} ${y}) rotate(${rotate}) scale(${s})`} stroke="#ffffff" strokeWidth="2.4" strokeLinejoin="round">
      <path d="M0 13C-10 5-12-3-7-8h14c5 5 3 13-7 21z" fill="#f43f5e" />
      <path d="M-8-8c3-5 6-2 8-7 2 5 5 2 8 7-5 2-11 2-16 0z" fill="#22c55e" />
      <circle cx="-4" cy="0" r="1.2" fill="#ffe4e6" stroke="none" />
      <circle cx="4" cy="2" r="1.2" fill="#ffe4e6" stroke="none" />
      <circle cx="0" cy="7" r="1.2" fill="#ffe4e6" stroke="none" />
    </g>
  );
}

function Paw({ x, y, s = 1 }: { x: number; y: number; s?: number }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} fill="#f9a8d4" stroke="#ffffff" strokeWidth="2">
      <ellipse cx="0" cy="4" rx="7" ry="5.5" />
      <circle cx="-8" cy="-2" r="3" /><circle cx="-3" cy="-6" r="3.2" /><circle cx="3" cy="-6" r="3.2" /><circle cx="8" cy="-2" r="3" />
    </g>
  );
}

function Bow({ x, y, s = 1, fill = "#f472b6", animated = true }: { x: number; y: number; s?: number; fill?: string; animated?: boolean }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round"><g className={animated ? "avatar-sticker-sway" : undefined}>
      <path d="M-4 0C-18-13-28-6-25 3c2 8 14 7 21 1z" fill={fill} />
      <path d="M4 0c14-13 24-6 21 3-2 8-14 7-21 1z" fill={fill} />
      <path d="M-5 5l-7 15 9-3 4 6 2-13z" fill="#f9a8d4" />
      <path d="M5 5l7 15-9-3-4 6-2-13z" fill="#f9a8d4" />
      <circle r="6" fill="#ec4899" />
      <circle cx="-13" cy="-2" r="1.8" fill="#ffffff" stroke="none" opacity="0.8" />
      <circle cx="14" cy="1" r="1.8" fill="#ffffff" stroke="none" opacity="0.8" />
    </g></g>
  );
}

function Bubble({ x, y, r }: { x: number; y: number; r: number }) {
  return (
    <g>
      <circle cx={x} cy={y} r={r} fill="#bae6fd" fillOpacity="0.72" stroke="#ffffff" strokeWidth="2.4" />
      <circle cx={x - r * 0.35} cy={y - r * 0.35} r={Math.max(1.4, r * 0.24)} fill="#ffffff" opacity="0.9" />
    </g>
  );
}

function Leaf({ x, y, s = 1, rotate = 0 }: { x: number; y: number; s?: number; rotate?: number }) {
  return (
    <g transform={`translate(${x} ${y}) rotate(${rotate}) scale(${s})`} stroke="#ffffff" strokeWidth="2.4" strokeLinejoin="round">
      <path d="M0 12C-11 4-11-8 0-14c11 6 11 18 0 26z" fill="#34d399" />
      <path d="M0 10V-11" stroke="#047857" strokeWidth="2" fill="none" />
    </g>
  );
}

function Bolt({ x, y, s = 1 }: { x: number; y: number; s?: number }) {
  return <path className="avatar-sticker-sparkle" transform={`translate(${x} ${y}) scale(${s})`} d="M4-16L-9 3h8l-3 14L10-3H2z" fill="#fde047" stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round" />;
}

function Candy({ x, y, s = 1, fill = "#f472b6" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} stroke="#ffffff" strokeWidth="2.4" strokeLinejoin="round">
      <path d="M-8 0l-9-7v14zM8 0l9-7v14z" fill={fill} opacity="0.75" />
      <circle r="8" fill={fill} />
      <path d="M-5-4c4 5 7 3 10 7" fill="none" stroke="#ffffff" strokeWidth="2.4" strokeLinecap="round" />
    </g>
  );
}

function Laurel({ side, fill }: { side: "left" | "right"; fill: string }) {
  const leaves = [0, 1, 2, 3, 4];
  return (
    <g fill={fill} stroke="#ffffff" strokeWidth="1.8" strokeLinejoin="round">
      {leaves.map((i) => {
        const y = 38 + i * 15;
        const x = side === "left" ? 13 + Math.sin(i) * 3 : 107 - Math.sin(i) * 3;
        const rotate = side === "left" ? -38 + i * 8 : 38 - i * 8;
        return <path key={i} transform={`translate(${x} ${y}) rotate(${rotate})`} d="M0 10C-8 3-8-7 0-12c8 5 8 15 0 22z" />;
      })}
    </g>
  );
}

function Decorations({ code }: { code: string }) {
  switch (code) {
    case "chest-mint-sprout":
    case "mint-ring":
      return <g><Leaf x={27} y={25} s={0.82} rotate={-35} /><Leaf x={93} y={25} s={0.82} rotate={35} /><Gem x={60} y={108} s={0.9} fill="#059669" /></g>;
    case "gold-ring":
      return <g><Star x={60} y={11} s={0.95} fill="#f59e0b" /><Pearl x={13} y={60} r={3.6} /><Pearl x={107} y={60} r={3.6} /></g>;
    case "chest-sakura-crown":
    case "sakura-ring":
      return <g><Flower x={26} y={24} s={0.9} /><Flower x={94} y={24} s={0.9} fill="#fbcfe8" /><Pearl x={60} y={109} /></g>;
    case "strawberry-sticker":
      return <g><Strawberry x={94} y={26} s={0.92} rotate={12} /><Gem x={24} y={94} s={0.9} fill="#e11d48" /></g>;
    case "ocean-ring":
      return <g><Bubble x={94} y={24} r={8} /><Bubble x={104} y={42} r={5.5} /><Bubble x={86} y={40} r={4} /><Gem x={60} y={108} s={0.9} fill="#0284c7" /></g>;
    case "violet-ring":
      return <g><path d="M90 7a19 19 0 1 0 13 29A23 23 0 0 1 90 7z" fill="#fde68a" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round" /><Gem x={28} y={94} s={0.9} fill="#7c3aed" /></g>;
    case "cat-ears-sticker":
      return <g stroke="#fff" strokeWidth="2.8" strokeLinejoin="round"><path d="M30 23L25 6l18 11z" fill="#f59e0b" /><path d="M90 23l5-17-18 11z" fill="#f59e0b" /><path d="M31 18l-2-7 8 5zM89 18l2-7-8 5z" fill="#fbcfe8" stroke="none" /><Paw x={100} y={92} s={0.82} /><Pearl x={20} y={92} r={3.8} /></g>;
    case "bow-ribbon":
      return <g><Bow x={60} y={13} s={0.9} animated={false} /><Pearl x={60} y={109} /></g>;
    case "shimmer":
      return <g fill="none" strokeLinecap="round"><path d="M18 42a48 48 0 0 1 84 0" stroke="#f472b6" strokeWidth="9" /><path d="M24 42a42 42 0 0 1 72 0" stroke="#facc15" strokeWidth="8" /><path d="M31 42a35 35 0 0 1 58 0" stroke="#38bdf8" strokeWidth="8" /><Cloud x={18} y={45} s={0.9} fill="#ffffff" /><Cloud x={102} y={45} s={0.9} fill="#ffffff" /></g>;
    case "lightning-sticker":
      return <g><Bolt x={23} y={27} /><Bolt x={98} y={30} s={0.85} /><Bolt x={19} y={91} s={0.75} /><Bolt x={102} y={92} s={0.9} /><Cloud x={60} y={105} s={0.75} fill="#e0f2fe" /></g>;
    case "glow-pulse":
      return <g className="avatar-sticker-float"><Cloud x={25} y={26} fill="#bae6fd" /><Cloud x={96} y={30} s={0.9} fill="#dbeafe" /><Cloud x={20} y={91} s={0.9} fill="#e0f2fe" /><Cloud x={101} y={93} fill="#bfdbfe" /></g>;
    case "rainbow-flow":
      return <g><Candy x={24} y={25} fill="#f472b6" /><Candy x={97} y={28} s={0.9} fill="#38bdf8" /><Candy x={19} y={90} s={0.9} fill="#a78bfa" /><Candy x={101} y={92} fill="#fb923c" /><path d="M60 92v14" stroke="#fff" strokeWidth="5" strokeLinecap="round" /><circle cx="60" cy="88" r="10" fill="#f43f5e" stroke="#fff" strokeWidth="3" /><path d="M53 84c5 5 9 3 14 7" fill="none" stroke="#fff" strokeWidth="3" strokeLinecap="round" /></g>;
    case "chest-aurora-crown":
    case "aurora-crown-sticker":
      return <g><path d="M14 44a52 52 0 0 1 92-18" fill="none" stroke="#34d399" strokeWidth="10" strokeLinecap="round" opacity="0.75" /><path d="M18 56a52 52 0 0 1 86-28" fill="none" stroke="#a78bfa" strokeWidth="8" strokeLinecap="round" opacity="0.7" /><g className="avatar-motion-crown" transform="translate(60 14)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M-22 11L-17-9l12 9L0-15l5 15 12-9 5 20z" fill="#facc15" /><circle cx="0" cy="2" r="5" fill="#38bdf8" /></g><Star x={20} y={90} s={0.75} fill="#6ee7b7" /><Star x={101} y={90} s={0.75} fill="#c4b5fd" /></g>;
    case "chest-galaxy-throne":
    case "galaxy-party-sticker":
      return <g><circle cx="60" cy="60" r="54" fill="none" stroke="#7c3aed" strokeWidth="3" strokeDasharray="4 9" opacity="0.65" /><Star x={18} y={34} fill="#fde047" /><Candy x={101} y={32} s={0.9} fill="#38bdf8" /><Star x={20} y={94} s={0.85} fill="#f9a8d4" /><Candy x={100} y={94} fill="#a78bfa" /><circle cx="60" cy="7" r="7" fill="#38bdf8" stroke="#fff" strokeWidth="3" /><path d="M49 10a15 6 0 0 0 22-4" fill="none" stroke="#fde047" strokeWidth="3.5" strokeLinecap="round" /></g>;
    case "chest-legend-throne":
    case "champion-gold":
      return <g><Laurel side="left" fill="#d97706" /><Laurel side="right" fill="#d97706" /><g className="avatar-motion-crown" transform="translate(60 13)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M-24 12L-19-10l13 10L0-17l6 17 13-10 5 22z" fill="#f59e0b" /><circle cx="-19" cy="-13" r="4" fill="#fde68a" /><circle cx="0" cy="-20" r="4.5" fill="#fde68a" /><circle cx="19" cy="-13" r="4" fill="#fde68a" /><circle cx="0" cy="3" r="5" fill="#e11d48" /></g><Bow x={60} y={106} s={0.78} fill="#f59e0b" /><Star x={24} y={28} s={0.65} /><Star x={97} y={28} s={0.65} /></g>;
    case "chest-silver-bookmark":
    case "champion-silver":
      return <g><path d="M31 6a24 24 0 1 0 17 36A29 29 0 0 1 31 6z" fill="#e2e8f0" stroke="#fff" strokeWidth="3" strokeLinejoin="round" /><path d="M93 8a18 18 0 1 1-13 27 22 22 0 0 0 13-27z" fill="#cbd5e1" stroke="#fff" strokeWidth="3" strokeLinejoin="round" /><Star x={24} y={88} s={0.8} fill="#e2e8f0" /><Star x={98} y={88} s={0.7} fill="#f8fafc" /><Bow x={60} y={106} s={0.72} fill="#94a3b8" /></g>;
    case "champion-bronze":
      return <g><Laurel side="left" fill="#b45309" /><Laurel side="right" fill="#b45309" /><g className="avatar-motion-book" transform="translate(60 102)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M0-8c-9-7-22-7-32-2v20c10-5 23-5 32 2 9-7 22-7 32-2V-10c-10-5-23-5-32 2z" fill="#fff7ed" /><path d="M0-8v20" stroke="#b45309" strokeWidth="3" /><path d="M-25-3c7-2 14-1 20 2M25-3c-7-2-14-1-20 2" fill="none" stroke="#d6a05a" strokeWidth="2.4" strokeLinecap="round" /></g><circle cx="60" cy="14" r="10" fill="#d97706" stroke="#fff" strokeWidth="3" /><Star x={60} y={14} s={0.62} fill="#fde68a" /></g>;
    default:
      return null;
  }
}

/**
 * 精緻頭像框：外框總尺寸固定等於 size，內層頭像縮小到約 80%。
 * 低價靜態金屬琺瑯環（少裝飾、單一主題），高價才有動態裝飾；
 * 排行榜專屬框維持原設計。裝飾不撐大導覽列／排行榜列高。
 */
export function AvatarFrame({ frameCode, size = 40, children, className = "" }: AvatarFrameProps) {
  const frame = getAvatarFrame(frameCode);
  const rawId = useId().replace(/[^a-zA-Z0-9]/g, "");
  if (!frame) return <>{children}</>;
  const badge = frameRankBadge(frame.code);
  const badgeSymbol = frame.code === "champion-gold" ? "♛" : frame.code === "champion-silver" ? "☾" : frame.code === "champion-bronze" ? "▤" : "";
  const badgeSize = Math.max(14, Math.round(size * 0.38));
  const [light, mid, deep, accent] = RING[frame.code] ?? ["#d1fae5", "#34d399", "#047857", "#065f46"];
  const gradId = `avatar-frame-${frame.code}-${rawId}`;
  return (
    <span
      className={`avatar-frame avatar-frame-${frame.code} relative inline-grid shrink-0 place-items-center ${className}`}
      data-frame-code={frame.code}
      data-kind={frame.kind}
      data-animation-tier={frame.animationTier}
      data-motion={frame.motion}
      data-size-tier={size < 40 ? "small" : "regular"}
      style={{ width: size, height: size, position: "relative", display: "inline-grid", placeItems: "center", flexShrink: 0 }}
      title={frame.name}
      aria-label={`頭像框：${frame.name}`}
    >
      <span className="grid place-items-center" style={{ transform: "scale(0.8)", display: "grid", placeItems: "center", justifyContent: "center", alignContent: "center", position: "absolute", inset: 0 }}>{children}</span>
      <svg aria-hidden="true" viewBox="0 0 120 120" className="pointer-events-none absolute inset-0 h-full w-full overflow-visible drop-shadow-sm" style={{ position: "absolute", inset: 0, width: "100%", height: "100%", overflow: "visible", pointerEvents: "none" }}>
        <defs>
          <linearGradient id={gradId} x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor={light} />
            <stop offset="38%" stopColor={mid} />
            <stop offset="72%" stopColor={deep} />
            <stop offset="100%" stopColor={accent} />
          </linearGradient>
        </defs>
        <circle cx="60" cy="60" r="52" fill="none" stroke="rgba(30,41,59,0.22)" strokeWidth="10" />
        <circle cx="60" cy="60" r="51" fill="none" stroke="#ffffff" strokeWidth="8.5" />
        <circle cx="60" cy="60" r="51" fill="none" stroke={`url(#${gradId})`} strokeWidth="6.5" />
        <circle cx="60" cy="60" r="47.2" fill="none" stroke="#ffffff" strokeWidth="1.4" opacity="0.75" />
        <circle cx="60" cy="60" r="54.8" fill="none" stroke={accent} strokeWidth="1.2" opacity="0.55" />
        <path d="M24 34a46 46 0 0 1 34-22" fill="none" stroke="#ffffff" strokeWidth="3" strokeLinecap="round" opacity="0.65" />
        <g className={frame.kind === "animated" ? `avatar-sticker-animated avatar-motion-tier-${frame.animationTier} avatar-motion-${frame.motion}` : "avatar-frame-static"}>
          <Decorations code={frame.code} />
        </g>
        {frame.animationTier >= 2 && (
          <g className="avatar-motion-twinkle" aria-hidden="true">
            <Star x={14} y={58} s={0.42} fill="#ffffff" />
            <Star x={106} y={58} s={0.42} fill="#ffffff" />
          </g>
        )}
        {frame.animationTier >= 3 && (
          <g className="avatar-motion-orbit" aria-hidden="true">
            <circle cx="60" cy="5" r="3.2" fill="#fde047" stroke="#fff" strokeWidth="1.6" />
            <circle cx="115" cy="60" r="2.6" fill="#f9a8d4" stroke="#fff" strokeWidth="1.4" />
            <circle cx="60" cy="115" r="3" fill="#67e8f9" stroke="#fff" strokeWidth="1.6" />
            <circle cx="5" cy="60" r="2.6" fill="#a7f3d0" stroke="#fff" strokeWidth="1.4" />
          </g>
        )}
        {(frame.source === "weekly_top3" || frame.animationTier >= 3) && (
          <path className="avatar-motion-shine" d="M22 88a54 54 0 0 1 76-64" fill="none" stroke="#ffffff" strokeWidth="5" strokeLinecap="round" opacity="0.55" />
        )}
      </svg>
      {badge && (
        <span
          aria-hidden="true"
          className="avatar-frame-badge absolute -bottom-1 -right-1 grid place-items-center rounded-full border-2 border-white font-black text-white shadow"
          style={{
            position: "absolute",
            right: -4,
            bottom: -4,
            display: "grid",
            placeItems: "center",
            justifyContent: "center",
            alignContent: "center",
            borderRadius: 9999,
            border: "2px solid #fff",
            color: "#fff",
            fontWeight: 900, boxSizing: "border-box", lineHeight: 1, textAlign: "center", flexDirection: "column",
            width: badgeSize,
            height: badgeSize,
            fontSize: Math.round(badgeSize * 0.58),
            background: frame.code === "champion-gold" ? "linear-gradient(135deg,#f59e0b,#b45309)" : frame.code === "champion-silver" ? "linear-gradient(135deg,#94a3b8,#475569)" : "linear-gradient(135deg,#d97706,#92400e)",
          }}
        >
          <span aria-hidden="true" style={{ fontSize: Math.round(badgeSize * 0.42), lineHeight: 0.8 }}>{badgeSymbol}</span>
          <span>{badge}</span>
        </span>
      )}
    </span>
  );
}
