"use client";

import { useEffect, useState } from "react";
import { apiGet, apiPatch, apiPost, useApi } from "@/lib/api";
import { Badge, Button, Card, EmptyState, Field, Input, Select, Skeleton, Textarea, useToast } from "@/components/ui";

type UnitRow = { id: string; title: string; enabled: boolean; itemCount: number };
type RangeSet = { id: string; title: string; description: string; examLabel: string; enabled: boolean; published: boolean; itemCount: number; units: UnitRow[] };
type Hub = { id: string; name: string; examNumber: string; status: string; questionBankId: string | null };
type JobCounts = { total: number; generated: number; failed: number; queued: number };
type Job = { id: string; status: string; requirements: Record<string, unknown>; qualitySummary: Record<string, unknown>; createdAt: string; counts: JobCounts };
type PreviewItem = { id: string; status: string; draft: Record<string, unknown>; quality: Record<string, unknown>; analysis: Record<string, unknown> };

const TYPE_LABELS: Record<string, string> = { word_to_meaning: "看單字選意思", meaning_to_word: "看意思選單字", sentence_cloze: "例句克漏字" };

function jobTone(status: string): "green" | "cyan" | "rose" | "muted" | "gold" | "teal" {
  if (status === "ready") return "green";
  if (status === "generating") return "cyan";
  if (status === "partially_failed") return "gold";
  if (status === "confirmed") return "teal";
  return "muted";
}

