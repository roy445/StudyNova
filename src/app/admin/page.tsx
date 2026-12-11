"use client";

import { formatTaipeiDateTime, parseTaipeiDateTimeInput } from "@/lib/date-time";
import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Stat, Tabs, useToast } from "@/components/ui";
import { BarChart } from "@/components/charts";
import { apiGet, apiPatch, apiPost, apiPut, errorMessage, useApi } from "@/lib/api";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import { NAV_GROUPS, filterAdminSections } from "./nav-sections";

type AdminUser = {
  userId: string;
  novaId: string;
  email: string;
  displayName: string;
  role: string;
  status: string;
  blockedReason: string;
  blockedAt: string | null;
  createdAt: string;
  lastLoginAt: string | null;
  lastSeenAt: string | null;
  tier: string | null;
  expiresAt: string | null;
  nova: number | null;
  level: number | null;
  xp: number | null;
  activeTitle: string | null;
};
type GradeGoal = { id: string; subject: string; targetScore: number | null; baselineScore: number | null; achievedAt: string | null };
type CompressionSettings = { enabled: boolean; maxOriginalBytes: number; maxBatchFiles: number; maxProcessingSeconds: number; maxPdfPages: number; maxImagePixels: number; minImageQuality: number; maxIterations: number; allowPdf: boolean; allowImages: boolean; allowBatch: boolean; proOnly: boolean; dailyFree: number; dailyPro: number };
const DEFAULT_COMPRESSION_SETTINGS: CompressionSettings = { enabled: true, maxOriginalBytes: 100 * 1024 * 1024, maxBatchFiles: 20, maxProcessingSeconds: 120, maxPdfPages: 100, maxImagePixels: 144000000, minImageQuality: 35, maxIterations: 8, allowPdf: true, allowImages: true, allowBatch: true, proOnly: false, dailyFree: 10, dailyPro: 100 };
const DEFAULT_PK_ACTIVITY_START = "2026-09-26T09:00";
const DEFAULT_PK_ACTIVITY_END = "2026-10-03T23:59";
type ServiceControl = { enabled: boolean; category: "maintenance" | "repair" | "major_release"; title: string; description: string; badgeText: string; estimatedRecoveryAt: string | null; message: string; startedAt: string | null; updatedByName: string | null; updatedAt: string | null };
type PkAdminConfig = { enabled: boolean; quickMatchEnabled: boolean; friendMatchEnabled: boolean; customRoomEnabled: boolean; publicArenaEnabled: boolean; botEnabled: boolean; botFillQuickMatch: boolean; botSkill: "easy" | "normal" | "hard"; allowedModes: string[]; allowedBankIds: string[]; maxPlayers: number; minQuestions: number; maxQuestions: number; minTimeSec: number; maxTimeSec: number; defaultRewardNova: number; defaultRewardXp: number; activityId: string | null };
type PkAdminOverview = { config: PkAdminConfig; stats: { online: number; pkOnline: number; waitingRooms: number; liveMatches: number; matching: number }; matches: Array<{ id: string; status: string; subject: string; mode: string; difficulty: string; questionCount: number; createdAt: string; roomName: string | null; playerCount: number; botCount: number }>; anomalies: Array<{ id: string; matchId: string; eventType: string; payload: Record<string, unknown>; createdAt: string }> };
type PkActivity = { id: string; name: string; cover: string; subject: string; scope: string; description: string; startsAt: string; endsAt: string; questionCount: number; difficulty: string; rewardNova: number; rewardXp: number; status: string };
type DatabaseUsage = { provider: string; database: string; databaseBytes: number; publicTablesBytes: number; freeBytes: number; activeConnections: number; publicTableCount: number; collectedAt: string; note: string };
const formatBytes = (bytes: number) => { if (!bytes) return "0 B"; const units = ["B", "KB", "MB", "GB", "TB"]; const index = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1); return `${(bytes / 1024 ** index).toFixed(index ? 2 : 0)} ${units[index]}`; };

const ACTIONS = [
  { key: "gift_nova", label: "調整 Nova（可負數）", needAmount: true },
  { key: "gift_xp", label: "贈送 XP", needAmount: true },
  { key: "grant_pro", label: "授予 Nova Pro", needDays: true },
  { key: "extend_pro", label: "延長 Nova Pro", needDays: true },
  { key: "revoke_pro", label: "回收 Nova Pro" },
  { key: "block", label: "封鎖帳號", needDays: true },
  { key: "unblock", label: "解除封鎖" },
  { key: "reset_quota", label: "重設今日／本月額度" },
  { key: "logout", label: "一鍵登出" },
  { key: "set_unlimited", label: "設定功能無限", needFeature: true },
  { key: "set_role", label: "設定角色", needRole: true },
  { key: "grant_active_title", label: "授予活躍帳號稱號", needTitle: true },
  { key: "send_notification", label: "發送通知／推播", needNotification: true },
  { key: "delete_account", label: "永久刪除帳號與資料" },
];

type SiteAnalytics = { range: { days: number; start: string; end: string }; registration: { enabled: boolean; reason: string; reopeningAt: string | null; notice: string; updatedAt: string | null }; kpis: { visitors: number; sessions: number; pageViews: number; registrations: number; logins: number; dau: number; avgSessionMinutes: number; totalMinutes: number }; popularFeatures: Array<{ feature: string; users: number; uses: number }>; pages: Array<{ route: string; views: number; visitors: number }>; funnel: Record<string, number> };
type PerformanceData = { api: { requests: number; p50: number | null; p95: number | null; p99: number | null; errorRate: number }; ai: { requests: number; averageMs: number | null; p95: number | null; failures: number }; health: { status: "healthy" | "warning" | "critical"; alerts: Array<{ code: string; severity: string; message: string }> }; cache: { hitRate: number | null }; recent: Array<{ route: string; method: string; status: number; durationMs: number; requestId: string; timestamp: string }> };
type ExamPrepAnalytics = { activities: Array<{ id: string; name: string; examName: string; status: string }>; summary: { attempts: number; submittedAttempts: number; participants: number; answerRecords: number; correctAnswers: number; accuracy: number; averageScore: number; completionRate: number }; subjects: Array<{ subject: string; questionCount: number; answered: number; correct: number; accuracy: number }>; questions: Array<{ questionId: string; subject: string; stem: string; answered: number; accuracy: number }> };
type WeeklyWeek = { id: string; weekCode: string; title: string; status: string; counts: { questions: number; results: number } };
type WeeklyStats = { participants: number; completionRate: number; average: number; highest: number; lowest: number; reciteRate: number; results: Array<{ novaId: string; displayName: string; score: number; correct: number; total: number; recite: boolean }>; commonWrong: Array<{ id: string; order: number; stem: string; wrongCount: number }> };
type ZoneOverview = { listening: { byZonePart: Array<{ zone: string; part: string; sets: number | null; questions: number | null }>; error?: string }; vocabulary: { sets: Array<{ id: string; title: string; examLabel: string; published: boolean; enabled: boolean; wordCount: number | null; missing: boolean }>; error?: string }; reading: { byZone: Array<{ zone: string; passages: number | null; questions: number | null }>; error?: string }; voa: { stories: number | null; quizQuestions: number | null; error?: string }; speaking: { settings: { freeDailyGrant: number; proDailyGrant: number; maxTicketsHeld: number; sessionMinutes: number } | null; error?: string } };
type ReferralAnalytics = { codesIssued: number; clicks: number; shares: number; registrations: number; rewarded: number; conversion: { clickToRegister: number; registerToReward: number }; rewards: { nova: number; proDays: number; quotaBonuses: { count: number; totalDaily: number } }; tiers: Array<{ id: string; friends: number; users: number }>; topInviters: Array<{ userId: string; displayName: string; rewardedCount: number; novaEarned: number }> };

