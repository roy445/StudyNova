"use client";

import Link from "next/link";
import { useEffect, useRef, useState, type PointerEvent as ReactPointerEvent } from "react";
import { Progress } from "@/components/ui";
import { MarqueeText } from "@/components/MarqueeText";
import { SymbolIcon } from "@/components/Symbol";
import { useApi } from "@/lib/api";
import {
  isCatalogReady,
  type ExamVocabCatalog,
  type SetProgressSummary,
} from "@/lib/exam-vocabulary-review";

/**
 * 單一單字集的複習列：標題、範圍、字數與真實 FSRS 進度。
 * 進度隨目錄一起回傳（GET /exam-vocabulary/catalog 內含每集 progress），
 * 不再每集各發一次進度請求；尚未載入時進度條
 * 顯示為薄荷綠 shimmer，不把 0 當成已複習。0 字的單字集不給「開始複習」
 * 按鈕，只說尚無單字。
 */
function ExamVocabSetRow({ set, tone }: { set: ExamVocabCatalog["sets"][number]; tone?: string }) {
  const summary: SetProgressSummary | null = set.progress ?? null;
  return (
    <div className="h-full rounded-[28px] border-2 border-[#1e293b] p-4 shadow-[0_4px_0_#1e293b]" style={{ background: tone ?? "#ffffff" }}>
      <div className="flex items-start gap-3">
        <span className="grid h-11 w-11 shrink-0 place-items-center rounded-2xl border-2 border-[#1e293b] bg-[#0E9F8A] text-white shadow-[0_3px_0_#1e293b]">
          <SymbolIcon name="tag" size={22} />
        </span>
        <div className="min-w-0 flex-1">
          <MarqueeText text={set.title} className="text-sm font-black text-[#1E293B] sm:text-base" />
          <p className="mt-0.5 text-xs text-muted">
            {set.examLabel}・{set.unitCount} 單元・{set.itemCount} 字
          </p>
        </div>
      </div>
      {set.itemCount === 0 ? (
        <p className="mt-3 text-xs leading-5 text-muted">這個範圍尚無單字，請管理員上傳後再來複習。</p>
      ) : !summary ? (
        <div className="mt-3" role="status" aria-label="複習進度載入中">
          <span className="block h-4 w-40 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" />
          <span className="mt-2 block h-3 w-full animate-pulse rounded-full bg-[#D9F2EE]" />
        </div>
      ) : (
        <div className="mt-3">
          <div className="flex items-center justify-between gap-2 text-xs">
            <span className="font-bold text-[#0B7A6B]">
              已複習 {summary.reviewed} / {summary.total} 字（{summary.percent}%）
            </span>
            <span className="text-muted">待複習 {summary.due} 字{summary.mistakes > 0 ? `・錯題 ${summary.mistakes} 字` : ""}</span>
          </div>
          <div className="mt-2">
            <Progress value={summary.reviewed} max={Math.max(summary.total, 1)} tone="teal" />
          </div>
        </div>
      )}
      {set.itemCount > 0 && (
        <Link
          href={`/exam-vocabulary?set=${encodeURIComponent(set.id)}`}
          className="focus-ring mt-3 inline-flex items-center gap-1 rounded-full bg-[#0E9F8A] px-4 py-2 text-xs font-bold text-white hover:bg-[#0B7A6B]"
        >
          開始複習 →
        </Link>
      )}
    </div>
  );
}

/**
 * 首頁（dashboard）開放區的「單字總匯三明治」入口，與刷題並列。
 * 單字集與字數全部來自 GET /exam-vocabulary/catalog 的真實資料；
 * 目錄尚未開放時顯示誠實的空狀態，不編造任何單字集。
 * 2026-12-12：單字已隱藏，dashboard 不再顯示這個區塊；元件保留（/review
 * 的複習頁共用），目錄改回自己抓（ShellData 不再共享單字目錄）。
 */
const DECK_TONES = ["#ffffff", "#fef3c7", "#d1fae5", "#fce7f3", "#dbeafe", "#ede9fe"];
// 牌堆每層的位置：越後面越低、越小、略旋轉，只露出底邊與標題。
const DECK_POSITIONS = [
  { y: 0, scale: 1, rotate: 0, opacity: 1 },
  { y: 12, scale: 0.97, rotate: 1.4, opacity: 1 },
  { y: 24, scale: 0.94, rotate: -2.2, opacity: 1 },
  { y: 36, scale: 0.91, rotate: 3.2, opacity: 1 },
  { y: 48, scale: 0.88, rotate: -3.6, opacity: 0 },
];
const lerp = (a: number, b: number, t: number) => a + (b - a) * t;

