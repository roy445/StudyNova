"use client";

import type { CSSProperties } from "react";
import { LogoMark } from "@/components/brand";

/**
 * The single branded loading moment (Wei 2026-12-16: the Novi robot in
 * the preparing screen was ugly — replaced with a designed LOGO
 * animation). The SN mark reveals with a soft overshoot inside a
 * teal→gold arc ring that draws itself in and keeps turning, a light
 * sweep crosses the mark, three small sparkles pop, then the wordmark,
 * label and a thin indeterminate progress bar fade up. Transform /
 * opacity / stroke only, fixed-size stage — no layout shift.
 * prefers-reduced-motion: everything rests in its final state.
 * Compact (daily-words card) uses the same mark animation, smaller,
 * without the wordmark — no robot in any loading state.
 */
const CSS = `
.sn-load-stage{position:relative;display:grid;place-items:center}
.sn-load-glow{position:absolute;inset:6%;border-radius:9999px;background:radial-gradient(circle,rgba(14,159,138,.20) 0%,rgba(217,242,238,.55) 45%,rgba(217,242,238,0) 72%);animation:sn-load-glow 2.6s ease-in-out infinite}
@keyframes sn-load-glow{0%,100%{transform:scale(.92);opacity:.75}50%{transform:scale(1.05);opacity:1}}
.sn-load-ring{position:absolute;inset:0;animation:sn-load-spin 3.2s linear infinite}
@keyframes sn-load-spin{to{transform:rotate(360deg)}}
.sn-load-arc{stroke-dasharray:150 353;animation:sn-load-draw 1.1s cubic-bezier(.22,1,.36,1) both}
@keyframes sn-load-draw{from{stroke-dasharray:0 503}to{stroke-dasharray:150 353}}
.sn-load-reveal{animation:sn-load-reveal .8s cubic-bezier(.22,1.4,.36,1) both}
@keyframes sn-load-reveal{0%{opacity:0;transform:scale(.72) translateY(10px)}60%{opacity:1}100%{opacity:1;transform:scale(1) translateY(0)}}
.sn-load-breathe{animation:sn-load-breathe 2.6s ease-in-out 1s infinite}
@keyframes sn-load-breathe{0%,100%{transform:scale(1)}50%{transform:scale(1.035)}}
.sn-load-shine{position:absolute;inset:0;overflow:hidden;border-radius:23%;pointer-events:none}
.sn-load-shine::after{content:"";position:absolute;top:-20%;bottom:-20%;left:0;width:45%;background:linear-gradient(105deg,transparent,rgba(255,255,255,.45),transparent);transform:translateX(-160%) skewX(-12deg);animation:sn-load-shine 3.4s ease-in-out .7s infinite}
@keyframes sn-load-shine{0%{transform:translateX(-160%) skewX(-12deg)}32%,100%{transform:translateX(320%) skewX(-12deg)}}
.sn-load-spark{position:absolute;animation:sn-load-spark 2.6s ease-in-out infinite}
@keyframes sn-load-spark{0%,100%{opacity:.25;transform:scale(.7) rotate(0deg)}50%{opacity:1;transform:scale(1.1) rotate(20deg)}}
.sn-load-rise{animation:sn-load-rise .7s cubic-bezier(.22,1,.36,1) both}
@keyframes sn-load-rise{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:translateY(0)}}
.sn-load-bar{position:relative;overflow:hidden;border-radius:9999px;background:#D9F2EE}
.sn-load-bar::after{content:"";position:absolute;top:0;bottom:0;left:0;width:42%;border-radius:9999px;background:linear-gradient(90deg,#0E9F8A,#35C4A8,#FFC53D);animation:sn-load-bar 1.5s ease-in-out infinite}
@keyframes sn-load-bar{0%{transform:translateX(-110%)}100%{transform:translateX(280%)}}
.sn-load-dot{display:inline-block;animation:sn-load-dot 1.4s ease-in-out infinite}
@keyframes sn-load-dot{0%,100%{transform:translateY(0);opacity:.35}50%{transform:translateY(-3px);opacity:1}}
@media (prefers-reduced-motion: reduce){
.sn-load-glow,.sn-load-ring,.sn-load-arc,.sn-load-reveal,.sn-load-breathe,.sn-load-shine::after,.sn-load-spark,.sn-load-rise,.sn-load-bar::after,.sn-load-dot{animation:none}
.sn-load-reveal,.sn-load-rise{opacity:1;transform:none}
.sn-load-shine{display:none}
.sn-load-bar::after{transform:none;width:42%}
}
`;

