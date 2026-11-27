"use client";

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";
import { apiGet, apiPost, errorMessage, useApi } from "@/lib/api";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, Stat, useToast } from "@/components/ui";

type Block = { subject: string; minutes: number; focus: string; done: boolean };
type Plan = { id: string; planDate: string; totalMinutes: number; blocks: Block[]; rationale: string };
type Radar = { metrics: Array<{ key: string; label: string; value: number; evidence: string }>; weakest: { label: string; value: number; evidence: string } | null; dataSource: Record<string, number> };
type Material = { id: string; title: string; subject: string; kind: string; status: string; createdAt: string };
type Mode = "overview" | "create" | "today" | "calendar" | "analysis" | "materials" | "settings";

const tabs: Array<{ key: Mode; label: string; href: string }> = [
  { key: "overview", label: "總覽", href: "/study-plan" },
  { key: "create", label: "建立計畫", href: "/study-plan/create" },
  { key: "today", label: "今日任務", href: "/study-plan/today" },
  { key: "calendar", label: "排程日曆", href: "/study-plan/calendar" },
  { key: "analysis", label: "個人分析", href: "/study-plan/analysis" },
  { key: "materials", label: "專屬教材", href: "/study-plan/materials" },
  { key: "settings", label: "計畫設定", href: "/study-plan/settings" },
];

function Shell({ mode, children }: { mode: Mode; children: React.ReactNode }) {
  return <div className="relative isolate -mx-3 min-h-[calc(100vh-5rem)] overflow-hidden rounded-[2rem] bg-[#07101f] px-3 py-4 text-white sm:-mx-5 sm:px-5 sm:py-6 lg:-mx-8 lg:px-8">
    <div className="pointer-events-none absolute inset-0 -z-10 bg-[radial-gradient(circle_at_82%_10%,rgba(45,212,191,.16),transparent_28%),radial-gradient(circle_at_12%_28%,rgba(99,102,241,.2),transparent_30%),linear-gradient(145deg,#07101f,#101735_55%,#0a1727)]" />
    <header className="mx-auto max-w-7xl rounded-[2rem] border border-cyan-200/20 bg-white/[.055] p-5 shadow-[0_25px_80px_rgba(0,0,0,.28)] backdrop-blur-xl sm:p-8">
      <div className="flex flex-wrap items-start justify-between gap-5"><div><div className="flex items-center gap-2 text-[11px] font-bold uppercase tracking-[.24em] text-cyan-200"><span className="size-2 rounded-full bg-cyan-200 shadow-[0_0_12px_#67e8f9]" />Nova Plan</div><h1 className="mt-3 text-3xl font-black tracking-tight sm:text-5xl">你的專屬讀書規劃中心</h1><p className="mt-3 max-w-3xl text-sm leading-7 text-white/60">以你的真實學習紀錄、弱點、錯題、成績與教材狀態建立學習排程。這裡是獨立的個人學習空間，不與一般學習功能混排。</p></div><div className="rounded-2xl border border-amber-200/25 bg-amber-200/[.07] px-4 py-3 text-right"><p className="text-[10px] uppercase tracking-[.18em] text-amber-100/70">Private learning space</p><p className="mt-1 text-lg font-black text-amber-100">Nova Plan</p><p className="mt-1 text-[11px] text-white/45">個人化・可追蹤・可調整</p></div></div>
      <nav className="mt-6 flex gap-2 overflow-x-auto pb-1" aria-label="Nova Plan 專區導覽">{tabs.map((tab) => <Link key={tab.key} href={tab.href} className={`whitespace-nowrap rounded-xl border px-3 py-2 text-xs font-bold transition ${mode === tab.key ? "border-cyan-200/50 bg-cyan-200/15 text-cyan-100" : "border-white/10 bg-white/[.03] text-white/55 hover:bg-white/[.08]"}`}>{tab.label}</Link>)}</nav>
    </header><main className="mx-auto mt-5 max-w-7xl">{children}</main>
  </div>;
}

