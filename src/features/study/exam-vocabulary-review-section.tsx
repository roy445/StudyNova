"use client";

import Link from "next/link";
import { useRef, useState, type CSSProperties, type PointerEvent as ReactPointerEvent } from "react";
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
function ExamVocabSetRow({ set }: { set: ExamVocabCatalog["sets"][number] }) {
  const summary: SetProgressSummary | null = set.progress ?? null;
  return (
    <div className="rounded-[28px] border-2 border-[#1e293b] bg-white p-4 shadow-[0_4px_0_#1e293b]">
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
export function ExamVocabularyReviewSection() {
  const catalog = useApi<ExamVocabCatalog>("/exam-vocabulary/catalog");
  const [expanded, setExpanded] = useState(false);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [swipeFrom, setSwipeFrom] = useState(36);
  const dragStartX = useRef<number | null>(null);
  const sets = catalog.data?.sets ?? [];
  const safeIndex = sets.length ? Math.min(currentIndex, sets.length - 1) : 0;
  const goTo = (next: number) => {
    if (!sets.length) return;
    const wrapped = ((next % sets.length) + sets.length) % sets.length;
    setSwipeFrom(next >= currentIndex ? 36 : -36);
    setCurrentIndex(wrapped);
  };
  const onPointerDown = (e: ReactPointerEvent) => { dragStartX.current = e.clientX; };
  const onPointerUp = (e: ReactPointerEvent) => {
    if (dragStartX.current === null) return;
    const delta = e.clientX - dragStartX.current;
    dragStartX.current = null;
    if (Math.abs(delta) < 48) return;
    goTo(safeIndex + (delta < 0 ? 1 : -1));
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
            <div data-sandwich-stack="collapsed" className="relative mx-auto w-full max-w-xl px-2 pb-8 pt-3 [perspective:900px]">
              {/* 三明治堆疊：後面的卡只露出邊，像一層一層疊起來的三明治。 */}
              <div aria-hidden="true" className="absolute inset-x-6 top-10 h-40 rotate-[3.5deg] rounded-[28px] border-2 border-[#1e293b] bg-[#fde68a] shadow-[0_10px_0_rgba(30,41,59,0.9)]" />
              <div aria-hidden="true" className="absolute inset-x-4 top-7 h-40 -rotate-[2.5deg] rounded-[28px] border-2 border-[#1e293b] bg-[#bbf7d0] shadow-[0_8px_0_rgba(30,41,59,0.9)]" />
              <div aria-hidden="true" className="absolute inset-x-3 top-5 h-40 rotate-[1.2deg] rounded-[28px] border-2 border-[#1e293b] bg-[#fbcfe8] shadow-[0_6px_0_rgba(30,41,59,0.9)]" />
              <div
                className="relative touch-pan-y select-none"
                role="group"
                aria-roledescription="可滑動的單字集"
                aria-label={`第 ${safeIndex + 1} 集，共 ${sets.length} 集，左右滑動切換`}
                tabIndex={0}
                onPointerDown={onPointerDown}
                onPointerUp={onPointerUp}
                onKeyDown={(e) => { if (e.key === "ArrowRight") goTo(safeIndex + 1); if (e.key === "ArrowLeft") goTo(safeIndex - 1); }}
              >
                {sets[safeIndex] && (
                  <div key={sets[safeIndex].id} className="sandwich-card-enter" style={{ "--sandwich-from": `${swipeFrom}px` } as CSSProperties}>
                    <ExamVocabSetRow set={sets[safeIndex]} />
                  </div>
                )}
              </div>
              {sets.length > 1 && (
                <div className="relative z-10 mt-6 flex items-center justify-center gap-3">
                  <button type="button" aria-label="上一集" onClick={() => goTo(safeIndex - 1)} className="focus-ring grid h-9 w-9 place-items-center rounded-full border-2 border-[#1e293b] bg-white text-sm font-black shadow-[0_3px_0_#1e293b]">‹</button>
                  <span className="flex items-center gap-1.5" aria-hidden="true">
                    {sets.map((set, i) => (
                      <span key={set.id} className={`h-2 rounded-full transition-all ${i === safeIndex ? "w-5 bg-[#0e9f8a]" : "w-2 bg-[#cbd5e1]"}`} />
                    ))}
                  </span>
                  <span className="text-xs font-black text-[#475569]">{safeIndex + 1} / {sets.length}</span>
                  <button type="button" aria-label="下一集" onClick={() => goTo(safeIndex + 1)} className="focus-ring grid h-9 w-9 place-items-center rounded-full border-2 border-[#1e293b] bg-white text-sm font-black shadow-[0_3px_0_#1e293b]">›</button>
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
