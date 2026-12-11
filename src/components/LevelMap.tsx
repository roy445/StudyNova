"use client";

import Link from "next/link";
import { compressScope, gradeLabel, groupTracks, hubGrade, hubScopeItems, type Level, type LevelHub, type LevelMode, type Track } from "@/lib/level-map";
import { NoviAvatar } from "@/components/brand";

/**
 * Per-subject tracks (Wei 2026-12-11): grade, subject and scope differ, so
 * hubs from different subjects must NOT share one learning map. Each subject
 * gets its own game-card track with its own dashed path — subjects are
 * parallel, no path connects them, no global total. Desktop: horizontal
 * dashed path per track. Mobile (390px): vertical zig-zag dashed path per
 * track — nodes wrap, nothing is fixed-width, no horizontal overflow.
 * Grey nodes mean 「題目準備中」 — never a fake lock; there is no
 * sequential gating rule. In "availability" mode no stars/checks imply
 * completion.
 */
export function LevelMap({ hubs, mode }: { hubs: LevelHub[]; mode: LevelMode }) {
  const tracks = groupTracks(hubs, mode);
  if (tracks.length === 0) {
    return (
      <div className="game-card p-4 text-sm text-muted">
        <p className="font-extrabold text-[#1e293b]">還沒有開放的關卡</p>
        <p className="mt-1 text-xs leading-5">公民、地理、歷史的題目準備好後，關卡就會出現在這裡。</p>
      </div>
    );
  }
  return (
    <div className="space-y-3">
      {tracks.map((track) => (
        <TrackCard key={track.subject} track={track} mode={mode} />
      ))}
    </div>
  );
}

function TrackCard({ track, mode }: { track: Track; mode: LevelMode }) {
  const { subject, levels } = track;
  const doneCount = levels.filter((l) => l.state === "done").length;
  const node = (level: Level) => {
    const { hub, state, label } = level;
    const grade = gradeLabel(hubGrade(hub));
    const scopeText = compressScope(hubScopeItems(hub));
    const gradeScope = [grade, scopeText].filter(Boolean).join("・");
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
        {gradeScope ? (
          <span className="block max-w-[9rem] break-words text-center text-[11px] leading-4 text-[#64748b]">{gradeScope}</span>
        ) : null}
        <span className="mt-1 block text-center text-[11px] font-bold leading-4 text-[#64748b]">
          {state === "done" ? "已完成 ✓" : state === "in-progress" ? "進行中" : state === "available" ? `共 ${hub.questionCount} 題` : "題目準備中"}
        </span>
      </>
    );
    // Fix batch 9: nodes pop in staggered (70ms apart, within their own
    // track) so the map feels alive; the done node's star pops again via
    // .level-node-done .game-star.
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
    <section aria-label={`${subject}關卡`} className="game-card space-y-3 p-4 sm:p-5">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h3 className="text-base font-black text-[#1e293b]">{subject} <span className="text-sm font-extrabold text-[#64748b]">• {levels.length} 關</span></h3>
        {mode === "progress" && doneCount > 0 && (
          <span className="inline-flex min-w-0 items-center gap-1.5 rounded-full bg-[#d9f2ee] px-2.5 py-1 text-xs font-extrabold text-[#0b7a6b]">
            <NoviAvatar size={20} state="happy" />
            <span className="min-w-0 break-words">Novi 說：{subject}已完成 {doneCount}/{levels.length} 關！</span>
          </span>
        )}
      </div>
      {/* Desktop: horizontal dashed path */}
      <div className="hidden sm:block">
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
      <div className="sm:hidden">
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
    </section>
  );
}
