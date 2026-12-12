"use client";

import Link from "next/link";
import { Progress } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { useApi } from "@/lib/api";
import { useShellData } from "@/lib/shell-data";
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
          <p className="truncate text-sm font-black text-[#1E293B] sm:text-base">{set.title}</p>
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
 * 目錄由 AppShell 共享（ShellDataContext），不再重複請求；載入中只有
 * 一道薄荷綠 shimmer，不再有灰色 skeleton 條。
 */
export function ExamVocabularyReviewSection() {
  // AppShell already fetched the catalog for its nav — reuse it.
  const shell = useShellData();
  const catalogFallback = useApi<ExamVocabCatalog>(shell ? null : "/exam-vocabulary/catalog");
  const catalog = shell?.examVocabulary ?? catalogFallback;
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
          <p className="font-semibold text-[#1E293B]">英文段考總單字尚在準備中</p>
          <p className="mt-1 text-xs leading-5">管理員開放後，這裡會顯示單元與段考全範圍。</p>
        </div>
      )}
      {isCatalogReady(catalog.data) && (
        <>
          <p className="text-xs leading-5 text-muted">
            記憶卡翻面背誦・單字卡・中翻英・英翻中・克漏字・模擬考 — 共 {catalog.data.totalItems} 字
          </p>
          <div className="grid gap-2 sm:grid-cols-2">
            {catalog.data.sets.map((set) => (
              <ExamVocabSetRow key={set.id} set={set} />
            ))}
          </div>
        </>
      )}
    </section>
  );
}
