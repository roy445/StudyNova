"use client";

import { useCallback, useEffect, useRef, useState, type MouseEvent as ReactMouseEvent, type PointerEvent as ReactPointerEvent } from "react";
import Link from "next/link";
import { compressScope, gradeLabel, groupTracks, hubGrade, hubScopeItems, type Level, type LevelHub, type LevelMode, type Track } from "@/lib/level-map";
import { NoviAvatar } from "@/components/brand";

/**
 * English-only map (Wei 2026-12-12: the whole site is English now).
 * groupTracks only ever yields 英文 tracks — 公民 / 地理 / 歷史 (and any
 * other subject) never appear here, not even as a coming-soon node.
 * Each track is ONE horizontal scroll-snap row at every width
 * (Wei 2026-12-12: 「首頁學習地圖要可以滑動」): touch swipe on mobile,
 * mouse drag on desktop, keyboard focus + arrow keys on the container.
 * The scroll is contained inside the track card — the page never gains
 * horizontal overflow. Edge fades + a 「左右滑動」 hint show only when
 * the row actually overflows. Nodes are fixed width (w-36) so about
 * two peek at 390px, inviting a swipe.
 * Completed nodes are unmistakable: a teal-filled circle with a white
 * check plus a teal-tinted card (`.level-node-done`). Done is decided
 * only by the real progress in levelState (timed attempt at/above the
 * hub's own target) — never invented. In-progress (teal ▶), available
 * (white number) and coming-soon (grey 🔒, 「題目準備中」) stay distinct;
 * there is no sequential gating rule. In "availability" mode no
 * check implies completion.
 */
