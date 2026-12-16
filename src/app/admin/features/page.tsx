"use client";

import { useEffect, useMemo, useState } from "react";
import { Badge, Button, Card, ErrorState, Field, Input, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { apiPatch, apiPost, apiPut, errorMessage, useApi } from "@/lib/api";
import { formatTaipeiDateTime, formatTaipeiDateTimeInput, parseTaipeiDateTimeInput } from "@/lib/date-time";

type Feature = { id: string; feature: string; label: string; category?: string; enabled: boolean; proOnly: boolean; freeDailyLimit: number; proDailyLimit: number; monthlyLimit: number; novaCost: number };
type FeatureUsageSummary = { feature: string; users: number; total: number; atLimit: number };

/**
 * 額度數字輸入：本機草稿，失焦／Enter 才送出一次 PATCH。
 * 直接 onChange 就 PATCH，會在打字中途送出中間值（清空欄位會先送出 0＝未開放），
 * 而 PATCH 後的 reload 又會把輸入框重設為伺服器值，打字會被打斷。
 */
function LimitNumberInput({ value, min, onCommit, disabled = false }: { value: number; min: number; onCommit: (next: number) => void; disabled?: boolean }) {
  // draft 為 null 表示未編輯，直接顯示伺服器值；編輯中才用本機草稿，避免打字被 reload 打斷。
  const [draft, setDraft] = useState<string | null>(null);
  function commit(text: string | null) {
    const current = text ?? String(value);
    setDraft(null);
    const next = Number(current);
    if (current.trim() === "" || !Number.isInteger(next) || next < min) return;
    if (next !== value) onCommit(next);
  }
  return (
    <input
      type="number"
      disabled={disabled}
      min={min}
      value={draft ?? String(value)}
      onChange={(event) => setDraft(event.target.value)}
      onFocus={() => setDraft(String(value))}
      onBlur={() => commit(draft)}
      onKeyDown={(event) => {
        if (event.key === "Enter") (event.target as HTMLInputElement).blur();
      }}
      className="mt-1 w-full rounded-lg border border-[var(--line)] bg-[#f1f5f9] px-2 py-1 disabled:cursor-not-allowed disabled:opacity-50"
    />
  );
}

/** 管理員看不到自己的 %（帳號不受限制），改看該功能今日全站學生的用量與用完額度的人數占比。 */
function FeatureUsageLine({ summary }: { summary: FeatureUsageSummary | undefined }) {
  if (!summary || summary.users === 0) return <p className="mt-1 text-[11px] leading-4 text-muted">今日使用：尚無人使用</p>;
  const pct = Math.round((summary.atLimit / summary.users) * 100);
  return <p className="mt-1 text-[11px] leading-4 text-muted">今日使用：{summary.users} 人 · 共 {summary.total} 次{summary.atLimit > 0 ? ` · ${summary.atLimit} 人已用完今日額度（${pct}%）` : " · 無人用完額度"}</p>;
}
type ServiceControl = { enabled: boolean; category: "maintenance" | "repair" | "major_release"; title: string; reason: string; description: string; badgeText: string; estimatedRecoveryAt: string | null; message: string; startedAt: string | null; updatedByName: string | null; updatedAt: string | null };

/**
 * 維護／恢復快速帶入文案（Wei 2026-12-11：更新／除錯／搶救／改版都要先帶入）。
 * system/page.tsx 有一份相同的鏡像（兩頁各自維護同一組表單預設值，沿用既有寫法）。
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
const CATEGORY: Record<string, string[]> = {
  AI: ["ai", "novi", "solution", "ocr", "quiz"],
  學習: ["word", "vocabulary", "study", "wrong", "sentence", "material", "plan"],
  社交與活動: ["challenge", "activity", "friend", "room"],
  "會員與 Nova": ["nova", "export", "pro", "reward"],
  系統與其他: [],
};
function categoryOf(feature: string) {
  const found = Object.entries(CATEGORY).find(([, keys]) => keys.some((key) => feature.toLowerCase().includes(key)));
  return found?.[0] ?? "系統與其他";
}

export default function AdminFeaturesPage() {
  const toast = useToast();
  const state = useApi<{ features: Feature[]; usage?: FeatureUsageSummary[]; myTotalAsPro?: { used: number; limit: number; pct: number; count: number } | null }>("/admin/features");
  const service = useApi<ServiceControl>("/admin/service-control");
  const settings = useApi<{ settings: Array<{ key: string; value: Record<string, unknown> }> }>("/admin/settings");
  const effectiveFromRaw = (settings.data?.settings.find((s) => s.key === "usage_limits_effective_from")?.value?.effectiveFrom as string | undefined) ?? null;
  const [limitsActive, setLimitsActive] = useState(true);
  useEffect(() => {
    const timer = window.setTimeout(() => {
      const at = effectiveFromRaw ? Date.parse(effectiveFromRaw) : NaN;
      setLimitsActive(!effectiveFromRaw || Number.isNaN(at) || Date.now() >= at);
    }, 0);
    return () => window.clearTimeout(timer);
  }, [effectiveFromRaw]);
  const [effectiveInput, setEffectiveInput] = useState("");
  useEffect(() => {
    if (!effectiveFromRaw) return;
    const timer = window.setTimeout(() => setEffectiveInput(formatTaipeiDateTimeInput(effectiveFromRaw)), 0);
    return () => window.clearTimeout(timer);
  }, [effectiveFromRaw]);
  async function saveEffectiveFrom() {
    if (!effectiveInput) { toast.push("error", "請先選擇生效日期與時間"); return; }
    const at = parseTaipeiDateTimeInput(effectiveInput);
    if (!at) { toast.push("error", "生效時間格式無效，請重新選擇台灣時間"); return; }
    setBusy(true);
    try {
      await apiPut("/admin/settings/usage_limits_effective_from", { value: { effectiveFrom: at } });
      await settings.reload();
      toast.push("success", `用量限制將自 ${formatTaipeiDateTime(at)} 起生效`);
    } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); }
  }
  async function clearEffectiveFrom() {
    setBusy(true);
    try {
      await apiPut("/admin/settings/usage_limits_effective_from", { value: { effectiveFrom: null } });
      await settings.reload();
      setEffectiveInput("");
      toast.push("success", "已清除生效日，用量限制立即生效");
    } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); }
  }
  const allFeatures = state.data?.features ?? [];
  const usageByFeature = useMemo(() => new Map((state.data?.usage ?? []).map((u) => [u.feature, u])), [state.data]);
  const limitedCount = allFeatures.filter((f) => f.freeDailyLimit >= 0 || f.proDailyLimit >= 0).length;
  const unlimitedCount = allFeatures.filter((f) => f.freeDailyLimit < 0 && f.proDailyLimit < 0).length;
  const proOnlyCount = allFeatures.filter((f) => f.proOnly).length;
  const disabledCount = allFeatures.filter((f) => !f.enabled).length;
  const [category, setCategory] = useState("全部");
  const [query, setQuery] = useState("");
  const [busy, setBusy] = useState(false);
  const [maintenanceDraft, setMaintenanceDraft] = useState({ category: "maintenance" as ServiceControl["category"], title: "系統施工中", reason: "", description: "StudyNova 目前正在進行系統維護與更新，暫時無法使用。", badgeText: "系統維護中，請稍候", estimatedRecoveryAt: "", message: "請稍後再回來看看！" });
  useEffect(() => {
    if (!service.data) return;
    const timer = window.setTimeout(() => setMaintenanceDraft({ category: service.data!.category ?? "maintenance", title: service.data!.title, reason: service.data!.reason ?? "", description: service.data!.description, badgeText: service.data!.badgeText, estimatedRecoveryAt: formatTaipeiDateTimeInput(service.data!.estimatedRecoveryAt), message: service.data!.message }), 0);
    return () => window.clearTimeout(timer);
  }, [service.data]);
  const features = useMemo(() => (state.data?.features ?? []).filter((feature) => (category === "全部" || categoryOf(feature.feature) === category) && `${feature.feature} ${feature.label}`.toLowerCase().includes(query.toLowerCase())), [category, query, state.data]);
  const isRestoring = service.data?.enabled === false;
  async function update(feature: Feature, patch: Record<string, unknown>) {
    try { await apiPatch(`/admin/features/${feature.id}`, patch); await state.reload(); toast.push("success", `${feature.label} 設定已更新`); } catch (error) { toast.push("error", errorMessage(error)); }
  }
  async function bulk(enabled: boolean) {
    if (!confirm(`確定要${enabled ? "開啟" : "關閉"}目前分類的功能嗎？`)) return;
    setBusy(true);
    try {
      for (const feature of features) await apiPatch(`/admin/features/${feature.id}`, { enabled, announce: false });
      await state.reload();
      toast.push("success", `已${enabled ? "開啟" : "關閉"} ${features.length} 個功能`);
    } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); }
  }
  function applyServicePreset(preset: (typeof MAINTENANCE_PRESETS)[number]) {
    // 服務總開關沒有開始／恢復兩種模式：依目前狀態決定帶入哪一邊的文案。
    // 維護中＝下一步是恢復：帶入恢復文案並清掉舊的預計恢復時間。
    const isRestore = service.data?.enabled === false;
    const copy = isRestore ? preset.restore : preset.start;
    setMaintenanceDraft((draft) => ({ ...draft, ...copy, ...(isRestore ? { estimatedRecoveryAt: "" } : {}) }));
  }

  async function saveService(enabled: boolean) {
    // 恢復就是現在：不看預計恢復時間，也不把舊時間帶過去。
    const estimatedRecoveryAt = enabled ? null : parseTaipeiDateTimeInput(maintenanceDraft.estimatedRecoveryAt);
    if (!enabled && maintenanceDraft.estimatedRecoveryAt && !estimatedRecoveryAt) {
      toast.push("error", "預計恢復時間格式無效，請重新選擇台灣時間");
      return;
    }
    if (!enabled && estimatedRecoveryAt && Date.parse(estimatedRecoveryAt) <= Date.now()) {
      toast.push("error", "預計恢復時間必須晚於現在");
      return;
    }
    setBusy(true);
    try {
      const serviceResult = await apiPatch<{ maintenanceHistoryRecorded?: boolean }>("/admin/service-control", { enabled, ...maintenanceDraft, estimatedRecoveryAt, announceOnEnable: enabled });
      await service.reload();
      const resultText = enabled ? "全站服務已恢復" : "已開始全站施工";
      toast.push("success", `${resultText}${serviceResult.maintenanceHistoryRecorded === false ? "；維護歷史尚未寫入，請先套用 migration 0092。" : ""}`);
    } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); }
  }
  return <div className="space-y-4">
    <header><h1 className="text-xl font-bold sm:text-2xl">用量限制與功能總覽</h1><p className="text-xs text-muted sm:text-sm">每日額度、Pro 限制與功能開關都在這裡設定；數字改好後點一下其他地方（或按 Enter）就儲存，依下方生效日執行。</p></header>
    <Card title="用量限制狀態" subtitle="額度數字在下方各功能卡片設定；這裡只決定「從什麼時候開始算」。管理員帳號不受用量限制，要用學生帳號測試才會看到額度生效。">
      <div className="flex flex-wrap items-center gap-2">
        <span className={`rounded-full px-3 py-1 text-xs ${limitsActive ? "bg-teal-400/15 text-[#0B3D36]" : "bg-amber-400/15 text-[#92400e]"}`}>{limitsActive ? (effectiveFromRaw ? `🟢 生效中（自 ${formatTaipeiDateTime(effectiveFromRaw)} 起）` : "🟢 生效中（未設定生效日，立即生效）") : `🕐 尚未生效，預定自 ${effectiveFromRaw ? formatTaipeiDateTime(effectiveFromRaw) : ""} 起 — 在此之前不限量`}</span>
        <Badge tone="cyan">{limitedCount} 項有限制</Badge><Badge tone="muted">{unlimitedCount} 項不限量</Badge><Badge tone="gold">{proOnlyCount} 項僅 PRO</Badge><Badge tone="rose">{disabledCount} 項已停用</Badge>
      </div>
      <div className="mt-4 flex flex-wrap items-end gap-2">
        <Field label="用量限制生效日（台灣時間）" hint="留空代表不排程；設定未來時間後，在此之前不限量，時間一到自動開始"><Input type="datetime-local" value={effectiveInput} onChange={(event) => setEffectiveInput(event.target.value)} /></Field>
        <Button size="sm" loading={busy} onClick={() => void saveEffectiveFrom()}>儲存生效日</Button>
        <Button size="sm" variant="ghost" loading={busy} onClick={() => void clearEffectiveFrom()}>清除（立即生效）</Button>
      </div>
      {state.data?.myTotalAsPro ? (
        <div className="mt-4 rounded-2xl border border-[#1cb0f6]/25 bg-[#1cb0f6]/[0.06] p-4">
          <div className="flex items-center justify-between gap-2 text-sm">
            <span className="font-semibold">我的總用量（以 Pro 學生額度計算）</span>
            <span className="shrink-0 tabular-nums">{state.data.myTotalAsPro.used}/{state.data.myTotalAsPro.limit} · {state.data.myTotalAsPro.pct}%</span>
          </div>
          <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-[#f1f5f9]">
            <div className={`h-full rounded-full ${state.data.myTotalAsPro.pct >= 90 ? "bg-rose-400" : state.data.myTotalAsPro.pct >= 70 ? "bg-amber-300" : "bg-[#1cb0f6]"}`} style={{ width: `${state.data.myTotalAsPro.pct}%` }} />
          </div>
          <p className="mt-2 text-[11px] leading-4 text-muted">管理員帳號本身不受用量限制，所以選單與個人頁面沒有總用量進度條。這裡是你今天實際用了 {state.data.myTotalAsPro.count} 項有限額功能、對照 Pro 學生方案每日額度的總 %，用來確認總用量進度條有在運作。學生在自己的帳號選單、個人設定與分享頁面看到的就是這個進度條。</p>
        </div>
      ) : (
        <p className="mt-4 text-[11px] leading-4 text-muted">你今天還沒有使用任何有限額功能，所以還沒有總用量 % 可以顯示；使用任一功能後，這裡會出現你的總用量進度條（以 Pro 學生額度計算）。</p>
      )}
      <p className="mt-2 text-[11px] leading-4 text-muted">例如之前提過的 12/1：在這裡選 2026-12-01，到了那天用量限制自動開始；不用另外開關。想改天數的話直接改下方各功能的數字即可。</p>
    </Card>
    <Card title="全站服務總開關" subtitle="這是唯一的全站服務狀態來源；施工會在 server-side 擋住公開頁與學生端 App，不刪除 session、不清除 cookie，管理員仍可進入後台恢復。維護快捷中心也會同步這個開關。">
      <div className="flex flex-wrap items-center gap-3"><span className={`rounded-full px-3 py-1 text-xs ${service.data?.enabled !== false ? "bg-teal-400/15 text-[#0B3D36]" : "bg-orange-400/15 text-[#E85A4A]"}`}>{service.data?.enabled !== false ? "🟢 正常服務" : "🟠 施工中"}</span><Button size="sm" variant={isRestoring ? "primary" : "ghost"} disabled={!isRestoring} loading={busy} onClick={() => void saveService(true)}>🚀 立即恢復網站</Button><Button size="sm" variant="ghost" loading={busy} onClick={() => void saveService(false)}>{isRestoring ? "更新施工公告" : "開始施工"}</Button></div>
      <div className="mt-4">
        <p className="mb-1.5 text-xs font-semibold text-muted">快速帶入文案</p>
        <div className="flex flex-wrap gap-2">
          {MAINTENANCE_PRESETS.map((preset) => (
            <button key={preset.id} type="button" onClick={() => applyServicePreset(preset)} className="focus-ring rounded-full border border-[var(--line)] bg-white px-3 py-1.5 text-xs font-semibold text-[#0B3D36] transition hover:border-[#0E9F8A] hover:bg-[#D9F2EE]">{preset.label}</button>
          ))}
        </div>
        <p className="mt-1.5 text-[11px] leading-4 text-muted">{isRestoring ? "目前施工中：點一下帶入「恢復」文案，確認後按「立即恢復網站」；不需要填預計恢復時間。" : "目前正常服務：點一下帶入「開始施工」文案，確認後按「開始施工」。"}可再修改。</p>
      </div>
      <div className="mt-4 grid gap-3 sm:grid-cols-2">
        <Field label="公告類型"><Select value={maintenanceDraft.category} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, category: event.target.value as ServiceControl["category"] }))}><option value="maintenance">系統維護</option><option value="repair">系統修復</option><option value="major_release">重大版本更新</option></Select></Field>
        <Field label={isRestoring ? "恢復公告標題" : "施工標題"}><Input value={maintenanceDraft.title} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, title: event.target.value }))} /></Field>
        <Field label="封條文字"><Input value={maintenanceDraft.badgeText} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, badgeText: event.target.value }))} /></Field>
        {!isRestoring && <Field label="預計恢復時間（台灣時間）" hint="只在「開始施工」時使用"><Input type="datetime-local" value={maintenanceDraft.estimatedRecoveryAt} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, estimatedRecoveryAt: event.target.value }))} /></Field>}
        <Field label={isRestoring ? "恢復原因（原維護原因）" : "維護原因"}><Input value={maintenanceDraft.reason} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, reason: event.target.value }))} /></Field><Field label={isRestoring ? "恢復通知內容" : "自訂通知內容"}><Input value={maintenanceDraft.message} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, message: event.target.value }))} /></Field>
      </div>
      <Field label={isRestoring ? "恢復說明" : "施工說明"}><Textarea value={maintenanceDraft.description} onChange={(event) => setMaintenanceDraft((draft) => ({ ...draft, description: event.target.value }))} className="mt-1" /></Field>
      {service.data && <div className="mt-4 grid gap-1 rounded-2xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs text-muted sm:grid-cols-2"><span>開始時間：{service.data.startedAt ? formatTaipeiDateTime(service.data.startedAt) : "尚未施工"}</span><span>預計恢復（台灣時間）：{service.data.estimatedRecoveryAt ? formatTaipeiDateTime(service.data.estimatedRecoveryAt) : "未設定"}</span><span>最後修改管理員：{service.data.updatedByName ?? "—"}</span><span>最後修改時間：{service.data.updatedAt ? formatTaipeiDateTime(service.data.updatedAt) : "—"}</span></div>}
    </Card>
    <Card title="分類與功能總控" subtitle="關閉功能只會影響使用者端，不會刪除既有資料。">
      <div className="flex flex-wrap items-center gap-2"><Select value={category} onChange={(event) => setCategory(event.target.value)} className="!w-auto"><option>全部</option>{Object.keys(CATEGORY).map((item) => <option key={item}>{item}</option>)}</Select><Input value={query} onChange={(event) => setQuery(event.target.value)} placeholder="搜尋功能名稱…" className="!w-48" /><Button size="sm" variant="ghost" loading={busy} onClick={() => bulk(false)}>關閉目前分類</Button><Button size="sm" loading={busy} onClick={() => bulk(true)}>開啟目前分類</Button><Badge tone="cyan">顯示 {features.length} 項</Badge></div>
    </Card>
    {state.loading && <Card title="載入功能設定"><Skeleton lines={5} /></Card>}
    {state.error && <ErrorState message={state.error} onRetry={state.reload} />}
    <div className="grid gap-3 lg:grid-cols-2">{features.map((feature) => <Card key={feature.id} title={feature.label} subtitle={`${feature.category || categoryOf(feature.feature)} · ${feature.feature}`} action={<label className="flex items-center gap-2 text-xs"><input type="checkbox" checked={feature.enabled} onChange={(event) => void update(feature, { enabled: event.target.checked })} /> 啟用</label>}>
      <div className="mb-3 flex items-center gap-2 text-xs"><span className="text-muted">服務分類</span><Select value={feature.category || categoryOf(feature.feature)} onChange={(event) => void update(feature, { category: event.target.value })}>{Object.keys(CATEGORY).map((item) => <option key={item}>{item}</option>)}</Select></div>
      <div className="grid grid-cols-2 gap-2 text-xs"><label className="rounded-xl bg-[#f1f5f9] p-2">免費每日{feature.proOnly ? "（僅 PRO，不適用）" : ""}<LimitNumberInput value={feature.freeDailyLimit} min={-1} disabled={feature.proOnly} onCommit={(v) => void update(feature, { freeDailyLimit: v })} /></label><label className="rounded-xl bg-[#f1f5f9] p-2">PRO 每日<LimitNumberInput value={feature.proDailyLimit} min={-1} onCommit={(v) => void update(feature, { proDailyLimit: v })} /></label><label className="rounded-xl bg-[#f1f5f9] p-2">每月上限<LimitNumberInput value={feature.monthlyLimit} min={0} onCommit={(v) => void update(feature, { monthlyLimit: v })} /></label><label className="rounded-xl bg-[#f1f5f9] p-2">Nova 成本<LimitNumberInput value={feature.novaCost} min={0} onCommit={(v) => void update(feature, { novaCost: v })} /></label></div>
      <p className="mt-2 text-[11px] leading-4 text-muted">每日數量填 -1 即不限量；填 0 表示未開放。{feature.feature === "ai_solution_upload" ? "AI 解題每上傳一個圖片／PDF 檔案計 1 個額度，單次最多 30 個。" : "每月上限填 0 時依每日額度推算；每日不限量且月上限為 0 時不設月上限。"}</p>
      <p className="mt-1 text-[11px] leading-4 text-muted">{limitsActive ? `今日生效：免費 ${feature.proOnly ? "不開放（僅 PRO）" : feature.freeDailyLimit < 0 ? "不限量" : `${feature.freeDailyLimit} 次／日`} · PRO ${feature.proDailyLimit < 0 ? "不限量" : `${feature.proDailyLimit} 次／日`}${feature.monthlyLimit > 0 ? ` · 每月 ${feature.monthlyLimit} 次` : ""}` : `尚未生效：目前不限量（自 ${effectiveFromRaw ? formatTaipeiDateTime(effectiveFromRaw) : ""} 起）`}</p>
      <FeatureUsageLine summary={usageByFeature.get(feature.feature)} />
      <label className="mt-3 flex items-center gap-2 text-xs"><input type="checkbox" checked={feature.proOnly} onChange={(event) => void update(feature, { proOnly: event.target.checked })} /> 僅開放 PRO</label>
    </Card>)}</div>
  </div>;
}
