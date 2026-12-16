"use client";

import { useEffect, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, useApi } from "@/lib/api";
import { NovaCostNotice, confirmNovaSpend } from "@/components/NovaCostNotice";
import { BrowserSpeechControls } from "@/components/BrowserSpeechControls";
import { FileImportProgress, type FileImportProgressState } from "@/components/file-import-progress";
import { inferSpeechLanguage, stripPronunciationAnnotations } from "@/lib/browser-speech";
import { isPackageActive, packageStatusLabel, workspacePackagePayload, WORKSPACE_STEPS } from "@/server/learning-workspace-utils";

const SUBJECTS = ["國文", "英文", "數學", "自然", "社會", "理化", "生物", "歷史", "地理", "公民", "其他"];

type Material = { id: string; title: string; subject: string; kind: string; status: string; summary: string; content: string; tags: string[]; createdAt: string; visibility: string; shareSlug?: string | null };
type LearningPackageView = { id: string; status: string; progress: number; currentStep: string; errors: Record<string, string>; selectedSteps: string[]; results?: Record<string, Record<string, unknown>> };

type WorkspaceMaterial = Material;
type WorkspaceData = {
  material: WorkspaceMaterial;
  understanding: { document: { status: string; summary: string; errorMessage?: string } | null; blocks: Array<{ id: string; blockType: string; plainText: string; headingPath: string[] }>; segments: Array<{ id: string; text: string }> };
  latestPackage: LearningPackageView | null;
};

const WORKSPACE_ACTIONS: Array<{ key: string; title: string; description: string; icon: string }> = [
  { key: "notes", title: "摘要與重點", description: "保存可回看的摘要與核心重點", icon: "✦" },
  { key: "handout", title: "AI 手繪講義", description: "用視覺卡片整理，但保留文字來源", icon: "✎" },
  { key: "quiz", title: "隨堂測驗", description: "用目前教材產生可作答題目", icon: "✓" },
  { key: "novi", title: "Novi 問答", description: "帶著這份教材進入 AI 對話", icon: "◎" },
  { key: "voice", title: "朗讀教材", description: "直接朗讀目前選取教材內容", icon: "🔊" },
  { key: "review", title: "複習計畫", description: "把單字加入既有複習排程", icon: "↻" },
];

export function AIStudyWorkspace({ onNavigate }: { onNavigate: (tab: string) => void }) {
  const toast = useToast();
  const materials = useApi<{ materials: WorkspaceMaterial[] }>("/materials");
  const quotas = useApi<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas");
  const materialCost = quotas.data?.quotas.find((item) => item.feature === "material_organize")?.novaCost ?? null;
  const [selectedId, setSelectedId] = useState<string | null>(() => typeof window === "undefined" ? null : window.localStorage.getItem("studynova-learning-workspace-material"));
  const [workspace, setWorkspace] = useState<WorkspaceData | null>(null);
  const [packageBusy, setPackageBusy] = useState(false);
  const [uploadOpen, setUploadOpen] = useState(false);
  const [uploadTitle, setUploadTitle] = useState("");
  const [uploadContent, setUploadContent] = useState("");
  const [uploadFile, setUploadFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);

  const activeMaterialId = selectedId ?? materials.data?.materials[0]?.id ?? null;
  const workspaceLoading = Boolean(activeMaterialId && workspace?.material.id !== activeMaterialId);
  const latestPackage = workspace?.latestPackage;
  function speakMaterial(text: string) {
    if (typeof window === "undefined" || !("speechSynthesis" in window)) {
      toast.push("error", "此瀏覽器不支援教材朗讀，請改用支援語音功能的瀏覽器。");
      return;
    }
    const cleanText = stripPronunciationAnnotations(text).trim();
    if (!cleanText) {
      toast.push("info", "目前教材沒有可朗讀的文字。");
      return;
    }
    window.speechSynthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(cleanText);
    utterance.lang = inferSpeechLanguage(cleanText) || "en-US";
    utterance.rate = 0.9;
    window.speechSynthesis.speak(utterance);
  }
  useEffect(() => {
    if (!activeMaterialId) return;
    window.localStorage.setItem("studynova-learning-workspace-material", activeMaterialId);
    let active = true;
    apiGet<WorkspaceData>(`/learning-workspace/${activeMaterialId}`, { fresh: true }).then((result) => { if (active) setWorkspace(result); }).catch((err) => { if (active) toast.push("error", errorMessage(err)); });
    return () => { active = false; };
  }, [activeMaterialId, toast]);

  useEffect(() => {
    if (!latestPackage || !isPackageActive(latestPackage.status)) return;
    const timer = window.setInterval(() => {
      if (document.visibilityState !== "visible") return;
      void apiGet<{ package: LearningPackageView }>(`/learning-packages/${latestPackage.id}`, { fresh: true }).then((result) => setWorkspace((current) => current ? { ...current, latestPackage: result.package } : current)).catch(() => undefined);
    }, 6000);
    return () => window.clearInterval(timer);
  }, [latestPackage?.id, latestPackage?.status]);

  async function upload() {
    if (!uploadTitle.trim() || (!uploadFile && uploadContent.trim().length < 5)) { toast.push("error", "請輸入教材標題，並上傳檔案或貼上至少 5 個字"); return; }
    setUploading(true);
    try {
      const form = new FormData(); form.append("title", uploadTitle.trim()); form.append("subject", "英文"); form.append("content", uploadContent); if (uploadFile) form.append("file", uploadFile);
      const result = await apiPost<{ material: WorkspaceMaterial }>("/materials", form);
      setUploadOpen(false); setUploadTitle(""); setUploadContent(""); setUploadFile(null); await materials.reload(); setSelectedId(result.material.id); toast.push("success", "教材已匯入，已在同一個工作區開啟");
    } catch (err) { toast.push("error", errorMessage(err)); } finally { setUploading(false); }
  }

  async function startPackage() {
    if (!workspace?.material.id || packageBusy) return;
    setPackageBusy(true);
    try {
      const created = await apiPost<{ package: LearningPackageView }>("/learning-packages", workspacePackagePayload(workspace.material.id, WORKSPACE_STEPS));
      setWorkspace((current) => current ? { ...current, latestPackage: created.package } : current);
      const result = await apiPost<{ package: LearningPackageView }>(`/learning-packages/${created.package.id}/run`, { all: true });
      setWorkspace((current) => current ? { ...current, latestPackage: result.package } : current);
      toast.push("success", result.package.status === "completed" ? "教材工作區已完成整理，所有結果已保存" : "已開始整理，進度會自動更新");
    } catch (err) { toast.push("error", errorMessage(err)); } finally { setPackageBusy(false); }
  }

  const material = workspace?.material;
  const pkg = workspace?.latestPackage;
  const understanding = workspace?.understanding;
  return <section className="space-y-4" aria-label="StudyNova AI 教材工作區">
    <Card className="!overflow-hidden !p-0 border-2 border-[var(--mint-line)] bg-[var(--mint-teal-soft)]">
      <div className="p-5 sm:p-7"><div className="flex flex-wrap items-center gap-2"><Badge tone="cyan">StudyNova AI 教材工作區</Badge><Badge tone="violet">真實教材來源</Badge></div><h2 className="mt-3 text-2xl font-black sm:text-4xl">一份教材，完成整套學習動作</h2><p className="mt-2 max-w-2xl text-sm leading-6 text-[var(--mint-ink-2)]">上傳或選取你已經有的教材，StudyNova 會在同一個工作區整理摘要、章節與重點，再讓你選擇講義、單字、測驗、Novi、朗讀或複習。不需要重複上傳。</p><div className="mt-4 flex flex-wrap gap-2"><Button onClick={() => setUploadOpen(true)}>＋ 匯入教材</Button><NovaCostNotice cost={materialCost} action="AI 教材整理" /></div></div>
    </Card>
    <div className="grid gap-4 lg:grid-cols-[minmax(220px,0.8fr)_minmax(0,1.8fr)]">
      <Card title="選取教材" subtitle="只會顯示你自己的真實教材。"><div className="space-y-2">{materials.loading && <Skeleton lines={4} />}{!materials.loading && !materials.data?.materials.length && <EmptyState icon="📁" title="還沒有教材" hint="先匯入一份 PDF、文字或圖片教材。" action={<Button size="sm" onClick={() => setUploadOpen(true)}>匯入第一份教材</Button>} />}{materials.data?.materials.map((item) => <button type="button" key={item.id} onClick={() => setSelectedId(item.id)} className={`w-full rounded-xl border p-3 text-left transition ${selectedId === item.id ? "border-[var(--mint-teal)]/70 bg-[var(--mint-teal)]/10" : "border-[var(--line)] bg-[var(--mint-surface-2)] hover:border-[var(--mint-teal)]/40"}`}><div className="flex items-start justify-between gap-2"><span className="min-w-0 truncate text-sm font-semibold">{item.title}</span><Badge tone={item.status === "ready" ? "green" : item.status === "failed" ? "rose" : "cyan"}>{item.status}</Badge></div><p className="mt-1 text-[11px] text-muted">{item.subject}・{item.kind.toUpperCase()}・教材 ID 已綁定</p></button>)}</div></Card>
      <Card title={material ? `目前教材：${material.title}` : "等待選取教材"} subtitle={material ? `${material.subject}・${material.kind.toUpperCase()}・所有輸出都會保留來源教材 ID` : "從左側選取教材後開始"}>
        {workspaceLoading && <Skeleton lines={5} />}
        {!workspaceLoading && !material && <EmptyState icon="✦" title="選一份教材開始" hint="工作區不會建立假資料；所有摘要、單字與測驗都從你選取的教材產生。" />}
        {!workspaceLoading && material && <div className="space-y-4"><div className="grid gap-2 sm:grid-cols-3"><div className="glass-soft rounded-xl p-3"><p className="text-[11px] text-muted">教材狀態</p><p className="mt-1 font-bold">{material.status}</p></div><div className="glass-soft rounded-xl p-3"><p className="text-[11px] text-muted">內容理解</p><p className="mt-1 font-bold">{understanding?.document ? `${understanding.document.status}・${understanding.blocks.length} 區塊` : "尚未開始"}</p></div><div className="glass-soft rounded-xl p-3"><p className="text-[11px] text-muted">目前學習包</p><p className="mt-1 font-bold">{pkg ? `${packageStatusLabel(pkg.status)}・${pkg.progress}%` : "尚未建立"}</p></div></div><div className="flex flex-wrap gap-2"><Button loading={packageBusy} disabled={material.status !== "ready" || isPackageActive(pkg?.status ?? "")} onClick={startPackage}>✨ 一鍵整理整份教材</Button><Button size="sm" variant="ghost" onClick={() => onNavigate("materials")}>教材詳細內容</Button></div>{pkg && <div className="rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/5 p-3"><div className="flex items-center justify-between text-xs"><span>學習包進度・{packageStatusLabel(pkg.status)}</span><b>{pkg.progress}%</b></div><div className="mt-2 h-2 overflow-hidden rounded-full bg-[var(--mint-surface-2)]"><div className="h-full rounded-full bg-[var(--mint-teal)] transition-all" style={{ width: `${pkg.progress}%` }} /></div>{Object.keys(pkg.errors ?? {}).length > 0 && <p className="mt-2 break-words text-xs text-[var(--mint-red)]">{Object.values(pkg.errors)[0]}</p>}</div>}{understanding?.document?.summary && <div className="glass-soft rounded-xl p-3"><p className="text-xs font-semibold text-[var(--mint-teal-dark)]">內容理解摘要</p><p className="mt-1 whitespace-pre-wrap text-sm leading-6">{understanding.document.summary}</p></div>}<div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">{WORKSPACE_ACTIONS.map((action) => <button type="button" key={action.key} onClick={() => { if (action.key === "voice") { speakMaterial(material.content); return; } if (action.key === "novi") { window.location.assign(`/ai?materialId=${encodeURIComponent(material.id)}`); return; } if (action.key === "quiz") { window.location.assign(`/study?tab=quiz&materialId=${encodeURIComponent(material.id)}`); return; } onNavigate(action.key === "review" ? "quick-memory" : action.key === "handout" ? "visual-notes" : action.key); }} className="flex min-h-[92px] items-start gap-3 rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] p-3 text-left transition hover:-translate-y-0.5 hover:border-[var(--mint-teal)]/45"><span className="grid h-9 w-9 shrink-0 place-items-center rounded-lg bg-[var(--mint-teal)]/10 text-lg text-[var(--mint-teal-dark)]">{action.icon}</span><span><b className="block text-sm">{action.title}</b><span className="mt-1 block text-[11px] leading-4 text-muted">{action.description}</span></span></button>)}</div><div className="rounded-xl border border-[var(--mint-line)] bg-[var(--mint-surface-2)] p-3 text-xs leading-5 text-muted"><b className="text-[var(--mint-teal-dark)]">來源保留：</b>教材 ID {material.id}・原文 {material.content.length.toLocaleString()} 字・理解區塊 {understanding?.blocks.length ?? 0} 個。AI 失敗會保留錯誤狀態，不會把失敗當成完成。</div></div>}
      </Card>
    </div>
    <Modal open={uploadOpen} onClose={() => setUploadOpen(false)} title="匯入教材到 AI 教材工作區"><div className="space-y-3"><p className="rounded-xl border border-[var(--mint-teal)]/25 bg-[var(--mint-teal)]/10 p-3 text-xs leading-5 text-[var(--mint-teal-dark)]">匯入後會建立一筆真實教材資料；之後所有工作區操作都沿用同一個教材 ID，不會重複建立。</p><Field label="教材標題" required><Input value={uploadTitle} onChange={(e) => setUploadTitle(e.target.value)} placeholder="例如：英文第三冊 Unit 4" /></Field><Field label="檔案（PDF／TXT／Markdown／圖片）"><input type="file" accept=".pdf,.txt,.md,image/*" onChange={(e) => setUploadFile(e.target.files?.[0] ?? null)} className="w-full rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] px-3 py-2 text-xs" /></Field><Field label="或貼上教材文字"><Textarea value={uploadContent} onChange={(e) => setUploadContent(e.target.value)} placeholder="貼上課文或講義內容…" /></Field><Button full loading={uploading} onClick={upload}>匯入並開啟工作區</Button></div></Modal>
  </section>;
}

