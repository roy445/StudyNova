"use client";

import { useEffect, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Stat, Tabs, Textarea, useToast } from "@/components/ui";
import { apiPatch, apiPost, apiPut, errorMessage, useApi } from "@/lib/api";
import {formatTaipeiDateTime, formatTaipeiDateTimeInput, parseTaipeiDateTimeInput} from "@/lib/date-time";
import { maintenanceCategoryLabel } from "@/lib/maintenance";
import { MaintenanceCountdown } from "@/components/MaintenanceCountdown";

type TestResult = { name: string; group: string; status: "PASS" | "FAIL" | "SKIP"; durationMs: number; detail: string };
type ServiceControl = { enabled: boolean; category: "maintenance" | "repair" | "major_release"; title: string; reason: string; description: string; badgeText: string; estimatedRecoveryAt: string | null; message: string; startedAt: string | null; updatedByName: string | null; updatedAt: string | null };
type MaintenanceAction = "start" | "restore";

/**
 * 維護／恢復快速帶入文案（Wei 2026-12-11：更新／除錯／搶救／改版都要先帶入）。
 * 每個預設同時有「開始維護」與「恢復網站」兩邊的文案；點一下帶入，之後仍可再修改。
 * features/page.tsx 有一份相同的鏡像（兩頁各自維護同一組表單預設值，沿用既有寫法）。
 */
type MaintenancePresetCopy = {
  category: ServiceControl["category"];
  title: string;
  reason: string;
  description: string;
  badgeText: string;
  message: string;
};
const MAINTENANCE_PRESETS: Array<{ id: string; label: string; start: MaintenancePresetCopy; restore: MaintenancePresetCopy }> = [
  {
    id: "update",
    label: "更新",
    start: { category: "major_release", title: "系統更新中", reason: "系統更新", description: "StudyNova 目前正在進行系統更新，暫時無法使用。", badgeText: "系統更新中，請稍候", message: "更新完成後會自動通知。" },
    restore: { category: "major_release", title: "StudyNova 已更新完成", reason: "系統更新", description: "網站已更新完成，恢復正常服務。", badgeText: "已恢復正常服務", message: "更新完成，歡迎回來繼續學習！" },
  },
  {
    id: "bugfix",
    label: "除錯",
    start: { category: "repair", title: "系統修復中", reason: "系統修復", description: "StudyNova 目前正在修復問題，暫時無法使用。", badgeText: "系統修復中，請稍候", message: "修復完成後會自動通知。" },
    restore: { category: "repair", title: "問題已修復", reason: "系統修復", description: "先前的問題已經修復完成，網站恢復正常服務。", badgeText: "已恢復正常服務", message: "問題已修復，歡迎回來繼續學習！" },
  },
  {
    id: "rescue",
    label: "搶救",
    start: { category: "repair", title: "網站搶救中", reason: "緊急搶救", description: "StudyNova 目前正在緊急搶救，暫時無法使用。", badgeText: "網站搶救中，請稍候", message: "搶救完成後會自動通知。" },
    restore: { category: "repair", title: "網站已搶救完成", reason: "緊急搶救", description: "網站已搶救完成，恢復正常服務。維護期間造成不便，敬請見諒。", badgeText: "已恢復正常服務", message: "網站已恢復，歡迎回來繼續學習！" },
  },
  {
    id: "redesign",
    label: "改版",
    start: { category: "major_release", title: "網站改版中", reason: "介面改版", description: "StudyNova 目前正在進行改版，暫時無法使用。", badgeText: "網站改版中，請稍候", message: "改版完成後會自動通知。" },
    restore: { category: "major_release", title: "網站改版完成", reason: "介面改版", description: "網站改版完成，恢復正常服務。", badgeText: "已恢復正常服務", message: "改版完成，歡迎回來看看新的樣子！" },
  },
];
type LearningCenterControl = { status: "enabled" | "repairing" | "disabled"; message: string; updatedAt: string | null };
const EXPORT_DATASETS = [["vocabulary", "我的單字"], ["notes", "我的筆記"], ["wrong", "錯題本"], ["studyMaterials", "學習資料"], ["plans", "學習計畫"], ["studyRecords", "學習紀錄"], ["focus", "專注紀錄"], ["tasks", "任務紀錄"], ["dailyTasks", "每日任務"], ["achievements", "成就徽章"], ["nova", "Nova 交易"], ["xp", "XP 紀錄"]] as const;
const EXPORT_FORMATS = [["pdf", "PDF 單字書"], ["docx", "Word 單字書"], ["xlsx", "Excel 單字表"], ["csv", "CSV 表格"], ["json", "JSON"], ["txt", "純文字"], ["md", "Markdown"], ["zip", "ZIP 完整資料"]] as const;