function usePlanData() {
  const plan = useApi<{ plan: Plan }>("/plan");
  const radar = useApi<Radar>("/learning/radar");
  const timeline = useApi<{ items: Array<{ id: string; title: string; subject: string; minutes: number; occurredAt: string }> }>("/learning/timeline?limit=30");
  const materials = useApi<{ materials: Material[] }>("/materials");
  const usage = useApi<{ usage: { activePlans: number; files: number; storageBytes: number; monthlyAnalyses: number }; limits: { activePlans: number; files: number; storageBytes: number; monthlyAnalyses: number }; isPro: boolean }>("/study-plan/usage");
  return { plan, radar, timeline, materials, usage };
}

export default function StudyPlanSection({ mode }: { mode: Mode }) {
  const toast = useToast();
  const { plan, radar, timeline, materials, usage } = usePlanData();
  const [busy, setBusy] = useState(false);
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().slice(0, 10));
  const [selectedPlan, setSelectedPlan] = useState<Plan | null>(null);
  const [selectedPlanLoading, setSelectedPlanLoading] = useState(false);
  const completed = plan.data?.plan.blocks.filter((block) => block.done).length ?? 0;
  const total = plan.data?.plan.blocks.length ?? 0;
  const completion = total ? Math.round((completed / total) * 100) : 0;
  const monthDays = useMemo(() => {
    const date = new Date(`${selectedDate}T00:00:00`);
    const first = new Date(date.getFullYear(), date.getMonth(), 1);
    const days = new Date(date.getFullYear(), date.getMonth() + 1, 0).getDate();
    return { label: `${date.getFullYear()} 年 ${date.getMonth() + 1} 月`, offset: first.getDay(), days };
  }, [selectedDate]);
  useEffect(() => {
    if (mode !== "calendar") return;
    let active = true;
    queueMicrotask(() => { if (active) setSelectedPlanLoading(true); });
    void apiGet<{ plan: Plan }>(`/plan?date=${encodeURIComponent(selectedDate)}`)
      .then((result) => { if (active) setSelectedPlan(result.plan); })
      .catch(() => { if (active) setSelectedPlan(null); })
      .finally(() => { if (active) setSelectedPlanLoading(false); });
    return () => { active = false; };
  }, [mode, selectedDate]);
  async function regenerate() { setBusy(true); try { await apiPost("/plan/regenerate", {}); await plan.reload(); toast.push("success", "已依照最新學習紀錄重新安排今日計畫"); } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); } }
  async function toggle(index: number, done: boolean) { setBusy(true); try { await apiPost("/plan/block-done", { index, done }); await plan.reload(); toast.push("success", done ? "任務已完成" : "任務已恢復待完成"); } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); } }
  const usageCard = <Card title="方案使用狀況" subtitle={usage.data?.isPro ? "Nova Pro 專屬額度" : "免費方案額度；限制由服務端驗證"} className="border-amber-200/15 bg-white/[.045]"><div className="grid gap-3 sm:grid-cols-4"><Stat label="啟用中計畫" value={usage.data ? `${usage.data.usage.activePlans}/${usage.data.limits.activePlans}` : "—"} tone="cyan" /><Stat label="教材數量" value={usage.data ? `${usage.data.usage.files}/${usage.data.limits.files}` : "—"} tone="violet" /><Stat label="教材容量" value={usage.data ? `${(usage.data.usage.storageBytes / 1024 / 1024).toFixed(1)} MB` : "—"} /><Stat label="本月 AI 分析" value={usage.data ? `${usage.data.usage.monthlyAnalyses}/${usage.data.limits.monthlyAnalyses}` : "—"} tone="gold" /></div></Card>;

  if (mode === "calendar") return <Shell mode={mode}><div className="grid gap-5 lg:grid-cols-[1.1fr_.9fr]"><Card title="排程日曆" subtitle="選擇日期查看該日計畫；資料由既有計畫引擎依學習紀錄建立。" className="border-cyan-200/15 bg-white/[.045]"><div className="mb-4 flex items-center justify-between"><Button onClick={() => setSelectedDate(new Date().toISOString().slice(0, 10))}>回到今天</Button><b>{monthDays.label}</b><span className="text-xs text-white/40">每日計畫</span></div><div className="grid grid-cols-7 gap-1 text-center text-xs text-white/45">{["日", "一", "二", "三", "四", "五", "六"].map((d) => <span key={d} className="py-2">{d}</span>)}{Array.from({ length: monthDays.offset }).map((_, i) => <span key={`empty-${i}`} />)}{Array.from({ length: monthDays.days }).map((_, i) => { const day = `${new Date(`${selectedDate}T00:00:00`).getFullYear()}-${String(new Date(`${selectedDate}T00:00:00`).getMonth() + 1).padStart(2, "0")}-${String(i + 1).padStart(2, "0")}`; const active = day === selectedDate; return <button key={day} onClick={() => setSelectedDate(day)} className={`min-h-12 rounded-xl border p-2 text-sm transition ${active ? "border-cyan-200/60 bg-cyan-200/15 text-cyan-100" : "border-white/[.06] bg-white/[.025] hover:bg-white/[.08]"}`}>{i + 1}{day === new Date().toISOString().slice(0, 10) && <span className="mx-auto mt-1 block size-1.5 rounded-full bg-amber-200" />}</button>; })}</div></Card><Card title={`選取日期：${selectedDate}`} subtitle="計畫資料以伺服器實際回傳為準。" className="border-violet-200/15 bg-white/[.045]">{selectedPlanLoading && <Skeleton lines={5} />}{!selectedPlanLoading && selectedPlan && <div className="space-y-3"><div className="rounded-2xl border border-amber-200/20 bg-amber-200/[.06] p-3"><b className="text-amber-100">{selectedPlan.totalMinutes} 分鐘</b><p className="mt-1 text-xs text-white/50">{selectedPlan.rationale}</p></div>{selectedPlan.blocks.map((block, index) => <div key={`${block.subject}-${index}`} className="flex items-center justify-between rounded-xl bg-white/[.04] p-3 text-sm"><span><b>{block.subject}</b><span className="ml-2 text-xs text-white/45">{block.focus}</span></span><Badge tone={block.done ? "green" : "cyan"}>{block.minutes} 分鐘</Badge></div>)}</div>}{!selectedPlanLoading && !selectedPlan && <EmptyState title="這天沒有計畫" hint="選擇其他日期，或回到建立計畫頁產生新的安排。" />}</Card></div></Shell>;

  if (mode === "analysis") return <Shell mode={mode}><div className="space-y-5">{usageCard}<div className="grid gap-5 lg:grid-cols-[1fr_.8fr]"><Card title="個人化學習雷達" subtitle="只顯示有實際學習紀錄支持的分析。" className="border-violet-200/15 bg-white/[.045]">{radar.loading && <Skeleton lines={5} />}{radar.error && <ErrorState message={radar.error} onRetry={radar.reload} />}{radar.data?.metrics.map((metric) => <div key={metric.key} className="mb-4"><div className="flex justify-between text-sm"><span>{metric.label}</span><b className="text-cyan-200">{metric.value}%</b></div><div className="mt-2 h-2 overflow-hidden rounded-full bg-white/10"><div className="h-full rounded-full bg-gradient-to-r from-cyan-300 to-emerald-300" style={{ width: `${metric.value}%` }} /></div><p className="mt-1 text-xs text-white/40">{metric.evidence}</p></div>)}</Card><Card title="分析資料來源" subtitle="Novi 不會把沒有紀錄的內容當成事實。" className="border-cyan-200/15 bg-white/[.045]"><div className="space-y-3">{Object.entries(radar.data?.dataSource ?? {}).map(([key, value]) => <div key={key} className="flex items-center justify-between rounded-xl bg-white/[.04] px-3 py-3 text-sm"><span>{key}</span><b className="text-cyan-100">{value}</b></div>)}{radar.data?.weakest && <div className="rounded-2xl border border-amber-200/20 bg-amber-200/[.06] p-4 text-sm leading-6 text-amber-50"><b>優先補強：{radar.data.weakest.label}</b><p className="mt-1 text-xs text-amber-100/60">{radar.data.weakest.evidence}</p></div>}</div></Card></div></div></Shell>;

  if (mode === "materials") return <Shell mode={mode}><div className="space-y-5">{usageCard}<Card title="專屬教材庫" subtitle="教材仍使用既有私有儲存、檔案處理與權限流程；本頁顯示真實資料。" className="border-cyan-200/15 bg-white/[.045]"><div className="space-y-2">{materials.loading && <Skeleton lines={6} />}{materials.error && <ErrorState message={materials.error} onRetry={materials.reload} />}{materials.data?.materials.map((material) => <div key={material.id} className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-white/[.08] bg-white/[.035] p-4"><div className="min-w-0"><p className="truncate font-bold">{material.title}</p><p className="mt-1 text-xs text-white/45">{material.subject}・{material.kind}・{new Date(material.createdAt).toLocaleDateString("zh-TW")}</p></div><Badge tone={material.status === "ready" ? "green" : material.status === "failed" ? "rose" : "cyan"}>{material.status}</Badge></div>)}{!materials.loading && !materials.data?.materials.length && <EmptyState title="尚未加入專屬教材" hint="回到總覽的素材庫上傳第一份教材。" />}</div></Card></div></Shell>;

  if (mode === "settings") return <Shell mode={mode}><div className="grid gap-5 lg:grid-cols-2"><Card title="計畫設定" subtitle="目前排程引擎會自動參考你的學習設定與真實紀錄。" className="border-cyan-200/15 bg-white/[.045]"><div className="space-y-3 text-sm leading-7 text-white/65"><div className="rounded-2xl bg-white/[.04] p-4"><b className="text-cyan-100">排程來源</b><p>成績趨勢、待複習錯題、近期考試、偏好科目與學習紀錄。</p></div><div className="rounded-2xl bg-white/[.04] p-4"><b className="text-cyan-100">會員限制</b><p>計畫數量、教材數量、容量與 AI 分析次數由後台設定並由服務端驗證。</p></div><div className="rounded-2xl bg-white/[.04] p-4"><b className="text-cyan-100">資料控制</b><p>刪除教材會依既有教材 API 移除私有物件與資料；學習計畫則保留學習紀錄以維持分析連續性。</p></div></div></Card><Card title="下一步調整" subtitle="這些設定需要新增資料模型後才會寫入，避免目前用假資料模擬。" className="border-violet-200/15 bg-white/[.045]"><EmptyState title="個人排程偏好正在準備" hint="目前已先完成真實資料分析與方案 enforcement；自訂時段、休息日與優先科目將在下一個資料模型版本加入。" /></Card></div></Shell>;

  if (mode === "create") return <Shell mode={mode}><Card title="建立你的 Nova Plan" subtitle="目前建立流程會使用既有真實學習資料立即產生今日計畫，不會填入假資料。" className="border-cyan-200/15 bg-white/[.045]"><div className="grid gap-5 lg:grid-cols-[1fr_280px]"><div className="space-y-4 text-sm leading-7 text-white/65"><div className="rounded-2xl border border-cyan-200/20 bg-cyan-200/[.06] p-4"><b className="text-cyan-100">系統會分析</b><p>你的成績趨勢、錯題、近期考試、偏好科目與學習紀錄，並將最需要投入的科目分配到今天。</p></div><div className="rounded-2xl border border-white/[.08] bg-white/[.035] p-4"><b className="text-white">不會做的事情</b><p>不會捏造學習紀錄、不會把沒有資料的科目標成弱點，也不會繞過會員方案限制。</p></div><Button onClick={() => void regenerate()} loading={busy}>依最新資料建立／更新今日計畫</Button></div><div className="rounded-2xl border border-amber-200/20 bg-amber-200/[.06] p-5"><p className="text-xs text-amber-100/60">目前計畫</p><p className="mt-2 text-3xl font-black text-amber-100">{plan.data?.plan.totalMinutes ?? "—"}<span className="ml-1 text-sm font-normal">分鐘</span></p><p className="mt-2 text-xs text-white/45">{plan.data?.plan.planDate ?? "尚未載入"}</p></div></div></Card></Shell>;

  if (mode === "today") return <Shell mode={mode}><div className="space-y-5"><div className="flex flex-wrap items-center justify-between gap-3"><div><p className="text-xs uppercase tracking-[.2em] text-cyan-200">Today focus</p><h2 className="mt-1 text-2xl font-black">今日專屬任務</h2></div><Button onClick={() => void regenerate()} loading={busy}>重新規劃</Button></div><Card title={plan.data?.plan.rationale ?? "正在載入今日計畫"} className="border-cyan-200/15 bg-white/[.045]"><div className="space-y-3">{plan.loading && <Skeleton lines={5} />}{plan.error && <ErrorState message={plan.error} onRetry={plan.reload} />}{plan.data?.plan.blocks.map((block, index) => <button key={`${block.subject}-${index}`} onClick={() => void toggle(index, !block.done)} disabled={busy} className={`flex w-full items-center gap-3 rounded-2xl border p-4 text-left transition ${block.done ? "border-emerald-300/25 bg-emerald-300/[.07] opacity-70" : "border-white/[.09] bg-white/[.035] hover:border-cyan-200/35"}`}><span className="grid size-10 shrink-0 place-items-center rounded-xl bg-gradient-to-br from-cyan-200 to-blue-600 font-black text-slate-950">{block.done ? "✓" : "✦"}</span><span className="min-w-0 flex-1"><b className={block.done ? "line-through" : ""}>{block.subject}</b><span className="mt-1 block text-xs text-white/45">{block.focus}</span></span><Badge tone={block.done ? "green" : "cyan"}>{block.minutes} 分鐘</Badge></button>)}{!plan.loading && !plan.data?.plan.blocks.length && <EmptyState title="今天還沒有安排" hint="按重新規劃，系統會依照真實紀錄建立任務。" />}</div></Card></div></Shell>;

  return <Shell mode="overview"><div className="space-y-5"><div className="grid grid-cols-2 gap-3 sm:grid-cols-4"><Stat label="今日完成" value={`${completed}/${total}`} tone="cyan" /><Stat label="完成率" value={`${completion}%`} tone="violet" /><Stat label="學習紀錄" value={radar.data?.dataSource.learningEvents ?? "—"} /><Stat label="教材數量" value={materials.data?.materials.length ?? "—"} tone="gold" /></div>{usageCard}<div className="grid gap-5 lg:grid-cols-[1.1fr_.9fr]"><Card title="最近學習脈絡" subtitle="Nova Plan 會用這些真實紀錄調整後續安排。" className="border-violet-200/15 bg-white/[.045]"><div className="space-y-1">{timeline.loading && <Skeleton lines={5} />}{timeline.data?.items.slice(0, 8).map((item) => <div key={item.id} className="flex gap-3 border-b border-white/[.07] py-3 last:border-0"><span className="mt-1 size-2 shrink-0 rounded-full bg-violet-300" /><div className="min-w-0 flex-1"><p className="truncate text-sm font-semibold">{item.title}</p><p className="mt-1 text-xs text-white/40">{item.subject}・{item.minutes} 分鐘・{new Date(item.occurredAt).toLocaleDateString("zh-TW")}</p></div></div>)}{!timeline.loading && !timeline.data?.items.length && <EmptyState title="累積學習後會出現脈絡" hint="完成單字、錯題、閱讀或專注活動即可。" />}</div></Card><Card title="快速開始" subtitle="不需要一次完成所有事情。" className="border-cyan-200/15 bg-white/[.045]"><div className="grid gap-3 sm:grid-cols-2">{tabs.slice(1).map((tab) => <Link key={tab.key} href={tab.href} className="rounded-2xl border border-white/[.08] bg-white/[.035] p-4 transition hover:border-cyan-200/35 hover:bg-cyan-200/[.06]"><b>{tab.label}</b><p className="mt-1 text-xs leading-5 text-white/45">查看 Nova Plan 的{tab.label}功能</p></Link>)}</div></Card></div></div></Shell>;
}
