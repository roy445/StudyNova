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
  essay_grading: "上傳英文作文後進行 AI 批改與評語",
  smart_compressor: "圖片與 PDF 壓縮，支援批次 ZIP",
  ai_chat: "Novi AI 對話與學習解題",
  question_generation: "產生練習題與學習素材",
};
const STUDY_CENTER_FEATURES = [
  ["study-timeline", "我的學習足跡"], ["study-one-page", "考前一頁紙"], ["study-materials", "教材"], ["study-ocr", "圖片 OCR"],
  ["study-quiz", "測驗"], ["study-wrong", "錯題本"], ["study-words", "單字"], ["study-visual-notes", "重點心智圖"],
  ["study-word-library", "字詞百科"], ["study-my-vocabulary", "我的單字"], ["study-quick-memory", "快速背"], ["study-sentences", "句子"],
  ["study-voice", "錄音"], ["study-focus", "專注計時"], ["study-notes", "筆記"],
] as const;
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
  const acts = useApi<{ activities: Array<{ id: string; title: string; cover: string; kind: string; goalMetric: string; goalValue: number; rewardNova: number; rewardXp: number; published: boolean; startsAt: string; endsAt: string; participants: number; completed: number }> }>("/admin/activities");
  const coupons = useApi<{ coupons: Array<{ id: string; code: string; kind: string; value: number; maxRedemptions: number; redeemedCount: number; enabled: boolean }> }>("/admin/coupons");
  const bank = useApi<{ questions: Array<{ id: string; subject: string; topic: string; bankCategory: string; sourceLabel: string; bankId: string | null; origin: string; type: string; stem: string; level: string; difficulty: string; appearedCount: number }>; total: number }>(`/admin/questions${bankQuery ? `?${bankQuery}` : ""}`, [bankQuery]);
  const questionBanks = useApi<{ banks: Array<{ bank: { id: string; name: string; subject: string; bankKind: string; status: string }; questionCount: number }> }>("/admin/question-banks");
  const usage = useApi<{ usage: Array<{ feature: string; total: number; users: number }> }>("/admin/usage");
  const shop = useApi<{ items: Array<{ id: string; code: string; name: string; category: string; priceNova: number; description: string; requiredLevel: number; proOnly: boolean; enabled: boolean }> }>("/admin/shop/items");
  const essayService = useApi<{ service: { status: "ENABLED" | "PAUSED" | "DISABLED"; proOnly: boolean; novaCost: number; dailyLimit: number; monthlyLimit: number; maintenanceNotice: string; showScores: boolean } }>("/admin/essay-service");
  const intelligenceReports = useApi<{ reports: Array<{ report: { id: string; feature: string; contentType: string; reason: string; details: string; status: string; createdAt: string }; userName: string; userEmail: string }> }>("/admin/ai/content-reports");
  const examPolicies = useApi<{ policies: Array<{ id: string; mode: string; label: string; description: string; rules: Record<string, unknown>; enabled: boolean }> }>("/admin/exam-mode-policies");
  const featureCustomizations = useApi<{ features: Array<{ feature: string; label: string; enabled: boolean; allowedRoles: string[]; config: Record<string, unknown> }> }>("/admin/feature-customizations");
  const platformSettings = useApi<{ settings: Array<{ key: string; value: Record<string, unknown> }> }>("/admin/settings");

  const [annOpen, setAnnOpen] = useState(false);
  const [selectedAnnouncementTemplate, setSelectedAnnouncementTemplate] = useState("");
  const [annForm, setAnnForm] = useState({ title: "", body: "", link: "/dashboard", targetFeature: "all", category: "general", announcementType: "general", importance: "normal", tags: "", audience: "all", pinned: false, marquee: false, notify: true, push: false, email: false, showHome: false, showPwa: false, ctaLabel: "", ctaUrl: "", image: "", status: "published", startsAt: "", endsAt: "" });
  const [pushForm, setPushForm] = useState({ title: "🐦 Novi 測試提醒", message: "你再不來複習，我就要拿望遠鏡找你啦 🔭", link: "/dashboard", audience: "all" });
  const [pushResult, setPushResult] = useState<{ targets: number; subscribedUsers: number; pushAttempted: number; pushFailed: number; notified: number; pushSent: number; configured: boolean } | null>(null);
  const [actOpen, setActOpen] = useState(false);
  const [actForm, setActForm] = useState({
    title: "",
    description: "",
    cover: "✦",
    kind: "weekend_double",
    goalMetric: "minutes",
    goalValue: 60,
    rewardNova: 50,
    questionSources: ["activity"] as string[],
    startsAt: DEFAULT_ACTIVITY_START,
    endsAt: DEFAULT_ACTIVITY_END,
    published: true,
    notifyOnStart: true,
  });
  const [couponForm, setCouponForm] = useState({ code: "", kind: "nova", value: 100, maxRedemptions: 50 });
  const [importJson, setImportJson] = useState("");
  const [importResult, setImportResult] = useState<Record<string, unknown> | null>(null);
  const [jsonPreview, setJsonPreview] = useState<{ previews: Array<Record<string, unknown>>; summary: { total: number; ready: number; warnings: number; errors: number; duplicates: number }; issues: Array<Record<string, unknown>> } | null>(null);
  const [aiGenForm, setAiGenForm] = useState({ subject: "數學", educationLevel: "junior", grade: "", chapter: "", topic: "", types: "single", count: 10, difficulty: "normal", prompt: "", referenceText: "" });
  const [expertSettings, setExpertSettings] = useState({ sourceStrictness: "strict", requireAnswerVerification: true, requireExplanation: true, avoidDuplicates: true, avoidSensitiveContent: true, bloomLevel: "understand", cognitiveSkills: ["concept", "application"], distractorStrategy: "plausible", scenarioStyle: "balanced", language: "zh-TW", temperature: 0.2, qualityThreshold: 80, maxRetries: 1, outputFormat: "structured", referencePriority: "reference_only" });
  const [logoWatermark, setLogoWatermark] = useState({ enabled: true, freeMembers: true, proMembers: true, scope: ["ai-images", "pdf-exports", "docx-exports", "xlsx-exports"] });
  const [commerceAccess, setCommerceAccess] = useState({ shopEnabled: false, proPurchaseEnabled: false });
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
    if (value && typeof value.enabled === "boolean") setLogoWatermark({ enabled: value.enabled, freeMembers: value.freeMembers !== false, proMembers: value.proMembers !== false, scope: Array.isArray(value.scope) ? value.scope.filter((item): item is string => typeof item === "string") : ["ai-images", "pdf-exports", "docx-exports", "xlsx-exports"] });
  }, [platformSettings.data]);
  useEffect(() => {
    const value = platformSettings.data?.settings.find((item) => item.key === "commerce_access")?.value;
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (value) setCommerceAccess({ shopEnabled: value.shopEnabled === true, proPurchaseEnabled: value.proPurchaseEnabled === true });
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
  async function saveAnnouncement(status: "draft" | "published") {
    try {
      const startsAt = annForm.startsAt ? parseTaipeiDateTimeInput(annForm.startsAt) : undefined;
      const endsAt = annForm.endsAt ? parseTaipeiDateTimeInput(annForm.endsAt) : null;
      if (annForm.startsAt && !startsAt || annForm.endsAt && !endsAt) { toast.push("error", "請輸入有效的台灣時間公告起訖時間"); return; }
      if (startsAt && endsAt && Date.parse(startsAt) >= Date.parse(endsAt)) { toast.push("error", "公告結束時間必須晚於開始時間"); return; }
      const res = await apiPost<{ notified: number; scheduled: boolean }>("/admin/announcements", { ...annForm, status, startsAt, endsAt });
      toast.push("success", status === "draft" ? "公告草稿已儲存；尚未顯示給學生" : `公告已發布，通知 ${res.notified} 位學生`);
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
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#1cb0f6]">系統與權限</p><Tabs tabs={[{ key: "ai", label: "AI 服務", icon: <SymbolIcon name="nova" size={15} /> }, { key: "features", label: "功能與權限", icon: <SymbolIcon name="settings" size={15} /> }, { key: "learning", label: "學習智慧", icon: <SymbolIcon name="study" size={15} /> }, { key: "essay", label: "作文服務", icon: <SymbolIcon name="pen" size={15} /> }]} active={tab} onChange={setTab} /></div>
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#8b5cf6]">內容與營運</p><Tabs tabs={[{ key: "ann", label: "公告", icon: <SymbolIcon name="report" size={15} /> }, { key: "act", label: "活動", icon: <SymbolIcon name="challenge" size={15} /> }, { key: "bank", label: "題庫匯入", icon: <SymbolIcon name="question" size={15} /> }]} active={tab} onChange={setTab} /></div>
            <div className="rounded-2xl border border-[var(--line)] bg-white p-2"><p className="px-2 pb-1 text-[10px] font-semibold uppercase tracking-wider text-[#B45309]">商業化與獎勵</p><Tabs tabs={[{ key: "promo", label: "促銷總覽", icon: <SymbolIcon name="spark" size={15} /> }, { key: "shop", label: "商城管理", icon: <SymbolIcon name="shop" size={15} /> }, { key: "coupon", label: "優惠碼", icon: <SymbolIcon name="badge" size={15} /> }]} active={tab} onChange={setTab} /></div>
          </div>
        </>
      )}

      {tab === "promo" && (
        <Card title="◇ 促銷活動與優惠碼總覽" subtitle="在這裡快速掌握活動成效、優惠碼使用狀況，並直接跳到對應管理區。">
          <div className="grid gap-3 sm:grid-cols-4">
            <Stat label="活動總數" value={acts.data?.activities.length ?? 0} tone="cyan" />
            <Stat label="進行中／已發布" value={acts.data?.activities.filter((a) => a.published && new Date(a.startsAt) <= new Date() && new Date(a.endsAt) >= new Date()).length ?? 0} tone="cyan" />
            <Stat label="啟用優惠碼" value={coupons.data?.coupons.filter((c) => c.enabled).length ?? 0} tone="gold" />
            <Stat label="累計兌換次數" value={coupons.data?.coupons.reduce((sum, c) => sum + c.redeemedCount, 0) ?? 0} />
          </div>
          <div className="mt-4 grid gap-3 lg:grid-cols-2">
            <div className="glass-soft p-4"><div className="flex items-center justify-between gap-2"><div><p className="font-semibold">最近促銷活動</p><p className="mt-1 text-xs text-muted">查看期間、獎勵與參與成效。</p></div><Button size="sm" variant="ghost" onClick={() => goTab("act")}>管理活動</Button></div><div className="mt-3 space-y-2">{acts.data?.activities.slice(0, 3).map((a) => <div key={a.id} className="flex items-center justify-between gap-3 rounded-xl border border-[var(--line)] px-3 py-2 text-xs"><span className="min-w-0 truncate">{a.cover} {a.title}</span><span className="shrink-0 text-muted">{a.participants} 人・{a.completed} 完成</span></div>)}</div></div>
            <div className="glass-soft p-4"><div className="flex items-center justify-between gap-2"><div><p className="font-semibold">優惠碼使用狀況</p><p className="mt-1 text-xs text-muted">集中查看啟用狀態、使用上限與剩餘額度。</p></div><Button size="sm" variant="ghost" onClick={() => goTab("coupon")}>管理優惠碼</Button></div><div className="mt-3 space-y-2">{coupons.data?.coupons.slice(0, 3).map((c) => <div key={c.id} className="flex items-center justify-between gap-3 rounded-xl border border-[var(--line)] px-3 py-2 text-xs"><span className="font-mono">{c.code}</span><span className="text-muted">{c.redeemedCount}/{c.maxRedemptions}・{c.enabled ? "啟用" : "停用"}</span></div>)}</div></div>
          </div>
          <div className="mt-4 rounded-xl border border-[#B45309]/25 bg-[#B45309]/5 p-3 text-xs leading-5 text-muted">建議流程：先建立活動與開始／結束時間，再建立優惠碼，最後到「公告」排程推播活動內容。活動開始時可自動通知使用者，優惠碼則由使用者在帳號選單兌換。</div>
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
                    <Field label="最大提示程度"><Select value={String(policy.maxHintLevel)} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { maxHintLevel: Number(e.target.value) }); await policies.reload(); }}><option value="0">0 — 不提示</option><option value="1">1 — 輕提示</option><option value="2">2 — 基本引導</option><option value="3">3 — 步驟提示</option><option value="4">4 — 詳細引導</option><option value="5">5 — 完整教學</option></Select></Field>
                  </div>
                  <div className="mt-3 flex flex-wrap gap-2 text-xs">
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.allowDirectAnswer} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { allowDirectAnswer: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />允許直接答案</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.requireDetailedAnalysis} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { requireDetailedAnalysis: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />要求詳細解析</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.allowWebSearch} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { allowWebSearch: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />允許 AI 搜尋</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.enabled} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { enabled: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />啟用政策</label>
                    <label className="flex items-center gap-2"><input type="checkbox" checked={policy.proOnly} onChange={async (e) => { await apiPatch(`/admin/ai/policies/${policy.feature}`, { proOnly: e.target.checked }); await policies.reload(); }} className="accent-[#8b5cf6]" />僅限 Nova Pro</label>
                  </div>
                  <Button size="sm" variant="ghost" className="mt-3" onClick={async () => { const value = window.prompt("管理員自訂政策（留空代表清除）", policy.systemPolicy); if (value === null) return; await apiPatch(`/admin/ai/policies/${policy.feature}`, { systemPolicy: value }); await policies.reload(); }}>修改自訂政策</Button>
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

      {tab === "learning" && (
        <div className="space-y-4">
          <Card title="⚠️ AI 內容回報" subtitle="確認、修正、忽略都會透過 API 寫入 audit log。">
            <div className="space-y-2">{intelligenceReports.data?.reports.map(({ report, userName, userEmail }) => <div key={report.id} className="glass-soft rounded-xl p-3"><div className="flex flex-wrap items-center justify-between gap-2"><p className="text-sm font-semibold">{report.reason}・{report.feature}</p><Badge tone={report.status === "pending" ? "gold" : report.status === "fixed" ? "green" : "muted"}>{report.status}</Badge></div><p className="mt-1 text-xs text-muted">{userName}（{userEmail}）・{formatTaipeiDateTime(report.createdAt)}</p><p className="mt-2 text-xs">{report.details || "使用者未補充說明"}</p><div className="mt-2 flex flex-wrap gap-1.5">{(["confirmed", "fixed", "ignored"] as const).map((status) => <Button key={status} size="sm" variant={status === "fixed" ? "gold" : "ghost"} onClick={async () => { await apiPatch(`/admin/ai/content-reports/${report.id}`, { status, adminNote: status === "fixed" ? "已人工修正" : "" }); await intelligenceReports.reload(); }}>{status === "confirmed" ? "確認問題" : status === "fixed" ? "修正完成" : "忽略"}</Button>)}</div></div>)}{!intelligenceReports.data?.reports.length && <EmptyState title="目前沒有 AI 回報" hint="使用者回報 AI 內容後會出現在這裡。" />}</div>
          </Card>
          <Card title="🎓 考試模式規則" subtitle="學測與國中會考是獨立模式，可在後台調整。">
            <div className="space-y-2">{examPolicies.data?.policies.map((policy) => <div key={policy.id} className="glass-soft rounded-xl p-3"><div className="flex items-center justify-between gap-2"><p className="text-sm font-semibold">{policy.label} <span className="text-xs text-muted">({policy.mode})</span></p><Badge tone={policy.enabled ? "green" : "muted"}>{policy.enabled ? "啟用" : "停用"}</Badge></div><p className="mt-1 text-xs text-muted">{policy.description}</p><pre className="mt-2 max-h-24 overflow-auto whitespace-pre-wrap rounded-lg bg-[#f1f5f9] p-2 text-[10px]">{JSON.stringify(policy.rules, null, 2)}</pre><Button size="sm" className="mt-2" onClick={async () => { const description = window.prompt("更新模式說明", policy.description); if (description === null) return; await apiPatch(`/admin/exam-mode-policies/${policy.id}`, { description }); await examPolicies.reload(); }}>調整說明</Button></div>)}</div>
          </Card>
          <Card title="🔐 學習中心功能總控台" subtitle="集中管理學習中心所有功能：開放、關閉、維護、修復，以及使用角色與提示文字。設定會寫入後端並留下管理紀錄。">
            <div className="mb-3 grid gap-2 text-xs leading-5 text-muted sm:grid-cols-4"><div className="rounded-xl border border-teal-400/20 bg-teal-400/5 p-2"><b className="text-[#0B3D36]">開放</b><br />使用者正常使用</div><div className="rounded-xl border border-rose-400/20 bg-rose-400/5 p-2"><b className="text-[#C92A2E]">關閉</b><br />暫停入口與使用</div><div className="rounded-xl border border-[#B45309]/20 bg-[#B45309]/5 p-2"><b className="text-[#92400e]">維護</b><br />顯示維護提示</div><div className="rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-2"><b className="text-[#0b6fa4]">修復</b><br />標示正在修復問題</div></div>
            <div className="space-y-2">{STUDY_CENTER_FEATURES.map(([featureKey, label]) => { const saved = featureCustomizations.data?.features.find((item) => item.feature === featureKey); const mode = typeof saved?.config?.mode === "string" ? saved.config.mode : saved ? (saved.enabled ? "enabled" : "disabled") : "enabled"; const tone = mode === "enabled" ? "green" : mode === "maintenance" ? "gold" : mode === "repair" ? "cyan" : "rose"; return <div key={featureKey} className="glass-soft flex flex-wrap items-center justify-between gap-3 rounded-xl p-3"><div className="min-w-0"><p className="text-sm font-semibold">{label}</p><p className="mt-0.5 text-xs text-muted">{saved?.config?.message ? String(saved.config.message) : "可自訂狀態與使用提示"} ・允許：{saved?.allowedRoles?.join("、") ?? "student"}</p></div><div className="flex items-center gap-2"><Badge tone={tone}>{mode === "enabled" ? "開放" : mode === "disabled" ? "關閉" : mode === "maintenance" ? "維護" : "修復"}</Badge><Select value={mode} className="!w-auto !py-1.5 text-xs" onChange={async (event) => { const nextMode = event.target.value; const message = window.prompt("使用者看到的提示（可留空）", typeof saved?.config?.message === "string" ? saved.config.message : ""); if (message === null) return; await apiPut(`/admin/feature-customizations/${featureKey}`, { label, enabled: nextMode === "enabled", allowedRoles: saved?.allowedRoles ?? ["student"], config: { ...(saved?.config ?? {}), mode: nextMode, message } }); await featureCustomizations.reload(); }}><option value="enabled">開放</option><option value="disabled">關閉</option><option value="maintenance">維護</option><option value="repair">修復中</option></Select></div></div>; })}</div>
          </Card>
        </div>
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
            <div className="mt-3 grid gap-2 text-xs sm:grid-cols-2"><label className="flex items-center gap-2"><input type="checkbox" checked={logoWatermark.freeMembers} onChange={(event) => setLogoWatermark({ ...logoWatermark, freeMembers: event.target.checked })} className="accent-[#B45309]" />一般／免費會員套用浮水印</label><label className="flex items-center gap-2"><input type="checkbox" checked={logoWatermark.proMembers} onChange={(event) => setLogoWatermark({ ...logoWatermark, proMembers: event.target.checked })} className="accent-[#B45309]" />PRO 會員套用浮水印</label></div>
            <div className="mt-3 flex flex-wrap gap-3 text-xs"><span className="w-full font-semibold text-[#92400e]">套用格式</span>{([["ai-images", "AI 圖片"], ["pdf-exports", "PDF"], ["docx-exports", "Word"], ["xlsx-exports", "Excel"]] as const).map(([key, label]) => <label key={key} className="flex items-center gap-2"><input type="checkbox" checked={logoWatermark.scope.includes(key)} onChange={(event) => setLogoWatermark({ ...logoWatermark, scope: event.target.checked ? [...logoWatermark.scope, key] : logoWatermark.scope.filter((item) => item !== key) })} className="accent-[#B45309]" />{label}</label>)}</div>
            <Button size="sm" className="mt-3" onClick={async () => { try { await apiPut("/admin/settings/ai_logo_watermark", { value: { ...logoWatermark, logo: "/brand/studynova-logo-square-192.png" } }); await platformSettings.reload(); toast.push("success", "Logo 浮水印政策已儲存"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存浮水印政策</Button>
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

      {tab === "essay" && (
        <Card title="英文作文批改服務設定" subtitle="服務狀態、PRO 限制、Nova 消耗與配額由 Backend 驗證；前端只負責顯示與提交設定。">
          {essayService.loading && <Skeleton lines={4} />}
          {essayService.error && <ErrorState message={essayService.error} onRetry={essayService.reload} />}
          {essayService.data?.service && <EssayServiceEditor value={essayService.data.service} onSaved={essayService.reload} toast={toast} />}
        </Card>
      )}

      {tab === "shop" && (
        <Card title="▧ Novi 商城管理" subtitle="調整 Nova 價格與上架狀態；下架或重新上架時會自動建立公告並通知使用者。">
          <div className="mb-4 rounded-2xl border border-rose-300/25 bg-rose-300/5 p-4">
            <div className="flex flex-wrap items-start justify-between gap-3"><div><p className="font-semibold text-[#C92A2E]">全域商業化存取</p><p className="mt-1 text-xs leading-5 text-muted">關閉後 Backend 會拒絕購買 API，不只是隱藏按鈕；管理員授予 Pro、優惠碼與既有會員不受影響。</p></div><Badge tone={commerceAccess.shopEnabled || commerceAccess.proPurchaseEnabled ? "gold" : "muted"}>{commerceAccess.shopEnabled || commerceAccess.proPurchaseEnabled ? "部分開放" : "目前關閉"}</Badge></div>
            <div className="mt-3 grid gap-2 sm:grid-cols-2"><label className="flex items-center gap-2 rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><input type="checkbox" checked={commerceAccess.shopEnabled} onChange={(event) => setCommerceAccess({ ...commerceAccess, shopEnabled: event.target.checked })} className="accent-[#1cb0f6]" />開放 Novi 商店</label><label className="flex items-center gap-2 rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><input type="checkbox" checked={commerceAccess.proPurchaseEnabled} onChange={(event) => setCommerceAccess({ ...commerceAccess, proPurchaseEnabled: event.target.checked })} className="accent-[#B45309]" />開放 Nova Pro 自行購買／兌換</label></div>
            <Button size="sm" className="mt-3" onClick={async () => { try { await apiPut("/admin/settings/commerce_access", { value: commerceAccess }); await platformSettings.reload(); toast.push("success", "商業化存取設定已儲存，Backend 立即生效"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存全域設定</Button>
          </div>
          {shop.loading && <Skeleton lines={5} />}
          {shop.error && <ErrorState message={shop.error} onRetry={shop.reload} />}
          <div className="overflow-x-auto scroll-thin">
            <table className="w-full min-w-[760px] text-xs">
              <thead><tr className="text-left text-muted"><th className="pb-2">商品</th><th className="pb-2">分類</th><th className="pb-2">限制</th><th className="pb-2 text-right">Nova 價格</th><th className="pb-2 text-center">上架</th></tr></thead>
              <tbody>
                {shop.data?.items.map((item) => (
                  <tr key={item.id} className="border-t border-[var(--line)]">
                    <td className="py-2"><p className="font-medium">{item.name}</p><p className="text-[10px] text-muted">{item.description}</p></td>
                    <td className="py-2 text-muted">{item.category}</td>
                    <td className="py-2">{item.proOnly ? <Badge tone="gold">PRO</Badge> : "—"}</td>
                    <td className="py-2 text-right"><input type="number" min={0} max={100000} defaultValue={item.priceNova} onBlur={async (e) => { const priceNova = Number(e.target.value); if (!Number.isInteger(priceNova) || priceNova < 0) return toast.push("error", "價格必須是 0 以上整數"); try { await apiPatch(`/admin/shop/items/${item.id}`, { priceNova }); toast.push("success", `${item.name} 價格已更新`); await shop.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }} className="w-24 rounded border border-[var(--line)] bg-[#f1f5f9] px-1.5 py-1 text-right" /></td>
                    <td className="py-2 text-center"><input type="checkbox" checked={item.enabled} onChange={async (e) => { try { await apiPatch(`/admin/shop/items/${item.id}`, { enabled: e.target.checked, announce: true }); toast.push("success", e.target.checked ? "商品已上架並發出公告" : "商品已下架並發出公告"); await shop.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }} className="accent-[#8b5cf6]" /></td>
                  </tr>
                ))}
              </tbody>
            </table>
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
            {announcementTemplates.data?.templates.map((preset) => <div key={preset.id} className="glass-soft p-3"><div className="flex items-start justify-between gap-2"><div><p className="text-sm font-semibold">{preset.icon} {preset.name}</p><p className="mt-1 text-xs text-muted">{preset.body}</p></div><Badge tone="muted">模板</Badge></div><p className="mt-2 text-[11px] text-[#0b6fa4]">預設 CTA：{preset.ctaLabel || "無"}・{preset.ctaUrl || "無連結"}</p><Button size="sm" variant="outline" className="mt-3" onClick={() => { const settings = preset.defaultSettings ?? {}; setAnnForm({ ...annForm, title: preset.title, body: preset.body, link: preset.ctaUrl || annForm.link, announcementType: preset.announcementType, ctaLabel: preset.ctaLabel, ctaUrl: preset.ctaUrl, marquee: settings.marquee === true, importance: typeof settings.importance === "string" ? settings.importance : annForm.importance, status: "draft" }); setAnnOpen(true); }}>套用此範例</Button></div>)}
          </div>
        </Card>
        <Card title="⌁ 推播測試" subtitle="可選擇全部使用者、PRO、一般使用者或管理員／後台權力擁有者；每位符合條件者都會建立站內通知並嘗試發送 Web Push。">
          <div className="grid gap-2 sm:grid-cols-3">
            <Field label="測試範例">
              <Select value="custom" onChange={(e) => {
                const examples: Record<string, typeof pushForm> = {
                  custom: pushForm,
                  welcome: { title: "StudyNova 今日摘要", message: "今日任務與學習摘要已更新，請前往 Dashboard 查看。", link: "/dashboard", audience: "all" },
                  inactive: { title: "StudyNova 複習提醒", message: "你的錯題與學習紀錄已保留，請前往學習中心查看待複習內容。", link: "/study", audience: "users" },
                  weekly: { title: "🏁 每週小考開放", message: "準備好和好友比一場了嗎？現在就來挑戰！", link: "/weekly", audience: "all" },
                  reward: { title: "🎁 限定獎勵解鎖", message: "完成今日任務即可領取 Nova，快來看看！", link: "/profile?tab=nova", audience: "pro" },
                };
                setPushForm(examples[e.target.value] ?? examples.custom);
              }}>
                <option value="custom">自訂內容</option><option value="welcome">歡迎回來</option><option value="inactive">久未登入</option><option value="weekly">每週小考</option><option value="reward">限定獎勵</option>
              </Select>
            </Field>
            <Field label="收件身分組"><Select value={pushForm.audience} onChange={(e) => setPushForm({ ...pushForm, audience: e.target.value })}><option value="all">全部啟用帳號</option><option value="pro">PRO 使用者</option><option value="users">一般使用者</option><option value="admin">管理員／後台權力擁有者</option></Select></Field>
            <Field label="標題"><Input value={pushForm.title} onChange={(e) => setPushForm({ ...pushForm, title: e.target.value })} /></Field>
            <Field label="跳轉連結"><Input value={pushForm.link} onChange={(e) => setPushForm({ ...pushForm, link: e.target.value })} /></Field>
          </div>
          <Field label="通知內容"><Textarea value={pushForm.message} onChange={(e) => setPushForm({ ...pushForm, message: e.target.value })} /></Field>
          <Button size="sm" className="mt-2" onClick={async () => { try { const result = await apiPost<{ targets: number; subscribedUsers: number; pushAttempted: number; pushFailed: number; notified: number; pushSent: number; configured: boolean }>("/admin/push/test", pushForm); setPushResult(result); toast.push("success", `目標 ${result.targets} 人，已訂閱 ${result.subscribedUsers} 人，Web Push 實際送達 ${result.pushSent} 台裝置`); } catch (err) { toast.push("error", errorMessage(err)); } }}>立即發送給選定身分組</Button>
          {pushResult && <p className="mt-2 text-xs text-muted">最近一次：目標 {pushResult.targets} 人・已訂閱 {pushResult.subscribedUsers} 人・嘗試 {pushResult.pushAttempted} 人・失敗 {pushResult.pushFailed} 人・站內通知 {pushResult.notified} 人・Web Push 實際送達 {pushResult.pushSent} 台・VAPID {pushResult.configured ? "已設定" : "未設定（僅站內通知）"}{pushResult.subscribedUsers < pushResult.targets ? "・部分使用者尚未在裝置開啟推播" : ""}{pushResult.pushFailed > 0 ? "・請重新開啟推播以更新訂閱" : ""}</p>}
        </Card>
        <Card title="▤ 公告管理｜實際公告" subtitle="這裡管理已建立、發布、草稿、排程或已過期的實際公告；只有這裡的公告資料會影響學生端。" action={<Button size="sm" onClick={() => { setSelectedAnnouncementTemplate(""); setAnnForm({ ...annForm, status: "draft", title: "", body: "", ctaLabel: "", ctaUrl: "" }); setAnnOpen(true); }}>＋ 建立公告</Button>}>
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
      {tab === "act" && (
        <Card title="◇ 活動" action={<Button size="sm" onClick={() => setActOpen(true)}>＋ 建立活動</Button>}>
          {acts.loading && <Skeleton lines={3} />}
          <div className="grid gap-2 sm:grid-cols-2">
            {acts.data?.activities.map((a) => (
              <div key={a.id} className="glass-soft p-3 text-sm">
                <div className="flex items-center justify-between gap-2">
                  <span className="font-medium">
                    {a.cover} {a.title}
                  </span>
                  <Badge tone={a.published ? "green" : "muted"}>{a.published ? "已發布" : "草稿"}</Badge>
                </div>
                <p className="text-[11px] text-muted">
                  {a.goalMetric} ≥ {a.goalValue}・+{a.rewardNova} Nova
                </p>
                <p className="text-[11px] text-muted">
                  {formatTaipeiDate(a.startsAt)} ~ {formatTaipeiDate(a.endsAt)}・參加 {a.participants}・完成 {a.completed}
                </p>
                <div className="mt-1.5 flex gap-2 text-xs">
                  <button
                    className="underline"
                    onClick={async () => {
                      await apiPatch(`/admin/activities/${a.id}`, { published: !a.published });
                      await acts.reload();
                    }}
                  >
                    {a.published ? "取消發布" : "發布"}
                  </button>
                  <button
                    className="underline"
                    onClick={async () => {
                      await apiPost(`/admin/activities/${a.id}/duplicate`);
                      toast.push("success", "已複製活動");
                      await acts.reload();
                    }}
                  >
                    複製
                  </button>
                  <button
                    className="text-[#C92A2E] underline"
                    onClick={async () => {
                      await apiDelete(`/admin/activities/${a.id}`);
                      await acts.reload();
                    }}
                  >
                    刪除
                  </button>
                </div>
              </div>
            ))}
            {!acts.loading && !acts.data?.activities.length && <EmptyState icon="◇" title="尚未建立活動" />}
          </div>
        </Card>
      )}

      {tab === "coupon" && (
        <Card title="▧ 優惠碼">
          <div className="mb-3 rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-xs text-muted">你可以直接輸入自訂優惠碼，也可以讓系統產生唯一的 <span className="font-mono text-[#1cb0f6]">SN-XXXXXXXX</span> 代碼；產生後仍可手動修改，再按下建立。</div>
          <div className="grid gap-2 sm:grid-cols-4">
            <Field label="代碼">
              <div className="flex gap-2"><Input className="min-w-0 flex-1 font-mono uppercase" placeholder="例如：WELCOME100" value={couponForm.code} onChange={(e) => setCouponForm({ ...couponForm, code: e.target.value.toUpperCase() })} /><Button type="button" size="sm" variant="ghost" onClick={async () => { try { const result = await apiPost<{ code: string }>("/admin/coupons/generate"); setCouponForm((current) => ({ ...current, code: result.code })); toast.push("success", "已產生唯一優惠碼"); } catch (err) { toast.push("error", errorMessage(err)); } }}>自動生成</Button></div>
            </Field>
            <Field label="類型">
              <Select value={couponForm.kind} onChange={(e) => setCouponForm({ ...couponForm, kind: e.target.value })}>
                <option value="nova">Nova</option>
                <option value="xp">XP</option>
                <option value="pro">Nova Pro 天數</option>
              </Select>
            </Field>
            <Field label="數值">
              <Input type="number" value={couponForm.value} onChange={(e) => setCouponForm({ ...couponForm, value: Number(e.target.value) })} />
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
                await apiPost("/admin/coupons", couponForm);
                toast.push("success", "優惠碼已建立");
                setCouponForm({ code: "", kind: "nova", value: 100, maxRedemptions: 50 });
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
                  {c.kind} +{c.value}・{c.redeemedCount}/{c.maxRedemptions}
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

      {tab === "bank" && (
        <div className="space-y-4">
        <Card title="◇ AI Question Studio｜Expert Settings" subtitle="先儲存專業出題規則，再生成草稿。伺服器會再次驗證設定，並保留人工審核流程。">
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <Field label="資料嚴格度"><Select value={expertSettings.sourceStrictness} onChange={(e) => setExpertSettings({ ...expertSettings, sourceStrictness: e.target.value })}><option value="strict">嚴格：只用參考資料</option><option value="guided">引導：參考資料優先</option><option value="creative">創意：允許延伸</option></Select></Field>
            <Field label="Bloom 認知層級"><Select value={expertSettings.bloomLevel} onChange={(e) => setExpertSettings({ ...expertSettings, bloomLevel: e.target.value })}><option value="remember">記憶</option><option value="understand">理解</option><option value="apply">應用</option><option value="analyze">分析</option><option value="evaluate">評鑑</option><option value="create">創造</option></Select></Field>
            <Field label="干擾選項策略"><Select value={expertSettings.distractorStrategy} onChange={(e) => setExpertSettings({ ...expertSettings, distractorStrategy: e.target.value })}><option value="plausible">合理干擾</option><option value="misconception">常見迷思</option><option value="mixed">混合</option><option value="none">不產生</option></Select></Field>
            <Field label="情境風格"><Select value={expertSettings.scenarioStyle} onChange={(e) => setExpertSettings({ ...expertSettings, scenarioStyle: e.target.value })}><option value="direct">直接題幹</option><option value="balanced">平衡</option><option value="real_world">生活情境</option><option value="exam">正式考試</option></Select></Field>
            <Field label="品質門檻"><Input type="number" min={50} max={100} value={expertSettings.qualityThreshold} onChange={(e) => setExpertSettings({ ...expertSettings, qualityThreshold: Number(e.target.value) })} /></Field>
            <Field label="模型溫度"><Input type="number" min={0} max={0.8} step={0.1} value={expertSettings.temperature} onChange={(e) => setExpertSettings({ ...expertSettings, temperature: Number(e.target.value) })} /></Field>
            <Field label="最多重試次數"><Input type="number" min={0} max={3} value={expertSettings.maxRetries} onChange={(e) => setExpertSettings({ ...expertSettings, maxRetries: Number(e.target.value) })} /></Field>
            <Field label="參考資料優先級"><Select value={expertSettings.referencePriority} onChange={(e) => setExpertSettings({ ...expertSettings, referencePriority: e.target.value })}><option value="reference_only">只允許參考資料</option><option value="reference_first">參考資料優先</option><option value="knowledge_allowed">允許一般知識</option></Select></Field>
          </div>
          <div className="mt-3 flex flex-wrap gap-3 text-xs"><label className="flex items-center gap-2"><input type="checkbox" checked={expertSettings.requireAnswerVerification} onChange={(e) => setExpertSettings({ ...expertSettings, requireAnswerVerification: e.target.checked })} className="accent-[#8b5cf6]" />答案必須驗證</label><label className="flex items-center gap-2"><input type="checkbox" checked={expertSettings.requireExplanation} onChange={(e) => setExpertSettings({ ...expertSettings, requireExplanation: e.target.checked })} className="accent-[#8b5cf6]" />解析必填</label><label className="flex items-center gap-2"><input type="checkbox" checked={expertSettings.avoidDuplicates} onChange={(e) => setExpertSettings({ ...expertSettings, avoidDuplicates: e.target.checked })} className="accent-[#8b5cf6]" />避免重複</label><label className="flex items-center gap-2"><input type="checkbox" checked={expertSettings.avoidSensitiveContent} onChange={(e) => setExpertSettings({ ...expertSettings, avoidSensitiveContent: e.target.checked })} className="accent-[#8b5cf6]" />避免敏感內容</label></div>
          <Button className="mt-3" onClick={async () => { try { await apiPut("/admin/settings/ai_question_studio_expert_settings", { value: expertSettings }); toast.push("success", "Expert Settings 已儲存，之後出題會自動套用"); } catch (err) { toast.push("error", errorMessage(err)); } }}>儲存 Expert Settings</Button>
        </Card>
        <Card title={`▦ 題庫（目前 ${bank.data?.total ?? 0} 題）`} subtitle="可直接上傳 PDF／圖片，系統會在線上儲存、解析、去重並匯入題庫">
          <div className="mb-4 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-rose-300/30 bg-rose-300/5 p-4"><div><p className="font-semibold">全庫重複題清理</p><p className="mt-1 text-xs text-muted">以科目、題幹與答案比對，保留最早建立的一題；刪除前會再次要求確認。</p></div><Button size="sm" variant="ghost" disabled={dedupeBusy} onClick={async () => { if (!window.confirm("確定要檢查並刪除目前所有重複題目嗎？此操作會刪除重複資料，且無法復原。")) return; setDedupeBusy(true); try { const result = await apiPost<{ checked: number; duplicateGroups: number; deleted: number; remaining: number; elapsedSeconds: number }>("/admin/questions/deduplicate", { confirm: true }); toast.push("success", `清理完成：刪除 ${result.deleted} 題，剩餘 ${result.remaining} 題，耗時 ${formatDuration(result.elapsedSeconds)}`); await Promise.all([bank.reload(), questionBanks.reload()]); } catch (err) { toast.push("error", errorMessage(err)); } finally { setDedupeBusy(false); } }}>{dedupeBusy ? "清理中…" : "檢查並刪除重複題"}</Button></div>
          <div className="mb-4 rounded-2xl border border-amber-300/30 bg-amber-300/5 p-4"><div className="flex flex-wrap items-center justify-between gap-3"><div><p className="font-semibold">7000 單字中翻英題庫</p><p className="mt-1 text-xs leading-5 text-muted">直接從 daily_words 逐字建立對應題目，不交給 AI 猜題、不會只生成 1 題；每個單字只建立 1 題，可重複執行而不會重複匯入。</p></div><Button size="sm" variant="gold" disabled={vocabBankBusy} onClick={async () => { setVocabBankBusy(true); try { const result = await apiPost<{ selected: number; imported: number; skipped: number }>("/admin/questions/generate-vocabulary", { level: "senior", count: 7000, direction: "zh2en", sourceLabel: "高中7000單字中翻英題庫" }); toast.push("success", `7000單字處理完成：選取 ${result.selected} 題，新增 ${result.imported} 題，已存在 ${result.skipped} 題`); await bank.reload(); } catch (err) { toast.push("error", errorMessage(err)); } finally { setVocabBankBusy(false); } }}>{vocabBankBusy ? "正在建立7000題…" : "建立7000題中翻英"}</Button></div></div>
          <div className="mb-4 rounded-2xl border border-violet-300/30 bg-violet-300/5 p-4"><div className="flex flex-wrap items-start justify-between gap-3"><div><p className="font-semibold">✦ AI 出題中心（草稿模式）</p><p className="mt-1 text-xs leading-5 text-muted">先生成、驗證與人工審核；不會直接發布給學生。可指定科目、章節、題型、難度與參考資料。</p></div><Badge tone="gold">Human Review</Badge></div><div className="mt-3 grid gap-2 sm:grid-cols-4"><Field label="科目"><Input value={aiGenForm.subject} onChange={(e) => setAiGenForm({ ...aiGenForm, subject: e.target.value })} /></Field><Field label="學段"><Select value={aiGenForm.educationLevel} onChange={(e) => setAiGenForm({ ...aiGenForm, educationLevel: e.target.value })}><option value="junior">國中／Junior</option><option value="senior">高中／Senior</option></Select></Field><Field label="年級"><Input value={aiGenForm.grade} onChange={(e) => setAiGenForm({ ...aiGenForm, grade: e.target.value })} placeholder="高一" /></Field><Field label="章節／主題"><Input value={aiGenForm.chapter} onChange={(e) => setAiGenForm({ ...aiGenForm, chapter: e.target.value })} placeholder="第三章" /></Field><Field label="題型"><Select value={aiGenForm.types} onChange={(e) => setAiGenForm({ ...aiGenForm, types: e.target.value })}><option value="single">單選</option><option value="multiple">多選</option><option value="truefalse">判斷</option><option value="fill">填空</option><option value="short">簡答</option><option value="calculation">計算</option></Select></Field><Field label="難度"><Select value={aiGenForm.difficulty} onChange={(e) => setAiGenForm({ ...aiGenForm, difficulty: e.target.value })}><option value="easy">簡單</option><option value="normal">中等</option><option value="hard">困難</option><option value="exam">極難／考試</option></Select></Field><Field label="題數（最多 100）"><Input type="number" min={1} max={100} value={aiGenForm.count} onChange={(e) => setAiGenForm({ ...aiGenForm, count: Math.max(1, Math.min(100, Number(e.target.value) || 1)) })} /></Field><Field label="主題"><Input value={aiGenForm.topic} onChange={(e) => setAiGenForm({ ...aiGenForm, topic: e.target.value })} /></Field><div className="flex items-end"><Button full onClick={async () => { try { let result: NonNullable<typeof aiGenResult>; if (aiGenFile) { const form = new FormData(); form.append("file", aiGenFile); form.append("subject", aiGenForm.subject); form.append("educationLevel", aiGenForm.educationLevel); form.append("count", String(aiGenForm.count)); form.append("difficulty", aiGenForm.difficulty); form.append("prompt", aiGenForm.prompt); form.append("referenceText", aiGenForm.referenceText); result = await apiPost<NonNullable<typeof aiGenResult>>("/admin/questions/generate-file", form); } else { result = await apiPost<NonNullable<typeof aiGenResult>>("/admin/questions/generate", { ...aiGenForm, types: [aiGenForm.types], educationLevel: aiGenForm.educationLevel, referenceText: aiGenForm.referenceText }); } setAiGenResult(result); toast.push("success", `已生成 ${result.summary.generated} 題草稿，請逐題審核`); } catch (err) { toast.push("error", errorMessage(err)); } }}>生成草稿</Button></div></div><div className="mt-2 rounded-xl border border-dashed border-violet-300/30 p-3"><label className="text-xs font-semibold text-[#6d28d9]">參考檔案（可選，科目必填）</label><input className="mt-2 block w-full text-xs" type="file" accept=".pdf,.png,.jpg,.jpeg,.webp,.txt,.csv,.json,.md,image/*,application/pdf" onChange={(e) => setAiGenFile(e.target.files?.[0] ?? null)} /><p className="mt-1 text-[11px] text-muted">支援 PDF、圖片、TXT、CSV、JSON、Markdown，單檔最多 18MB。檔案會交給 AI 解析後產生待審核草稿。</p>{aiGenFile && <p className="mt-1 text-xs text-[#6d28d9]">已選：{aiGenFile.name}</p>}</div><Textarea className="mt-2" value={aiGenForm.referenceText} onChange={(e) => setAiGenForm({ ...aiGenForm, referenceText: e.target.value })} placeholder="也可以貼上教材、課綱或筆記；AI 將以此作為參考資料" /><Textarea className="mt-2" value={aiGenForm.prompt} onChange={(e) => setAiGenForm({ ...aiGenForm, prompt: e.target.value })} placeholder="自然語言要求，例如：請加入生活情境並避免重複題目" />{aiGenResult && <div className="mt-3 max-h-80 space-y-2 overflow-auto rounded-xl bg-[#f1f5f9] p-2 text-xs"><p className="font-semibold">生成 {aiGenResult.summary.generated} 題・通過 {aiGenResult.summary.ready}・警告 {aiGenResult.summary.warnings}・錯誤 {aiGenResult.summary.errors}</p>{aiGenResult.drafts.map((draft, index) => <div key={index} className="rounded-lg border border-[#e2e8f0] p-2"><div className="flex justify-between gap-2"><span>{index + 1}. {String(draft.stem)}</span><Badge tone={draft.status === "READY" ? "green" : "gold"}>{String(draft.status)}</Badge></div><p className="mt-1 text-muted">{String(draft.type)}・答案：{Array.isArray(draft.answer) ? draft.answer.join("／") : String(draft.answer ?? "未確認")}</p>{Array.isArray(draft.issues) && draft.issues.map((issue, issueIndex) => <p key={issueIndex} className="text-[#92400e]">{String((issue as Record<string, unknown>).message)}</p>)}</div>)}</div>}</div>
          <div className="mb-4 rounded-2xl border border-teal-300/30 bg-teal-300/5 p-4">
            <div className="flex flex-wrap items-end gap-2"><Field label="建立題庫"><Input value={newQuestionBankName} onChange={(e) => setNewQuestionBankName(e.target.value)} placeholder="例如：高一英文第一次段考" /></Field><Field label="題庫分類"><Select value={newQuestionBankKind} onChange={(e) => setNewQuestionBankKind(e.target.value as "exclusive" | "challenge")}><option value="exclusive">一般專屬題庫</option><option value="challenge">挑戰／PK 題庫</option></Select></Field><Button size="sm" onClick={async () => { if (!newQuestionBankName.trim()) return; try { await apiPost("/admin/question-banks", { name: newQuestionBankName.trim(), subject: "其他", bankKind: newQuestionBankKind, description: newQuestionBankKind === "challenge" ? "競賽中心專用題庫" : "由管理員建立的專屬題庫" }); setNewQuestionBankName(""); await questionBanks.reload(); toast.push("success", "專屬題庫已建立"); } catch (err) { toast.push("error", errorMessage(err)); } }}>建立題庫</Button></div>
            <div className="mt-3 grid gap-2 sm:grid-cols-[minmax(0,1fr)_auto] sm:items-end"><Field label="匯入目標題庫"><Select value={selectedQuestionBankId} onChange={(e) => setSelectedQuestionBankId(e.target.value)}><option value="">不指定（依一般分類）</option>{questionBanks.data?.banks.map(({ bank, questionCount }) => <option key={bank.id} value={bank.id}>{bank.name}・目前 {questionCount} 題・{bank.status}</option>)}</Select></Field><div className="flex gap-2"><Button size="sm" variant="ghost" onClick={async () => { try { if (selectedQuestionBankId) { const result = await apiPost<{ rebound: number; questionCount: number }>(`/admin/question-banks/${selectedQuestionBankId}/reconcile`, {}); toast.push("success", `題庫已對帳：重新綁定 ${result.rebound} 題，目前共 ${result.questionCount} 題`); } await questionBanks.reload(); await bank.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>重新整理／對帳題庫</Button><Button size="sm" variant="ghost" onClick={async () => { const name = window.prompt("新題庫名稱"); if (!name?.trim()) return; try { const result = await apiPost<{ bank: { id: string } }>("/admin/question-banks", { name: name.trim(), subject: "其他", bankKind: "challenge", description: "競賽中心專用題庫" }); await questionBanks.reload(); setSelectedQuestionBankId(result.bank.id); toast.push("success", "題庫已建立並已選為本次匯入目標"); } catch (err) { toast.push("error", errorMessage(err)); } }}>＋建立題庫</Button></div></div>
            <div className="mt-3 flex flex-wrap gap-2 text-xs text-muted">{questionBanks.data?.banks.map(({ bank, questionCount }) => <span key={bank.id} className={`rounded-full border px-2 py-1 ${selectedQuestionBankId === bank.id ? "border-[#1cb0f6]/60 bg-[#1cb0f6]/10 text-[#E3F3FB]" : "border-teal-300/20"}`}>{bank.name}：{questionCount} 題</span>)}</div>
          </div>
          <div className="mb-4 rounded-2xl border border-[#1cb0f6]/30 bg-[#1cb0f6]/5 p-4">
            <div className="flex flex-wrap items-start justify-between gap-3"><div><p className="font-semibold">▤ 線上匯入題目檔案</p><p className="mt-1 text-xs leading-5 text-muted">PDF、PNG、JPG、WEBP、MP3、WAV、M4A，單檔最多 50MB。AI 會掃描整份文件與最後幾頁；無法確認的題目保留並標記 NEEDS_REVIEW。</p></div><Badge tone="cyan">Vercel Blob ・ AI OCR</Badge></div>
            <div className="mt-3 flex gap-2"><Button size="sm" variant={bankImportMode === "manual" ? "gold" : "ghost"} onClick={() => setBankImportMode("manual")}>手動設定</Button><Button size="sm" variant={bankImportMode === "auto" ? "gold" : "ghost"} onClick={() => setBankImportMode("auto")}>自動分析</Button><span className="self-center text-xs text-muted">{bankImportMode === "auto" ? "上傳後由 AI 判斷科目、題型、學段、題數並自動命名" : "自行指定分類、來源與目標題庫"}</span></div>{bankImportMode === "manual" && <div className="mt-3 grid gap-2 sm:grid-cols-3"><Field label="題庫分類"><Input value={bankUploadMeta.category} onChange={(e) => setBankUploadMeta({ ...bankUploadMeta, category: e.target.value })} placeholder="例如：高中英文" /></Field><Field label="來源名稱"><Input value={bankUploadMeta.source} onChange={(e) => setBankUploadMeta({ ...bankUploadMeta, source: e.target.value })} placeholder="例如：高一週考 PDF" /></Field><Field label="目標題庫"><Select value={selectedQuestionBankId} onChange={(e) => setSelectedQuestionBankId(e.target.value)}><option value="">不指定（依一般分類）</option>{questionBanks.data?.banks.map(({ bank, questionCount }) => <option key={bank.id} value={bank.id}>{bank.name}（目前 {questionCount} 題）</option>)}</Select></Field></div>}
            <label className={`mt-3 flex min-h-24 cursor-pointer items-center justify-center rounded-xl border border-dashed transition ${bankUploadBusy ? "cursor-wait border-[#e2e8f0] opacity-60" : "border-[#1cb0f6]/50 hover:bg-[#f1f5f9]"}`}><input type="file" accept=".pdf,.png,.jpg,.jpeg,.webp,.heic,.json,.csv,.txt,.docx,.xls,.xlsx,audio/*,application/pdf,application/json,text/csv,text/plain" multiple disabled={bankUploadBusy} className="sr-only" onChange={(e) => { setPendingBankFiles(Array.from(e.target.files ?? [])); e.target.value = ""; }} /><span className="text-center text-sm">{bankUploadBusy ? "正在上傳檔案…" : "點擊選擇 PDF、圖片、JSON、CSV、TXT、Word 或 Excel（可多選）"}<span className="mt-1 block text-xs text-muted">文字題庫會直接解析；PDF／圖片／音檔會交給 AI 分析。上傳後會顯示逐檔進度，完成後先預覽再確認匯入</span></span></label><div className="mt-3 flex flex-wrap items-center gap-2"><Button size="sm" disabled={!pendingBankFiles.length || bankUploadBusy} onClick={() => void startBankImport(pendingBankFiles, bankImportMode)}>{bankUploadBusy ? "處理中…" : `開始${bankImportMode === "auto" ? "自動" : "手動"}分析`}</Button>{pendingBankFiles.length > 0 && <span className="text-xs text-muted">已選 {pendingBankFiles.length} 個檔案：{pendingBankFiles.map((file) => file.name).join("、")}</span>}</div>
            {autoMetadata && <div className="mt-3 rounded-xl border border-[#D9F2EE]/30 bg-[#D9F2EE]/5 p-3 text-xs"><p className="font-semibold">自動分析結果：{autoMetadata.name}</p><p className="mt-1 text-muted">科目：{autoMetadata.subject}・學段：{autoMetadata.level}・主要題型：{autoMetadata.type}・分類：{autoMetadata.category}・題數：{importJob?.totalQuestions ?? 0}</p></div>}{importJob && <div className="mt-3 rounded-xl bg-[#f1f5f9] p-3"><div className="flex flex-wrap justify-between gap-2 text-xs"><span>{importJob.status === "ready" ? "分析完成，等待確認" : importJob.status === "importing" ? "正在寫入題庫…" : importJob.status === "confirmed" ? "已確認匯入" : "AI 分析中…"}</span><span>{importJob.processedFiles}/{importJob.totalFiles} 個檔案・已分析 {importJob.totalQuestions} 題・{importJob.status === "importing" || importJob.status === "confirmed" ? `已匯入 ${importJob.acceptedQuestions} 題` : "待確認寫入"}</span></div><div className="mt-2 h-2 overflow-hidden rounded-full bg-[#f1f5f9]"><div className="h-full rounded-full bg-[#1cb0f6] transition-all" style={{ width: `${importJob.progress}%` }} /></div><div className="mt-2 flex flex-wrap justify-between gap-2 text-[11px] text-muted"><span>{importJob.analysisTotalChunks > 0 ? `PDF 分段 ${importJob.analysisProcessedChunks}/${importJob.analysisTotalChunks}` : "正在讀取檔案並建立分析分段…"}</span><span>{importJob.status === "ready" || importJob.status === "confirmed" ? `分析耗時：${formatDuration(importJob.analysisElapsedSeconds)}` : `預估剩餘：${formatEta(importJob.estimatedSecondsRemaining)}`}</span></div><div className="mt-2 text-[11px] text-muted">重複題已自動略過：{importJob.duplicateQuestions ?? 0} 題；確認後會回報題庫剩餘總數。</div>{importJob.status === "ready" && <div className="mt-3 flex items-center justify-between gap-2"><span className="text-xs text-muted">請先檢查下方題目預覽，確認後才會正式寫入題庫。</span>{bankImportMode === "auto" && <Button size="sm" variant="ghost" onClick={async () => { try { const res = await apiPost<{ metadata: { name: string; category: string; subject: string; type: string; level: string } }>(`/admin/question-imports/${importJob.id}/auto-metadata`, {}); setAutoMetadata(res.metadata); toast.push("success", `已自動命名：${res.metadata.name}`); } catch (err) { toast.push("error", errorMessage(err)); } }}>自動分析並命名</Button>}<Button size="sm" onClick={async () => { try { const currentJob = importJob; setImportJob({ ...currentJob, status: "importing", acceptedQuestions: 0 }); void watchImport(currentJob.id); const result = await apiPost<{ imported: number; skipped: number; duplicateSkipped: number; questionBankCount: number | null; analysisElapsedSeconds: number }>(`/admin/question-imports/${currentJob.id}/confirm`, {}); setImportJob((latest) => latest ? { ...latest, status: "confirmed", acceptedQuestions: result.imported, progress: 100 } : latest); toast.push("success", `已新增 ${result.imported} 題、略過 ${result.skipped} 題（重複 ${result.duplicateSkipped} 題），耗時 ${formatDuration(result.analysisElapsedSeconds)}${result.questionBankCount === null ? "" : `；題庫目前剩餘 ${result.questionBankCount} 題`}`); await Promise.all([bank.reload(), questionBanks.reload()]); } catch (err) { toast.push("error", errorMessage(err)); } }}>確認匯入</Button></div>}{importJob.errorMessage && <p className="mt-2 text-xs text-[#92400e]">{importJob.errorMessage}</p>}</div>}
            {importJob?.preview.length ? <div className="mt-3 max-h-[34rem] space-y-2 overflow-y-auto rounded-xl bg-[#f1f5f9] p-2 text-xs">{importJob.preview.slice(0, 100).map((item, index) => { const status = String(item.status || "NEEDS_REVIEW"); const excluded = item.importAction === "exclude"; const confidence = Number(item.confidence || (item.metadata as Record<string, unknown> | undefined)?.confidence || 0); const reasons = Array.isArray(item.reviewReasons) ? item.reviewReasons.map(String) : []; return <div key={`${String(item.stem)}-${index}`} className={`rounded-lg border p-3 ${excluded ? "border-[#e2e8f0] opacity-50" : status === "READY" ? "border-[#D9F2EE]/30" : "border-amber-300/40"}`}><div className="flex flex-wrap items-start justify-between gap-2"><div className="font-semibold">{index + 1}. {String(item.stem)}</div><Badge tone={status === "READY" ? "cyan" : status === "DUPLICATE" ? "rose" : "gold"}>{excluded ? "EXCLUDED" : status}</Badge></div><div className="mt-1 text-muted">科目：{String(item.subject || "其他")}・主題：{String(item.topic || "未分類")}・學段：{String(item.level || "junior")}・難度：{String(item.difficulty || "normal")}・題型：{String(item.type || "short")}・信心：{confidence ? `${Math.round(confidence * 100)}%` : "未提供"}</div><div className="mt-1 text-muted">AI答案：{Array.isArray(item.answer) && item.answer.length ? item.answer.join("／") : "答案無法確認"}・來源：{String(item.answerSource || "待人工確認")}{item.sourcePage ? `・第 ${String(item.sourcePage)} 頁` : ""}</div>{Array.isArray(item.options) && item.options.length > 0 && <div className="mt-1 text-muted">選項：{item.options.join("｜")}</div>}{Boolean(item.explanation) && <div className="mt-1 leading-5 text-[#0b6fa4]/80">解析：{String(item.explanation)}</div>}{reasons.length > 0 && <p className="mt-2 rounded-lg bg-amber-300/10 p-2 text-[#92400e]">{reasons.join("；")}</p>}<div className="mt-2 flex flex-wrap gap-2"><Button size="sm" variant="ghost" onClick={() => { const next = window.prompt("修改題目文字", String(item.stem || "")); if (next !== null) void patchImportItem([index], { patch: { stem: next } }); }}>編輯題目</Button><Button size="sm" variant="ghost" onClick={() => void patchImportItem([index], { action: excluded ? "include" : "exclude" })}>{excluded ? "納入匯入" : "排除本題"}</Button><Button size="sm" variant="ghost" onClick={() => void patchImportItem([index], { action: "review" })}>標記待審核</Button></div></div>; })}</div> : null}
          </div>
          <Textarea
            value={importJson}
            onChange={(e) => setImportJson(e.target.value)}
            className="!min-h-[180px] font-mono text-[11px]"
            placeholder='[{"subject":"英文","topic":"時態","bankCategory":"高中英文","sourceLabel":"高一週考 PDF","level":"senior","difficulty":"normal","type":"single","stem":"...","options":["A","B","C","D"],"answer":["A"],"explanation":"..."}]'
          />
          <div className="mt-2 flex gap-2">
            <Button
              onClick={async () => {
                try {
                  const items = JSON.parse(importJson);
                  const res = await apiPost<NonNullable<typeof jsonPreview>>("/admin/questions/preview", { items, bankCategory: bankUploadMeta.category, sourceLabel: bankUploadMeta.source });
                  setJsonPreview(res);
                  setImportResult(null);
                  toast.push(res.summary.errors ? "info" : "success", `預覽完成：${res.summary.ready} 題可匯入，${res.summary.errors} 題需要修正`);
                } catch (err) {
                  toast.push("error", err instanceof SyntaxError ? "JSON 格式錯誤" : errorMessage(err));
                }
              }}
            >
              先預覽 JSON
            </Button>
            {jsonPreview && <Button variant="gold" disabled={jsonPreview.summary.ready === 0} onClick={async () => { try { const res = await apiPost<Record<string, unknown>>("/admin/questions/import", { items: jsonPreview.previews.filter((item) => item.status !== "ERROR" && item.status !== "DUPLICATE") }); setImportResult(res); toast.push("success", `已匯入 ${res.imported} 題；略過 ${res.skipped} 題（重複 ${Number(res.duplicateSkipped ?? 0)} 題）`); await bank.reload(); } catch (err) { toast.push("error", errorMessage(err)); } }}>確認匯入可用題目</Button>}
          </div>
          {jsonPreview && <div className="mt-3 rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3 text-xs"><p className="font-semibold">匯入預覽：共 {jsonPreview.summary.total} 題・可匯入 {jsonPreview.summary.ready} 題・警告 {jsonPreview.summary.warnings} 題・錯誤 {jsonPreview.summary.errors} 題・重複 {jsonPreview.summary.duplicates} 題</p>{jsonPreview.issues.map((issue, index) => <p key={index} className="mt-1 text-[#92400e]">{String(issue.message)}</p>)}<div className="mt-2 max-h-72 space-y-1 overflow-auto">{jsonPreview.previews.slice(0, 100).map((item, index) => <div key={index} className="rounded-lg bg-[#f1f5f9] p-2"><span className="font-medium">第 {Number(item.index) + 1} 題・{String(item.status)}</span><span className="ml-2 text-muted">{String(item.stem || "（缺少題目）").slice(0, 180)}</span>{Array.isArray(item.issues) && item.issues.map((issue, issueIndex) => <p key={issueIndex} className="mt-1 text-[#92400e]">{String((issue as Record<string, unknown>).field || "欄位")}：{String((issue as Record<string, unknown>).message)}</p>)}</div>)}</div></div>}
          {importResult && <pre className="mt-2 max-h-52 overflow-auto scroll-thin rounded-xl bg-[#F4FAF9] p-2 text-[11px]">{JSON.stringify(importResult, null, 2)}</pre>}
          <div className="mt-3 rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 p-3">
            <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
              <Field label="搜尋題目／主題／來源"><Input value={bankFilters.q} onChange={(event) => changeBankFilters({ q: event.target.value })} placeholder="輸入關鍵字後按 Enter 或離開欄位" /></Field>
              <Field label="專屬題庫"><Select value={bankFilters.bankId} onChange={(event) => changeBankFilters({ bankId: event.target.value })}><option value="">全部題庫</option>{questionBanks.data?.banks.map(({ bank: item }) => <option key={item.id} value={item.id}>{item.name}</option>)}</Select></Field>
              <Field label="科目"><Select value={bankFilters.subject} onChange={(event) => changeBankFilters({ subject: event.target.value })}><option value="">全部科目</option><option value="英文">英文</option><option value="數學">數學</option><option value="國文">國文</option><option value="自然">自然</option><option value="物理">物理</option><option value="化學">化學</option><option value="生物">生物</option><option value="歷史">歷史</option><option value="地理">地理</option><option value="公民">公民</option><option value="其他">其他</option></Select></Field>
              <Field label="題庫分類"><Input value={bankFilters.bankCategory} onChange={(event) => changeBankFilters({ bankCategory: event.target.value })} placeholder="例如：高中英文" /></Field>
              <Field label="題型"><Select value={bankFilters.type} onChange={(event) => changeBankFilters({ type: event.target.value })}><option value="">全部題型</option><option value="single">單選</option><option value="multiple">複選</option><option value="truefalse">是非</option><option value="fill">填空</option><option value="matching">配合</option><option value="calculation">計算</option><option value="essay">作文／申論</option><option value="short">簡答</option></Select></Field>
              <Field label="難度"><Select value={bankFilters.difficulty} onChange={(event) => changeBankFilters({ difficulty: event.target.value })}><option value="">全部難度</option><option value="easy">基礎</option><option value="normal">標準</option><option value="hard">進階</option></Select></Field>
              <Field label="學段"><Select value={bankFilters.level} onChange={(event) => changeBankFilters({ level: event.target.value })}><option value="">全部學段</option><option value="junior">國中／junior</option><option value="senior">高中以上／senior</option></Select></Field>
              <Field label="來源"><Select value={bankFilters.origin} onChange={(event) => changeBankFilters({ origin: event.target.value })}><option value="">全部來源</option><option value="ai">AI 產生</option><option value="bank">題庫匯入</option><option value="admin">管理員建立</option><option value="user">使用者</option></Select></Field>
            </div>
            <div className="mt-2 flex items-center justify-between gap-2 text-xs text-muted"><span>符合 {bank.data?.total ?? 0} 題；每頁顯示 100 題（第 {bank.data?.total ? (bankPage - 1) * 100 + 1 : 0}–{Math.min(bankPage * 100, bank.data?.total ?? 0)} 題）</span><Button size="sm" variant="ghost" onClick={() => changeBankFilters({ q: "", subject: "", bankCategory: "", type: "", difficulty: "", level: "", origin: "", bankId: "" })}>清除篩選</Button></div>
          </div>
          <div className="mt-3 max-h-64 space-y-1 overflow-y-auto scroll-thin text-xs">
            {bank.data?.questions.map((q) => (
              <div key={q.id} className="glass-soft flex items-center justify-between gap-2 px-2 py-1.5">
                <span className="min-w-0 truncate">
                  [{q.subject}・{q.bankCategory || "一般"}・{q.sourceLabel || q.origin}・{q.topic || "未分類"}・{q.type}] {q.stem}
                </span>
                <span className="shrink-0 text-muted">出現 {q.appearedCount} 次</span>
                <button
                  className="shrink-0 text-[#1cb0f6]"
                  onClick={async () => {
                    try {
                      const result = await apiPost<{ quality: { passed: boolean; score: number; answerConflict?: boolean } }>(`/admin/questions/${q.id}/analyze`, {});
                      toast.push(result.quality.passed ? "success" : "info", `分析完成：品質 ${result.quality.score} 分${result.quality.answerConflict ? "；發現答案衝突，請人工確認" : ""}`);
                    } catch (err) { toast.push("error", errorMessage(err)); }
                  }}
                >分析</button>
                <button
                  className="text-[#C92A2E]"
                  onClick={async () => {
                    await apiDelete(`/admin/questions/${q.id}`);
                    await bank.reload();
                  }}
                >
                  ✕
                </button>
              </div>
            ))}
          </div>
          <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-[#e2e8f0] pt-3 text-xs text-muted">
            <span>第 {bankPage} / {Math.max(1, Math.ceil((bank.data?.total ?? 0) / 100))} 頁</span>
            <div className="flex gap-2"><Button size="sm" variant="ghost" disabled={bankPage <= 1} onClick={() => setBankPage((page) => Math.max(1, page - 1))}>上一頁</Button><Button size="sm" variant="ghost" disabled={bankPage >= Math.max(1, Math.ceil((bank.data?.total ?? 0) / 100))} onClick={() => setBankPage((page) => page + 1)}>下一頁</Button></div>
          </div>
        </Card>
        </div>
      )}

      <Modal open={annOpen} onClose={() => setAnnOpen(false)} title="發布公告">
        <div className="space-y-3">
          <Field label="從公告模板建立（只會填入草稿編輯器）">
            <Select value={selectedAnnouncementTemplate} onChange={(e) => { const templateId = e.target.value; setSelectedAnnouncementTemplate(templateId); const preset = announcementTemplates.data?.templates.find((item) => item.id === templateId); if (preset) { const settings = preset.defaultSettings ?? {}; setAnnForm({ ...annForm, title: preset.title, body: preset.body, link: preset.ctaUrl || annForm.link, announcementType: preset.announcementType, ctaLabel: preset.ctaLabel, ctaUrl: preset.ctaUrl, marquee: settings.marquee === true, status: "draft" }); } }}>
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
            </Select>
          </Field>
          <Field label="內容狀態"><Select value={annForm.status} onChange={(e) => setAnnForm({ ...annForm, status: e.target.value })}><option value="draft">草稿</option><option value="scheduled">已排程</option><option value="published">已發布</option><option value="archived">已封存</option></Select></Field>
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
          <div className="grid gap-2 sm:grid-cols-2"><Button full variant="outline" onClick={() => void saveAnnouncement("draft")}>儲存草稿</Button><Button full onClick={() => void saveAnnouncement("published")}>發布公告</Button></div>
        </div>
      </Modal>

      <Modal open={actOpen} onClose={() => setActOpen(false)} title="建立活動">
        <div className="grid gap-3 sm:grid-cols-2">
          <Field label="標題" required>
            <Input value={actForm.title} onChange={(e) => setActForm({ ...actForm, title: e.target.value })} />
          </Field>
          <Field label="圖示">
            <Input value={actForm.cover} onChange={(e) => setActForm({ ...actForm, cover: e.target.value })} />
          </Field>
          <div className="sm:col-span-2">
            <Field label="說明">
              <Textarea value={actForm.description} onChange={(e) => setActForm({ ...actForm, description: e.target.value })} className="!min-h-[70px]" />
            </Field>
          </div>
          <Field label="類型">
            <Select value={actForm.kind} onChange={(e) => setActForm({ ...actForm, kind: e.target.value })}>
              <option value="weekend_double">週末加倍</option>
              <option value="festival">節日挑戰</option>
              <option value="limited">限時挑戰</option>
              <option value="streak">連續學習</option>
              <option value="quiz">測驗活動</option>
              <option value="focus">專注活動</option>
            </Select>
          </Field>
          <Field label="目標指標">
            <Select value={actForm.goalMetric} onChange={(e) => setActForm({ ...actForm, goalMetric: e.target.value })}>
              <option value="minutes">學習分鐘</option>
              <option value="quiz">完成測驗數</option>
              <option value="words">單字練習數</option>
            </Select>
          </Field>
          <Field label="目標值">
            <Input type="number" value={actForm.goalValue} onChange={(e) => setActForm({ ...actForm, goalValue: Number(e.target.value) })} />
          </Field>
          <Field label="Nova 獎勵">
            <Input type="number" value={actForm.rewardNova} onChange={(e) => setActForm({ ...actForm, rewardNova: Number(e.target.value) })} />
          </Field>
          <div className="sm:col-span-2 rounded-xl border border-[var(--line)] p-3">
            <div className="mb-3 flex items-start justify-between gap-3"><div><p className="text-sm font-semibold">出題範圍</p><p className="mt-1 text-xs text-muted">可複選，系統會在建立活動時自動整合題目。</p></div><Badge tone="cyan">已選 {actForm.questionSources.length} 個來源</Badge></div>
            <div className="grid gap-2 sm:grid-cols-2">
              {[
                ["activity", "專屬活動題庫", "只供本活動使用的題目", "✦"],
                ["general_bank", "一般題庫", "國英數自社的共用題目", "▦"],
                ["imported_files", "檔案匯入題庫", "之前 PDF／圖片／OCR 題目", "▤"],
                ["weekly_exams", "每週小考與歷屆題目", "已分析並發布的考卷題目", "◇"],
              ].map(([key, label, description, icon]) => { const selected = actForm.questionSources.includes(key); return <label key={key} className={`group flex cursor-pointer items-start gap-3 rounded-xl border p-3 transition ${selected ? "border-[#1cb0f6]/70 bg-[#1cb0f6]/10 shadow-[0_2px_0_#e2e8f0]" : "border-[var(--line)] hover:bg-[#f1f5f9]"}`}><input type="checkbox" checked={selected} onChange={(e) => setActForm({ ...actForm, questionSources: e.target.checked ? [...actForm.questionSources, key] : actForm.questionSources.filter((source) => source !== key) })} className="mt-1 accent-[#8b5cf6]" /><span className={`grid h-8 w-8 shrink-0 place-items-center rounded-lg ${selected ? "bg-[#1cb0f6]/20 text-[#E3F3FB]" : "bg-[#f1f5f9] text-muted"}`}>{icon}</span><span className="min-w-0"><span className="block text-sm font-semibold">{label}</span><span className="mt-1 block text-xs leading-5 text-muted">{description}</span></span>{selected && <span className="ml-auto text-[#1cb0f6]">✓</span>}</label>; })}
            </div>
            <div className="mt-3 flex items-center justify-between rounded-lg bg-[#f1f5f9] px-3 py-2 text-xs"><span className="text-muted">建立後仍可在活動題庫追加或刪除。</span><button type="button" className="text-[#1cb0f6] underline" onClick={() => setActForm({ ...actForm, questionSources: ["activity", "general_bank", "imported_files", "weekly_exams"] })}>全選來源</button></div>
          </div>
          <Field label="開始（台灣）">
            <Input type="datetime-local" value={actForm.startsAt} onChange={(e) => setActForm({ ...actForm, startsAt: e.target.value })} />
          </Field>
          <Field label="結束（台灣）">
            <Input type="datetime-local" value={actForm.endsAt} onChange={(e) => setActForm({ ...actForm, endsAt: e.target.value })} />
          </Field>
          <label className="flex items-center gap-2 rounded-xl border border-[#1cb0f6]/20 bg-[#1cb0f6]/5 px-3 py-2 text-xs sm:col-span-2"><input type="checkbox" checked={actForm.notifyOnStart} onChange={(e) => setActForm({ ...actForm, notifyOnStart: e.target.checked })} className="accent-[#1cb0f6]" />活動開始時發送站內通知與 Web Push（排程會依開始時間執行）</label>
        </div>
        <Button
          full
          className="mt-3"
          onClick={async () => {
            try {
              const startsAt = parseTaipeiDateTimeInput(actForm.startsAt);
              const endsAt = parseTaipeiDateTimeInput(actForm.endsAt);
              if (!startsAt || !endsAt) { toast.push("error", "請輸入有效的台灣時間活動起訖時間"); return; }
              if (Date.parse(startsAt) >= Date.parse(endsAt)) { toast.push("error", "活動結束時間必須晚於開始時間"); return; }
              await apiPost("/admin/activities", {
                ...actForm,
                startsAt,
                endsAt,
                // Novi levels were removed (2026-12-12, Wei): activities no longer grant XP.
                rewardXp: 0,
              });
              toast.push("success", "活動已建立");
              setActOpen(false);
              await acts.reload();
            } catch (err) {
              toast.push("error", errorMessage(err));
            }
          }}
        >
          建立活動
        </Button>
      </Modal>
    </div>
  );
}

export default AdminOpsPage;

type EssayServiceValue = { status: "ENABLED" | "PAUSED" | "DISABLED"; proOnly: boolean; novaCost: number; dailyLimit: number; monthlyLimit: number; maintenanceNotice: string; showScores: boolean };

function EssayServiceEditor({ value, onSaved, toast }: { value: EssayServiceValue; onSaved: () => Promise<void>; toast: ReturnType<typeof useToast> }) {
  const [form, setForm] = useState(value);
  const [saving, setSaving] = useState(false);
  return (
    <div className="space-y-4">
      <div className="grid gap-3 sm:grid-cols-3">
        <Field label="服務狀態"><Select value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value as EssayServiceValue["status"] })}><option value="ENABLED">開放 ENABLED</option><option value="PAUSED">暫停 PAUSED</option><option value="DISABLED">關閉 DISABLED</option></Select></Field>
        <Field label="Nova 消耗／次"><Input type="number" min={0} value={form.novaCost} onChange={(e) => setForm({ ...form, novaCost: Number(e.target.value) })} /></Field>
        <Field label="每日上限（-1 無限）"><Input type="number" min={-1} value={form.dailyLimit} onChange={(e) => setForm({ ...form, dailyLimit: Number(e.target.value) })} /></Field>
        <Field label="每月上限（-1 無限）"><Input type="number" min={-1} value={form.monthlyLimit} onChange={(e) => setForm({ ...form, monthlyLimit: Number(e.target.value) })} /></Field>
        <label className="flex items-center gap-2 rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><input type="checkbox" checked={form.proOnly} onChange={(e) => setForm({ ...form, proOnly: e.target.checked })} className="accent-[#8b5cf6]" /> Nova Pro 專屬</label>
        <label className="flex items-center gap-2 rounded-xl border border-[var(--line)] px-3 py-2 text-sm"><input type="checkbox" checked={form.showScores} onChange={(e) => setForm({ ...form, showScores: e.target.checked })} className="accent-[#8b5cf6]" /> 顯示 AI 分數</label>
      </div>
      <Field label="維護公告"><Textarea value={form.maintenanceNotice} onChange={(e) => setForm({ ...form, maintenanceNotice: e.target.value })} placeholder="服務暫停時顯示給學生的說明" /></Field>
      <div className="flex items-center justify-between gap-3 rounded-xl bg-[#F4FAF9] p-3 text-xs text-muted"><span>設定保存後，Backend 下一次請求立即檢查新狀態，不依賴前端隱藏按鈕。</span><Button disabled={saving} onClick={async () => { setSaving(true); try { await apiPatch("/admin/essay-service", form); await onSaved(); toast.push("success", "英文作文服務設定已更新"); } catch (error) { toast.push("error", errorMessage(error)); } finally { setSaving(false); } }}>{saving ? "保存中…" : "保存設定"}</Button></div>
    </div>
  );
}
