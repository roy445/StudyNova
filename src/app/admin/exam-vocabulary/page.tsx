"use client";
import { useEffect, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { FileImportProgress, type FileImportProgressState } from "@/components/file-import-progress";
import { apiDelete, apiPatch, apiPost, useApi } from "@/lib/api";
import { upload as blobUpload } from "@vercel/blob/client";

type SourceItem = { id: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; phrase: string; phraseMeaning: string; example: string; exampleZh: string; importantInfo?: string };
type SourceRow = { filename: string; jobId: string; itemCount: number; objectIds: string[]; status: string; progress: number; accepted: number; skipped: number; errorMessage: string; items: SourceItem[] };
type SetRow = { id: string; title: string; description: string; examLabel: string; enabled: boolean; published: boolean; itemCount: number; units: Array<{ id: string; title: string; sortOrder: number }>; sources: SourceRow[] };
type AdminData = { sets: SetRow[] };

export default function AdminExamVocabularyPage() {
  const toast = useToast();
  const data = useApi<AdminData>("/admin/exam-vocabulary");
  const filesRef = useRef<HTMLInputElement>(null);
  const [selected, setSelected] = useState("");
  const [newSet, setNewSet] = useState({ title: "", description: "", examLabel: "英文段考" });
  const [unitTitle, setUnitTitle] = useState("第一單元");
  const [busy, setBusy] = useState(false);
  const [pendingFiles, setPendingFiles] = useState<File[]>([]);
  const [selectedSources, setSelectedSources] = useState<string[]>([]);
  const [progress, setProgress] = useState<FileImportProgressState | null>(null);
  const [retryingJobId, setRetryingJobId] = useState("");
  const [detailSource, setDetailSource] = useState<SourceRow | null>(null);
  const [manualOpen, setManualOpen] = useState(false);
  const [manualBusy, setManualBusy] = useState(false);
  const [manualForm, setManualForm] = useState({ unitId: "", word: "", meaning: "", partOfSpeech: "", phonetic: "", phrase: "", phraseMeaning: "", example: "", exampleZh: "", importantInfo: "" });
  const current = data.data?.sets.find((item) => item.id === selected) ?? data.data?.sets[0];
  const hasActiveImport = Boolean(data.data?.sets.some((set) => set.sources.some((source) => source.status === "queued" || source.status === "processing")));
  const pollingRef = useRef(false);
  useEffect(() => {
    if (!hasActiveImport) return;
    // 有圖片排隊／分析中就自動更新狀態，不用手動刷新；每次載入後台也會
    // 對帳補排卡住的 job，所以刷新後分析會自己續跑。
    const timer = window.setInterval(() => {
      if (document.hidden || pollingRef.current) return;
      pollingRef.current = true;
      void data.reload().finally(() => { pollingRef.current = false; });
    }, 6000);
    return () => window.clearInterval(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [hasActiveImport]);
  const create = async () => { if (!newSet.title.trim()) return; try { const result = await apiPost<{ set: SetRow }>("/admin/exam-vocabulary", newSet); setNewSet({ title: "", description: "", examLabel: "英文段考" }); setSelected(result.set.id); await data.reload(); toast.push("success", "段考總單字範圍已建立"); } catch (error) { toast.push("error", error instanceof Error ? error.message : "建立失敗"); } };
  const upload = async () => {
    if (!current || !pendingFiles.length) return;
    const files = [...pendingFiles];
    const totalFiles = files.length;
    setBusy(true);
    setProgress({ current: 0, total: totalFiles, label: "正在上傳英文段考圖片", fileName: files[0]?.name, stage: "圖片上傳後會逐張確認登記，登記成功才算上傳完成…" });
    let completed = 0;
    const failedFiles: File[] = [];
    const queue = [...files];
    // 直傳到 Blob 不等於登記成功：onUploadCompleted 回呼是非同步的，
    // 還沒跑／跑失敗時 DB 就沒有 job，刷新圖片就消失、OCR 也不跑
    // （2026-12-22）。所以每張上傳完立刻打補登記端點，拿到 jobId
    // 才算完成；7008/7006 是 Blob 還沒被看到，退避重打幾次。
    const confirmRegistered = async (pathname: string, file: File) => {
      let lastError: unknown = null;
      for (let attempt = 0; attempt < 8; attempt++) {
        try {
          return await apiPost<{ jobId: string; status: string }>(`/admin/exam-vocabulary/${current.id}/import-jobs/complete`, { pathname, filename: file.name, unitTitle });
        } catch (error) {
          lastError = error;
          const code = error && typeof error === "object" && "code" in error ? String((error as { code?: unknown }).code) : "";
          if (code !== "SN-FILE-7008" && code !== "SN-FILE-7006") throw error;
          await new Promise((resolve) => window.setTimeout(resolve, 1000 * (attempt + 1)));
        }
      }
      throw lastError instanceof Error ? lastError : new Error("雲端檔案尚未完成登記，請稍候重試。");
    };
    const worker = async () => {
      while (true) {
        const file = queue.shift();
        if (!file) return;
        try {
          const blob = await blobUpload(`exam-vocabulary/${current.id}/${file.name}`, file, { access: "private", handleUploadUrl: "/api/blob/exam-vocabulary-upload", clientPayload: JSON.stringify({ setId: current.id, unitTitle, filename: file.name }), multipart: file.size > 5 * 1024 * 1024 });
          await confirmRegistered(blob.pathname, file);
          completed += 1;
          setProgress({ current: completed, total: totalFiles, label: "圖片已登記，OCR 排隊分析中", fileName: file.name, stage: "已保存到後台，刷新頁面不會消失；分析狀態會自動更新。" });
        } catch (error) {
          failedFiles.push(file);
          setProgress((value) => value ? { ...value, error: `${file.name}：${error instanceof Error ? error.message : "上傳失敗"}` } : value);
        }
      }
    };
    try {
      await Promise.all(Array.from({ length: Math.min(4, files.length) }, () => worker()));
      // 失敗的留在待上傳清單，不要假裝全部成功後清掉。
      setPendingFiles(failedFiles);
      setSelectedSources([]);
      if (!failedFiles.length && filesRef.current) filesRef.current.value = "";
      await data.reload();
      toast.push(failedFiles.length ? "error" : "success", `已登記 ${completed} 張圖片並排隊 OCR${failedFiles.length ? `；失敗 ${failedFiles.length} 張，已保留在待上傳清單可再按一次開始` : ""}`);
    } finally {
      setBusy(false);
      window.setTimeout(() => setProgress(null), 5000);
    }
  };
  const deleteSources = async () => { if (!current || !selectedSources.length || !window.confirm(`第一次確認：確定刪除選取的 ${selectedSources.length} 個來源檔及其已匯入單字？` ) || !window.confirm("第二次確認：這些來源檔與單字刪除後無法復原，確定繼續？")) return; setBusy(true); try { const result = await apiDelete<{ deleted: number }>(`/admin/exam-vocabulary/${current.id}/sources`, { sourceFiles: selectedSources }); toast.push("success", `已刪除 ${result.deleted} 個單字來源`); setSelectedSources([]); await data.reload(); } catch (error) { toast.push("error", error instanceof Error ? error.message : "刪除來源失敗"); } finally { setBusy(false); } };
  const deleteUnit = async (unit: SetRow["units"][number]) => { if (!current || !window.confirm(`第一次確認：確定刪除單元「${unit.title}」及其中所有單字與 OCR 來源？`) || !window.confirm(`第二次確認：單元「${unit.title}」刪除後無法復原，確定繼續？`)) return; setBusy(true); try { const result = await apiDelete<{ title: string }>(`/admin/exam-vocabulary/${current.id}/units/${unit.id}`); toast.push("success", `已刪除單元「${result.title}」`); await data.reload(); } catch (error) { toast.push("error", error instanceof Error ? error.message : "刪除單元失敗"); } finally { setBusy(false); } };
  const deleteSet = async () => { if (!current || !window.confirm(`第一次確認：確定刪除整個段考範圍「${current.title}」？` ) || !window.confirm(`第二次確認：這會刪除所有單元、單字、圖片與 OCR 結果，且無法復原。確定刪除「${current.title}」？`)) return; setBusy(true); try { const result = await apiDelete<{ title: string }>(`/admin/exam-vocabulary/${current.id}`); toast.push("success", `已刪除段考範圍「${result.title}」`); setSelected(""); await data.reload(); } catch (error) { toast.push("error", error instanceof Error ? error.message : "刪除段考範圍失敗"); } finally { setBusy(false); } };
  const toggle = async (field: "published" | "enabled", value: boolean) => { if (!current) return; try { await apiPatch(`/admin/exam-vocabulary/${current.id}`, { [field]: value }); await data.reload(); toast.push("success", value ? "設定已開啟" : "設定已關閉"); } catch (error) { toast.push("error", error instanceof Error ? error.message : "儲存失敗"); } };
  const retry = async (source: SourceRow) => { if (!current || !source.jobId || source.status === "completed" || source.status === "processing") return; setRetryingJobId(source.jobId); try { const result = await apiPost<{ filename: string; status: string; drained: number }>(`/admin/exam-vocabulary/${current.id}/import-jobs/${source.jobId}/retry`, {}); await data.reload(); toast.push("success", result.drained ? `${source.filename} 已重新執行 OCR` : `${source.filename} 已重新排隊`); } catch (error) { toast.push("error", error instanceof Error ? error.message : "OCR 重試失敗"); } finally { setRetryingJobId(""); } };
  const saveManual = async () => { if (!current || !manualForm.word.trim()) return; setManualBusy(true); try { await apiPost(`/admin/exam-vocabulary/${current.id}/items`, { ...manualForm, unitId: manualForm.unitId || undefined }); setManualForm({ unitId: "", word: "", meaning: "", partOfSpeech: "", phonetic: "", phrase: "", phraseMeaning: "", example: "", exampleZh: "", importantInfo: "" }); setManualOpen(false); await data.reload(); toast.push("success", "單字／片語已手動加入"); } catch (error) { toast.push("error", error instanceof Error ? error.message : "手動新增失敗"); } finally { setManualBusy(false); } };
  if (data.loading) return <Skeleton lines={8} />;
  if (data.error) return <ErrorState message={data.error} onRetry={data.reload} />;
  return <div className="mx-auto min-w-0 max-w-6xl space-y-5 overflow-hidden">
    <Card title="英文段考總單字管理" subtitle="一次選擇多張單字／片語圖片，AI 會逐檔擷取後寫入單元；學生端可總覽所有單元、練習並下載正式 PDF。"><div className="grid min-w-0 gap-3 sm:grid-cols-3"><Field label="新增段考總範圍"><Input value={newSet.title} onChange={(e) => setNewSet({ ...newSet, title: e.target.value })} placeholder="例如：高一第一次段考" /></Field><Field label="顯示標籤"><Input value={newSet.examLabel} onChange={(e) => setNewSet({ ...newSet, examLabel: e.target.value })} /></Field><div className="flex items-end"><Button full onClick={() => void create()}>建立範圍</Button></div><div className="sm:col-span-3"><Field label="說明"><Textarea value={newSet.description} onChange={(e) => setNewSet({ ...newSet, description: e.target.value })} placeholder="例如：Unit 1–4，第一次段考全範圍" /></Field></div></div></Card>
    {!data.data?.sets.length && <EmptyState title="尚無段考單字範圍" hint="先建立一個段考總範圍，再分單元上傳圖片。" />}
    {!!data.data?.sets.length && <>
      <Card title="段考範圍與開放狀態"><div className="mb-3 flex justify-end"><Button size="sm" variant="ghost" onClick={() => void data.reload()} disabled={data.loading}>手動更新狀態</Button></div><div className="grid gap-2 sm:grid-cols-2">{data.data.sets.map((item) => <button key={item.id} onClick={() => setSelected(item.id)} className={`min-w-0 rounded-xl border p-3 text-left ${current?.id === item.id ? "border-teal-300/60 bg-teal-300/10" : "border-[var(--line)]"}`}><div className="flex min-w-0 items-center justify-between gap-2"><span className="truncate font-semibold">{item.title}</span><Badge tone={item.published && item.enabled ? "green" : "muted"}>{item.published && item.enabled ? "學生端已開放" : "草稿／關閉"}</Badge></div><p className="mt-1 text-xs text-muted">{item.units.length} 單元・{item.itemCount} 字</p></button>)}</div></Card>
      {current && <Card title={`管理：${current.title}`} subtitle="先選取圖片確認清單，再開始 OCR；已匯入的來源檔也可以多選刪除。">
        <div className="mb-4 flex justify-end"><Button size="sm" variant="outline" disabled={busy} onClick={() => void deleteSet()}>刪除整個段考範圍</Button></div>
        <div className="flex flex-wrap items-center gap-4 text-sm"><label className="flex items-center gap-2"><input type="checkbox" checked={current.enabled} onChange={(e) => void toggle("enabled", e.target.checked)} className="accent-teal-400" />功能啟用</label><label className="flex items-center gap-2"><input type="checkbox" checked={current.published} onChange={(e) => void toggle("published", e.target.checked)} className="accent-teal-400" />發布到學生端導覽列與首頁</label><span className="text-muted">目前共 {current.itemCount} 字・{current.sources.length} 個來源檔</span></div>
        <div className="mt-5 grid min-w-0 gap-3 sm:grid-cols-[minmax(0,1fr)_auto] sm:items-end"><Field label="本批圖片歸屬單元"><Input value={unitTitle} onChange={(e) => setUnitTitle(e.target.value)} placeholder="例如：Unit 1" /></Field><div className="flex flex-wrap gap-2"><Button variant="outline" onClick={() => filesRef.current?.click()} disabled={busy}>選擇多張圖片</Button><Button variant="ghost" onClick={() => { setManualForm((form) => ({ ...form, unitId: current.units[0]?.id ?? "" })); setManualOpen(true); }} disabled={busy}>手動新增單字／片語</Button><Button onClick={() => void upload()} disabled={busy || !pendingFiles.length}>{busy ? "OCR 分析中…" : `開始擷取並匯入${pendingFiles.length ? `（${pendingFiles.length} 張）` : ""}`}</Button></div></div>
        <input ref={filesRef} type="file" accept="image/*,.pdf" multiple hidden onChange={(event) => { setPendingFiles(Array.from(event.target.files ?? [])); }} />
        <FileImportProgress progress={progress} />
        {pendingFiles.length > 0 && <div className="mt-4 rounded-2xl border border-teal-300/25 bg-teal-300/[.05] p-3"><div className="flex items-center justify-between gap-2"><p className="text-sm font-semibold text-[#0b6fa4]">待上傳檔案（{pendingFiles.length} 張）</p><Button size="sm" variant="ghost" onClick={() => { setPendingFiles([]); if (filesRef.current) filesRef.current.value = ""; }}>清除選取</Button></div><div className="mt-2 grid gap-2 sm:grid-cols-2">{pendingFiles.map((file, index) => <div key={`${file.name}-${file.lastModified}-${index}`} className="flex items-center gap-2 rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] px-2 py-2 text-xs animate-in fade-in slide-in-from-bottom-1"><span className="flex h-6 w-6 shrink-0 items-center justify-center rounded bg-teal-300/15 text-[#0b6fa4]">{index + 1}</span><span className="min-w-0 flex-1 truncate">{file.name}</span><span className="text-muted">{Math.ceil(file.size / 1024)} KB</span></div>)}</div></div>}
        <p className="mt-2 text-xs text-muted">建議一次 10–30 張清楚圖片。按「開始擷取並匯入」後每張會逐張確認登記，登記成功的圖片已保存到後台，刷新不會消失、分析會自動續跑並更新狀態；還沒按開始的待上傳檔案只在這個頁面，刷新會消失。</p>
        {current.sources.length > 0 && <div className="mt-5 rounded-2xl border border-violet-300/25 bg-violet-300/[.05] p-3"><div className="flex flex-wrap items-center justify-between gap-2"><div><p className="text-sm font-semibold text-[#6d28d9]">已上傳來源檔（{current.sources.length} 個）</p><p className="text-xs text-muted">可多選後刪除該來源檔匯入的全部單字。</p></div><div className="flex flex-wrap gap-2"><Button size="sm" variant="ghost" onClick={() => setSelectedSources(selectedSources.length === current.sources.length ? [] : current.sources.map((source) => source.filename))}>{selectedSources.length === current.sources.length ? "取消全選" : "全選"}</Button><Button size="sm" variant="outline" disabled={!selectedSources.length || busy} onClick={() => void deleteSources()}>刪除選取（{selectedSources.length}）</Button></div></div><div className="mt-3 rounded-2xl border border-[#e2e8f0] bg-[#f1f5f9] p-3"><div className="mb-2 flex items-center justify-between"><p className="text-xs text-muted">所有圖片集中在這個欄位；點擊檔案即可查看完整 OCR 與單字分析。</p><Badge tone="violet">{current.sources.length} 張圖片</Badge></div><div className="space-y-2">{current.sources.map((source) => <div key={source.filename} className={`flex flex-wrap items-center gap-2 rounded-xl border px-3 py-2 text-xs transition ${selectedSources.includes(source.filename) ? "border-rose-300/60 bg-rose-300/10" : "border-[#e2e8f0] bg-white hover:border-violet-300/40"}`}><input aria-label={`選取 ${source.filename}`} type="checkbox" checked={selectedSources.includes(source.filename)} onChange={(event) => setSelectedSources((items) => event.target.checked ? [...items, source.filename] : items.filter((item) => item !== source.filename))} className="accent-rose-400" /><button type="button" onClick={() => setDetailSource(source)} className="flex min-w-0 flex-1 items-center gap-2 text-left hover:text-[#0b6fa4]"><span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-violet-300/10 text-[#6d28d9]">▧</span><span className="min-w-0 flex-1 truncate font-medium">{source.filename}</span><span className="text-muted">{source.itemCount} 字 · 查看分析 →</span></button>{source.status !== "completed" && <span className={source.status === "failed" ? "text-[#C92A2E]" : "text-[#0b6fa4]"}>{source.status === "processing" ? `OCR ${source.progress}%` : source.status === "queued" ? "排隊中" : "失敗"}</span>}{(source.status === "failed" || source.status === "queued") && <Button size="sm" variant="outline" onClick={() => void retry(source)} disabled={busy || retryingJobId === source.jobId}>{retryingJobId === source.jobId ? "處理中…" : source.status === "failed" ? "重試" : "立即分析"}</Button>}{source.errorMessage && <span className="basis-full break-words text-[11px] leading-5 text-[#C92A2E]">原因：{source.errorMessage}</span>}</div>)}</div></div></div>}
        <div className="mt-4 grid gap-2 sm:grid-cols-2">{Array.from(new Map(current.units.map((unit) => [unit.title, unit])).values()).map((unit) => <div key={unit.id} className="flex items-center justify-between gap-3 rounded-xl border border-[var(--line)] bg-[#F4FAF9] p-3 text-sm transition hover:-translate-y-0.5 hover:border-teal-300/40"><div className="min-w-0"><span className="font-semibold">{unit.title}</span><span className="ml-2 text-xs text-muted">可在學生端切換單元</span></div><Button size="sm" variant="ghost" disabled={busy} onClick={() => void deleteUnit(unit)}>刪除</Button></div>)}</div><div className="mt-5 rounded-2xl border border-amber-300/25 bg-amber-300/5 p-4 text-xs leading-6 text-[#92400e]"><strong>PDF 產出：</strong>學生端會看到「下載 PDF 總覽」，檔案由伺服器正式生成，含 StudyNova Logo、頁首、段考範圍與浮水印，不是瀏覽器列印畫面。</div>
      </Card>}
    </>}
  {detailSource && <Modal open={Boolean(detailSource)} onClose={() => setDetailSource(null)} title={`圖片分析：${detailSource.filename}`} wide><div className="space-y-4"><div className="grid gap-3 sm:grid-cols-[180px_1fr]"><div className="overflow-hidden rounded-xl border border-[#e2e8f0] bg-[#f1f5f9]">{detailSource.objectIds[0] ? <img src={`/api/files/${detailSource.objectIds[0]}`} alt={detailSource.filename} className="h-40 w-full object-contain" /> : <div className="flex h-40 items-center justify-center text-xs text-muted">沒有可預覽的原圖</div>}</div><div><p className="text-sm font-semibold">{detailSource.filename}</p><p className="mt-1 text-xs text-muted">已辨識 {detailSource.items.length} 個單字／片語。以下是目前寫入學習內容的完整結果。</p>{detailSource.errorMessage && <p className="mt-3 rounded-xl bg-rose-300/10 p-3 text-xs text-[#C92A2E]">{detailSource.errorMessage}</p>}</div></div><div className="max-h-[50vh] space-y-2 overflow-y-auto pr-1">{detailSource.items.map((item) => <article key={item.id} className="rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] p-3"><div className="flex flex-wrap items-baseline gap-2"><h3 className="font-bold text-[#0b6fa4]">{item.word}</h3>{item.phonetic && <span className="text-xs text-muted">{item.phonetic}</span>}{item.partOfSpeech && <span className="text-xs text-[#6d28d9]">{item.partOfSpeech}</span>}</div>{item.meaning && <p className="mt-1 text-sm">中文：{item.meaning}</p>}{item.phrase && <p className="mt-1 text-xs text-[#0b6fa4]">片語：{item.phrase}{item.phraseMeaning && `｜${item.phraseMeaning}`}</p>}{item.example && <p className="mt-2 text-xs leading-5 text-muted">例句：{item.example}{item.exampleZh && <span className="block">{item.exampleZh}</span>}</p>}{item.importantInfo && <p className="mt-2 rounded-lg bg-amber-300/10 p-2 text-xs text-[#92400e]">重要資訊：{item.importantInfo}</p>}</article>)}{!detailSource.items.length && <p className="rounded-xl bg-[#f1f5f9] p-4 text-sm text-muted">目前尚未產生可顯示的分析結果，請等待 OCR 完成或重新整理狀態。</p>}</div></div></Modal>} {manualOpen && <Modal open={manualOpen} onClose={() => setManualOpen(false)} title="手動新增單字／片語" wide><div className="space-y-4"><p className="rounded-xl border border-teal-300/20 bg-teal-300/[.06] p-3 text-xs leading-5 text-[#0b6fa4]">填寫後會直接加入指定單元；中文翻譯與重要資訊會同步保留，學生端可以看到完整學習內容。</p><div className="grid gap-3 sm:grid-cols-2"><Field label="加入單元"><Select value={manualForm.unitId} onChange={(e) => setManualForm({ ...manualForm, unitId: e.target.value })}><option value="">請選擇單元</option>{current?.units.map((unit) => <option key={unit.id} value={unit.id}>{unit.title}</option>)}</Select></Field><Field label="單字／片語" required><Input value={manualForm.word} onChange={(e) => setManualForm({ ...manualForm, word: e.target.value })} placeholder="例如：take part in" /></Field><Field label="中文翻譯"><Input value={manualForm.meaning} onChange={(e) => setManualForm({ ...manualForm, meaning: e.target.value })} placeholder="例如：參加、參與" /></Field><Field label="詞性"><Input value={manualForm.partOfSpeech} onChange={(e) => setManualForm({ ...manualForm, partOfSpeech: e.target.value })} placeholder="例如：片語／動詞" /></Field><Field label="音標"><Input value={manualForm.phonetic} onChange={(e) => setManualForm({ ...manualForm, phonetic: e.target.value })} placeholder="例如：/teɪk pɑːrt ɪn/" /></Field><Field label="相關片語"><Input value={manualForm.phrase} onChange={(e) => setManualForm({ ...manualForm, phrase: e.target.value })} placeholder="可留白" /></Field><Field label="片語中文"><Input value={manualForm.phraseMeaning} onChange={(e) => setManualForm({ ...manualForm, phraseMeaning: e.target.value })} /></Field></div><div className="grid gap-3 sm:grid-cols-2"><Field label="英文例句"><Textarea rows={3} value={manualForm.example} onChange={(e) => setManualForm({ ...manualForm, example: e.target.value })} placeholder="例如：Many students take part in the school event." /></Field><Field label="例句中文"><Textarea rows={3} value={manualForm.exampleZh} onChange={(e) => setManualForm({ ...manualForm, exampleZh: e.target.value })} placeholder="例如：許多學生參加學校活動。" /></Field></div><Field label="重要資訊"><Textarea rows={4} value={manualForm.importantInfo} onChange={(e) => setManualForm({ ...manualForm, importantInfo: e.target.value })} placeholder="例如：常和 join 混淆；段考常考搭配；記憶提示；同義字／反義字……" /></Field><div className="flex justify-end gap-2"><Button variant="ghost" onClick={() => setManualOpen(false)}>取消</Button><Button loading={manualBusy} disabled={!manualForm.word.trim() || !manualForm.unitId} onClick={() => void saveManual()}>儲存單字／片語</Button></div></div></Modal>}
  </div>;
}