export default function AdminExamVocabGenerationPage() {
  const toast = useToast();
  const ranges = useApi<{ sets: RangeSet[] }>("/admin/exam-vocab-generation/ranges");
  const hubs = useApi<{ hubs: Hub[] }>("/admin/exam-hubs");
  const jobs = useApi<{ jobs: Job[] }>("/admin/exam-vocab-generation/jobs");
  const [hubId, setHubId] = useState("");
  const [setId, setSetId] = useState("");
  // null = 預設全選該範圍已啟用的單元；管理員一勾選就改為明確清單，切換範圍時重設回預設。
  const [unitOverride, setUnitOverride] = useState<string[] | null>(null);
  const [count, setCount] = useState("10");
  const [types, setTypes] = useState<string[]>(["word_to_meaning", "meaning_to_word", "sentence_cloze"]);
  const [busy, setBusy] = useState(false);
  const [previewJob, setPreviewJob] = useState<{ id: string; items: PreviewItem[] } | null>(null);
  const [previewLoading, setPreviewLoading] = useState(false);

  const currentSet = ranges.data?.sets.find((item) => item.id === setId) ?? ranges.data?.sets[0];
  const currentHub = hubs.data?.hubs.find((item) => item.id === hubId);
  const selectedUnits = unitOverride ?? currentSet?.units.filter((unit) => unit.enabled).map((unit) => unit.id) ?? [];
  const selectedWordCount = currentSet
    ? currentSet.units.filter((unit) => selectedUnits.includes(unit.id)).reduce((sum, unit) => sum + unit.itemCount, 0)
    : 0;
  const generating = jobs.data?.jobs.some((job) => job.status === "generating");
  useEffect(() => {
    if (!generating) return;
    const timer = window.setInterval(() => { if (document.visibilityState === "visible") void jobs.reload(); }, 10000);
    return () => window.clearInterval(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [generating]);

  const toggleType = (type: string) => setTypes((current) => current.includes(type) ? current.filter((item) => item !== type) : [...current, type]);
  const toggleUnit = (unitId: string) => setUnitOverride(selectedUnits.includes(unitId) ? selectedUnits.filter((item) => item !== unitId) : [...selectedUnits, unitId]);
  const pickSet = (id: string) => { setSetId(id); setUnitOverride(null); };

  async function generate() {
    if (!currentHub || !currentSet || !selectedUnits.length || !types.length) { toast.push("error", "請先選目標段考專區、單字範圍、至少一個單元與一種題型。"); return; }
    setBusy(true);
    try {
      const result = await apiPost<{ job: Job; itemCount: number; range: { setTitle: string; unitTitles: string[]; wordCount: number }; message: string }>("/admin/exam-vocab-generation/generate", { examHubId: currentHub.id, setId: currentSet.id, unitIds: selectedUnits, count: Number(count), types });
      toast.push("success", result.message);
      await jobs.reload();
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "出題失敗"); }
    finally { setBusy(false); }
  }

  async function inspect(jobId: string) {
    setPreviewLoading(true);
    try {
      const result = await apiGet<{ job: Job; items: PreviewItem[] }>(`/admin/exam-question-generation/${jobId}`, { fresh: true });
      setPreviewJob({ id: jobId, items: result.items });
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "無法載入預覽"); }
    finally { setPreviewLoading(false); }
  }

  async function saveItem(item: PreviewItem) {
    if (!previewJob) return;
    try {
      const result = await apiPatch<{ item: PreviewItem }>(`/admin/exam-question-generation/${previewJob.id}/items/${item.id}`, { draft: item.draft, status: "approved" });
      setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? result.item : x) } : current);
      toast.push("success", "題目草稿已儲存");
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "儲存失敗"); }
  }

  async function dropItem(item: PreviewItem) {
    if (!previewJob) return;
    try {
      const result = await apiPatch<{ item: PreviewItem }>(`/admin/exam-question-generation/${previewJob.id}/items/${item.id}`, { status: "rejected" });
      setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? result.item : x) } : current);
      toast.push("success", "已捨棄這題，不會發布");
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "捨棄失敗"); }
  }

  async function publish() {
    if (!previewJob) return;
    const publishable = previewJob.items.filter((item) => ["generated", "approved"].includes(item.status));
    if (!publishable.length) { toast.push("error", "沒有可發布的題目。"); return; }
    try {
      const result = await apiPost<{ confirmed: number; scope: string }>(`/admin/exam-question-generation/${previewJob.id}/confirm`, { itemIds: publishable.map((item) => item.id) });
      toast.push("success", `已發布 ${result.confirmed} 題到目標段考專區的專屬題庫`);
      setPreviewJob(null);
      await jobs.reload();
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "尚有題目未通過審核，請先修改或捨棄"); }
  }

  const loading = ranges.loading || hubs.loading;
  return <div className="space-y-5">
    <header><p className="text-xs uppercase tracking-[.2em] text-[#0b6fa4]">Control Center / 考試與段考</p><h1 className="mt-1 text-2xl font-black">單字自動出題</h1><p className="mt-1 text-sm text-muted">每次段考的英文單字範圍都不一樣：在這裡選範圍，系統只用範圍內的單字與例句出題，不會憑空發明單字或意思。題目先進草稿匣，逐題審核通過才發布；未發布前學生看不到。</p></header>
    {loading ? <Skeleton lines={6} /> : ranges.data?.sets.length === 0 ? <EmptyState title="還沒有單字範圍" hint="請先到「英文段考單字」建立範圍並匯入單字，再回來出題。" /> : <>
      <Card title="1・選範圍與題型" subtitle="顯示的單字數是實際匯入的數量，只算已選的單元">
        <div className="grid gap-4 md:grid-cols-2">
          <Field label="目標段考專區（發布後題目進這個專區的限時段考）" required>
            <Select value={hubId} onChange={(e) => setHubId(e.target.value)}>
              <option value="">請選擇段考專區…</option>
              {hubs.data?.hubs.map((hub) => <option key={hub.id} value={hub.id}>{hub.name}・{hub.examNumber}（{hub.status}）</option>)}
            </Select>
          </Field>
          <Field label="單字範圍" required>
            <Select value={currentSet?.id ?? ""} onChange={(e) => pickSet(e.target.value)}>
              {ranges.data?.sets.map((set) => <option key={set.id} value={set.id}>{set.title}・共 {set.itemCount} 字{set.published ? "" : "（未發布）"}</option>)}
            </Select>
          </Field>
        </div>
        {currentSet && <div className="mt-4">
          <p className="mb-2 text-sm font-semibold">單元（已選 {selectedUnits.length} 個，共 {selectedWordCount} 字）</p>
          <div className="flex flex-wrap gap-2">
            {currentSet.units.map((unit) => <label key={unit.id} className={`flex cursor-pointer items-center gap-2 rounded-full border px-3 py-1.5 text-sm ${selectedUnits.includes(unit.id) ? "border-[#0E9F8A] bg-[#0E9F8A]/10 text-[#0b6b5e]" : "border-[var(--line)]"}`}>
              <input type="checkbox" checked={selectedUnits.includes(unit.id)} onChange={() => toggleUnit(unit.id)} className="accent-[#0E9F8A]" />
              {unit.title}・{unit.itemCount} 字{unit.enabled ? "" : "（停用）"}
            </label>)}
          </div>
          <p className="mt-2 text-xs text-muted">範圍：{currentSet.title}｜{currentSet.units.filter((unit) => selectedUnits.includes(unit.id)).map((unit) => unit.title).join("、") || "尚未選取單元"}</p>
        </div>}
        <div className="mt-4 grid gap-4 md:grid-cols-2">
          <Field label="題數（1–20 題）" required><Input type="number" min={1} max={20} value={count} onChange={(e) => setCount(e.target.value)} /></Field>
          <Field label="題型" required>
            <div className="flex flex-wrap gap-2">
              {Object.entries(TYPE_LABELS).map(([key, label]) => <label key={key} className={`flex cursor-pointer items-center gap-2 rounded-full border px-3 py-1.5 text-sm ${types.includes(key) ? "border-[#0E9F8A] bg-[#0E9F8A]/10 text-[#0b6b5e]" : "border-[var(--line)]"}`}>
                <input type="checkbox" checked={types.includes(key)} onChange={() => toggleType(key)} className="accent-[#0E9F8A]" />{label}
              </label>)}
            </div>
            <p className="mt-2 text-xs text-muted">例句克漏字只會出給有例句的單字；沒有例句的單字會改出其他已選題型。</p>
          </Field>
        </div>
        <div className="mt-4 flex flex-wrap items-center gap-3">
          <Button onClick={() => void generate()} disabled={busy || !currentHub || !currentSet || !selectedUnits.length || !types.length}>{busy ? "正在排入出題工作…" : "開始出題"}</Button>
          <span className="text-xs text-muted">出題在背景進行，完成後會顯示通過／失敗題數；失敗的題目不會進草稿匣。</span>
        </div>
      </Card>
      <Card title="2・出題工作" subtitle="草稿狀態的題目只在這裡看得到，學生端看不到" action={<Button size="sm" variant="outline" onClick={() => void jobs.reload()}>重新整理</Button>}>
        {jobs.loading ? <Skeleton lines={3} /> : !jobs.data?.jobs.length ? <EmptyState title="還沒有出題工作" hint="選好範圍與題型後按「開始出題」。" /> : <div className="space-y-2">
          {jobs.data.jobs.map((job) => <div key={job.id} className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-[var(--line)] p-3 text-sm">
            <span>{Array.isArray(job.requirements.vocabularyRange) ? job.requirements.vocabularyRange.join("／") : String(job.requirements.vocabularyRange ?? "")} → {String(job.requirements.examNumber ?? "")}</span>
            <span className="flex items-center gap-2"><Badge tone={jobTone(job.status)}>{job.status}</Badge><span className="text-muted">通過 {job.counts.generated}／失敗 {job.counts.failed}／待處理 {job.counts.queued}・共 {job.counts.total} 題</span><Button size="sm" variant="outline" onClick={() => void inspect(job.id)} disabled={previewLoading}>查看逐題預覽／審核</Button></span>
          </div>)}
        </div>}
      </Card>
      {previewJob && <Card title="3・逐題審核與發布" subtitle="可修改題幹與選項；品質不合格或來源不明的題目不能發布。發布後題目進入目標段考專區的專屬題庫，學生在該專區的限時段考看到。">
        <div className="space-y-3">
          {previewJob.items.map((item, index) => <div key={item.id} className="rounded-xl border border-[var(--line)] p-3">
            <div className="mb-2 flex flex-wrap justify-between gap-2 text-xs"><span>第 {index + 1} 題・{TYPE_LABELS[String((item.draft.sourceMetadata as Record<string, unknown> | undefined)?.questionType ?? "")] ?? "單字題"}</span><span className="flex gap-2"><Badge tone={item.status === "generated" || item.status === "approved" ? "green" : item.status === "rejected" ? "muted" : "rose"}>{item.status}</Badge><Badge tone="muted">品質 {String(item.quality.score ?? "-")}</Badge><Badge tone={String((item.quality.sourceSupport as Record<string, unknown> | undefined)?.status ?? "") === "supported" ? "green" : "rose"}>來源：{String((item.quality.sourceSupport as Record<string, unknown> | undefined)?.status ?? "未檢查")}</Badge></span></div>
            <Textarea value={String(item.draft.stem ?? "")} onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, stem: e.target.value } } : x) } : current)} />
            <Input className="mt-2" value={Array.isArray(item.draft.options) ? item.draft.options.join(" | ") : ""} onChange={(e) => setPreviewJob((current) => current ? { ...current, items: current.items.map((x) => x.id === item.id ? { ...x, draft: { ...x.draft, options: e.target.value.split("|").map((v) => v.trim()).filter(Boolean) } } : x) } : current)} />
            <p className="mt-2 text-xs text-muted">答案：{Array.isArray(item.draft.answer) ? item.draft.answer.join("、") : "待確認"}・{String(item.draft.explanation ?? "")}</p>
            <div className="mt-2 flex gap-2"><Button size="sm" onClick={() => void saveItem(item)}>儲存修改</Button><Button size="sm" variant="outline" onClick={() => void dropItem(item)}>捨棄這題</Button></div>
          </div>)}
          <Button onClick={() => void publish()}>審核通過，發布到段考專區題庫</Button>
        </div>
      </Card>}
    </>}
  </div>;
}
