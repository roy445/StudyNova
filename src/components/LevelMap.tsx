"use client";

import Link from "next/link";
import { buildLevels, type LevelHub, type LevelMode } from "@/lib/level-map";
import { NoviAvatar } from "@/components/brand";

/**
 * Direction B level map (plan §3). Levels = exam hubs, ordered 公民 →
 * 地理 → 歷史. Desktop: horizontal dashed path. Mobile: vertical
 * zig-zag dashed path. Grey nodes mean 「題目準備中」 — never a fake
 * lock; there is no sequential gating rule. In "availability" mode no
 * stars/checks imply completion.
 */
export function LevelMap({ hubs, mode }: { hubs: LevelHub[]; mode: LevelMode }) {
  const levels = buildLevels(hubs, mode);
  if (levels.length === 0) {
    return (
      <div className="game-card p-4 text-sm text-muted">
        <p className="font-extrabold text-[#1e293b]">還沒有開放的關卡</p>
        <p className="mt-1 text-xs leading-5">公民、地理、歷史的題目準備好後，關卡就會出現在這裡。</p>
      </div>
    );
  }
  const doneCount = levels.filter((l) => l.state === "done").length;
  const node = (level: (typeof levels)[number]) => {
    const { hub, state, label } = level;
    const inner = (
      <>
        {state === "done" ? (
          <span className="game-star" aria-hidden="true">★</span>
        ) : state === "in-progress" ? (
          <span className="game-node-teal" aria-hidden="true">▶</span>
        ) : state === "available" ? (
          <span className="game-node-white" aria-hidden="true">{level.index}</span>
        ) : (
          <span className="game-lock" aria-hidden="true">🔒</span>
        )}
        <span className="mt-2 block text-center text-xs font-extrabold leading-4 text-[#1e293b]">{label}</span>
        <span className="block max-w-[7rem] truncate text-center text-[11px] leading-4 text-[#64748b]">{hub.name}</span>
        <span className="mt-1 block text-center text-[11px] font-bold leading-4 text-[#64748b]">
          {state === "done" ? "已完成 ✓" : state === "in-progress" ? "進行中" : state === "available" ? `共 ${hub.questionCount} 題` : "題目準備中"}
        </span>
      </>
    );
    // Fix batch 9: nodes pop in staggered (70ms apart) so the map feels alive;
    // the done node's star pops again via .level-node-done .game-star.
    const cls = `level-node flex min-w-0 flex-col items-center ${state === "done" ? "level-node-done" : ""}`;
    const delay = { animationDelay: `${level.index * 70}ms` };
    return state === "coming-soon" ? (
      <div key={hub.id} className={`${cls} opacity-90`} style={delay} aria-label={`${label} ${hub.name}：題目準備中`}>{inner}</div>
    ) : (
      <Link key={hub.id} href={`/exam-hubs/${hub.id}`} className={`${cls} focus-ring rounded-2xl`} style={delay} aria-label={`${label} ${hub.name}`}>
        {inner}
      </Link>
    );
  };
  return (
    <div className="space-y-3">
      {mode === "progress" && doneCount > 0 && (
        <div className="game-novi-banner flex items-center gap-3 p-4">
          <span className="novi-hero-bob shrink-0"><NoviAvatar size={52} state="happy" /></span>
          <p className="text-sm font-extrabold text-[#1e293b]">
            Novi 說：你已完成 {doneCount}/{levels.length} 關卡！
          </p>
        </div>
      )}
      {/* Desktop: horizontal dashed path */}
      <div className="game-card hidden p-5 sm:block">
        <div className="flex items-start">
          {levels.map((level, i) => (
            <div key={level.hub.id} className="flex min-w-0 flex-1 items-start">
              <div className="flex min-w-0 flex-1 justify-center">{node(level)}</div>
              {i < levels.length - 1 && (
                <div className={`mt-7 h-0 flex-1 ${level.state === "done" ? "game-path-done" : "game-path"}`} aria-hidden="true" />
              )}
            </div>
          ))}
        </div>
      </div>
      {/* Mobile: vertical zig-zag dashed path */}
      <div className="game-card p-4 sm:hidden">
        <div className="flex flex-col">
          {levels.map((level, i) => (
            <div key={level.hub.id} className="flex flex-col items-center">
              <div className={`flex w-full items-center gap-3 ${i % 2 === 1 ? "flex-row-reverse text-right" : ""}`}>
                <div className="flex-1">{node(level)}</div>
                <div className={`h-10 w-0 ${level.state === "done" ? "game-path-vertical-done" : "game-path-vertical"}`} aria-hidden="true" />
                <div className="flex-1" />
              </div>
              {i < levels.length - 1 && <div className={`h-6 w-0 ${level.state === "done" ? "game-path-vertical-done" : "game-path-vertical"}`} aria-hidden="true" />}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