export default function AdminSystemPage() {
  const toast = useToast();
  const [tab, setTab] = useState("tests");
  const health = useApi<{ services: Array<{ name: string; status: string; detail: string }>; checkedAt: string }>("/admin/system/health");
  const cjk = useApi<{ healthy: boolean; valid: boolean; family: string; bytes: number; glyphs: number; missingGlyphs: string[]; pdf: { embedded: boolean; bytes: number; error?: string }; image: { rendered: boolean; glyphRasterVerified: boolean; distinctGlyphRasterChannels: number; bytes: number; error?: string }; svg: { embedded: boolean; bytes: number; error?: string } }>("/admin/system/cjk-font-health");
  const cron = useApi<{ tasks: Array<{ task: string; label: string; schedule: string }>; jobs: Array<{ id: string; name: string; status: string; lastError: string; createdAt: string }>; adapter: string; health: { status: string; detail: string; pending: number }; secretConfigured: boolean; gradeRollover: { schoolYear: number; promoted: number; graduated: number; lastRunAt: string | null } | null }>("/admin/cron");
  const settings = useApi<{ settings: Array<{ key: string; value: Record<string, unknown> }> }>("/admin/settings");
  const gradeWindow = (settings.data?.settings.find((s) => s.key === "grade_input_window")?.value ?? {}) as { enabled?: boolean; startsAt?: string; endsAt?: string };
  const examDateWindow = (settings.data?.settings.find((s) => s.key === "exam_date_input_window")?.value ?? {}) as { enabled?: boolean; startsAt?: string; endsAt?: string };
  const countdowns = (settings.data?.settings.find((s) => s.key === "exam_countdowns")?.value ?? {}) as { exam?: { name?: string; date?: string; enabled?: boolean }; gsat?: { name?: string; date?: string; enabled?: boolean } };
  const exportConfig = (settings.data?.settings.find((s) => s.key === "learning_exports")?.value ?? {}) as { enabled?: boolean; proOnly?: boolean; minimumNova?: number; freeUntil?: string; allowedKinds?: string[]; allowedFormats?: string[]; freeFormats?: string[]; costs?: Record<string, number> };
  const referralRewards = (settings.data?.settings.find((s) => s.key === "referral_rewards")?.value ?? {}) as { inviterNova?: number; inviterProDays?: number; inviteeNova?: number; maxRewardsPerDay?: number };
  const referralTiers = (settings.data?.settings.find((s) => s.key === "referral_tiers")?.value ?? [
    { id: "t1", friends: 1, nova: 50, proDays: 0, quotaBonus: 0 },
    { id: "t2", friends: 3, nova: 150, proDays: 0, quotaBonus: 0 },
    { id: "t3", friends: 5, nova: 300, proDays: 3, quotaBonus: 5 },
    { id: "t4", friends: 10, nova: 500, proDays: 7, quotaBonus: 10 },
    { id: "t5", friends: 20, nova: 1000, proDays: 30, quotaBonus: 20 },
  ]) as Array<{ id: string; friends: number; nova: number; proDays: number; quotaBonus: number }>;

  const logs = useApi<{ logs: Array<{ id: string; level: string; scope: string; message: string; createdAt: string }> }>("/admin/logs?kind=system");
  const service = useApi<ServiceControl>("/admin/service-control");
  const learningCenter = useApi<LearningCenterControl>("/admin/learning-center-control");
  const maintenanceHistory = useApi<{ records: Array<{ id: string; category: string; title: string; reason: string; description: string; startedAt: string; estimatedRecoveryAt: string | null; endedAt: string | null; actualRecoveryAt: string | null; createdByName: string | null; createdBy: string | null; updatedByName: string | null; updatedBy: string | null; updatedAt: string }> }>("/admin/maintenance/history");
  const [maintenanceAction, setMaintenanceAction] = useState<MaintenanceAction | null>(null);
  const [maintenancePreviewOpen, setMaintenancePreviewOpen] = useState(false);
  const [maintenanceForm, setMaintenanceForm] = useState({ category: "maintenance" as ServiceControl["category"], title: "系統施工中", reason: "", description: "StudyNova 目前正在進行系統維護，暫時無法使用。", badgeText: "系統維護中，請稍候", estimatedRecoveryAt: "", message: "維護完成後會自動通知。" });
  const [results, setResults] = useState<TestResult[] | null>(null);
  const [summary, setSummary] = useState<{ total: number; pass: number; fail: number; skip: number; durationMs: number } | null>(null);
  const [running, setRunning] = useState(false);

  async function setLearningCenter(action: "open" | "repair" | "close") {
    try {
      await apiPatch<LearningCenterControl>("/admin/learning-center-control", { action, message: action === "repair" ? "學習中心正在修復，修復期間暫停使用。" : "" });
      await learningCenter.reload();
      toast.push("success", action === "open" ? "學習中心已開啟" : action === "repair" ? "學習中心已進入修復模式" : "學習中心已關閉");
    } catch (err) { toast.push("error", errorMessage(err)); }
  }

  useEffect(() => {
    if (!service.data) return;
    const timer = window.setTimeout(() => setMaintenanceForm({
      category: service.data?.category ?? "maintenance",
      title: service.data?.title ?? "",
      reason: service.data?.reason ?? "",
      description: service.data?.description ?? "",
      badgeText: service.data?.badgeText ?? "",
      estimatedRecoveryAt: formatTaipeiDateTimeInput(service.data?.estimatedRecoveryAt),
      message: service.data?.message ?? "",
    }), 0);
    return () => window.clearTimeout(timer);
  }, [service.data]);

  function applyMaintenancePreset(preset: (typeof MAINTENANCE_PRESETS)[number]) {
    if (!maintenanceAction) return;
    const isRestore = maintenanceAction === "restore";
    const copy = isRestore ? preset.restore : preset.start;
    // 恢復模式不留預計恢復時間：舊時間清掉，儲存時也不送。
    setMaintenanceForm((form) => ({ ...form, ...copy, ...(isRestore ? { estimatedRecoveryAt: "" } : {}) }));
  }

  async function saveMaintenance() {
    if (!maintenanceAction) return;
    const isRestore = maintenanceAction === "restore";
    // 恢復就是現在：不需要預計恢復時間，開始維護時設的舊時間也不帶過去。
    const estimatedRecoveryAt = isRestore ? null : parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt);
    if (!isRestore && maintenanceForm.estimatedRecoveryAt && !estimatedRecoveryAt) {
      toast.push("error", "預計恢復時間格式無效，請重新選擇台灣時間");
      return;
    }
    if (maintenanceAction === "start" && estimatedRecoveryAt && Date.parse(estimatedRecoveryAt) <= Date.now()) {
      toast.push("error", "預計恢復時間必須晚於現在");
      return;
    }
    try {
      const serviceResult = await apiPatch<{ maintenanceHistoryRecorded?: boolean }>("/admin/service-control", {
        enabled: maintenanceAction === "restore",
        ...maintenanceForm,
        estimatedRecoveryAt,
        announceOnEnable: maintenanceAction === "restore",
      });
      const resultText = maintenanceAction === "start" ? "已依照設定開啟維護模式" : "已依照設定恢復網站並發送維護完成通知";
      toast.push("success", `${resultText}${serviceResult.maintenanceHistoryRecorded === false ? "；維護歷史尚未寫入，請先套用 migration 0092。" : ""}`);
      setMaintenanceAction(null);
      await service.reload();
      await maintenanceHistory.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  const EXPORTS = [
    ["users", "使用者"],
    ["grades", "成績"],
    ["nova", "Nova Ledger"],
    ["ai", "AI 使用量"],
    ["weekly", "每週小考成績"],
    ["activities", "活動參與"],
    ["students", "學生統計"],
  ];

  return (
    <div className="space-y-4">
      <Card title="🔐 學習中心功能總控台" subtitle="一鍵開啟、修復或關閉；修復與關閉期間使用者不能進入學習中心。" action={<Badge tone={learningCenter.data?.status === "enabled" ? "green" : learningCenter.data?.status === "repairing" ? "gold" : "rose"}>{learningCenter.data?.status === "enabled" ? "運作中" : learningCenter.data?.status === "repairing" ? "修復中" : "已關閉"}</Badge>}>
        <div className="flex flex-wrap gap-2"><Button size="sm" onClick={() => void setLearningCenter("open")} disabled={learningCenter.data?.status === "enabled"}>一鍵開啟</Button><Button size="sm" variant="gold" onClick={() => void setLearningCenter("repair")} disabled={learningCenter.data?.status === "repairing"}>進入修復</Button><Button size="sm" variant="ghost" onClick={() => void setLearningCenter("close")} disabled={learningCenter.data?.status === "disabled"}>關閉學習中心</Button></div>
        <p className="mt-3 text-xs leading-5 text-muted">{learningCenter.data?.message ?? "載入中…"}</p>
      </Card>
      <Card title="⚡ 維護快捷中心" subtitle={service.data?.enabled === false ? "目前網站維護中；任何變更都必須先完成詳細設定。" : "目前網站正常運作；開始或結束維護前會先顯示完整設定確認。"} action={<Button size="sm" variant="ghost" onClick={service.reload}>重新整理</Button>}>
        <div className="grid gap-3 md:grid-cols-2">
          <div className="rounded-2xl border border-amber-300/25 bg-amber-300/[0.06] p-4"><p className="text-xs font-semibold uppercase tracking-wider text-[#92400e]">網站維護</p><p className="mt-2 text-sm font-semibold">開始維護模式</p><p className="mt-1 text-xs leading-5 text-muted">設定維護標題、使用者提示、預計恢復時間與維護期間顯示內容。</p><Button className="mt-3" variant="gold" onClick={() => setMaintenanceAction("start")}>設定並開始維護</Button></div>
          <div className="rounded-2xl border border-teal-300/25 bg-teal-300/[0.06] p-4"><p className="text-xs font-semibold uppercase tracking-wider text-[#0B3D36]">服務恢復</p><p className="mt-2 text-sm font-semibold">恢復網站並通知</p><p className="mt-1 text-xs leading-5 text-muted">設定恢復後的公告內容，確認後才會解除維護並發送站內通知與推播。</p><Button className="mt-3" variant="outline" onClick={() => setMaintenanceAction("restore")}>設定並恢復網站</Button></div>
        </div>
        {service.data && <div className="mt-3 grid gap-1 rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs text-muted sm:grid-cols-3"><span>全站總開關：<b className={service.data.enabled ? "text-[#0B3D36]" : "text-[#92400e]"}>{service.data.enabled ? "正常運作" : "維護中"}</b></span><span>預計恢復：{service.data.estimatedRecoveryAt ? formatTaipeiDateTime(service.data.estimatedRecoveryAt) : "未設定"}</span><span>最後修改：{service.data.updatedByName ?? "—"} · {service.data.updatedAt ? formatTaipeiDateTime(service.data.updatedAt) : "時間未提供"}</span></div>}
        <div className="mt-3 flex flex-wrap items-center gap-2 text-xs"><span className="text-muted">目前運作資訊：</span>{health.data?.services.slice(0, 5).map((item) => <Badge key={item.name} tone={item.status === "healthy" ? "green" : item.status === "warning" ? "gold" : "rose"}>{item.name} · {item.status}</Badge>)}<Button size="sm" variant="ghost" onClick={() => { setTab("health"); void health.reload(); }}>查看完整健康檢查</Button></div>
      </Card>
      <Card title="維護公告歷史" subtitle="保存每次維護開始、公告原因、預計恢復及實際恢復時間。" action={<Button size="sm" variant="ghost" onClick={maintenanceHistory.reload}>重新整理</Button>}>
        <div className="max-h-[55vh] space-y-2 overflow-y-auto">
          {maintenanceHistory.data?.records.map((record) => <article key={record.id} className="rounded-xl border border-[var(--line)] bg-white p-3">
            <div className="flex flex-wrap items-center justify-between gap-2"><div className="flex flex-wrap items-center gap-2"><Badge tone={record.endedAt ? "muted" : "gold"}>{record.endedAt ? "已結束" : "進行中"}</Badge><Badge tone="cyan">{maintenanceCategoryLabel(record.category)}</Badge><strong className="text-sm">{record.title}</strong></div><span className="text-xs text-muted">開始：{formatTaipeiDateTime(record.startedAt)}</span></div>
            {record.reason && <p className="mt-2 text-sm">原因：{record.reason}</p>}
            <p className="mt-1 whitespace-pre-line text-xs leading-5 text-muted">{record.description}</p>
            <div className="mt-2 flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted"><span>預計恢復：{record.estimatedRecoveryAt ? formatTaipeiDateTime(record.estimatedRecoveryAt) : "未設定"}</span><span>實際恢復：{record.actualRecoveryAt ? formatTaipeiDateTime(record.actualRecoveryAt) : "尚未恢復"}</span><span>建立者：{record.createdByName ?? record.createdBy ?? "—"}</span><span>最後修改：{record.updatedByName ?? record.updatedBy ?? "—"} · {formatTaipeiDateTime(record.updatedAt)}</span></div>
          </article>)}
          {!maintenanceHistory.loading && !maintenanceHistory.data?.records.length && <EmptyState icon="◷" title="尚無維護歷史" hint="每次開始或結束維護後，系統會自動在這裡留下紀錄。" />}
          {maintenanceHistory.error && <ErrorState message={errorMessage(maintenanceHistory.error)} />}
        </div>
      </Card>
      <Tabs
        tabs={[
          { key: "tests", label: "System Test Center", icon: "🧪" },
          { key: "health", label: "系統健康", icon: "❤️" },
          { key: "cjk", label: "CJK 字型測試", icon: "文" },
          { key: "cron", label: "Cron / Queue", icon: "⏰" },
          { key: "settings", label: "開放設定", icon: "⚙" },
          { key: "export", label: "CSV 匯出", icon: "📤" },
          { key: "logs", label: "System Log", icon: "📜" },
        ]}
        active={tab}
        onChange={setTab}
      />

      {tab === "tests" && (
        <Card
          title="🧪 System Test Center"
          subtitle="一鍵執行真實整合測試：資料庫、Auth、RBAC、Nova 冪等性、Storage、Queue、AI、Weekly、CSV"
          action={
            <Button
              loading={running}
              onClick={async () => {
                setRunning(true);
                try {
                  const res = await apiPost<{ results: TestResult[]; summary: typeof summary }>("/admin/tests/run");
                  setResults(res.results);
                  setSummary(res.summary);
                  toast.push(res.summary && res.summary.fail === 0 ? "success" : "error", `完成：PASS ${res.summary?.pass}／FAIL ${res.summary?.fail}`);
                } catch (err) {
                  toast.push("error", errorMessage(err));
                } finally {
                  setRunning(false);
                }
              }}
            >
              執行全部測試
            </Button>
          }
        >
          {summary && (
            <div className="mb-3 grid grid-cols-2 gap-3 sm:grid-cols-5">
              <Stat label="總數" value={summary.total} />
              <Stat label="PASS" value={summary.pass} tone="cyan" />
              <Stat label="FAIL" value={summary.fail} tone="gold" />
              <Stat label="SKIP" value={summary.skip} />
              <Stat label="總耗時" value={`${summary.durationMs}ms`} />
            </div>
          )}
          {!results && <EmptyState icon="🧪" title="尚未執行測試" hint="點擊右上角按鈕開始執行系統自我測試。" />}
          <div className="space-y-1.5">
            {results?.map((r) => (
              <div key={r.name} className="glass-soft flex flex-wrap items-center justify-between gap-2 px-3 py-2 text-xs">
                <div className="flex items-center gap-2">
                  <Badge tone={r.status === "PASS" ? "green" : r.status === "FAIL" ? "rose" : "muted"}>{r.status}</Badge>
                  <span className="font-medium">{r.name}</span>
                  <span className="text-muted">[{r.group}]</span>
                </div>
                <div className="flex items-center gap-2">
                  <span className="text-muted">{r.detail}</span>
                  <span className="tabular-nums text-muted">{r.durationMs}ms</span>
                </div>
              </div>
            ))}
          </div>
        </Card>
      )}

      {tab === "health" && (
        <Card title="● 系統健康" subtitle={health.data ? `檢查於 ${formatTaipeiDateTime(health.data.checkedAt)}` : ""} action={<Button size="sm" variant="ghost" onClick={health.reload}>重新檢查</Button>}>
          {health.loading && <Skeleton lines={5} />}
          {health.error && <ErrorState message={health.error} onRetry={health.reload} />}
          <div className="grid gap-2 sm:grid-cols-2">
            {health.data?.services.map((s) => (
              <div key={s.name} className="glass-soft flex items-center justify-between gap-2 p-3 text-sm">
                <div className="min-w-0">
                  <p className="font-medium">{s.name}</p>
                  <p className="truncate text-[11px] text-muted">{s.detail}</p>
                </div>
                <Badge tone={s.status === "healthy" ? "green" : s.status === "warning" ? "gold" : "rose"}>{s.status}</Badge>
              </div>
            ))}
          </div>
        </Card>
      )}

      {tab === "cjk" && (
        <Card title="文 CJK Font Health" subtitle="固定使用專案內的 Noto Sans CJK TC，並實際測試 PDF、PNG 與 SVG renderer。" action={<Button size="sm" variant="ghost" onClick={cjk.reload}>重新測試</Button>}>
          {cjk.loading && <Skeleton lines={4} />}
          {cjk.error && <ErrorState message={cjk.error} onRetry={cjk.reload} />}
          {cjk.data && <div className="space-y-3">
            <div className="grid gap-2 sm:grid-cols-3">
              <Stat label="字型檔" value={cjk.data.valid ? "PASS" : "FAIL"} tone={cjk.data.valid ? "cyan" : "gold"} />
              <Stat label="PDF 嵌入" value={cjk.data.pdf.embedded ? "PASS" : "FAIL"} tone={cjk.data.pdf.embedded ? "cyan" : "gold"} />
              <Stat label="PNG 中文字形 Raster" value={cjk.data.image.rendered && cjk.data.image.glyphRasterVerified ? "PASS" : "FAIL"} tone={cjk.data.image.rendered && cjk.data.image.glyphRasterVerified ? "cyan" : "gold"} />
              <Stat label="SVG 字型嵌入" value={cjk.data.svg.embedded ? "PASS" : "FAIL"} tone={cjk.data.svg.embedded ? "cyan" : "gold"} />
            </div>
            <div className="rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs leading-6">
              <p><b>Family：</b>{cjk.data.family}・<b>Glyphs：</b>{cjk.data.glyphs}・<b>大小：</b>{Math.round(cjk.data.bytes / 1024 / 1024)} MB</p>
              <p><b>Raster glyph 像素差異：</b>{cjk.data.image.distinctGlyphRasterChannels.toLocaleString()} channels（「國」「文」須為不同字形）</p>
              <p><b>測試文字：</b>這是一段繁體中文測試文字。國文、英文、數學、自然、社會、AI 學習助手、錯題本、智慧複習、線上 PK、回報專員 StudyNova</p>
              {cjk.data.missingGlyphs.length > 0 && <p className="text-[#C92A2E]"><b>Missing glyph：</b>{cjk.data.missingGlyphs.join("、")}</p>}
              {cjk.data.pdf.error && <p className="text-[#C92A2E]"><b>PDF：</b>{cjk.data.pdf.error}</p>}
              {cjk.data.image.error && <p className="text-[#C92A2E]"><b>Image：</b>{cjk.data.image.error}</p>}
              {cjk.data.svg.error && <p className="text-[#C92A2E]"><b>SVG：</b>{cjk.data.svg.error}</p>}
            </div>
          </div>}
        </Card>
      )}

      {tab === "settings" && (
        <Card title="⚙ 成績輸入時段" subtitle="只有管理員能控制；前端與後端都會阻擋非開放時段的新增成績。">
          {settings.loading && <Skeleton lines={3} />}
          <div className="grid gap-3 sm:grid-cols-3">
            <Field label="目前狀態"><label className="flex h-10 items-center gap-2 rounded-xl border border-[var(--line)] px-3 text-sm"><input id="grade-window-enabled" type="checkbox" defaultChecked={gradeWindow.enabled !== false} className="accent-[#8b5cf6]" /> 開放成績輸入</label></Field>
            <Field label="開始時間（台灣）"><Input id="grade-window-start" type="datetime-local" defaultValue={formatTaipeiDateTimeInput(gradeWindow.startsAt)} /></Field>
            <Field label="結束時間（台灣）"><Input id="grade-window-end" type="datetime-local" defaultValue={formatTaipeiDateTimeInput(gradeWindow.endsAt)} /></Field>
          </div>
          <Button className="mt-3" onClick={async () => { const enabled = (document.getElementById("grade-window-enabled") as HTMLInputElement).checked; const startsAt = (document.getElementById("grade-window-start") as HTMLInputElement).value; const endsAt = (document.getElementById("grade-window-end") as HTMLInputElement).value; const startsAtUtc = parseTaipeiDateTimeInput(startsAt); const endsAtUtc = parseTaipeiDateTimeInput(endsAt); if (startsAt && !startsAtUtc || endsAt && !endsAtUtc) return toast.push("error", "請輸入有效的台灣時間"); if (startsAtUtc && endsAtUtc && Date.parse(startsAtUtc) >= Date.parse(endsAtUtc)) return toast.push("error", "結束時間必須晚於開始時間"); try { await apiPut("/admin/settings/grade_input_window", { value: { enabled, startsAt: startsAtUtc ?? "", endsAt: endsAtUtc ?? "" } }); toast.push("success", "成績輸入時段已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存成績設定</Button>
          <div className="mt-6 border-t border-[var(--line)] pt-4"><p className="mb-3 text-sm font-semibold">⌁ 使用者端段考日期輸入</p><div className="grid gap-3 sm:grid-cols-3"><Field label="目前狀態"><label className="flex h-10 items-center gap-2 rounded-xl border border-[var(--line)] px-3 text-sm"><input id="exam-date-window-enabled" type="checkbox" defaultChecked={examDateWindow.enabled !== false} className="accent-[#8b5cf6]" /> 開放段考日期輸入</label></Field><Field label="開始時間（台灣）"><Input id="exam-date-window-start" type="datetime-local" defaultValue={formatTaipeiDateTimeInput(examDateWindow.startsAt)} /></Field><Field label="結束時間（台灣）"><Input id="exam-date-window-end" type="datetime-local" defaultValue={formatTaipeiDateTimeInput(examDateWindow.endsAt)} /></Field></div><Button className="mt-3" onClick={async () => { const enabled = (document.getElementById("exam-date-window-enabled") as HTMLInputElement).checked; const startsAt = (document.getElementById("exam-date-window-start") as HTMLInputElement).value; const endsAt = (document.getElementById("exam-date-window-end") as HTMLInputElement).value; const startsAtUtc = parseTaipeiDateTimeInput(startsAt); const endsAtUtc = parseTaipeiDateTimeInput(endsAt); if (startsAt && !startsAtUtc || endsAt && !endsAtUtc) return toast.push("error", "請輸入有效的台灣時間"); if (startsAtUtc && endsAtUtc && Date.parse(startsAtUtc) >= Date.parse(endsAtUtc)) return toast.push("error", "結束時間必須晚於開始時間"); try { await apiPut("/admin/settings/exam_date_input_window", { value: { enabled, startsAt: startsAtUtc ?? "", endsAt: endsAtUtc ?? "" } }); toast.push("success", "段考日期輸入時段已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存段考日期設定</Button></div>
          <div className="mt-6 border-t border-[var(--line)] pt-4">
            <p className="mb-3 text-sm font-semibold">⌁ 首頁考試／學測倒數</p>
            <div className="grid gap-3 sm:grid-cols-2">
              <Field label="考試名稱"><Input id="countdown-exam-name" defaultValue={countdowns.exam?.name ?? "段考倒數"} /></Field>
              <Field label="考試日期"><Input id="countdown-exam-date" type="date" defaultValue={countdowns.exam?.date ?? ""} /></Field>
              <Field label="學測名稱"><Input id="countdown-gsat-name" defaultValue={countdowns.gsat?.name ?? "學測倒數"} /></Field>
              <Field label="學測日期"><Input id="countdown-gsat-date" type="date" defaultValue={countdowns.gsat?.date ?? ""} /></Field>
            </div>
            <div className="mt-3 flex flex-wrap gap-4 text-sm"><label className="flex items-center gap-2"><input id="countdown-exam-enabled" type="checkbox" defaultChecked={countdowns.exam?.enabled !== false} className="accent-[#8b5cf6]" /> 顯示考試倒數</label><label className="flex items-center gap-2"><input id="countdown-gsat-enabled" type="checkbox" defaultChecked={countdowns.gsat?.enabled !== false} className="accent-[#8b5cf6]" /> 顯示學測倒數</label></div>
            <Button className="mt-3" onClick={async () => { try { await apiPut("/admin/settings/exam_countdowns", { value: { exam: { name: (document.getElementById("countdown-exam-name") as HTMLInputElement).value, date: (document.getElementById("countdown-exam-date") as HTMLInputElement).value, enabled: (document.getElementById("countdown-exam-enabled") as HTMLInputElement).checked }, gsat: { name: (document.getElementById("countdown-gsat-name") as HTMLInputElement).value, date: (document.getElementById("countdown-gsat-date") as HTMLInputElement).value, enabled: (document.getElementById("countdown-gsat-enabled") as HTMLInputElement).checked } } }); toast.push("success", "倒數設定已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存倒數設定</Button>
          </div>
          <div className="mt-6 border-t border-[var(--line)] pt-4">
            <p className="mb-3 text-sm font-semibold">↥ 匯出資料、格式與 Nova 政策</p>
            <div className="grid gap-3 sm:grid-cols-2"><Field label="匯出功能"><label className="flex h-10 items-center gap-2 rounded-xl border border-[var(--line)] px-3 text-sm"><input id="export-enabled" type="checkbox" defaultChecked={exportConfig.enabled !== false} className="accent-[#8b5cf6]" /> 開放匯出</label></Field><Field label="會員限制"><label className="flex h-10 items-center gap-2 rounded-xl border border-[var(--line)] px-3 text-sm"><input id="export-pro-only" type="checkbox" defaultChecked={exportConfig.proOnly === true} className="accent-[#8b5cf6]" /> 僅限 PRO</label></Field><Field label="最低 Nova（保留設定）"><Input id="export-min-nova" type="number" min={0} defaultValue={String(exportConfig.minimumNova ?? 0)} /></Field><Field label="限時免費截止（台灣時間，留空代表不限期）"><Input id="export-free-until" type="datetime-local" defaultValue={formatTaipeiDateTimeInput(exportConfig.freeUntil)} /></Field></div>
            <p className="mt-4 text-xs font-semibold text-muted">允許匯出的資料類型</p><div className="mt-2 grid gap-2 sm:grid-cols-3">{EXPORT_DATASETS.map(([key, label]) => <label key={key} className="flex items-center gap-2 text-sm"><input id={`export-kind-${key}`} type="checkbox" defaultChecked={exportConfig.allowedKinds?.includes(key) ?? true} className="accent-[#8b5cf6]" />{label}</label>)}</div>
            <p className="mt-4 text-xs font-semibold text-muted">允許格式、每次扣點與限時免費</p><div className="mt-2 space-y-2">{EXPORT_FORMATS.map(([key, label]) => <div key={key} className="grid items-center gap-2 rounded-xl border border-[var(--line)] p-2 sm:grid-cols-[1fr_110px_auto]"><label className="flex items-center gap-2 text-sm"><input id={`export-format-${key}`} type="checkbox" defaultChecked={exportConfig.allowedFormats?.includes(key) ?? true} className="accent-[#8b5cf6]" />{label}</label><Input id={`export-cost-${key}`} type="number" min={0} step={1} defaultValue={String(exportConfig.costs?.[key] ?? ({ pdf: 800, docx: 600, xlsx: 500, csv: 200, json: 100, txt: 100, md: 100, zip: 1000 }[key] ?? 0))} /><label className="flex items-center gap-2 text-xs text-[#92400e]"><input id={`export-free-${key}`} type="checkbox" defaultChecked={exportConfig.freeFormats?.includes(key) ?? false} className="accent-[#B45309]" />限時免費</label></div>)}</div>
            <Button className="mt-3" onClick={async () => { const allowedKinds = EXPORT_DATASETS.filter(([key]) => (document.getElementById(`export-kind-${key}`) as HTMLInputElement).checked).map(([key]) => key); const allowedFormats = EXPORT_FORMATS.filter(([key]) => (document.getElementById(`export-format-${key}`) as HTMLInputElement).checked).map(([key]) => key); const freeFormats = EXPORT_FORMATS.filter(([key]) => (document.getElementById(`export-free-${key}`) as HTMLInputElement).checked).map(([key]) => key); const costs = Object.fromEntries(EXPORT_FORMATS.map(([key]) => [key, Number((document.getElementById(`export-cost-${key}`) as HTMLInputElement).value)])); const freeUntil = (document.getElementById("export-free-until") as HTMLInputElement).value; const freeUntilUtc = parseTaipeiDateTimeInput(freeUntil); if (freeUntil && !freeUntilUtc) { toast.push("error", "請輸入有效的台灣時間"); return; } try { await apiPut("/admin/settings/learning_exports", { value: { enabled: (document.getElementById("export-enabled") as HTMLInputElement).checked, proOnly: (document.getElementById("export-pro-only") as HTMLInputElement).checked, minimumNova: Number((document.getElementById("export-min-nova") as HTMLInputElement).value), freeUntil: freeUntilUtc, allowedKinds, allowedFormats, freeFormats, costs } }); toast.push("success", "匯出資料、格式與收費政策已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存匯出政策</Button>
          </div>
          <div className="mt-6 border-t border-[var(--line)] pt-4">
            <p className="mb-3 text-sm font-semibold">🎁 邀請好友獎勵</p>
            <p className="mb-3 text-xs leading-5 text-muted">好友透過邀請連結註冊並真的開始使用後，邀請人獲得 Nova＋Pro 體驗天數，被邀請的好友註冊時獲得迎新 Nova。改完立即生效；填 0 代表不發放該項獎勵。每日上限是防刷機制：每位邀請人每天最多發放這麼多位好友的邀請獎勵，超過的部分順延到隔天（填 0 代表不限）。</p>
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <Field label="邀請人獲得 Nova"><Input id="referral-inviter-nova" type="number" min={0} defaultValue={String(referralRewards.inviterNova ?? 100)} /></Field>
              <Field label="邀請人獲得 Pro 天數"><Input id="referral-inviter-pro-days" type="number" min={0} defaultValue={String(referralRewards.inviterProDays ?? 3)} /></Field>
              <Field label="被邀請人獲得 Nova"><Input id="referral-invitee-nova" type="number" min={0} defaultValue={String(referralRewards.inviteeNova ?? 30)} /></Field>
              <Field label="每日最多發放（位好友）"><Input id="referral-max-rewards-per-day" type="number" min={0} defaultValue={String(referralRewards.maxRewardsPerDay ?? 10)} /></Field>
            </div>
            <Button className="mt-3" onClick={async () => { try { const inviterNova = Number((document.getElementById("referral-inviter-nova") as HTMLInputElement).value); const inviterProDays = Number((document.getElementById("referral-inviter-pro-days") as HTMLInputElement).value); const inviteeNova = Number((document.getElementById("referral-invitee-nova") as HTMLInputElement).value); const maxRewardsPerDay = Number((document.getElementById("referral-max-rewards-per-day") as HTMLInputElement).value); if ([inviterNova, inviterProDays, inviteeNova, maxRewardsPerDay].some((n) => !Number.isInteger(n) || n < 0)) { toast.push("error", "請輸入 0 以上的整數"); return; } await apiPut("/admin/settings/referral_rewards", { value: { inviterNova, inviterProDays, inviteeNova, maxRewardsPerDay } }); toast.push("success", "邀請獎勵已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存邀請獎勵</Button>
          </div>
          <div className="mt-6 border-t border-[var(--line)] pt-4">
            <p className="mb-3 text-sm font-semibold">🏆 邀請等級</p>
            <p className="mb-3 text-xs leading-5 text-muted">分享越多、加入的好友越多，等級越高，獎勵越好。只計算已發放獎勵的好友。獎勵可以是 Nova、Pro 天數與每日額度加成（額度加成是永久的，會直接加到該使用者每個有限額功能的每日上限）。人數必須是 1 以上的整數且遞增；改完立即生效。</p>
            <div className="space-y-2">
              {referralTiers.map((tier) => (
                <div key={tier.id} className="grid items-end gap-2 rounded-xl border border-[var(--line)] p-2 sm:grid-cols-[90px_1fr_1fr_1fr_1fr]">
                  <p className="pb-2 text-sm font-semibold">{tier.id.toUpperCase()}</p>
                  <Field label="好友人數"><Input id={`referral-tier-${tier.id}-friends`} type="number" min={1} defaultValue={String(tier.friends)} /></Field>
                  <Field label="Nova"><Input id={`referral-tier-${tier.id}-nova`} type="number" min={0} defaultValue={String(tier.nova)} /></Field>
                  <Field label="Pro 天數"><Input id={`referral-tier-${tier.id}-pro`} type="number" min={0} defaultValue={String(tier.proDays)} /></Field>
                  <Field label="每日額度 ＋"><Input id={`referral-tier-${tier.id}-quota`} type="number" min={0} defaultValue={String(tier.quotaBonus)} /></Field>
                </div>
              ))}
            </div>
            <Button className="mt-3" onClick={async () => { try { const tiers = referralTiers.map((tier) => { const friends = Number((document.getElementById(`referral-tier-${tier.id}-friends`) as HTMLInputElement).value); const nova = Number((document.getElementById(`referral-tier-${tier.id}-nova`) as HTMLInputElement).value); const proDays = Number((document.getElementById(`referral-tier-${tier.id}-pro`) as HTMLInputElement).value); const quotaBonus = Number((document.getElementById(`referral-tier-${tier.id}-quota`) as HTMLInputElement).value); return { id: tier.id, friends, nova, proDays, quotaBonus }; }); if (tiers.some((t) => !Number.isInteger(t.friends) || t.friends < 1 || [t.nova, t.proDays, t.quotaBonus].some((n) => !Number.isInteger(n) || n < 0))) { toast.push("error", "請檢查輸入：好友人數須為 1 以上的整數，獎勵須為 0 以上的整數"); return; } if (tiers.some((t, i) => i > 0 && t.friends <= tiers[i - 1].friends)) { toast.push("error", "各等級的好友人數必須遞增"); return; } await apiPut("/admin/settings/referral_tiers", { value: tiers }); toast.push("success", "邀請等級已更新"); await settings.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存邀請等級</Button>
          </div>

        </Card>
      )}
      {tab === "cron" && (
        <Card title="◷ Cron / Queue" subtitle={cron.data ? `Adapter：${cron.data.adapter}・待處理 ${cron.data.health.pending}・CRON_SECRET ${cron.data.secretConfigured ? "已設定" : "未設定"}` : ""}>
          {cron.loading && <Skeleton lines={4} />}
          <div className="grid gap-2 sm:grid-cols-2">
            {cron.data?.tasks.map((t) => (
              <div key={t.task} className="glass-soft flex items-center justify-between gap-2 p-3 text-sm">
                <div>
                  <p className="font-medium">{t.label}</p>
                  <p className="text-[11px] text-muted">
                    {t.task}・{t.schedule}
                  </p>
                </div>
                <Button
                  size="sm"
                  variant="ghost"
                  onClick={async () => {
                    try {
                      const res = await apiPost<{ deduped: boolean; processed: number; failed: number; results: Array<{ detail: string }> }>("/admin/cron/run", { task: t.task });
                      toast.push(res.failed ? "error" : "success", res.deduped ? "此任務已執行過（冪等保護）" : `完成 ${res.processed} 個工作：${res.results[0]?.detail ?? ""}`);
                      await cron.reload();
                    } catch (err) {
                      toast.push("error", errorMessage(err));
                    }
                  }}
                >
                  立即執行
                </Button>
              </div>
            ))}
          </div>
          {cron.data?.gradeRollover ? (
            <p className="mt-3 rounded-xl bg-[#F4FAF9] p-2 text-[11px] text-muted">
              年級升學：{cron.data.gradeRollover.schoolYear} 學年度已升級 {cron.data.gradeRollover.promoted} 位、畢業 {cron.data.gradeRollover.graduated} 位{cron.data.gradeRollover.lastRunAt ? `（最後執行 ${cron.data.gradeRollover.lastRunAt.slice(0, 10)}）` : ""}
            </p>
          ) : (
            <p className="mt-3 rounded-xl bg-[#F4FAF9] p-2 text-[11px] text-muted">年級升學：尚未執行過（每年 9 月 1 日自動升一級）。</p>
          )}
          <div className="mt-3 space-y-1 text-xs">
            <p className="text-muted">最近工作</p>
            {cron.data?.jobs.map((j) => (
              <div key={j.id} className="flex items-center justify-between border-b border-[var(--line)] py-1">
                <span>{j.name}</span>
                <span className={j.status === "failed" ? "text-[#C92A2E]" : "text-muted"}>
                  {j.status}
                  {j.lastError ? `・${j.lastError.slice(0, 60)}` : ""}
                </span>
              </div>
            ))}
          </div>
          <p className="mt-3 rounded-xl bg-[#F4FAF9] p-2 text-[11px] text-muted">
            外部排程呼叫方式：<code>POST /api/v1/system/cron?task=daily_tasks_refresh&amp;uid=YYYY-MM-DD</code>，需帶 <code>x-cron-secret</code> 標頭。
          </p>
        </Card>
      )}

      {tab === "export" && (
        <Card title="↥ CSV 匯出" subtitle="所有 CSV 皆為 UTF-8 with BOM，Excel 可直接開啟">
          <div className="grid gap-2 sm:grid-cols-3">
            {EXPORTS.map(([kind, label]) => (
              <a
                key={kind}
                href={`/api/v1/admin/export/${kind}`}
                className="focus-ring glass-soft flex items-center justify-between px-3 py-2.5 text-sm hover:bg-[#f1f5f9]"
              >
                <span>{label}</span>
                <span className="text-muted">下載 ↓</span>
              </a>
            ))}
          </div>
        </Card>
      )}

      {tab === "logs" && (
        <Card title="▤ System Log">
          {logs.loading && <Skeleton lines={5} />}
          <div className="max-h-[70vh] space-y-1 overflow-y-auto scroll-thin text-xs">
            {logs.data?.logs.map((l) => (
              <div key={l.id} className="glass-soft px-3 py-2">
                <div className="flex items-center justify-between gap-2">
                  <Badge tone={l.level === "error" ? "rose" : "muted"}>{l.level}</Badge>
                  <span className="text-muted">{formatTaipeiDateTime(l.createdAt)}</span>
                </div>
                <p className="mt-0.5">
                  <span className="text-muted">{l.scope}</span>｜{l.message}
                </p>
              </div>
            ))}
            {!logs.loading && !logs.data?.logs.length && <EmptyState icon="✓" title="沒有系統錯誤紀錄" />}
          </div>
        </Card>
      )}
      <Modal open={maintenanceAction !== null} onClose={() => setMaintenanceAction(null)} title={maintenanceAction === "start" ? "設定網站維護" : "設定恢復網站與通知"} wide>
        <div className="space-y-3">
          <p className="rounded-xl border border-amber-300/20 bg-amber-300/[0.06] p-3 text-xs leading-5 text-muted">{maintenanceAction === "start" ? "儲存後會立即暫停學生端主要 API。請先確認所有文字、時間與通知內容。" : "儲存後會立即解除維護模式，並依照下方內容建立維護完成公告及通知。"}</p>
          <div>
            <p className="mb-1.5 text-xs font-semibold text-muted">快速帶入文案</p>
            <div className="flex flex-wrap gap-2">
              {MAINTENANCE_PRESETS.map((preset) => (
                <button key={preset.id} type="button" onClick={() => applyMaintenancePreset(preset)} className="focus-ring rounded-full border border-[var(--line)] bg-white px-3 py-1.5 text-xs font-semibold text-[#0B3D36] transition hover:border-[#0E9F8A] hover:bg-[#D9F2EE]">{preset.label}</button>
              ))}
            </div>
            <p className="mt-1.5 text-[11px] leading-4 text-muted">點一下帶入文案，可再修改。</p>
          </div>
          <div className="grid gap-3 sm:grid-cols-2"><Field label="公告類型"><Select value={maintenanceForm.category} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, category: e.target.value as ServiceControl["category"] })}><option value="maintenance">系統維護</option><option value="repair">系統修復</option><option value="major_release">重大版本更新</option></Select></Field><Field label="頁面標題" required><Input value={maintenanceForm.title} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, title: e.target.value })} /></Field><Field label="徽章文字" required><Input value={maintenanceForm.badgeText} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, badgeText: e.target.value })} /></Field></div>
          <Field label="維護原因" hint="例如：資料庫升級、系統修復或重大版本上線"><Input value={maintenanceForm.reason} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, reason: e.target.value })} /></Field>
          <Field label={maintenanceAction === "start" ? "維護說明" : "恢復後公告內容"} required><Textarea value={maintenanceForm.description} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, description: e.target.value })} className="!min-h-[100px]" /></Field>
          <Field label="使用者提示／通知訊息" required><Textarea value={maintenanceForm.message} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, message: e.target.value })} className="!min-h-[80px]" /></Field>
          {maintenanceAction === "start" && (
            <Field label="預計恢復時間（台灣時間）" hint="倒數與頁面顯示都使用這個時間；不需在說明文字重複輸入"><Input type="datetime-local" value={maintenanceForm.estimatedRecoveryAt} onChange={(e) => setMaintenanceForm({ ...maintenanceForm, estimatedRecoveryAt: e.target.value })} /></Field>
          )}
          <div className="grid gap-2 sm:grid-cols-2"><Button variant="outline" onClick={() => setMaintenancePreviewOpen(true)}>預覽維護頁（不儲存）</Button><Button onClick={saveMaintenance}>{maintenanceAction === "start" ? "確認設定並開始維護" : "確認設定並恢復網站、發送通知"}</Button></div>
        </div>
      </Modal>
      <Modal open={maintenancePreviewOpen} onClose={() => setMaintenancePreviewOpen(false)} title="維護頁預覽（尚未儲存）" wide>
        <div className="mx-auto max-h-[65vh] max-w-3xl overflow-y-auto rounded-2xl border border-amber-200/20 bg-white p-5 text-center text-[#1e293b] sm:p-8">
          <p className="text-xs font-black uppercase tracking-[.2em] text-[#92400e]">StudyNova · {maintenanceCategoryLabel(maintenanceForm.category)} · {maintenanceForm.badgeText}</p>
          <h2 className="mt-3 text-2xl font-black">{maintenanceForm.title || "StudyNova 正在進行系統維護"}</h2>
          {maintenanceForm.reason && <p className="mt-2 text-sm font-semibold text-[#92400e]">維護原因：{maintenanceForm.reason}</p>}
          <p className="mx-auto mt-3 max-w-xl whitespace-pre-line text-sm leading-7 text-slate-600">{maintenanceForm.description}</p>
          <p className="mx-auto mt-4 max-w-xl rounded-xl border border-amber-200/15 bg-amber-300/[0.07] p-3 text-sm text-[#92400e]">{maintenanceForm.message}</p>
          {maintenanceAction === "start" && parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt) && <><p className="mt-4 text-xs text-[#92400e]">預計恢復時間（台灣時間）：{formatTaipeiDateTime(parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt)!)}</p><MaintenanceCountdown targetAt={parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt)} /></>}
          <p className="mt-5 text-xs text-[#0b6fa4]/70">你的帳號與學習資料會保留。</p>
        </div>
      </Modal>
    </div>
  );
}
