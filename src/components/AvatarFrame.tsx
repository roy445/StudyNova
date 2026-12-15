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
  "chest-mint-sprout": ["#a7f3d0", "#10b981", "#065f46", "#064e3b"],
  "chest-silver-bookmark": ["#eef2ff", "#a5b4fc", "#4338ca", "#312e81"],
  "chest-sakura-crown": ["#fff1f2", "#fb7185", "#9f1239", "#881337"],
  "chest-aurora-crown": ["#ccfbf1", "#2dd4bf", "#7c3aed", "#4c1d95"],
  "chest-galaxy-throne": ["#c7d2fe", "#6366f1", "#1e1b4b", "#0f0a2e"],
  "chest-legend-throne": ["#fef3c7", "#f59e0b", "#991b1b", "#7f1d1d"],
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

/**
 * 寶箱專屬框造型（Wei 2026-12-14 21:25「頭像框沒做啊」）。
 * 六款各自獨立輪廓，不與商店框／排行榜框共用裝飾、配色或動畫：
 * 500 葉環星芽、1,000 彎月書籤、2,500 櫻花冠冕、5,000 極光緞帶水晶冠、
 * 10,000 星河軌道王座、20,000 傳說羽翼王座。階級越高輪廓越大、動畫越強。
 */
function polar(angleDeg: number, r: number): [number, number] {
  const a = ((angleDeg - 90) * Math.PI) / 180;
  return [60 + r * Math.cos(a), 60 + r * Math.sin(a)];
}

function SakuraPetal({ x, y, s = 1, rotate = 0, fill = "#fda4af", className = "", delay = "0s" }: { x: number; y: number; s?: number; rotate?: number; fill?: string; className?: string; delay?: string }) {
  return (
    <g transform={`translate(${x} ${y}) rotate(${rotate}) scale(${s})`}>
      <path
        className={className}
        style={{ animationDelay: delay }}
        d="M0 9C-8 2-9-7-3-12l3 4 3-4c6 5 5 14-3 21z"
        fill={fill}
        stroke="#ffffff"
        strokeWidth="2"
        strokeLinejoin="round"
      />
    </g>
  );
}