export function LevelMap({ hubs, mode }: { hubs: LevelHub[]; mode: LevelMode }) {
  const tracks = groupTracks(hubs, mode);
  if (tracks.length === 0) {
    return (
      <div className="game-card p-4 text-sm text-muted">
        <p className="font-extrabold text-[#1e293b]">還沒有開放的關卡</p>
        <p className="mt-1 text-xs leading-5">段考題目準備好後，關卡就會出現在這裡。</p>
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
  const scrollRef = useRef<HTMLDivElement | null>(null);
  const dragRef = useRef({ dragging: false, moved: 0, startX: 0, startScroll: 0 });
  const suppressClickRef = useRef(false);
  const [dragging, setDragging] = useState(false);
  const [edges, setEdges] = useState({ left: false, right: false, scrollable: false });

  const updateEdges = useCallback(() => {
    const el = scrollRef.current;
    if (!el) return;
    const max = el.scrollWidth - el.clientWidth;
    setEdges({
      left: el.scrollLeft > 4,
      right: el.scrollLeft < max - 4,
      scrollable: max > 4,
    });
  }, []);

  useEffect(() => {
    updateEdges();
    const el = scrollRef.current;
    if (!el) return;
    const ro = new ResizeObserver(updateEdges);
    ro.observe(el);
    window.addEventListener("resize", updateEdges);
    return () => {
      ro.disconnect();
      window.removeEventListener("resize", updateEdges);
    };
  }, [updateEdges]);

  // Mouse drag-to-scroll (touch scrolls natively via pan-x). A drag that
  // moves more than a tap suppresses the click that follows it, so a
  // swipe never opens a hub by accident. Listeners live on window so a
  // drag that leaves the row still ends cleanly.
  const onPointerDown = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (e.pointerType !== "mouse" || e.button !== 0) return;
    const el = scrollRef.current;
    if (!el) return;
    dragRef.current = { dragging: true, moved: 0, startX: e.clientX, startScroll: el.scrollLeft };
    const move = (ev: PointerEvent) => {
      const d = dragRef.current;
      if (!d.dragging || !el) return;
      const dx = ev.clientX - d.startX;
      d.moved = Math.max(d.moved, Math.abs(dx));
      el.scrollLeft = d.startScroll - dx;
      if (d.moved > 4) setDragging(true);
    };
    const up = () => {
      const d = dragRef.current;
      if (!d.dragging) return;
      d.dragging = false;
      setDragging(false);
      if (d.moved > 6) {
        suppressClickRef.current = true;
        window.setTimeout(() => {
          suppressClickRef.current = false;
        }, 80);
      }
      window.removeEventListener("pointermove", move);
      window.removeEventListener("pointerup", up);
      window.removeEventListener("pointercancel", up);
    };
    window.addEventListener("pointermove", move);
    window.addEventListener("pointerup", up);
    window.addEventListener("pointercancel", up);
  };
  const onClickCapture = (e: ReactMouseEvent<HTMLDivElement>) => {
    if (suppressClickRef.current) {
      e.preventDefault();
      e.stopPropagation();
      suppressClickRef.current = false;
    }
  };

  const node = (level: Level) => {
    const { hub, state, label } = level;
    const grade = gradeLabel(hubGrade(hub));
    const scopeText = compressScope(hubScopeItems(hub));
    const gradeScope = [grade, scopeText].filter(Boolean).join("・");
    const inner = (
      <>
        {state === "done" ? (
          <span className="game-node-done" aria-hidden="true">✓</span>
        ) : state === "in-progress" ? (
          <span className="game-node-teal" aria-hidden="true">▶</span>
        ) : state === "available" ? (
          <span className="game-node-white" aria-hidden="true">{level.index}</span>
        ) : (
          <span className="game-lock" aria-hidden="true">🔒</span>
        )}
        <span className="mt-2 block text-center text-xs font-extrabold leading-4 text-[#1e293b]">{label}</span>
        <span className="block max-w-full truncate text-center text-[11px] leading-4 text-[#64748b]">{hub.name}</span>
        {gradeScope ? (
          <span className="block max-w-full break-words text-center text-[11px] leading-4 text-[#64748b]">{gradeScope}</span>
        ) : null}
        <span className={`mt-1 block text-center text-[11px] font-bold leading-4 ${state === "done" ? "text-[#0b7a6b]" : "text-[#64748b]"}`}>
          {state === "done" ? "已完成 ✓" : state === "in-progress" ? "進行中" : state === "available" ? `共 ${hub.questionCount} 題` : "題目準備中"}
        </span>
      </>
    );
    // Fix batch 9: nodes pop in staggered (70ms apart, within their own
    // track) so the map feels alive; the done node's check pops again via
    // .level-node-done .game-node-done.
    const cls = `level-node flex w-full min-w-0 flex-col items-center ${state === "done" ? "level-node-done" : ""}`;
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
        {edges.scrollable && (
          <span className="text-xs font-bold text-[#64748b]" aria-hidden="true">← 左右滑動查看更多 →</span>
        )}
      </div>
      {/* One horizontal scroll-snap row at every width — swipe on touch,
          drag on mouse, arrow keys when focused. The row is contained in
          the card; the page never scrolls sideways. */}
      <div className="relative">
        <div
          ref={scrollRef}
          tabIndex={0}
          role="region"
          aria-label={`${subject}關卡，可左右滑動`}
          className={`level-map-scroll focus-ring flex items-start rounded-2xl py-1 ${dragging ? "cursor-grabbing select-none" : "cursor-grab"}`}
          onScroll={updateEdges}
          onPointerDown={onPointerDown}
          onClickCapture={onClickCapture}
        >
          {levels.map((level, i) => (
            <div key={level.hub.id} className="flex shrink-0 snap-start items-start">
              <div className="flex w-36 shrink-0 justify-center">{node(level)}</div>
              {i < levels.length - 1 && (
                <div className={`mt-7 h-0 w-8 shrink-0 ${level.state === "done" ? "game-path-done" : "game-path"}`} aria-hidden="true" />
              )}
            </div>
          ))}
        </div>
        {edges.left && <div className="level-map-fade-left" aria-hidden="true" />}
        {edges.right && <div className="level-map-fade-right" aria-hidden="true" />}
      </div>
    </section>
  );
}
