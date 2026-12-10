"use client";

import Link from "next/link";
import { useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Progress, Skeleton, Textarea, useToast } from "@/components/ui";
import { LineChart } from "@/components/charts";
import { SymbolIcon } from "@/components/Symbol";
import { NoviAvatar } from "@/components/brand";
import { apiPost, useApi } from "@/lib/api";
import { NovaCostNotice } from "@/components/NovaCostNotice";
import { WordsPanel } from "@/features/study/panels-c";
import { ExamVocabularyReviewSection } from "@/features/study/exam-vocabulary-review-section";
import { formatTaipeiDate, formatTaipeiDateTime } from "@/lib/date-time";

type SubjectStat = {
  subject: string;
  average: number;
  latest: number;
  first: number;
  trend: "up" | "down" | "flat" | "volatile";
  delta: number;
  series: Array<{ date: string; percentage: number; examName: string }>;
};

type ConceptMasteryEntry = {
  conceptId: string;
  mastery: number;
  itemCount: number;
  totalReps: number;
  totalLapses: number;
  avgRetrievability: number;
  lastReviewedAt: string | null;
  title: string;
  subject: string;
  label: string;
};

type ConceptMasteryResponse = {
  concepts: ConceptMasteryEntry[];
  hasData: boolean;
  conceptCount: number;
  reviewedItemCount: number;
};

type Adaptive = {
  metrics: { reviewsDue: number; events30d: number; correctEvents30d: number; studySeconds30d: number; activeDays30d: number };
  recommendations: Array<{ kind: string; priority: number; title: string; reason: string; count?: number; mastery?: number; subject?: string }>;
};

type Dashboard = {
  today: string;
  greeting: string;
  minutes: number;
  focusMinutes: number;
  goal: number;
  streak: number;
  tasks: Array<{ id: string; title: string; progress: number; target: number; rewardNova: number; rewardXp: number; claimedAt: string | null }>;
  weeklyTask: { title: string; progress: number; target: number; rewardNova: number; rewardXp: number };
  plan: { totalMinutes: number; rationale: string; blocks: Array<{ subject: string; minutes: number; focus: string; done: boolean }> };
  stats: SubjectStat[];
  weakest: SubjectStat | null;
  recentGrades: Array<{ id: string; subject: string; examName: string; score: number; fullScore: number; examDate: string; percentage: number }>;
  upcomingExams: Array<{ id: string; name: string; examDate: string; daysLeft: number }>;
  countdowns: Array<{ type: string; name: string; date: string; daysLeft: number; urgent: boolean }>;

  dueWrong: number;
  wordsDue: number;
  nova: number;
  novi: { level: number; xp: number } | null;
  activities: Array<{ id: string; title: string; cover: string; goalValue: number; progress: number; rewardNova: number; endsAt: string }>;
  announcements: Array<{ id: string; title: string; body: string; link: string; pinned: boolean; importance?: string }>;
  marquee: Array<{ id: string; title: string; body?: string; link?: string }>;
  openWeek: { id: string; weekCode: string; title: string; novaCost: number } | null;
  isPro: boolean;
  aiEnabled: boolean;
};

const TREND_LABEL = { up: "↗ 上升", down: "↘ 下降", flat: "→ 持平", volatile: "↕ 波動" };
const studentTitle = (value: string) => value.replace(/^\s*\d{3,4}學年度\s*/, "");