function Feather({ x, y, s = 1, rotate = 0, fill = "#fde68a" }: { x: number; y: number; s?: number; rotate?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) rotate(${rotate}) scale(${s})`} stroke="#ffffff" strokeWidth="2" strokeLinejoin="round">
      <path d="M0 16C-9 6-9-10 0-20c9 10 9 26 0 36z" fill={fill} />
      <path d="M0 14V-16" stroke="#d97706" strokeWidth="1.8" fill="none" opacity="0.7" />
    </g>
  );
}

function Crystal({ x, y, s = 1, fill = "#67e8f9" }: { x: number; y: number; s?: number; fill?: string }) {
  return (
    <g transform={`translate(${x} ${y}) scale(${s})`} stroke="#ffffff" strokeWidth="2" strokeLinejoin="round">
      <path d="M0-18l7 10-7 16-7-16z" fill={fill} />
      <path d="M0-18v26M-7-8h14" stroke="#ffffff" strokeWidth="1.3" fill="none" opacity="0.8" />
    </g>
  );
}

function ChestDecorations({ code }: { code: string }) {
  switch (code) {
    case "chest-mint-sprout": {
      // 整圈葉環 + 頂端星芽：商店 mint-ring 只有兩片葉，這裡是完整花環輪廓。
      const leaves = Array.from({ length: 12 }, (_, i) => i * 30);
      const fills = ["#10b981", "#34d399", "#059669", "#6ee7b7"];
      return (
        <g data-chest-frame="chest-mint-sprout">
          <g data-chest-part="leaf-wreath">
            {leaves.map((a, i) => {
              const [x, y] = polar(a, 53);
              return (
                <g key={a} transform={`translate(${x.toFixed(1)} ${y.toFixed(1)}) rotate(${a + 38}) scale(0.78)`} stroke="#ffffff" strokeWidth="2.2" strokeLinejoin="round">
                  <path d="M0 12C-10 4-10-8 0-14c10 6 10 18 0 26z" fill={fills[i % 4]} />
                  <path d="M0 10V-11" stroke="#065f46" strokeWidth="2" fill="none" />
                </g>
              );
            })}
          </g>
          <g data-chest-part="star-sprout" className="chest-anim-sprout">
            <path d="M60 16c0-6 1-9 3-12" fill="none" stroke="#059669" strokeWidth="3.4" strokeLinecap="round" />
            <Leaf x={49} y={8} s={0.72} rotate={-42} />
            <Leaf x={72} y={8} s={0.72} rotate={42} />
            <Star x={61} y={0} s={0.85} fill="#facc15" />
          </g>
          <g data-chest-part="dew-drops" fill="#a5f3fc" stroke="#ffffff" strokeWidth="1.6">
            <circle cx="34" cy="104" r="3.4" /><circle cx="86" cy="104" r="3.4" /><circle cx="60" cy="112" r="2.8" />
          </g>
        </g>
      );
    }
    case "chest-silver-bookmark":
      // 單一彎月 + 垂落書籤緞帶 + 書頁：與亞軍雙彎月對望完全不同。
      return (
        <g data-chest-frame="chest-silver-bookmark">
          <g data-chest-part="crescent-moon" className="chest-anim-moon-glow">
            <path d="M40 2a27 27 0 1 0 20 43A33 33 0 0 1 40 2z" fill="#e0e7ff" stroke="#ffffff" strokeWidth="3" strokeLinejoin="round" />
            <path d="M40 8a22 22 0 1 0 15 35A27 27 0 0 1 40 8z" fill="#c7d2fe" opacity="0.65" />
            <Star x={52} y={16} s={0.72} fill="#fde68a" />
          </g>
          <g data-chest-part="chain-dots" fill="#a5b4fc" stroke="#ffffff" strokeWidth="1.4">
            {[58, 74, 90].map((a) => { const [x, y] = polar(a, 55); return <circle key={a} cx={x.toFixed(1)} cy={y.toFixed(1)} r="3" />; })}
          </g>
          <g data-chest-part="book-pages" stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round">
            <path d="M60 100c-10-7-24-8-34-3v16c10-5 24-4 34 3 10-7 24-8 34-3V97c-10-5-24-4-34 3z" fill="#eef2ff" />
            <path d="M60 100v16" stroke="#6366f1" strokeWidth="2.6" fill="none" />
          </g>
          <g data-chest-part="bookmark-ribbon" className="chest-anim-bookmark">
            <path d="M49 92h22v34l-11-9-11 9z" fill="#4f46e5" stroke="#ffffff" strokeWidth="2.8" strokeLinejoin="round" />
            <path d="M49 92h22v8H49z" fill="#818cf8" />
            <Star x={60} y={108} s={0.66} fill="#fde68a" />
          </g>
        </g>
      );
    case "chest-sakura-crown": {
      // 五朵櫻花沿頂弧排成冠冕 + 金色冠帶 + 飄落花瓣。
      const crown = [-52, -26, 0, 26, 52];
      return (
        <g data-chest-frame="chest-sakura-crown">
          <path data-chest-part="crown-band" d="M14 40a54 54 0 0 1 92 0" fill="none" stroke="#f59e0b" strokeWidth="5" strokeLinecap="round" />
          <path d="M18 46a50 50 0 0 1 84 0" fill="none" stroke="#fde68a" strokeWidth="2.4" strokeLinecap="round" opacity="0.9" />
          <g data-chest-part="sakura-tiara">
            {crown.map((a, i) => {
              const [x, y] = polar(a, 56);
              return <Flower key={a} x={Number(x.toFixed(1))} y={Number(y.toFixed(1))} s={i === 2 ? 1.25 : 0.95} fill={i % 2 ? "#fbcfe8" : "#f9a8d4"} />;
            })}
          </g>
          <g data-chest-part="falling-petals">
            <SakuraPetal x={10} y={62} s={0.8} rotate={-24} className="chest-anim-petal" delay="0s" />
            <SakuraPetal x={110} y={58} s={0.72} rotate={28} fill="#fbcfe8" className="chest-anim-petal" delay="0.7s" />
            <SakuraPetal x={16} y={92} s={0.66} rotate={18} fill="#fbcfe8" className="chest-anim-petal" delay="1.3s" />
            <SakuraPetal x={104} y={94} s={0.8} rotate={-18} className="chest-anim-petal" delay="0.4s" />
          </g>
          <Gem x={60} y={112} s={0.85} fill="#e11d48" />
        </g>
      );
    }
    case "chest-aurora-crown":
      // 三道極光緞帶橫貫頂部 + 水晶冠（非金皇冠）+ 光束。
      return (
        <g data-chest-frame="chest-aurora-crown">
          <g data-chest-part="aurora-ribbons" fill="none" strokeLinecap="round">
            <path className="chest-anim-aurora" d="M2 28c22-18 38 4 58-8s36-4 58 6" stroke="#34d399" strokeWidth="8" opacity="0.75" />
            <path className="chest-anim-aurora" style={{ animationDelay: "0.5s" }} d="M4 39c20-16 36 4 56-7s34-3 56 6" stroke="#22d3ee" strokeWidth="6.5" opacity="0.7" />
            <path className="chest-anim-aurora" style={{ animationDelay: "1s" }} d="M8 49c18-13 32 3 52-6s32-2 52 5" stroke="#a78bfa" strokeWidth="5" opacity="0.65" />
          </g>
          <g data-chest-part="light-rays" stroke="#a5f3fc" strokeWidth="2.6" strokeLinecap="round" opacity="0.85">
            <path d="M30 14l-6-10M90 14l6-10M60 8V-4" />
          </g>
          <g data-chest-part="crystal-crown" className="chest-anim-crystal">
            <Crystal x={38} y={16} s={0.8} fill="#a78bfa" />
            <Crystal x={60} y={8} s={1.15} fill="#67e8f9" />
            <Crystal x={82} y={16} s={0.8} fill="#6ee7b7" />
            <path d="M34 26h52l-5 9H39z" fill="#4c1d95" stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round" />
            <circle cx="60" cy="30" r="3.6" fill="#f0abfc" stroke="#ffffff" strokeWidth="1.6" />
          </g>
          <g data-chest-part="aurora-stars" className="avatar-motion-twinkle">
            <Star x={14} y={86} s={0.7} fill="#6ee7b7" />
            <Star x={106} y={86} s={0.7} fill="#c4b5fd" />
            <Star x={60} y={114} s={0.62} fill="#67e8f9" />
          </g>
        </g>
      );
    case "chest-galaxy-throne": {
      // 傾斜星軌 + 行星繞行 + 王座拱門：商店銀河環是糖果派對，這裡是深空王座。
      const specks = [18, 64, 112, 158, 205, 252, 300, 338];
      return (
        <g data-chest-frame="chest-galaxy-throne">
          <g data-chest-part="nebula" opacity="0.4">
            <circle cx="18" cy="26" r="13" fill="#db2777" />
            <circle cx="104" cy="96" r="12" fill="#0891b2" />
            <circle cx="102" cy="22" r="9" fill="#7c3aed" />
          </g>
          <g data-chest-part="ring-star-specks" fill="#ffffff">
            {specks.map((a) => { const [x, y] = polar(a, 51); return <circle key={a} cx={x.toFixed(1)} cy={y.toFixed(1)} r="1.9" />; })}
          </g>
          <g data-chest-part="throne-arch" stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round">
            <path d="M34 26a30 30 0 0 1 52 0l-6 0a24 24 0 0 0-40 0z" fill="#312e81" />
            <path d="M60-8l6 14H54z" fill="#818cf8" />
            <path d="M36 2l5 12H31zM84 2l5 12H79z" fill="#6366f1" />
            <circle cx="60" cy="-10" r="4" fill="#fde68a" />
            <Gem x={60} y={16} s={0.8} fill="#38bdf8" />
          </g>
          <g data-chest-part="galaxy-orbit" className="chest-anim-orbit">
            <ellipse cx="60" cy="60" rx="60" ry="21" transform="rotate(-18 60 60)" fill="none" stroke="#a78bfa" strokeWidth="2.6" opacity="0.85" />
            <g transform="translate(114 42)">
              <circle r="8" fill="#38bdf8" stroke="#ffffff" strokeWidth="2.6" />
              <path d="M-13 3a15 5.5 0 0 0 26-3" fill="none" stroke="#fde68a" strokeWidth="3" strokeLinecap="round" />
            </g>
            <Star x={8} y={80} s={0.72} fill="#fde047" />
            <circle cx="30" cy="98" r="4" fill="#f9a8d4" stroke="#ffffff" strokeWidth="2" />
          </g>
        </g>
      );
    }
    case "chest-legend-throne":
      // 金白羽翼 + 王座拱門 + 日芒紅寶石 + 緋紅緞帶：與冠軍金冠月桂完全不同。
      return (
        <g data-chest-frame="chest-legend-throne">
          <g data-chest-part="sunburst" stroke="#fbbf24" strokeWidth="3.2" strokeLinecap="round" className="chest-anim-sunburst">
            <path d="M60-16v10M38-10l5 9M82-10l-5 9M22 2l8 6M98 2l-8 6" />
          </g>
          <g data-chest-part="wing-left" className="chest-anim-wing-left">
            <Feather x={4} y={38} s={1.05} rotate={-52} fill="#fff7ed" />
            <Feather x={0} y={58} s={1.15} rotate={-78} fill="#fde68a" />
            <Feather x={6} y={80} s={1.0} rotate={-104} fill="#f59e0b" />
            <Feather x={16} y={48} s={0.9} rotate={-38} fill="#fef3c7" />
            <Feather x={14} y={72} s={0.9} rotate={-92} fill="#fbbf24" />
          </g>
          <g data-chest-part="wing-right" className="chest-anim-wing-right">
            <Feather x={116} y={38} s={1.05} rotate={52} fill="#fff7ed" />
            <Feather x={120} y={58} s={1.15} rotate={78} fill="#fde68a" />
            <Feather x={114} y={80} s={1.0} rotate={104} fill="#f59e0b" />
            <Feather x={104} y={48} s={0.9} rotate={38} fill="#fef3c7" />
            <Feather x={106} y={72} s={0.9} rotate={92} fill="#fbbf24" />
          </g>
          <g data-chest-part="throne-arch" stroke="#ffffff" strokeWidth="2.8" strokeLinejoin="round">
            <path d="M32 30a32 32 0 0 1 56 0l-7 0a25 25 0 0 0-42 0z" fill="#991b1b" />
            <path d="M60-4l7 16H53z" fill="#f59e0b" />
            <path d="M34 6l6 14H28zM86 6l6 14H80z" fill="#d97706" />
          </g>
          <g data-chest-part="throne-gem" className="chest-anim-crystal">
            <Gem x={60} y={12} s={1.15} fill="#e11d48" />
          </g>
          <g data-chest-part="crimson-banner" stroke="#ffffff" strokeWidth="2.6" strokeLinejoin="round">
            <path d="M36 102h48l-7 10 7 10H36l7-10z" fill="#b91c1c" />
            <Star x={60} y={112} s={0.66} fill="#fde68a" />
          </g>
        </g>
      );
    default:
      return null;
  }
}

function Decorations({ code }: { code: string }) {
  switch (code) {
    case "mint-ring":
      return <g><Leaf x={27} y={25} s={0.82} rotate={-35} /><Leaf x={93} y={25} s={0.82} rotate={35} /><Gem x={60} y={108} s={0.9} fill="#059669" /></g>;
    case "gold-ring":
      return <g><Star x={60} y={11} s={0.95} fill="#f59e0b" /><Pearl x={13} y={60} r={3.6} /><Pearl x={107} y={60} r={3.6} /></g>;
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
    case "aurora-crown-sticker":
      return <g><path d="M14 44a52 52 0 0 1 92-18" fill="none" stroke="#34d399" strokeWidth="10" strokeLinecap="round" opacity="0.75" /><path d="M18 56a52 52 0 0 1 86-28" fill="none" stroke="#a78bfa" strokeWidth="8" strokeLinecap="round" opacity="0.7" /><g className="avatar-motion-crown" transform="translate(60 14)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M-22 11L-17-9l12 9L0-15l5 15 12-9 5 20z" fill="#facc15" /><circle cx="0" cy="2" r="5" fill="#38bdf8" /></g><Star x={20} y={90} s={0.75} fill="#6ee7b7" /><Star x={101} y={90} s={0.75} fill="#c4b5fd" /></g>;
    case "galaxy-party-sticker":
      return <g><circle cx="60" cy="60" r="54" fill="none" stroke="#7c3aed" strokeWidth="3" strokeDasharray="4 9" opacity="0.65" /><Star x={18} y={34} fill="#fde047" /><Candy x={101} y={32} s={0.9} fill="#38bdf8" /><Star x={20} y={94} s={0.85} fill="#f9a8d4" /><Candy x={100} y={94} fill="#a78bfa" /><circle cx="60" cy="7" r="7" fill="#38bdf8" stroke="#fff" strokeWidth="3" /><path d="M49 10a15 6 0 0 0 22-4" fill="none" stroke="#fde047" strokeWidth="3.5" strokeLinecap="round" /></g>;
    case "champion-gold":
      return <g><Laurel side="left" fill="#d97706" /><Laurel side="right" fill="#d97706" /><g className="avatar-motion-crown" transform="translate(60 13)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M-24 12L-19-10l13 10L0-17l6 17 13-10 5 22z" fill="#f59e0b" /><circle cx="-19" cy="-13" r="4" fill="#fde68a" /><circle cx="0" cy="-20" r="4.5" fill="#fde68a" /><circle cx="19" cy="-13" r="4" fill="#fde68a" /><circle cx="0" cy="3" r="5" fill="#e11d48" /></g><Bow x={60} y={106} s={0.78} fill="#f59e0b" /><Star x={24} y={28} s={0.65} /><Star x={97} y={28} s={0.65} /></g>;
    case "champion-silver":
      return <g><path d="M31 6a24 24 0 1 0 17 36A29 29 0 0 1 31 6z" fill="#e2e8f0" stroke="#fff" strokeWidth="3" strokeLinejoin="round" /><path d="M93 8a18 18 0 1 1-13 27 22 22 0 0 0 13-27z" fill="#cbd5e1" stroke="#fff" strokeWidth="3" strokeLinejoin="round" /><Star x={24} y={88} s={0.8} fill="#e2e8f0" /><Star x={98} y={88} s={0.7} fill="#f8fafc" /><Bow x={60} y={106} s={0.72} fill="#94a3b8" /></g>;
    case "champion-bronze":
      return <g><Laurel side="left" fill="#b45309" /><Laurel side="right" fill="#b45309" /><g className="avatar-motion-book" transform="translate(60 102)" stroke="#fff" strokeWidth="2.6" strokeLinejoin="round"><path d="M0-8c-9-7-22-7-32-2v20c10-5 23-5 32 2 9-7 22-7 32-2V-10c-10-5-23-5-32 2z" fill="#fff7ed" /><path d="M0-8v20" stroke="#b45309" strokeWidth="3" /><path d="M-25-3c7-2 14-1 20 2M25-3c-7-2-14-1-20 2" fill="none" stroke="#d6a05a" strokeWidth="2.4" strokeLinecap="round" /></g><circle cx="60" cy="14" r="10" fill="#d97706" stroke="#fff" strokeWidth="3" /><Star x={60} y={14} s={0.62} fill="#fde68a" /></g>;
    default:
      return null;
  }
}

/**
 * 精緻頭像框：外框總尺寸固定等於 size，內層頭像縮小到 72%
 * （半徑 43.2/120），裝飾 SVG 再用遮罩挖空中心半徑 44 的圓——
 * Wei 2026-12-15：框與裝飾不能蓋住原頭像，任何尺寸都保證頭像完整可見。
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
  const maskId = `avatar-frame-mask-${frame.code}-${rawId}`;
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
      <span className="grid place-items-center" style={{ transform: "scale(0.72)", display: "grid", placeItems: "center", justifyContent: "center", alignContent: "center", position: "absolute", inset: 0 }}>{children}</span>
      <svg aria-hidden="true" viewBox="0 0 120 120" className="pointer-events-none absolute inset-0 h-full w-full overflow-visible drop-shadow-sm" style={{ position: "absolute", inset: 0, width: "100%", height: "100%", overflow: "visible", pointerEvents: "none" }}>
        <defs>
          <mask id={maskId} maskUnits="userSpaceOnUse" x="-30" y="-30" width="180" height="180">
            <rect x="-30" y="-30" width="180" height="180" fill="#ffffff" />
            <circle cx="60" cy="60" r="44" fill="#000000" />
          </mask>
          <linearGradient id={gradId} x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor={light} />
            <stop offset="38%" stopColor={mid} />
            <stop offset="72%" stopColor={deep} />
            <stop offset="100%" stopColor={accent} />
          </linearGradient>
        </defs>
        <g mask={`url(#${maskId})`}>
        <circle cx="60" cy="60" r="52" fill="none" stroke="rgba(30,41,59,0.22)" strokeWidth="10" />
        <circle cx="60" cy="60" r="51" fill="none" stroke="#ffffff" strokeWidth="8.5" />
        <circle cx="60" cy="60" r="51" fill="none" stroke={`url(#${gradId})`} strokeWidth="6.5" />
        <circle cx="60" cy="60" r="47.2" fill="none" stroke="#ffffff" strokeWidth="1.4" opacity="0.75" />
        <circle cx="60" cy="60" r="54.8" fill="none" stroke={accent} strokeWidth="1.2" opacity="0.55" />
        <path d="M24 34a46 46 0 0 1 34-22" fill="none" stroke="#ffffff" strokeWidth="3" strokeLinecap="round" opacity="0.65" />
        {frame.source === "chest" ? (
          <g className={`avatar-sticker-animated avatar-motion-${frame.motion}`} data-chest-motion={frame.motion}>
            <ChestDecorations code={frame.code} />
          </g>
        ) : (
          <g className={frame.kind === "animated" ? `avatar-sticker-animated avatar-motion-tier-${frame.animationTier} avatar-motion-${frame.motion}` : "avatar-frame-static"}>
            <Decorations code={frame.code} />
          </g>
        )}
        {frame.source !== "chest" && frame.animationTier >= 2 && (
          <g className="avatar-motion-twinkle" aria-hidden="true">
            <Star x={14} y={58} s={0.42} fill="#ffffff" />
            <Star x={106} y={58} s={0.42} fill="#ffffff" />
          </g>
        )}
        {frame.source !== "chest" && frame.animationTier >= 3 && (
          <g className="avatar-motion-orbit" aria-hidden="true">
            <circle cx="60" cy="5" r="3.2" fill="#fde047" stroke="#fff" strokeWidth="1.6" />
            <circle cx="115" cy="60" r="2.6" fill="#f9a8d4" stroke="#fff" strokeWidth="1.4" />
            <circle cx="60" cy="115" r="3" fill="#67e8f9" stroke="#fff" strokeWidth="1.6" />
            <circle cx="5" cy="60" r="2.6" fill="#a7f3d0" stroke="#fff" strokeWidth="1.4" />
          </g>
        )}
        {(frame.source === "weekly_top3" || (frame.source !== "chest" && frame.animationTier >= 3)) && (
          <path className="avatar-motion-shine" d="M22 88a54 54 0 0 1 76-64" fill="none" stroke="#ffffff" strokeWidth="5" strokeLinecap="round" opacity="0.55" />
        )}
        </g>
      </svg>
      {badge && (
        <span
          aria-hidden="true"
          className="avatar-frame-badge absolute -bottom-1 -right-1 grid place-items-center rounded-full border-2 border-white font-black text-white shadow"
          style={{
            position: "absolute",
            right: -Math.round(badgeSize * 0.45),
            bottom: -Math.round(badgeSize * 0.45),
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
