"use client";

import { formatTaipeiDate, formatTaipeiDateTime, formatTaipeiDateTimeInput, parseTaipeiDateTimeInput } from "@/lib/date-time";
import { useEffect, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { upload } from "@vercel/blob/client";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Stat, Tabs, Textarea, useToast } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { apiDelete, apiGet, apiPatch, apiPost, apiPut, errorMessage, useApi } from "@/lib/api";

const DEFAULT_ACTIVITY_START = formatTaipeiDateTimeInput(new Date());
const DEFAULT_ACTIVITY_END = formatTaipeiDateTimeInput(new Date(Date.now() + 7 * 86400000));
function formatEta(seconds: number) {
  if (!seconds || seconds < 1) return "計算中…";
  if (seconds < 60) return `約 ${seconds} 秒`;
  const minutes = Math.ceil(seconds / 60);
  return minutes < 60 ? `約 ${minutes} 分鐘` : `約 ${Math.floor(minutes / 60)} 小時 ${minutes % 60} 分鐘`;
}
function formatDuration(seconds: number) {
  if (!seconds || seconds < 1) return "不到 1 秒";
  if (seconds < 60) return `${seconds} 秒`;
  return `${Math.floor(seconds / 60)} 分 ${seconds % 60} 秒`;
}
const FEATURE_GUIDE: Record<string, string> = {
  ai_chat: "Novi AI 對話與學習解題",
  question_generation: "產生練習題與學習素材",
};
const EMPTY_ANN_FORM = { title: "", body: "", link: "/dashboard", targetFeature: "all", category: "general", announcementType: "general", importance: "normal", tags: "", audience: "all", audienceIds: "", pinned: false, marquee: false, notify: true, push: false, email: false, showHome: false, showPwa: false, ctaLabel: "", ctaUrl: "", image: "", status: "draft", startsAt: "", endsAt: "" };
const COUPON_KINDS: Record<string, { label: string; unit: string; defaultValue: number }> = {
  nova: { label: "Nova", unit: "Nova 數量", defaultValue: 100 },
  xp: { label: "XP", unit: "XP 數量", defaultValue: 100 },
  pro: { label: "Nova Pro 天數", unit: "Pro 天數（天）", defaultValue: 7 },
};
const AI_STRATEGY_HINT: Record<string, string> = {
  direct: "直接給答案：提示程度不適用，允許直接答案固定開啟。",
  guided: "引導式：用提示程度控制引導深度，可決定是否允許直接答案。",
  teaching: "教學模式：完整講解觀念，提示程度與詳細解析都適用。",
  exam: "考試模式：後端強制禁止直接揭露答案（勾選無效），只給不含答案的提示。",
  structured: "結構化：依固定格式解析，提示程度與詳細解析都適用。",
  custom: "自訂：以下方「自訂政策」文字為主，未填寫時等於沒有額外政策。",
};
async function prepareQuestionFile(file: File) {
  if (!file.type.startsWith("image/") || file.size <= 3 * 1024 * 1024 || typeof createImageBitmap === "undefined") return file;
  try {
    const bitmap = await createImageBitmap(file);
    const scale = Math.min(1, 2600 / Math.max(bitmap.width, bitmap.height));
    if (scale === 1) { bitmap.close(); return file; }
    const canvas = document.createElement("canvas");
    canvas.width = Math.round(bitmap.width * scale); canvas.height = Math.round(bitmap.height * scale);
    canvas.getContext("2d")?.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
    bitmap.close();
    const blob = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/webp", 0.92));
    return blob ? new File([blob], file.name.replace(/\.[^.]+$/, ".webp"), { type: "image/webp", lastModified: file.lastModified }) : file;
  } catch { return file; }
}

async function uploadQuestionFiles(files: File[], uploadOne: (file: File) => Promise<void>, concurrency = 3) {
  let cursor = 0;
  const worker = async () => { while (cursor < files.length) { const index = cursor; cursor += 1; await uploadOne(await prepareQuestionFile(files[index])); } };
  await Promise.all(Array.from({ length: Math.min(concurrency, files.length) }, () => worker()));
}

type Provider = {
  provider: string;
  priority: number;
  model: string;
  configured: boolean;
  enabled: boolean;
  requests: number;
  success: number;
  failure: number;
  inputTokens: number;
  outputTokens: number;
  avgLatencyMs: number;
  fallbacks: number;
  lastSuccessAt: string | null;
  lastFailureAt: string | null;
  lastFailureCategory: string;
  cooldownUntil: string | null;
  estimatedCostUsd: number;
  inputRatePerMillion: number;
  outputRatePerMillion: number;
};