export function ExamVocabularyReviewSection() {
  const catalog = useApi<ExamVocabCatalog>("/exam-vocabulary/catalog");
  const [expanded, setExpanded] = useState(false);
  const [currentIndex, setCurrentIndex] = useState(0);
  // 牌堆動畫狀態：dragX 是最上層卡的位移；phase 區分拖曳中／飛出／彈回。
  const [dragX, setDragX] = useState(0);
  const [phase, setPhase] = useState<"idle" | "dragging" | "exiting" | "returning">("idle");
  const dragStartX = useRef<number | null>(null);
  const dragMoved = useRef(false);
  const exitTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const sets = catalog.data?.sets ?? [];
  const safeIndex = sets.length ? Math.min(currentIndex, sets.length - 1) : 0;
  useEffect(() => () => { if (exitTimer.current) clearTimeout(exitTimer.current); }, []);

  const reducedMotion = () =>
    typeof window !== "undefined" && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // dir=1 下一集（最上層往左飛出），dir=-1 上一集（往右飛出）。
  // 飛出期間底下每層同步往上遞補一格；提交索引後，剛遞補上來的卡
  // 正好落在最上層位置，畫面連續、不跳動，新卡從牌堆最底層淡入。
  const goTo = (dir: 1 | -1) => {
    if (!sets.length || phase === "exiting") return;
    const target = ((safeIndex + dir) % sets.length + sets.length) % sets.length;
    if (reducedMotion() || sets.length === 1) { setCurrentIndex(target); setDragX(0); setPhase("idle"); return; }
    setPhase("exiting");
    setDragX(dir === 1 ? -380 : 380);
    exitTimer.current = setTimeout(() => {
      setCurrentIndex(target);
      setDragX(0);
      setPhase("idle");
    }, 340);
  };
  const onPointerDown = (e: ReactPointerEvent) => {
    if (phase === "exiting") return;
    dragStartX.current = e.clientX;
    dragMoved.current = false;
    setPhase("dragging");
    (e.currentTarget as HTMLElement).setPointerCapture?.(e.pointerId);
  };
  const onPointerMove = (e: ReactPointerEvent) => {
    if (dragStartX.current === null || phase !== "dragging") return;
    const delta = e.clientX - dragStartX.current;
    if (Math.abs(delta) > 6) dragMoved.current = true;
    setDragX(delta);
  };
  const endDrag = () => {
    if (dragStartX.current === null) return;
    const delta = dragX;
    dragStartX.current = null;
    if (Math.abs(delta) >= 72) goTo(delta < 0 ? 1 : -1);
    else { setPhase("returning"); setDragX(0); setTimeout(() => setPhase("idle"), 300); }
  };
  // 拖曳進度 0..1：底層依此比例往上遞補。
  const progress = Math.min(Math.abs(dragX) / 160, 1);
  const deckOrder = sets.length
    ? [0, 1, 2, 3, 4].map((offset) => {
        // 往右滑（上一集）時，底層是往前數的集數，遞補方向才對。
        const step = dragX > 0 && phase !== "idle" ? -offset : offset;
        const idx = ((safeIndex + step) % sets.length + sets.length) % sets.length;
        return { set: sets[idx], idx, position: offset };
      }).filter((card, i, arr) => arr.findIndex((c) => c.idx === card.idx) === i)
    : [];
  const deckTransform = (position: number) => {
    if (position === 0) {
      return {
        transform: `translateX(${dragX}px) translateY(${Math.abs(dragX) * 0.04}px) rotate(${dragX / 22}deg)`,
        opacity: 1 - progress * 0.45,
        zIndex: 40,
      };
    }
    const from = DECK_POSITIONS[position];
    const to = DECK_POSITIONS[position - 1];
    return {
      transform: `translateY(${lerp(from.y, to.y, progress)}px) scale(${lerp(from.scale, to.scale, progress)}) rotate(${lerp(from.rotate, to.rotate, progress)}deg)`,
      opacity: lerp(from.opacity, to.opacity, progress),
      zIndex: 40 - position,
    };
  };
  return (
    <section aria-label="單字總匯三明治" className="space-y-3">
      <div className="flex items-end justify-between gap-3">
        <h2 className="text-lg font-black text-[#1E293B]">單字總匯三明治</h2>
        <Link href="/exam-vocabulary" className="text-xs font-bold text-[#0B7A6B] underline">
          全部單字 →
        </Link>
      </div>
      {catalog.loading && (
        <div role="status" aria-label="單字集載入中">
          <span className="block h-4 w-64 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" />
          <span className="mt-2 block h-4 w-48 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" />
          <span className="mt-2 block h-4 w-56 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" />
        </div>
      )}
      {!catalog.loading && catalog.error && (
        <p className="text-sm text-muted">
          單字集載入失敗，請稍後再試。
          <button type="button" onClick={catalog.reload} className="ml-2 font-bold text-[#0B7A6B] underline">
            再試一次
          </button>
        </p>
      )}
      {!catalog.loading && !catalog.error && !isCatalogReady(catalog.data) && (
        <div className="mint-card-soft p-4 text-sm text-muted">
          <p className="font-semibold text-[#1E293B]">單字總匯三明治尚在準備中</p>
          <p className="mt-1 text-xs leading-5">管理員開放後，這裡會顯示單元與段考全範圍。</p>
        </div>
      )}
      {isCatalogReady(catalog.data) && (
        <>
          <p className="text-xs leading-5 text-muted">
            記憶卡翻面背誦・單字卡・中翻英・英翻中・克漏字・模擬考 — 共 {catalog.data.sets.length} 集、{catalog.data.totalItems} 字
          </p>
          {!expanded ? (
            <div data-sandwich-stack="collapsed" className="relative mx-auto w-full max-w-xl px-2 pb-10 pt-3">
              {/* 真牌堆：底下每一層都是實際的下一集，滑動時同步往上遞補。 */}
              <div
                data-deck-phase={phase}
                className="relative touch-pan-y select-none"
                role="group"
                aria-roledescription="可滑動的單字集牌堆"
                aria-label={`第 ${safeIndex + 1} 集，共 ${sets.length} 集，左右滑動切換`}
                tabIndex={0}
                onPointerDown={onPointerDown}
                onPointerMove={onPointerMove}
                onPointerUp={endDrag}
                onPointerCancel={endDrag}
                onClickCapture={(e) => { if (dragMoved.current) { e.preventDefault(); e.stopPropagation(); dragMoved.current = false; } }}
                onKeyDown={(e) => { if (e.key === "ArrowRight") goTo(1); if (e.key === "ArrowLeft") goTo(-1); }}
              >
                {deckOrder.map(({ set, idx, position }) => (
                  <div
                    key={`${set.id}-${position}`}
                    data-deck-position={position}
                    data-set-index={idx}
                    aria-hidden={position > 0}
                    className={`sandwich-deck-card ${position === 0 ? "relative" : "pointer-events-none absolute inset-0"}`}
                    style={deckTransform(position)}
                  >
                    <ExamVocabSetRow set={set} tone={DECK_TONES[idx % DECK_TONES.length]} />
                  </div>
                ))}
              </div>
              {sets.length > 1 && (
                <div className="relative z-10 mt-12 flex items-center justify-center gap-3">
                  <button type="button" aria-label="上一集" onClick={() => goTo(-1)} className="focus-ring grid h-9 w-9 place-items-center rounded-full border-2 border-[#1e293b] bg-white text-sm font-black shadow-[0_3px_0_#1e293b]">‹</button>
                  <span className="flex items-center gap-1.5" aria-hidden="true">
                    {sets.map((set, i) => (
                      <span key={set.id} className={`h-2 rounded-full transition-all ${i === safeIndex ? "w-5 bg-[#0e9f8a]" : "w-2 bg-[#cbd5e1]"}`} />
                    ))}
                  </span>
                  <span className="text-xs font-black text-[#475569]">{safeIndex + 1} / {sets.length}</span>
                  <button type="button" aria-label="下一集" onClick={() => goTo(1)} className="focus-ring grid h-9 w-9 place-items-center rounded-full border-2 border-[#1e293b] bg-white text-sm font-black shadow-[0_3px_0_#1e293b]">›</button>
                </div>
              )}
              <div className="relative z-10 mt-5 flex flex-wrap items-center justify-center gap-2">
                <span className="rounded-full border-2 border-[#1e293b] bg-white px-3 py-1 text-xs font-black shadow-[0_3px_0_#1e293b]">
                  🥪 疊了 {catalog.data.sets.length} 層・共 {catalog.data.totalItems} 字
                </span>
                <button
                  type="button"
                  onClick={() => setExpanded(true)}
                  aria-expanded={expanded}
                  className="focus-ring rounded-full bg-[#1e293b] px-4 py-2 text-xs font-black text-white shadow-[0_3px_0_rgba(30,41,59,0.45)] hover:bg-[#0b7a6b]"
                >
                  展開全部 {catalog.data.sets.length} 集 ↓
                </button>
              </div>
            </div>
          ) : (
            <div data-sandwich-stack="expanded" className="space-y-3">
              <div className="grid gap-2 sm:grid-cols-2">
                {catalog.data.sets.map((set) => (
                  <ExamVocabSetRow key={set.id} set={set} />
                ))}
              </div>
              <div className="text-center">
                <button
                  type="button"
                  onClick={() => setExpanded(false)}
                  aria-expanded={expanded}
                  className="focus-ring rounded-full border-2 border-[#1e293b] bg-white px-4 py-2 text-xs font-black shadow-[0_3px_0_#1e293b] hover:bg-[#d9f2ee]"
                >
                  收起，疊回三明治 ↑
                </button>
              </div>
            </div>
          )}
        </>
      )}
    </section>
  );
}
