"use client";

import { useCallback, useDeferredValue, useEffect, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Field, Input, Modal, Progress, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { apiDelete, apiGet, apiPatch, apiPost, errorMessage, useApi } from "@/lib/api";
import { DEFAULT_VISUAL_NOTE_ICON, VISUAL_NOTE_ICONS } from "@/lib/visual-note-icons";
import { NovaCostNotice, confirmNovaSpend } from "@/components/NovaCostNotice";
import { LogoLoading } from "@/components/LogoLoading";
import { WordDetailSheet } from "@/components/WordDetailSheet";
import { MemoryCard } from "@/components/MemoryCard";
import { inferSpeechLanguage, speechTextForVocabularyWord, stripPronunciationAnnotations } from "@/lib/browser-speech";

const SUBJECTS = ["國文", "英文", "數學", "自然", "社會", "理化", "生物", "歷史", "地理", "公民", "其他"];

function speak(text: string, lang?: string, rate?: number) {
  const speechText = stripPronunciationAnnotations(text);
  if (typeof window === "undefined" || !("speechSynthesis" in window) || typeof SpeechSynthesisUtterance === "undefined" || !speechText) return false;
  const u = new SpeechSynthesisUtterance(speechText);
  u.lang = lang ?? inferSpeechLanguage(speechText);
  u.rate = rate ?? Number(window.localStorage.getItem("studynova-speech-rate") ?? 1);
  window.speechSynthesis.cancel();
  window.speechSynthesis.speak(u);
  return true;
}

function SpeechRateControl({ rate, onChange }: { rate: number; onChange: (rate: number) => void }) {
  return <label className="flex items-center gap-1.5 text-[11px] text-muted"><span>語速</span><select value={rate} onChange={(event) => { const next = Number(event.target.value); window.localStorage.setItem("studynova-speech-rate", String(next)); onChange(next); }} className="rounded-lg border border-[var(--line)] bg-[var(--mint-surface-2)] px-2 py-1 text-[11px] text-[var(--text)]"><option value={0.7}>0.7× 慢</option><option value={0.85}>0.85×</option><option value={1}>1× 正常</option><option value={1.15}>1.15×</option><option value={1.3}>1.3× 快</option></select></label>;
}

type WordExample = { english: string; chinese: string; level?: string; sourceKind?: string };
type Word = { id: string; word: string; meaning: string; meanings?: string[]; phrases?: Array<{ en: string; zh: string }>; part_of_speech: string; phonetic?: string; example: string; example_zh: string; examples?: WordExample[]; exampleSentences?: WordExample[]; familiarity: number; memory_tip: string | null };

function exampleLabel(example: string) {
  return example.trim() || "尚未提供自然例句";
}

function examplesFor(word: Word) {
  const items = word.examples?.length ? word.examples : word.exampleSentences?.length ? word.exampleSentences : word.example ? [{ english: word.example, chinese: word.example_zh }] : [];
  const seen = new Set<string>();
  return items.filter((item) => {
    const key = item.english.trim().toLocaleLowerCase().replace(/[^a-z0-9]+/g, " ").trim();
    if (!key || seen.has(key)) return false;
    seen.add(key);
    return true;
  }).slice(0, 5);
}

export function WordsPanel({ track }: { track?: "junior" | "senior" } = {}) {
  const toast = useToast();
  const [speechRate, setSpeechRate] = useState(1);
  const dailyPath = track ? `/words/daily?track=${track}` : "/words/daily";
  const { data, loading, error, reload } = useApi<{ words: Word[]; level: string; track?: string; count: number; dailyTarget?: number; appearedCount?: number; totalWords?: number; resetAt?: string }>(dailyPath, [track]);
  // /quotas is lazy: the AI 記憶方法 cost is only needed when the user
  // actually asks for a tip, so this panel no longer fetches quotas on
  // entry (the account menu fetches them only when it opens, and the 60s
  // GET cache shares the value when both happen close together).
  const [aiContextCost, setAiContextCost] = useState<number | null>(null);
  const loadAiContextCost = useCallback(async () => {
    if (aiContextCost !== null) return aiContextCost;
    try {
      const res = await apiGet<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas");
      const cost = res.quotas.find((item) => item.feature === "ai_context")?.novaCost ?? null;
      if (cost !== null) setAiContextCost(cost);
      return cost;
    } catch {
      return null;
    }
  }, [aiContextCost]);
  const [index, setIndex] = useState(0);
  const [mode, setMode] = useState<"card" | "zh2en" | "en2zh" | "spell" | "timed">("card");
  const [flipped, setFlipped] = useState(false);
  const [input, setInput] = useState("");
  const [stats, setStats] = useState({ correct: 0, total: 0 });
  const [startedAt] = useState(() => Date.now());
  const [timeLeft, setTimeLeft] = useState(60);
  const [tip, setTip] = useState<string | null>(null);
  const [tipLoading, setTipLoading] = useState(false);
  const [detailWord, setDetailWord] = useState<Word | null>(null);
  const [memoryMode, setMemoryMode] = useState(false);
  const [showAllWords, setShowAllWords] = useState(false);
  const touchStartX = useRef<number | null>(null);

  const words = data?.words ?? [];
  const current = words[index];

  useEffect(() => {
    if (mode !== "timed") return;
    const resetTimer = window.setTimeout(() => setTimeLeft(60), 0);
    const t = window.setInterval(() => setTimeLeft((v) => Math.max(0, v - 1)), 1000);
    return () => { window.clearTimeout(resetTimer); window.clearInterval(t); };
  }, [mode]);

  const answer = useCallback(
    async (correct: boolean) => {
      if (!current) return;
      setStats((s) => ({ correct: s.correct + (correct ? 1 : 0), total: s.total + 1 }));
      try {
        await apiPost("/words/answer", { wordId: current.id, correct, mode });
      } catch (err) {
        toast.push("error", errorMessage(err));
      }
      setFlipped(false);
      setInput("");
      setTip(null);
      if (index + 1 < words.length) setIndex(index + 1);
      else {
        try {
          const res = await apiPost<{ reward: { nova: number; xp: number } }>("/words/session-complete", {
            correct: stats.correct + (correct ? 1 : 0),
            total: stats.total + 1,
            seconds: Math.round((Date.now() - startedAt) / 1000),
          });
          toast.push("success", `完成今日單字！+${res.reward.nova} Nova`);
        } catch (err) {
          toast.push("error", errorMessage(err));
        }
        setIndex(0);
        setStats({ correct: 0, total: 0 });
        toast.push("info", "今天的單字已完成，你仍可繼續回看與重練這 10 個單字。");
      }
    },
    [current, index, mode, startedAt, stats, toast, words.length],
  );

  if (loading) return <Card title="▤ 每日單字"><LogoLoading compact label="正在準備今日單字" /></Card>;
  if (error) return <Card title="▤ 每日單字"><ErrorState message={error} onRetry={reload} /></Card>;
  if (!current) return <Card title="▤ 每日 10 個單字"><EmptyState icon="□" title="題庫正在準備中" hint="請稍後再試；如果持續沒有單字，請按瀏覽器重新整理或聯絡管理員。" action={<Button size="sm" onClick={() => reload()}>重新載入</Button>} /></Card>;

  return (
    <Card
      title="▤ 每日 10 個單字"
      subtitle={`${track === "senior" ? "高中 7000 單" : track === "junior" ? "國中 2000 單" : `程度 ${data?.level}`}・每日 ${data?.dailyTarget ?? words.length} 個・目前第 ${index + 1}/${words.length} 個・答對 ${stats.correct}/${stats.total}`}
      action={
        <div className="flex flex-wrap items-center gap-2"><SpeechRateControl rate={speechRate} onChange={setSpeechRate} /><Button size="sm" variant="gold" className="memory-entry-button border border-[var(--mint-amber-bg)]/80 shadow-[0_2px_0_var(--mint-line)]" onClick={() => setMemoryMode((value) => !value)}>{memoryMode ? "← 返回練習" : "✦ 開啟記憶卡"}</Button>{!memoryMode && <label className="flex items-center gap-1.5 rounded-xl border border-[var(--mint-teal)]/35 bg-[var(--mint-teal)]/10 px-2 py-1.5 text-xs font-semibold text-[var(--mint-teal-dark)]"><span>練習方式</span><Select value={mode} onChange={(e) => setMode(e.target.value as typeof mode)} className="!w-auto !border-0 !bg-transparent !py-0 text-xs">
          <option value="card">單字卡</option>
          <option value="en2zh">英 → 中</option>
          <option value="zh2en">中 → 英</option>
          <option value="spell">拼寫</option>
          <option value="timed">限時挑戰</option>
        </Select></label>}</div>
      }
        >
      {memoryMode ? (
        <MemoryCard
          words={words}
          sourceKey={`daily-${track ?? data?.level ?? "default"}`}
          title="每日單字記憶卡"
          subtitle="點擊中文查看答案，再使用朗讀、上一個與下一個建立背誦節奏。"
          onRate={async (rating, word) => {
            const correct = rating === "good" || rating === "easy";
            await apiPost("/words/answer", { wordId: word.id, correct, selfRating: rating, mode: "memory-card" });
            setStats((value) => ({ correct: value.correct + (correct ? 1 : 0), total: value.total + 1 }));
            toast.push("success", rating === "again" ? "已安排較快複習" : "熟悉度已記錄");
          }}
        />
      ) : (
        <>
      <div className="mb-3 rounded-xl border border-[var(--mint-teal)]/20 bg-[var(--mint-teal)]/5 p-3 text-xs">
<div className="flex flex-wrap items-center justify-between gap-2"><span>已出現過 {data?.appearedCount ?? words.length} / 共 {data?.totalWords ?? words.length} 個單字</span><span className="text-muted">每日 {data?.resetAt ?? "00:00（台灣時間）"} 重置</span></div><Progress value={data?.appearedCount ?? words.length} max={data?.totalWords ?? words.length} tone="star" /><p className="mt-1 text-muted">已出現的單字會保留在「學習中心 → 字詞百科」，每天慢慢解鎖新單字。</p></div>
      {mode === "timed" && (
        <div className="mb-2 flex items-center gap-2 text-xs">
          <Badge tone={timeLeft < 15 ? "rose" : "cyan"}>剩餘 {timeLeft}s</Badge>
          <Progress value={timeLeft} max={60} tone={timeLeft < 15 ? "gold" : "cyan"} />
        </div>
      )}

      <section className="mb-3 rounded-[28px] border-2 border-[#1e293b] bg-[var(--mint-sky-soft)] p-4 shadow-[0_4px_0_#1e293b]" aria-label="目前單字詳細資訊">
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0">
            <p className="text-[11px] font-semibold uppercase tracking-[0.14em] text-[var(--mint-teal-dark)]">目前單字・第 {index + 1} 題</p>
            <div className="mt-1 flex flex-wrap items-baseline gap-x-2 gap-y-1"><h2 className="break-words text-2xl font-extrabold tracking-tight">{current.word}</h2><span className="text-xs text-muted">{current.part_of_speech || "單字"}</span></div>
            <p className="mt-1 text-base font-semibold text-[var(--mint-teal-dark)]">{current.meaning || "尚未補上中文釋義"}</p>
          </div>
          <Button size="sm" variant="ghost" onClick={() => { if (!speak(speechTextForVocabularyWord(current.word, current.part_of_speech, current.meaning), "en-US", speechRate)) toast.push("error", "此瀏覽器不支援語音"); }}>朗讀</Button>
        </div>
        {current.meanings && current.meanings.length > 1 && <div className="mt-3"><p className="text-[11px] font-semibold text-muted">一字多意</p><div className="mt-1 flex flex-wrap gap-1.5">{current.meanings.slice(0, 6).map((meaning) => <span key={meaning} className="rounded-lg bg-[var(--mint-surface-2)] px-2 py-1 text-xs">{meaning}</span>)}</div></div>}
        {current.phrases?.length ? <div className="mt-3"><p className="text-[11px] font-semibold text-muted">常用片語</p><div className="mt-1 grid gap-1.5 sm:grid-cols-2">{current.phrases.slice(0, 4).map((phrase) => <div key={`${phrase.en}-${phrase.zh}`} className="rounded-lg bg-[var(--mint-surface-2)] px-2.5 py-1.5 text-xs"><span className="font-medium">{phrase.en}</span><span className="ml-1 text-muted">{phrase.zh}</span></div>)}</div></div> : null}
        <details className="mt-3 rounded-xl bg-[var(--mint-surface-2)] px-3 py-2 text-xs leading-5"><summary className="cursor-pointer list-none font-semibold text-[var(--mint-teal-dark)]">▸ 查看實用例句（{examplesFor(current).length}）</summary><div className="mt-2 flex justify-end"><Button size="sm" variant="ghost" onClick={() => examplesFor(current).forEach((item, itemIndex) => window.setTimeout(() => speak(item.english, "en-US", speechRate), itemIndex * 1900))}>朗讀全部</Button></div>{examplesFor(current).length ? <div className="mt-1 space-y-2">{examplesFor(current).map((item, itemIndex) => <div key={`${item.english}-${itemIndex}`}><p className="text-[var(--mint-ink)]">{item.english}</p>{item.chinese && <p className="text-[var(--mint-amber)]">{item.chinese}</p>}</div>)}</div> : <p className="mt-2 text-muted">該單字目前尚未有自然例句</p>}</details>
        <div className="mt-3 flex flex-wrap items-center gap-2"><Button size="sm" variant="outline" onClick={() => setDetailWord(current)}>查看完整解析</Button><span className="text-[11px] text-muted">熟悉度 {current.familiarity}%・點擊下方單字可切換</span></div>
      </section>

      <ol className="mb-3 space-y-2" aria-label="今日單字清單">
        {words.slice(0, showAllWords ? words.length : 1).map((word, wordIndex) => (
          <li key={word.id}>
            <button
              type="button"
              onClick={() => { setIndex(wordIndex); setFlipped(false); setTip(null); setDetailWord(word); }}
              className={`w-full rounded-xl border p-3 text-left transition ${wordIndex === index ? "border-[var(--mint-teal)]/60 bg-[var(--mint-teal)]/10" : "border-[var(--line)] bg-[var(--mint-surface-2)] hover:border-[var(--mint-teal)]/40"}`}
            >
              <div className="flex items-start gap-3">
                <span className="mt-0.5 min-w-5 text-xs font-semibold text-muted">{wordIndex + 1}.</span>
                <span className="min-w-0 flex-1">
                  <span className="flex flex-wrap items-baseline gap-x-2 gap-y-0.5">
                    <strong className="text-base text-[var(--text)]">{word.word}</strong>
                    <span className="text-xs text-muted">{word.part_of_speech}</span>
                    <span className="text-sm text-[var(--mint-teal-dark)]">{word.meaning}</span>
                  </span>
                  <details className="mt-1 text-xs" onClick={(event) => event.stopPropagation()}><summary className="cursor-pointer text-[var(--mint-muted)]">查看例句</summary><span className="mt-1 block leading-relaxed text-[var(--mint-ink)]">{examplesFor(word)[0]?.english || "該單字目前尚未有自然例句"}</span>{examplesFor(word)[0]?.chinese && <span className="block leading-relaxed text-[var(--mint-amber)]">{examplesFor(word)[0].chinese}</span>}</details>
                </span>
              </div>
            </button>
          </li>
        ))}
      </ol>
      {words.length > 1 && <Button full variant="outline" onClick={() => setShowAllWords((value) => !value)}>{showAllWords ? "收合其他單字 ↑" : `展開其餘 ${words.length - 1} 個單字 ↓`}</Button>}

      <div
        className="glass-soft flex min-h-[190px] touch-pan-y select-none flex-col items-center justify-center gap-2 p-5 text-center"
        onTouchStart={(event) => { touchStartX.current = event.changedTouches[0]?.clientX ?? null; }}
        onTouchEnd={(event) => {
          const start = touchStartX.current;
          const end = event.changedTouches[0]?.clientX ?? null;
          touchStartX.current = null;
          if (start === null || end === null || Math.abs(end - start) < 55) return;
          setFlipped(false); setTip(null); setDetailWord(null);
          setIndex((value) => end < start ? Math.min(value + 1, words.length - 1) : Math.max(value - 1, 0));
        }}
      >
        {mode === "zh2en" ? (
          <>
            <p className="text-lg font-semibold">{current.meaning}</p>
            {flipped && <p className="text-2xl font-bold text-[var(--mint-teal)]">{current.word}</p>}
          </>
        ) : (
          <>
            <p className="text-3xl font-extrabold tracking-tight">{current.word}</p>
            <p className="text-xs text-muted">{current.part_of_speech}</p>
            {(flipped || mode === "card") && mode !== "spell" && <p className="text-lg text-[var(--mint-teal)]">{flipped ? current.meaning : "　"}</p>}
          </>
        )}
        {flipped && (examplesFor(current).length || current.word) && (
          <div className="mt-1 text-xs text-muted">
            {examplesFor(current).slice(0, 2).map((item, itemIndex) => <div key={`${item.english}-${itemIndex}`} className="mb-1"><p>{item.english}</p><p>{item.chinese}</p></div>)}
          </div>
        )}
        {tip && <p className="mt-2 whitespace-pre-wrap rounded-xl bg-[var(--mint-surface-2)] p-2 text-left text-xs text-muted">{tip}</p>}
        <div className="mt-1 flex items-center gap-1.5">
          <Progress value={current.familiarity} tone="green" />
          <span className="shrink-0 text-[11px] text-muted">熟悉度 {current.familiarity}%</span>
        </div>
      </div>

      {mode === "spell" || mode === "zh2en" ? (
        <div className="mt-3 flex gap-2">
          <Input value={input} onChange={(e) => setInput(e.target.value)} placeholder="輸入英文單字" onKeyDown={(e) => e.key === "Enter" && answer(input.trim().toLowerCase() === current.word.toLowerCase())} />
          <Button onClick={() => answer(input.trim().toLowerCase() === current.word.toLowerCase())}>送出</Button>
        </div>
      ) : (
        <div className="mt-3 flex flex-wrap gap-2">
          <Button variant="ghost" onClick={() => setFlipped((f) => !f)}>
            {flipped ? "隱藏答案" : "顯示答案"}
          </Button>
          <Button variant="ghost" onClick={() => { if (!speak(speechTextForVocabularyWord(current.word, current.part_of_speech, current.meaning), "en-US", speechRate)) toast.push("error", "此瀏覽器不支援語音"); }}>
            朗讀
          </Button>
          <Button onClick={() => answer(true)}>我記得</Button>
          <Button variant="outline" onClick={() => answer(false)}>
            還不熟
          </Button>
        </div>
      )}

      <WordDetailSheet wordId={detailWord?.id ?? null} preview={detailWord} onClose={() => setDetailWord(null)} />

      <div className="mt-2">
        <NovaCostNotice cost={aiContextCost} action="AI 記憶方法" className="mb-2" />
        <Button
          size="sm"
          variant="ghost"
          loading={tipLoading}
          onClick={async () => {
            const cost = await loadAiContextCost();
            if (!confirmNovaSpend("AI 記憶方法", cost)) return;
            setTipLoading(true);
            try {
              const res = await apiPost<{ tip: string }>("/words/memory-tip", { wordId: current.id });
              setTip(res.tip);
            } catch (err) {
              toast.push("error", errorMessage(err));
            } finally {
              setTipLoading(false);
            }
          }}
        >
          ✦ 記憶方法
        </Button>
            </div>
        </>
      )}
    </Card>
  );
}
type PersonalWord = { id: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; example: string; exampleZh: string; analysis: Record<string, unknown>; familiarity: number; reviewCount: number; updatedAt: string };

export function MyVocabularyPanel() {
  const toast = useToast();
  const [speechRate, setSpeechRate] = useState(1);
  const [openDetailOnClick, setOpenDetailOnClick] = useState(true);
  const [qInput, setQInput] = useState("");
  const q = useDeferredValue(qInput);
  const [filter, setFilter] = useState("all");
  const [folderId, setFolderId] = useState("all");
  const [sort, setSort] = useState("recent");
  const [page, setPage] = useState(0);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [active, setActive] = useState<PersonalWord | null>(null);
  const [addOpen, setAddOpen] = useState(false);
  const [memoryMode, setMemoryMode] = useState(false);
  const [sharing, setSharing] = useState(false);
  const [shareLink, setShareLink] = useState<{ url: string; count: number } | null>(null);
  const [newWord, setNewWord] = useState({ word: "", meaning: "", partOfSpeech: "", phonetic: "", example: "", exampleZh: "" });
  const foldersApi = useApi<{ folders: Array<{ id: string; name: string; count: number }> }>("/my-vocabulary/folders", []);
  const folderQuery = folderId === "all" ? "" : `&folderId=${encodeURIComponent(folderId)}`;
  const pageSize = 60;
  const { data, loading, error, reload } = useApi<{ items: PersonalWord[]; total: number; offset: number; limit: number; hasMore: boolean }>(`/my-vocabulary?q=${encodeURIComponent(q)}&sort=${sort}&limit=${pageSize}&offset=${page * pageSize}${folderQuery}`, [q, sort, folderId, page]);
  const items = (data?.items ?? []).filter((item) => filter === "all" || filter === "new" && item.familiarity < 40 || filter === "review" && item.familiarity >= 40 && item.familiarity < 80 || filter === "mastered" && item.familiarity >= 80);
  async function createFolder() {
    const name = window.prompt("輸入新資料夾名稱");
    if (!name?.trim()) return;
    try { await apiPost("/my-vocabulary/folders", { name: name.trim() }); toast.push("success", "資料夾已建立"); await foldersApi.reload(); } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function addSelectedToFolder() {
    if (!selectedIds.length) return toast.push("error", "請先選取單字");
    const options = foldersApi.data?.folders ?? [];
    const choice = window.prompt(`加入哪個資料夾？\n${options.map((folder, index) => `${index + 1}. ${folder.name}`).join("\n")}\n輸入編號，或輸入 new 建立資料夾`);
    if (!choice) return;
    let target = options[Number(choice) - 1];
    if (choice.toLowerCase() === "new") { const name = window.prompt("輸入新資料夾名稱"); if (!name?.trim()) return; try { const result = await apiPost<{ folder: { id: string } }>("/my-vocabulary/folders", { name: name.trim() }); target = { ...result.folder, name: name.trim(), count: 0 }; await foldersApi.reload(); } catch (err) { toast.push("error", errorMessage(err)); return; } }
    if (!target) return toast.push("error", "找不到這個資料夾");
    try { await apiPost(`/my-vocabulary/folders/${target.id}/items`, { vocabularyIds: selectedIds }); setSelectedIds([]); toast.push("success", `已加入「${target.name}」`); await foldersApi.reload(); } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function deleteFolder() {
    if (folderId === "all") return;
    const folder = foldersApi.data?.folders.find((item) => item.id === folderId);
    if (!folder || !window.confirm(`刪除「${folder.name}」？單字本身不會被刪除。`)) return;
    try { await apiDelete(`/my-vocabulary/folders/${folder.id}`); setFolderId("all"); await foldersApi.reload(); toast.push("success", "資料夾已刪除，單字仍保留在我的單字庫"); } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function renameFolder() {
    if (folderId === "all") return;
    const folder = foldersApi.data?.folders.find((item) => item.id === folderId);
    const name = folder && window.prompt("輸入新的資料夾名稱", folder.name);
    if (!folder || !name?.trim()) return;
    try { await apiPatch(`/my-vocabulary/folders/${folder.id}`, { name: name.trim() }); await foldersApi.reload(); toast.push("success", "資料夾已重新命名"); } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function review(item: PersonalWord, known: boolean) {
    try {
      await apiPatch(`/my-vocabulary/${item.id}`, { familiarity: Math.max(0, Math.min(100, item.familiarity + (known ? 20 : -10))), review: true });
      toast.push("success", known ? "已記錄熟悉度" : "已標記為需要複習");
      setActive(null);
      await reload();
    } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function addWord() {
    if (!newWord.word.trim()) return toast.push("error", "請輸入單字");
    try {
      await apiPost("/my-vocabulary", newWord);
      toast.push("success", "已加入我的單字");
      setAddOpen(false);
      setNewWord({ word: "", meaning: "", partOfSpeech: "", phonetic: "", example: "", exampleZh: "" });
      await reload();
    } catch (err) { toast.push("error", errorMessage(err)); }
  }
  async function shareSelectedWords() {
    const selected = items.filter((item) => selectedIds.includes(item.id));
    if (!selected.length) return toast.push("error", "請先選取要分享的單字");
    if (selected.length > 50) return toast.push("error", "每個分享單字卡最多 50 個詞條，請分批選取");
    const words = selected.map(({ word, meaning, partOfSpeech, phonetic, example, exampleZh }) => ({ word, meaning, partOfSpeech, phonetic, example, exampleZh }));
    if (JSON.stringify({ words }).length > 48_000) return toast.push("error", "選取內容太大，請減少詞條數量後再分享");
    setSharing(true);
    try {
      const result = await apiPost<{ url: string }>("/shares", { kind: "vocabulary", title: `單字卡（${words.length} 個）`, payload: { words }, visibility: "link" });
      setShareLink({ url: new URL(result.url, window.location.origin).toString(), count: words.length });
      toast.push("success", "單字卡分享連結已建立");
    } catch (err) { toast.push("error", errorMessage(err)); }
    finally { setSharing(false); }
  }
  async function copyShareLink() {
    if (!shareLink) return;
    try { await navigator.clipboard.writeText(shareLink.url); toast.push("success", "連結已複製，可以傳給其他人"); }
    catch { toast.push("info", "無法自動複製；請長按並複製下方連結"); }
  }
  return <Card title="我的單字" subtitle={`OCR、教材與手動收藏的單字都集中在這裡・共 ${data?.total ?? 0} 個`} action={<div className="flex flex-wrap items-center gap-1.5"><Button size="sm" variant="outline" onClick={createFolder}>＋ 資料夾</Button><Button size="sm" variant="ghost" onClick={addSelectedToFolder} disabled={!selectedIds.length}>批次加入資料夾</Button><Button size="sm" variant="outline" loading={sharing} disabled={!selectedIds.length} onClick={() => void shareSelectedWords()}>分享選取單字{selectedIds.length ? `（${selectedIds.length}）` : ""}</Button><Button size="sm" variant={memoryMode ? "outline" : "ghost"} onClick={() => setMemoryMode((value) => !value)} disabled={!items.length}>{memoryMode ? "返回單字列表" : "記憶卡"}</Button><label className="flex items-center gap-1 text-[11px] text-muted"><input type="checkbox" checked={openDetailOnClick} onChange={(event) => setOpenDetailOnClick(event.target.checked)} /> 點擊直接看詳細</label><Button size="sm" onClick={() => setAddOpen(true)}>＋ 手動新增</Button>
    <Input value={qInput} onChange={(e) => { setPage(0); setQInput(e.target.value); }} placeholder="搜尋單字或中文" className="!w-36 !py-1.5 text-xs" /><Select value={filter} onChange={(e) => setFilter(e.target.value)} className="!w-auto !py-1.5 text-xs"><option value="all">全部</option><option value="new">需加強</option><option value="review">複習中</option><option value="mastered">已熟悉</option></Select></div>}>
    <div className="mb-2 flex justify-end"><SpeechRateControl rate={speechRate} onChange={setSpeechRate} /></div>
    <div className="mb-3 space-y-2 rounded-2xl border border-[var(--line)] bg-[var(--mint-surface-2)] p-3"><div className="flex flex-wrap items-center gap-2"><span className="text-sm font-semibold">我的資料夾</span><Select value={folderId} onChange={(e) => { setPage(0); setFolderId(e.target.value); }} className="!w-auto"><option value="all">全部單字</option>{(foldersApi.data?.folders ?? []).map((folder) => <option key={folder.id} value={folder.id}>{folder.name}（{folder.count}）</option>)}</Select><Select value={sort} onChange={(e) => { setPage(0); setSort(e.target.value); }} className="!w-auto"><option value="recent">最近加入</option><option value="name">名稱</option><option value="familiarity">熟悉度</option><option value="lastReviewed">最後複習</option></Select>{folderId !== "all" && <><Button size="sm" variant="ghost" onClick={renameFolder}>重新命名</Button><Button size="sm" variant="ghost" onClick={deleteFolder}>刪除目前資料夾</Button></>}</div><p className="text-[11px] text-muted">同一個單字可以加入多個資料夾；刪除資料夾不會刪除單字本身。</p></div>
    <div className="mb-3 grid grid-cols-3 gap-2"><div className="glass-soft p-2"><p className="text-[11px] text-muted">總單字</p><p className="text-lg font-bold">{data?.total ?? 0}</p></div><div className="glass-soft p-2"><p className="text-[11px] text-muted">需要加強</p><p className="text-lg font-bold text-[var(--mint-red)]">{(data?.items ?? []).filter((i) => i.familiarity < 40).length}</p></div><div className="glass-soft p-2"><p className="text-[11px] text-muted">已熟悉</p><p className="text-lg font-bold text-[var(--mint-teal-dark)]">{(data?.items ?? []).filter((i) => i.familiarity >= 80).length}</p></div></div>
    {memoryMode ? (
              <MemoryCard
          key={`my-vocabulary-${filter}`}
          words={items.map((item) => ({ id: item.id, word: item.word, meaning: item.meaning, part_of_speech: item.partOfSpeech, example: item.example, example_zh: item.exampleZh, familiarity: item.familiarity }))}

        sourceKey={`my-vocabulary-${filter}`}
        title="我的單字記憶卡"
        subtitle="先回想英文，再使用中文、朗讀與下一個快速複習。"
      />
    ) : (
      <>
    {loading && <Skeleton lines={4} />}{error && <ErrorState message={error} onRetry={reload} />}{!loading && !items.length && <EmptyState icon="◇" title="還沒有我的單字" hint="從圖片 OCR 或教材分析結果按『加入單字本』開始建立。" />}
    <Modal open={Boolean(active)} onClose={() => setActive(null)} title={active?.word ?? "單字詳細資訊"} fullScreen>{active && <div className="space-y-3"><div className="flex flex-wrap items-center justify-between gap-2"><p className="text-xs text-muted">{active.partOfSpeech || "單字"}・熟悉度 {active.familiarity}%・{active.phonetic || ""}</p><div className="flex flex-wrap gap-1.5"><Button size="sm" variant="ghost" onClick={() => { if (!speak(speechTextForVocabularyWord(active.word, active.partOfSpeech, active.meaning))) toast.push("error", "此瀏覽器不支援語音"); }}>朗讀</Button><Button size="sm" onClick={() => review(active, true)}>我會了</Button><Button size="sm" variant="outline" onClick={() => review(active, false)}>加入複習</Button><Button size="sm" variant="ghost" onClick={async () => { if (confirm("確定移除此單字？")) { await apiDelete(`/my-vocabulary/${active.id}`); setActive(null); await reload(); } }}>刪除</Button></div></div><div className="rounded-xl bg-[var(--mint-teal)]/10 p-3"><p className="text-lg font-semibold">{active.meaning || "尚未補上中文釋義"}</p></div>{active.example && <div className="rounded-xl bg-[var(--mint-surface-2)] p-3 text-sm"><p className="text-xs text-muted">例句</p><p className="mt-1">{active.example}</p><p className="text-muted">{active.exampleZh}</p></div>}{(() => { const a = active.analysis ?? {}; const list = (key: string) => Array.isArray(a[key]) ? (a[key] as unknown[]).map(String).filter(Boolean) : []; const confusables = list("confusables"); const synonyms = list("synonyms"); const nearSynonyms = list("nearSynonyms"); const collocations = list("collocations"); return <div className="grid gap-2 text-xs sm:grid-cols-2">{collocations.length > 0 && <div className="rounded-xl bg-[var(--mint-surface-2)] p-2"><p className="font-semibold">相關片語</p><p className="mt-1 text-muted">{collocations.join("、")}</p></div>}{confusables.length > 0 && <div className="rounded-xl bg-[var(--mint-amber)]/10 p-2"><p className="font-semibold">易錯與易混淆</p><p className="mt-1 text-muted">{confusables.join("；")}</p></div>}{synonyms.length > 0 && <div className="rounded-xl bg-[var(--mint-surface-2)] p-2"><p className="font-semibold">相似字</p><p className="mt-1 text-muted">{synonyms.join("、")}</p></div>}{nearSynonyms.length > 0 && <div className="rounded-xl bg-[var(--mint-surface-2)] p-2"><p className="font-semibold">近義字</p><p className="mt-1 text-muted">{nearSynonyms.join("、")}</p></div>}</div>; })()}</div>}</Modal>
    <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">{items.map((item) => <div key={item.id} className="glass-soft rounded-xl p-3 text-left transition hover:border-[var(--mint-teal)]/50"><div className="mb-2 flex items-center justify-between gap-2"><label className="flex min-h-8 items-center" aria-label={`選取 ${item.word}`}><input type="checkbox" checked={selectedIds.includes(item.id)} onChange={() => setSelectedIds((ids) => ids.includes(item.id) ? ids.filter((id) => id !== item.id) : [...ids, item.id])} /><span className="sr-only">選取 {item.word}</span></label><div className="flex items-center gap-1"><Button size="sm" variant="ghost" aria-label={`朗讀 ${item.word}`} title={`朗讀 ${item.word}`} onClick={() => { if (!speak(speechTextForVocabularyWord(item.word, item.partOfSpeech, item.meaning), undefined, speechRate)) toast.push("error", "此瀏覽器不支援語音"); }}>🔊</Button><Button size="sm" variant="ghost" className="text-xs text-[var(--mint-teal-dark)]" onClick={() => { if (openDetailOnClick) setActive(item); else if (!speak(speechTextForVocabularyWord(item.word, item.partOfSpeech, item.meaning), undefined, speechRate)) toast.push("error", "此瀏覽器不支援語音"); }}>{openDetailOnClick ? "查看" : "快速朗讀"}</Button></div></div><div className="flex items-start justify-between gap-2"><div><p className="font-semibold">{item.word}</p><p className="text-xs text-[var(--mint-teal-dark)]">{item.meaning}</p><p className="mt-1 text-[11px] text-muted">{item.partOfSpeech || "未分類"}・複習 {item.reviewCount} 次</p></div><Badge tone={item.familiarity >= 80 ? "green" : item.familiarity >= 40 ? "cyan" : "rose"}>{item.familiarity}%</Badge></div><Progress value={item.familiarity} max={100} tone={item.familiarity >= 80 ? "green" : "violet"} /></div>)}</div>
    <div className="mt-3 flex items-center justify-between gap-2 text-xs text-muted"><span>第 {page + 1} 頁・顯示 {items.length} 筆，共 {data?.total ?? 0} 筆</span><div className="flex gap-2"><Button size="sm" variant="ghost" disabled={page === 0 || loading} onClick={() => setPage((value) => Math.max(0, value - 1))}>上一頁</Button><Button size="sm" variant="outline" disabled={!data?.hasMore || loading} onClick={() => setPage((value) => value + 1)}>下一頁</Button></div></div>
    <Modal open={addOpen} onClose={() => setAddOpen(false)} title="手動新增單字"><div className="space-y-3"><Field label="單字" required><Input value={newWord.word} onChange={(e) => setNewWord({ ...newWord, word: e.target.value })} /></Field><Field label="中文意思"><Input value={newWord.meaning} onChange={(e) => setNewWord({ ...newWord, meaning: e.target.value })} /></Field><Field label="詞性／音標"><div className="grid gap-2 sm:grid-cols-2"><Input value={newWord.partOfSpeech} onChange={(e) => setNewWord({ ...newWord, partOfSpeech: e.target.value })} placeholder="例如：noun" /><Input value={newWord.phonetic} onChange={(e) => setNewWord({ ...newWord, phonetic: e.target.value })} placeholder="音標" /></div></Field><Field label="例句"><Textarea value={newWord.example} onChange={(e) => setNewWord({ ...newWord, example: e.target.value })} /></Field><Field label="例句中文"><Input value={newWord.exampleZh} onChange={(e) => setNewWord({ ...newWord, exampleZh: e.target.value })} /></Field><Button full onClick={addWord}>加入我的單字</Button></div></Modal>
      </>
    )}
    <Modal open={Boolean(shareLink)} onClose={() => setShareLink(null)} title="分享我的單字卡"><div className="space-y-3"><p className="text-sm leading-6 text-muted">這個連結可讓持有者查看所選的 {shareLink?.count ?? 0} 個詞條；登入 StudyNova 後即可加入自己的單字庫。分享內容只包含單字、意思、詞性、音標與例句，不包含熟悉度或私人分析。</p><p className="break-all rounded-xl bg-[var(--mint-surface-2)] p-3 text-xs text-[var(--mint-teal-dark)]">{shareLink?.url}</p><Button full onClick={copyShareLink}>複製分享連結</Button></div></Modal>
  </Card>;
}

type BrowseWord = { id: string; word: string; meaning: string; meanings?: string[]; phrases?: Array<{ en: string; zh: string }>; partOfSpeech: string; example: string; exampleZh: string; level: string; familiarity: number };

export function WordLibraryPanel() {
  const toast = useToast();
  const [speechRate, setSpeechRate] = useState(1);
  const [track, setTrack] = useState<"junior" | "senior">("senior");
  const [category, setCategory] = useState<"words" | "phrases" | "sentences">("words");
  const [queryInput, setQueryInput] = useState("");
  const query = useDeferredValue(queryInput);
  const [status, setStatus] = useState<"all" | "mastered" | "unmastered">("all");
  const [active, setActive] = useState<BrowseWord | null>(null);
  const [page, setPage] = useState(0);
  const pageSize = 60;
  const wordsApi = useApi<{ words: BrowseWord[]; unlockedCount?: number; totalWords?: number; totalMatchingWords?: number; hasMore?: boolean }>(`/words/all?track=${track}&q=${encodeURIComponent(query)}&limit=${pageSize}&offset=${page * pageSize}&unlocked=true`, [track, query, page]);
  const sentencesApi = useApi<{ sentences: Sentence[] }>("/sentences");
  const normalizedQuery = query.trim().toLocaleLowerCase();
  const words = wordsApi.data?.words ?? [];
  const phrases = words.flatMap((word) => (word.phrases ?? []).map((phrase, index) => ({ ...phrase, id: `${word.id}-${index}`, word: word.word })));
  const sentences = (sentencesApi.data?.sentences ?? []).filter((sentence) => !normalizedQuery || `${sentence.en} ${sentence.zh}`.toLocaleLowerCase().includes(normalizedQuery));
  const filteredWords = words.filter((word) => status === "all" || status === "mastered" ? status === "all" || word.familiarity >= 80 : word.familiarity < 80);
  return <Card title="📚 字詞百科" subtitle={`像查單字網站一樣，搜尋單字、片語與句子，點擊即可查看完整內容。已出現 ${wordsApi.data?.unlockedCount ?? words.length} / 共 ${wordsApi.data?.totalWords ?? words.length} 個，每日慢慢解鎖。`}>
    <div className="mb-2"><SpeechRateControl rate={speechRate} onChange={setSpeechRate} /></div><div className="grid gap-2 sm:grid-cols-[1fr_auto_auto]">
      <Input value={queryInput} onChange={(e) => { setPage(0); setQueryInput(e.target.value); }} placeholder="搜尋英文或中文…" />
      <Select value={track} onChange={(e) => { setPage(0); setTrack(e.target.value as typeof track); }}><option value="senior">高中詞庫</option><option value="junior">國中詞庫</option></Select>
      <Select value={status} onChange={(e) => setStatus(e.target.value as typeof status)}><option value="all">全部</option><option value="mastered">已掌握</option><option value="unmastered">未掌握</option></Select>
    </div>
    <div className="mt-3 flex flex-wrap items-center gap-2">
      {([['words', '單字'], ['phrases', '片語'], ['sentences', '句子']] as const).map(([key, label]) => <button key={key} type="button" onClick={() => setCategory(key)} className={`rounded-full border px-3 py-1.5 text-xs transition ${category === key ? "border-[var(--mint-teal)]/70 bg-[var(--mint-teal)]/15 text-[var(--mint-teal-dark)]" : "border-[var(--line)] text-muted hover:border-[var(--mint-teal)]/40"}`}>{label}</button>)}
      <span className="ml-auto text-xs text-muted">{category === "words" ? `${wordsApi.data?.totalMatchingWords ?? words.length} 筆` : category === "phrases" ? phrases.length : sentences.length} 筆</span>
    </div>
    {category === "words" && <><div className="mt-3 grid max-h-[560px] gap-2 overflow-y-auto pr-1 sm:grid-cols-2">{wordsApi.loading && <Skeleton lines={5} />}{!wordsApi.loading && filteredWords.map((word) => <button key={word.id} type="button" onClick={() => setActive(word)} className="glass-soft rounded-xl p-3 text-left transition hover:border-[var(--mint-teal)]/50"><div className="flex items-start justify-between gap-2"><div><p className="font-semibold">{word.word}</p><p className="mt-0.5 text-xs text-[var(--mint-teal-dark)]">{word.meaning}</p><p className="mt-1 text-[11px] text-muted">{word.partOfSpeech || "未分類"}・{word.level === "senior" ? "高中" : "國中"}・熟悉度 {word.familiarity}%</p></div><Badge tone={word.familiarity >= 80 ? "green" : "cyan"}>詳細</Badge></div><p className="mt-2 line-clamp-2 text-xs text-muted">{exampleLabel(word.example)}</p></button>)}</div><div className="mt-3 flex items-center justify-between gap-2 text-xs text-muted"><span>第 {page + 1} 頁・顯示 {words.length} 筆</span><div className="flex gap-2"><Button size="sm" variant="ghost" disabled={page === 0 || wordsApi.loading} onClick={() => setPage((value) => Math.max(0, value - 1))}>上一頁</Button><Button size="sm" variant="outline" disabled={!wordsApi.data?.hasMore || wordsApi.loading} onClick={() => setPage((value) => value + 1)}>下一頁</Button></div></div></>}
    {category === "phrases" && <div className="mt-3 grid max-h-[560px] gap-2 overflow-y-auto pr-1 sm:grid-cols-2">{phrases.map((phrase) => <button key={phrase.id} type="button" onClick={() => { const source = words.find((word) => word.word === phrase.word); if (source) setActive(source); }} className="glass-soft rounded-xl p-3 text-left"><p className="font-semibold text-[var(--mint-ink)]">{phrase.en}</p><p className="mt-1 text-xs text-[var(--mint-teal-dark)]">{phrase.zh}</p><p className="mt-2 text-[11px] text-muted">來源單字：{phrase.word}</p><span role="button" className="mt-2 inline-block text-[11px] text-[var(--mint-teal-dark)]" onClick={(event) => { event.stopPropagation(); speak(phrase.en, "en-US", speechRate); }}>朗讀片語</span></button>)}</div>}
    {category === "sentences" && <div className="mt-3 space-y-2">{sentences.map((sentence) => <button key={sentence.id} type="button" onClick={() => { setPage(0); setQueryInput(sentence.en); toast.push("info", "已定位這個句子，可切換回單字或片語繼續查詢"); }} className="glass-soft w-full rounded-xl p-3 text-left"><p className="text-sm font-medium">{sentence.en}</p><p className="mt-1 text-xs text-muted">{sentence.zh}</p><p className="mt-2 text-[11px] text-muted">熟悉度 {sentence.familiarity}%</p><span role="button" className="mt-2 inline-block text-[11px] text-[var(--mint-teal-dark)]" onClick={(event) => { event.stopPropagation(); speak(sentence.en, "en-US", speechRate); }}>朗讀句子</span></button>)}</div>}
    {category === "words" && !wordsApi.loading && !filteredWords.length && <EmptyState icon="⌕" title="找不到符合的內容" hint="試試其他英文、中文或片語關鍵字。" />}
    <Modal open={Boolean(active)} onClose={() => setActive(null)} title={active?.word ?? "單字詳細資訊"} fullScreen>{active && <div className="mx-auto max-w-3xl space-y-3"><div className="flex flex-wrap items-center gap-2"><Badge tone="cyan">{active.partOfSpeech || "單字"}</Badge><Button size="sm" variant="ghost" onClick={() => { if (!speak(speechTextForVocabularyWord(active.word, active.partOfSpeech, active.meaning))) toast.push("error", "此瀏覽器不支援語音"); }}>🔊 朗讀</Button></div><section className="rounded-xl bg-[var(--mint-teal)]/10 p-3"><p className="text-xs text-muted">主要意思</p><p className="mt-1 text-lg font-semibold text-[var(--mint-teal-dark)]">{active.meaning}</p>{active.meanings?.filter(Boolean).map((meaning, index) => <p key={`${meaning}-${index}`} className="mt-1 text-sm">{meaning}</p>)}</section><section className="rounded-xl bg-[var(--mint-surface-2)] p-3"><p className="text-xs font-semibold text-muted">例句</p><p className="mt-1 text-sm">{exampleLabel(active.example)}</p><p className="mt-1 text-sm text-muted">{active.exampleZh || "尚未提供中文翻譯"}</p></section><section><p className="mb-2 text-xs font-semibold text-muted">相關片語</p>{active.phrases?.length ? active.phrases.map((phrase) => <div key={`${phrase.en}-${phrase.zh}`} className="mb-1.5 rounded-lg border border-[var(--line)] p-2"><p className="text-sm">{phrase.en}</p><p className="text-xs text-muted">{phrase.zh}</p></div>) : <p className="text-sm text-muted">目前沒有整理到相關片語。</p>}</section></div>}</Modal>
  </Card>;
}

type Sentence = { id: string; en: string; zh: string; level: string; familiarity: number };

export function SentencesPanel() {
  const toast = useToast();
  const { data, loading, error, reload } = useApi<{ sentences: Sentence[] }>("/sentences");
  const [i, setI] = useState(0);
  const [mode, setMode] = useState<"zh2en" | "en2zh" | "fill">("zh2en");
  const [input, setInput] = useState("");
  const [show, setShow] = useState(false);

  const s = data?.sentences[i];
  if (loading) return <Card title="💬 快速背句子"><Skeleton lines={3} /></Card>;
  if (error) return <Card title="💬 快速背句子"><ErrorState message={error} onRetry={reload} /></Card>;
  if (!s) return <Card title="💬 快速背句子"><EmptyState icon="💬" title="目前沒有句子" /></Card>;

  const blanked = s.en
    .split(" ")
    .map((w, idx) => (idx % 4 === 2 ? "____" : w))
    .join(" ");

  async function grade(correct: boolean) {
    if (!s) return;
    await apiPost("/sentences/answer", { sentenceId: s.id, correct });
    toast.push(correct ? "success" : "info", correct ? "很好！" : "沒關係，等一下會再出現");
    setShow(false);
    setInput("");
    setI((v) => (v + 1) % (data?.sentences.length ?? 1));
  }

  return (
    <Card
      title="💬 快速背句子"
      subtitle={`第 ${i + 1}/${data?.sentences.length} 句・熟悉度 ${s.familiarity}%`}
      action={
        <Select value={mode} onChange={(e) => setMode(e.target.value as typeof mode)} className="!w-auto !py-1.5 text-xs">
          <option value="zh2en">中 → 英</option>
          <option value="en2zh">英 → 中</option>
          <option value="fill">關鍵字填空</option>
        </Select>
      }
    >
      <div className="glass-soft min-h-[130px] p-4 text-center">
        <p className="text-lg font-medium">{mode === "en2zh" ? s.en : mode === "fill" ? blanked : s.zh}</p>
        {show && <p className="mt-2 text-[var(--mint-teal)]">{mode === "en2zh" ? s.zh : s.en}</p>}
      </div>
      <div className="mt-3 flex flex-wrap gap-2">
        <Input value={input} onChange={(e) => setInput(e.target.value)} placeholder="輸入你的答案（選填）" className="min-w-[180px] flex-1" />
        <Button variant="ghost" onClick={() => setShow((v) => !v)}>
          {show ? "隱藏" : "看答案"}
        </Button>
        <Button variant="ghost" onClick={() => { speak(s.en); }}>
          🔊 朗讀
        </Button>
        <Button onClick={() => grade(true)}>我會了</Button>
        <Button variant="outline" onClick={() => grade(false)}>
          再練習
        </Button>
      </div>
    </Card>
  );
}

type VoiceRecord = {
  id: string;
  mode: string;
  subject: string;
  referenceText: string;
  durationSec: number;
  status: string;
  audioUrl: string | null;
  transcript: { transcript: string } | null;
  analysis: { score: number; fluency: number; accuracy: number; completeness: number; pace: number; missingWords: string[]; advice: string } | null;
};

export function VoicePanel() {
  const toast = useToast();
  const { data, loading, error, reload } = useApi<{ records: VoiceRecord[] }>("/voice");
  const quotas = useApi<{ quotas: Array<{ feature: string; novaCost: number }> }>("/quotas");
  const voiceCost = quotas.data?.quotas.find((item) => item.feature === "ai_speech")?.novaCost ?? null;
  const [recording, setRecording] = useState(false);
  const [paused, setPaused] = useState(false);
  const [seconds, setSeconds] = useState(0);
  const [blob, setBlob] = useState<Blob | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [mode, setMode] = useState("reading");
  const [subject, setSubject] = useState("英文");
  const [reference, setReference] = useState("");
  const [topic, setTopic] = useState("");
  const [uploading, setUploading] = useState(false);
  const recorder = useRef<MediaRecorder | null>(null);
  const chunks = useRef<Blob[]>([]);
  const timer = useRef<ReturnType<typeof setInterval> | null>(null);

  useEffect(() => () => {
    if (timer.current) clearInterval(timer.current);
    recorder.current?.stream.getTracks().forEach((t) => t.stop());
  }, []);

  async function start() {
    if (mode !== "speaking" && !reference.trim()) {
      toast.push("error", mode === "recite" ? "背誦測試請先貼上要背誦的參考文本" : "朗讀評分請先貼上要朗讀的參考文本");
      return;
    }
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const rec = new MediaRecorder(stream);
      chunks.current = [];
      rec.ondataavailable = (e) => e.data.size && chunks.current.push(e.data);
      rec.onstop = () => {
        const b = new Blob(chunks.current, { type: rec.mimeType || "audio/webm" });
        setBlob(b);
        setPreviewUrl(URL.createObjectURL(b));
        stream.getTracks().forEach((t) => t.stop());
      };
      rec.start();
      recorder.current = rec;
      setRecording(true);
      setPaused(false);
      setSeconds(0);
      timer.current = setInterval(() => setSeconds((s) => s + 1), 1000);
    } catch {
      toast.push("error", "無法存取麥克風，請確認瀏覽器權限");
    }
  }

  function stop() {
    recorder.current?.stop();
    if (timer.current) clearInterval(timer.current);
    setRecording(false);
    setPaused(false);
  }

  async function upload() {
    if (!blob) return;
    if (mode !== "speaking" && !reference.trim()) {
      toast.push("error", mode === "recite" ? "背誦測試請先貼上要背誦的參考文本" : "朗讀評分請先貼上要朗讀的參考文本");
      return;
    }
    if (!confirmNovaSpend("AI 口說分析", voiceCost)) return;
    setUploading(true);
    try {
      const fd = new FormData();
      fd.append("audio", blob, "record.webm");
      fd.append("mode", mode);
      fd.append("subject", subject);
      fd.append("referenceText", mode === "speaking" ? (topic.trim() ? `對話主題：${topic.trim()}` : "") : reference);
      fd.append("durationSec", String(seconds));
      await apiPost("/voice", fd);
      toast.push("success", "AI 分析完成！");
      setBlob(null);
      setPreviewUrl(null);
      setSeconds(0);
      await reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setUploading(false);
    }
  }

  return (
    <Card title="🎤 錄音分析・背誦測試・AI 口說" subtitle="英文朗讀、國文背課文、口說練習，AI 會比對逐字稿並評分">
      <NovaCostNotice cost={voiceCost} action="AI 口說分析" className="mb-3" />
      <div className="grid gap-3 sm:grid-cols-2">
        <Field label="模式">
          <Select value={mode} onChange={(e) => setMode(e.target.value)}>
            <option value="reading">朗讀評分</option>
            <option value="recite">背誦測試</option>
            <option value="speaking">AI 口說對話</option>
          </Select>
        </Field>
        <Field label="科目">
          <Select value={subject} onChange={(e) => setSubject(e.target.value)}>
            {SUBJECTS.map((s) => (
              <option key={s}>{s}</option>
            ))}
          </Select>
        </Field>
      </div>
      {mode === "speaking" ? (
        <Field label="對話主題" hint="AI 會依這個主題評估內容是否切題；留空則自由口說">
          <Input value={topic} onChange={(e) => setTopic(e.target.value)} placeholder="例如：My weekend、校園生活、未來想做的事" />
        </Field>
      ) : (
        <Field label={mode === "recite" ? "參考文本（要背誦的課文）" : "參考文本（要朗讀的課文）"} required hint="AI 會拿逐字稿與參考文本比對漏字與順序，所以朗讀／背誦必須提供">
          <Textarea value={reference} onChange={(e) => setReference(e.target.value)} placeholder="貼上課文或句子…" className="!min-h-[80px]" />
        </Field>
      )}

      <div className="mt-3 flex flex-wrap items-center gap-2">
        {!recording && !blob && <Button onClick={start}>● 開始錄音</Button>}
        {recording && (
          <>
            <Badge tone="rose">錄音中 {Math.floor(seconds / 60)}:{String(seconds % 60).padStart(2, "0")}</Badge>
            {!paused ? (
              <Button variant="ghost" onClick={() => { recorder.current?.pause(); setPaused(true); if (timer.current) clearInterval(timer.current); }}>
                ⏸ 暫停
              </Button>
            ) : (
              <Button variant="ghost" onClick={() => { recorder.current?.resume(); setPaused(false); timer.current = setInterval(() => setSeconds((s) => s + 1), 1000); }}>
                ▶ 繼續
              </Button>
            )}
            <Button variant="danger" onClick={stop}>
              ■ 結束
            </Button>
          </>
        )}
        {blob && !recording && (
          <>
            {previewUrl && <audio src={previewUrl} controls className="h-9" />}
            <Button loading={uploading} onClick={upload}>
              ✨ 送出 AI 分析
            </Button>
            <Button variant="ghost" onClick={() => { setBlob(null); setPreviewUrl(null); setSeconds(0); }}>
              重錄
            </Button>
          </>
        )}
      </div>

      <div className="mt-4 space-y-2">
        {loading && <Skeleton lines={3} />}
        {error && <ErrorState message={error} onRetry={reload} />}
        {!loading && !data?.records.length && <EmptyState icon="🎙️" title="還沒有錄音紀錄" hint="錄一段英文朗讀，AI 會給你 0-100 分與改善建議。" />}
        {data?.records.map((r) => (
          <div key={r.id} className="glass-soft p-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Badge tone="cyan">{r.mode === "reading" ? "朗讀" : r.mode === "recite" ? "背誦" : "口說"}</Badge>
                <span className="text-xs text-muted">{r.durationSec}s・{r.subject}</span>
              </div>
              {r.analysis && <span className="text-lg font-bold text-[var(--mint-teal)]">{r.analysis.score} / 100</span>}
            </div>
            {r.audioUrl && <audio src={r.audioUrl} controls className="mt-2 h-9 w-full" />}
            {r.transcript?.transcript && (
              <p className="mt-2 rounded-lg bg-[var(--mint-surface-2)] p-2 text-xs text-muted">
                <span className="font-medium text-[var(--text)]">逐字稿：</span>
                {r.transcript.transcript}
              </p>
            )}
            {r.analysis && (
              <div className="mt-2 grid grid-cols-2 gap-2 text-[11px] sm:grid-cols-4">
                <div>流暢度 {r.analysis.fluency}</div>
                <div>正確度 {r.analysis.accuracy}</div>
                <div>完整度 {r.analysis.completeness}</div>
                <div>語速 {r.analysis.pace}</div>
              </div>
            )}
            {r.analysis?.missingWords?.length ? <p className="mt-1 text-[11px] text-[var(--mint-red)]">漏讀：{r.analysis.missingWords.join("、")}</p> : null}
            {r.analysis?.advice && <p className="mt-1 text-xs text-muted">💡 {r.analysis.advice}</p>}
            <div className="mt-2">
              <Button
                size="sm"
                variant="ghost"
                onClick={async () => {
                  await apiDelete(`/voice/${r.id}`);
                  toast.push("success", "已刪除錄音");
                  await reload();
                }}
              >
                刪除
              </Button>
            </div>
          </div>
        ))}
      </div>
    </Card>
  );
}

export function FocusPanel() {
  const toast = useToast();
  const history = useApi<{ sessions: Array<{ id: string; subject: string; minutes: number; reflection: string; completedAt: string }> }>("/focus/history");
  const [target, setTarget] = useState(25);
  const [left, setLeft] = useState(25 * 60);
  const [running, setRunning] = useState(false);
  const [done, setDone] = useState(false);
  const [subject, setSubject] = useState("英文");
  const [reflection, setReflection] = useState("");
  const [saving, setSaving] = useState(false);
  const [timerSessionId, setTimerSessionId] = useState<string | null>(null);

  useEffect(() => {
    if (!running) return;
    const t = setInterval(() => {
      setLeft((v) => {
        if (v <= 1) {
          clearInterval(t);
          setRunning(false);
          setDone(true);
          return 0;
        }
        return v - 1;
      });
    }, 1000);
    return () => clearInterval(t);
  }, [running]);

  const pct = ((target * 60 - left) / (target * 60)) * 100;

  async function startTimer() {
    try {
      const result = await apiPost<{ session: { id: string } }>("/focus/start", { minutes: target });
      setTimerSessionId(result.session.id);
      setDone(false);
      setRunning(true);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function pauseTimer() {
    if (!timerSessionId) return;
    try {
      await apiPost("/focus/pause", { sessionId: timerSessionId });
      setRunning(false);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function resumeTimer() {
    if (!timerSessionId) return;
    try {
      await apiPost("/focus/resume", { sessionId: timerSessionId });
      setRunning(true);
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  async function resetTimer() {
    if (timerSessionId) {
      try {
        await apiPost("/focus/cancel", { sessionId: timerSessionId });
      } catch (err) {
        toast.push("error", errorMessage(err));
        return;
      }
    }
    setTimerSessionId(null);
    setRunning(false);
    setDone(false);
    setLeft(target * 60);
  }

  async function complete() {
    setSaving(true);
    try {
      if (!timerSessionId) throw new Error("請先開始專注計時");
      const res = await apiPost<{ reward: { nova: number; xp: number }; streak: number }>("/focus/complete", {
        sessionId: timerSessionId,
        subject,
        reflection,
      });
      toast.push("success", `專注完成！+${res.reward.nova} Nova・連續 ${res.streak} 天`);
      setDone(false);
      setTimerSessionId(null);
      setReflection("");
      setLeft(target * 60);
      await history.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setSaving(false);
    }
  }

  return (
    <Card title="⏱️ 專注計時器" subtitle="完成後選科目並寫下反思，資料寫入成功才算完成">
      <div className="flex flex-col items-center gap-3 py-2">
        <div className="relative grid h-40 w-40 place-items-center">
          <svg viewBox="0 0 100 100" className="absolute inset-0 -rotate-90">
            <circle cx="50" cy="50" r="45" fill="none" stroke="rgba(255,255,255,0.08)" strokeWidth="7" />
            <circle cx="50" cy="50" r="45" fill="none" stroke="var(--mint-teal)" strokeWidth="7" strokeLinecap="round" strokeDasharray={`${(pct / 100) * 283} 283`} />
          </svg>
          <div className="text-center">
            <p className="text-3xl font-bold tabular-nums">
              {String(Math.floor(left / 60)).padStart(2, "0")}:{String(left % 60).padStart(2, "0")}
            </p>
            <p className="text-[11px] text-muted">{target} 分鐘</p>
          </div>
        </div>

        {!done && (
          <>
            <div className="flex flex-wrap justify-center gap-1.5">
              {[15, 25, 45, 60].map((m) => (
                <button
                  key={m}
                  disabled={Boolean(timerSessionId)}
                  onClick={() => { setTarget(m); setLeft(m * 60); setRunning(false); }}
                  className={`focus-ring rounded-xl border px-3 py-1.5 text-xs ${target === m ? "border-[var(--mint-teal)] bg-[var(--mint-teal)]/15" : "border-[var(--line)]"}`}
                >
                  {m} 分
                </button>
              ))}
              <Input
                type="number"
                disabled={Boolean(timerSessionId)}
                min={1}
                max={300}
                value={target}
                onChange={(e) => {
                  const v = Math.max(1, Math.min(300, Number(e.target.value) || 1));
                  setTarget(v);
                  setLeft(v * 60);
                }}
                className="!w-20 !py-1.5 text-xs"
              />
            </div>
            <div className="flex gap-2">
              {!timerSessionId ? <Button onClick={() => void startTimer()}>▶ 開始</Button> : running ? <Button variant="ghost" onClick={() => void pauseTimer()}>⏸ 暫停</Button> : <Button onClick={() => void resumeTimer()}>▶ 繼續</Button>}
              <Button variant="outline" onClick={() => void resetTimer()}>
                重設
              </Button>
              <Button variant="ghost" onClick={() => { setRunning(false); setDone(true); }}>
                提前完成
              </Button>
            </div>
          </>
        )}

        {done && (
          <div className="w-full max-w-sm space-y-2">
            <Field label="這段時間讀了什麼科目？">
              <Select value={subject} onChange={(e) => setSubject(e.target.value)}>
                {SUBJECTS.map((s) => (
                  <option key={s}>{s}</option>
                ))}
              </Select>
            </Field>
            <Field label="簡短反思">
              <Textarea value={reflection} onChange={(e) => setReflection(e.target.value)} placeholder="今天掌握了什麼？哪裡還卡住？" className="!min-h-[70px]" />
            </Field>
            <Button full loading={saving} onClick={complete}>
              完成並記錄
            </Button>
          </div>
        )}
      </div>

      <div className="mt-3 space-y-1.5">
        {history.data?.sessions.slice(0, 5).map((s) => (
          <div key={s.id} className="glass-soft flex items-center justify-between px-3 py-2 text-xs">
            <span>
              {s.subject}・{s.minutes} 分鐘
            </span>
            <span className="text-muted">{new Date(s.completedAt).toLocaleString("zh-TW")}</span>
          </div>
        ))}
      </div>
    </Card>
  );
}

export function PlanPanel() {
  const toast = useToast();
  const plan = useApi<{ plan: { planDate: string; totalMinutes: number; rationale: string; blocks: Array<{ subject: string; minutes: number; focus: string; done: boolean }> } }>("/plan");
  const tasks = useApi<{ tasks: Array<{ id: string; title: string; done: boolean }>; assignments: Array<{ id: string; title: string; subject: string; dueDate: string; done: boolean }> }>("/tasks");
  const [newTask, setNewTask] = useState("");

  return (
    <div className="space-y-4">
      <Card
        title="🗓️ 今日讀書計畫"
        subtitle={plan.data?.plan.rationale}
        action={
          <Button
            size="sm"
            variant="ghost"
            onClick={async () => {
              await apiPost("/plan/regenerate");
              toast.push("success", "已依最新資料重新計算");
              await plan.reload();
            }}
          >
            重新計算
          </Button>
        }
      >
        {plan.loading && <Skeleton lines={3} />}
        {plan.error && <ErrorState message={plan.error} onRetry={plan.reload} />}
        <div className="space-y-2">
          {plan.data?.plan.blocks.map((b, i) => (
            <label key={`${b.subject}-${i}`} className="glass-soft flex cursor-pointer items-center gap-3 px-3 py-2.5">
              <input
                type="checkbox"
                checked={b.done}
                onChange={async (e) => {
                  await apiPost("/plan/block-done", { index: i, done: e.target.checked });
                  await plan.reload();
                }}
                className="h-4 w-4 accent-[var(--mint-teal)]"
              />
              <div className="min-w-0 flex-1">
                <p className={`text-sm font-medium ${b.done ? "line-through opacity-60" : ""}`}>
                  {b.subject}・{b.minutes} 分鐘
                </p>
                <p className="truncate text-xs text-muted">{b.focus}</p>
              </div>
            </label>
          ))}
        </div>
      </Card>

      <Card title="📋 待辦與作業">
        <div className="flex gap-2">
          <Input value={newTask} onChange={(e) => setNewTask(e.target.value)} placeholder="新增待辦事項…" onKeyDown={async (e) => {
            if (e.key === "Enter" && newTask.trim()) {
              await apiPost("/tasks", { title: newTask.trim() });
              setNewTask("");
              await tasks.reload();
            }
          }} />
          <Button
            onClick={async () => {
              if (!newTask.trim()) return;
              await apiPost("/tasks", { title: newTask.trim() });
              setNewTask("");
              await tasks.reload();
            }}
          >
            新增
          </Button>
        </div>
        <div className="mt-3 space-y-1.5">
          {tasks.data?.tasks.map((t) => (
            <div key={t.id} className="glass-soft flex items-center gap-2 px-3 py-2 text-sm">
              <input
                type="checkbox"
                checked={t.done}
                onChange={async (e) => {
                  await apiPost(`/tasks/${t.id}`, { done: e.target.checked }).catch(async () => {
                    await apiPatch(`/tasks/${t.id}`, { done: e.target.checked });
                  });
                  await tasks.reload();
                }}
                className="accent-[var(--mint-teal)]"
              />
              <span className={`flex-1 ${t.done ? "line-through opacity-60" : ""}`}>{t.title}</span>
              <button
                onClick={async () => {
                  await apiDelete(`/tasks/${t.id}`);
                  await tasks.reload();
                }}
                className="text-xs text-muted hover:text-[var(--mint-red)]"
              >
                刪除
              </button>
            </div>
          ))}
          {!tasks.data?.tasks.length && <EmptyState icon="✅" title="沒有待辦事項" hint="Novi 建議的任務經你確認後也會出現在這裡。" />}
        </div>
      </Card>
    </div>
  );
}


type QuickMemoryItem = { id: string; question: string; answer: string; explanation: string; createdAt: string };

export function QuickMemoryPanel() {
  const toast = useToast();
  const list = useApi<{ items: QuickMemoryItem[] }>("/quick-memory");
  const [title, setTitle] = useState("我的快速背題目");
  const [content, setContent] = useState("");
  const [file, setFile] = useState<File | null>(null);
  const [busy, setBusy] = useState(false);
  const [fileProgress, setFileProgress] = useState<{ value: number; label: string } | null>(null);
  const [drafts, setDrafts] = useState<Record<string, QuickMemoryItem>>({});

  async function createItems() {
    if (!file && content.trim().length < 3) return toast.push("error", "請貼上題目與答案，或選擇檔案");
    setBusy(true);
    setFileProgress({ value: 12, label: "準備分析檔案…" });
    try {
      const form = new FormData();
      form.append("title", title.trim() || "我的快速背題目");
      form.append("content", content);
      if (file) form.append("file", file);
      setFileProgress({ value: 35, label: "上傳並讀取內容…" });
      const res = await apiPost<{ created: number }>("/quick-memory", form);
      setFileProgress({ value: 90, label: "整理成可練習題目…" });
      toast.push("success", `已自動建立 ${res.created} 題快速背題目`);
      setContent("");
      setFile(null);
      await list.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
      setFileProgress(null);
    }
  }

  async function saveItem(item: QuickMemoryItem) {
    const draft = drafts[item.id] ?? item;
    setBusy(true);
    try {
      await apiPatch(`/quick-memory/${item.id}`, { question: draft.question, answer: draft.answer, explanation: draft.explanation });
      toast.push("success", "題目與答案已更新");
      await list.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusy(false);
    }
  }

  return (
    <Card title="✦ 快速背" subtitle="上傳或貼上「題目 → 答案」，系統會自動拆成可練習題目；每一題都能再手動修改。">
      <div className="grid gap-3 lg:grid-cols-[minmax(0,0.9fr)_minmax(0,1.1fr)]">
        <div className="space-y-3 rounded-2xl border border-[var(--line)] bg-white p-3 opacity-100 shadow-inner">
          <Field label="這組題目的名稱"><Input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="例如：段考片語" /></Field>
          <Field label="上傳題目／答案檔案" hint="支援 TXT、CSV、JSON、PDF；文字檔建議每行一題">
            <Input type="file" accept=".txt,.csv,.json,.pdf,text/plain,application/pdf" onChange={(e) => setFile(e.target.files?.[0] ?? null)} className="bg-[var(--mint-surface-2)]" />
          </Field>
          <Field label="或直接貼上內容" hint="格式：題目 → 答案，也支援題目 Tab 答案、題目：答案">
            <Textarea value={content} onChange={(e) => setContent(e.target.value)} rows={7} placeholder={'例：\nWhat is the opposite of hot? → cold\n光合作用的原料 → 二氧化碳和水'} className="bg-[var(--mint-surface-2)]" />
          </Field>
          <Button full loading={busy} onClick={createItems}>自動生成快速背題目</Button>{fileProgress && <div className="rounded-xl bg-[var(--mint-teal)]/5 p-2 text-xs"><div className="flex justify-between"><span>{fileProgress.label}</span><span>{fileProgress.value}%</span></div><Progress value={fileProgress.value} max={100} tone="cyan" /></div>}
        </div>
        <div className="max-h-[620px] space-y-2 overflow-y-auto rounded-2xl border border-[var(--line)] bg-white p-3 opacity-100 shadow-inner">
          {list.loading && <Skeleton lines={5} />}
          {list.error && <ErrorState message={list.error} onRetry={list.reload} />}
          {!list.loading && !list.data?.items.length && <EmptyState icon="✦" title="還沒有快速背題目" hint="左側上傳或貼上題目與答案後，這裡會出現可編輯的題目卡。" />}
          {list.data?.items.map((item) => {
            const draft = drafts[item.id] ?? item;
            return (
              <div key={item.id} className="space-y-2 rounded-xl border border-[var(--line)] bg-[var(--mint-surface-2)] p-3 opacity-100">
                <Input value={draft.question} onChange={(e) => setDrafts((all) => ({ ...all, [item.id]: { ...draft, question: e.target.value } }))} aria-label="快速背題目" />
                <Input value={draft.answer} onChange={(e) => setDrafts((all) => ({ ...all, [item.id]: { ...draft, answer: e.target.value } }))} aria-label="快速背答案" />
                <Textarea value={draft.explanation} onChange={(e) => setDrafts((all) => ({ ...all, [item.id]: { ...draft, explanation: e.target.value } }))} rows={2} placeholder="詳解（選填）" aria-label="快速背詳解" />
                <div className="flex flex-wrap gap-2">
                  <Button size="sm" loading={busy} onClick={() => saveItem(item)}>儲存修改</Button>
                  <Button size="sm" variant="ghost" onClick={async () => { await apiDelete(`/quick-memory/${item.id}`); toast.push("success", "已刪除題目"); await list.reload(); }}>刪除</Button>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </Card>
  );
}


type VisualChild = { title: string; summary?: string; color?: string };
type VisualNode = VisualChild & { children?: VisualChild[] };
type VisualNote = { title: string; central: string; nodes: VisualNode[]; style: "cute" | "handwritten" | "clean" | "doodle" | "sticker"; generatedAt: string };

export function VisualNotesPanel() {
  const toast = useToast();
  const [title, setTitle] = useState("我的學習重點");
  const [sourceText, setSourceText] = useState("");
  const [style, setStyle] = useState<VisualNote["style"]>("cute");
  const [icon, setIcon] = useState<string>(DEFAULT_VISUAL_NOTE_ICON);
  const [visual, setVisual] = useState<VisualNote | null>(null);
  const [artifactId, setArtifactId] = useState<string | null>(null);
  const [jobId, setJobId] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const svgRef = useRef<SVGSVGElement>(null);
  async function generate() {
    if (sourceText.trim().length < 20) return toast.push("error", "請先貼上至少 20 個字的教材或筆記");
    setBusy(true);
    try {
      const result = await apiPost<{ visual?: VisualNote; artifactId?: string; job?: { id: string } }>("/visual-notes/generate", { title, sourceText, style, icon });
      if (result.visual) { setVisual(result.visual); setArtifactId(result.artifactId ?? null); toast.push("success", "AI 已整理成心智圖"); }
      else if (result.job?.id) { setJobId(result.job.id); toast.push("info", "已加入背景工作，完成後會自動顯示心智圖"); }
    } catch (error) { toast.push("error", errorMessage(error)); } finally { setBusy(false); }
  }
  useEffect(() => {
    if (!jobId) return;
    let stopped = false;
    const poll = async () => {
      try {
        const result = await apiGet<{ job: { status: string }; items: Array<{ output: unknown | null; status: string; errorMessage: string }> }>(`/ai/background-jobs/${jobId}`);
        const item = result.items[0];
        if (item?.status === "completed") {
          const output = (item.output ?? {}) as { visual?: VisualNote; artifactId?: string };
          if (output.visual) setVisual(output.visual);
          setArtifactId(output.artifactId ?? null); setJobId(null); toast.push("success", "背景工作完成，心智圖已保存"); return;
        }
        if (["failed", "cancelled"].includes(result.job.status)) { setJobId(null); toast.push("error", item?.errorMessage || "心智圖背景工作失敗"); return; }
        if (!stopped) window.setTimeout(() => void poll(), document.visibilityState === "visible" ? 3000 : 15000);
      } catch (error) { if (!stopped) { setJobId(null); toast.push("error", errorMessage(error)); } }
    };
    void poll();
    return () => { stopped = true; };
  }, [jobId, toast]);
  async function shareVisual() {
    if (!artifactId) return toast.push("info", "心智圖完成保存後才能分享");
    try { const result = await apiPost<{ url: string }>("/shares", { kind: "visual_note", title, artifactId, payload: { style }, visibility: "link" }); toast.push("success", `分享連結已建立：${result.url}`); } catch (error) { toast.push("error", errorMessage(error)); }
  }
  function svgText() {
    if (!svgRef.current) return null;
    return new XMLSerializer().serializeToString(svgRef.current);
  }
  async function embeddedSvg() {
    const text = svgText();
    if (!text) return null;
    // Do NOT embed the 16MB CJK TTF (was 1.03GB/76 requests). Reference
    // system CJK font names; TW devices all ship one, and PNG rasterize
    // uses the viewer's local fonts.
    return text.replace(/<svg([^>]*)>/, `<svg$1><style>text{font-family:'PingFang TC','Microsoft JhengHei','Noto Sans TC',sans-serif}</style>`);
  }
  async function downloadSvg() {
    try { const text = await embeddedSvg(); if (!text) return; const blob = new Blob([text], { type: "image/svg+xml;charset=utf-8" }); const url = URL.createObjectURL(blob); const link = document.createElement("a"); link.href = url; link.download = `${title || "StudyNova-心智圖"}.svg`; link.click(); URL.revokeObjectURL(url); } catch (error) { toast.push("error", errorMessage(error)); }
  }
  async function downloadPng() {
    try {
      const text = await embeddedSvg();
      if (!text) return;
      const image = new Image();
      const url = URL.createObjectURL(new Blob([text], { type: "image/svg+xml;charset=utf-8" }));
      image.onerror = () => { URL.revokeObjectURL(url); toast.push("error", "心智圖 SVG／CJK 字型無法 rasterize，請重新載入後再試"); };
      image.onload = () => {
        try {
          const canvas = document.createElement("canvas");
          canvas.width = 1400;
          canvas.height = 900;
          const context = canvas.getContext("2d");
          if (!context) throw new Error("瀏覽器無法建立 PNG Canvas");
          context.fillStyle = "#fffaf0";
          context.fillRect(0, 0, canvas.width, canvas.height);
          context.drawImage(image, 0, 0, canvas.width, canvas.height);
          const link = document.createElement("a");
          link.href = canvas.toDataURL("image/png");
          link.download = `${title || "StudyNova-心智圖"}.png`;
          link.click();
        } catch (error) {
          toast.push("error", errorMessage(error));
        } finally {
          URL.revokeObjectURL(url);
        }
      };
      image.src = url;
    } catch (error) { toast.push("error", errorMessage(error)); }
  }
  const colors = ["#b8e8ff", "#ffd6e7", "#d9f7be", "#ffe7a8", "#d9d0ff", "#c8f1e8", "#ffd9b8", "#cfe3ff"];
  return <Card title="文 重點視覺化" subtitle="把教材變成清楚的心智圖，加入可愛色彩與手寫感，並可下載保存。">
    <div className="grid gap-4 xl:grid-cols-[minmax(260px,0.75fr)_minmax(0,1.5fr)]">
      <div className="space-y-3"><Input value={title} onChange={(event) => setTitle(event.target.value)} placeholder="心智圖標題" /><Textarea value={sourceText} onChange={(event) => setSourceText(event.target.value)} placeholder="貼上課本、筆記或 AI 對話內容…" className="min-h-52" /><div className="flex flex-wrap items-center gap-2"><Select value={style} onChange={(event) => setStyle(event.target.value as VisualNote["style"])} className="!w-auto"><option value="cute">可愛色彩</option><option value="handwritten">手寫筆記</option><option value="doodle">塗鴉筆記</option><option value="sticker">貼紙卡片</option><option value="clean">清楚簡約</option></Select><div className="flex items-center gap-1 rounded-xl border border-[var(--line)] px-2 py-1"><span className="text-[11px] text-muted">圖示</span>{VISUAL_NOTE_ICONS.map((item) => <button key={item} type="button" aria-label={`選擇${item}圖示`} onClick={() => setIcon(item)} className={`rounded-lg px-1.5 py-0.5 text-base ${icon === item ? "bg-[var(--mint-amber)]/30" : "hover:bg-[var(--mint-surface-2)]"}`}>{item}</button>)}</div><Button onClick={generate} loading={busy}>AI 生成心智圖</Button></div><p className="text-[11px] text-muted">AI 會整理主題、重點與子重點；文字由系統繪製，方便閱讀與匯出。</p></div>
      <div className="min-h-[460px] overflow-auto rounded-2xl border border-[var(--mint-amber)]/30 bg-[#fffaf0] p-2 text-[#24324b]">{visual ? <><svg ref={svgRef} viewBox="0 0 1400 900" className="min-w-[760px] w-full" role="img" aria-label="AI 生成的學習心智圖"><rect width="1400" height="900" rx="36" fill="#fffaf0" /><path d="M700 450 C520 310 420 220 300 170 M700 450 C500 450 370 450 220 450 M700 450 C520 590 420 690 300 740 M700 450 C880 310 980 220 1100 170 M700 450 C900 450 1030 450 1180 450 M700 450 C880 590 980 690 1100 740" fill="none" stroke="#9eb6c9" strokeWidth="7" strokeLinecap="round" strokeDasharray={style === "handwritten" ? "14 12" : undefined} />
        <g><rect x="510" y="365" width="380" height="170" rx="42" fill="#ffe7a8" stroke="#e1b85d" strokeWidth="6" /><text x="700" y="420" textAnchor="middle" fontSize="34">{icon}</text><text x="700" y="465" textAnchor="middle" fontSize="30" fontWeight="800">{visual.central.slice(0, 18)}</text><text x="700" y="505" textAnchor="middle" fontSize="20" fill="#536274">學習重點</text></g>
        {visual.nodes.map((node, index) => { const positions = [[150,100],[70,385],[150,675],[1000,100],[1090,385],[1000,675]]; const [x, y] = positions[index % positions.length]; const color = node.color || colors[index % colors.length]; return <g key={`${node.title}-${index}`}><rect x={x} y={y} width="300" height="130" rx="28" fill={color} stroke="#7890a4" strokeWidth="4" /><text x={x + 150} y={y + 48} textAnchor="middle" fontSize="25" fontWeight="700">{node.title.slice(0, 14)}</text><text x={x + 150} y={y + 82} textAnchor="middle" fontSize="16" fill="#536274">{(node.summary || "重要概念").slice(0, 22)}</text>{(node.children || []).slice(0, 2).map((child, childIndex) => <text key={child.title} x={x + 18} y={y + 107 + childIndex * 17} fontSize="13" fill="#536274">• {child.title.slice(0, 25)}</text>)}</g>; })}</svg><div className="mt-2 flex flex-wrap justify-end gap-2"><Button size="sm" variant="outline" onClick={downloadSvg}>下載 SVG</Button><Button size="sm" onClick={() => void downloadPng()}>下載 PNG</Button></div></> : <div className="flex min-h-[440px] items-center justify-center text-center text-sm text-[#718096]">AI 生成後，心智圖會顯示在這裡<br />適合複習、列印或加入教材。</div>}</div>
    </div>
  </Card>;
}