export function MaterialsPanel() {
  const toast = useToast();
  const { data, loading, error, reload } = useApi<{ materials: Material[] }>("/materials");
  const quotas = useApi<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas");
  const materialCost = quotas.data?.quotas.find((item) => item.feature === "material_organize")?.novaCost ?? null;
  const [open, setOpen] = useState(false);
  const [title, setTitle] = useState("");
  const [subject, setSubject] = useState("英文");
  const [content, setContent] = useState("");
  const [file, setFile] = useState<File | null>(null);
  const [uploading, setUploading] = useState(false);
  const [materialProgress, setMaterialProgress] = useState<FileImportProgressState | null>(null);
  const [detail, setDetail] = useState<Material | null>(null);
  const [analysis, setAnalysis] = useState<Record<string, unknown> | null>(null);
  const [analyzing, setAnalyzing] = useState(false);
  const [packageOpen, setPackageOpen] = useState(false);
  const [packageMaterial, setPackageMaterial] = useState<Material | null>(null);
  const [packageSteps, setPackageSteps] = useState<string[]>(["handout", "notes", "key_points", "vocabulary", "quiz", "flashcards", "review"]);
  const [learningPackage, setLearningPackage] = useState<LearningPackageView | null>(null);
  const [packageBusy, setPackageBusy] = useState(false);
  const [retryingPackageStep, setRetryingPackageStep] = useState("");
  const [understanding, setUnderstanding] = useState<Record<string, { document: { status: string; summary: string } | null; blocks: Array<{ id: string; blockType: string; plainText: string; headingPath: string[] }>; segments: Array<{ id: string; text: string }> }>>({});
  const [understandingBusy, setUnderstandingBusy] = useState(false);
  const PACKAGE_STEPS = [{ key: "handout", label: "AI 手繪講義精華" }, { key: "notes", label: "建立筆記" }, { key: "key_points", label: "建立重點" }, { key: "vocabulary", label: "建立單字卡" }, { key: "quiz", label: "建立測驗" }, { key: "flashcards", label: "建立記憶卡" }, { key: "review", label: "建立複習內容" }];
  const [readingProgress, setReadingProgress] = useState<Record<string, number>>(() => {
    if (typeof window === "undefined") return {};
    try { return JSON.parse(window.localStorage.getItem("studynova-reading-progress") ?? "{}"); } catch { return {}; }
  });
  const [highlights, setHighlights] = useState<Record<string, string[]>>(() => {
    if (typeof window === "undefined") return {};
    try { return JSON.parse(window.localStorage.getItem("studynova-material-highlights") ?? "{}"); } catch { return {}; }
  });

  useEffect(() => {
    if (!learningPackage?.id || !["queued", "processing"].includes(learningPackage.status)) return;
    let active = true;
    let timer: number | undefined;
    const poll = async () => {
      try {
        const latest = await apiGet<{ package: LearningPackageView }>(`/learning-packages/${learningPackage.id}`);
        if (active) setLearningPackage((current) => current?.id === latest.package.id ? latest.package : current);
      } catch {
        // Keep polling during transient API errors; the server remains authoritative.
      }
      if (active) timer = window.setTimeout(poll, 1800);
    };
    timer = window.setTimeout(poll, 900);
    return () => {
      active = false;
      if (timer !== undefined) window.clearTimeout(timer);
    };
  }, [learningPackage?.id, learningPackage?.status]);

  function saveReadingProgress(materialId: string, value: number) {
    const next = { ...readingProgress, [materialId]: Math.max(0, Math.min(100, Math.round(value))) };
    setReadingProgress(next);
    window.localStorage.setItem("studynova-reading-progress", JSON.stringify(next));
    void apiPatch(`/materials/${materialId}/reading-progress`, { currentPage: 1, percent: next[materialId] }).catch(() => undefined);
  }

  function addHighlight(materialId: string) {
    const text = window.getSelection()?.toString().trim();
    if (!text) return toast.push("info", "請先選取教材中的文字，再按標註");
    const next = { ...highlights, [materialId]: Array.from(new Set([...(highlights[materialId] ?? []), text])).slice(-30) };
    setHighlights(next);
    window.localStorage.setItem("studynova-material-highlights", JSON.stringify(next));
    void apiPost(`/materials/${materialId}/highlights`, { pageNumber: 1, selectedText: text, color: "yellow" }).catch(() => undefined);
    toast.push("success", "已加入閱讀標註");
  }

  async function upload() {
    if (!title.trim()) {
      toast.push("error", "請輸入教材標題");
      return;
    }
    setUploading(true);
    setMaterialProgress({ current: 0, total: 1, label: "正在匯入教材", fileName: file?.name, stage: "準備上傳…" });
    try {
      const fd = new FormData();
      fd.append("title", title);
      fd.append("subject", subject);
      fd.append("content", content);
      if (file) fd.append("file", file);
      setMaterialProgress({ current: 0, total: 1, label: "正在匯入教材", fileName: file?.name, stage: "上傳並擷取文字…" });
      await apiPost("/materials", fd);
      setMaterialProgress({ current: 1, total: 1, label: "教材匯入完成", fileName: file?.name, stage: "文字擷取完成" });
      toast.push("success", "教材已上傳並完成文字擷取");
      setOpen(false);
      setTitle("");
      setSubject("英文");
      setContent("");
      setFile(null);
      await reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setUploading(false);
      window.setTimeout(() => setMaterialProgress(null), 2500);
    }
  }

  async function analyze(m: Material) {
    if (!confirmNovaSpend(`AI 整理教材「${m.title}」`, materialCost)) return;
    setAnalyzing(true);
    setAnalysis(null);
    try {
      const res = await apiPost<{ analysis: Record<string, unknown> }>(`/materials/${m.id}/analyze`);
      setAnalysis(res.analysis);
      toast.push("success", "AI 整理完成，已同步建立筆記");
      await reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setAnalyzing(false);
    }
  }

  async function understand(m: Material) {
    setUnderstandingBusy(true);
    try {
      const created = await apiPost<{ job: { id: string } }>(`/materials/${m.id}/understand`, {});
      for (let attempt = 0; attempt < 80; attempt += 1) {
        const status = await apiGet<{ job: { status: string }; items: Array<{ status: string; errorMessage: string }> }>(`/ai/background-jobs/${created.job.id}`);
        if (status.items[0]?.status === "completed") {
          const result = await apiGet<{ document: { status: string; summary: string } | null; blocks: Array<{ id: string; blockType: string; plainText: string; headingPath: string[] }>; segments: Array<{ id: string; text: string }> }>(`/materials/${m.id}/understanding`);
          setUnderstanding((current) => ({ ...current, [m.id]: result }));
          toast.push("success", "教材已完成內容理解，可依區塊閱讀與朗讀");
          return;
        }
        if (["failed", "cancelled"].includes(status.job.status)) throw new Error(status.items[0]?.errorMessage || "教材理解失敗");
        await new Promise((resolve) => window.setTimeout(resolve, 1200));
      }
      throw new Error("教材理解仍在背景處理，請稍後重新開啟");
    } catch (err) { toast.push("error", errorMessage(err)); } finally { setUnderstandingBusy(false); }
  }

  async function startLearningPackage() {
    if (!packageMaterial || !packageSteps.length) return;
    setPackageBusy(true);
    let packageId = "";
    try {
      const created = await apiPost<{ package: LearningPackageView }>("/learning-packages", { materialId: packageMaterial.id, steps: packageSteps });
      let current = created.package;
      packageId = current.id;
      setLearningPackage(current);
      const result = await apiPost<{ package: LearningPackageView }>(`/learning-packages/${current.id}/run`, { all: true });
      current = result.package;
      setLearningPackage(current);
      if (current.status === "completed") toast.push("success", "學習包建立完成，內容已同步到筆記、單字與題庫");
      else if (["queued", "processing"].includes(current.status)) toast.push("info", "學習包正在處理，完成度會自動更新。");
      else toast.push("error", Object.values(current.errors ?? {})[0] || "學習包未能完整建立，請查看各步驟錯誤並重試。");
    } catch (err) {
      toast.push("error", errorMessage(err));
      if (packageId) {
        try {
          const latest = await apiGet<{ package: LearningPackageView }>(`/learning-packages/${packageId}`);
          setLearningPackage(latest.package);
        } catch {
          setLearningPackage((current) => current ? { ...current, status: "failed", errors: { ...current.errors, _request: errorMessage(err) } } : current);
        }
      }
    } finally { setPackageBusy(false); }
  }

  async function retryPackageStep(step: string) {
    if (!learningPackage) return;
    setRetryingPackageStep(step);
    try {
      const result = await apiPost<{ package: LearningPackageView }>(`/learning-packages/${learningPackage.id}/run`, { step });
      setLearningPackage(result.package);
      if (["queued", "processing"].includes(result.package.status)) toast.push("info", "目前已有生成工作處理中，已同步最新進度。");
      else if (result.package.errors?.[step]) toast.push("error", result.package.errors[step]);
      else toast.push("success", `${PACKAGE_STEPS.find((item) => item.key === step)?.label ?? step} 已重試`);
    } catch (err) {
      toast.push("error", errorMessage(err));
      try {
        const latest = await apiGet<{ package: LearningPackageView }>(`/learning-packages/${learningPackage.id}`);
        setLearningPackage(latest.package);
      } catch { /* keep the last known state */ }
    }
    finally { setRetryingPackageStep(""); }
  }

  const handout = learningPackage?.results?.handout;

  return (
    <Card
      title="📚 我的教材"
      subtitle="教材專區：支援各科 PDF、TXT、圖片與直接貼上文字，上傳後可交給 AI幫你出題"
      action={<Button size="sm" onClick={() => setOpen(true)}>＋ 新增教材</Button>}
    >
      <NovaCostNotice cost={materialCost} action="AI 整理教材" className="mb-3" />
      {loading && <Skeleton lines={4} />}
      {error && <ErrorState message={error} onRetry={reload} />}
      {!loading && !error && !data?.materials.length && <EmptyState icon="📁" title="還沒有教材" hint="上傳課本講義 PDF 或貼上文字，AI 就能幫你整理。" />}

      <div className="max-h-[70vh] grid gap-2 overflow-y-auto overscroll-contain scroll-thin pr-1 touch-pan-y sm:grid-cols-2">
        {data?.materials.map((m) => (
          <div key={m.id} className="glass-soft solid-data-surface p-3">
            <div className="flex items-start justify-between gap-2">
              <div className="min-w-0">
                <p className="truncate text-sm font-medium">{m.title}</p>
                <p className="text-[11px] text-muted">
                  {m.subject}・{m.kind.toUpperCase()}・{new Date(m.createdAt).toLocaleDateString("zh-TW")}
                </p>
              </div>
              <Badge tone={m.status === "ready" ? "green" : m.status === "failed" ? "rose" : "cyan"}>{m.status}</Badge>
            </div>
            {m.summary && <p className="mt-1.5 line-clamp-2 text-xs text-muted">{m.summary}</p>}
            <div className="mt-2 flex items-center gap-2"><div className="h-1.5 min-w-0 flex-1 overflow-hidden rounded-full bg-[var(--mint-surface-2)]"><div className="h-full rounded-full bg-[var(--mint-teal)]" style={{ width: `${readingProgress[m.id] ?? 0}%` }} /></div><span className="text-[10px] text-muted">閱讀 {readingProgress[m.id] ?? 0}%</span></div>
            <div className="mt-2 flex flex-wrap gap-1.5">
              <Button size="sm" variant="ghost" onClick={() => { setDetail(m); setAnalysis(null); }}>
                查看
              </Button>
              <Button size="sm" variant="ghost" onClick={() => analyze(m)}>
                AI 整理
              </Button>
              <Button size="sm" variant="ghost" onClick={() => { setPackageMaterial(m); setPackageOpen(true); setLearningPackage(null); }}>
                ✨ 學習包
              </Button>
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  if (!confirm(`確定刪除教材「${m.title}」？`)) return;
                  await apiDelete(`/materials/${m.id}`);
                  toast.push("success", "已刪除");
                  await reload();
                }}
              >
                刪除
              </Button>
            </div>
          </div>
        ))}
      </div>

      <Modal open={open} onClose={() => setOpen(false)} title="新增教材">
        <div className="space-y-3">
          <div className="rounded-xl border border-[var(--mint-teal)]/25 bg-[var(--mint-teal)]/10 px-3 py-2 text-xs text-[var(--mint-teal-dark)]">可上傳 PDF、TXT、Markdown 或圖片；上傳後可直接提供給 AI幫你出。</div>
          <div className="grid grid-cols-2 gap-3"><Field label="標題" required><Input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="例如：物理第三章" /></Field><Field label="科目"><Select value={subject} onChange={(e) => setSubject(e.target.value)}>{SUBJECTS.map((item) => <option key={item}>{item}</option>)}</Select></Field></div>
          <Field label="檔案（PDF / TXT / 圖片）" hint="圖片與 PDF 會使用 AI 進行文字擷取，會消耗「教材整理」額度">
            <input
              type="file"
              accept=".pdf,.txt,.md,image/*"
              onChange={(e) => setFile(e.target.files?.[0] ?? null)}
              className="w-full rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] px-3 py-2 text-xs"
            />
          </Field>
          <Field label="或直接貼上教材文字">
            <Textarea value={content} onChange={(e) => setContent(e.target.value)} placeholder="貼上課文、講義內容…" />
          </Field>
          <Button full loading={uploading} onClick={upload}>
            上傳並處理
          </Button>
          <FileImportProgress progress={materialProgress} />
        </div>
      </Modal>

      <Modal open={packageOpen} onClose={() => setPackageOpen(false)} title={`✨ 一鍵變成學習包・${packageMaterial?.title ?? ""}`}>
        {!learningPackage ? (
          <div className="space-y-3">
            <p className="text-xs text-muted">勾選要建立的內容；系統會一次整理教材，再逐項保存。若失敗會顯示原因，並可單獨重試。</p>
            <div className="grid gap-2 sm:grid-cols-2">
              {PACKAGE_STEPS.map((step) => <label key={step.key} className="flex items-center gap-2 rounded-xl border border-[var(--line)] px-3 py-2 text-xs"><input type="checkbox" checked={packageSteps.includes(step.key)} onChange={(e) => setPackageSteps((current) => e.target.checked ? [...current, step.key] : current.filter((item) => item !== step.key))} className="accent-[var(--mint-teal)]" />{step.label}</label>)}
            </div>
            <Button full disabled={!packageSteps.length || packageBusy} loading={packageBusy} onClick={startLearningPackage}>開始建立學習包</Button>
          </div>
        ) : (
          <div className="space-y-3">
            <div className="flex items-center justify-between text-xs"><span>處理進度</span><b>{learningPackage.progress}%</b></div>
            <div className="h-2 overflow-hidden rounded-full bg-[var(--mint-surface-2)]"><div className="h-full rounded-full bg-[var(--mint-teal)] transition-all" style={{ width: `${learningPackage.progress}%` }} /></div>
            <p className="text-xs text-muted" aria-live="polite">
              {learningPackage.status === "queued" ? "已送出，等待生成工作開始。" : learningPackage.status === "processing" ? `正在處理：${PACKAGE_STEPS.find((item) => item.key === learningPackage.currentStep)?.label ?? "教材內容"}。` : learningPackage.status === "completed" ? "學習包建立完成。" : learningPackage.status === "failed" ? "生成失敗，請查看下方原因並重試。" : "部分步驟尚未完成，可重試失敗項目。"}
            </p>
            {learningPackage.errors?._request && <p className="rounded-lg border border-[var(--mint-red)]/30 bg-[var(--mint-red)]/10 p-2 text-xs text-[var(--mint-red)]">{learningPackage.errors._request}</p>}
            <div className="space-y-2">
              {learningPackage.selectedSteps.map((step) => {
                const error = learningPackage.errors?.[step];
                const done = Boolean(learningPackage.results?.[step]?.completedAt);
                const active = learningPackage.status === "processing" && learningPackage.currentStep === step;
                return <div key={step} className="rounded-xl border border-[var(--line)] px-3 py-2 text-xs">
                  <div className="flex items-center justify-between gap-2"><span>{PACKAGE_STEPS.find((item) => item.key === step)?.label ?? step}</span>{error ? <Button size="sm" variant="ghost" loading={retryingPackageStep === step} disabled={Boolean(retryingPackageStep)} onClick={() => void retryPackageStep(step)}>重試</Button> : <Badge tone={active ? "cyan" : done ? "green" : "muted"}>{active ? "處理中" : done ? "完成" : learningPackage.status === "queued" ? "等待中" : "尚未完成"}</Badge>}</div>
                  {error && <p className="mt-2 break-words text-[11px] leading-5 text-[var(--mint-red)]" role="alert">{error}</p>}
                </div>;
              })}
            </div>
            {Boolean(handout?.completedAt) && <div className="relative overflow-hidden rounded-2xl border-2 border-[var(--mint-amber)]/35 bg-[var(--mint-amber-bg)] p-4 text-slate-900 shadow-[4px_5px_0_rgba(251,191,36,.35)]"><div className="pointer-events-none absolute -right-4 -top-5 rotate-12 text-6xl opacity-20">✎</div><div className="relative"><div className="flex flex-wrap items-center gap-2"><Badge tone="gold">AI 手繪講義精華</Badge><Badge tone="muted">來源已保存</Badge></div><h3 className="mt-2 text-lg font-black">{String(handout?.title ?? "教材手繪重點")}</h3><p className="mt-2 whitespace-pre-wrap text-sm leading-6">{String(handout?.summary ?? "")}</p>{Array.isArray(handout?.keyPoints) && <ul className="mt-3 space-y-2 text-sm leading-6">{handout.keyPoints.map((item, index) => <li key={`${String(item)}-${index}`} className="rounded-xl border border-[var(--mint-amber)]/45 bg-[var(--mint-surface-2)] px-3 py-2"><span className="mr-2 font-black text-[var(--mint-amber)]">{index + 1}.</span>{String(item)}</li>)}</ul>}<p className="mt-3 border-t border-[var(--mint-amber)]/30 pt-2 text-[11px] leading-5 text-[var(--mint-muted)]">{String(handout?.disclaimer ?? "AI 生成內容，僅供學習參考；請以原始教材與老師說明為準。")}<br />來源教材 ID：{String(handout?.sourceMaterialId ?? "")}</p></div></div>}
            {learningPackage.status === "completed" && <p className="text-xs text-[var(--mint-teal-dark)]">建立完成：手繪講義、筆記、單字、題目與複習資料已寫入你的帳號。</p>}
          </div>
        )}
      </Modal>

      <Modal open={Boolean(detail)} onClose={() => setDetail(null)} title={detail?.title ?? ""} wide>
        {detail && (
          <div className="space-y-3">
            <div className="flex flex-wrap gap-1.5">
              <Badge tone="cyan">{detail.subject}</Badge>
              <Badge tone="muted">{detail.kind}</Badge>
              {detail.tags.map((t) => (
                <Badge key={t} tone="violet">
                  {t}
                </Badge>
              ))}
            </div>
            {detail.summary && (
              <div className="glass-soft p-3 text-sm">
                <p className="mb-1 text-xs text-muted">AI 摘要</p>
                {detail.summary}
              </div>
            )}
            <div className="flex min-w-0 flex-wrap items-center gap-2"><Button size="sm" variant="ghost" onClick={() => addHighlight(detail.id)}>標註選取文字</Button><Button size="sm" variant="ghost" loading={understandingBusy} onClick={() => void understand(detail)}>內容理解</Button><BrowserSpeechControls key={detail.id} text={detail.content} /><label className="flex min-w-[180px] flex-1 items-center gap-2 text-[11px] text-muted"><span>閱讀進度</span><input type="range" min="0" max="100" value={readingProgress[detail.id] ?? 0} onChange={(e) => saveReadingProgress(detail.id, Number(e.target.value))} className="min-w-0 flex-1" /></label></div>
            <div className="max-h-64 overflow-y-auto scroll-thin whitespace-pre-wrap rounded-xl bg-[var(--mint-surface-2)] p-3 text-xs leading-relaxed select-text">{detail.content || "（沒有文字內容）"}</div>
            {understanding[detail.id]?.blocks?.length ? <div className="max-h-72 space-y-2 overflow-y-auto rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/5 p-3 text-xs">{understanding[detail.id].blocks.map((block) => <div key={block.id} className="rounded-lg bg-[var(--mint-surface-2)] p-2"><Badge tone="cyan">{block.blockType}</Badge>{block.headingPath?.length ? <p className="mt-1 text-[10px] text-muted">{block.headingPath.join(" / ")}</p> : null}<p className="mt-1 whitespace-pre-wrap leading-5">{block.plainText}</p></div>)}</div> : null}
            {(highlights[detail.id] ?? []).length > 0 && <div className="glass-soft space-y-1 p-3 text-xs"><p className="font-medium">我的閱讀標註</p>{(highlights[detail.id] ?? []).map((item, index) => <p key={`${item}-${index}`} className="rounded-lg bg-[#D9F2EE] p-2 text-[#0B7A6B]">{item}</p>)}</div>}
            <div className="flex flex-wrap gap-2">
              <Button size="sm" loading={analyzing} onClick={() => analyze(detail)}>
                AI 整理重點
              </Button>
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  const vis = detail.visibility === "private" ? "link" : "private";
                  const result = await apiPatch<{ material: Material }>(`/materials/${detail.id}`, { visibility: vis });
                  toast.push("success", vis === "link" ? "已建立分享連結權限" : "已改為私人");
                  await reload();
                  setDetail({ ...detail, visibility: vis, shareSlug: result.material.shareSlug });
                }}
              >
                {detail.visibility === "private" ? "設為可分享" : "設為私人"}
              </Button>
            </div>
            {detail.visibility === "link" && detail.shareSlug && (
              <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/5 p-3 text-xs">
                <span className="break-all text-muted">持有此連結的登入使用者可查看</span>
                <Button size="sm" variant="ghost" onClick={async () => {
                  try {
                    await navigator.clipboard.writeText(`${window.location.origin}/materials/shared/${detail.shareSlug}`);
                    toast.push("success", "教材分享連結已複製");
                  } catch {
                    toast.push("error", "無法複製連結，請確認瀏覽器剪貼簿權限");
                  }
                }}>複製分享連結</Button>
              </div>
            )}
            {analysis && (
              <div className="glass-soft space-y-2 p-3 text-xs">
                {Array.isArray(analysis.keyPoints) && (
                  <div>
                    <p className="mb-1 font-medium">重點</p>
                    <ul className="list-disc space-y-0.5 pl-4">
                      {(analysis.keyPoints as string[]).map((k, i) => (
                        <li key={i}>{k}</li>
                      ))}
                    </ul>
                  </div>
                )}
                {Array.isArray(analysis.vocabulary) && (analysis.vocabulary as Array<{ word: string; meaning: string }>).length > 0 && (
                  <div>
                    <p className="mb-1 font-medium">單字</p>
                    <div className="flex flex-wrap gap-1.5">
                      {(analysis.vocabulary as Array<{ word: string; meaning: string }>).map((v, i) => (
                        <Badge key={i} tone="cyan">
                          {v.word}：{v.meaning}
                        </Badge>
                      ))}
                    </div>
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </Modal>
    </Card>
  );
}

type OcrPage = { id: string; orderIndex: number; rotation: number; text: string; status: string; imageUrl: string | null; highlights: Array<{ color: string; x: number; y: number; w: number; h: number }>; crop: { x: number; y: number; w: number; h: number } | null };
type OcrDoc = { id: string; title: string; subject: string; status: string; combinedText: string; aiResult?: Record<string, unknown> | null };

const HIGHLIGHT_COLORS = [
  { key: "yellow", label: "黃：本次考試", css: "#facc15" },
  { key: "green", label: "綠：重要", css: "var(--mint-teal)" },
  { key: "blue", label: "藍：句子", css: "#60a5fa" },
  { key: "pink", label: "粉：單字", css: "#f472b6" },
  { key: "orange", label: "橘：注意", css: "#fb923c" },
];

export function OcrPanel() {
  const toast = useToast();
  const list = useApi<{ documents: OcrDoc[] }>("/ocr/documents");
  const [searchTerm, setSearchTerm] = useState("");
  const history = useApi<{ documents: Array<{ id: string; title: string; subject: string; analysis_kind: string }> }>(searchTerm.trim() ? `/ocr/search?q=${encodeURIComponent(searchTerm.trim())}` : null, [searchTerm]);
  const [activeId, setActiveId] = useState<string | null>(null);
  const OCR_ENGLISH_WARNING = "提醒：圖片 OCR 目前只提供分析英文科目。若上傳其他科目圖片，可能無法正確分析；如要解答其他科目，請前往解題專區或直接詢問 Novi，隨時歡迎。";
  const detail = useApi<{ document: OcrDoc; pages: OcrPage[] }>(activeId ? `/ocr/documents/${activeId}` : null, [activeId]);
  const quotas = useApi<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas");
  const imageOcrCost = quotas.data?.quotas.find((item) => item.feature === "image_ocr")?.novaCost ?? null;
  const multiImageOcrCost = quotas.data?.quotas.find((item) => item.feature === "multi_image_ocr")?.novaCost ?? null;
  const visionPreflightCost = quotas.data?.quotas.find((item) => item.feature === "camera_vision_preflight")?.novaCost ?? null;
  const visionAnalysisCost = quotas.data?.quotas.find((item) => item.feature === "camera_vision_analysis")?.novaCost ?? null;
  const aiContextCost = quotas.data?.quotas.find((item) => item.feature === "ai_context")?.novaCost ?? null;
  const [busy, setBusy] = useState(false);
  const [mode, setMode] = useState<"highlight" | "crop">("highlight");
  const [analysisMode, setAnalysisMode] = useState<"auto" | "vocabulary" | "sentences" | "questions">("auto");
  const [color, setColor] = useState("yellow");
  const [highlightPriorityEnabled, setHighlightPriorityEnabled] = useState(false);
  const [highlightPrefs, setHighlightPrefs] = useState({ vocabulary: "pink", sentence: "blue", keypoint: "yellow" });
  const [result, setResult] = useState<{ action: string; result: Record<string, unknown> } | null>(null);
  const [visionPreflight, setVisionPreflight] = useState<Record<string, unknown> | null>(null);
  const [visionAnalysis, setVisionAnalysis] = useState<Record<string, unknown> | null>(null);
  const [selectedVisionItems, setSelectedVisionItems] = useState<string[]>([]);
  const [latestBatchIds, setLatestBatchIds] = useState<string[]>([]);
  const [latestBatchNumber, setLatestBatchNumber] = useState<number | null>(null);
  const [ocrProgress, setOcrProgress] = useState<FileImportProgressState | null>(null);
  const currentOcrPages = latestBatchIds.length || detail.data?.pages.length || 0;
  const ocrTotalCost = typeof imageOcrCost === "number" ? imageOcrCost * currentOcrPages + (currentOcrPages > 1 ? (multiImageOcrCost ?? 0) : 0) : null;
  const [cameraOpen, setCameraOpen] = useState(false);
  const [cameraFacing, setCameraFacing] = useState<"environment" | "user">("environment");
  const [torchOn, setTorchOn] = useState(false);
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const cameraStream = useRef<MediaStream | null>(null);
  const drag = useRef<{ pageId: string; startX: number; startY: number } | null>(null);

  useEffect(() => {
    const batches = detail.data?.document.aiResult?.uploadBatches;
    const last = Array.isArray(batches) ? batches.at(-1) : null;
    if (!last || typeof last !== "object") return;
    const item = last as { batchNumber?: number; pageIds?: unknown[] };
    if (latestBatchIds.length) return;
    // Restore the persisted latest batch after a page refresh.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setLatestBatchIds(Array.isArray(item.pageIds) ? item.pageIds.filter((id): id is string => typeof id === "string") : []);
    setLatestBatchNumber(typeof item.batchNumber === "number" ? item.batchNumber : null);
  }, [detail.data, latestBatchIds.length]);

  useEffect(() => {
    if (!cameraOpen) {
      cameraStream.current?.getTracks().forEach((track) => track.stop());
      cameraStream.current = null;
      return;
    }
    if (!navigator.mediaDevices?.getUserMedia) {
      toast.push("error", "此瀏覽器不支援網頁相機，請改用相簿上傳");
      return;
    }
    let cancelled = false;
    void navigator.mediaDevices.getUserMedia({ video: { facingMode: cameraFacing, width: { ideal: 1920 }, height: { ideal: 1080 } }, audio: false }).then((stream) => {
      if (cancelled) {
        stream.getTracks().forEach((track) => track.stop());
        return;
      }
      cameraStream.current = stream;
      if (videoRef.current) videoRef.current.srcObject = stream;
    }).catch(() => toast.push("error", "無法開啟相機，請確認瀏覽器權限或改用相簿上傳"));
    return () => {
      cancelled = true;
      cameraStream.current?.getTracks().forEach((track) => track.stop());
      cameraStream.current = null;
    };
  }, [cameraFacing, cameraOpen, toast]);

  async function toggleTorch() {
    const track = cameraStream.current?.getVideoTracks()[0] as (MediaStreamTrack & { applyConstraints?: (constraints: MediaTrackConstraints) => Promise<void> }) | undefined;
    if (!track?.applyConstraints) {
      toast.push("info", "此裝置或瀏覽器不支援網頁閃光燈控制");
      return;
    }
    try {
      await track.applyConstraints({ advanced: [{ torch: !torchOn } as MediaTrackConstraintSet] });
      setTorchOn((value) => !value);
    } catch {
      toast.push("info", "此裝置不允許網頁控制閃光燈，請使用系統相機設定");
    }
  }

  async function captureCamera() {
    const video = videoRef.current;
    if (!video || video.videoWidth === 0) return;
    const canvas = document.createElement("canvas");
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    canvas.getContext("2d")?.drawImage(video, 0, 0);
    const blob = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/jpeg", 0.92));
    if (!blob) return;
    await uploadImages({ 0: new File([blob], `camera-${Date.now()}.jpg`, { type: "image/jpeg" }), length: 1, item: () => null } as unknown as FileList);
    setCameraOpen(false);
  }

  function confirmEnglishOcr() {
    return window.confirm(OCR_ENGLISH_WARNING);
  }

  async function createDoc() {
    if (!confirmEnglishOcr()) return;
    setBusy(true);
    try {
      const res = await apiPost<{ document: OcrDoc }>("/ocr/documents", { title: `英文辨識 ${new Date().toLocaleDateString("zh-TW")}`, subject: "英文" });
      setActiveId(res.document.id);
      setLatestBatchIds([]);
      setLatestBatchNumber(null);
      setVisionPreflight(null);
      setVisionAnalysis(null);
      await list.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function uploadImages(files: FileList | null) {
    if (!files?.length || !activeId) return;
    if (detail.data?.document.subject !== "英文") {
      toast.push("info", "圖片 OCR 目前只支援英文；其他科目請到解題專區或詢問 Novi。");
      return;
    }
    if (!confirmEnglishOcr()) return;
    setBusy(true);
    setOcrProgress({ current: 0, total: files.length, label: "正在匯入 OCR 圖片", fileName: files[0]?.name, stage: "上傳圖片…" });
    try {
      const fd = new FormData();
      Array.from(files).forEach((f) => fd.append("files", f));
      const res = await apiPost<{ pages: Array<{ id: string }>; batchNumber: number }>(`/ocr/documents/${activeId}/pages`, fd);
      setOcrProgress({ current: files.length, total: files.length, label: "OCR 圖片匯入完成", fileName: files[files.length - 1]?.name, stage: "已加入待辨識清單" });
      setLatestBatchIds(res.pages.map((page) => page.id));
      setLatestBatchNumber(res.batchNumber);
      toast.push("success", `第 ${res.batchNumber} 次上傳：已加入 ${files.length} 張圖片；接下來只會分析這一批`);
      await detail.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
      window.setTimeout(() => setOcrProgress(null), 3500);
    }
  }

  async function runOcr(allPages = false) {
    if (!activeId) return;
    if (!confirmEnglishOcr()) return;
    const pageIds = allPages ? detail.data?.pages.map((p) => p.id) : latestBatchIds.length ? latestBatchIds : detail.data?.pages.map((p) => p.id);
    const pageCount = pageIds?.length ?? 0;
    let cost: number | null = null;
    if (typeof imageOcrCost === "number" && (pageCount <= 1 || typeof multiImageOcrCost === "number")) {
      cost = imageOcrCost * pageCount + (pageCount > 1 ? (multiImageOcrCost ?? 0) : 0);
    }
    if (!confirmNovaSpend(`AI OCR（${pageCount} 頁）`, cost)) return;
    setBusy(true);
    setOcrProgress({ current: 0, total: pageCount, label: "正在進行 OCR 辨識", stage: "等待辨識結果…" });
    try {
      const res = await apiPost<{ results?: Array<{ ok: boolean; error?: string; errorCode?: string }> }>(`/ocr/documents/${activeId}/run`, { pageIds });
      const results = res.results ?? [];
      setOcrProgress({ current: results.length, total: pageCount, label: "OCR 辨識完成", stage: `成功 ${results.filter((item) => item.ok).length} 張，失敗 ${results.filter((item) => !item.ok).length} 張` });
      const ok = res.results?.filter((item) => item.ok).length ?? 0;
      const failed = (res.results?.length ?? 0) - ok;
      const failureDetail = res.results?.filter((item) => !item.ok).map((item) => `${item.error ?? "辨識失敗"}（${item.errorCode ?? "SN-SYS-9901"}）`).join("；");
      toast.push(failed ? "info" : "success", `OCR 完成：${ok} 張成功${failed ? `，${failed} 張失敗：${failureDetail}` : ""}`);
      await detail.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function addOcrToMaterial() {
    if (!activeId || !detail.data?.document.combinedText.trim()) {
      toast.push("info", "請先完成 OCR 辨識");
      return;
    }
    if (!window.confirm("要將這份 OCR 全文加入「我的教材」嗎？")) return;
    setBusy(true);
    try {
      const form = new FormData();
      form.set("title", `OCR・${detail.data.document.title}`);
      form.set("subject", detail.data.document.subject);
      form.set("content", detail.data.document.combinedText);
      await apiPost("/materials", form);
      toast.push("success", "已加入我的教材");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function addOcrVocabulary() {
    if (!activeId || !detail.data?.document.combinedText.trim()) {
      toast.push("info", "請先完成 OCR 辨識");
      return;
    }
    if (!confirmNovaSpend("AI 整理並加入我的單字", aiContextCost)) return;
    setBusy(true);
    try {
      const res = await apiPost<{ result: { vocabulary?: unknown[] }; saved?: number; duplicates?: number }>(`/ocr/documents/${activeId}/transform`, { action: "vocabulary" });
      const count = Array.isArray(res.result?.vocabulary) ? res.result.vocabulary.length : 0;
      toast.push("success", count ? `已加入 ${res.saved ?? count} 個單字${res.duplicates ? `，${res.duplicates} 個已存在未重複加入` : ""}` : "沒有找到可加入的單字");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function transform(action: string) {
    if (!activeId) return;
    if (!confirmNovaSpend("AI 轉換學習內容", aiContextCost)) return;
    setBusy(true);
    setResult(null);
    try {
      const res = await apiPost<{ action: string; result: Record<string, unknown> }>(`/ocr/documents/${activeId}/transform`, { action });
      setResult(res);
      toast.push("success", "AI 轉換完成");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  async function saveLearning(action: "vocabulary" | "note" | "question", item: Record<string, unknown>) {
    if (!activeId) return;
    if (!window.confirm(`要將這筆${action === "vocabulary" ? "單字／片語" : action === "note" ? "筆記" : "題目"}加入「我的教材／我的單字」嗎？加入後可以在學習中心查看並製作測驗。`)) return;
    try {
      const res = await apiPost<{ saved: number; duplicates: number }>(`/ocr/documents/${activeId}/learning-action`, { action, items: [item] });
      toast.push("success", res.duplicates ? "這筆資料已存在，沒有重複建立" : `已加入${action === "vocabulary" ? "單字本" : action === "note" ? "筆記" : "題目／錯題資料"}`);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function saveVocabularyBatch(items: Array<Record<string, unknown>>) {
    if (!activeId || !items.length) return;
    if (!window.confirm(`AI 已整理出 ${items.length} 個單字／片語，要加入「我的單字」嗎？`)) return;
    try {
      const res = await apiPost<{ saved: number; duplicates: number }>(`/ocr/documents/${activeId}/learning-action`, { action: "vocabulary", items });
      toast.push("success", `已加入 ${res.saved} 個單字${res.duplicates ? `，${res.duplicates} 個已存在` : ""}`);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function saveLearningBatch(action: "vocabulary" | "note" | "sentence" | "question", items: Array<Record<string, unknown>>) {
    if (!activeId || !items.length) return;
    if (!window.confirm(`要將分析結果中的 ${items.length} 筆內容加入${action === "vocabulary" ? "我的單字" : action === "sentence" ? "句子庫" : action === "note" ? "我的重點／筆記" : "題目資料"}嗎？`)) return;
    try {
      const res = await apiPost<{ saved: number; duplicates: number }>(`/ocr/documents/${activeId}/learning-action`, { action, items });
      toast.push("success", `已加入 ${res.saved} 筆${res.duplicates ? `，${res.duplicates} 筆已存在未重複加入` : ""}`);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function createCameraQuiz() {
    if (!activeId || !visionAnalysis) return;
    const sourceItems = Array.isArray(visionAnalysis.items) ? (visionAnalysis.items as Array<Record<string, unknown>>) : [];
    const items = sourceItems.flatMap((item) => {
      if (item.kind === "question") return [item];
      if (item.kind === "vocabulary") {
        const language = item.language && typeof item.language === "object" ? item.language as Record<string, unknown> : {};
        const meanings = Array.isArray(item.meanings) ? item.meanings : Array.isArray(language.meanings) ? language.meanings : [];
        const meaning = String(item.meaning ?? (meanings[0] && typeof meanings[0] === "object" ? (meanings[0] as Record<string, unknown>).meaning : "") ?? "").trim();
        return meaning ? [{ ...item, kind: "question", rawText: `${meaning} 的英文是？`, elements: { options: [{ text: String(item.word ?? "") }] }, answer: { value: String(item.word ?? "") }, type: "單字四選一" }] : [];
      }
      if (item.kind === "sentence") return [{ ...item, kind: "question", rawText: String(item.rawText ?? item.label ?? ""), type: "句子理解" }];
      return [];
    });
    if (!items.length) {
      toast.push("info", "目前分析結果沒有可建立測驗的單字、句子或題目");
      return;
    }
    if (!window.confirm(`要將這 ${items.length} 個辨識內容建立成測驗，並加入你的題庫嗎？`)) return;
    try {
      const res = await apiPost<{ saved: number; quiz?: { title: string } }>(`/ocr/documents/${activeId}/learning-action`, { action: "quiz", items });
      toast.push("success", res.quiz ? `已建立 ${res.quiz.title}` : `已建立 ${res.saved} 題練習`);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function vision(stage: "preflight" | "analyze", force = false, allPages = false) {
    if (!activeId) return;
    if (!confirmEnglishOcr()) return;
    const cost = stage === "preflight" ? visionPreflightCost : visionAnalysisCost;
    if (!confirmNovaSpend(stage === "preflight" ? "圖片品質預檢" : "影像理解分析", cost)) return;
    setBusy(true);
    try {
      const res = await apiPost<{ stage: string; preflight?: Record<string, unknown>; analysis?: Record<string, unknown>; retakeMessage?: string | null }>(`/ocr/documents/${activeId}/vision-analysis`, {
        stage,
        pageIds: allPages ? detail.data?.pages.map((p) => p.id) : latestBatchIds.length ? latestBatchIds : detail.data?.pages.map((p) => p.id),
        itemIds: selectedVisionItems.length ? selectedVisionItems : undefined,
        analysisMode,
        // 不預設任何顏色，讓 AI 自己判斷圖片中是否真的有螢光筆與其語意。
        selectedHighlightColors: highlightPriorityEnabled ? [highlightPrefs.vocabulary, highlightPrefs.sentence, highlightPrefs.keypoint] : [],
        highlightPreferences: highlightPriorityEnabled ? highlightPrefs : null,
        force,
      });
      if (stage === "preflight") {
        setVisionPreflight(res.preflight ?? null);
        setVisionAnalysis(null);
        setSelectedVisionItems([]);
        toast.push(res.retakeMessage ? "error" : "success", res.retakeMessage ?? "圖片品質與內容偵測完成");
      } else {
        setVisionAnalysis(res.analysis ?? null);
        toast.push("success", "影像理解分析完成，可檢查並編輯結果");
      }
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  function onPointerDown(e: React.PointerEvent<HTMLDivElement>, pageId: string) {
    const rect = e.currentTarget.getBoundingClientRect();
    drag.current = { pageId, startX: (e.clientX - rect.left) / rect.width, startY: (e.clientY - rect.top) / rect.height };
  }

  async function onPointerUp(e: React.PointerEvent<HTMLDivElement>, page: OcrPage) {
    if (!drag.current || drag.current.pageId !== page.id) return;
    const rect = e.currentTarget.getBoundingClientRect();
    const endX = (e.clientX - rect.left) / rect.width;
    const endY = (e.clientY - rect.top) / rect.height;
    const x = Math.min(drag.current.startX, endX);
    const y = Math.min(drag.current.startY, endY);
    const w = Math.abs(endX - x - (endX - drag.current.startX) + (endX - drag.current.startX));
    const box = { x, y, w: Math.abs(endX - drag.current.startX), h: Math.abs(endY - drag.current.startY) };
    drag.current = null;
    if (box.w < 0.03 || box.h < 0.02) return;
    void w;
    try {
      if (mode === "highlight") {
        await apiPatch(`/ocr/pages/${page.id}`, { highlights: [...page.highlights, { color, ...box }] });
      } else {
        await apiPatch(`/ocr/pages/${page.id}`, { crop: box });
      }
      await detail.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  return (
    <Card
      title="🖼️ 圖片 OCR 與轉學習內容"
      subtitle="拍照或上傳多張圖片 → 排序／旋轉／裁切／螢光筆標記 → AI 辨識 → 轉成筆記、題目、記憶卡"
      action={
        <div className="flex gap-1.5">
          <Select value={activeId ?? ""} onChange={(e) => { setActiveId(e.target.value || null); setLatestBatchIds([]); setLatestBatchNumber(null); setVisionPreflight(null); setVisionAnalysis(null); }} className="!w-auto !py-1.5 text-xs">
            <option value="">選擇文件…</option>
            {list.data?.documents.map((d) => (
              <option key={d.id} value={d.id}>
                {d.title}
              </option>
            ))}
          </Select>
          <span className="rounded-xl border border-[var(--mint-teal)]/30 bg-[var(--mint-teal)]/10 px-3 py-1.5 text-xs text-[var(--mint-teal-dark)]">OCR 僅英文</span>
          <Button size="sm" loading={busy} onClick={createDoc}>
            ＋ 新英文 OCR 文件
          </Button>
        </div>
      }
    >
      <div className="space-y-2 rounded-xl bg-[var(--mint-surface-2)] p-2"><Input value={searchTerm} onChange={(e) => setSearchTerm(e.target.value)} placeholder="搜尋分析紀錄，例如 environment、二次函數…" />{searchTerm.trim() && <div className="max-h-32 space-y-1 overflow-y-auto scroll-thin">{history.loading && <p className="text-xs text-muted">搜尋中…</p>}{history.data?.documents.map((d) => <button key={d.id} onClick={() => { setActiveId(d.id); setSearchTerm(""); }} className="flex w-full items-center justify-between rounded-lg px-2 py-1.5 text-left text-xs hover:bg-[var(--mint-surface-2)]"><span className="truncate">{d.title}・{d.subject}</span><span className="text-muted">{d.analysis_kind}</span></button>)}{!history.loading && !history.data?.documents.length && <p className="text-xs text-muted">找不到符合的私人分析紀錄。</p>}</div>}</div>
      {!activeId && <EmptyState icon="📷" title="建立一份辨識文件開始" hint="可一次上傳多張課本、考卷或黑板照片。" />}

                {activeId && (
        <div className="space-y-3">
          <div className="grid gap-2 sm:grid-cols-2">
            <NovaCostNotice cost={imageOcrCost} action="AI OCR（每頁）" />
            <NovaCostNotice cost={multiImageOcrCost} action="多頁 OCR 額外費用" />
            <NovaCostNotice cost={visionPreflightCost} action="圖片品質預檢" />
            <NovaCostNotice cost={visionAnalysisCost} action="影像理解分析" />
            <NovaCostNotice cost={aiContextCost} action="AI 轉換學習內容" />
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <label className="focus-ring cursor-pointer rounded-xl border border-[var(--line)] px-3 py-2 text-xs hover:bg-[var(--mint-surface-2)]">
              📁 選擇圖片（可多選）
              <input type="file" accept="image/*" multiple className="hidden" onChange={(e) => { if ((e.target.files?.length ?? 0) > 5) toast.push("info", "建議每批最多 3–5 張；3 張通常是速度與辨識品質的最佳平衡。仍可分批上傳更多圖片。"); uploadImages(e.target.files); }} />
            </label>
            <label className="focus-ring cursor-pointer rounded-xl border border-[var(--line)] px-3 py-2 text-xs hover:bg-[var(--mint-surface-2)]">
              📸 拍照
              <input type="file" accept="image/*" capture="environment" className="hidden" onChange={(e) => uploadImages(e.target.files)} />
            </label>
            <Button size="sm" loading={busy} onClick={runOcr}>
              ✨ 開始 AI 辨識{typeof ocrTotalCost === "number" ? `（扣 ${ocrTotalCost} Nova）` : ""}
            </Button>
            {(detail.data?.pages.length ?? 0) > 1 && <Button size="sm" variant="outline" loading={busy} onClick={() => runOcr(true)}>辨識全部 {detail.data?.pages.length} 張</Button>}
            <FileImportProgress progress={ocrProgress} />
            <span className="w-full rounded-lg border border-[var(--mint-amber)]/25 bg-[var(--mint-amber)]/10 px-2 py-1.5 text-[11px] text-[var(--mint-amber)]">目前僅分析英文科目。其他科目圖片可能無法正確分析；如要解題，請前往解題專區或詢問 Novi。</span>
            <Button size="sm" variant="ghost" disabled={!detail.data?.document.combinedText.trim()} onClick={addOcrToMaterial}>
              加入我的教材
            </Button>
            {detail.data?.document.subject === "英文" && <Button size="sm" variant="ghost" disabled={!detail.data?.document.combinedText.trim()} onClick={addOcrVocabulary}>AI 整理並加入英文單字</Button>}
            {latestBatchNumber && <Badge tone="cyan">目前分析第 {latestBatchNumber} 批（{latestBatchIds.length} 張）</Badge>}
            <Select value={analysisMode} onChange={(e) => setAnalysisMode(e.target.value as typeof analysisMode)} className="!w-auto !py-1.5 text-xs" aria-label="AI 分析模式">
              <option value="auto">智慧讀取（AI 自動判斷）</option>
              {detail.data?.document.subject === "英文" && <option value="vocabulary">只分析英文單字／片語</option>}
              {detail.data?.document.subject === "英文" && <option value="sentences">只分析英文句子／句型</option>}
              <option value="questions">只分析題目</option>
            </Select>
            <label className="flex items-center gap-1.5 rounded-lg border border-[var(--line)] px-2 py-1.5 text-xs">
              <input type="checkbox" checked={highlightPriorityEnabled} onChange={(e) => setHighlightPriorityEnabled(e.target.checked)} className="accent-[var(--mint-teal)]" />
              螢光筆優先分析
            </label>
            {highlightPriorityEnabled && <div className="flex flex-wrap items-center gap-1.5 rounded-lg border border-[var(--mint-amber)]/30 px-2 py-1.5 text-xs">
              <span className="text-muted">顏色用途：</span>
              {([['vocabulary', '單字'], ['sentence', '句子'], ['keypoint', '重點']] as const).map(([key, label]) => <label key={key} className="flex items-center gap-1"><span>{label}</span><select value={highlightPrefs[key]} onChange={(e) => setHighlightPrefs((old) => ({ ...old, [key]: e.target.value }))} className="rounded bg-[var(--mint-surface-2)] px-1 py-0.5"><option value="yellow">黃</option><option value="green">綠</option><option value="blue">藍</option><option value="pink">粉</option><option value="orange">橘</option><option value="purple">紫</option></select></label>)}
            </div>}
            <Button size="sm" variant="ghost" onClick={() => setCameraOpen(true)}>開啟取景器</Button>
            <div className="hidden">
              <button onClick={() => setMode("highlight")} className={`rounded-lg px-2 py-1 ${mode === "highlight" ? "bg-[var(--mint-teal)]/30" : "bg-[var(--mint-surface-2)]"}`}>
                螢光筆
              </button>
              <button onClick={() => setMode("crop")} className={`rounded-lg px-2 py-1 ${mode === "crop" ? "bg-[var(--mint-teal)]/30" : "bg-[var(--mint-surface-2)]"}`}>
                裁切
              </button>
              {mode === "highlight" &&
                HIGHLIGHT_COLORS.map((c) => (
                  <button
                    key={c.key}
                    onClick={() => setColor(c.key)}
                    title={c.label}
                    className={`h-5 w-5 rounded-full border-2 ${color === c.key ? "border-white" : "border-transparent"}`}
                    style={{ background: c.css }}
                  />
                ))}
            </div>
          </div>

          {cameraOpen && (
            <div className="solid-data-surface fixed inset-3 z-50 flex max-h-[calc(100dvh-1.5rem)] flex-col overflow-hidden rounded-3xl border border-[var(--mint-teal)]/30 p-3 shadow-2xl sm:inset-8">
              <div className="flex items-center justify-between gap-2"><div><p className="font-semibold">AI 鏡頭取景</p><p className="text-xs text-muted">把題目、單字或筆記放入框內，拍攝後可先檢查再分析。</p></div><Button size="sm" variant="ghost" onClick={() => setCameraOpen(false)}>關閉</Button></div>
              <div className="relative my-3 min-h-0 flex-1 overflow-hidden rounded-2xl bg-black"><video ref={videoRef} autoPlay playsInline muted className="h-full w-full object-contain" /><div className="pointer-events-none absolute inset-[8%] rounded-2xl border-2 border-dashed border-[var(--mint-teal)]/90 shadow-[0_2px_0_var(--mint-line)]" /><p className="absolute left-1/2 top-[9%] -translate-x-1/2 rounded-full bg-black/60 px-3 py-1 text-xs text-white">請將內容放在框內</p></div>
              <div className="flex flex-wrap justify-center gap-2"><Button size="sm" variant="ghost" onClick={() => setCameraFacing((value) => value === "environment" ? "user" : "environment")}>切換鏡頭</Button><Button size="sm" variant="ghost" onClick={toggleTorch}>{torchOn ? "關閉閃光燈" : "開啟閃光燈"}</Button><Button onClick={captureCamera}>拍照並加入分析</Button></div>
            </div>
          )}
          {detail.loading && <Skeleton lines={4} />}
          {detail.error && <ErrorState message={detail.error} onRetry={detail.reload} />}

          <div className="max-h-[70vh] flex snap-x gap-3 overflow-x-auto overflow-y-auto overscroll-contain scroll-thin pr-1 touch-pan-x sm:grid sm:grid-cols-2 sm:overflow-x-visible sm:touch-pan-y">
            {detail.data?.pages.map((p, idx) => (
              <div key={p.id} className="glass-soft solid-data-surface min-w-[86vw] snap-start p-2 sm:min-w-0">
                <div className="mb-1.5 flex items-center justify-between text-[11px] text-muted">
                  <span>
                    #{idx + 1}・{p.status}
                  </span>
                  <div className="flex gap-1">
                    <button
                      onClick={async () => {
                        await apiPatch(`/ocr/pages/${p.id}`, { orderIndex: Math.max(0, p.orderIndex - 1) });
                        await detail.reload();
                      }}
                      className="rounded px-1.5 hover:bg-[var(--mint-surface-2)]"
                      title="上移"
                    >
                      ↑
                    </button>
                    <button
                      onClick={async () => {
                        await apiPatch(`/ocr/pages/${p.id}`, { orderIndex: p.orderIndex + 1 });
                        await detail.reload();
                      }}
                      className="rounded px-1.5 hover:bg-[var(--mint-surface-2)]"
                      title="下移"
                    >
                      ↓
                    </button>
                    <button
                      onClick={async () => {
                        await apiPatch(`/ocr/pages/${p.id}`, { rotation: (p.rotation + 90) % 360 });
                        await detail.reload();
                      }}
                      className="rounded px-1.5 hover:bg-[var(--mint-surface-2)]"
                      title="旋轉"
                    >
                      ⟳
                    </button>
                    <button
                      onClick={async () => {
                        await apiPatch(`/ocr/pages/${p.id}`, { highlights: [], crop: null });
                        await detail.reload();
                      }}
                      className="rounded px-1.5 hover:bg-[var(--mint-surface-2)]"
                      title="清除標記"
                    >
                      ⌫
                    </button>
                    <button
                      onClick={async () => {
                        await apiDelete(`/ocr/pages/${p.id}`);
                        await detail.reload();
                      }}
                      className="rounded px-1.5 text-[var(--mint-red)] hover:bg-[var(--mint-surface-2)]"
                      title="刪除"
                    >
                      ✕
                    </button>
                  </div>
                </div>
                <div
                  className="relative touch-none overflow-hidden rounded-lg bg-black/40"
                  // 螢光筆改由分析前的用途與顏色設定控制，不在線上圖片上繪製。
                >
                  {p.imageUrl && (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={p.imageUrl} alt={`OCR 頁面 ${idx + 1}`} className="w-full select-none" style={{ transform: `rotate(${p.rotation}deg)` }} draggable={false} />
                  )}
                  {p.highlights.map((h, i) => (
                    <span
                      key={i}
                      className="pointer-events-none absolute rounded"
                      style={{
                        left: `${h.x * 100}%`,
                        top: `${h.y * 100}%`,
                        width: `${h.w * 100}%`,
                        height: `${h.h * 100}%`,
                        background: `${HIGHLIGHT_COLORS.find((c) => c.key === h.color)?.css ?? "#facc15"}55`,
                        border: `1.5px solid ${HIGHLIGHT_COLORS.find((c) => c.key === h.color)?.css ?? "#facc15"}`,
                      }}
                    />
                  ))}
                  {p.crop && (
                    <span
                      className="pointer-events-none absolute border-2 border-dashed border-white/80"
                      style={{ left: `${p.crop.x * 100}%`, top: `${p.crop.y * 100}%`, width: `${p.crop.w * 100}%`, height: `${p.crop.h * 100}%` }}
                    />
                  )}
                </div>
                <Textarea
                  value={p.text}
                  onChange={(e) => detail.setData((prev) => (prev ? { ...prev, pages: prev.pages.map((x) => (x.id === p.id ? { ...x, text: e.target.value } : x)) } : prev))}
                  onBlur={async (e) => {
                    await apiPatch(`/ocr/pages/${p.id}`, { text: e.target.value });
                    toast.push("success", "文字已儲存");
                  }}
                  className="mt-2 !min-h-[90px] text-xs"
                  placeholder="OCR 文字會出現在這裡，可直接修改"
                />
              </div>
            ))}
          </div>

          {detail.data?.pages.length ? (
            <div className="flex flex-wrap gap-1.5">
              {[
                ["notes", "整理筆記"],
                ["keypoints", "找重點"],
                ["questions", "出題"],
                ["solve", "解題"],
                ["flashcards", "記憶卡"],
                ["translate", "翻譯"],
                ["wrong", "易錯提醒"],
                ["plan", "複習計畫"],
              ].filter(([action]) => action !== "translate" || detail.data?.document.subject !== "數學").map(([action, label]) => (
                <Button key={action} size="sm" variant="ghost" loading={busy} onClick={() => transform(action)}>
                  {label}{typeof aiContextCost === "number" ? `（扣 ${aiContextCost} Nova）` : ""}
                </Button>
              ))}
            </div>
          ) : null}

          {result && <TransformResultView action={result.action} result={result.result} />}
          {activeId && detail.data?.pages.length ? (
            <div className="solid-data-surface space-y-3 rounded-2xl border border-[var(--mint-teal)]/20 p-3">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <p className="text-sm font-semibold">AI 鏡頭智慧分析</p>
                  <p className="text-[11px] text-muted">影像 → 品質 → OCR → 版面理解 → 教學分析；原圖會保留。可切換智慧讀取、單字／片語、句子／句型或題目模式。</p>
                </div>
                <Button size="sm" loading={busy} onClick={() => vision("preflight")}>先檢查圖片</Button>
              </div>
              {visionPreflight && (
                <div className="space-y-2 text-xs">
                  <p className="font-medium">圖片品質與偵測結果</p>
                  {Array.isArray(visionPreflight.pages) && (visionPreflight.pages as Array<Record<string, unknown>>).map((p, i) => (
                    <div key={String(p.pageId ?? i)} className="rounded-xl bg-[var(--mint-surface-2)] p-2">
                      <div className="flex flex-wrap items-center justify-between gap-2"><span>第 {i + 1} 頁</span><Badge tone={p.canAnalyze === false ? "rose" : "green"}>{p.canAnalyze === false ? "建議重新拍攝" : "可分析"}</Badge></div>
                      {Array.isArray(p.issues) && <p className="mt-1 text-muted">{(p.issues as unknown[]).map(String).join("；") || "未發現明顯問題"}</p>}
                      {p.canAnalyze === false && <Button size="sm" variant="ghost" onClick={() => setCameraOpen(true)}>重新拍攝</Button>}
                      {Array.isArray(p.items) && <div className="mt-2 space-y-1">{(p.items as Array<Record<string, unknown>>).map((item) => {
                        const id = String(item.id ?? "");
                        const checked = selectedVisionItems.includes(id);
                        return <label key={id} className="flex cursor-pointer items-center gap-2 rounded-lg px-2 py-1 hover:bg-[var(--mint-surface-2)]"><input type="checkbox" checked={checked} onChange={() => setSelectedVisionItems((old) => checked ? old.filter((x) => x !== id) : [...old, id])} /><span>{String(item.label ?? item.kind ?? "內容")}</span><span className="ml-auto text-muted">信心 {Math.round(Number(item.confidence ?? 0) * 100)}%</span></label>;
                      })}</div>}
                    </div>
                  ))}
                  <div className="flex flex-wrap gap-1.5"><Button size="sm" variant="ghost" onClick={() => setSelectedVisionItems([])}>全部分析</Button><Button size="sm" loading={busy} onClick={() => vision("analyze", true)}>{selectedVisionItems.length ? `分析選取 ${selectedVisionItems.length} 項` : analysisMode === "vocabulary" ? "找單字與片語" : analysisMode === "sentences" ? "找句子與句型" : "開始智慧分析"}</Button><Button size="sm" variant="outline" loading={busy} onClick={() => vision("analyze", true, true)}>分析全部圖片</Button></div>
                </div>
              )}
              {visionAnalysis && <VisionAnalysisResult data={visionAnalysis} onAction={saveLearning} onBatchVocabulary={saveVocabularyBatch} onBatchLearning={saveLearningBatch} onCreateQuiz={createCameraQuiz} />}
            </div>
          ) : null}
        </div>
      )}
    </Card>
  );
}

function TransformResultView({ action, result }: { action: string; result: Record<string, unknown> }) {
  const body = typeof result.body === "string" ? result.body : "";
  const cards = Array.isArray(result.cards) ? result.cards as Array<Record<string, unknown>> : [];
  const vocabulary = Array.isArray(result.vocabulary) ? result.vocabulary as Array<Record<string, unknown>> : [];
  const questions = Array.isArray(result.questions) ? result.questions as Array<Record<string, unknown>> : [];
  const tasks = Array.isArray(result.tasks) ? result.tasks as unknown[] : [];
  const title = action === "flashcards" ? "記憶卡" : action === "questions" ? "練習題" : action === "notes" ? "整理筆記" : action === "keypoints" ? "重點整理" : action === "plan" ? "複習計畫" : "AI 學習結果";
  return <div className="glass-soft max-h-[55vh] overflow-y-auto scroll-thin p-3 text-xs"><div className="mb-3 flex items-center justify-between"><p className="font-semibold">{title}</p><Badge tone="cyan">已整理成學習內容</Badge></div>{cards.length > 0 && <><p className="mb-2 text-muted">共分析 {cards.length} 張記憶卡</p><div className="grid gap-2 sm:grid-cols-2">{cards.map((card, index) => <article key={index} className="rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/5 p-3"><p className="font-semibold">{String(card.front ?? `卡片 ${index + 1}`)}</p><p className="mt-2 text-muted">{String(card.back ?? "")}</p></article>)}</div></>}{vocabulary.length > 0 && <><p className="mb-2 text-muted">共分析 {vocabulary.length} 個單字／片語</p><div className="grid gap-2 sm:grid-cols-2">{vocabulary.map((item, index) => <article key={index} className="rounded-xl bg-[var(--mint-surface-2)] p-2"><p className="font-semibold">{String(item.word ?? item.phrase ?? "")}</p><p className="mt-1 text-[var(--mint-teal-dark)]">{String(item.meaning ?? "")}</p><p className="mt-1 text-muted">{String(item.example ?? "")}</p></article>)}</div></>}{questions.length > 0 && <><p className="mb-2 text-muted">共分析 {questions.length} 題</p>{questions.map((question, index) => <article key={index} className="mb-2 rounded-xl bg-[var(--mint-surface-2)] p-3"><p className="font-semibold">{index + 1}. {String(question.stem ?? question.question ?? "")}</p><p className="mt-1 text-muted">答案：{String(question.answer ?? "待作答")}</p></article>)}</>}{tasks.length > 0 && <><p className="mb-2 text-muted">共整理 {tasks.length} 個複習步驟</p><ol className="list-decimal space-y-1 pl-5">{tasks.map((task, index) => <li key={index}>{String(task)}</li>)}</ol></>}{body && <div className="whitespace-pre-wrap leading-relaxed">{body}</div>}{!body && !cards.length && !vocabulary.length && !questions.length && !tasks.length && <p className="text-muted">這次沒有找到適合整理的內容，請改選其他功能或重新選擇頁面。</p>}</div>;
}

function VisionAnalysisResult({ data, onAction, onBatchVocabulary, onBatchLearning, onCreateQuiz }: { data: Record<string, unknown>; onAction: (action: "vocabulary" | "note" | "question", item: Record<string, unknown>) => void; onBatchVocabulary: (items: Array<Record<string, unknown>>) => void; onBatchLearning: (action: "vocabulary" | "note" | "sentence" | "question", items: Array<Record<string, unknown>>) => void; onCreateQuiz: () => void }) {
  const items = Array.isArray(data.items) ? (data.items as Array<Record<string, unknown>>) : [];
  const uncertainties = Array.isArray(data.uncertainties) ? (data.uncertainties as Array<Record<string, unknown>>) : [];
  const vocabularyItems = items.flatMap((item) => {
    const language = item.language && typeof item.language === "object" ? item.language as Record<string, unknown> : {};
    const nested = Array.isArray(language.vocabulary) ? (language.vocabulary as Array<Record<string, unknown>>).map((v) => ({ ...v, sourcePageIds: item.sourcePageIds, subject: item.subject })) : [];
    return item.kind === "vocabulary" ? [item, ...nested] : nested;
  });
  const sentenceItems = items.filter((item) => item.kind === "sentence").map((item) => ({ en: item.rawText, zh: (item.language as Record<string, unknown> | undefined)?.translationNatural ?? "", sourcePageIds: item.sourcePageIds }));
  const noteItems = items.filter((item) => item.kind === "note" || item.kind === "article");
  const questionItems = items.filter((item) => item.kind === "question");
  const counts = { vocabulary: vocabularyItems.length, sentence: sentenceItems.length, note: noteItems.length, question: questionItems.length, article: items.filter((item) => item.kind === "article").length };
  return (
      <div className="max-h-[55vh] space-y-2 overflow-y-auto scroll-thin text-xs"><div className="rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/10 p-3"><p className="font-semibold">本次分析結果</p><div className="mt-2 grid grid-cols-2 gap-2 sm:grid-cols-5"><span>單字／片語：<b>{counts.vocabulary}</b></span><span>句子：<b>{counts.sentence}</b></span><span>重點／筆記：<b>{counts.note}</b></span><span>題目：<b>{counts.question}</b></span><span>文章：<b>{counts.article}</b></span></div><div className="mt-3 flex flex-wrap gap-1.5"><Button size="sm" variant="ghost" disabled={!counts.vocabulary} onClick={() => onBatchLearning("vocabulary", vocabularyItems)}>加入全部單字</Button><Button size="sm" variant="ghost" disabled={!counts.sentence} onClick={() => onBatchLearning("sentence", sentenceItems)}>加入全部句子</Button><Button size="sm" variant="ghost" disabled={!counts.note} onClick={() => onBatchLearning("note", noteItems)}>加入全部重點／筆記</Button><Button size="sm" variant="ghost" disabled={!counts.question} onClick={() => onBatchLearning("question", questionItems)}>加入全部題目</Button><Button size="sm" variant="ghost" onClick={onCreateQuiz}>建立題目練習</Button>{items.some((item) => item.kind === "article") && <Button size="sm" variant="ghost" onClick={() => onBatchVocabulary(items.filter((item) => item.kind === "article").flatMap((item) => { const article = item.article && typeof item.article === "object" ? item.article as Record<string, unknown> : {}; return Array.isArray(article.importantVocabulary) ? (article.importantVocabulary as unknown[]).map((word) => ({ word: String(word), sourcePageIds: item.sourcePageIds, subject: item.subject })) : []; }))}>重要單字加入單字本</Button>}</div><p className="mt-2 text-muted">完整 OCR 文字可使用上方「加入我的教材」，分析後再選擇要保存的類型。</p></div>
      <div className="rounded-xl bg-[var(--mint-teal)]/10 p-2"><p className="font-medium">分析摘要</p><p className="mt-1 whitespace-pre-wrap text-muted">{String(data.documentSummary ?? "未提供摘要")}</p><p className="mt-1 text-muted">內容類型：{Array.isArray(data.contentTypes) ? (data.contentTypes as unknown[]).map(String).join("、") || "未判斷" : "未判斷"}</p></div>
      {uncertainties.length > 0 && <div className="rounded-xl bg-[var(--mint-amber)]/10 p-2"><p className="font-medium text-[var(--mint-amber)]">需要確認的內容</p>{uncertainties.map((u, i) => <p key={i} className="mt-1 text-muted">{String(u.location ?? "未知位置")}：{String(u.text ?? "")} {Array.isArray(u.alternatives) ? `（可能是：${(u.alternatives as unknown[]).map(String).join("／")}）` : ""}</p>)}</div>}
      {!items.length && <p className="rounded-xl bg-[var(--mint-surface-2)] p-3 text-muted">沒有取得可確認的內容，請檢查圖片或重新拍攝。</p>}
      {items.map((item, index) => {
        const answer = (item.answer ?? {}) as Record<string, unknown>;
        const elements = (item.elements ?? {}) as Record<string, unknown>;
        const language = (item.language ?? {}) as Record<string, unknown>;
        const article = (item.article ?? {}) as Record<string, unknown>;
        const handwriting = (item.handwriting ?? {}) as Record<string, unknown>;
        const certainty = String(answer.certainty ?? "");
        return <details key={String(item.id ?? index)} className="group rounded-xl bg-[var(--mint-surface-2)] p-2" open={index === 0}>
          <summary className="flex cursor-pointer list-none items-center gap-2 font-medium"><span>{String(item.label ?? `內容 ${index + 1}`)}</span><Badge tone={certainty === "uncertain" || certainty === "not-found" ? "rose" : "cyan"}>{String(item.kind ?? item.type ?? "內容")}</Badge><span className="ml-auto text-muted">{Math.round(Number(item.confidence ?? 0) * 100)}%</span></summary>
          <div className="mt-2 space-y-2 border-t border-[var(--mint-line)] pt-2">
            <p className="whitespace-pre-wrap">{String(item.rawText ?? "")}</p>
            {String(item.subject ?? "") && <p className="text-muted">{String(item.subject)}・{String(item.type ?? "")}・難度：{String(item.difficulty ?? "不確定")}</p>}
            {Array.isArray((elements as { options?: unknown[] }).options) && <div><p className="font-medium">選項分析</p>{((elements.options ?? []) as Array<Record<string, unknown>>).map((o, i) => <p key={i} className="mt-1">{String(o.label ?? "")}：{String(o.isCorrect === true ? "正確" : o.isCorrect === false ? "未判定為正確" : "不確定")}。{String(o.analysis ?? "")}</p>)}</div>}
            {String(answer.value ?? "") && <div><p className="font-medium">答案／解題</p><p>答案：{String(answer.value)}</p><p>已知：{String(answer.given ?? "未提供")}</p><p>求：{String(answer.asked ?? "未提供")}</p><p>概念：{String(answer.concept ?? "未提供")}</p>{Array.isArray(answer.steps) && <ol className="list-decimal space-y-1 pl-5">{(answer.steps as unknown[]).map((s, i) => <li key={i}>{String(s)}</li>)}</ol>}<p>{String(answer.finalReason ?? "")}</p></div>}
            {String(language.translationNatural ?? "") && <div><p className="font-medium">英文語言分析</p><p>自然翻譯：{String(language.translationNatural)}</p><p>結構理解：{String(language.translationStructural ?? "")}</p>{Array.isArray(language.grammar) && <p>文法：{(language.grammar as Array<Record<string, unknown>>).map((g) => `${String(g.name)}（${String(g.explanation)}）`).join("；")}</p>}{Array.isArray(language.phrases) && <p>重要片語：{(language.phrases as Array<Record<string, unknown>>).map((p) => `${String(p.phrase)}：${String(p.meaning)}`).join("；")}</p>}{Array.isArray(language.vocabulary) && <div><p className="font-medium">單字分析（可逐一加入單字本）</p><div className="mt-1 grid gap-1.5 sm:grid-cols-2">{(language.vocabulary as Array<Record<string, unknown>>).map((v, i) => { const meanings = Array.isArray(v.meanings) ? (v.meanings as Array<Record<string, unknown>>).map((m) => `${String(m.meaning ?? "")}（${String(m.context ?? "語境") }）`).join("；") : String(v.meaning ?? ""); const confusables = Array.isArray(v.confusables) ? (v.confusables as Array<Record<string, unknown>>).map((c) => `${String(c.word)}：${String(c.difference)}`).join("；") : ""; const collocations = Array.isArray(v.collocations) ? (v.collocations as unknown[]).map(String).join("、") : ""; return <div key={`${String(v.word ?? "word")}-${i}`} className="rounded-lg bg-[var(--mint-surface-2)] p-2"><div className="flex items-start justify-between gap-2"><div><p className="font-semibold">{String(v.word ?? "")}</p><p className="text-muted">{String(v.partOfSpeech ?? "")}・{meanings}</p></div><Button size="sm" variant="ghost" onClick={() => onAction("vocabulary", { ...v, sourcePageIds: item.sourcePageIds, subject: item.subject })}>加入</Button></div><p className="mt-1 text-muted">音標：{String(v.phonetic ?? "未提供")}　英：{String(v.uk ?? "未提供")}　美：{String(v.us ?? "未提供")}</p>{collocations && <p className="text-muted">搭配：{collocations}</p>}{confusables && <p className="text-muted">容易搞混：{confusables}</p>}{Boolean(v.root && typeof v.root === "object" && (v.root as Record<string, unknown>).reliable === true) && <p className="text-muted">可靠字根：{String((v.root as Record<string, unknown>).text ?? "")}</p>}{String(v.learningAssociation ?? "") && <p className="text-muted">學習聯想：{String(v.learningAssociation)}</p>}</div>; })}</div></div>}</div>}
            {String(article.summary ?? "") && <div><p className="font-medium">文章分析</p><p>摘要：{String(article.summary)}</p>{Array.isArray(article.paragraphs) && (article.paragraphs as Array<Record<string, unknown>>).map((p, i) => <div key={i} className="mt-1 rounded-lg bg-[var(--mint-surface-2)] p-2"><p>第 {i + 1} 段：{String(p.mainIdea ?? "")}</p><p className="text-muted">重點：{Array.isArray(p.keyInformation) ? (p.keyInformation as unknown[]).map(String).join("；") : ""}</p></div>)}</div>}
            {String(handwriting.organizedNotes ?? "") && <div><p className="font-medium">手寫筆記整理（原稿不會被覆蓋）</p><p>OCR：{String(handwriting.ocrText ?? "")}</p><p>整理版：{String(handwriting.organizedNotes)}</p><p>摘要：{String(handwriting.summary ?? "")}</p></div>}
            <div className="flex flex-wrap gap-1.5 pt-1"><Button size="sm" variant="ghost" onClick={() => onAction(item.kind === "vocabulary" ? "vocabulary" : item.kind === "question" ? "question" : "note", item)}>{item.kind === "vocabulary" ? "加入單字本" : item.kind === "question" ? "加入題目資料" : "加入筆記"}</Button>{item.kind === "article" && <Button size="sm" variant="ghost" onClick={() => onAction("note", item)}>保存文章整理</Button>}</div>
          </div>
        </details>;
      })}
    </div>
  );
}

type Note = { id: string; title: string; subject: string; body: string; updatedAt: string; visibility: string; tags?: string[]; template?: string | null; backlinks?: string[] };

// 每個模板對應的預填結構；選模板就把結構放進內容，不只是存一個模板名稱。
const NOTE_TEMPLATES: Record<string, string> = {
  freeform: "",
  cornell: "【線索欄】關鍵字／問題\n- \n\n【筆記欄】重點內容\n- \n\n【摘要】用自己的話總結\n",
  "mistake-review": "【題目】\n\n【我的答案】\n\n【正確答案】\n\n【錯誤原因】\n\n【正確觀念】\n\n【下次提醒】\n",
  "concept-map": "【核心概念】\n\n【定義】\n\n【相關概念】\n- \n\n【例子】\n- \n\n【易混淆之處】\n- \n\n【自我檢測】\n- ",
};
// 套用模板：內容空白或還是舊模板骨架時直接換成新結構；已寫了內容則把結構接在後面，不覆蓋。
function applyNoteTemplate(body: string, template: string) {
  const skeleton = NOTE_TEMPLATES[template] ?? "";
  if (!skeleton) return body;
  const trimmed = body.trim();
  if (!trimmed || Object.values(NOTE_TEMPLATES).some((value) => value.trim() === trimmed)) return skeleton;
  if (trimmed.includes(skeleton.trim())) return body;
  return `${body.replace(/\s+$/, "")}\n\n${skeleton}`;
}

export function NotesPanel() {
  const toast = useToast();
  const { data, loading, error, reload } = useApi<{ notes: Note[] }>("/notes");
  const [editing, setEditing] = useState<Note | null>(null);
  const [creating, setCreating] = useState(false);
  const [form, setForm] = useState({ title: "", subject: "其他", body: "", tags: "", template: "freeform", backlinks: "" });

  return (
    <Card
      title="🗒️ 我的筆記"
      subtitle="AI 整理與 OCR 轉換的筆記都會自動存在這裡"
      action={
        <Button size="sm" onClick={() => { setCreating(true); setForm({ title: "", subject: "其他", body: "", tags: "", template: "freeform", backlinks: "" }); }}>
          ＋ 新增筆記
        </Button>
      }
    >
      {loading && <Skeleton lines={3} />}
      {error && <ErrorState message={error} onRetry={reload} />}
      {!loading && !data?.notes.length && <EmptyState icon="📝" title="還沒有筆記" hint="可手動建立，或讓 AI 從教材／OCR 產生。" />}
      <div className="grid gap-2 sm:grid-cols-2">
        {data?.notes.map((n) => (
          <button key={n.id} onClick={() => setEditing(n)} className="glass-soft focus-ring p-3 text-left hover:bg-[var(--mint-surface-2)]">
            <p className="truncate text-sm font-medium">{n.title}</p>
            <p className="text-[11px] text-muted">
              {n.subject}・{new Date(n.updatedAt).toLocaleDateString("zh-TW")}
            </p>
            <p className="mt-1 line-clamp-2 text-xs text-muted">{n.body.slice(0, 120)}</p>
            <div className="mt-2 flex flex-wrap gap-1">{(n.tags ?? []).slice(0, 4).map((tag) => <Badge key={tag} tone="violet">#{tag}</Badge>)}{n.template && n.template !== "freeform" && <Badge tone="cyan">{n.template}</Badge>}{(n.backlinks ?? []).length > 0 && <Badge tone="muted">↗ {n.backlinks?.length} 個連結</Badge>}</div>
          </button>
        ))}
      </div>

      <Modal open={creating} onClose={() => setCreating(false)} title="新增筆記">
        <div className="space-y-3">
          <Field label="標題" required>
            <Input value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} />
          </Field>
          <Field label="科目">
            <Select value={form.subject} onChange={(e) => setForm({ ...form, subject: e.target.value })}>
              {SUBJECTS.map((s) => (
                <option key={s}>{s}</option>
              ))}
            </Select>
          </Field>
          <Field label="模板">
            <Select value={form.template} onChange={(e) => setForm({ ...form, template: e.target.value, body: applyNoteTemplate(form.body, e.target.value) })}>
              <option value="freeform">自由筆記</option>
              <option value="cornell">Cornell 重點筆記</option>
              <option value="mistake-review">錯題複習</option>
              <option value="concept-map">知識點整理</option>
            </Select>
          </Field>
          <Field label="標籤" hint="用逗號分隔，例如：文法,被動語態,待複習">
            <Input value={form.tags} onChange={(e) => setForm({ ...form, tags: e.target.value })} placeholder="文法,重點,待複習" />
          </Field>
          <Field label="內容">
            <Textarea value={form.body} onChange={(e) => setForm({ ...form, body: e.target.value })} className="!min-h-[160px]" />
          </Field>
          <Button
            full
            onClick={async () => {
              if (!form.title.trim()) return toast.push("error", "請輸入標題");
              await apiPost("/notes", { title: form.title, subject: form.subject, body: form.body, template: form.template, tags: form.tags.split(",").map((tag) => tag.trim()).filter(Boolean).slice(0, 20) });
              toast.push("success", "筆記已建立");
              setCreating(false);
              await reload();
            }}
          >
            建立
          </Button>
        </div>
      </Modal>

      <Modal open={Boolean(editing)} onClose={() => setEditing(null)} title={editing?.title ?? ""} wide>
        {editing && (
          <div className="space-y-3">
            <div className="grid gap-2 sm:grid-cols-2">
              <Field label="標題" required>
                <Input value={editing.title} onChange={(e) => setEditing({ ...editing, title: e.target.value })} />
              </Field>
              <Field label="科目">
                <Select value={editing.subject} onChange={(e) => setEditing({ ...editing, subject: e.target.value })}>
                  {SUBJECTS.includes(editing.subject) ? null : <option>{editing.subject}</option>}
                  {SUBJECTS.map((s) => (
                    <option key={s}>{s}</option>
                  ))}
                </Select>
              </Field>
              <Field label="模板">
                <Select value={editing.template ?? "freeform"} onChange={(e) => setEditing({ ...editing, template: e.target.value, body: applyNoteTemplate(editing.body, e.target.value) })}>
                  <option value="freeform">自由筆記</option><option value="cornell">Cornell 重點筆記</option><option value="mistake-review">錯題複習</option><option value="concept-map">知識點整理</option>
                </Select>
              </Field>
              <Field label="標籤">
                <Input value={(editing.tags ?? []).join(", ")} onChange={(e) => setEditing({ ...editing, tags: e.target.value.split(",").map((tag) => tag.trim()).filter(Boolean) })} />
              </Field>
            </div>
            <div className="rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] p-2 text-[11px] text-muted">{(editing.backlinks ?? []).length ? `已連結 ${(editing.backlinks ?? []).length} 個學習內容：${(editing.backlinks ?? []).join("、")}` : "尚未建立 backlink；儲存後可由知識圖譜 API 連結教材、單字、錯題或知識點。"}</div>
            <Textarea value={editing.body} onChange={(e) => setEditing({ ...editing, body: e.target.value })} className="!min-h-[300px] text-xs" />
            <div className="flex flex-wrap gap-2">
              <Button
                size="sm"
                onClick={async () => {
                  if (!editing.title.trim()) return toast.push("error", "請輸入標題");
                  const res = await apiPatch<{ note: Note }>(`/notes/${editing.id}`, { title: editing.title.trim(), subject: editing.subject, body: editing.body, tags: editing.tags ?? [], template: editing.template ?? "freeform", backlinks: editing.backlinks ?? [] });
                  if (res.note) setEditing({ ...editing, ...res.note });
                  // 伺服器若還沒接受 subject 就誠實告知，不假裝存好了。
                  if (res.note && res.note.subject !== editing.subject) toast.push("error", "已儲存其他欄位，但科目目前無法儲存（伺服器尚未支援修改科目）");
                  else toast.push("success", "已儲存");
                  await reload();
                }}
              >
                儲存
              </Button>
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  const res = await apiPost<{ url: string }>("/shares", { kind: "note", title: editing.title, payload: { body: editing.body.slice(0, 4000), subject: editing.subject } });
                  await navigator.clipboard.writeText(`${window.location.origin}${res.url}`);
                  toast.push("success", "分享連結已複製");
                }}
              >
                建立分享卡
              </Button>
              <Button
                size="sm"
                variant="danger"
                onClick={async () => {
                  await apiDelete(`/notes/${editing.id}`);
                  toast.push("success", "已刪除");
                  setEditing(null);
                  await reload();
                }}
              >
                刪除
              </Button>
            </div>
          </div>
        )}
      </Modal>
    </Card>
  );
}

export async function fetchMaterialsForSelect() {
  return apiGet<{ materials: Material[] }>("/materials");
}
