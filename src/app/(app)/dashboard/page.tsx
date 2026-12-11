"use client";

import Link from "next/link";
import { Button, Card, ErrorState } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { NoviAvatar } from "@/components/brand";
import { NoviLoading } from "@/components/NoviLoading";
import { useApi } from "@/lib/api";
import { useShellData, type DashboardSummary, type ExamPrepSummary } from "@/lib/shell-data";
import { WordsPanel } from "@/features/study/panels-c";
import { ExamVocabularyReviewSection } from "@/features/study/exam-vocabulary-review-section";
import { LevelMap } from "@/components/LevelMap";
import { AchievementBadges } from "@/components/AchievementBadges";
import type { LevelHub } from "@/lib/level-map";

// Hide-features batch (2026-12-10, Wei): the dashboard shows ONLY 刷題區 +
// 單字區. Every other feature section was removed from this page (not
// deleted from the site — the routes still exist in the reserved area).
// Fix batch 9 (2026-12-11, Wei): declutter — the single 公民 hub was shown
// three times (LevelMap node + 科目複習 card + 今日推薦練習 card). Now the
// LevelMap node is the one entry point; the recommendation survives only as
// one compact line under the map, and the subject grid is gone (地理/歷史
// are already shown as coming-soon nodes in the map). The second Novi banner
// at the bottom is gone too — the hero CTA + the Novi dock are enough.
// Kept: hero (CTAs only to 刷題 / 單字), 學習進度地圖 (LevelMap + 一行推薦),
// 段考單字總複習 (ExamVocabularyReviewSection), 每日單字 (WordsPanel),
// 成就徽章（縮成一行）. Removed: 任務與獎勵、學習分析、
// 成績趨勢、錯誤模式、精熟度、主動提醒、考試/段考倒數、活動、每週小考、
// 最近成績、學習中心 / AI 教材 / OCR / IELTS / TOEIC / 線上 PK 等入口，
// 以及通往其他功能的連結.
//
// Loading (2026-12-11): one branded moment — the robot Novi — while the
// first data arrives, then content appears. No grey skeleton-bar grids on
// this page, and no second skeleton wave: each section below renders as
// its own data lands (a small teal shimmer at most), never a whole-page
// skeleton again. The /dashboard and /exam-prep/available calls are
// shared with AppShell through ShellDataContext instead of being fetched
// twice on every entry.

// 把正式範圍的章節 / 單元清單壓成一行顯示，例如
// ["B1L2", "B1L5", "B1L6", "B1L7"] → "B1L2、L5、L6、L7"。
// 只去掉所有項目共有的前綴，其餘原樣以「、」連接；沒有共用前綴
// 或任一項目去掉前綴後為空時，直接原樣連接，絕不改寫原始文字。
function compressScope(items: string[]): string {
  if (items.length <= 1) return items.join("、");
  let prefix = items[0];
  for (const item of items.slice(1)) {
    let i = 0;
    while (i < prefix.length && i < item.length && prefix[i] === item[i]) i++;
    prefix = prefix.slice(0, i);
    if (!prefix) break;
  }
  if (!prefix) return items.join("、");
  const rest = items.map((item) => item.slice(prefix.length));
  if (rest.some((part) => !part)) return items.join("、");
  return [items[0], ...rest.slice(1)].join("、");
}

/** 還在等資料時的小型薄荷綠 shimmer（取代灰色 skeleton 條），只占一行。 */
function TealShimmer({ label }: { label: string }) {
  return <span className="mt-0.5 inline-block h-4 w-20 animate-pulse rounded-full bg-[#D9F2EE]" role="status" aria-label={label} />;
}