export function AdminOpsPage({ initialTab = "ai", standalone = false }: { initialTab?: string; standalone?: boolean }) {
  const toast = useToast();
  const router = useRouter();
  const searchParams = useSearchParams();
  // 獨立模式（從側邊欄直接點進來）：只顯示這一個分頁，不顯示上面三組分類卡片；
  // 分頁內的跳轉改走專屬路由，側邊欄才不會亮錯。
  const [tab, setTab] = useState(() => (standalone ? initialTab : searchParams.get("tab") || initialTab));
  const goTab = (key: string) => {
    if (!standalone) { setTab(key); return; }
    const routes: Record<string, string> = { ai: "/admin/ai", coupon: "/admin/coupons", promo: "/admin/promo" };
    router.push(routes[key] ?? `/admin/ops?tab=${key}`);
  };
  const [bankFilters, setBankFilters] = useState({ q: "", subject: "", bankCategory: "", type: "", difficulty: "", level: "", origin: "", bankId: "" });
  const [bankPage, setBankPage] = useState(1);
  const changeBankFilters = (patch: Partial<typeof bankFilters>) => {
    setBankFilters((current) => ({ ...current, ...patch }));
    setBankPage(1);
  };
  const bankQueryParams = new URLSearchParams(Object.entries(bankFilters).filter(([, value]) => value.trim()).map(([key, value]) => [key, value]));
  bankQueryParams.set("limit", "100");
  bankQueryParams.set("offset", String((bankPage - 1) * 100));
  const bankQuery = bankQueryParams.toString();
  const ai = useApi<{ providers: Provider[]; failures: Array<{ id: string; provider: string; feature: string; failureCategory: string; createdAt: string }>; byFeature: Array<{ feature: string; c: number; ok: number }>; configured: boolean }>(
    "/admin/ai/health",
  );
  const policies = useApi<{ policies: Array<{ id: string; feature: string; strategy: string; allowDirectAnswer: boolean; requireDetailedAnalysis: boolean; allowWebSearch: boolean; maxHintLevel: number; systemPolicy: string; version: number; enabled: boolean; proOnly: boolean }> }>("/admin/ai/policies");
  const features = useApi<{ features: Array<{ id: string; feature: string; label: string; enabled: boolean; proOnly: boolean; freeDailyLimit: number; proDailyLimit: number; monthlyLimit: number; novaCost: number }> }>("/admin/features");
  const anns = useApi<{ announcements: Array<{ id: string; title: string; body: string; link: string; audience: string; pinned: boolean; marquee: boolean; startsAt: string; endsAt: string | null; targetFeature: string; status: string }> }>("/admin/announcements");
  const liveAnns = useApi<{ announcements: Array<{ id: string; title: string; body: string; link: string; pinned: boolean }> }>("/announcements");
  const announcementTemplates = useApi<{ templates: Array<{ id: string; name: string; title: string; body: string; announcementType: string; icon: string; ctaLabel: string; ctaUrl: string; defaultSettings: Record<string, unknown> }> }>("/admin/announcement-templates");
  const coupons = useApi<{ coupons: Array<{ id: string; code: string; kind: string; value: number; maxRedemptions: number; redeemedCount: number; enabled: boolean; endsAt: string | null }> }>("/admin/coupons");
  const bank = useApi<{ questions: Array<{ id: string; subject: string; topic: string; bankCategory: string; sourceLabel: string; bankId: string | null; origin: string; type: string; stem: string; level: string; difficulty: string; appearedCount: number }>; total: number }>(`/admin/questions${bankQuery ? `?${bankQuery}` : ""}`, [bankQuery]);
  const questionBanks = useApi<{ banks: Array<{ bank: { id: string; name: string; subject: string; bankKind: string; status: string }; questionCount: number }> }>("/admin/question-banks");
  const usage = useApi<{ usage: Array<{ feature: string; total: number; users: number }> }>("/admin/usage");
  const intelligenceReports = useApi<{ reports: Array<{ report: { id: string; feature: string; contentType: string; reason: string; details: string; status: string; createdAt: string }; userName: string; userEmail: string }> }>("/admin/ai/content-reports");
  const platformSettings = useApi<{ settings: Array<{ key: string; value: Record<string, unknown> }> }>("/admin/settings");

  const [annOpen, setAnnOpen] = useState(false);
  const [selectedAnnouncementTemplate, setSelectedAnnouncementTemplate] = useState("");
  const [annForm, setAnnForm] = useState({ ...EMPTY_ANN_FORM });
  const [pushForm, setPushForm] = useState({ title: "🐦 Novi 測試提醒", message: "你再不來複習，我就要拿望遠鏡找你啦 🔭", link: "/dashboard", audience: "all" });
  const [pushResult, setPushResult] = useState<{ targets: number; subscribedUsers: number; pushAttempted: number; pushFailed: number; notified: number; pushSent: number; configured: boolean } | null>(null);
  const [couponForm, setCouponForm] = useState({ code: "", kind: "nova", value: 100, maxRedemptions: 50, endsAt: "" });
  const [pushTemplate, setPushTemplate] = useState("custom");
  const setPushField = (patch: Partial<typeof pushForm>) => { setPushTemplate("custom"); setPushForm((current) => ({ ...current, ...patch })); };
  const [importJson, setImportJson] = useState("");
  const [importResult, setImportResult] = useState<Record<string, unknown> | null>(null);
  const [jsonPreview, setJsonPreview] = useState<{ previews: Array<Record<string, unknown>>; summary: { total: number; ready: number; warnings: number; errors: number; duplicates: number }; issues: Array<Record<string, unknown>> } | null>(null);
  const [aiGenForm, setAiGenForm] = useState({ subject: "數學", educationLevel: "junior", grade: "", chapter: "", topic: "", types: "single", count: 10, difficulty: "normal", prompt: "", referenceText: "" });
  const [expertSettings, setExpertSettings] = useState({ sourceStrictness: "strict", requireAnswerVerification: true, requireExplanation: true, avoidDuplicates: true, avoidSensitiveContent: true, bloomLevel: "understand", cognitiveSkills: ["concept", "application"], distractorStrategy: "plausible", scenarioStyle: "balanced", language: "zh-TW", temperature: 0.2, qualityThreshold: 80, maxRetries: 1, outputFormat: "structured", referencePriority: "reference_only" });
  const [logoWatermark, setLogoWatermark] = useState({ enabled: true, freeMembers: true, proMembers: false, scope: ["ai-images", "pdf-exports", "docx-exports", "xlsx-exports"] });
  const [aiGenFile, setAiGenFile] = useState<File | null>(null);
  const [aiGenResult, setAiGenResult] = useState<{ drafts: Array<Record<string, unknown>>; summary: Record<string, number> } | null>(null);
  const [bankUploadBusy, setBankUploadBusy] = useState(false);
  const [vocabBankBusy, setVocabBankBusy] = useState(false);
  const [dedupeBusy, setDedupeBusy] = useState(false);
  const [bankImportMode, setBankImportMode] = useState<"manual" | "auto">("manual");
  const [pendingBankFiles, setPendingBankFiles] = useState<File[]>([]);
  const [autoMetadata, setAutoMetadata] = useState<{ name: string; category: string; subject: string; type: string; level: string } | null>(null);
  const [bankUploadMeta, setBankUploadMeta] = useState({ category: "綜合題庫", source: "線上上傳題目檔案", target: "general" });
  const [selectedQuestionBankId, setSelectedQuestionBankId] = useState("");
  const [newQuestionBankName, setNewQuestionBankName] = useState("");
  const [newQuestionBankKind, setNewQuestionBankKind] = useState<"exclusive" | "challenge">("exclusive");
  const [importJob, setImportJob] = useState<{ id: string; status: string; progress: number; processedFiles: number; totalFiles: number; analysisTotalChunks: number; analysisProcessedChunks: number; estimatedSecondsRemaining: number; analysisElapsedSeconds: number; acceptedQuestions: number; duplicateQuestions: number; totalQuestions: number; preview: Array<Record<string, unknown>>; errorMessage: string } | null>(null);
  useEffect(() => {
    const value = platformSettings.data?.settings.find((item) => item.key === "ai_logo_watermark")?.value;
    // This effect hydrates local form state from the persisted admin setting.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (value && typeof value.enabled === "boolean") setLogoWatermark({ enabled: value.enabled, freeMembers: value.freeMembers !== false, proMembers: false, scope: Array.isArray(value.scope) ? value.scope.filter((item): item is string => typeof item === "string") : ["ai-images", "pdf-exports", "docx-exports", "xlsx-exports"] });
  }, [platformSettings.data]);
  async function patchImportItem(indexes: number[], payload: Record<string, unknown>) {
    if (!importJob) return;
    try {
      const result = await apiPatch<{ job: typeof importJob }>(`/admin/question-imports/${importJob.id}/items`, { indexes, ...payload });
      setImportJob({ ...result.job, id: importJob.id, progress: importJob.progress });
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function watchImport(jobId: string, auto = false) {
    for (let attempt = 0; attempt < 900; attempt += 1) {
      const next = await apiGet<{ id: string; status: string; progress: number; processedFiles: number; totalFiles: number; analysisTotalChunks: number; analysisProcessedChunks: number; estimatedSecondsRemaining: number; analysisElapsedSeconds: number; acceptedQuestions: number; duplicateQuestions: number; totalQuestions: number; preview: Array<Record<string, unknown>>; errorMessage: string }>(`/admin/question-imports/${jobId}`);
      setImportJob({ ...next, id: jobId });
      if (["ready", "failed", "confirmed"].includes(next.status)) {
        if (auto && next.status === "ready" && next.preview.length) {
          try {
            const result = await apiPost<{ metadata: { name: string; category: string; subject: string; type: string; level: string } }>(`/admin/question-imports/${jobId}/auto-metadata`, {});
            setAutoMetadata(result.metadata);
          } catch (error) { toast.push("error", `自動命名失敗：${errorMessage(error)}`); }
        }
        return;
      }
      await new Promise((resolve) => setTimeout(resolve, 2000));
    }
  }


  async function startBankImport(files: File[], mode: "manual" | "auto") {
    if (!files.length || bankUploadBusy) return;
    setBankUploadBusy(true); setAutoMetadata(null);
    try {
      const category = mode === "auto" ? "自動分析待分類" : bankUploadMeta.category;
      const source = mode === "auto" ? files.map((file) => file.name).join("、").slice(0, 120) : bankUploadMeta.source;
      const created = await apiPost<{ jobId: string }>("/admin/question-imports", { totalFiles: files.length, bankCategory: category, sourceLabel: source, targetBank: selectedQuestionBankId ? "exclusive" : bankUploadMeta.target, questionBankId: selectedQuestionBankId || null });
      setImportJob({ id: created.jobId, status: "uploading", progress: 0, processedFiles: 0, totalFiles: files.length, analysisTotalChunks: 0, analysisProcessedChunks: 0, estimatedSecondsRemaining: 0, analysisElapsedSeconds: 0, acceptedQuestions: 0, duplicateQuestions: 0, totalQuestions: 0, preview: [], errorMessage: "" });
      await uploadQuestionFiles(files, async (file) => { await upload(file.name, file, { access: "private", handleUploadUrl: "/api/blob/question-bank-upload", clientPayload: JSON.stringify({ jobId: created.jobId, bankCategory: category, sourceLabel: source, subjectHint: "auto", questionBankId: selectedQuestionBankId || null }), multipart: file.size > 5 * 1024 * 1024 }); });
      setPendingBankFiles([]); toast.push("success", "檔案已上傳，開始分析題目內容"); void watchImport(created.jobId, mode === "auto");
    } catch (err) { toast.push("error", errorMessage(err)); } finally { setBankUploadBusy(false); }
  }
  function applyAnnouncementTemplate(preset: { title: string; body: string; announcementType: string; ctaLabel: string; ctaUrl: string; defaultSettings: Record<string, unknown> }) {
    // 從空白表單開始套用，避免上一則公告的對象／標籤／時間等欄位殘留。
    const settings = preset.defaultSettings ?? {};
    const text = (key: string) => (typeof settings[key] === "string" ? (settings[key] as string) : undefined);
    const flag = (key: string) => (typeof settings[key] === "boolean" ? (settings[key] as boolean) : undefined);
    setAnnForm({
      ...EMPTY_ANN_FORM,
      title: preset.title, body: preset.body,
      link: preset.ctaUrl || EMPTY_ANN_FORM.link,
      announcementType: preset.announcementType, ctaLabel: preset.ctaLabel, ctaUrl: preset.ctaUrl,
      category: text("category") ?? EMPTY_ANN_FORM.category,
      importance: text("importance") ?? EMPTY_ANN_FORM.importance,
      audience: ["all", "pro", "users", "group"].includes(text("audience") ?? "") ? text("audience")! : EMPTY_ANN_FORM.audience,
      targetFeature: text("targetFeature") ?? EMPTY_ANN_FORM.targetFeature,
      tags: text("tags") ?? "",
      pinned: flag("pinned") ?? false, marquee: flag("marquee") ?? false,
      notify: flag("notify") ?? true, push: flag("push") ?? false, email: flag("email") ?? false,
      showHome: flag("showHome") ?? false, showPwa: flag("showPwa") ?? false,
      status: "draft",
    });
    setAnnOpen(true);
  }
  async function saveAnnouncement() {
    try {
      const status = annForm.status;
      const startsAt = annForm.startsAt ? parseTaipeiDateTimeInput(annForm.startsAt) : undefined;
      const endsAt = annForm.endsAt ? parseTaipeiDateTimeInput(annForm.endsAt) : null;
      if (annForm.startsAt && !startsAt || annForm.endsAt && !endsAt) { toast.push("error", "請輸入有效的台灣時間公告起訖時間"); return; }
      if (startsAt && endsAt && Date.parse(startsAt) >= Date.parse(endsAt)) { toast.push("error", "公告結束時間必須晚於開始時間"); return; }
      if (status === "scheduled" && (!startsAt || Date.parse(startsAt) <= Date.now())) { toast.push("error", "已排程公告必須設定未來的開始時間"); return; }
      if (status === "published" && startsAt && Date.parse(startsAt) > Date.now()) { toast.push("error", "開始時間在未來時請改選「已排程」，或清除開始時間立即發布"); return; }
      const audienceIds = annForm.audienceIds.split(/[\s,，]+/).map((item) => item.trim()).filter(Boolean);
      if ((annForm.audience === "users" || annForm.audience === "group") && !audienceIds.length) { toast.push("error", annForm.audience === "users" ? "指定使用者時請填入至少一位使用者 ID" : "指定群組時請填入至少一個群組 ID"); return; }
      if (audienceIds.some((id) => !/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id))) { toast.push("error", "使用者／群組 ID 格式不正確（需為 UUID，一行一個或以逗號分隔）"); return; }
      const { audienceIds: _audienceIdsText, ...annPayload } = annForm;
      const res = await apiPost<{ notified: number; scheduled: boolean }>("/admin/announcements", { ...annPayload, audienceIds, status, startsAt, endsAt });
      toast.push("success", status === "draft" ? "公告草稿已儲存；尚未顯示給學生" : status === "scheduled" ? "公告已排程，開始時間到達後自動發布" : status === "archived" ? "公告已封存，不會顯示給學生" : `公告已發布，通知 ${res.notified} 位學生`);
      setAnnOpen(false);
      await anns.reload();
    } catch (err) { toast.push("error", errorMessage(err)); }
  }
  return (
    <div className="space-y-4">
      {!standalone && (
        <>
          <div className="rounded-2xl border border-[#1cb0f6]/20 bg-[#E3F3FB] p-4">
            <p className="text-sm font-semibold">管理中心</p>
            <p className="mt-1 text-xs leading-5 text-muted">請先依照目的選擇分類，再調整該分類內的設定。涉及使用權限的項目，請到「功能與權限」逐項決定是否需要 Pro、每日額度，以及每次是否支付 Nova。</p>
          </div>
          <div className="grid gap-3 lg:grid-cols-3">
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#1cb0f6]">系統與權限</p><Tabs tabs={[{ key: "ai", label: "AI 服務", icon: <SymbolIcon name="nova" size={15} /> }, { key: "features", label: "功能與權限", icon: <SymbolIcon name="settings" size={15} /> }]} active={tab} onChange={setTab} /></div>
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#8b5cf6]">內容與營運</p><Tabs tabs={[{ key: "ann", label: "公告", icon: <SymbolIcon name="report" size={15} /> }]} active={tab} onChange={setTab} /></div>
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#B45309]">優惠與獎勵</p><Tabs tabs={[{ key: "promo", label: "促銷總覽", icon: <SymbolIcon name="spark" size={15} /> }, { key: "coupon", label: "優惠碼", icon: <SymbolIcon name="badge" size={15} /> }]} active={tab} onChange={setTab} /></div>
          </div>
        </>
      )}

      {tab === "promo" && (
        <Card title="◇ 優惠碼總覽" subtitle="快速掌握優惠碼使用狀況，並直接跳到優惠碼管理。">
          <div className="grid gap-3 sm:grid-cols-3">
            <Stat label="優惠碼總數" value={coupons.data?.coupons.length ?? 0} tone="cyan" />
            <Stat label="啟用優惠碼" value={coupons.data?.coupons.filter((c) => c.enabled).length ?? 0} tone="gold" />
            <Stat label="累計兌換次數" value={coupons.data?.coupons.reduce((sum, c) => sum + c.redeemedCount, 0) ?? 0} />
          </div>
          <div className="mt-4 glass-soft p-4"><div className="flex items-center justify-between gap-2"><div><p className="font-semibold">優惠碼使用狀況</p><p className="mt-1 text-xs text-muted">集中查看啟用狀態、使用上限與剩餘額度。</p></div><Button size="sm" variant="ghost" onClick={() => goTab("coupon")}>管理優惠碼</Button></div><div className="mt-3 space-y-2">{coupons.data?.coupons.slice(0, 5).map((c) => <div key={c.id} className="flex items-center justify-between gap-3 rounded-xl border border-[var(--line)] px-3 py-2 text-xs"><span className="font-mono">{c.code}</span><span className="text-muted">{c.redeemedCount}/{c.maxRedemptions}・{c.enabled ? "啟用" : "停用"}</span></div>)}{!coupons.data?.coupons.length && <p className="text-xs text-muted">目前沒有優惠碼。</p>}</div></div>
        </Card>
      )}

      {tab === "ai" && (
        <>
          <Card
            title="✦ Gemini API Health"
            subtitle="資料只在首次進入或你手動重新整理時更新；各 API slot 的用量、成功率、fallback 與冷卻狀態"
            action={
              <Button size="sm" variant="ghost" onClick={() => ai.reload()} disabled={ai.loading}>
                {ai.loading ? "更新中…" : "重新整理"}
              </Button>
            }
          >
            {ai.loading && <Skeleton lines={4} />}
            {ai.error && <ErrorState message={ai.error} onRetry={ai.reload} />}
            {!ai.data?.configured && <p className="mb-2 rounded-xl border border-amber-400/30 bg-amber-400/10 px-3 py-2 text-xs text-[#92400e]">尚未設定任何 AI API Key，AI 功能將回傳明確錯誤。</p>}
            <div className="overflow-x-auto scroll-thin">
              <table className="w-full min-w-[900px] text-xs">
                <thead>
                  <tr className="text-left text-muted">
                    <th className="pb-2">優先</th>
                    <th className="pb-2">Provider / API Slot / Model</th>
                    <th className="pb-2 text-right">本月請求</th>
                    <th className="pb-2 text-right">成功/失敗</th>
                    <th className="pb-2 text-right">Token 進/出</th>
                    <th className="pb-2 text-right">平均延遲</th>
                    <th className="pb-2 text-right">Fallback</th>
                    <th className="pb-2">最近狀態</th>
                    <th className="pb-2 text-right">估算成本</th>
                    <th className="pb-2"></th>
                  </tr>
                </thead>
                <tbody>
                  {ai.data?.providers.map((p) => (
                    <tr key={p.provider} className="border-t border-[var(--line)]">
                      <td className="py-2">{p.priority}</td>
                      <td className="py-2">
                        <div className="flex items-center gap-1.5">
                          <span className="font-medium">{p.provider.startsWith("gemini_") ? `Gemini API ${p.provider.slice("gemini_".length)}` : p.provider}</span>
                          <Badge tone={p.configured ? (p.enabled ? "green" : "muted") : "rose"}>{p.configured ? (p.enabled ? "啟用" : "停用") : "未設定"}</Badge>
                        </div>
                        <span className="text-muted">{p.model}</span>
                      </td>
                      <td className="py-2 text-right tabular-nums">{p.requests}</td>
                      <td className="py-2 text-right tabular-nums">
                        {p.success}/{p.failure}
                      </td>
                      <td className="py-2 text-right tabular-nums">
                        {p.inputTokens}/{p.outputTokens}
                      </td>
                      <td className="py-2 text-right tabular-nums">{p.avgLatencyMs}ms</td>
                      <td className="py-2 text-right tabular-nums">{p.fallbacks}</td>
                      <td className="py-2 text-[11px] text-muted">
                        {p.lastSuccessAt && <div><span className="text-[#1cb0f6]">●</span> {formatTaipeiDateTime(p.lastSuccessAt)}</div>}
                        {p.lastFailureAt && <div><span className="text-[#C92A2E]">●</span> {p.lastFailureCategory}</div>}
                        {p.cooldownUntil && new Date(p.cooldownUntil) > new Date() && <div className="text-[#C92A2E]">冷卻至 {formatTaipeiDateTime(p.cooldownUntil)}</div>}
                      </td>
                      <td className="py-2 text-right tabular-nums">${p.estimatedCostUsd}</td>
                      <td className="py-2 text-right">
                        <div className="flex flex-col items-end gap-1">
                          <button
                            className="underline"
                            onClick={async () => {
                              await apiPatch(`/admin/ai/providers/${p.provider}`, { enabled: !p.enabled });
                              await ai.reload();
                            }}
                          >
                            {p.enabled ? "停用" : "啟用"}
                          </button>
                          {p.cooldownUntil && new Date(p.cooldownUntil) > new Date() && (
                            <button
                              className="underline"
                              onClick={async () => {
                                await apiPatch(`/admin/ai/providers/${p.provider}`, { clearCooldown: true });
                                toast.push("success", "已清除冷卻");
                                await ai.reload();
                              }}
                            >
                              清除冷卻
                            </button>
                          )}
                          <button
                            className="underline"
                            onClick={async () => {
                              const rate = prompt("輸入 input 費率（USD / 1M tokens）", String(p.inputRatePerMillion));
                              if (rate === null) return;
                              const out = prompt("輸入 output 費率（USD / 1M tokens）", String(p.outputRatePerMillion));
                              await apiPatch(`/admin/ai/providers/${p.provider}`, { inputRatePerMillion: Number(rate), outputRatePerMillion: Number(out) });
                              await ai.reload();
                            }}
                          >
                            設定費率
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </Card>

          <Card title="⚙ AI 行為政策中心" subtitle="每個功能獨立控制回答策略；儲存後只影響新的 AI request，並保留版本歷史。">
            {policies.loading && <Skeleton lines={3} />}
            {policies.error && <ErrorState message={policies.error} onRetry={policies.reload} />}
            <div className="grid gap-3 lg:grid-cols-2">
              {policies.data?.policies.map((policy) => (
                <div key={policy.feature} className="rounded-xl border border-[var(--line)] bg-white p-3">
                  <div className="flex items-center justify-between gap-2">
                    <div><p className="font-semibold">{policy.feature}</p><p className="text-[11px] text-muted">Policy v{policy.version}</p></div>
                    <Badge tone={policy.enabled ? "green" : "muted"}>{policy.enabled ? "啟用" : "停用"}</Badge>
                  </div>
                  <div className="mt-3 grid gap-2 sm:grid-cols-2">
                    <Field label="回答策略"><Select value={policy.strategy} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { strategy: e.target.value }); await policies.reload(); }}><option value="direct">直接答案</option><option value="guided">引導式</option><option value="teaching">教學模式</option><option value="exam">考試模式</option><option value="structured">結構化</option><option value="custom">自訂</option></Select></Field>
                    <Field label="最大提示程度"><Select disabled={policy.strategy === "direct"} value={String(policy.maxHintLevel)} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { maxHintLevel: Number(e.target.value) }); await policies.reload(); }}><option value="0">0 — 不提示</option><option value="1">1 — 輕提示</option><option value="2">2 — 基本引導</option><option value="3">3 — 步驟提示</option><option value="4">4 — 詳細引導</option><option value="5">5 — 完整教學</option></Select></Field>
                  </div>
                  <div className="mt-3 flex flex-wrap gap-2 text-xs">
                    <label className="flex items-center gap-2"><input type="checkbox" disabled={policy.strategy === "exam" || policy.strategy === "direct"} checked={policy.strategy === "exam" ? false : policy.strategy === "direct" ? true : policy.allowDirectAnswer} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { allowDirectAnswer: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />允許直接答案{policy.strategy === "exam" ? "（考試模式強制禁止）" : policy.strategy === "direct" ? "（直接答案策略固定開啟）" : ""}</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.requireDetailedAnalysis} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { requireDetailedAnalysis: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />要求詳細解析</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.allowWebSearch} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { allowWebSearch: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />允許 AI 搜尋</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.enabled} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { enabled: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />啟用政策</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.proOnly} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { proOnly: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />僅限 Nova Pro</label>
                  </div>
                  <p className="mt-2 text-[11px] leading-4 text-muted">{AI_STRATEGY_HINT[policy.strategy] ?? ""}{policy.strategy === "custom" && !policy.systemPolicy.trim() ? " ⚠️ 目前尚未填寫自訂政策。" : ""}</p>
                  <Button size="sm" variant="ghost" className="mt-3" onClick={async () => { const value = window.prompt("管理員自訂政策（留空代表清除）", policy.systemPolicy); if (value === null) return; await apiPatch(`/admin/ai/policies/${policy.feature}`, { systemPolicy: value }); await policies.reload(); }}>{policy.strategy === "custom" ? "填寫／修改自訂政策（自訂策略必填）" : "修改自訂政策（選填）"}</Button>
                </div>
              ))}
            </div>
          </Card>

          <div className="grid gap-4 lg:grid-cols-2">
            <Card title="本月各功能 AI 使用">
              <div className="space-y-1 text-xs">
                {ai.data?.byFeature.map((f) => (
                  <div key={f.feature} className="flex justify-between border-b border-[var(--line)] py-1">
                    <span>{f.feature}</span>
                    <span className="tabular-nums text-muted">
                      {f.ok}/{f.c} 成功
                    </span>
                  </div>
                ))}
                {!ai.data?.byFeature.length && <EmptyState icon="⌁" title="本月尚無 AI 使用紀錄" />}
              </div>
            </Card>
            <Card title="最近失敗紀錄">
              <div className="space-y-1 text-xs">
                {ai.data?.failures.map((f) => (
                  <div key={f.id} className="flex justify-between border-b border-[var(--line)] py-1">
                    <span>
                      {f.provider}・{f.feature}
                    </span>
                    <span className="text-[#C92A2E]">{f.failureCategory}</span>
                  </div>
                ))}
                {!ai.data?.failures.length && <EmptyState icon="✓" title="沒有失敗紀錄" />}
              </div>
            </Card>
          </div>
        </>
      )}

      {tab === "features" && (
        <Card title="⌁ 功能與權限" subtitle="逐項決定功能是否開放、是否需要 Pro，以及是否收取 Nova；修改後立即生效">
          <div className="mb-4 grid gap-2 text-xs leading-5 text-muted sm:grid-cols-3">
            <div className="rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3"><strong className="text-[var(--text)]">啟用</strong><br />關閉後所有使用者都不能使用此功能，適合暫停維護中的服務。</div>
            <div className="rounded-xl border border-[#B45309]/20 bg-[#B45309]/5 p-3"><strong className="text-[#92400e]">Pro 專屬</strong><br />開啟後免費會員會被擋下，只有有效 Pro 會員可以使用。</div>
            <div className="rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3"><strong className="text-[#0b6fa4]">Nova 消耗</strong><br />填入 0 代表免費；填入正整數代表每次成功使用會支付該數量 Nova。</div>
          </div>
          <div className="mb-4 rounded-2xl border border-amber-300/30 bg-amber-300/5 p-4">
            <div className="flex flex-wrap items-start justify-between gap-3"><div><p className="font-semibold text-[#92400e]">StudyNova Logo 浮水印政策</p><p className="mt-1 text-xs leading-5 text-muted">集中設定 AI 圖片與檔案匯出的浮水印；可分別決定免費會員與 PRO 會員是否套用，不會修改原始上傳檔案。</p></div><label className="flex items-center gap-2 text-sm"><input type="checkbox" checked={logoWatermark.enabled} onChange={(event) => setLogoWatermark({ ...logoWatermark, enabled: event.target.checked })} className="accent-[#B45309]" />啟用</label></div>
            <div className="mt-3 grid gap-2 text-xs sm:grid-cols-2"><label className="flex items-center gap-2"><input type="checkbox" checked={logoWatermark.freeMembers} onChange={(event) => setLogoWatermark({ ...logoWatermark, freeMembers: event.target.checked })} className="accent-[#B45309]" />一般／免費會員套用浮水印</label><label className="flex items-center gap-2"><input type="checkbox" checked={false} disabled className="accent-[#B45309]" />PRO 會員不套用浮水印（PRO 權利，不可開啟）</label></div>
            <div className="mt-3 flex flex-wrap gap-3 text-xs"><span className="w-full font-semibold text-[#92400e]">套用格式</span>{([["ai-images", "AI 圖片"], ["pdf-exports", "PDF"], ["docx-exports", "Word"], ["xlsx-exports", "Excel"]] as const).map(([key, label]) => <label key={key} className="flex items-center gap-2"><input type="checkbox" checked={logoWatermark.scope.includes(key)} onChange={(event) => setLogoWatermark({ ...logoWatermark, scope: event.target.checked ? [...logoWatermark.scope, key] : logoWatermark.scope.filter((item) => item !== key) })} className="accent-[#B45309]" />{label}</label>)}</div>
            <Button size="sm" className="mt-3" onClick={async () => { try { await apiPut("/admin/settings/ai_logo_watermark", { value: { ...logoWatermark, logo: "/brand/studynova-logo-sn-mark.png" } }); await platformSettings.reload(); toast.push("success", "Logo 浮水印政策已儲存"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存浮水印政策</Button>
          </div>
          {features.loading && <Skeleton lines={5} />}
          <div className="overflow-x-auto scroll-thin">
            <table className="w-full min-w-[760px] text-xs">
              <thead>
                <tr className="text-left text-muted">
                  <th className="pb-2">功能</th>
                  <th className="pb-2">啟用</th>
                  <th className="pb-2">Pro 專屬</th>
                  <th className="pb-2 text-right">免費／日<br /><span className="font-normal">-1 為不限</span></th>
                  <th className="pb-2 text-right">Pro／日<br /><span className="font-normal">-1 為不限</span></th>
                  <th className="pb-2 text-right">每月上限</th>
                  <th className="pb-2 text-right">每次 Nova</th>
                </tr>
              </thead>
              <tbody>
                {features.data?.features.map((f) => (
                  <tr key={f.id} className="border-t border-[var(--line)]">
                    <td className="py-2"><p className="font-medium">{f.label}</p><p className="mt-0.5 text-[10px] text-muted">{FEATURE_GUIDE[f.feature] ?? "可依會員等級與 Nova 成本彈性設定"}</p></td>
                    <td className="py-2">
                      <input
                        type="checkbox"
                        checked={f.enabled}
                        onChange={async (e) => {
                          await apiPatch(`/admin/features/${f.id}`, { enabled: e.target.checked });
                          await features.reload();
                        }}
                        className="accent-[#8b5cf6]"
                      />
                    </td>
                    <td className="py-2">
                      <input
                        type="checkbox"
                        checked={f.proOnly}
                        onChange={async (e) => {
                          await apiPatch(`/admin/features/${f.id}`, { proOnly: e.target.checked });
                          await features.reload();
                        }}
                        className="accent-[#B45309]"
                      />
                    </td>
                    <td className="py-2 text-right">
                      <input
                        type="number"
                        min={-1}
                        defaultValue={f.freeDailyLimit}
                        onBlur={async (e) => {
                          await apiPatch(`/admin/features/${f.id}`, { freeDailyLimit: Number(e.target.value) });
                          toast.push("success", "已更新");
                        }}
                        className="w-16 rounded border border-[var(--line)] bg-[#f1f5f9] px-1.5 py-1 text-right"
                      />
                    </td>
                    <td className="py-2 text-right">
                      <input
                        type="number"
                        min={-1}
                        defaultValue={f.proDailyLimit}
                        onBlur={async (e) => {
                          await apiPatch(`/admin/features/${f.id}`, { proDailyLimit: Number(e.target.value) });
                          toast.push("success", "已更新");
                        }}
                        className="w-16 rounded border border-[var(--line)] bg-[#f1f5f9] px-1.5 py-1 text-right"
                      />
                    </td>
                    <td className="py-2 text-right">
                      <input type="number" min={0} defaultValue={f.monthlyLimit} onBlur={async (e) => { await apiPatch(`/admin/features/${f.id}`, { monthlyLimit: Number(e.target.value) }); toast.push("success", "每月上限已更新"); }} className="w-16 rounded border border-[var(--line)] bg-[#f1f5f9] px-1.5 py-1 text-right" />
                    </td>
                    <td className="py-2 text-right">
                      <input
                        type="number"
                        min={0}
                        defaultValue={f.novaCost}
                        onBlur={async (e) => {
                          await apiPatch(`/admin/features/${f.id}`, { novaCost: Number(e.target.value) });
                          toast.push("success", "已更新");
                        }}
                        className="w-16 rounded border border-[var(--line)] bg-[#f1f5f9] px-1.5 py-1 text-right"
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <div className="mt-3 grid gap-2 sm:grid-cols-3">
            {usage.data?.usage.map((u) => (
              <Stat key={u.feature} label={u.feature} value={u.total} hint={`${u.users} 位使用者（30 天）`} />
            ))}
          </div>
        </Card>
      )}

      {tab === "ann" && (
        <>
        <Card title="👀 學生端目前看到的公告" subtitle="這是公開公告列表現在回傳的內容（已發布、在時間內）。首頁大卡片還需要勾選「顯示在首頁」，跑馬燈需要勾選「首頁跑馬燈」；只出現在列表的不代表會出現在首頁。">
          {liveAnns.loading && <Skeleton lines={2} />}
          {liveAnns.data?.announcements.length ? <div className="space-y-2">{liveAnns.data.announcements.map((a) => <div key={a.id} className="glass-soft flex flex-wrap items-center justify-between gap-2 p-3 text-sm"><span className="min-w-0"><span className="font-medium">{a.pinned ? "• " : ""}{a.title}</span><span className="mt-0.5 block text-xs text-muted">{a.body}</span></span><a className="shrink-0 text-xs text-[#7CC7E8] underline" href={`/announcements/${a.id}`} target="_blank" rel="noreferrer">查看學生端頁面 →</a></div>)}</div> : !liveAnns.loading && <EmptyState icon="▤" title="目前沒有正在顯示的公告" />}
        </Card>
        <Card title="▤ 公告範例｜模板庫" subtitle="預先建立的公告模板，套用後只會填入編輯器，不會直接發布，也不會出現在學生端。">
          {announcementTemplates.loading && <Skeleton lines={3} />}
          <div className="grid gap-2 sm:grid-cols-2">
            {announcementTemplates.data?.templates.map((preset) => <div key={preset.id} className="glass-soft p-3"><div className="flex items-start justify-between gap-2"><div><p className="text-sm font-semibold">{preset.icon} {preset.name}</p><p className="mt-1 text-xs text-muted">{preset.body}</p></div><Badge tone="muted">模板</Badge></div><p className="mt-2 text-[11px] text-[#0b6fa4]">預設 CTA：{preset.ctaLabel || "無"}・{preset.ctaUrl || "無連結"}</p><Button size="sm" variant="outline" className="mt-3" onClick={() => applyAnnouncementTemplate(preset)}>套用此範例</Button></div>)}
          </div>
        </Card>
        <Card title="⌁ 推播測試" subtitle="可選擇全部使用者、PRO、一般使用者或管理員／後台權力擁有者；每位符合條件者都會建立站內通知並嘗試發送 Web Push。">
          <div className="grid gap-2 sm:grid-cols-3">
            <Field label="測試範例">
              <Select value={pushTemplate} onChange={(e) => { setPushTemplate(e.target.value);
                if (e.target.value === "custom") return;
                const examples: Record<string, typeof pushForm> = {
                  welcome: { title: "StudyNova 今日摘要", message: "今日任務與學習摘要已更新，請前往 Dashboard 查看。", link: "/dashboard", audience: "all" },
                  inactive: { title: "StudyNova 複習提醒", message: "你的錯題與學習紀錄已保留，回到題庫大雜燴繼續刷題複習吧。", link: "/question-bank", audience: "users" },
                  weekly: { title: "🏁 每週小考開放", message: "準備好和好友比一場了嗎？現在就來挑戰！", link: "/weekly", audience: "all" },
                  reward: { title: "🎁 限定獎勵解鎖", message: "完成今日任務即可領取 Nova，快來看看！", link: "/profile?tab=nova", audience: "pro" },
                };
                if (examples[e.target.value]) setPushForm(examples[e.target.value]);
              }}>
                <option value="custom">自訂內容</option><option value="welcome">歡迎回來</option><option value="inactive">久未登入</option><option value="weekly">每週小考</option><option value="reward">限定獎勵</option>
              </Select>
            </Field>
            <Field label="收件身分組"><Select value={pushForm.audience} onChange={(e) => setPushField({ audience: e.target.value })}><option value="all">全部啟用帳號</option><option value="pro">PRO 使用者</option><option value="users">一般使用者</option><option value="admin">管理員／後台權力擁有者</option></Select></Field>
            <Field label="標題"><Input value={pushForm.title} onChange={(e) => setPushField({ title: e.target.value })} /></Field>
            <Field label="跳轉連結"><Input value={pushForm.link} onChange={(e) => setPushField({ link: e.target.value })} /></Field>
          </div>
          <Field label="通知內容"><Textarea value={pushForm.message} onChange={(e) => setPushField({ message: e.target.value })} /></Field>
          <Button size="sm" className="mt-2" onClick={async () => { try { const result = await apiPost<{ targets: number; subscribedUsers: number; pushAttempted: number; pushFailed: number; notified: number; pushSent: number; configured: boolean }>("/admin/push/test", pushForm); setPushResult(result); toast.push("success", `目標 ${result.targets} 人，已訂閱 ${result.subscribedUsers} 人，Web Push 實際送達 ${result.pushSent} 台裝置`); } catch (err) { toast.push("error", errorMessage(err)); } }}>立即發送給選定身分組</Button>
          {pushResult && <p className="mt-2 text-xs text-muted">最近一次：目標 {pushResult.targets} 人・已訂閱 {pushResult.subscribedUsers} 人・嘗試 {pushResult.pushAttempted} 人・失敗 {pushResult.pushFailed} 人・站內通知 {pushResult.notified} 人・Web Push 實際送達 {pushResult.pushSent} 台・VAPID {pushResult.configured ? "已設定" : "未設定（僅站內通知）"}{pushResult.subscribedUsers < pushResult.targets ? "・部分使用者尚未在裝置開啟推播" : ""}{pushResult.pushFailed > 0 ? "・請重新開啟推播以更新訂閱" : ""}</p>}
        </Card>
        <Card title="▤ 公告管理｜實際公告" subtitle="這裡管理已建立、發布、草稿、排程或已過期的實際公告；只有這裡的公告資料會影響學生端。" action={<Button size="sm" onClick={() => { setSelectedAnnouncementTemplate(""); setAnnForm({ ...EMPTY_ANN_FORM }); setAnnOpen(true); }}>＋ 建立公告</Button>}>
          {anns.loading && <Skeleton lines={3} />}
          <div className="space-y-2">
            {anns.data?.announcements.map((a) => (
              <div key={a.id} className="glass-soft p-3 text-sm">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="font-medium">
                    {a.pinned && "• "}
                    {a.title}
                  </span>
                  <div className="flex gap-1.5">
                    <Badge tone={a.status === "published" ? "green" : a.status === "scheduled" ? "cyan" : a.status === "archived" ? "rose" : "muted"}>{a.status === "published" ? "已發布" : a.status === "scheduled" ? "已排程" : a.status === "archived" ? "已停用" : "草稿"}</Badge>
                    <Badge tone="muted">{a.audience}</Badge>
                    {a.marquee && <Badge tone="cyan">跑馬燈</Badge>}
                    <Badge tone="violet">{a.targetFeature === "all" ? "全站" : `功能：${a.targetFeature}`}</Badge>
                    <button
                      className="text-xs underline"
                      onClick={async () => {
                        await apiPatch(`/admin/announcements/${a.id}`, { pinned: !a.pinned });
                        await anns.reload();
                      }}
                    >
                      {a.pinned ? "取消置頂" : "置頂"}
                    </button>
                    {a.status === "draft" && (
                      <button className="text-xs text-[#0B3D36] underline" onClick={async () => { await apiPatch(`/admin/announcements/${a.id}`, { status: "published" }); await anns.reload(); }}>
                        發布
                      </button>
                    )}
                    <button className="text-xs text-[#92400e] underline" onClick={async () => { await apiPatch(`/admin/announcements/${a.id}`, { endsAt: new Date().toISOString() }); await anns.reload(); }}>撤銷</button>
                    <button
                      className="text-xs text-[#C92A2E] underline"
                      onClick={async () => {
                        await apiDelete(`/admin/announcements/${a.id}`);
                        await anns.reload();
                      }}
                    >
                      刪除
                    </button>
                  </div>
                </div>
                <p className="mt-0.5 text-xs text-muted">{a.body}</p>
              </div>
            ))}
            {!anns.loading && !anns.data?.announcements.length && <EmptyState icon="▤" title="尚未發布公告" />}
                    </div>
        </Card>
        </>
      )}
      {tab === "coupon" && (
        <Card title="▧ 優惠碼">
          <div className="mb-3 rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs text-muted">你可以直接輸入自訂優惠碼，也可以讓系統產生唯一的 <span className="font-mono text-[#1cb0f6]">SN-XXXXXXXX</span> 代碼；產生後仍可手動修改，再按下建立。</div>
          <div className="grid gap-2 sm:grid-cols-5">
            <Field label="代碼">
              <div className="flex gap-2"><Input className="min-w-0 flex-1 font-mono uppercase" placeholder="例如：WELCOME100" value={couponForm.code} onChange={(e) => setCouponForm({ ...couponForm, code: e.target.value.toUpperCase() })} /><Button type="button" size="sm" variant="ghost" onClick={async () => { try { const result = await apiPost<{ code: string }>("/admin/coupons/generate"); setCouponForm((current) => ({ ...current, code: result.code })); toast.push("success", "已產生唯一優惠碼"); } catch (err) { toast.push("error", errorMessage(err)); } }}>自動生成</Button></div>
            </Field>
            <Field label="類型">
              <Select value={couponForm.kind} onChange={(e) => { const kind = e.target.value; setCouponForm((current) => ({ ...current, kind, value: current.value === COUPON_KINDS[current.kind].defaultValue ? COUPON_KINDS[kind].defaultValue : current.value })); }}>
                <option value="nova">Nova</option>
                <option value="xp">XP</option>
                <option value="pro">Nova Pro 天數</option>
              </Select>
            </Field>
            <Field label={`數值（${COUPON_KINDS[couponForm.kind].unit}）`} hint={couponForm.kind === "pro" ? "兌換後延長的 Pro 天數" : `兌換後獲得的 ${COUPON_KINDS[couponForm.kind].label}`}>
              <Input type="number" min={1} value={couponForm.value} onChange={(e) => setCouponForm({ ...couponForm, value: Number(e.target.value) })} />
            </Field>
            <Field label="兌換期限（台灣時間）" hint="留空＝不限期">
              <Input type="datetime-local" value={couponForm.endsAt} onChange={(e) => setCouponForm({ ...couponForm, endsAt: e.target.value })} />
            </Field>
            <Field label="總使用上限">
              <Input type="number" value={couponForm.maxRedemptions} onChange={(e) => setCouponForm({ ...couponForm, maxRedemptions: Number(e.target.value) })} />
            </Field>
          </div>
          <Button
            size="sm"
            className="mt-2"
            onClick={async () => {
              try {
                const endsAt = couponForm.endsAt ? parseTaipeiDateTimeInput(couponForm.endsAt) : null;
                if (couponForm.endsAt && !endsAt) { toast.push("error", "兌換期限格式無效，請重新選擇台灣時間"); return; }
                if (endsAt && Date.parse(endsAt) <= Date.now()) { toast.push("error", "兌換期限必須晚於現在"); return; }
                if (!Number.isInteger(couponForm.value) || couponForm.value < 1) { toast.push("error", `請輸入至少 1 的${COUPON_KINDS[couponForm.kind].unit}`); return; }
                await apiPost("/admin/coupons", { ...couponForm, endsAt });
                toast.push("success", "優惠碼已建立");
                setCouponForm({ code: "", kind: "nova", value: 100, maxRedemptions: 50, endsAt: "" });
                await coupons.reload();
              } catch (err) {
                toast.push("error", errorMessage(err));
              }
            }}
          >
            建立優惠碼
          </Button>
          <div className="mt-3 space-y-1 text-xs">
            {coupons.data?.coupons.map((c) => (
              <div key={c.id} className="glass-soft flex items-center justify-between px-3 py-2">
                <span className="font-mono">{c.code}</span>
                <span className="text-muted">
                  {COUPON_KINDS[c.kind]?.label ?? c.kind} +{c.value}{c.kind === "pro" ? " 天" : ""}・{c.redeemedCount}/{c.maxRedemptions}{c.endsAt ? `・期限 ${formatTaipeiDateTime(c.endsAt)}` : "・不限期"}
                </span>
                <button
                  className="underline"
                  onClick={async () => {
                    await apiPatch(`/admin/coupons/${c.id}`, { enabled: !c.enabled });
                    await coupons.reload();
                  }}
                >
                  {c.enabled ? "停用" : "啟用"}
                </button>
              </div>
            ))}
            {!coupons.data?.coupons.length && <EmptyState icon="▧" title="尚未建立優惠碼" />}
          </div>
        </Card>
      )}

      <Modal open={annOpen} onClose={() => setAnnOpen(false)} title="發布公告">
        <div className="space-y-3">
          <Field label="從公告模板建立（只會填入草稿編輯器）">
            <Select value={selectedAnnouncementTemplate} onChange={(e) => { const templateId = e.target.value; setSelectedAnnouncementTemplate(templateId); const preset = announcementTemplates.data?.templates.find((item) => item.id === templateId); if (preset) applyAnnouncementTemplate(preset); }}>
              <option value="">選擇公告模板…</option>
              {announcementTemplates.data?.templates.map((preset) => <option key={preset.id} value={preset.id}>{preset.name}</option>)}
            </Select>
          </Field>
          <Field label="標題" required>
            <Input value={annForm.title} onChange={(e) => setAnnForm({ ...annForm, title: e.target.value })} />
          </Field>
          <Field label="內容">
            <Textarea value={annForm.body} onChange={(e) => setAnnForm({ ...annForm, body: e.target.value })} />
          </Field>
          <Field label="點擊後跳轉頁面" hint="例如 /weekly、/dashboard、/activities">
            <Input value={annForm.link} onChange={(e) => setAnnForm({ ...annForm, link: e.target.value })} placeholder="/weekly" />
          </Field>
          <Field label="顯示在哪個功能" hint="公告會固定顯示在該功能頁頂部">
            <Select value={annForm.targetFeature} onChange={(e) => setAnnForm({ ...annForm, targetFeature: e.target.value })}><option value="all">全站所有功能</option><option value="dashboard">首頁</option><option value="ai">Novi AI</option><option value="compress">智慧壓縮</option><option value="export">資料匯出</option><option value="essay">作文批改</option><option value="study">學習中心</option><option value="weekly">每週小考</option><option value="challenge">好友挑戰</option><option value="grades">成績分析</option><option value="profile">個人設定</option></Select>
          </Field>
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="公告分類"><Select value={annForm.category} onChange={(e) => setAnnForm({ ...annForm, category: e.target.value })}><option value="general">一般公告</option><option value="exam">考試／每週小考</option><option value="challenge">挑戰與競賽</option><option value="activity">活動</option><option value="reward">獎勵與 Pro</option><option value="system">系統與維護</option><option value="policy">規則與政策</option></Select></Field>
            <Field label="自訂標籤" hint="以逗號分隔，例如：高中,重要,限時"><Input value={annForm.tags} onChange={(e) => setAnnForm({ ...annForm, tags: e.target.value })} placeholder="高中,重要,限時" /></Field>
            <Field label="公告類型"><Select value={annForm.announcementType} onChange={(e) => setAnnForm({ ...annForm, announcementType: e.target.value })}><option value="maintenance">系統維護</option><option value="update">系統更新</option><option value="feature">新功能</option><option value="exam">段考</option><option value="activity">活動</option><option value="ai">AI</option><option value="pwa">PWA</option><option value="security">安全</option><option value="general">一般公告</option></Select></Field>
            <Field label="重要程度"><Select value={annForm.importance} onChange={(e) => setAnnForm({ ...annForm, importance: e.target.value })}><option value="low">低</option><option value="normal">一般</option><option value="high">重要</option><option value="critical">關鍵</option></Select></Field>
            <Field label="CTA 文字"><Input value={annForm.ctaLabel} onChange={(e) => setAnnForm({ ...annForm, ctaLabel: e.target.value })} placeholder="例如：查看詳情" /></Field>
            <Field label="CTA URL"><Input value={annForm.ctaUrl} onChange={(e) => setAnnForm({ ...annForm, ctaUrl: e.target.value })} placeholder="留空則沿用跳轉頁面" /></Field>
            <Field label="公告圖片網址" hint="站內路徑或 https 網址，留空不顯示"><Input value={annForm.image} onChange={(e) => setAnnForm({ ...annForm, image: e.target.value })} placeholder="/brand/… 或 https://…" /></Field>
          </div>
          <div className="rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3 text-xs leading-5 text-muted">排程說明：開始時間前不會顯示公告，也不會發送通知；留空代表立即發布。結束時間後公告會自動隱藏。Web Push／Email 會在開始時間到達時送出。</div>
          <div className="grid gap-3 sm:grid-cols-2"><Field label="開始時間（台灣）" hint="留空＝立即發布"><Input type="datetime-local" value={annForm.startsAt} onChange={(e) => setAnnForm({ ...annForm, startsAt: e.target.value })} /></Field><Field label="結束時間（台灣）" hint="留空＝不自動結束"><Input type="datetime-local" value={annForm.endsAt} onChange={(e) => setAnnForm({ ...annForm, endsAt: e.target.value })} /></Field></div>
          <Field label="對象">
            <Select value={annForm.audience} onChange={(e) => setAnnForm({ ...annForm, audience: e.target.value })}>
              <option value="all">全體學生</option>
              <option value="pro">Nova Pro 會員</option>
              <option value="users">指定使用者（填使用者 ID）</option>
              <option value="group">指定群組（填群組 ID）</option>
            </Select>
          </Field>
          {(annForm.audience === "users" || annForm.audience === "group") && (
            <Field label={annForm.audience === "users" ? "使用者 ID（UUID，一行一個或逗號分隔）" : "群組 ID（UUID，一行一個或逗號分隔）"} hint={annForm.audience === "users" ? "只有這些使用者會收到通知；公告列表仍依後端可見規則顯示" : "群組成員會收到通知"}>
              <Textarea value={annForm.audienceIds} onChange={(e) => setAnnForm({ ...annForm, audienceIds: e.target.value })} placeholder="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" />
            </Field>
          )}
          <Field label="內容狀態" hint="下方按鈕會依這裡的狀態儲存：草稿不顯示、已排程需未來開始時間、已發布立即顯示、已封存不顯示"><Select value={annForm.status} onChange={(e) => setAnnForm({ ...annForm, status: e.target.value })}><option value="draft">草稿</option><option value="scheduled">已排程</option><option value="published">已發布</option><option value="archived">已封存</option></Select></Field>
          <div className="flex flex-wrap gap-3 text-xs">
            {([
              ["pinned", "置頂"],
              ["marquee", "首頁跑馬燈"],
              ["notify", "站內通知"],
              ["push", "Web Push"],
              ["email", "Email 通知"],
              ["showHome", "顯示在首頁"],
              ["showPwa", "顯示在 PWA"],
            ] as const).map(([key, label]) => (
              <label key={key} className="flex items-center gap-1.5">
                <input
                  type="checkbox"
                  checked={annForm[key]}
                  onChange={(e) => setAnnForm({ ...annForm, [key]: e.target.checked })}
                  className="accent-[#8b5cf6]"
                />
                {label}
              </label>
            ))}
          </div>
          <Button full onClick={() => void saveAnnouncement()}>{annForm.status === "draft" ? "儲存草稿" : annForm.status === "scheduled" ? "排程公告" : annForm.status === "archived" ? "封存公告" : "發布公告"}</Button>
        </div>
      </Modal>

    </div>
  );
}

export default AdminOpsPage;

