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
// Kept: hero (CTAs only to 刷題 / 單字), 科目複習, 今日推薦練習,
// 段考單字總複習 (ExamVocabularyReviewSection), 每日單字 (WordsPanel),
// and the Novi assistant entry point. Removed: 任務與獎勵、學習分析、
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
          <section aria-label="今日主行動" className="game-novi-banner mt-8 overflow-visible">
            <div className="-mt-8 ml-4 w-max"><NoviAvatar size={72} state="happy" /></div>
            <div className="flex flex-col gap-4 p-5 pt-2 sm:flex-row sm:items-center sm:justify-between sm:p-6 sm:pt-2">
              <div>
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
      <section aria-label="今日狀態" className="flex flex-wrap items-center gap-2">
        <span className="game-pill game-pill-flame"><span aria-hidden="true">🔥</span>{data.streak > 0 ? `連勝 ${data.streak} 天` : "今天開始，連續 1 天！"}</span>
        <span className="game-pill"><NoviAvatar size={20} state="idle" />Novi Lv.{data.novi?.level ?? 1}・{data.novi?.xp ?? 0} XP</span>
        <Link href="/profile?tab=nova" className="game-pill game-pill-gold">◆ {data.nova} Nova</Link>
      </section>

      <section aria-label="學習進度地圖" className="space-y-3">
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-lg font-black text-[#1E293B]">學習進度地圖</h2>
          <span className="text-xs text-muted">關卡就是段考專區</span>
        </div>
        {examHubs.loading && !examHubs.data ? (
          <div className="game-card p-4" role="status" aria-label="關卡載入中"><span className="block h-4 w-56 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" /></div>
        ) : (
          <LevelMap hubs={examHubs.data?.hubs ?? []} mode="progress" />
        )}
      </section>

      <section aria-label="成就徽章" className="game-card space-y-2 p-4">
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-base font-black text-[#1E293B]">🏆 成就徽章</h2>
          <Link href="/profile" className="text-xs font-bold text-[#0B7A6B] hover:underline">全部徽章 →</Link>
        </div>
        <AchievementBadges variant="row" />
      </section>

      <section aria-label="科目複習" className="space-y-3">
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-lg font-black text-[#1E293B]">科目複習</h2>
          <span className="text-xs text-muted">只顯示社會科</span>
        </div>
        <div className="grid grid-cols-3 gap-2 sm:gap-3">
          {(() => {
            // 公民題目：今天想來點刷刷題（migration 0163，sprint 題庫）。學生用
            // /exam-hubs/available 就能看到，不再走管理員限定的閱讀 API。
            // 題數一律用回傳的 questionCount，絕不寫死 50。
            const civicsHub = examHubs.data?.hubs.find((hub) => hub.formalScope?.subject === "公民");
            const civicsCount = civicsHub?.questionCount ?? 0;
            const civicsOpen = Boolean(civicsHub) && civicsCount > 0;
            const subjects = [
              { name: "公民", icon: "school" as const, tint: "bg-[#0E9F8A] text-white", sub: "text-white/85", iconBg: "bg-white text-[#0B7A6B]", open: civicsOpen, status: examHubs.loading ? <TealShimmer label="題目載入中" /> : civicsOpen ? `共 ${civicsCount} 題` : "題目準備中", detail: civicsOpen && civicsHub ? civicsHub.name : undefined, href: civicsOpen && civicsHub ? `/exam-hubs/${civicsHub.id}` : undefined },
              { name: "地理", icon: "book" as const, tint: "bg-[#7CC7E8] text-[#1E293B]", sub: "text-[#334155]", iconBg: "bg-white text-[#0B6FA4]", open: false, status: "題目準備中", detail: undefined, href: undefined },
              { name: "歷史", icon: "history" as const, tint: "bg-[#FF7A6B] text-[#7A2E25]", sub: "text-[#7A2E25]/80", iconBg: "bg-white text-[#7A2E25]", open: false, status: "題目準備中", detail: undefined, href: undefined },
            ];
            return subjects.map((subject) => {
              const inner = (
                <>
                  <span className={`grid h-11 w-11 place-items-center rounded-2xl border-2 border-[#1e293b] shadow-[0_3px_0_#1e293b] sm:h-12 sm:w-12 ${subject.iconBg}`}><SymbolIcon name={subject.icon} size={22} /></span>
                  <span className="mt-2 block text-base font-black sm:text-lg">{subject.name}</span>
                  <span className={`mt-0.5 block text-[11px] leading-4 sm:text-xs ${subject.sub}`}>{subject.status}</span>
                  {subject.detail && <span className={`mt-1 block truncate text-[11px] leading-4 ${subject.sub}`}>{subject.detail}</span>}
                  {subject.open && <span className="mt-3 inline-flex items-center gap-1 rounded-full border-2 border-[#1e293b] bg-white px-3 py-1.5 text-xs font-bold text-[#0B7A6B] shadow-[0_3px_0_#1e293b]">開始練習 →</span>}
                </>
              );
              const cardClass = `rounded-[28px] border-[3px] border-[#1e293b] p-3 shadow-[0_4px_0_#1e293b] sm:p-4 ${subject.tint}`;
              return subject.open && subject.href ? (
                <Link key={subject.name} href={subject.href} className={`${cardClass} transition hover:-translate-y-0.5`}>{inner}</Link>
              ) : (
                <div key={subject.name} aria-disabled="true" className={`${cardClass} opacity-75`}>{inner}</div>
              );
            });
          })()}
        </div>
      </section>

      <ExamVocabularyReviewSection />

      <section aria-label="今日推薦練習" className="space-y-3">
        <h2 className="text-lg font-black text-[#1E293B]">今日推薦練習</h2>
        {(() => {
          // 題目還在載入時不顯示「沒有題目」的空狀態，等資料到了再判斷。
          if (examHubs.loading && !examHubs.data) {
            return (
              <div className="mint-card-soft p-4" role="status" aria-label="推薦練習載入中">
                <span className="block h-4 w-56 max-w-full animate-pulse rounded-full bg-[#D9F2EE]" />
                <span className="mt-2 block h-4 w-32 animate-pulse rounded-full bg-[#D9F2EE]" />
              </div>
            );
          }
          const civicsHub = examHubs.data?.hubs.find((hub) => hub.formalScope?.subject === "公民");
          const civicsCount = civicsHub?.questionCount ?? 0;
          // 推薦文案只用這顆 hub 的真實資料：科目取 formalScope.subject，
          // 範圍取 formalScope.units（有值時），否則取 formalScope.chapters。
          // 缺失的部分就省略，絕不寫死科目或範圍。
          const recommendSubject = civicsHub?.formalScope?.subject?.trim() || "";
          const scopeItems = (civicsHub?.formalScope?.units?.length ? civicsHub.formalScope.units : civicsHub?.formalScope?.chapters ?? []).map((item) => item.trim()).filter(Boolean);
          const scopeText = scopeItems.length ? compressScope(scopeItems) : "";
          if (!civicsHub || civicsCount <= 0) {
            return (
              <div className="mint-card-soft p-4 text-sm text-muted">
                <p className="font-semibold text-[#1E293B]">目前還沒有可以練習的題目</p>
                <p className="mt-1 text-xs leading-5">公民、地理、歷史的題目準備好後會出現在這裡。</p>
              </div>
            );
          }
          return (
            <div className="space-y-2">
              <div className="game-card flex items-center justify-between gap-3 p-4">
                <div className="min-w-0">
                  {recommendSubject && (
                    <Link href={`/exam-hubs/${civicsHub.id}`} className="focus-ring block text-sm font-black text-[#0B7A6B] hover:underline sm:text-base">
                      <span className="mr-1 text-[#FFC53D]" aria-hidden="true">★</span>今天不如來刷點{recommendSubject}{scopeText ? `，範圍 ${scopeText}` : ""}
                    </Link>
                  )}
                  <p className="truncate text-sm font-bold text-[#1E293B] sm:text-base">{civicsHub.name}</p>
                  <p className="mt-0.5 text-xs text-muted">共 {civicsCount} 題</p>
                </div>
                <Link href={`/exam-hubs/${civicsHub.id}`} className="focus-ring shrink-0 rounded-full bg-[#0E9F8A] px-4 py-2 text-sm font-bold text-white hover:bg-[#0B7A6B]">開始</Link>
              </div>
            </div>
          );
        })()}
      </section>

      <section aria-label="每日單字" className="space-y-3">
        <h2 className="text-lg font-black text-[#1E293B]">每日單字</h2>
        <div className="grid gap-4 lg:grid-cols-2">
          <WordsPanel />
        </div>
      </section>

      {/* Novi assistant entry point — the only AI entry left on this page. */}
      <div className="game-novi-banner">
        <div className="flex flex-col gap-3 p-5 sm:flex-row sm:items-center">
          <NoviAvatar size={76} state="happy" />
          <div className="min-w-0 flex-1">
            <h2 className="text-lg font-bold text-[#1E293B] sm:text-xl">🤖 Novi 助理</h2>
            <p className="mt-1 text-sm leading-relaxed text-muted">有題目或學習問題想問？Novi 可以陪你想一想。</p>
            <div className="mt-3">
              <Link href="/ai">
                <Button size="sm" variant="game-teal">問 Novi</Button>
              </Link>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