export default function DashboardPage() {
  // AppShell already fetched these for its header/nav — reuse them instead
  // of calling the same endpoints again. Outside the shell (never the case
  // for this route) each hook falls back to its own fetch.
  const shell = useShellData();
  const dashboardFallback = useApi<DashboardSummary>(shell ? null : "/dashboard");
  const examPrepFallback = useApi<ExamPrepSummary>(shell ? null : "/exam-prep/available");
  const dashboard = shell?.dashboard ?? dashboardFallback;
  const examPrep = shell?.examPrep ?? examPrepFallback;
  const examHubs = useApi<{ hubs: LevelHub[] }>("/exam-hubs/available");

  const data = dashboard.data;
  // The one branded loading moment: Novi, teal pulse, no grey skeleton.
  if (dashboard.loading && !data) {
    return <NoviLoading />;
  }
  if (dashboard.error || !data) return <ErrorState message={dashboard.error ?? "載入失敗"} onRetry={dashboard.reload} />;

  return (
    <div className="space-y-4">
      {(() => {
        const openPrep = examPrep.data?.activities.find((activity) => activity.effectiveStatus === "open");
        const firstHub = examHubs.data?.hubs[0];
        const mockHref = openPrep ? `/exam-prep/${openPrep.id}` : firstHub ? `/exam-hubs/${firstHub.id}` : null;
        const hasMock = Boolean(openPrep || firstHub);
        const topAnnouncements = data.announcements.filter((announcement) => announcement.importance === "high" || announcement.importance === "critical" || announcement.pinned).slice(0, 2);
        return (
          <section aria-label="今日主行動" className="game-novi-banner anim-in overflow-visible">
            
            <div className="flex flex-col gap-4 p-5 sm:flex-row sm:items-center sm:justify-between sm:p-6">
              <span className="novi-hero-bob shrink-0 self-start sm:self-center"><NoviAvatar size={64} state="happy" /></span>
              <div className="min-w-0 flex-1">
                <p className="text-xs font-extrabold uppercase tracking-[.2em] text-[#0B7A6B]">{data.greeting}・{data.today}</p>
                <h1 className="mt-1 text-2xl font-black text-[#1e293b] sm:text-3xl">Novi 說：今天，先完成一件小事</h1>
                <p className="mt-1 text-sm text-[#334155]">{hasMock ? `正在開放：${openPrep ? openPrep.name : firstHub!.name}` : "目前沒有開放的模考，題目準備好後會出現在這裡。"}</p>
              </div>
              <div className="flex shrink-0 flex-col items-start gap-2 sm:flex-row sm:items-center">
                {mockHref && (
                  <Link href={mockHref}>
                    <Button size="lg" className="!rounded-full px-8">開始模考 →</Button>
                  </Link>
                )}
                <Link href="/exam-vocabulary">
                  <Button size="lg" variant="ghost" className="!rounded-full px-6">背單字 →</Button>
                </Link>
              </div>
            </div>
            {topAnnouncements.length > 0 && (
              <div className="divide-y divide-[#e2e8f0]">
                {topAnnouncements.map((announcement) => (
                  <Link key={announcement.id} href={`/announcements/${announcement.id}`} className="block px-5 py-3 text-sm font-semibold text-[#1e293b] hover:bg-[#F4FAF9]">
                    <span className="mr-2 rounded-full bg-[#E3F3FB] px-2 py-0.5 text-[11px] font-extrabold text-[#0b6fa4]">公告</span>
                    {announcement.title}
                  </Link>
                ))}
              </div>
            )}
          </section>
        );
      })()}
      <section aria-label="今日狀態" className="anim-in flex flex-wrap items-center gap-2" style={{ animationDelay: "70ms" }}>
        <span className="game-pill game-pill-flame"><span aria-hidden="true" className="streak-flame">🔥</span>{data.streak > 0 ? `連勝 ${data.streak} 天` : "今天開始，連續 1 天！"}</span>
        <span className="game-pill"><NoviAvatar size={20} state="idle" />Novi Lv.{data.novi?.level ?? 1}・{data.novi?.xp ?? 0} XP</span>
        <Link href="/profile?tab=nova" className="game-pill game-pill-gold">◆ {data.nova} Nova</Link>
      </section>

      <section aria-label="學習進度地圖" className="anim-in space-y-3" style={{ animationDelay: "140ms" }}>
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-lg font-black text-[#1E293B]">學習進度地圖</h2>
          <span className="text-xs text-muted">關卡就是段考專區</span>
        </div>
        {examHubs.loading && !examHubs.data ? (
          <div className="game-card p-4" role="status" aria-label="關卡載入中"><span className="block h-4 w-56 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" /></div>
        ) : (
          <LevelMap hubs={examHubs.data?.hubs ?? []} mode="progress" />
        )}
        {(() => {
          // 今日推薦練習（舊的獨立卡片）已併成地圖下的一行連結：同一個公民 hub
          // 只在這裡出現一次文案，科目／範圍只用 hub 的真實 formalScope 資料。
          const civicsHub = examHubs.data?.hubs.find((hub) => hub.formalScope?.subject === "公民");
          const civicsCount = civicsHub?.questionCount ?? 0;
          if (!civicsHub || !civicsHub.formalScope || civicsCount <= 0) return null;
          const recommendSubject = (civicsHub.formalScope.subject ?? "").trim();
          const scopeItems = (civicsHub.formalScope.units?.length ? civicsHub.formalScope.units : civicsHub.formalScope.chapters ?? []).map((item) => item.trim()).filter(Boolean);
          const scopeText = scopeItems.length ? compressScope(scopeItems) : "";
          return (
            <p className="text-sm">
              <Link href={`/exam-hubs/${civicsHub.id}`} className="focus-ring font-black text-[#0B7A6B] hover:underline">
                <span className="mr-1 text-[#FFC53D]" aria-hidden="true">★</span>今天不如來刷點{recommendSubject}{scopeText ? `，範圍 ${scopeText}` : ""} →
              </Link>
              <span className="ml-2 text-xs text-muted">共 {civicsCount} 題</span>
            </p>
          );
        })()}
      </section>

      <section aria-label="成就徽章" className="game-card anim-in space-y-1 p-3" style={{ animationDelay: "210ms" }}>
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-sm font-black text-[#1E293B]">🏆 成就徽章</h2>
          <Link href="/profile" className="text-xs font-bold text-[#0B7A6B] hover:underline">全部徽章 →</Link>
        </div>
        <AchievementBadges variant="row" />
      </section>

      <ExamVocabularyReviewSection />

      <section aria-label="每日單字" className="space-y-3">
        <h2 className="text-lg font-black text-[#1E293B]">每日單字</h2>
        <WordsPanel />
      </section>

    </div>
  );
}
