"use client";
import { formatTaipeiDateTime, parseTaipeiDateTimeInput } from "@/lib/date-time";
import { useEffect, useState } from "react";
import { apiDelete, apiGet, apiPatch, apiPost, useApi } from "@/lib/api";
import { Badge, Button, Card, Field, Input, Select, Textarea, useToast } from "@/components/ui";
import { FileImportProgress, type FileImportProgressState } from "@/components/file-import-progress";

type Hub = { id: string; name: string; educationLevel: string; schoolName: string; grade: number; examNumber: string; targetScore: number; status: string; openAt: string | null; closeAt: string | null; questionBankId: string | null; allowVocabulary: boolean; allowSelfQuiz: boolean; allowTimedExam: boolean; allowScoreAnalysis: boolean };
type GenerationJob = { id: string; status: string; requirements: Record<string, unknown>; qualitySummary: Record<string, unknown>; createdAt: string };
type PreviewItem = { id: string; status: string; draft: Record<string, unknown>; quality: Record<string, unknown>; analysis: Record<string, unknown> };
type MaterialImport = { id: string; filename: string; mimeType: string; status: string; extractedText: string; materialId: string | null; createdAt: string };
type Usage = { summary: { totalSessions: number; completedSessions: number; uniqueUsers: number; averageDurationSeconds: number; averageScore: number }; rows: Array<{ id: string; userId: string; displayName: string; novaId: string; action: string; startedAt: string; completedAt: string | null; durationSeconds: number; score: number | null; total: number | null }> };
type BankQuestion = { id: string; type: string; stem: string; options: string[]; answer: string[]; explanation: string; status: string; sourceLabel: string; metadata: Record<string, unknown> };

const ANALYSIS_FORMAT_OPTIONS = [
  { value: "csv", label: "CSV" },
  { value: "xlsx", label: "XLSX（Excel）" },
  { value: "pdf", label: "PDF" },
  { value: "json", label: "JSON" },
  { value: "docx", label: "DOCX（Word）" },
  { value: "txt", label: "TXT" },
  { value: "md", label: "Markdown" },
];

function UsagePanel({ usage, hubId }: { usage?: Usage; hubId: string }) {
  const [exportFormat, setExportFormat] = useState("csv");
  if (!usage) return null;
  const formatSeconds = (seconds: number) => `${Math.floor(seconds / 60)} 分 ${seconds % 60} 秒`;
  return <div className="mt-3 rounded-xl border border-[#B45309]/30 bg-[#B45309]/5 p-3"><p className="text-sm font-semibold text-[#92400E]">使用分析與紀錄</p><div className="mt-2 grid grid-cols-2 gap-2 text-xs sm:grid-cols-5"><span>使用次數 <b>{usage.summary.totalSessions}</b></span><span>完成 <b>{usage.summary.completedSessions}</b></span><span>不重複使用者 <b>{usage.summary.uniqueUsers}</b></span><span>平均時間 <b>{formatSeconds(usage.summary.averageDurationSeconds)}</b></span><span>平均得分 <b>{usage.summary.averageScore}%</b></span></div><div className="mt-3 max-h-52 space-y-1 overflow-auto text-[11px]">{usage.rows.map((row) => <div key={row.id} className="flex flex-wrap items-center justify-between gap-2 border-b border-[#e2e8f0] py-1"><span>{row.displayName}（{row.novaId}）・{row.action === "completed" ? "完成" : "開始"}</span><span>{formatTaipeiDateTime(row.startedAt)}・{row.action === "completed" ? `${row.score ?? 0}/${row.total ?? 0}・${formatSeconds(row.durationSeconds)}` : "尚未完成"}</span></div>)}</div><div className="mt-3 flex flex-wrap items-center gap-2 border-t border-[#e2e8f0] pt-3"><span className="text-xs font-semibold text-[#92400E]">匯出作答分析</span><Select className="w-auto min-w-36" value={exportFormat} onChange={(e) => setExportFormat(e.target.value)}>{ANALYSIS_FORMAT_OPTIONS.map((item) => <option key={item.value} value={item.value}>{item.label}</option>)}</Select><Button size="sm" variant="outline" onClick={() => window.location.assign(`/api/v1/admin/exam-hubs/${hubId}/usage/export?format=${exportFormat}`)}>下載檔案</Button><span className="text-[11px] text-muted">匯出這份分析的作答紀錄（使用者 ID、姓名、年級、作答日期與時間；最多 500 筆）。</span></div></div>;
}