export default function DashboardPage() {
  const toast = useToast();
  const { data, loading, error, reload } = useApi<Dashboard>("/dashboard");
  const adaptive = useApi<Adaptive>("/adaptive/next");
  const radar = useApi<{ metrics: Array<{ key: string; label: string; value: number; evidence: string }>; weakest: { label: string; value: number; evidence: string } | null }>("/learning/radar");
  const conceptMastery = useApi<ConceptMasteryResponse>("/learning/concept-mastery");
  const alerts = useApi<{ alerts: Array<{ id: string; title: string; body: string; evidence: Record<string, unknown> }>; enabled: boolean }>("/ai/alerts");
  const patterns = useApi<{ patterns: Array<{ subject: string; reason: string; count: number; questionCount: number; evidence: string }>; enoughData: boolean }>("/learning/error-patterns");
  const examHubs = useApi<{ hubs: Array<{ id: string; name: string; examNumber: string; closeAt: string | null; formalScope: { subject?: string } | null; questionCount: number }> }>("/exam-hubs/available");
  const examPrep = useApi<{ activities: Array<{ id: string; name: string; closeAt: string | null; effectiveStatus: string; subjects: Array<{ subject: string }> }> }>("/exam-prep/available");
  const examPolicies = useApi<{ policies: Array<{ id: string; schoolName: string; educationLevel: string; grade: number; term: string; examName: string; examDate: string; daysLeft: number }> }>("/exam-date-policies");
  const [appealExam, setAppealExam] = useState<Dashboard["upcomingExams"][number] | null>(null);
  const [appealDate, setAppealDate] = useState("");
  const [appealReason, setAppealReason] = useState("");
  const [appealSending, setAppealSending] = useState(false);

  async function submitExamAppeal() {
    if (!appealExam || !appealDate || appealReason.trim().length < 5) return toast.push("error", "請填寫正確日期與至少 5 個字的申請理由");
    setAppealSending(true);
    try {
      await apiPost("/exam-date-appeals", { examId: appealExam.id, examName: appealExam.name, currentExamDate: appealExam.examDate, requestedExamDate: appealDate, reason: appealReason.trim() });
      toast.push("success", "異議申請已送出，等待管理員審核");
      setAppealExam(null); setAppealDate(""); setAppealReason("");
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "申請失敗"); } finally { setAppealSending(false); }
  }


  if (loading) {
    return (
      <div className="space-y-4">
        <Card><Skeleton lines={3} /></Card>
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          {Array.from({ length: 4 }).map((_, i) => (
            <Card key={i}><Skeleton lines={2} /></Card>
          ))}
        </div>
      </div>
    );
  }
  if (error || !data) return <ErrorState message={error ?? "載入失敗"} onRetry={reload} />;


  return (
    <div className="space-y-4">
      {(() => {
        const openPrep = examPrep.data?.activities.find((activity) => activity.effectiveStatus === "open");
        const firstHub = examHubs.data?.hubs[0];
        const mockHref = openPrep ? `/exam-prep/${openPrep.id}` : firstHub ? `/exam-hubs/${firstHub.id}` : "/weekly";
        const mockLabel = openPrep ? openPrep.name : firstHub ? firstHub.name : "每週小考";
        const hasMock = Boolean(openPrep || firstHub);
        const topAnnouncements = data.announcements.filter((announcement) => announcement.importance === "high" || announcement.importance === "critical" || announcement.pinned).slice(0, 2);
        return (
          <section aria-label="今日主行動" className="mint-card overflow-hidden !p-0">
            <div className="flex flex-col gap-4 bg-gradient-to-br from-[#D9F2EE] to-[#EAF7F5] p-5 sm:flex-row sm:items-center sm:justify-between sm:p-6">
              <div>
                <p className="text-xs font-extrabold uppercase tracking-[.2em] text-[#0B7A6B]">{data.greeting}・{data.today}</p>
                <h1 className="mt-1 text-2xl font-black text-[#1e293b] sm:text-3xl">今天，先完成一件小事</h1>
                <p className="mt-1 text-sm text-[#334155]">{hasMock ? `正在開放：${mockLabel}` : "目前沒有開放的模考，先去每週小考練一練。"}</p>
              </div>
              <div className="flex shrink-0 flex-col items-start gap-2">
                <Link href={mockHref}>
                  <Button size="lg" className="!rounded-full px-8">開始模考 →</Button>
                </Link>
                <Link href="/features" className="text-sm font-bold text-[#0b6fa4] underline">看看其他功能 →</Link>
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
        <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FFE4E0] px-3 py-1.5 text-sm font-extrabold text-[#7A2E25]"><span aria-hidden="true">🔥</span>連勝 {data.streak} 天</span>
        <span className="inline-flex items-center gap-1.5 rounded-full bg-[#EAF7F5] px-3 py-1.5 text-sm font-extrabold text-[#0B7A6B]"><span aria-hidden="true">✦</span>本週目標 {data.weeklyTask.progress}/{data.weeklyTask.target}</span>
        <span className="inline-flex items-center gap-1.5 rounded-full bg-[#FEF3C7] px-3 py-1.5 text-sm font-extrabold text-[#92400E]"><span aria-hidden="true">⭐</span>Nova {data.nova}</span>
        <span className="inline-flex items-center gap-1.5 rounded-full bg-white px-3 py-1.5 text-sm font-extrabold text-[#1E293B] ring-1 ring-[#E2E8F0]">Novi Lv.{data.novi?.level ?? 1}・{data.novi?.xp ?? 0} XP</span>
      </section>

      <section aria-label="科目複習" className="space-y-3">
        <div className="flex items-end justify-between gap-3">
          <h2 className="text-lg font-black text-[#1E293B]">科目複習</h2>
          <span className="text-xs text-muted">只顯示社會科</span>
        </div>
        <div className="grid grid-cols-3 gap-2 sm:gap-3">
          {(() => {
            // 公民題目：段考衝刺專區（migration 0163，sprint 題庫）。學生用
            // /exam-hubs/available 就能看到，不再走管理員限定的閱讀 API。
            // 題數一律用回傳的 questionCount，絕不寫死 50。
            const civicsHub = examHubs.data?.hubs.find((hub) => hub.formalScope?.subject === "公民");
            const civicsCount = civicsHub?.questionCount ?? 0;
            const civicsOpen = Boolean(civicsHub) && civicsCount > 0;
            const subjects = [
              { name: "公民", icon: "school" as const, tint: "bg-[#D9F2EE]", iconBg: "bg-[#0E9F8A]", open: civicsOpen, status: examHubs.loading ? "確認題目中…" : civicsOpen ? `共 ${civicsCount} 題` : "題目準備中", detail: civicsOpen && civicsHub ? civicsHub.name : undefined, href: civicsOpen && civicsHub ? `/exam-hubs/${civicsHub.id}` : undefined },
              { name: "地理", icon: "book" as const, tint: "bg-[#E3F3FB]", iconBg: "bg-[#4AA8D8]", open: false, status: "題目準備中", detail: undefined, href: undefined },
              { name: "歷史", icon: "history" as const, tint: "bg-[#FFE4E0]", iconBg: "bg-[#E85A4A]", open: false, status: "題目準備中", detail: undefined, href: undefined },
            ];
            return subjects.map((subject) => {
              const inner = (
                <>
                  <span className={`grid h-11 w-11 place-items-center rounded-2xl text-white sm:h-12 sm:w-12 ${subject.iconBg}`}><SymbolIcon name={subject.icon} size={22} /></span>
                  <span className="mt-2 block text-base font-black text-[#1E293B] sm:text-lg">{subject.name}</span>
                  <span className="mt-0.5 block text-[11px] leading-4 text-[#64748B] sm:text-xs">{subject.status}</span>
                  {subject.detail && <span className="mt-1 block truncate text-[11px] leading-4 text-[#64748B]">{subject.detail}</span>}
                  {subject.open && <span className="mt-3 inline-flex items-center gap-1 rounded-full bg-[#0E9F8A] px-3 py-1.5 text-xs font-bold text-white">開始練習 →</span>}
                </>
              );
              const cardClass = `rounded-3xl border border-[#E2E8F0] p-3 sm:p-4 ${subject.tint}`;
              return subject.open && subject.href ? (
                <Link key={subject.name} href={subject.href} className={`${cardClass} transition hover:-translate-y-0.5 hover:border-[#0E9F8A] hover:shadow-[0_8px_24px_rgba(30,41,59,0.06)]`}>{inner}</Link>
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
          const civicsHub = examHubs.data?.hubs.find((hub) => hub.formalScope?.subject === "公民");
          const civicsCount = civicsHub?.questionCount ?? 0;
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
              <div className="mint-card flex items-center justify-between gap-3 p-4">
                <div className="min-w-0">
                  <p className="truncate text-sm font-bold text-[#1E293B] sm:text-base">{civicsHub.name}</p>
                  <p className="mt-0.5 text-xs text-muted">共 {civicsCount} 題</p>
                </div>
                <Link href={`/exam-hubs/${civicsHub.id}`} className="focus-ring shrink-0 rounded-full bg-[#0E9F8A] px-4 py-2 text-sm font-bold text-white hover:bg-[#0B7A6B]">開始</Link>
              </div>
            </div>
          );
        })()}
      </section>

      <details className="mint-card p-4 sm:p-5" open={false}>
        <summary className="cursor-pointer text-base font-extrabold text-[#1e293b]">更多：學習分析、成績與提醒</summary>
        <div className="mt-4 space-y-4">
      <section aria-label="每日與每週任務" className="grid gap-4 lg:grid-cols-2">
        <Card title="☀️ 今日任務" subtitle="挑幾個簡單目標完成，完成後記得領取 Nova 與 XP。">
          <div className="space-y-2">{data.tasks.slice(0, 4).map((task) => { const done = task.progress >= task.target; const claimed = Boolean(task.claimedAt); return <div key={task.id} className="glass-soft rounded-xl p-3"><div className="flex items-start justify-between gap-3"><div className="min-w-0"><p className="text-sm font-semibold">{task.title}</p><p className="mt-1 text-xs text-muted">{Math.min(task.progress, task.target)} / {task.target}・獎勵 {task.rewardNova} Nova + {task.rewardXp} XP</p></div>{claimed ? <Badge tone="green">已領取</Badge> : done ? <Button size="sm" onClick={async () => { try { await apiPost(`/tasks/daily/${task.id}/claim`, {}); toast.push("success", "任務獎勵已領取！"); await reload(); } catch (err) { toast.push("error", err instanceof Error ? err.message : "領取失敗"); } }}>領取</Button> : <span className="text-xs text-muted">進行中</span>}</div><Progress value={Math.min(task.progress, task.target)} max={task.target} tone={done ? "green" : "cyan"} /></div>; })}{!data.tasks.length && <p className="text-sm text-muted">今日任務正在準備中，重新整理即可載入。</p>}</div>
        </Card>
        <Card title="🌙 本週任務" subtitle="不用一次完成，每天做一點就能累積。">
          <div className="glass-soft rounded-xl p-4"><div className="flex items-start justify-between gap-3"><div><p className="font-semibold">{data.weeklyTask.title}</p><p className="mt-1 text-xs text-muted">完成每日任務即可累積本週進度；每日任務的 Nova 與 XP 會在完成後直接領取。</p></div><Badge tone={data.weeklyTask.progress >= data.weeklyTask.target ? "green" : "violet"}>{data.weeklyTask.progress >= data.weeklyTask.target ? "已完成" : "進行中"}</Badge></div><div className="mt-3 flex items-center gap-3"><Progress value={data.weeklyTask.progress} max={data.weeklyTask.target} tone="violet" /><span className="shrink-0 text-xs tabular-nums text-muted">{data.weeklyTask.progress}/{data.weeklyTask.target}</span></div><Link href="/weekly" className="mt-3 inline-block text-sm text-[#0b6fa4] underline">前往每週小考，繼續學習 →</Link></div>
        </Card>
      </section>
      {/* Novi greeting */}
      <Card className="!p-0 overflow-hidden">
        <div className="flex flex-col gap-3 bg-[#D9F2EE]">
          {data.countdowns?.[0] && <div className={`order-first rounded-2xl border px-4 py-2 text-center sm:order-last sm:min-w-[150px] ${data.countdowns[0].urgent ? "border-[#E5484D]/40 bg-[#FFDFE0]" : "border-[#7CC7E8]/50 bg-[#E3F3FB]"}`}><p className="text-[10px] font-semibold text-muted">{data.countdowns[0].name}</p><strong className="block text-4xl font-black tabular-nums text-[#1e293b]">{data.countdowns[0].daysLeft}</strong><span className="text-xs text-muted">天倒數</span></div>}
          <NoviAvatar size={76} state={data.dueWrong > 0 ? "remind" : "happy"} />
          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-center gap-2">
              <h1 className="text-lg font-bold sm:text-xl">🤖 Novi 今天建議</h1>
              {data.isPro && <Badge tone="gold">Nova Pro</Badge>}
              {!data.aiEnabled && <Badge tone="muted">AI 未設定</Badge>}
            </div>
            <p className="mt-1 text-sm leading-relaxed text-muted">可從學習中心、錯題複習、單字或線上課程選擇下一步。</p>
            {data.countdowns?.some((countdown) => countdown.daysLeft < 5) && <p className="mt-2 rounded-lg bg-rose-400/10 px-2 py-1 text-xs font-semibold text-[#E5484D]">距離重要考試不到 5 天，今天請優先完成複習任務。</p>}
            <div className="mt-3 flex flex-wrap gap-2">
              <Link href="/study?tab=plan">
                <Button size="sm">看看今天可以做什麼</Button>
              </Link>
              <Link href="/ai">
                <Button size="sm" variant="ghost">
                  問 Novi
                </Button>
              </Link>
            </div>
          </div>
        </div>
      </Card>

      {adaptive.data && (
        <Card title="🧭 Novi 的下一步建議" subtitle="依照你的實際複習、錯題與知識點狀態整理，僅供參考。">
          <div className="mb-3 grid grid-cols-3 gap-2 text-center text-xs">
            <Link href="/review" className="glass-soft block rounded-xl p-2 transition hover:border-cyan-300/50 hover:bg-cyan-300/10" aria-label="前往今日複習"><p className="text-muted">到期複習{adaptive.data.metrics.reviewsDue > 0 ? "・開始複習 →" : ""}</p><p className="mt-1 text-lg font-bold text-[#0b6fa4]">{adaptive.data.metrics.reviewsDue}</p></Link>
            <div className="glass-soft rounded-xl p-2"><p className="text-muted">近 30 天活動</p><p className="mt-1 text-lg font-bold text-[#6d28d9]">{adaptive.data.metrics.activeDays30d} 天</p></div>
            <div className="glass-soft rounded-xl p-2"><p className="text-muted">近 30 天正確</p><p className="mt-1 text-lg font-bold text-[#0B7A6B]">{adaptive.data.metrics.correctEvents30d}</p></div>
          </div>
          <div className="space-y-2">
            {adaptive.data.recommendations.slice(0, 4).map((item) => (
              <div key={`${item.kind}-${item.title}`} className="glass-soft flex items-start gap-3 rounded-xl p-3">
                <span className="text-lg">{item.kind === "review" ? "🔁" : item.kind === "wrong" ? "🧩" : "📚"}</span>
                <div className="min-w-0"><p className="text-sm font-semibold">{item.title}</p><p className="mt-1 text-xs leading-5 text-muted">{item.reason}</p></div>
              </div>
            ))}
            {!adaptive.data.recommendations.length && <p className="text-sm text-muted">目前沒有需要優先處理的項目。</p>}
          </div>
        </Card>
      )}

      <div className="mint-card-soft px-4 py-3 text-sm text-[#334155]">
        <span className="font-extrabold text-[#1e293b]">今日已學習 {data.minutes} 分鐘</span>
        <span className="text-[#64748b]">（目標 {data.goal} 分鐘・專注 {data.focusMinutes} 分鐘）</span>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <WordsPanel />
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="🧠 我的學習能力" subtitle={radar.data?.weakest ? `目前最值得補強：${radar.data.weakest.label}` : "完成更多真實學習紀錄後會開始分析"}>
          <div className="grid grid-cols-2 gap-2 sm:grid-cols-3">
            {(radar.data?.metrics ?? []).map((metric) => <div key={metric.key} className="glass-soft rounded-xl p-3"><div className="flex items-center justify-between gap-2"><span className="text-xs">{metric.label}</span><b className="text-[#0b6fa4]">{metric.value}</b></div><Progress value={metric.value} max={100} tone={metric.value < 60 ? "violet" : "cyan"} /><p className="mt-1 line-clamp-2 text-[10px] text-muted">{metric.evidence}</p></div>)}
          </div>
          {!radar.loading && !radar.data?.metrics.length && <EmptyState title="還沒有足夠資料" hint="完成題目、單字複習或考試後，這裡會使用真實紀錄更新。" />}
        </Card>
        <Card title="🔍 Novi 發現的錯誤模式" subtitle="只顯示有資料證據的重複錯誤，不憑感覺猜測。">
          <div className="space-y-2">{patterns.data?.patterns.map((pattern) => <div key={`${pattern.subject}-${pattern.reason}`} className="glass-soft rounded-xl p-3"><p className="text-sm font-semibold">{pattern.subject}・{pattern.reason}</p><p className="mt-1 text-xs text-muted">{pattern.evidence}</p><Link href="/study?tab=wrong" className="mt-2 inline-block text-xs text-[#0B7A6B] underline">針對這個問題開始訓練 →</Link></div>)}{patterns.data && !patterns.data.patterns.length && <EmptyState title="目前沒有重複錯誤模式" hint="累積至少幾次錯題分析後，Novi 才會建立證據。" />}</div>
        </Card>
      </div>

      <Card title="📊 各概念精熟度" subtitle={conceptMastery.data?.hasData ? `依 FSRS 複習紀錄計算，共 ${conceptMastery.data.conceptCount} 個概念・${conceptMastery.data.reviewedItemCount} 筆已複習項目；只顯示真正複習過的概念` : "完成第一次複習後，這裡會顯示每個概念的掌握程度"}>
        {conceptMastery.loading && <Skeleton lines={3} />}
        {!conceptMastery.loading && (conceptMastery.data?.concepts ?? []).length > 0 && (
          <div className="space-y-3">
            {conceptMastery.data!.concepts.map((concept) => (
              <div key={concept.conceptId} className="glass-soft rounded-xl p-3">
                <div className="flex items-center justify-between gap-2">
                  <p className="min-w-0 truncate text-sm font-semibold">{concept.title}<span className="ml-2 text-xs font-normal text-muted">{concept.subject}</span></p>
                  <Badge tone={concept.mastery >= 80 ? "green" : concept.mastery >= 60 ? "cyan" : concept.mastery >= 40 ? "gold" : "rose"}>{concept.label} {concept.mastery}</Badge>
                </div>
                <div className="mt-2"><Progress value={concept.mastery} max={100} tone={concept.mastery < 40 ? "violet" : "cyan"} /></div>
                <p className="mt-1 text-[11px] text-muted">{concept.itemCount} 個項目・{concept.totalReps} 次複習{concept.totalLapses > 0 ? `・${concept.totalLapses} 次遺忘` : ""}{concept.lastReviewedAt ? `・上次複習 ${formatTaipeiDate(concept.lastReviewedAt)}` : ""}</p>
              </div>
            ))}
            <p className="text-[11px] text-muted">分數來自每項複習的 FSRS 記憶狀態（可提取性、複習次數、遺忘次數與穩定度），不是考試分數；沒複習過的概念不會出現在這裡。</p>
            <Link href="/review" className="inline-block text-xs text-[#0B7A6B] underline">前往今日複習，更新精熟度 →</Link>
          </div>
        )}
        {!conceptMastery.loading && !(conceptMastery.data?.concepts ?? []).length && (
          <EmptyState title="還沒有概念精熟度資料" hint="到「今日複習」完成第一次複習後，這裡會依真實複習紀錄顯示每個概念的掌握程度，不會為沒複習過的概念編造分數。" action={<Link href="/review"><Button size="sm" variant="ghost">開始今日複習</Button></Link>} />
        )}
      </Card>

      <Card title="🤖 Novi 主動提醒" subtitle={alerts.data?.enabled === false ? "主動提醒已關閉，可在個人設定重新開啟。" : "提醒內容只會來自你的實際學習紀錄。"}>
        <div className="space-y-2">{alerts.data?.alerts.slice(0, 3).map((alert) => <div key={alert.id} className="glass-soft rounded-xl p-3"><p className="text-sm font-semibold">{alert.title}</p><p className="mt-1 text-xs leading-5 text-muted">{alert.body}</p></div>)}{alerts.data?.enabled !== false && !alerts.data?.alerts.length && <p className="text-sm text-muted">目前沒有需要打擾你的提醒，維持自己的節奏就好。</p>}</div>
      </Card>

      {data.countdowns?.length > 0 && (
        <section className="grid gap-3 sm:grid-cols-2" aria-label="重要倒數">
          {data.countdowns.map((countdown) => (
            <div key={countdown.type} className={`relative overflow-hidden rounded-2xl border p-5 ${countdown.urgent ? "border-[#E5484D]/50 bg-[#FFDFE0]" : "border-[#7CC7E8]/50 bg-[#E3F3FB]"}`}>
              <p className={`text-xs font-semibold tracking-[0.24em] ${countdown.urgent ? "text-[#E5484D]" : "text-[#0b6fa4]"}`}>{countdown.urgent ? "⚠ 最後衝刺" : "✦ 重要倒數"}</p>
              <p className="mt-1 text-sm text-muted">{countdown.name}</p>
              <div className="mt-1 flex items-end gap-2"><strong className={`text-5xl font-black tabular-nums ${countdown.urgent ? "text-[#E5484D]" : "text-[#1e293b]"}`}>{countdown.daysLeft}</strong><span className="pb-1 text-lg text-muted">天</span></div>
              <p className="mt-1 text-xs text-muted">日期：{countdown.date}</p>
              {countdown.urgent && <p className="mt-3 text-xs font-semibold text-[#E5484D]">這是依照你設定的考試日期顯示的提醒。</p>}
            </div>
          ))}
        </section>
      )}
      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="⌁ 考試倒數" subtitle="日期來自你的考試設定；若學校公告不同，可提出異議申請。" action={<Link href="/grades" className="text-xs underline text-muted">管理</Link>}>
          {data.upcomingExams.length ? (
            <div className="space-y-2">
              {data.upcomingExams.map((e) => (
                <div key={e.id} className="glass-soft flex items-center justify-between px-3 py-2.5">
                  <div className="min-w-0">
                    <p className="truncate text-sm font-medium">{e.name}</p>
                    <p className="text-xs text-muted">{e.examDate}</p>
                    <button type="button" className="mt-1 text-[11px] text-[#0b6fa4] underline" onClick={() => { setAppealExam(e); setAppealDate(e.examDate); setAppealReason(""); }}>日期不符？提出異議</button>
                  </div>
                  <span className={`shrink-0 text-lg font-bold tabular-nums ${e.daysLeft <= 7 ? "text-[#E5484D]" : "text-[#0B7A6B]"}`}>{e.daysLeft} 天</span>
                </div>
              ))}
            </div>
          ) : (
            <EmptyState icon="⌁" title="尚未設定考試" hint="到成績頁新增段考或模擬考，可以查看成績與學習紀錄。" action={<Link href="/grades"><Button size="sm" variant="ghost">新增考試</Button></Link>} />
          )}
        </Card>

        <Card title="⌁ 個人段考倒數" subtitle="依你的學校、學制與年級匹配管理員設定的日期。" action={<Link href="/grades" className="text-xs underline text-muted">管理</Link>}>
          {examPolicies.data?.policies.length ? <div className="space-y-2">{examPolicies.data.policies.slice(0, 1).map((policy) => <div key={policy.id} className="glass-soft flex items-center justify-between px-3 py-2.5"><div><p className="text-sm font-medium">{policy.examName}</p><p className="text-xs text-muted">{policy.schoolName || "學校通用"}・{policy.term}・{policy.examDate}</p></div><span className="text-right text-xs text-[#0b6fa4]"><strong className="block text-base">{policy.daysLeft} 天</strong>最近一次</span></div>)}</div> : <EmptyState icon="⌁" title="尚未匹配到未到期段考" hint="請確認個人資料的學校、學制與年級，或等待管理員設定下一次段考日期。" />}
        </Card>
        <Card title="⌁ 成績趨勢" action={<Link href="/grades" className="text-xs underline text-muted">完整分析</Link>}>
          {data.stats.length ? (
            <div className="space-y-3">
              {data.stats.slice(0, 2).map((s) => (
                <div key={s.subject}>
                  <div className="flex items-center justify-between text-sm">
                    <span className="font-medium">{s.subject}</span>
                    <span className="text-xs text-muted">
                      平均 {s.average}・{TREND_LABEL[s.trend]}
                    </span>
                  </div>
                  <LineChart series={s.series.map((x) => ({ label: x.date.slice(5), value: x.percentage }))} height={90} suffix="%" />
                </div>
              ))}
              {data.weakest && <p className="text-xs text-muted">最需要補強：{data.weakest.subject}（平均 {data.weakest.average} 分）</p>}
            </div>
          ) : (
            <EmptyState icon="◒" title="還沒有成績資料" hint="新增第一筆成績，AI 就能開始分析趨勢與弱科。" action={<Link href="/grades"><Button size="sm" variant="ghost">新增成績</Button></Link>} />
          )}
        </Card>
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card title="◇ 進行中的活動">
          {data.activities.length ? (
            <div className="space-y-2">
              {data.activities.map((a) => (
                <div key={a.id} className="glass-soft px-3 py-2.5">
                  <div className="flex items-center justify-between gap-2">
                    <p className="truncate text-sm font-medium">
                      {a.cover} {a.title}
                    </p>
                    <Badge tone="gold">+{a.rewardNova} Nova</Badge>
                  </div>
                  <div className="mt-1.5">
                    <Progress value={a.progress} max={a.goalValue} tone="gold" />
                  </div>
                  <p className="mt-1 text-[11px] text-muted">
                    進度 {a.progress}/{a.goalValue}・結束於 {new Date(a.endsAt).toLocaleDateString("zh-TW")}
                  </p>
                </div>
              ))}
            </div>
          ) : (
            <EmptyState icon="◇" title="目前沒有進行中的活動" hint="管理員發布活動後會顯示在這裡。" />
          )}
        </Card>

        <Card title="▤ 每週小考">
          {data.openWeek ? (
            <Link href="/weekly" className="glass-soft focus-ring block px-3 py-2.5 text-sm hover:bg-[#F4FAF9]">
              <div className="flex items-center justify-between gap-2"><span>▦ {data.openWeek.title} 開放中</span><span className="text-[#0B7A6B]">前往 →</span></div>
              <NovaCostNotice cost={data.openWeek.novaCost} action="開始本週小考" className="mt-2" />
            </Link>
          ) : (
            <EmptyState icon="▦" title="目前沒有開放中的每週小考" />
          )}
        </Card>
      </div>

      {data.recentGrades.length > 0 && (
        <Card title="▧ 最近成績">
          <div className="overflow-x-auto scroll-thin">
            <table className="w-full min-w-[420px] text-sm">
              <thead>
                <tr className="text-left text-xs text-muted">
                  <th className="pb-2">日期</th>
                  <th className="pb-2">科目</th>
                  <th className="pb-2">考試</th>
                  <th className="pb-2 text-right">分數</th>
                </tr>
              </thead>
              <tbody>
                {data.recentGrades.map((g) => (
                  <tr key={g.id} className="border-t border-[var(--line)]">
                    <td className="py-2 text-muted">{g.examDate}</td>
                    <td className="py-2">{g.subject}</td>
                    <td className="max-w-[140px] truncate py-2">{g.examName}</td>
                    <td className="py-2 text-right tabular-nums">
                      {g.score}/{g.fullScore}（{Math.round(g.percentage)}%）
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Card>
      )}
        </div>
      </details>
      <Modal open={Boolean(appealExam)} onClose={() => setAppealExam(null)} title="段考日期異議申請">
        {appealExam && <div className="space-y-3"><p className="text-xs text-muted">目前系統日期：{appealExam.examDate}。審核通過後才會更新倒數，送出後請等待管理員確認。</p><Field label="你認為的段考日期"><Input type="date" value={appealDate} onChange={(e) => setAppealDate(e.target.value)} /></Field><Field label="申請理由"><Textarea value={appealReason} onChange={(e) => setAppealReason(e.target.value)} placeholder="例如：學校公告段考延期至……" /></Field><Button full loading={appealSending} onClick={submitExamAppeal}>送出異議申請</Button></div>}
      </Modal>
    </div>
  );
}