function Sparkle({ size, color, style }: { size: number; color: string; style: CSSProperties }) {
  return (
    <svg className="sn-load-spark" width={size} height={size} viewBox="0 0 24 24" style={style} aria-hidden="true">
      <path d="M12 0 L14.6 9.4 L24 12 L14.6 14.6 L12 24 L9.4 14.6 L0 12 L9.4 9.4 Z" fill={color} />
    </svg>
  );
}

export function LogoLoading({ label = "正在準備今天的學習空間", compact = false }: { label?: string; compact?: boolean }) {
  const stage = compact ? 104 : 176;
  const mark = compact ? 60 : 104;
  return (
    <div
      className={`flex flex-col items-center justify-center ${compact ? "gap-3 py-8" : "min-h-[50dvh] gap-5 py-16"}`}
      role="status"
      aria-label={label}
    >
      <style>{CSS}</style>
      <span className="sn-load-stage" style={{ width: stage, height: stage }} aria-hidden="true">
        <span className="sn-load-glow" />
        <svg className="sn-load-ring" width={stage} height={stage} viewBox="0 0 176 176">
          <defs>
            <linearGradient id="sn-load-grad" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor="#0E9F8A" />
              <stop offset="70%" stopColor="#35C4A8" />
              <stop offset="100%" stopColor="#FFC53D" />
            </linearGradient>
          </defs>
          <circle cx="88" cy="88" r="80" fill="none" stroke="#D9F2EE" strokeWidth="5" />
          <circle
            className="sn-load-arc"
            cx="88"
            cy="88"
            r="80"
            fill="none"
            stroke="url(#sn-load-grad)"
            strokeWidth="5"
            strokeLinecap="round"
            transform="rotate(-90 88 88)"
          />
        </svg>
        <span className="sn-load-reveal relative" style={{ width: mark, height: mark }}>
          <span className="sn-load-breathe relative block" style={{ width: mark, height: mark }}>
            <LogoMark size={mark} />
            <span className="sn-load-shine" />
          </span>
        </span>
        <Sparkle size={compact ? 13 : 18} color="#FFC53D" style={{ top: "4%", right: "10%", animationDelay: ".15s" }} />
        <Sparkle size={compact ? 9 : 12} color="#0E9F8A" style={{ bottom: "12%", left: "2%", animationDelay: ".75s" }} />
        <Sparkle size={compact ? 8 : 10} color="#FFC53D" style={{ top: "16%", left: "6%", animationDelay: "1.3s" }} />
      </span>

      {!compact && (
        <p className="sn-load-rise text-[22px] font-extrabold tracking-wide text-[#0B3B34]" style={{ animationDelay: ".25s" }} aria-hidden="true">
          Study<span className="text-[#0E9F8A]">Nova</span>
        </p>
      )}
      <div className="sn-load-rise flex flex-col items-center gap-2.5" style={{ animationDelay: compact ? ".15s" : ".4s" }}>
        <p className={`${compact ? "text-[13px]" : "text-sm"} font-bold text-[#0B7A6B]`}>
          {label}
          <span className="sn-load-dot">.</span>
          <span className="sn-load-dot" style={{ animationDelay: ".18s" }}>.</span>
          <span className="sn-load-dot" style={{ animationDelay: ".36s" }}>.</span>
        </p>
        <span className="sn-load-bar block" style={{ width: compact ? 96 : 132, height: 5 }} aria-hidden="true" />
        {!compact && <p className="text-xs text-muted">馬上就好，正在整理你的練習</p>}
      </div>
    </div>
  );
}
