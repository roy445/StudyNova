"use client";

import Link from "next/link";
import { Button, Card, ErrorState } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { NoviAvatar } from "@/components/brand";
import { NoviLoading } from "@/components/NoviLoading";
import { useApi } from "@/lib/api";
import { useShellData, type DashboardSummary, type ExamPrepSummary } from "@/lib/shell-data";
import { LevelMap } from "@/components/LevelMap";
import AnnouncementMarquee from "@/components/AnnouncementMarquee";
import ShareInviteButton from "@/components/ShareInviteButton";
import { type LevelHub } from "@/lib/level-map";
import { isCivicsOnlyActivity } from "@/lib/question-bank";
import { ExamVocabularyReviewSection } from "@/features/study/exam-vocabulary-review-section";

// Hide-features batch (2026-12-10, Wei): the dashboard shows ONLY 刷題區.
// Every other feature section was removed from this page (not
// deleted from the site — the routes still exist in the reserved area).
// Fix batch 9 (2026-12-11, Wei): declutter — the single 公民 hub was shown
// three times (LevelMap node + 科目複習 card + 今日推薦練習 card). The
// recommendation line and the subject grid are gone; LevelMap renders one
// track per subject now (Wei 2026-12-11). The second Novi banner at the
// bottom is gone too — the hero CTA + the Novi dock are enough.
// Kept: hero (CTAs to 刷題 / 分享給好友 — share reconnected 2026-12-11,
// Wei: share button + rewards on desktop and mobile), 學習進度地圖 (LevelMap).
// Removed 2026-12-12 (Wei): the badge row and the three status pills below the hero.
// 單字區 restored 2026-12-12 (Wei：單字總匯要留著）：hero 背單字 button and the
// 單字總匯三明治 section are back on this page (they were hidden earlier the
// same day, then Wei said to keep them).
// Pivot 2026-12-12 (Wei): hero primary CTA is now 開始刷題 → /question-bank
// (grade-first hub); 開始模考 hero button gone (mock exams live inside the
// question bank). The civics recommendation line is gone (civics hidden);
// the hero's 正在開放 line only ever names an open 段考衝刺 activity now,
// never a hub. 每日單字 section removed from the dashboard (not the same as
// the standalone 單字區 — that one stays visible).
// Removed: 任務與獎勵、學習分析、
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
  const examHubs = useApi<{ hubs: LevelHub[]; needsProfile?: boolean }>("/exam-hubs/available");

  const data = dashboard.data;
  // The one branded loading moment: Novi, teal pulse, no grey skeleton.
  if (dashboard.loading && !data) {
    return <NoviLoading />;
  }
  if (dashboard.error || !data) return <ErrorState message={dashboard.error ?? "載入失敗"} onRetry={dashboard.reload} />;

  return (
    <div className="space-y-4">
      {(() => {
        // 正在開放的段考衝刺活動才具名；公民活動不具名（公民已隱藏）。
        const openPrep = examPrep.data?.activities.find((activity) => activity.effectiveStatus === "open" && !isCivicsOnlyActivity(activity));
        const topAnnouncements = data.announcements.filter((announcement) => announcement.importance === "high" || announcement.importance === "critical" || announcement.pinned).slice(0, 4);
        return (
          <section aria-label="今日主行動" className="game-novi-banner anim-in overflow-visible">
            
            <div className="flex flex-col gap-4 p-5 sm:flex-row sm:items-center sm:justify-between sm:p-6">
              <span className="shrink-0 self-start sm:self-center"><NoviAvatar size={64} state="happy" /></span>
              <div className="min-w-0 flex-1">
                <p className="text-xs font-extrabold uppercase tracking-[.2em] text-[#0B7A6B]">{data.greeting}・{data.today}</p>
                <h1 className="mt-1 text-2xl font-black text-[#1e293b] sm:text-3xl">Novi 說：今天，先完成一件小事</h1>
                <p className="mt-1 text-sm text-[#334155]">{openPrep ? `正在開放：${openPrep.name}` : "題庫都在題庫大雜燴，先選年級再開始刷。"}</p>
              </div>
              <div className="flex shrink-0 flex-col items-start gap-2 sm:flex-row sm:items-center">
                <Link href="/question-bank">
                  <Button size="lg" className="!rounded-full px-8">開始刷題 →</Button>
                </Link>
                <Link href="/exam-vocabulary">
                  <Button size="lg" variant="game-gold" className="!rounded-full px-8">背單字 →</Button>
                </Link>
                <ShareInviteButton />
              </div>
            </div>
            <AnnouncementMarquee announcements={topAnnouncements} />
          </section>
        );
      })()}
      <section aria-label="學習進度地圖" className="anim-in space-y-3" style={{ animationDelay: "140ms" }}>
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-lg font-black text-[#1E293B]">學習進度地圖</h2>
          <span className="text-xs text-muted">只顯示你這個年級的試卷</span>
        </div>
        {examHubs.loading && !examHubs.data ? (
          <div className="game-card p-4" role="status" aria-label="關卡載入中"><span className="block h-4 w-56 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" /></div>
        ) : (
          <LevelMap hubs={examHubs.data?.hubs ?? []} mode="progress" streak={data.streak} needsProfile={examHubs.data?.needsProfile} />
        )}
      </section>
      <div className="anim-in" style={{ animationDelay: "220ms" }}>
        <ExamVocabularyReviewSection />
      </div>

    </div>
  );
}
