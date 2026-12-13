"use client";
import Link from "next/link";
import { ZoneHeader } from "@/components/brand";
import { Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { useApi } from "@/lib/api";
import type { LevelHub } from "@/lib/level-map";
import { isGsatHub } from "@/lib/question-bank";

/**
 * 學測歷屆（Wei 2026-12-13）：歷屆學測英文按年份列出，不分年級，
 * 任何年級的學生都能做；聽力練習專區（示例 7–11）也在這裡。
 * 只列真實資料：段考專區來自 /exam-hubs/available（formalScope.kind
 * === "gsat"），聽力來自 /gsat-listening/sets。還沒匯入的年份／示例
 * 不出現、不補假數字。
 * 寫作試卷走既有的段考專區頁（/exam-hubs/:id）：限時 100 分鐘，
 * 自動計分滿分 72 分（選擇＋混合題），中譯英每題 4 分 AI 判分，
 * 作文 20 分不計分、對照評分原則自評。
 * 級距（Wei 2026-12-13）：提供的五份學測 PDF 裡沒有任何一年的
 * 級距／級分對照表，所以這裡不顯示級距、不編造；Wei 另外提供時再補。
 */

type HubsResponse = { hubs: LevelHub[] };
type ListeningSetListItem = {
  id: string; title: string; example: number | null; questionCount: number;
  audioDurationSec: number | null; audioReady: boolean;
};
type ListeningSetsResponse = { sets: ListeningSetListItem[] };

function formatDuration(sec: number | null): string {
  if (typeof sec !== "number" || !Number.isFinite(sec) || sec <= 0) return "約 43 分鐘";
  const m = Math.floor(sec / 60);
  const s = Math.round(sec % 60);
  return `${m} 分 ${String(s).padStart(2, "0")} 秒`;
}

export default function GsatPage() {
  const hubsApi = useApi<HubsResponse>("/exam-hubs/available?grade=all");
  const setsApi = useApi<ListeningSetsResponse>("/gsat-listening/sets");
  const loading = hubsApi.loading || setsApi.loading;
  const error = hubsApi.error ?? setsApi.error;
  const gsatHubs = (hubsApi.data?.hubs ?? [])
    .filter((hub) => isGsatHub(hub))
    .sort((a, b) => (a.formalScope?.year ?? 0) - (b.formalScope?.year ?? 0));
  const sets = (setsApi.data?.sets ?? [])
    .slice()
    .sort((a, b) => (a.example ?? 0) - (b.example ?? 0));
  const reloadAll = () => { hubsApi.reload(); setsApi.reload(); };

  return (
    <div className="zone-theme-gsat space-y-6">
      <ZoneHeader zone="gsat" kicker="StudyNova / GSAT" title="學測歷屆" subtitle="歷屆學測英文，按年份；不分年級，任何年級都能做。聽力練習專區也在下面。" />

      {loading && <Card><Skeleton lines={6} /></Card>}
      {error && <ErrorState message={error} onRetry={reloadAll} />}

      {!loading && !error && (
        <>
          <section aria-label="學測英文試卷">
            <h2 className="mb-3 text-base font-black text-[#1e293b]">學測英文試卷</h2>
            {gsatHubs.length === 0 ? (
              <Card><EmptyState title="還沒有學測試卷" hint="學測試卷匯入後會出現在這裡。" /></Card>
            ) : (
              <div className="grid gap-3">
                {gsatHubs.map((hub) => (
                  <Link
                    key={hub.id}
                    href={`/exam-hubs/${hub.id}`}
                    className="group block rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b] transition hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50"
                  >
                    <span className="flex items-center justify-between gap-3">
                      <span className="min-w-0">
                        <span className="block truncate text-xl font-black text-[#1e293b]">{hub.name}</span>
                        <span className="mt-1 block text-xs text-muted">
                          {hub.questionCount} 題・限時 100 分鐘・自動計分滿分 {hub.targetScore ?? 72} 分
                        </span>
                        <span className="mt-1 block text-xs text-muted">中譯英另計每題 4 分；作文 20 分不計分，對照評分原則自評。</span>
                      </span>
                      <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#4338ca]" aria-hidden="true">→</span>
                    </span>
                  </Link>
                ))}
              </div>
            )}
          </section>

          <section aria-label="聽力練習專區">
            <h2 className="mb-3 text-base font-black text-[#1e293b]">聽力練習專區</h2>
            <p className="mb-3 text-xs leading-5 text-muted">
              高中英語聽力測驗試題示例，每份 40 題。音檔只能播放、不能下載；答過的題目不能回頭改；開始前會先提醒規則。
            </p>
            {sets.length === 0 ? (
              <Card><EmptyState title="還沒有聽力練習" hint="聽力示例匯入後會出現在這裡。" /></Card>
            ) : (
              <div className="grid gap-3">
                {sets.map((set) => (
                  <Link
                    key={set.id}
                    href={`/gsat/listening/${set.id}`}
                    className="group block rounded-[28px] border-2 border-[#1e293b] bg-white p-5 shadow-[0_4px_0_#1e293b] transition hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50"
                  >
                    <span className="flex items-center justify-between gap-3">
                      <span className="min-w-0">
                        <span className="block truncate text-xl font-black text-[#1e293b]">
                          {set.example ? `聽力示例 ${set.example}` : set.title}
                        </span>
                        <span className="mt-1 block text-xs text-muted">
                          {set.questionCount} 題・音檔 {formatDuration(set.audioDurationSec)}
                          {set.audioReady ? "" : "・音檔尚未上傳"}
                        </span>
                      </span>
                      <span className="shrink-0 text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#4338ca]" aria-hidden="true">→</span>
                    </span>
                  </Link>
                ))}
              </div>
            )}
          </section>
        </>
      )}
    </div>
  );
}