export default function AdminExamHubsPage() {
  const toast = useToast();
  const api = useApi<{ hubs: Hub[] }>("/admin/exam-hubs");
  const [form, setForm] = useState({ name: "", educationLevel: "senior", schoolName: "", grade: 1, examNumber: "第一次段考", targetScore: 60, openAt: "", closeAt: "", status: "draft", announcement: "", showMarquee: false, allowVocabulary: true, allowSelfQuiz: true, allowTimedExam: true, allowScoreAnalysis: true });
  const [words, setWords] = useState("");
  const [selectedHub, setSelectedHub] = useState<Hub | null>(null);
  const [jobs, setJobs] = useState<GenerationJob[]>([]);
  const [generation, setGeneration] = useState({ subject: "英文", chapters: "", units: "Unit 1\nUnit 2\nUnit 3", difficulty: "normal", questionTypes: "single", count: 30, useGlobalBank: true, useExisting: true, generateNew: true, useMaterials: false, materialIds: "" });
  const [loading, setLoading] = useState(false);
  const [previewJob, setPreviewJob] = useState<{ id: string; items: PreviewItem[] } | null>(null);
  const [uploading, setUploading] = useState(false);
  const [materialProgress, setMaterialProgress] = useState<FileImportProgressState | null>(null);
  const [uploadedMaterialIdsByHub, setUploadedMaterialIdsByHub] = useState<Record<string, string[]>>({});
  const [materialImports, setMaterialImports] = useState<Record<string, MaterialImport[]>>({});
  const [usage, setUsage] = useState<Record<string, Usage>>({});
  const [bankQuestions, setBankQuestions] = useState<Record<string, BankQuestion[]>>({});
  const [hubSettings, setHubSettings] = useState<Record<string, { openAt: string; closeAt: string; allowVocabulary: boolean; allowSelfQuiz: boolean; allowTimedExam: boolean; allowScoreAnalysis: boolean }>>({});
  useEffect(() => { if (!api.data?.hubs) return; const timer = window.setTimeout(() => setHubSettings((current) => Object.fromEntries(api.data!.hubs.map((hub) => [hub.id, current[hub.id] ?? { openAt: hub.openAt ? new Date(hub.openAt).toISOString().slice(0, 16) : "", closeAt: hub.closeAt ? new Date(hub.closeAt).toISOString().slice(0, 16) : "", allowVocabulary: hub.allowVocabulary, allowSelfQuiz: hub.allowSelfQuiz, allowTimedExam: hub.allowTimedExam, allowScoreAnalysis: hub.allowScoreAnalysis }]))), 0); return () => window.clearTimeout(timer); }, [api.data]);

  async function create() {
    try {
      const openAt = form.openAt ? parseTaipeiDateTimeInput(form.openAt) : null;
      const closeAt = form.closeAt ? parseTaipeiDateTimeInput(form.closeAt) : null;
      if (form.openAt && !openAt || form.closeAt && !closeAt) { toast.push("error", "請輸入有效的台灣時間"); return; }
      if (openAt && closeAt && Date.parse(openAt) >= Date.parse(closeAt)) { toast.push("error", "關閉時間必須晚於開放時間"); return; }
      await apiPost("/admin/exam-hubs", { ...form, grade: Number(form.grade), openAt, closeAt });
      toast.push("success", "段考專區已建立");
      setForm({ ...form, name: "", announcement: "", showMarquee: false });
      await api.reload();
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "建立失敗"); }
  }
  async function addWords(hubId: string) {
    try { const parsed = JSON.parse(words); await apiPost(`/admin/exam-hubs/${hubId}/words`, { words: Array.isArray(parsed) ? parsed : [parsed] }); toast.push("success", "正式單字已加入"); setWords(""); } catch { toast.push("error", "請確認 JSON 格式與單字欄位"); }
  }
  async function uploadMaterials(hubId: string, files: FileList | null) {
    if (!files?.length) return;
    const selectedFiles = Array.from(files);
    const form = new FormData();
    selectedFiles.forEach((file) => form.append("files", file));
    setUploading(true);
    setMaterialProgress({ current: 0, total: selectedFiles.length, label: "正在匯入英文段考資料", fileName: selectedFiles[0]?.name, stage: "上傳並讀取檔案…" });
    try {
      const result = await apiPost<{ uploaded: number }>(`/admin/exam-hubs/${hubId}/materials/upload`, form);
      setMaterialProgress({ current: selectedFiles.length, total: selectedFiles.length, label: "英文段考資料匯入完成", fileName: selectedFiles[selectedFiles.length - 1]?.name, stage: `已暫存 ${result.uploaded} 個來源，等待檢查` });
      const current = await apiGet<{ imports: MaterialImport[] }>(`/admin/exam-hubs/${hubId}/material-imports`);
      setMaterialImports((all) => ({ ...all, [hubId]: current.imports }));
      toast.push("success", `已解析 ${result.uploaded} 個檔案，請先檢查預覽後再確認匯入。`);
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "批次上傳失敗"); } finally { setUploading(false); window.setTimeout(() => setMaterialProgress(null), 4000); }
  }
  async function confirmMaterialImports(hubId: string) {
    const pending = (materialImports[hubId] ?? []).filter((item) => item.status === "pending");
    if (!pending.length) return;
    try {
      const result = await apiPost<{ imported: number; materialIds: string[] }>(`/admin/exam-hubs/${hubId}/material-imports/confirm`, { importIds: pending.map((item) => item.id) });
      setUploadedMaterialIdsByHub((current) => ({ ...current, [hubId]: [...(current[hubId] ?? []), ...result.materialIds] }));
      if (selectedHub?.id === hubId) setGeneration((current) => ({ ...current, useMaterials: true, materialIds: [...current.materialIds.split(",").filter(Boolean), ...result.materialIds].join(",") }));
      const refreshed = await apiGet<{ imports: MaterialImport[] }>(`/admin/exam-hubs/${hubId}/material-imports`);
      setMaterialImports((all) => ({ ...all, [hubId]: refreshed.imports }));
      toast.push("success", `已確認匯入 ${result.imported} 個材料來源。`);
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "確認匯入失敗"); }
  }
  // Generation material selection is per hub: switching hubs must not carry
  // another hub's confirmed material ids (or its preview) into this hub.
  function activateHub(hub: Hub | null) {
    if (hub && selectedHub?.id !== hub.id) {
      const materialIds = uploadedMaterialIdsByHub[hub.id] ?? [];
      setGeneration((current) => ({ ...current, useMaterials: materialIds.length > 0, materialIds: materialIds.join(",") }));
      setPreviewJob(null);
    }
    setSelectedHub(hub);
  }
  async function analyzePaper(hubId: string, item: MaterialImport) {
    try {
      const result = await apiPost<{ job: GenerationJob; itemCount: number }>(`/admin/exam-hubs/${hubId}/material-imports/${item.id}/analyze`, {});
      activateHub(api.data?.hubs.find((hub) => hub.id === hubId) ?? null);
      setJobs((current) => [result.job, ...current]);
      await inspect(result.job.id);
      toast.push("success", `已拆出 ${result.itemCount} 題，請逐題確認後入庫`);
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "原卷分析失敗"); }
  }
  async function analyzeVocabulary(hubId: string, item: MaterialImport) {
    setMaterialProgress({ current: 0, total: 1, label: "正在分析英文段考總單字", fileName: item.filename, stage: "AI 讀取原卷並擷取單字…" });
    try { const result = await apiPost<{ analyzed: number; added: number }>(`/admin/exam-hubs/${hubId}/material-imports/${item.id}/analyze-vocabulary`, {}); setMaterialProgress({ current: 1, total: 1, label: "英文段考總單字分析完成", fileName: item.filename, stage: `讀取 ${result.analyzed} 個單字，新增 ${result.added} 個` }); toast.push("success", `已分析 ${result.analyzed} 個單字，新增 ${result.added} 個`); } catch (err) { toast.push("error", err instanceof Error ? err.message : "單字分析失敗"); } finally { window.setTimeout(() => setMaterialProgress(null), 4000); }
  }
  async function deleteHub(hub: Hub) {
    if (!window.confirm(`確定刪除「${hub.name}」？題庫、材料、作答紀錄也會一併刪除。`)) return;
    try { await apiDelete(`/admin/exam-hubs/${hub.id}`); setUploadedMaterialIdsByHub((current) => { const next = { ...current }; delete next[hub.id]; return next; }); if (selectedHub?.id === hub.id) { setSelectedHub(null); setGeneration((current) => ({ ...current, useMaterials: false, materialIds: "" })); setPreviewJob(null); } toast.push("success", "段考專區已刪除"); await api.reload(); } catch (err) { toast.push("error", err instanceof Error ? err.message : "刪除失敗"); }
  }
  async function openGeneration(hub: Hub) {
    activateHub(hub);
    try { const result = await apiGet<{ jobs: GenerationJob[] }>(`/admin/exam-hubs/${hub.id}/ai-generation-jobs`); setJobs(result.jobs); } catch (err) { toast.push("error", err instanceof Error ? err.message : "無法載入 AI 出題工作"); }
  }
  async function saveHubSettings(hub: Hub) {
    const draft = hubSettings[hub.id]; if (!draft) return;
    const openAt = draft.openAt ? parseTaipeiDateTimeInput(draft.openAt) : null; const closeAt = draft.closeAt ? parseTaipeiDateTimeInput(draft.closeAt) : null;
    if (draft.openAt && !openAt || draft.closeAt && !closeAt) { toast.push("error", "請輸入有效的台灣時間"); return; }
    if (openAt && closeAt && Date.parse(openAt) >= Date.parse(closeAt)) { toast.push("error", "關閉時間必須晚於開放時間"); return; }
    try { await apiPatch(`/admin/exam-hubs/${hub.id}`, { openAt, closeAt, allowVocabulary: draft.allowVocabulary, allowSelfQuiz: draft.allowSelfQuiz, allowTimedExam: draft.allowTimedExam, allowScoreAnalysis: draft.allowScoreAnalysis }); toast.push("success", `${hub.name} 設定已儲存`); await api.reload(); } catch (err) { toast.push("error", err instanceof Error ? err.message : "設定儲存失敗"); }
  }
  async function toggleHub(hub: Hub) {
    try { const status = hub.status === "published" ? "closed" : "published"; await apiPatch(`/admin/exam-hubs/${hub.id}`, { status }); toast.push("success", status === "published" ? "限時段考已開放" : "限時段考已關閉"); await api.reload(); } catch (err) { toast.push("error", err instanceof Error ? err.message : "更新開關失敗"); }
  }
  async function loadUsage(hubId: string) {
    try { const result = await apiGet<Usage>(`/admin/exam-hubs/${hubId}/usage`); setUsage((current) => ({ ...current, [hubId]: result })); } catch (err) { toast.push("error", err instanceof Error ? err.message : "無法載入使用分析"); }
  }
  async function loadBankQuestions(hubId: string) {
    try { const result = await apiGet<{ questions: BankQuestion[] }>(`/admin/exam-hubs/${hubId}/questions`); setBankQuestions((current) => ({ ...current, [hubId]: result.questions })); } catch (err) { toast.push("error", err instanceof Error ? err.message : "無法載入已入庫題目"); }
  }
  async function createGeneration() {
    if (!selectedHub) return;
    if (generation.useMaterials && !generation.materialIds.split(",").map((x) => x.trim()).filter(Boolean).length) { toast.push("error", "本專區尚未確認匯入任何教材，請先上傳並確認匯入，或取消勾選「使用上傳材料」"); return; }
    setLoading(true);
    try {
      const result = await apiPost<{ job: GenerationJob }>(`/admin/exam-hubs/${selectedHub.id}/ai-generation-jobs`, { count: Number(generation.count), requirements: { educationLevel: selectedHub.educationLevel, schoolName: selectedHub.schoolName, grade: selectedHub.grade, subject: generation.subject, examNumber: selectedHub.examNumber, chapters: generation.chapters.split("\n").map((x) => x.trim()).filter(Boolean), units: generation.units.split("\n").map((x) => x.trim()).filter(Boolean), vocabularyRange: [], questionTypes: generation.questionTypes.split(",").map((x) => x.trim()).filter(Boolean), difficulty: generation.difficulty }, sourcePolicy: { useGlobalBank: generation.useGlobalBank, useMaterials: generation.useMaterials, useExisting: generation.useExisting, generateNew: generation.generateNew, materialIds: generation.materialIds.split(",").map((x) => x.trim()).filter(Boolean), questionIds: [] } });
      setJobs((current) => [result.job, ...current]); toast.push("success", "AI 出題工作已建立，正在逐題生成與品質檢查");
    } catch (err) { toast.push("error", err instanceof Error ? err.message : "建立 AI 出題工作失敗"); } finally { setLoading(false); }
  }
  async function inspect(jobId: string) {
    try { const result = await apiGet<{ job: GenerationJob; items: PreviewItem[] }>(`/admin/exam-question-generation/${jobId}`); setPreviewJob({ id: jobId, items: result.items }); } catch (err) { toast.push("error", err instanceof Error ? err.message : "無法載入預覽"); }
  }
  async function saveItem(item: PreviewItem) { if (!String(item.draft.stem ?? "").trim()) { toast.push("error", "題幹不可空白"); return; } if (!Array.isArray(item.draft.answer) || !item.draft.answer.map(String).filter((x) => x.trim()).length) { toast.push("error", "答案不可空白，請填入正確答案後再儲存"); return; } try { const result = await apiPatch<{ item: PreviewItem }>(`/admin/exam-question-generation/${previewJob?.id}/items/${item.id}`, { draft: item.draft, status: "approved" }); setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? result.item : x) } : current); toast.push("success", "題目草稿已儲存"); } catch (err) { toast.push("error", err instanceof Error ? err.message : "儲存失敗"); } }
  async function confirmItems() { if (!previewJob) return; try { await apiPost(`/admin/exam-question-generation/${previewJob.id}/confirm`, { itemIds: previewJob.items.filter((item) => ["generated", "approved"].includes(item.status)).map((item) => item.id) }); toast.push("success", "已確認並加入段考專屬題庫"); setPreviewJob(null); } catch (err) { toast.push("error", err instanceof Error ? err.message : "尚有題目未通過審核"); } }

  return <div className="space-y-4"><header><p className="text-xs uppercase tracking-[0.2em] text-[#1cb0f6]">Control Center / Exam Hub</p><h1 className="mt-1 text-2xl font-semibold">段考專區管理</h1><p className="text-sm text-muted">總題庫使用 scope=global；段考正式題庫使用 scope=exam:id。AI 只產生草稿，必須經管理員預覽、修改與確認才會正式入庫。</p></header>
    <Card title="建立段考專區"><div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3"><Field label="段考名稱"><Input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="高一第一次段考" /></Field><Field label="學制"><Select value={form.educationLevel} onChange={(e) => setForm({ ...form, educationLevel: e.target.value })}><option value="junior">國中</option><option value="senior">高中</option></Select></Field><Field label="學校"><Input value={form.schoolName} onChange={(e) => setForm({ ...form, schoolName: e.target.value })} /></Field><Field label="年級"><Select value={String(form.grade)} onChange={(e) => setForm({ ...form, grade: Number(e.target.value) })}><option value="1">一年級</option><option value="2">二年級</option><option value="3">三年級</option></Select></Field><Field label="段考次數"><Input value={form.examNumber} onChange={(e) => setForm({ ...form, examNumber: e.target.value })} /></Field><Field label="目標分數（0–100）"><Input type="number" min={0} max={100} value={form.targetScore} onChange={(e) => setForm({ ...form, targetScore: Math.max(0, Math.min(100, Number(e.target.value))) })} /></Field><Field label="狀態"><Select value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value })}><option value="draft">草稿</option><option value="published">已開放</option><option value="closed">已關閉</option></Select></Field><Field label="開放時間（台灣）"><Input type="datetime-local" value={form.openAt} onChange={(e) => setForm({ ...form, openAt: e.target.value })} /></Field><Field label="關閉時間（台灣）"><Input type="datetime-local" value={form.closeAt} onChange={(e) => setForm({ ...form, closeAt: e.target.value })} /></Field></div><p className="mt-2 text-xs text-muted">目標分數會保存到這個段考專區，學生查看段考資料與成績分析時可依此作為準備目標。</p><Field label="公告內容"><Textarea value={form.announcement} onChange={(e) => setForm({ ...form, announcement: e.target.value })} /></Field><label className="mt-3 flex items-start gap-2 text-sm"><input type="checkbox" className="mt-0.5" checked={form.showMarquee} onChange={(e) => setForm({ ...form, showMarquee: e.target.checked })} /><span>建立時同步發布跑馬燈公告<span className="block text-xs text-muted">勾選後會另外發布一則跑馬燈公告，內容使用上方公告內容；公告內容空白時使用預設的專區開放訊息。不勾選則只保存專區公告。</span></span></label><Button className="mt-3" onClick={() => void create()}>建立段考專區</Button></Card>
    <Card title="段考專屬題庫與 AI 出題"><div className="space-y-3">{api.data?.hubs.map((hub) => <div key={hub.id} className="glass-soft rounded-xl p-3"><div className="flex flex-wrap items-center justify-between gap-2"><div><p className="font-semibold">{hub.name}</p><p className="text-xs text-muted">{hub.schoolName || "不限學校"}・{hub.educationLevel === "senior" ? "高中" : "國中"}{hub.grade}・{hub.examNumber}・目標 {hub.targetScore} 分</p></div><div className="flex items-center gap-2"><Badge tone={hub.status === "published" ? "green" : hub.status === "closed" ? "rose" : "muted"}>{hub.status}</Badge><Button size="sm" variant={hub.status === "published" ? "outline" : "primary"} onClick={() => void toggleHub(hub)}>{hub.status === "published" ? "關閉" : "開放"}</Button><Button size="sm" variant="outline" onClick={() => void loadBankQuestions(hub.id)}>查看已入庫題目</Button><Button size="sm" variant="outline" onClick={() => void loadUsage(hub.id)}>使用分析</Button><Button size="sm" onClick={() => void openGeneration(hub)}>AI 出題</Button><Button size="sm" variant="outline" onClick={() => void deleteHub(hub)}>刪除專區</Button></div></div>{bankQuestions[hub.id] && <div className="mt-3 rounded-xl border border-[#B45309]/35 bg-[#B45309]/5 p-3"><div className="flex items-center justify-between gap-2"><p className="text-sm font-semibold text-[#92400E]">已入庫互動題目（{bankQuestions[hub.id].length} 題）</p><span className="text-xs text-muted">這些題目已可供學生限時作答</span></div><div className="mt-2 max-h-80 space-y-2 overflow-y-auto">{bankQuestions[hub.id].map((question, index) => <div key={question.id} className="rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] p-2 text-xs"><p className="font-semibold">第 {index + 1} 題・{question.type === "multiple" ? "多選" : "單選"}</p><p className="mt-1 whitespace-pre-wrap">{question.stem}</p><p className="mt-1 text-[#0b6fa4]">選項：{question.options.join(" ／ ")}</p><p className="mt-1 text-[#D9F2EE]">答案：{question.answer.join("、")}</p></div>)}{!bankQuestions[hub.id].length && <p className="text-xs text-muted">目前題庫仍為空。</p>}</div></div>}<div className="mt-3 grid gap-2 sm:grid-cols-[1fr_auto]"><Textarea value={words} onChange={(e) => setWords(e.target.value)} placeholder={'正式單字 JSON，例如：[{"word":"abandon","meaning":"放棄"}]'} /><Button onClick={() => void addWords(hub.id)}>加入正式單字</Button></div><div className="mt-3 rounded-xl border border-dashed border-[#1cb0f6]/35 bg-[#1cb0f6]/5 p-3"><p className="text-sm font-semibold">上傳段考資料來源</p><p className="mt-1 text-xs text-muted">可一次選取最多 100 個檔案。上傳後只會解析並暫存，必須檢查預覽、按下確認匯入，才會成為 AI 可用教材。</p><input className="mt-3 block w-full text-xs" type="file" multiple accept=".pdf,.txt,.md,.csv,image/*" disabled={uploading} onChange={(e) => { void uploadMaterials(hub.id, e.target.files); e.currentTarget.value = ""; }} />{(materialImports[hub.id] ?? []).filter((item) => item.status === "pending").map((item) => <div key={item.id} className="mt-2 rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] p-2 text-xs"><p className="font-medium">{item.filename} <span className="text-[#B45309]">待確認</span></p><p className="mt-1 line-clamp-3 text-muted">{item.extractedText || "未解析出文字，請按分析；若仍無法辨識，請改用清楚圖片或有文字層的 PDF。"}</p><div className="mt-2 flex flex-wrap gap-2"><Button size="sm" onClick={() => void analyzePaper(hub.id, item)}>分析成互動題目</Button><Button size="sm" variant="outline" onClick={() => void analyzeVocabulary(hub.id, item)}>分析英文單字／重點</Button></div></div>)}{(materialImports[hub.id] ?? []).some((item) => item.status === "pending") && <Button className="mt-3 memory-card-action" disabled={uploading} onClick={() => void confirmMaterialImports(hub.id)}>確認預覽並匯入教材</Button>}{(uploadedMaterialIdsByHub[hub.id]?.length ?? 0) > 0 && <p className="mt-2 text-xs text-[#7CC7E8]">本專區已確認匯入 {uploadedMaterialIdsByHub[hub.id].length} 個材料來源，可在本專區 AI 出題時勾選「使用上傳材料」。</p>}</div><div className="mt-3 rounded-xl border border-[#1cb0f6]/25 bg-[#1cb0f6]/5 p-3"><p className="text-sm font-semibold">本專區開放期限與學生端功能</p><div className="mt-2 grid gap-2 sm:grid-cols-2"><Field label="開放時間（台灣）"><Input type="datetime-local" value={hubSettings[hub.id]?.openAt ?? ""} onChange={(e) => setHubSettings((all) => ({ ...all, [hub.id]: { ...all[hub.id], openAt: e.target.value } }))} /></Field><Field label="關閉時間（台灣）"><Input type="datetime-local" value={hubSettings[hub.id]?.closeAt ?? ""} onChange={(e) => setHubSettings((all) => ({ ...all, [hub.id]: { ...all[hub.id], closeAt: e.target.value } }))} /></Field></div><div className="mt-3 grid gap-2 sm:grid-cols-2">{([["allowVocabulary", "允許單字複習"], ["allowSelfQuiz", "允許自我測驗"], ["allowTimedExam", "允許限時段考"], ["allowScoreAnalysis", "允許查看成績分析"]] as const).map(([key, label]) => <label key={key} className="flex items-center gap-2 text-xs"><input type="checkbox" checked={hubSettings[hub.id]?.[key] ?? true} onChange={(e) => setHubSettings((all) => ({ ...all, [hub.id]: { ...all[hub.id], [key]: e.target.checked } }))} />{label}</label>)}</div><Button size="sm" className="mt-3" onClick={() => void saveHubSettings(hub)}>儲存本專區設定</Button></div><UsagePanel usage={usage[hub.id]} hubId={hub.id} /></div>)}</div></Card>
    {selectedHub && <Card title={`AI 出題工作：${selectedHub.name}`} subtitle="需求設定 → AI 逐題生成 → 結構／答案／品質檢查 → 管理員預覽與修改 → 確認後才加入 exam:id 題庫"><div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3"><Field label="科目"><Input value={generation.subject} onChange={(e) => setGeneration({ ...generation, subject: e.target.value })} /></Field><Field label="難度"><Select value={generation.difficulty} onChange={(e) => setGeneration({ ...generation, difficulty: e.target.value })}><option value="easy">基礎</option><option value="normal">中等</option><option value="hard">中偏難</option><option value="advanced">困難</option></Select></Field><Field label="題數"><Input type="number" min={1} max={100} value={generation.count} onChange={(e) => setGeneration({ ...generation, count: Number(e.target.value) })} /></Field><Field label="題型（逗號分隔）"><Input value={generation.questionTypes} onChange={(e) => setGeneration({ ...generation, questionTypes: e.target.value })} /></Field><Field label="章節（每行一項）"><Textarea value={generation.chapters} onChange={(e) => setGeneration({ ...generation, chapters: e.target.value })} /></Field><Field label="單元（每行一項）"><Textarea value={generation.units} onChange={(e) => setGeneration({ ...generation, units: e.target.value })} /></Field></div><div className="mt-3 flex flex-wrap gap-4 text-sm"><label><input type="checkbox" checked={generation.useGlobalBank} onChange={(e) => setGeneration({ ...generation, useGlobalBank: e.target.checked })} /> 使用總題庫</label><label><input type="checkbox" checked={generation.useExisting} onChange={(e) => setGeneration({ ...generation, useExisting: e.target.checked })} /> 使用既有題目</label><label><input type="checkbox" checked={generation.useMaterials} onChange={(e) => setGeneration({ ...generation, useMaterials: e.target.checked })} /> 使用上傳材料（本專區已確認 {uploadedMaterialIdsByHub[selectedHub.id]?.length ?? 0} 個）</label><label><input type="checkbox" checked={generation.generateNew} onChange={(e) => setGeneration({ ...generation, generateNew: e.target.checked })} /> 產生全新題目</label></div><Button className="mt-3" disabled={loading} onClick={() => void createGeneration()}>{loading ? "建立中…" : "建立 AI 出題工作（不發布）"}</Button><div className="mt-4 space-y-2">{jobs.map((job) => <div key={job.id} className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-[var(--line)] p-3 text-sm"><span>{formatTaipeiDateTime(job.createdAt)}</span><Badge tone={job.status === "confirmed" ? "green" : job.status === "generating" ? "cyan" : "muted"}>{job.status}</Badge><Button size="sm" variant="outline" onClick={() => void inspect(job.id)}>查看逐題預覽／審核</Button></div>)}</div></Card>}
    {previewJob && <Card title="逐題預覽與管理員審核" subtitle="可先修改題幹、選項、答案與解析；ANSWER_CONFLICT 或品質不合格題目不能確認入庫"><div className="space-y-3">{previewJob.items.map((item, index) => <div key={item.id} className="rounded-xl border border-[var(--line)] p-3"><div className="mb-2 flex justify-between text-xs"><span>第 {index + 1} 題</span><Badge tone={item.status === "generated" || item.status === "approved" ? "green" : "rose"}>{item.status}／品質 {String(item.quality.score ?? "-")}</Badge></div><Textarea value={String(item.draft.stem ?? "")} onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, stem: e.target.value } } : x) } : current)} /><Input className="mt-2" value={Array.isArray(item.draft.options) ? item.draft.options.join(" | ") : ""} onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, options: e.target.value.split("|").map((v) => v.trim()).filter(Boolean) } } : x) } : current)} /><Field label="答案（多個答案以 | 分隔）" required><Input className="mt-1" value={Array.isArray(item.draft.answer) ? item.draft.answer.join(" | ") : ""} placeholder="例如：A 或 abandon" onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, answer: e.target.value.split("|").map((v) => v.trim()).filter(Boolean) } } : x) } : current)} /></Field><Field label="解析"><Textarea className="mt-1" value={String(item.draft.explanation ?? "")} placeholder="填寫給學生看的解析" onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, explanation: e.target.value } } : x) } : current)} /></Field><div className="mt-2 flex gap-2"><Button size="sm" onClick={() => void saveItem(item)}>儲存修改</Button></div></div>)}<Button onClick={() => void confirmItems()}>管理員確認，正式加入段考專屬題庫</Button></div></Card>}
  </div>;
}