export default function AdminOverviewPage() {
  const toast = useToast();
  const [tab, setTab] = useState(() => typeof window !== "undefined" && new URLSearchParams(window.location.search).get("tab") === "online-pk" ? "online-pk" : "overview");
  const [q, setQ] = useState("");
  const [sectionQuery, setSectionQuery] = useState("");
  const filteredSections = useMemo(() => filterAdminSections(NAV_GROUPS, sectionQuery), [sectionQuery]);
  const filteredSectionCount = filteredSections.reduce((sum, group) => sum + group.items.length, 0);
  const totalSectionCount = NAV_GROUPS.reduce((sum, group) => sum + group.items.length, 0);
  const [userPage, setUserPage] = useState(1);
  const overview = useApi<{ users: number; pro: number; novaCirculating: number; aiCallsThisMonth: number; totalMinutes: number; weeks: number; newUsers: Array<{ day: string; c: number }> }>("/admin/overview");
  const databaseUsage = useApi<DatabaseUsage>("/admin/database-usage");
  const users = useApi<{ users: AdminUser[]; total: number; page: number; pageSize: number }>(`/admin/users?q=${encodeURIComponent(q)}&page=${userPage}&pageSize=25`, [q, userPage]);
  const logs = useApi<{ logs: Array<{ id: string; action: string; targetType: string; targetId: string; reason: string; createdAt: string; actor: string | null }> }>("/admin/logs?kind=admin");
  const features = useApi<{ features: Array<{ id: string; feature: string; label: string }> }>("/admin/features");
  const challengeAdmin = useApi<{ challenges: Array<{ id: string; title: string; kind: string; status: string; expiresAt: string; createdAt: string; creatorName: string; participants: number }> }>("/admin/challenges");
  const settings = useApi<{ settings: Array<{ key: string; value: Record<string, unknown> }> }>("/admin/settings");
  const serviceControl = useApi<ServiceControl>("/admin/service-control");
  const pkOverview = useApi<PkAdminOverview>("/admin/pk/overview");
  const pkActivities = useApi<{ activities: PkActivity[] }>("/admin/pk/activities");
  const pkQuestionBanks = useApi<{ banks: Array<{ bank: { id: string; name: string; subject: string; bankKind: string; status: string }; questionCount: number }> }>("/admin/question-banks");
  const siteAnalytics = useApi<SiteAnalytics>("/admin/analytics?days=30");
  const perf = useApi<PerformanceData>("/admin/performance");
  const examPrep = useApi<ExamPrepAnalytics>("/admin/exam-prep/analytics");
  const weeklyList = useApi<{ weeks: WeeklyWeek[]; currentWeekCode: string }>("/admin/weekly");
  const currentWeek = weeklyList.data?.weeks.find((w) => w.weekCode === weeklyList.data?.currentWeekCode) ?? null;
  const weeklyStats = useApi<WeeklyStats>(currentWeek ? `/admin/weekly/${currentWeek.id}/stats` : null, [currentWeek?.id]);
  const zoneOverview = useApi<ZoneOverview>("/admin/ielts-toeic/overview");
  const referrals = useApi<ReferralAnalytics>("/admin/referrals/analytics");
  const giftWinners = useApi<{ winners: Array<{ id: string }> }>("/admin/giftbox/winners");
  const zoneListeningSets = zoneOverview.data?.listening.byZonePart.reduce((sum, r) => sum + (r.sets ?? 0), 0) ?? 0;
  const zoneListeningQuestions = zoneOverview.data?.listening.byZonePart.reduce((sum, r) => sum + (r.questions ?? 0), 0) ?? 0;
  const zoneReadingPassages = zoneOverview.data?.reading.byZone.reduce((sum, r) => sum + (r.passages ?? 0), 0) ?? 0;
  const zoneReadingQuestions = zoneOverview.data?.reading.byZone.reduce((sum, r) => sum + (r.questions ?? 0), 0) ?? 0;
  const slowestRecent = useMemo(() => (perf.data?.recent ?? []).slice().sort((a, b) => b.durationMs - a.durationMs).slice(0, 3), [perf.data]);

  const [selected, setSelected] = useState<string[]>([]);
  const [actionOpen, setActionOpen] = useState(false);
  const [form, setForm] = useState({ action: "gift_nova", reason: "", amount: 100, days: 30, feature: "", role: "student", title: "🎁 StudyNova 最新通知", message: "Novi 有一則新消息想告訴你！", link: "/dashboard" });
  const [detail, setDetail] = useState<Record<string, unknown> | null>(null);
  const [nameDraft, setNameDraft] = useState("");
  const [renameReason, setRenameReason] = useState("");
  const [goalForm, setGoalForm] = useState({ subject: "數學", targetScore: 85, baselineScore: "", reason: "" });
  const [compressionForm, setCompressionForm] = useState<CompressionSettings>(DEFAULT_COMPRESSION_SETTINGS);
  const [pkConfigForm, setPkConfigForm] = useState<PkAdminConfig | null>(null);
  const [pkActivityForm, setPkActivityForm] = useState({ name: "", cover: "⚔️", subject: "英文", scope: "", description: "", startsAt: DEFAULT_PK_ACTIVITY_START, endsAt: DEFAULT_PK_ACTIVITY_END, questionCount: 10, difficulty: "normal", rewardNova: 50, rewardXp: 100, status: "draft" });

  const currentAction = ACTIONS.find((a) => a.key === form.action);
  useEffect(() => {
    const timer = window.setTimeout(() => { setUserPage(1); setSelected([]); }, 0);
    return () => window.clearTimeout(timer);
  }, [q]);
  useEffect(() => {
    const saved = settings.data?.settings.find((setting) => setting.key === "compression_settings")?.value;
    if (saved) {
      const timer = window.setTimeout(() => setCompressionForm({ ...DEFAULT_COMPRESSION_SETTINGS, ...saved } as CompressionSettings), 0);
      return () => window.clearTimeout(timer);
    }
    return undefined;
  }, [settings.data]);
  useEffect(() => {
    if (!pkOverview.data?.config) return undefined;
    const timer = window.setTimeout(() => setPkConfigForm(pkOverview.data?.config ?? null), 0);
    return () => window.clearTimeout(timer);
  }, [pkOverview.data?.config]);

  async function runBulk() {
    if (!selected.length) return toast.push("error", "請先選擇使用者");
    if (!form.reason.trim()) return toast.push("error", "請填寫操作原因（會寫入 Audit Log）");
    if (form.action === "delete_account" && !window.confirm(`確定永久刪除已選取的 ${selected.length} 個帳號及其資料？此操作不可復原。`)) return;
    try {
      const res = await apiPost<{ results: Array<{ userId: string; ok: boolean; detail: string }> }>("/admin/users/bulk", {
        userIds: selected,
        action: form.action,
        reason: form.reason,
        amount: form.amount,
        days: form.days,
        feature: form.feature || undefined,
        role: form.role,
        title: form.title,
        message: form.message,
        link: form.link,
      });
      const ok = res.results.filter((r) => r.ok).length;
      toast.push(ok === res.results.length ? "success" : "info", `完成 ${ok}/${res.results.length} 筆操作`);
      setActionOpen(false);
      setSelected([]);
      await Promise.all([users.reload(), logs.reload(), overview.reload()]);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function restoreService() {
    if (!window.confirm("確定要立即恢復網站嗎？所有一般使用者將可重新進入網站。")) return;
    try {
      await apiPatch("/admin/service-control", { enabled: true, category: serviceControl.data?.category ?? "maintenance", title: serviceControl.data?.title ?? "系統施工中", description: serviceControl.data?.description ?? "", badgeText: serviceControl.data?.badgeText ?? "", estimatedRecoveryAt: null, message: serviceControl.data?.message ?? "" });
      await serviceControl.reload();
      toast.push("success", "網站已立即恢復");
    } catch (err) { toast.push("error", errorMessage(err)); }
  }

  async function savePkConfig() {
    if (!pkConfigForm) return;
    try {
      await apiPut("/admin/pk/config", { value: pkConfigForm });
      await pkOverview.reload();
      toast.push("success", "線上 PK 設定已更新");
    } catch (err) { toast.push("error", errorMessage(err)); }
  }

  async function controlPkMatch(matchId: string, action: "pause" | "resume" | "end" | "cancel" | "close_join" | "remove_player" | "lock_room") {
    const reason = window.prompt("請輸入操作原因（會寫入 PK Audit Log）", action === "end" ? "管理員手動結算" : "管理員調整賽場狀態");
    if (!reason?.trim()) return;
    try {
      await apiPost(`/admin/pk/matches/${matchId}/control`, { action, reason });
      await pkOverview.reload();
      toast.push("success", `PK 已執行：${action}`);
    } catch (err) { toast.push("error", errorMessage(err)); }
  }

  async function createPkActivity() {
    if (!pkActivityForm.name.trim()) return toast.push("error", "請輸入活動名稱");
    try {
      const startsAt = parseTaipeiDateTimeInput(pkActivityForm.startsAt);
      const endsAt = parseTaipeiDateTimeInput(pkActivityForm.endsAt);
      if (!startsAt || !endsAt || Date.parse(startsAt) >= Date.parse(endsAt)) { toast.push("error", "請輸入有效的台灣時間，且結束時間必須晚於開始時間"); return; }
      await apiPost("/admin/pk/activities", { ...pkActivityForm, startsAt, endsAt, eligibility: {} });
      await pkActivities.reload();
      setPkActivityForm((current) => ({ ...current, name: "", description: "" }));
      toast.push("success", "PK 活動已建立");
    } catch (err) { toast.push("error", errorMessage(err)); }
  }

  return (
    <div className="space-y-4">
      <Tabs
        tabs={[
          { key: "overview", label: "功能總覽", icon: <SymbolIcon name="home" size={15} /> },
          { key: "users", label: "使用者管理", icon: <SymbolIcon name="profile" size={15} /> },
          { key: "logs", label: "操作紀錄", icon: <SymbolIcon name="history" size={15} /> },
          { key: "competition", label: "競賽中心（挑戰／PK）", icon: <SymbolIcon name="badge" size={15} /> },
          { key: "challenges", label: "挑戰管理", icon: <SymbolIcon name="challenge" size={15} /> },
          { key: "online-pk", label: "線上 PK", icon: <SymbolIcon name="duel" size={15} /> },
          { key: "compression", label: "檔案壓縮", icon: <SymbolIcon name="archive" size={15} /> },
        ]}
        active={tab}
        onChange={setTab}
      />

      {tab === "overview" && (
        <>
          {/* ── 1 · 數據：只用真實資料；沒有統計就誠實顯示空狀態 ── */}
          <section aria-label="數據總覽" className="space-y-4">
            <div className="flex items-start gap-3">
              <span className="grid size-9 shrink-0 place-items-center rounded-full border-2 border-[#1e293b] bg-[#FFC53D] text-base font-black text-[#92400e] shadow-[0_3px_0_#1e293b]">★</span>
              <div>
                <h2 className="text-lg font-black">數據</h2>
                <p className="mt-0.5 text-xs leading-5 text-muted">學生作答、使用量與成長，全部來自真實資料庫與事件統計；沒有數據的項目會直接說明，不補假數字。</p>
              </div>
            </div>
            {overview.loading && <Card><Skeleton lines={4} /></Card>}
            {overview.error && <ErrorState message={overview.error} onRetry={overview.reload} />}
            {overview.data && (
              <div className="grid grid-cols-2 gap-3 lg:grid-cols-6">
                <Stat label="總使用者" value={overview.data.users} tone="cyan" />
                <Stat label="Nova Pro" value={overview.data.pro} tone="gold" />
                <Stat label="流通 Nova" value={overview.data.novaCirculating} />
                <Stat label="本月 AI 呼叫" value={overview.data.aiCallsThisMonth} tone="violet" />
                <Stat label="總學習分鐘" value={overview.data.totalMinutes} />
                <Stat label="週次數" value={overview.data.weeks} />
              </div>
            )}
            <div className="grid gap-4 lg:grid-cols-2">
              <Card title="網站使用（最近 30 天）" subtitle="訪客、登入與最常用功能，來自 /admin/analytics。" action={<Link href="/admin/analytics" className="text-xs font-bold text-[#0B7A6B] underline">完整分析 →</Link>}>
                {siteAnalytics.loading && <Skeleton lines={3} />}
                {siteAnalytics.error && <ErrorState message={siteAnalytics.error} onRetry={siteAnalytics.reload} />}
                {siteAnalytics.data && (
                  <>
                    <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                      <Stat label="DAU" value={siteAnalytics.data.kpis.dau} tone="cyan" />
                      <Stat label="訪客" value={siteAnalytics.data.kpis.visitors} />
                      <Stat label="登入" value={siteAnalytics.data.kpis.logins} tone="violet" />
                      <Stat label="新註冊" value={siteAnalytics.data.kpis.registrations} tone="gold" />
                    </div>
                    <p className="mt-3 text-xs font-bold text-slate-500">最常用功能</p>
                    {siteAnalytics.data.popularFeatures.length ? (
                      <div className="mt-1 space-y-1">
                        {siteAnalytics.data.popularFeatures.slice(0, 5).map((f) => (
                          <div key={f.feature} className="flex items-center justify-between gap-2 text-xs"><span className="min-w-0 truncate font-semibold">{f.feature}</span><span className="shrink-0 text-muted">{f.uses} 次・{f.users} 人</span></div>
                        ))}
                      </div>
                    ) : (
                      <p className="mt-1 text-xs text-muted">最近 30 天尚無功能使用紀錄。</p>
                    )}
                  </>
                )}
              </Card>
              <Card title="段考衝刺作答" subtitle="全部活動的答對率、最弱科目與最難題目，來自 /admin/exam-prep/analytics。" action={<Link href="/admin/exam-prep/analytics" className="text-xs font-bold text-[#0B7A6B] underline">完整分析 →</Link>}>
                {examPrep.loading && <Skeleton lines={3} />}
                {examPrep.error && <ErrorState message={examPrep.error} onRetry={examPrep.reload} />}
                {examPrep.data && (
                  <>
                    <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                      <Stat label="參與人數" value={examPrep.data.summary.participants} tone="cyan" />
                      <Stat label="作答次數" value={examPrep.data.summary.attempts} />
                      <Stat label="整體答對率" value={`${examPrep.data.summary.accuracy.toFixed(1)}%`} tone="gold" />
                      <Stat label="平均成績" value={`${examPrep.data.summary.averageScore} 分`} tone="violet" />
                    </div>
                    {examPrep.data.summary.attempts === 0 ? (
                      <p className="mt-3 text-xs text-muted">目前沒有已交卷的段考衝刺作答；學生開始作答後這裡會出現答對率與最難題目。</p>
                    ) : (
                      <>
                        <p className="mt-3 text-xs font-bold text-slate-500">最需要加強的科目</p>
                        <div className="mt-1 space-y-1">
                          {examPrep.data.subjects.slice().sort((a, b) => a.accuracy - b.accuracy).slice(0, 3).map((s) => (
                            <div key={s.subject} className="flex items-center justify-between gap-2 text-xs"><span className="font-semibold">{s.subject}</span><span className="text-muted">答對率 {s.accuracy.toFixed(1)}%・答對 {s.correct}/{s.answered} 題</span></div>
                          ))}
                        </div>
                        <p className="mt-3 text-xs font-bold text-slate-500">最難題目（答對率最低）</p>
                        <div className="mt-1 space-y-1">
                          {examPrep.data.questions.slice(0, 5).map((q) => (
                            <div key={q.questionId} className="flex items-center justify-between gap-2 text-xs"><span className="min-w-0 flex-1 truncate">{q.stem}</span><span className="shrink-0 text-muted">{q.accuracy.toFixed(1)}%・{q.answered} 次</span></div>
                          ))}
                        </div>
                      </>
                    )}
                  </>
                )}
              </Card>
              <Card title={`英文隨堂考${currentWeek ? `（${currentWeek.title || currentWeek.weekCode}）` : ""}`} subtitle="本週參與、完成率與最常錯的題目，來自 /admin/weekly。" action={<Link href="/admin/weekly" className="text-xs font-bold text-[#0B7A6B] underline">隨堂考管理 →</Link>}>
                {weeklyList.loading && <Skeleton lines={3} />}
                {weeklyList.error && <ErrorState message={weeklyList.error} onRetry={weeklyList.reload} />}
                {!weeklyList.loading && !weeklyList.error && !currentWeek && <EmptyState icon={<SymbolIcon name="weekly" size={28} />} title="目前沒有進行中的隨堂考週次" hint="建立週次並開放後，這裡會顯示參與與錯題統計。" />}
                {currentWeek && (
                  <>
                    {weeklyStats.loading && <Skeleton lines={3} />}
                    {weeklyStats.error && <ErrorState message={weeklyStats.error} onRetry={weeklyStats.reload} />}
                    {weeklyStats.data && (
                      <>
                        <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                          <Stat label="參與人數" value={weeklyStats.data.participants} tone="cyan" />
                          <Stat label="完成率" value={`${weeklyStats.data.completionRate}%`} tone="gold" />
                          <Stat label="平均分" value={weeklyStats.data.average} />
                          <Stat label="最高／最低" value={`${weeklyStats.data.highest}／${weeklyStats.data.lowest}`} tone="violet" />
                        </div>
                        <p className="mt-3 text-xs font-bold text-slate-500">最常錯的題目</p>
                        {weeklyStats.data.commonWrong.length ? (
                          <div className="mt-1 space-y-1">
                            {weeklyStats.data.commonWrong.slice(0, 5).map((c) => (
                              <div key={c.id} className="flex items-center justify-between gap-2 text-xs"><span className="min-w-0 flex-1 truncate">第 {c.order} 題・{c.stem}</span><span className="shrink-0 text-muted">{c.wrongCount} 人答錯</span></div>
                            ))}
                          </div>
                        ) : (
                          <p className="mt-1 text-xs text-muted">本週尚無錯題統計（可能還沒有人交卷）。</p>
                        )}
                      </>
                    )}
                  </>
                )}
              </Card>
              <Card title="IELTS／TOEIC 專區內容" subtitle="題組、題目、單字、閱讀與 VOA 的即時數量，來自 /admin/ielts-toeic/overview。" action={<Link href="/admin/ielts-toeic" className="text-xs font-bold text-[#0B7A6B] underline">專區總覽 →</Link>}>
                {zoneOverview.loading && <Skeleton lines={3} />}
                {zoneOverview.error && <ErrorState message={zoneOverview.error} onRetry={zoneOverview.reload} />}
                {zoneOverview.data && (
                  <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                    <Stat label="聽力題組" value={zoneListeningSets} tone="cyan" />
                    <Stat label="聽力題目" value={zoneListeningQuestions} />
                    <Stat label="單字集" value={zoneOverview.data.vocabulary.sets.length} tone="violet" />
                    <Stat label="VOA 故事" value={zoneOverview.data.voa.stories ?? "—"} tone="gold" />
                  </div>
                )}
                {zoneOverview.data && <p className="mt-3 text-xs text-muted">閱讀文章 {zoneReadingPassages} 篇・閱讀題目 {zoneReadingQuestions} 題・VOA 測驗題 {zoneOverview.data.voa.quizQuestions ?? "—"} 題。</p>}
              </Card>
              <Card title="分享與邀請" subtitle="邀請連結、轉換率與獎勵，來自 /admin/referrals/analytics。" action={<Link href="/admin/referrals" className="text-xs font-bold text-[#0B7A6B] underline">邀請分析 →</Link>}>
                {referrals.loading && <Skeleton lines={3} />}
                {referrals.error && <ErrorState message={referrals.error} onRetry={referrals.reload} />}
                {referrals.data && (
                  <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                    <Stat label="點擊" value={referrals.data.clicks} tone="cyan" />
                    <Stat label="註冊" value={referrals.data.registrations} />
                    <Stat label="已獎勵" value={referrals.data.rewarded} tone="gold" />
                    <Stat label="獎勵 Nova" value={referrals.data.rewards.nova} tone="violet" />
                  </div>
                )}
                {referrals.data && <p className="mt-3 text-xs text-muted">點擊→註冊轉換率 {referrals.data.conversion.clickToRegister}%・註冊→獎勵 {referrals.data.conversion.registerToReward}%・已發 Pro 天數 {referrals.data.rewards.proDays} 天。</p>}
              </Card>
              <Card title="系統效能" subtitle="近 7 日 API 延遲、錯誤率與最慢請求，來自 /admin/performance。" action={<Link href="/admin/performance" className="text-xs font-bold text-[#0B7A6B] underline">效能詳情 →</Link>}>
                {perf.loading && <Skeleton lines={3} />}
                {perf.error && <ErrorState message={perf.error} onRetry={perf.reload} />}
                {perf.data && (
                  <>
                    <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                      <Stat label="服務狀態" value={perf.data.health.status === "healthy" ? "正常" : perf.data.health.status === "warning" ? "注意" : "嚴重"} tone="cyan" />
                      <Stat label="API P95" value={perf.data.api.p95 === null ? "尚無資料" : `${Math.round(perf.data.api.p95)} ms`} tone="cyan" />
                      <Stat label="錯誤率" value={`${(perf.data.api.errorRate * 100).toFixed(2)}%`} tone="gold" />
                      <Stat label="AI 失敗" value={perf.data.ai.failures} tone="violet" />
                    </div>
                    {perf.data.health.alerts.length > 0 && <p className="mt-3 text-xs font-semibold text-[#C92A2E]">{perf.data.health.alerts.length} 個效能告警待處理，請到系統效能頁查看。</p>}
                    <p className="mt-3 text-xs font-bold text-slate-500">最慢的請求（最近紀錄）</p>
                    {slowestRecent.length ? (
                      <div className="mt-1 space-y-1">
                        {slowestRecent.map((r) => (
                          <div key={`${r.requestId}-${r.timestamp}`} className="flex items-center justify-between gap-2 text-xs"><span className="min-w-0 flex-1 truncate font-mono">{r.method} {r.route}</span><span className="shrink-0 text-muted">{r.durationMs} ms・{r.status}</span></div>
                        ))}
                      </div>
                    ) : (
                      <p className="mt-1 text-xs text-muted">尚無 API 請求紀錄。</p>
                    )}
                  </>
                )}
              </Card>
            </div>
            <div className="grid gap-4 lg:grid-cols-2">
              <Card title={<span className="flex items-center gap-2"><SymbolIcon name="archive" size={18} className="text-[#0b6fa4]" />Neon 資料庫使用量（真實資料）</span>} subtitle={databaseUsage.data?.note ?? "讀取 Neon PostgreSQL 目前連線中的資料庫統計。"} action={<Button size="sm" variant="ghost" onClick={() => void databaseUsage.reload()}>重新整理</Button>}>
                {databaseUsage.loading && <Skeleton lines={2} />}
                {databaseUsage.error && <ErrorState message={databaseUsage.error} onRetry={databaseUsage.reload} />}
                {databaseUsage.data && <div className="grid grid-cols-2 gap-2 sm:grid-cols-5"><Stat label="資料庫總大小" value={formatBytes(databaseUsage.data.databaseBytes)} tone="cyan" /><Stat label="公開資料表" value={formatBytes(databaseUsage.data.publicTablesBytes)} /><Stat label="其他／索引" value={formatBytes(databaseUsage.data.freeBytes)} /><Stat label="目前連線" value={databaseUsage.data.activeConnections} tone="violet" /><Stat label="資料表數" value={databaseUsage.data.publicTableCount} /></div>}
              </Card>
              <Card title={<span className="flex items-center gap-2"><SymbolIcon name="grades" size={18} className="text-[#0b6fa4]" />近 14 天新註冊</span>} action={<Link href="/admin/analytics" className="text-xs font-bold text-[#0B7A6B] underline">完整分析 →</Link>}>
                {overview.data?.newUsers.length ? (
                  <BarChart series={overview.data.newUsers.map((d) => ({ label: d.day.slice(5), value: d.c }))} suffix=" 人" />
                ) : (
                  <EmptyState icon={<SymbolIcon name="search" size={28} />} title="近期沒有新註冊" />
                )}
              </Card>
            </div>
            <Card title="禮物盒中獎總數" subtitle="全部活動累計的中獎紀錄筆數；各活動的機率與中獎明細在禮物盒管理頁。" action={<Link href="/admin/giftbox" className="text-xs font-bold text-[#0B7A6B] underline">禮物盒管理 →</Link>}>
              {giftWinners.loading && <Skeleton lines={2} />}
              {giftWinners.error && <ErrorState message={giftWinners.error} onRetry={giftWinners.reload} />}
              {giftWinners.data && <p className="text-sm">累計 <strong className="text-lg font-black tabular-nums">{giftWinners.data.winners.length}</strong> 筆中獎紀錄。</p>}
            </Card>
            <div className="rounded-2xl border border-dashed border-[#cbd5e1] bg-[#F4FAF9] p-4">
              <p className="text-xs font-bold text-slate-500">目前還沒有統計的數據</p>
              <div className="mt-2 flex flex-wrap gap-2 text-xs">
                <Link href="/admin/speaking-tickets" className="rounded-full border border-[var(--line)] bg-white px-3 py-1.5 font-semibold text-[#0B7A6B]">口說票持有／使用統計 → 口說票規則（目前只有規則設定）</Link>
                <Link href="/admin/question-banks" className="rounded-full border border-[var(--line)] bg-white px-3 py-1.5 font-semibold text-[#0B7A6B]">全站逐題正確率（段考衝刺／隨堂考以外）→ 題庫管理</Link>
                <Link href="/admin/ai-usage" className="rounded-full border border-[var(--line)] bg-white px-3 py-1.5 font-semibold text-[#0B7A6B]">AI 用量明細（按使用者）→ AI 用量與活躍 Pro</Link>
              </div>
            </div>
          </section>

          {/* ── 2 · 控制：常用開關與設定，一步直達 ── */}
          <section aria-label="快速控制" className="space-y-4">
            <div className="flex items-start gap-3">
              <span className="grid size-9 shrink-0 place-items-center rounded-full border-2 border-[#1e293b] bg-[#FFC53D] text-base font-black text-[#92400e] shadow-[0_3px_0_#1e293b]">★</span>
              <div>
                <h2 className="text-lg font-black">控制</h2>
                <p className="mt-0.5 text-xs leading-5 text-muted">功能開關、公告、主題、禮物、兌換碼與維護——點卡片直接進到負責的頁面操作，不在總覽頁改設定。</p>
              </div>
            </div>
            <Card title={<span className="flex items-center gap-2"><SymbolIcon name="settings" size={18} className="text-[#0b6fa4]" />網站維護</span>} subtitle="維護模式不會清除任何 session 或 cookie；管理員可從 /admin-access 返回此處恢復網站。" action={<Badge tone={serviceControl.data?.enabled === false ? "gold" : "green"}>{serviceControl.data?.enabled === false ? "維護模式" : "正常運作"}</Badge>}>
              <div className="flex flex-wrap items-center gap-2"><Button size="sm" onClick={() => void restoreService()} disabled={serviceControl.data?.enabled !== false}>立即恢復網站</Button><a href="/admin/features" className="rounded-xl border border-[var(--line)] px-3 py-2 text-xs text-slate-600 hover:bg-[#f1f5f9]">開啟完整維護設定</a><a href="/admin/system" className="rounded-xl border border-[var(--line)] px-3 py-2 text-xs text-slate-600 hover:bg-[#f1f5f9]">系統與維護頁 →</a></div>
              {serviceControl.data?.enabled === false && <p className="mt-3 text-xs text-[#92400e]/80">目前顯示：{serviceControl.data.message || serviceControl.data.description}</p>}
            </Card>
            <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
              {([
                { href: "/admin/features", label: "功能開關與用量限制", desc: "每日額度、Pro 限制與功能開關", icon: "settings" },
                { href: "/admin/system", label: "系統與維護", desc: "維護模式、服務狀態與測試", icon: "wrench" },
                { href: "/admin/themes", label: "節慶主題與排程", desc: "節慶主題、切換模式與排程", icon: "flag" },
                { href: "/admin/announcements", label: "公告管理", desc: "首頁與站內公告", icon: "megaphone" },
                { href: "/admin/giftbox", label: "禮物盒活動", desc: "禮物活動、獎品機率與中獎紀錄", icon: "gift" },
                { href: "/admin/economy", label: "兌換碼與獎勵", desc: "Nova、兌換碼與促銷獎勵", icon: "shop" },
                { href: "/admin/customization", label: "品牌與介面風格", desc: "網站外觀、顏色與版本", icon: "palette" },
                { href: "/admin/analytics", label: "註冊控制", desc: "開放或暫停新會員註冊", icon: "users", badge: siteAnalytics.data ? (siteAnalytics.data.registration.enabled ? "開放註冊中" : "暫停註冊中") : undefined, badgeTone: siteAnalytics.data?.registration.enabled ? "green" : "rose" as const },
                { href: "/admin/releases", label: "版本中心", desc: "發布、排程與更新內容", icon: "tag" },
              ] as Array<{ href: string; label: string; desc: string; icon: SymbolName; badge?: string; badgeTone?: "green" | "rose" }>).map((item) => (
                <Link key={item.href} href={item.href} className="group flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3 transition hover:border-teal-300/40 hover:bg-teal-300/[.06]">
                  <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-teal-300/10 text-[#0b6fa4]"><SymbolIcon name={item.icon} size={20} /></span>
                  <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">{item.label}{item.badge ? <Badge tone={item.badgeTone ?? "muted"}>{item.badge}</Badge> : null}</span><span className="mt-0.5 block truncate text-xs text-muted">{item.desc}</span></span>
                  <span className="text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500">→</span>
                </Link>
              ))}
              <button type="button" onClick={() => setTab("online-pk")} className="group flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3 text-left transition hover:border-teal-300/40 hover:bg-teal-300/[.06]">
                <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-teal-300/10 text-[#0b6fa4]"><SymbolIcon name="duel" size={20} /></span>
                <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">線上 PK 總開關</span><span className="mt-0.5 block truncate text-xs text-muted">PK 開放、賽場控制與活動</span></span>
                <span className="text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500">→</span>
              </button>
              <button type="button" onClick={() => setTab("challenges")} className="group flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3 text-left transition hover:border-teal-300/40 hover:bg-teal-300/[.06]">
                <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-teal-300/10 text-[#0b6fa4]"><SymbolIcon name="challenge" size={20} /></span>
                <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">挑戰管理</span><span className="mt-0.5 block truncate text-xs text-muted">挑戰狀態、參與者與到期時間</span></span>
                <span className="text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500">→</span>
              </button>
              <div className="flex items-center gap-3 rounded-2xl border border-dashed border-[#cbd5e1] bg-[#F4FAF9] p-3 opacity-75" title="目前沒有管理入口">
                <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-[#f1f5f9] text-slate-400"><SymbolIcon name="shield" size={20} /></span>
                <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">強制全部登出 <Badge tone="muted">尚未建立</Badge></span><span className="mt-0.5 block text-xs text-muted">目前沒有管理頁面或按鈕可以一次登出全部帳號。</span></span>
              </div>
            </div>
          </section>

          {/* ── 3 · 會員管理：名單、角色、方案、額度、票券、活動紀錄 ── */}
          <section aria-label="會員管理" className="space-y-4">
            <div className="flex items-start gap-3">
              <span className="grid size-9 shrink-0 place-items-center rounded-full border-2 border-[#1e293b] bg-[#FFC53D] text-base font-black text-[#92400e] shadow-[0_3px_0_#1e293b]">★</span>
              <div>
                <h2 className="text-lg font-black">會員管理</h2>
                <p className="mt-0.5 text-xs leading-5 text-muted">使用者名單、搜尋、角色、方案與活動紀錄都在這裡；額度與票券規則在各自的管理頁，批次操作在使用者管理分頁。</p>
              </div>
            </div>
            {overview.data && (
              <div className="grid grid-cols-3 gap-3">
                <Stat label="總使用者" value={overview.data.users} tone="cyan" />
                <Stat label="Nova Pro" value={overview.data.pro} tone="gold" />
                <Stat label="近 14 天新註冊" value={overview.data.newUsers.reduce((sum, d) => sum + d.c, 0)} tone="violet" />
              </div>
            )}
            <Card
              title={<span className="flex items-center gap-2"><SymbolIcon name="profile" size={18} className="text-[#0b6fa4]" />使用者名單</span>}
              subtitle="搜尋 NOVA ID / Email / 名稱；點「詳細」查看活動紀錄、改名與目標分數。"
              action={<Button size="sm" onClick={() => setTab("users")}>進入完整使用者管理 →</Button>}
            >
              <div className="mb-3 flex flex-wrap items-center gap-2">
                <Input value={q} onChange={(e) => setQ(e.target.value)} placeholder="搜尋 NOVA ID / Email / 名稱" className="max-w-sm flex-1" />
                {q && <Button size="sm" variant="ghost" onClick={() => setQ("")}>清除</Button>}
              </div>
              {users.loading && <Skeleton lines={3} />}
              {users.error && <ErrorState message={users.error} onRetry={users.reload} />}
              {users.data && (
                <div className="overflow-x-auto scroll-thin">
                  <table className="w-full min-w-[640px] text-xs">
                    <thead>
                      <tr className="text-left text-muted"><th className="pb-2">名稱</th><th className="pb-2">NOVA ID</th><th className="pb-2">角色</th><th className="pb-2">狀態</th><th className="pb-2">會員</th><th className="pb-2">最後上線</th><th className="pb-2"></th></tr>
                    </thead>
                    <tbody>
                      {users.data.users.slice(0, 5).map((u) => (
                        <tr key={u.userId} className="border-t border-[var(--line)]">
                          <td className="py-2 font-semibold">{u.displayName}</td>
                          <td className="py-2 font-mono">{u.novaId}</td>
                          <td className="py-2">{u.role === "tester" ? <Badge tone="violet">測試員</Badge> : u.role}</td>
                          <td className="py-2"><Badge tone={u.status === "active" ? "green" : "rose"}>{u.status}</Badge></td>
                          <td className="py-2">{u.tier === "pro" ? <Badge tone="gold">Pro</Badge> : "free"}</td>
                          <td className="py-2 text-muted">{u.lastSeenAt ? formatTaipeiDateTime(u.lastSeenAt) : "—"}</td>
                          <td className="py-2 text-right">
                            <button
                              className="underline"
                              onClick={async () => {
                                const res = await apiGet<Record<string, unknown>>(`/admin/users/${u.userId}`);
                                setDetail(res);
                                setNameDraft(String((res.user as { displayName?: string } | undefined)?.displayName ?? ""));
                                setRenameReason("");
                                setGoalForm({ subject: "數學", targetScore: 85, baselineScore: "", reason: "" });
                              }}
                            >
                              詳細
                            </button>
                            <Link href={`/admin/users/${u.userId}`} className="ml-2 underline text-[#0b6fa4]">分析</Link>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                  <p className="mt-2 text-xs text-muted">共 {users.data.total} 位會員，上面只列前 5 位；完整名單、批次操作（角色、Nova、Pro、封鎖、登出）與重置全體使用量在使用者管理分頁。</p>
                </div>
              )}
            </Card>
            <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
              {([
                { href: "/admin/pro-renewals", label: "Pro 續約與資格", desc: "人工授予與續約處理", icon: "crown" },
                { href: "/admin/testers", label: "測試員管理", desc: "測試員名單、權限與統計", icon: "vial" },
                { href: "/admin/speaking-tickets", label: "口說票規則", desc: "口說練習票的贈送規則與持有上限", icon: "speaking" },
                { href: "/admin/features", label: "額度與用量限制", desc: "每日額度、Pro 限制與功能開關", icon: "settings" },
                { href: "/admin/moderation", label: "內容審查與停權", desc: "安全事件與申訴處理", icon: "shield" },
                { href: "/admin/support", label: "回報與表單回覆", desc: "問題回報、附件與回覆通知", icon: "report" },
                { href: "/admin/ai-usage", label: "AI 用量與活躍 Pro", desc: "額度、Nova 與使用趨勢", icon: "gauge" },
                { href: "/admin/referrals", label: "分享與邀請分析", desc: "邀請連結、等級獎勵與轉換率", icon: "social" },
              ] as Array<{ href: string; label: string; desc: string; icon: SymbolName }>).map((item) => (
                <Link key={item.href} href={item.href} className="group flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3 transition hover:border-teal-300/40 hover:bg-teal-300/[.06]">
                  <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-teal-300/10 text-[#0b6fa4]"><SymbolIcon name={item.icon} size={20} /></span>
                  <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">{item.label}</span><span className="mt-0.5 block truncate text-xs text-muted">{item.desc}</span></span>
                  <span className="text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500">→</span>
                </Link>
              ))}
            </div>
          </section>

          {/* ── 全部管理功能：原本的搜尋＋分組目錄，保留在三個重點下方 ── */}
          <section aria-label="全部管理功能" className="space-y-4">
            <div className="flex items-start gap-3">
              <span className="grid size-9 shrink-0 place-items-center rounded-full bg-[#EAF7F5] text-base font-black text-[#0B7A6B]">✓</span>
              <div>
                <h2 className="text-lg font-black">全部管理功能</h2>
                <p className="mt-0.5 text-xs leading-5 text-muted">全站 {totalSectionCount} 個管理入口都在這裡，一個都沒有少。</p>
              </div>
            </div>
            <Card>
              <div className="flex items-center gap-2">
                <SymbolIcon name="search" size={18} className="shrink-0 text-[#0b6fa4]" />
                <Input value={sectionQuery} onChange={(e) => setSectionQuery(e.target.value)} placeholder="找功能：輸入名稱或說明，例如「段考」「公告」「用量」" className="flex-1" />
                {sectionQuery && <Button size="sm" variant="ghost" onClick={() => setSectionQuery("")}>清除</Button>}
              </div>
              <p className="mt-2 text-xs text-muted">
                共 {totalSectionCount} 個管理功能
                {sectionQuery ? `，符合「${sectionQuery.trim()}」的有 ${filteredSectionCount} 個` : "，點卡片直接進入"}。
              </p>
            </Card>
            {filteredSections.map((group) => (
              <section key={group.label} aria-label={group.label} className="mt-1">
                <div className="mb-2 flex flex-wrap items-baseline gap-x-2"><h3 className="text-sm font-bold">{group.label}</h3><span className="text-xs text-muted">{group.description}</span></div>
                <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
                  {group.items.map((item) => (
                    <Link key={item.href} href={item.href} className="group flex items-center gap-3 rounded-2xl border border-[var(--line)] bg-white p-3 transition hover:border-teal-300/40 hover:bg-teal-300/[.06]">
                      <span className="grid size-10 shrink-0 place-items-center rounded-xl bg-teal-300/10 text-[#0b6fa4]"><SymbolIcon name={item.icon} size={20} /></span>
                      <span className="min-w-0 flex-1"><span className="block truncate text-sm font-semibold">{item.label}</span><span className="mt-0.5 block truncate text-xs text-muted">{item.description}</span></span>
                      <span className="text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500">→</span>
                    </Link>
                  ))}
                </div>
              </section>
            ))}
            {sectionQuery.trim() && filteredSections.length === 0 && (
              <EmptyState icon={<SymbolIcon name="search" size={28} />} title={`找不到「${sectionQuery.trim()}」`} hint="換個關鍵字試試，例如功能名稱或說明裡的字。" />
            )}
          </section>
        </>
      )}

      {tab === "users" && (
        <>
        <Card title={<span className="flex items-center gap-2"><SymbolIcon name="archive" size={18} className="text-[#0b6fa4]" />使用者分類・Neon 使用量</span>} subtitle="這是同一個 Neon PostgreSQL 的即時資料庫大小與連線統計，不是估算值。" action={<Button size="sm" variant="ghost" onClick={() => void databaseUsage.reload()}>重新整理</Button>}>
          {databaseUsage.data ? <div className="grid grid-cols-2 gap-2 sm:grid-cols-4"><Stat label="資料庫" value={formatBytes(databaseUsage.data.databaseBytes)} tone="cyan" /><Stat label="公開資料表" value={formatBytes(databaseUsage.data.publicTablesBytes)} /><Stat label="目前連線" value={databaseUsage.data.activeConnections} tone="violet" /><Stat label="資料表" value={databaseUsage.data.publicTableCount} /></div> : <p className="text-sm text-muted">{databaseUsage.loading ? "讀取中…" : databaseUsage.error ?? "尚無資料"}</p>}
        </Card>
        <Card
          title={<span className="flex items-center gap-2"><SymbolIcon name="profile" size={18} className="text-[#0b6fa4]" />使用者管理</span>}
          subtitle={`已選取 ${selected.length} 位・所有操作都會記錄 Audit Log`}
          action={
            <div className="flex flex-wrap gap-1.5">
              <Input value={q} onChange={(e) => setQ(e.target.value)} placeholder="搜尋 NOVA ID / Email / 名稱" className="!w-auto !py-1.5 text-xs" />
              <Button size="sm" variant="ghost" onClick={async () => { const reason = window.prompt("請輸入重置全體使用量的原因"); if (!reason) return; try { const result = await apiPost<{ deletedCount: number }>("/admin/usage/reset-all", { reason }); await users.reload(); toast.push("success", `已重置全體使用量，實際清除 ${result.deletedCount} 筆今日／歷史計數`); } catch (err) { toast.push("error", errorMessage(err)); } }}>重置全體使用量</Button>
              <Button size="sm" onClick={() => setActionOpen(true)} disabled={!selected.length}>
                批次操作
              </Button>
            </div>
          }
        >
          {users.loading && <Skeleton lines={5} />}
          {users.error && <ErrorState message={users.error} onRetry={users.reload} />}
          <div className="overflow-x-auto scroll-thin">
            <table className="w-full min-w-[860px] text-xs">
              <thead>
                <tr className="text-left text-muted">
                  <th className="pb-2">
                    <input
                      type="checkbox"
                      checked={Boolean(users.data?.users.length) && selected.length === users.data?.users.length}
                      onChange={(e) => setSelected(e.target.checked ? (users.data?.users ?? []).map((u) => u.userId) : [])}
                      className="accent-[#8b5cf6]"
                    />
                  </th>
                  <th className="pb-2">NOVA ID</th>
                  <th className="pb-2">名稱</th>
                  <th className="pb-2">Email</th>
                  <th className="pb-2">角色／稱號</th>
                  <th className="pb-2">狀態</th>
                  <th className="pb-2">最後上線</th>
                  <th className="pb-2 text-right">Nova</th>
                  <th className="pb-2 text-right">Lv/XP</th>
                  <th className="pb-2">會員</th>
                  <th className="pb-2"></th>
                </tr>
              </thead>
              <tbody>
                {users.data?.users.map((u) => (
                  <tr key={u.userId} className="border-t border-[var(--line)]">
                    <td className="py-2">
                      <input
                        type="checkbox"
                        checked={selected.includes(u.userId)}
                        onChange={(e) => setSelected((s) => (e.target.checked ? [...s, u.userId] : s.filter((x) => x !== u.userId)))}
                        className="accent-[#8b5cf6]"
                      />
                    </td>
                    <td className="py-2 font-mono">{u.novaId}</td>
                    <td className="py-2">{u.displayName}</td>
                    <td className="max-w-[160px] truncate py-2 text-muted">{u.email}</td>
                    <td className="py-2"><div>{u.role === "tester" ? <Badge tone="violet">測試員</Badge> : u.role}</div>{u.activeTitle && <Badge tone="gold">{u.activeTitle}</Badge>}</td>
                    <td className="py-2">
                      <span title={u.status === "blocked" ? `原因：${u.blockedReason || "未填寫"}｜日期：${u.blockedAt ? formatTaipeiDateTime(u.blockedAt) : "—"}` : "帳號正常"}><Badge tone={u.status === "active" ? "green" : "rose"}>{u.status}</Badge></span>
                    </td>
                    <td className="py-2 text-muted">{u.lastSeenAt ? formatTaipeiDateTime(u.lastSeenAt) : "—"}</td>
                    <td className="py-2 text-right tabular-nums">{u.nova ?? 0}</td>
                    <td className="py-2 text-right tabular-nums">
                      {u.level ?? 1}/{u.xp ?? 0}
                    </td>
                    <td className="py-2">{u.tier === "pro" ? <Badge tone="gold">Pro</Badge> : "free"}</td>
                    <td className="py-2 text-right">
                      <button
                        className="underline"
                        onClick={async () => {
                          const res = await apiGet<Record<string, unknown>>(`/admin/users/${u.userId}`);
                          setDetail(res);
                          setNameDraft(String((res.user as { displayName?: string } | undefined)?.displayName ?? ""));
                          setRenameReason("");
                          setGoalForm({ subject: "數學", targetScore: 85, baselineScore: "", reason: "" });
                        }}
                      >
                        詳細
                      </button>
                      <Link href={`/admin/users/${u.userId}`} className="ml-2 underline text-[#0b6fa4]">分析</Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {users.data && <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-[var(--line)] pt-3 text-xs text-muted"><span>共 {users.data.total} 位會員 · 第 {users.data.page} / {Math.max(1, Math.ceil(users.data.total / users.data.pageSize))} 頁</span><div className="flex gap-2"><Button size="sm" variant="ghost" disabled={userPage <= 1} onClick={() => setUserPage((page) => Math.max(1, page - 1))}>上一頁</Button><Button size="sm" variant="ghost" disabled={userPage >= Math.max(1, Math.ceil(users.data.total / users.data.pageSize))} onClick={() => setUserPage((page) => page + 1)}>下一頁</Button></div></div>}
        </Card>
        </>
      )}

      {tab === "logs" && (
        <Card title={<span className="flex items-center gap-2"><SymbolIcon name="history" size={18} className="text-[#0b6fa4]" />操作紀錄</span>}>
          {logs.loading && <Skeleton lines={5} />}
          <div className="max-h-[70vh] space-y-1 overflow-y-auto scroll-thin">
            {logs.data?.logs.map((l) => (
              <div key={l.id} className="glass-soft px-3 py-2 text-xs">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="font-medium">{l.action}</span>
                  <span className="text-muted">{formatTaipeiDateTime(l.createdAt)}</span>
                </div>
                <p className="text-muted">
                  操作者：{l.actor ?? "系統"}｜對象：{l.targetType} {l.targetId.slice(0, 8)}
                  {l.reason ? `｜原因：${l.reason}` : ""}
                </p>
              </div>
            ))}
            {!logs.loading && !logs.data?.logs.length && <EmptyState icon={<SymbolIcon name="history" size={28} />} title="尚無管理紀錄" />}
          </div>
        </Card>
      )}

      {tab === "competition" && (
        <Card title={<span className="flex items-center gap-2"><SymbolIcon name="badge" size={18} className="text-[#0b6fa4]" />競賽中心</span>} subtitle="好友挑戰、挑戰題庫、Online PK、PK 活動、匯入與錯誤追蹤集中管理；與一般學習題庫分開。">
          <div className="grid gap-3 sm:grid-cols-3">
            <Link href="/admin/ops?tab=bank" className="glass-soft rounded-2xl border border-[#1cb0f6]/25 p-4 transition hover:border-[#1cb0f6]/60"><p className="flex items-center gap-2 font-semibold"><SymbolIcon name="question" size={16} className="text-[#0b6fa4]" />挑戰題庫與匯入</p><p className="mt-1 text-xs text-muted">建立 challenge 類題庫、匯入題目、查看 100 題分頁與實際總數。</p></Link>
            <button type="button" onClick={() => setTab("challenges")} className="glass-soft rounded-2xl border border-[#B45309]/25 p-4 text-left transition hover:border-[#B45309]/60"><p className="flex items-center gap-2 font-semibold"><SymbolIcon name="challenge" size={16} className="text-[#92400e]" />好友挑戰</p><p className="mt-1 text-xs text-muted">管理挑戰狀態、參與者、到期時間與異常操作。</p></button>
            <button type="button" onClick={() => setTab("online-pk")} className="glass-soft rounded-2xl border border-[#8b5cf6]/25 p-4 text-left transition hover:border-[#8b5cf6]/60"><p className="flex items-center gap-2 font-semibold"><SymbolIcon name="duel" size={16} className="text-[#6d28d9]" />Online PK</p><p className="mt-1 text-xs text-muted">PK 開放題庫、賽場控制、活動、規則與異常事件。</p></button>
          </div>
          <div className="mt-4 rounded-xl border border-amber-300/25 bg-amber-300/5 p-3 text-xs text-muted">挑戰相關錯誤會帶有 <span className="font-mono text-[#92400e]">SN-CHAL-xxxx</span> 或 <span className="font-mono text-[#92400e]">SN-PK-xxxx</span> 代碼，可直接複製回報。</div>
        </Card>
      )}

      {tab === "challenges" && (
        <Card title={<span className="flex items-center gap-2"><SymbolIcon name="challenge" size={18} className="text-[#0b6fa4]" />挑戰管理</span>} subtitle="查看目前挑戰、暫停或關閉；關閉只停止作答，參與紀錄會保留。">
          {challengeAdmin.loading && <Skeleton lines={5} />}
          {challengeAdmin.error && <ErrorState message={challengeAdmin.error} onRetry={challengeAdmin.reload} />}
          <div className="space-y-2">
            {challengeAdmin.data?.challenges.map((c) => (
              <div key={c.id} className="glass-soft flex flex-wrap items-center justify-between gap-3 p-3 text-xs">
                <div><p className="font-medium">{c.title}</p><p className="text-muted">{c.kind}・發起人 {c.creatorName}・{c.participants} 人・截止 {formatTaipeiDateTime(c.expiresAt)}</p></div>
                <div className="flex gap-1.5"><Badge tone={c.status === "open" ? "green" : "muted"}>{c.status}</Badge><Button size="sm" variant="ghost" onClick={async () => { await apiPatch(`/admin/challenges/${c.id}`, { status: "paused" }); await challengeAdmin.reload(); }}>暫停</Button><Button size="sm" variant="ghost" onClick={async () => { if (!confirm("關閉這個挑戰？參與紀錄會保留。")) return; await fetch(`/api/v1/admin/challenges/${c.id}`, { method: "DELETE", credentials: "same-origin" }); await challengeAdmin.reload(); }}>關閉</Button></div>
              </div>
            ))}
            {!challengeAdmin.loading && !challengeAdmin.data?.challenges.length && <EmptyState icon={<SymbolIcon name="challenge" size={28} />} title="目前沒有挑戰" />}
          </div>
        </Card>
      )}

      {tab === "online-pk" && (
        <div className="space-y-4">
          {pkOverview.loading && !pkOverview.data && <Card><Skeleton lines={5} /></Card>}
          {pkOverview.error && <ErrorState message={pkOverview.error} onRetry={pkOverview.reload} />}
          {pkOverview.data && <>
            <div className="grid grid-cols-2 gap-3 lg:grid-cols-5">
              <Stat label="全站在線" value={pkOverview.data.stats.online} tone="cyan" />
              <Stat label="PK 中" value={pkOverview.data.stats.pkOnline} tone="gold" />
              <Stat label="配對中" value={pkOverview.data.stats.matching} tone="violet" />
              <Stat label="等候房" value={pkOverview.data.stats.waitingRooms} />
              <Stat label="進行中" value={pkOverview.data.stats.liveMatches} tone="cyan" />
            </div>
            <Card title={<span className="flex items-center gap-2"><SymbolIcon name="duel" size={18} className="text-[#0b6fa4]" />PK 總開關與規則</span>} subtitle="設定由伺服器作為唯一來源；所有變更會寫入一般 Admin Log 與 PK Audit Log。" action={<Badge tone={pkOverview.data.config.enabled ? "green" : "rose"}>{pkOverview.data.config.enabled ? "啟用" : "已暫停"}</Badge>}>
              {pkConfigForm && <div className="space-y-4">
                <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-5">{([["enabled", "啟用線上 PK"], ["quickMatchEnabled", "快速配對"], ["friendMatchEnabled", "好友 PK"], ["customRoomEnabled", "自訂房間"], ["publicArenaEnabled", "公開競技場"]] as Array<[keyof PkAdminConfig, string]>).map(([key, label]) => <label key={key} className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><span>{label}</span><input type="checkbox" checked={Boolean(pkConfigForm[key])} onChange={(event) => setPkConfigForm({ ...pkConfigForm, [key]: event.target.checked })} className="accent-[#1cb0f6]" /></label>)}</div>
                <div className="rounded-xl border border-[#B45309]/25 bg-[#B45309]/5 p-3"><div className="mb-2"><p className="flex items-center gap-2 text-sm font-semibold"><SymbolIcon name="nova" size={16} className="text-[#B45309]" />Nova Bot 對戰控制</p><p className="text-xs leading-5 text-muted">只影響快速配對；自訂房間與好友房間仍必須有至少 2 位真人才能開始。Bot 不會取得 Nova、XP 或錯題獎勵。</p></div><div className="grid gap-2 sm:grid-cols-3"><label className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><span>啟用機器人</span><input type="checkbox" checked={pkConfigForm.botEnabled} onChange={(event) => setPkConfigForm({ ...pkConfigForm, botEnabled: event.target.checked })} className="accent-[#B45309]" /></label><label className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><span>真人不足自動補位</span><input type="checkbox" checked={pkConfigForm.botFillQuickMatch} onChange={(event) => setPkConfigForm({ ...pkConfigForm, botFillQuickMatch: event.target.checked })} className="accent-[#B45309]" /></label><Field label="Bot 強度"><Select value={pkConfigForm.botSkill} onChange={(event) => setPkConfigForm({ ...pkConfigForm, botSkill: event.target.value as PkAdminConfig["botSkill"] })}><option value="easy">簡單（約 42% 答對）</option><option value="normal">標準（約 60% 答對）</option><option value="hard">困難（約 78% 答對）</option></Select></Field></div></div>
                <div className="rounded-xl border border-[#8b5cf6]/25 bg-[#8b5cf6]/5 p-3"><div className="mb-2 flex flex-wrap items-center justify-between gap-2"><div><p className="text-sm font-semibold">開放給使用者的 PK 題庫</p><p className="text-xs text-muted">使用者端只會顯示勾選且至少有 5 題的非封存題庫；未限制時代表全部開放。</p></div><div className="flex gap-2"><Button size="sm" variant="ghost" onClick={() => setPkConfigForm({ ...pkConfigForm, allowedBankIds: pkQuestionBanks.data?.banks.map(({ bank }) => bank.id) ?? [] })}>全選</Button><Button size="sm" variant="ghost" onClick={() => setPkConfigForm({ ...pkConfigForm, allowedBankIds: [] })}>全部開放</Button></div></div><div className="grid gap-2 sm:grid-cols-2">{pkQuestionBanks.data?.banks.map(({ bank, questionCount }) => { const allIds = pkQuestionBanks.data?.banks.map(({ bank: item }) => item.id) ?? []; const selected = pkConfigForm.allowedBankIds.length === 0 || pkConfigForm.allowedBankIds.includes(bank.id); return <label key={bank.id} className={`flex items-center gap-2 rounded-lg border px-3 py-2 text-xs ${selected ? "border-[#1cb0f6]/50 bg-[#1cb0f6]/10" : "border-[var(--line)]"}`}><input type="checkbox" checked={selected} onChange={(event) => { const next = event.target.checked ? [...new Set([...allIds.filter((id) => pkConfigForm.allowedBankIds.includes(id)), bank.id])] : allIds.filter((id) => id !== bank.id && (pkConfigForm.allowedBankIds.length === 0 || pkConfigForm.allowedBankIds.includes(id))); setPkConfigForm({ ...pkConfigForm, allowedBankIds: next }); }} className="accent-[#1cb0f6]" /><span className="min-w-0 flex-1 truncate">{bank.name}・{bank.subject}・{bank.bankKind === "challenge" ? "挑戰／PK" : "一般"}</span><span className="shrink-0 text-muted">{questionCount} 題</span></label>; })}</div>{!pkQuestionBanks.data?.banks.length && <p className="text-xs text-muted">目前沒有可設定的專屬題庫，請先建立並匯入題目。</p>}</div>
                <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-6"><Field label="最大人數"><Input type="number" min={2} max={12} value={pkConfigForm.maxPlayers} onChange={(event) => setPkConfigForm({ ...pkConfigForm, maxPlayers: Number(event.target.value) })} /></Field><Field label="最少題數"><Input type="number" min={5} max={50} value={pkConfigForm.minQuestions} onChange={(event) => setPkConfigForm({ ...pkConfigForm, minQuestions: Number(event.target.value) })} /></Field><Field label="最多題數"><Input type="number" min={5} max={50} value={pkConfigForm.maxQuestions} onChange={(event) => setPkConfigForm({ ...pkConfigForm, maxQuestions: Number(event.target.value) })} /></Field><Field label="最短秒數"><Input type="number" min={5} max={120} value={pkConfigForm.minTimeSec} onChange={(event) => setPkConfigForm({ ...pkConfigForm, minTimeSec: Number(event.target.value) })} /></Field><Field label="最長秒數"><Input type="number" min={5} max={120} value={pkConfigForm.maxTimeSec} onChange={(event) => setPkConfigForm({ ...pkConfigForm, maxTimeSec: Number(event.target.value) })} /></Field><Field label="冠軍加成 Nova"><Input type="number" min={0} max={1000} value={pkConfigForm.defaultRewardNova} onChange={(event) => setPkConfigForm({ ...pkConfigForm, defaultRewardNova: Number(event.target.value) })} /></Field></div>
                <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3 text-xs text-muted"><span>允許模式：{pkConfigForm.allowedModes.join("、")} · 基本 XP {pkConfigForm.defaultRewardXp}</span><Button onClick={() => void savePkConfig()}>儲存 PK 設定</Button></div>
              </div>}
            </Card>
            <Card title={<span className="flex items-center gap-2"><SymbolIcon name="duel" size={18} className="text-[#0b6fa4]" />進行中的賽場</span>} subtitle="可暫停、恢復、結算、關閉加入或鎖定房間；每項操作都需要原因。">
              <div className="space-y-2">{pkOverview.data.matches.map((item) => <div key={item.id} className="glass-soft flex flex-wrap items-center justify-between gap-3 p-3 text-xs"><div className="min-w-0"><div className="flex flex-wrap items-center gap-2"><Badge tone={item.status === "in_progress" ? "green" : item.status === "completed" ? "gold" : "muted"}>{item.status}</Badge><span className="font-mono text-muted">{item.id.slice(0, 8)}</span><span className="font-semibold">{item.subject}・{item.mode}</span>{item.botCount > 0 && <Badge tone="gold">🤖 Bot 補位</Badge>}</div><p className="mt-1 text-muted">{item.roomName || "快速配對"}・真人 {item.playerCount} 人{item.botCount > 0 ? `・Bot ${item.botCount} 個` : ""}・{item.questionCount} 題・{formatTaipeiDateTime(item.createdAt)}</p></div><div className="flex flex-wrap gap-1.5">{item.status === "in_progress" && <Button size="sm" variant="ghost" onClick={() => void controlPkMatch(item.id, "pause")}>暫停</Button>}{item.status === "paused" && <Button size="sm" variant="ghost" onClick={() => void controlPkMatch(item.id, "resume")}>恢復</Button>}{["in_progress", "paused", "countdown"].includes(item.status) && <Button size="sm" onClick={() => void controlPkMatch(item.id, "end")}>結算</Button>}{["waiting", "matching"].includes(item.status) && <Button size="sm" variant="ghost" onClick={() => void controlPkMatch(item.id, "close_join")}>關閉加入</Button>}{!["completed", "cancelled"].includes(item.status) && <Button size="sm" variant="ghost" onClick={() => void controlPkMatch(item.id, "cancel")}>取消</Button>}</div></div>)}{!pkOverview.data.matches.length && <EmptyState icon={<SymbolIcon name="duel" size={28} />} title="目前沒有 PK 賽場" hint="真人玩家建立房間或進入配對後會顯示在這裡。" />}</div>
            </Card>
            <Card title={<span className="flex items-center gap-2"><SymbolIcon name="alert" size={18} className="text-[#C92A2E]" />異常事件</span>} subtitle="顯示伺服器觀察到的極短作答等異常訊號，不自動判定作弊。">
              <div className="max-h-56 space-y-2 overflow-y-auto scroll-thin">{pkOverview.data.anomalies.map((event) => <div key={event.id} className="glass-soft px-3 py-2 text-xs"><div className="flex justify-between gap-2"><span className="font-semibold">{event.eventType}</span><span className="text-muted">{formatTaipeiDateTime(event.createdAt)}</span></div><p className="mt-1 text-muted">Match {event.matchId.slice(0, 8)} · {JSON.stringify(event.payload)}</p></div>)}{!pkOverview.data.anomalies.length && <EmptyState icon={<SymbolIcon name="check" size={28} />} title="目前沒有異常事件" />}</div>
            </Card>
          </>}
          <Card title={<span className="flex items-center gap-2"><SymbolIcon name="spark" size={18} className="text-[#0b6fa4]" />PK 活動管理</span>} subtitle="建立活動時只儲存規則與時段；題目仍由每場 PK 的伺服器題庫選擇。">
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4"><Field label="活動名稱"><Input value={pkActivityForm.name} onChange={(event) => setPkActivityForm({ ...pkActivityForm, name: event.target.value })} placeholder="例：週末英文閃電戰" /></Field><Field label="科目"><Input value={pkActivityForm.subject} onChange={(event) => setPkActivityForm({ ...pkActivityForm, subject: event.target.value })} /></Field><Field label="開始（台灣）"><Input type="datetime-local" value={pkActivityForm.startsAt} onChange={(event) => setPkActivityForm({ ...pkActivityForm, startsAt: event.target.value })} /></Field><Field label="結束（台灣）"><Input type="datetime-local" value={pkActivityForm.endsAt} onChange={(event) => setPkActivityForm({ ...pkActivityForm, endsAt: event.target.value })} /></Field></div>
            <div className="mt-3 grid gap-3 sm:grid-cols-2 lg:grid-cols-5"><Field label="範圍"><Input value={pkActivityForm.scope} onChange={(event) => setPkActivityForm({ ...pkActivityForm, scope: event.target.value })} /></Field><Field label="題數"><Input type="number" min={5} max={50} value={pkActivityForm.questionCount} onChange={(event) => setPkActivityForm({ ...pkActivityForm, questionCount: Number(event.target.value) })} /></Field><Field label="難度"><Select value={pkActivityForm.difficulty} onChange={(event) => setPkActivityForm({ ...pkActivityForm, difficulty: event.target.value })}><option value="easy">基礎</option><option value="normal">標準</option><option value="hard">進階</option></Select></Field><Field label="Nova 獎勵"><Input type="number" min={0} max={1000} value={pkActivityForm.rewardNova} onChange={(event) => setPkActivityForm({ ...pkActivityForm, rewardNova: Number(event.target.value) })} /></Field><Field label="狀態"><Select value={pkActivityForm.status} onChange={(event) => setPkActivityForm({ ...pkActivityForm, status: event.target.value })}><option value="draft">草稿</option><option value="published">發布</option><option value="closed">關閉</option></Select></Field></div>
            <div className="mt-3 flex flex-wrap items-end justify-between gap-3"><Field label="活動說明"><Input value={pkActivityForm.description} onChange={(event) => setPkActivityForm({ ...pkActivityForm, description: event.target.value })} placeholder="活動規則與參加說明" /></Field><Button onClick={() => void createPkActivity()}>建立活動</Button></div>
            <div className="mt-4 space-y-2 border-t border-[var(--line)] pt-4">{pkActivities.loading && <Skeleton lines={3} />}{pkActivities.data?.activities.map((activity) => <div key={activity.id} className="glass-soft flex flex-wrap items-center justify-between gap-3 p-3 text-xs"><div><p className="font-semibold">{activity.cover} {activity.name} <Badge tone={activity.status === "published" ? "green" : activity.status === "closed" ? "rose" : "muted"}>{activity.status}</Badge></p><p className="mt-1 text-muted">{activity.subject}・{activity.questionCount} 題・{formatTaipeiDateTime(activity.startsAt)} ～ {formatTaipeiDateTime(activity.endsAt)}・{activity.rewardNova} Nova</p></div><Button size="sm" variant="ghost" onClick={async () => { try { await apiPatch(`/admin/pk/activities/${activity.id}`, { status: activity.status === "published" ? "closed" : "published" }); await pkActivities.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>{activity.status === "published" ? "關閉" : "發布"}</Button></div>)}{pkActivities.data && !pkActivities.data.activities.length && <EmptyState icon={<SymbolIcon name="spark" size={28} />} title="尚未建立 PK 活動" />}</div>
          </Card>
        </div>
      )}

      {tab === "compression" && (
        <>
        <Card title={<span className="flex items-center gap-2"><SymbolIcon name="archive" size={18} className="text-[#0b6fa4]" />智慧檔案壓縮設定</span>} subtitle="控制檔案大小、品質下限、PDF 限制與每日使用額度。">
          <div className="space-y-4">
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              {[["enabled", "啟用智慧壓縮"], ["allowImages", "允許圖片壓縮"], ["allowPdf", "允許 PDF 壓縮"], ["allowBatch", "允許批次壓縮"], ["proOnly", "僅限 Nova Pro"]].map(([key, label]) => <label key={key} className="flex items-center justify-between rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><span>{label}</span><input type="checkbox" checked={compressionForm[key as keyof CompressionSettings] as boolean} onChange={(e) => setCompressionForm({ ...compressionForm, [key]: e.target.checked })} className="accent-[#1cb0f6]" /></label>)}
            </div>
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <Field label="最大原始檔案（MB）" hint="範例：100，允許 1–500"><Input type="number" min={1} max={500} value={Math.round(compressionForm.maxOriginalBytes / 1024 / 1024)} onChange={(e) => setCompressionForm({ ...compressionForm, maxOriginalBytes: Number(e.target.value) * 1024 * 1024 })} /></Field>
              <Field label="最大處理時間（秒）"><Input type="number" min={10} max={600} value={compressionForm.maxProcessingSeconds} onChange={(e) => setCompressionForm({ ...compressionForm, maxProcessingSeconds: Number(e.target.value) })} /></Field>
              <Field label="最大 PDF 頁數"><Input type="number" min={1} max={500} value={compressionForm.maxPdfPages} onChange={(e) => setCompressionForm({ ...compressionForm, maxPdfPages: Number(e.target.value) })} /></Field>
              <Field label="批次最多檔案"><Input type="number" min={1} max={100} value={compressionForm.maxBatchFiles} onChange={(e) => setCompressionForm({ ...compressionForm, maxBatchFiles: Number(e.target.value) })} /></Field>
              <Field label="最大壓縮迭代"><Input type="number" min={1} max={12} value={compressionForm.maxIterations} onChange={(e) => setCompressionForm({ ...compressionForm, maxIterations: Number(e.target.value) })} /></Field>
            </div>
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <Field label="最低圖片品質" hint="JPEG/WebP/AVIF，35–90"><Input type="number" min={20} max={90} value={compressionForm.minImageQuality} onChange={(e) => setCompressionForm({ ...compressionForm, minImageQuality: Number(e.target.value) })} /></Field>
              <Field label="最大圖片解析度（MP）"><Input type="number" min={1} max={300} value={Math.round(compressionForm.maxImagePixels / 1000000)} onChange={(e) => setCompressionForm({ ...compressionForm, maxImagePixels: Number(e.target.value) * 1000000 })} /></Field>
              <Field label="Free 每日次數"><Input type="number" min={0} max={1000} value={compressionForm.dailyFree} onChange={(e) => setCompressionForm({ ...compressionForm, dailyFree: Number(e.target.value) })} /></Field>
              <Field label="Pro 每日次數"><Input type="number" min={0} max={10000} value={compressionForm.dailyPro} onChange={(e) => setCompressionForm({ ...compressionForm, dailyPro: Number(e.target.value) })} /></Field>
            </div>
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-teal-300/20 bg-teal-300/5 p-3 text-xs text-muted"><span>{compressionForm.enabled ? "智慧壓縮已開啟：目標大小導向、保留學習文件可讀性。" : "智慧壓縮目前關閉，使用者無法建立新的壓縮工作。"}</span><Button onClick={async () => { try { await apiPut("/admin/settings/compression_settings", { value: compressionForm }); await settings.reload(); toast.push("success", "智慧壓縮設定已更新"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存壓縮設定</Button></div>
          </div>
        </Card>
        </>
      )}

      <Modal open={actionOpen} onClose={() => setActionOpen(false)} title={`批次操作（${selected.length} 位使用者）`}>
        <div className="space-y-3">
          <Field label="操作">
            <Select value={form.action} onChange={(e) => setForm({ ...form, action: e.target.value })}>
              {ACTIONS.map((a) => (
                <option key={a.key} value={a.key}>
                  {a.label}
                </option>
              ))}
            </Select>
          </Field>
          {currentAction?.needAmount && (
            <Field label={form.action === "gift_nova" ? "調整數量（可輸入負數，例如 -100）" : "數量"}>
              <Input type="number" value={form.amount} onChange={(e) => setForm({ ...form, amount: Number(e.target.value) })} />
            </Field>
          )}
          {currentAction?.needDays && (
            <Field label={form.action === "block" ? "封鎖天數（留空或 0 代表永久）" : "天數"}>
              <Input type="number" value={form.days} onChange={(e) => setForm({ ...form, days: Number(e.target.value) })} />
            </Field>
          )}
          {currentAction?.needFeature && (
            <Field label="功能">
              <Select value={form.feature} onChange={(e) => setForm({ ...form, feature: e.target.value })}>
                <option value="">請選擇…</option>
                {features.data?.features.map((f) => (
                  <option key={f.id} value={f.feature}>
                    {f.label}
                  </option>
                ))}
              </Select>
            </Field>
          )}
          {currentAction?.needRole && (
            <Field label="角色">
              <Select value={form.role} onChange={(e) => setForm({ ...form, role: e.target.value })}>
                <option value="student">學生</option>
                <option value="tester">測試員</option>
                <option value="admin">管理員</option>
              </Select>
            </Field>
          )}
          {currentAction?.needTitle && (
            <Field label="活躍帳號稱號">
              <Input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} placeholder="預設：本月活躍學習者" />
            </Field>
          )}
          {currentAction?.needNotification && (
            <>
              <Field label="通知標題"><Input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} /></Field>
              <Field label="通知內容"><Input value={form.message} onChange={(e) => setForm({ ...form, message: e.target.value })} /></Field>
              <Field label="點擊後連結"><Input value={form.link} onChange={(e) => setForm({ ...form, link: e.target.value })} /></Field>
            </>
          )}
          <Field label="操作原因" required hint="會完整記錄於 Audit Log">
            <Input value={form.reason} onChange={(e) => setForm({ ...form, reason: e.target.value })} placeholder="例如：參加測試活動獎勵" />
          </Field>
          <Button full onClick={runBulk}>
            執行
          </Button>
        </div>
      </Modal>

      <Modal open={Boolean(detail)} onClose={() => setDetail(null)} title="使用者詳細" wide>
        {Boolean(detail?.user) && <div className="mb-3 grid gap-2 sm:grid-cols-3"><div className="rounded-xl border border-[var(--line)] p-3 text-xs"><p className="text-muted">帳號註冊日期</p><strong>{detail?.user && (detail.user as { createdAt?: string }).createdAt ? formatTaipeiDateTime((detail.user as { createdAt: string }).createdAt) : "—"}</strong></div><div className="rounded-xl border border-[var(--line)] p-3 text-xs"><p className="text-muted">最後登入時間</p><strong>{detail?.user && (detail.user as { lastLoginAt?: string | null }).lastLoginAt ? formatTaipeiDateTime((detail.user as { lastLoginAt: string }).lastLoginAt) : "尚未登入"}</strong></div><div className="rounded-xl border border-[var(--line)] p-3 text-xs"><p className="text-muted">目前有效 Session</p><strong>{Array.isArray(detail?.loginSessions) ? detail.loginSessions.length : 0} 筆</strong></div></div>}
        {Boolean(detail?.user) && <div className="mb-3 space-y-2 rounded-xl border border-teal-300/20 bg-teal-300/5 p-3"><p className="text-xs font-semibold text-[#0b6fa4]">管理員代改名稱</p><div className="flex flex-wrap gap-2"><Input value={nameDraft} onChange={(e) => setNameDraft(e.target.value)} placeholder="新的顯示名稱" className="flex-1" /><Input value={renameReason} onChange={(e) => setRenameReason(e.target.value)} placeholder="修改原因（必填）" className="flex-1" /><Button size="sm" onClick={async () => { const user = detail?.user as { userId?: string } | undefined; if (!user?.userId || !renameReason.trim()) { toast.push("error", "請填寫名稱與修改原因"); return; } try { await apiPatch(`/admin/users/${user.userId}/profile`, { displayName: nameDraft, reason: renameReason }); toast.push("success", "名稱已更新並通知使用者"); setDetail(null); await users.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存名稱</Button></div></div>}
        {Boolean(detail?.user) && <div className="mb-3 space-y-3 rounded-xl border border-[#B45309]/25 bg-[#B45309]/5 p-3"><div><p className="flex items-center gap-1.5 text-xs font-semibold text-[#92400E]"><SymbolIcon name="grades" size={14} />成績分析目標分數</p><p className="mt-1 text-xs text-muted">這裡設定的是該使用者在學生端「成績分析」看到的科目目標，不是段考專區的預設分數。</p></div><div className="space-y-1 text-xs">{((detail?.gradeGoals as GradeGoal[] | undefined) ?? []).map((goal) => <p key={goal.id}>{goal.subject}：<strong>{goal.targetScore ?? "—"} 分</strong>{goal.achievedAt ? "・已達成" : ""}</p>)}{!((detail?.gradeGoals as GradeGoal[] | undefined) ?? []).length && <p className="text-muted">尚未設定任何科目目標。</p>}</div><div className="grid gap-2 sm:grid-cols-4"><Field label="科目"><Input value={goalForm.subject} onChange={(e) => setGoalForm({ ...goalForm, subject: e.target.value })} placeholder="例如：數學" /></Field><Field label="目標分數"><Input type="number" min={1} max={100} value={goalForm.targetScore} onChange={(e) => setGoalForm({ ...goalForm, targetScore: Number(e.target.value) })} /></Field><Field label="基準分數（選填）"><Input type="number" min={0} max={100} value={goalForm.baselineScore} onChange={(e) => setGoalForm({ ...goalForm, baselineScore: e.target.value })} /></Field><Field label="設定原因"><Input value={goalForm.reason} onChange={(e) => setGoalForm({ ...goalForm, reason: e.target.value })} placeholder="必填，會寫入 Audit Log" /></Field></div><Button size="sm" onClick={async () => { const user = detail?.user as { userId?: string } | undefined; if (!user?.userId || !goalForm.subject.trim() || !goalForm.reason.trim()) { toast.push("error", "請填寫科目與設定原因"); return; } try { const result = await apiPut<{ goal: GradeGoal }>(`/admin/users/${user.userId}/grade-goals`, { subject: goalForm.subject.trim(), targetScore: goalForm.targetScore, baselineScore: goalForm.baselineScore === "" ? null : Number(goalForm.baselineScore), reason: goalForm.reason.trim() }); setDetail((current) => current ? { ...current, gradeGoals: [...(((current.gradeGoals as GradeGoal[] | undefined) ?? []).filter((goal) => goal.subject !== result.goal.subject)), result.goal] } : current); setGoalForm({ ...goalForm, reason: "" }); toast.push("success", "學生端目標分數已更新"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存目標分數</Button></div>}
        {Boolean(detail?.user) && <div className="mb-3 rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3"><p className="mb-2 flex items-center gap-1.5 text-xs font-semibold text-[#0b6fa4]"><SymbolIcon name="report" size={14} />使用者詳細操作日誌</p><div className="max-h-56 space-y-1 overflow-auto text-[11px]">{((detail?.activityLogs as Array<{ id: string; action: string; module: string; outcome: string; occurredAt: string; errorCategory?: string | null }> | undefined) ?? []).map((log) => <div key={log.id} className="flex flex-wrap items-center justify-between gap-2 border-b border-[var(--line)]/50 py-1"><span><b>{log.action}</b>・{log.module}・{log.outcome}{log.errorCategory ? `・${log.errorCategory}` : ""}</span><time className="text-muted">{formatTaipeiDateTime(log.occurredAt)}</time></div>)}{!((detail?.activityLogs as unknown[] | undefined) ?? []).length && <p className="text-muted">尚無操作紀錄。</p>}</div></div>}
        <pre className="max-h-[60vh] overflow-auto scroll-thin whitespace-pre-wrap rounded-xl bg-[#F4FAF9] p-3 text-[11px]">{JSON.stringify(detail, null, 2)}</pre>
      </Modal>
    </div>
  );
}
