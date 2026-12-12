"use client";

import { useEffect, useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiGet, apiPost, useApi } from "@/lib/api";

type Level = { id: "junior" | "senior"; label: string; description: string; count: number; target: number; sourceUrl?: string };
type Word = { id: string; word: string; meaning: string; meanings?: string[]; phrases?: string[]; partOfSpeech: string; phonetic: string; example: string; exampleZh: string; familiarity: number; correctCount: number; wrongCount: number };
type Catalog = { levels: Level[] };
type WordResponse = { level: string; letter: string; count: number; total: number; hasMore: boolean; words: Word[] };
type Suggestion = { word: string; meaning: string; level: string };
type DisplayMode = "overview" | "card";
type StudyMode = "learn" | "zh2en" | "en2zh";

const LETTERS = ["all", ...Array.from({ length: 26 }, (_, index) => String.fromCharCode(65 + index))];

function speak(text: string) {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) return;
  window.speechSynthesis.cancel();
  const voice = new SpeechSynthesisUtterance(text);
  voice.lang = "en-US";
  voice.rate = 0.86;
  window.speechSynthesis.speak(voice);
}

export default function VocabularyOverviewPage() {
  const toast = useToast();
  const catalog = useApi<Catalog>("/vocabulary-overview/catalog");
  const [level, setLevel] = useState<"junior" | "senior">("junior");
  const [letter, setLetter] = useState("all");
  const [searchInput, setSearchInput] = useState("");
  const [search, setSearch] = useState("");
  const [suggestions, setSuggestions] = useState<Suggestion[]>([]);
  const [suggestionsOpen, setSuggestionsOpen] = useState(false);
  const wordsPath = `/vocabulary-overview/${level}?letter=${encodeURIComponent(letter)}${search ? `&search=${encodeURIComponent(search)}` : ""}`;
  const wordsApi = useApi<WordResponse>(wordsPath, [level, letter, search]);
  const [displayMode, setDisplayMode] = useState<DisplayMode>("overview");
  const [studyMode, setStudyMode] = useState<StudyMode>("learn");
  const [index, setIndex] = useState(0);
  const [revealed, setRevealed] = useState(false);
  const [aiWordId, setAiWordId] = useState<string | null>(null);
  const [aiQuestion, setAiQuestion] = useState("");
  const [aiReply, setAiReply] = useState("");
  const [aiBusy, setAiBusy] = useState(false);
  const [loadingMore, setLoadingMore] = useState(false);

  const words = wordsApi.data?.words ?? [];
  const current = words[index % Math.max(words.length, 1)];
  const selectedLevel = catalog.data?.levels.find((item) => item.id === level);

  // Reset the learning card when the selected vocabulary scope changes.
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => { setIndex(0); setRevealed(false); setAiWordId(null); setAiReply(""); }, [level, letter, search]);

  useEffect(() => {
    const query = searchInput.trim();
    if (query.length < 1) {
      // The empty-query branch clears stale server suggestions immediately.
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setSuggestions([]);
      return;
    }
    const timer = window.setTimeout(() => {
      void apiGet<{ suggestions: Suggestion[] }>(`/vocabulary-overview/suggestions?level=${level}&q=${encodeURIComponent(query)}`)
        .then((result) => { setSuggestions(result.suggestions); setSuggestionsOpen(true); })
        .catch(() => setSuggestions([]));
    }, 180);
    return () => window.clearTimeout(timer);
  }, [level, searchInput]);

  const applySearch = (value: string) => { setSearchInput(value); setSearch(value.trim()); setSuggestionsOpen(false); };

  const progressText = useMemo(() => {
    if (!current) return "尚無單字";
    return `${index + 1} / ${words.length}`;
  }, [current, index, words.length]);

  const next = () => { setIndex((value) => (value + 1) % Math.max(words.length, 1)); setRevealed(false); setAiReply(""); };
  const previous = () => { setIndex((value) => (value - 1 + words.length) % Math.max(words.length, 1)); setRevealed(false); setAiReply(""); };
  const loadMore = async () => {
    if (!wordsApi.data?.hasMore || loadingMore) return;
    setLoadingMore(true);
    try {
      const loadedCount = wordsApi.data.words.length;
      const nextPage = await apiGet<WordResponse>(`${wordsPath}&offset=${loadedCount}&limit=120`);
      wordsApi.setData((previous) => {
        if (!previous) return nextPage;
        // Keep the UI idempotent if a browser/cache retry returns an item that
        // is already visible. The backend also uses a stable id tie-breaker.
        const existingIds = new Set(previous.words.map((word) => word.id));
        const appended = nextPage.words.filter((word) => !existingIds.has(word.id));
        return { ...previous, words: [...previous.words, ...appended], count: previous.count + appended.length, hasMore: nextPage.hasMore, total: nextPage.total };
      });
    } finally {
      setLoadingMore(false);
    }
  };

  const askAi = async (word: Word) => {
    setAiBusy(true); setAiWordId(word.id); setAiReply("");
    const question = aiQuestion.trim() || `請用繁體中文解釋「${word.word}」的意思、詞性、常見搭配、記憶方法與一個適合學生的例句。`;
    try {
      const created = await apiPost<{ conversation: { id: string } }>("/ai/conversations", { title: `單字總覽：${word.word}`, mode: "teacher", allowContext: [] });
      const result = await apiPost<{ message: { content: string } }>(`/ai/conversations/${created.conversation.id}/messages`, { content: `${question}\n\n單字：${word.word}\n中文意思：${word.meaning}\n詞性：${word.partOfSpeech || "未標註"}\n例句：${word.example || "無"}`, featureKey: "learning_ai_chat" });
      setAiReply(result.message.content);
    } catch (error) { toast.push("error", error instanceof Error ? error.message : "AI 暫時無法回答"); }
    finally { setAiBusy(false); }
  };

  if (catalog.loading) return <Skeleton lines={8} />;
  if (catalog.error) return <ErrorState message={catalog.error} onRetry={catalog.reload} />;

  return <div className="mx-auto min-w-0 max-w-6xl space-y-5 overflow-hidden pb-8">
    <Card className="overflow-hidden border border-[var(--mint-line)] border-t-[6px] border-t-[var(--mint-teal)] bg-white">
      <div className="flex flex-wrap items-start justify-between gap-4"><div><p className="text-xs font-semibold tracking-[.25em] text-[var(--mint-teal-dark)]">VOCABULARY OVERVIEW</p><h1 className="mt-2 text-2xl font-black text-[#1e293b] sm:text-3xl">單字總覽</h1><p className="mt-2 max-w-2xl text-sm leading-6 text-[#334155]">仿照單字總匯三明治複習，依國中／高中與 A～Z 分類，支援單字卡、總覽、朗讀與 Novi AI 即時解釋。</p></div><div className="flex items-center gap-2"><Badge tone="cyan">{selectedLevel?.label ?? "單字學習"}</Badge><div className="flex rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-1" aria-label="顯示模式"><button type="button" title="總覽模式" aria-label="切換總覽模式" onClick={() => setDisplayMode("overview")} className={`grid h-9 w-9 place-items-center rounded-lg text-base ${displayMode === "overview" ? "bg-[var(--mint-teal-soft)] text-[var(--mint-teal-dark)]" : "text-muted hover:text-[#1e293b]"}`}>▤</button><button type="button" title="單字卡模式" aria-label="切換單字卡模式" onClick={() => setDisplayMode("card")} className={`grid h-9 w-9 place-items-center rounded-lg text-base ${displayMode === "card" ? "bg-[#ede9fe] text-[#6d28d9]" : "text-muted hover:text-[#1e293b]"}`}>▣</button></div></div></div>
      <div className="mt-5"><p className="mb-2 text-xs font-bold text-[var(--mint-teal-dark)]">選擇學段</p><div className="grid grid-cols-2 gap-2">{(catalog.data?.levels ?? []).map((item) => <button key={item.id} type="button" onClick={() => setLevel(item.id)} className={`rounded-xl border px-3 py-3 text-left transition ${level === item.id ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] text-[var(--mint-teal-dark)]" : "border-[var(--mint-line)] bg-white text-muted hover:border-[var(--mint-teal)]"}`}><span className="block text-sm font-black">{item.label}</span><span className="mt-1 block text-[11px]">目前 {item.count.toLocaleString()} / 官方規模約 {item.target.toLocaleString()} 個</span></button>)}</div><p className="mt-2 text-[11px] leading-5 text-muted">高中不是現行官方 7000 單：大考中心 111 學年度版載明約 6,000 詞條；「7000」是舊稱或不同整理版本。<a href="https://www.ceec.edu.tw/xmdoc?xsmsid=0K213553204833715309" target="_blank" rel="noreferrer" className="ml-1 text-[var(--mint-teal-dark)] underline">查看大考中心來源</a><a href="https://cirn.k12ea.gov.tw/TWELVE/List.aspx?fid=11064" target="_blank" rel="noreferrer" className="ml-2 text-[var(--mint-teal-dark)] underline">查看教育部 2000 字來源</a></p></div>
    </Card>

    <Card title="搜尋、選擇字母與學習模式" subtitle="可搜尋英文單字、中文解釋、詞性與例句；切換字母會重新載入該分類的完整單字。">
      <form className="mb-4 flex flex-col gap-2 sm:flex-row" onSubmit={(event) => { event.preventDefault(); applySearch(searchInput); }}>
        <div className="relative min-w-0 flex-1">
          <input value={searchInput} onChange={(event) => { setSearchInput(event.target.value); setSuggestionsOpen(true); }} onFocus={() => { if (suggestions.length) setSuggestionsOpen(true); }} placeholder="搜尋單字、中文意思或例句…" aria-label="搜尋單字" aria-autocomplete="list" className="w-full rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2.5 text-sm text-[#1e293b] outline-none transition placeholder:text-muted focus:border-[var(--mint-teal)]" />
          {suggestionsOpen && suggestions.length > 0 && <div role="listbox" className="absolute inset-x-0 top-full z-20 mt-1 overflow-hidden rounded-xl border border-[var(--mint-line)] bg-white p-1 shadow-[0_8px_24px_rgba(30,41,59,0.12)]">
            {suggestions.map((item) => <button key={`${item.level}:${item.word}`} type="button" role="option" onMouseDown={(event) => event.preventDefault()} onClick={() => applySearch(item.word)} className="flex w-full items-start gap-3 rounded-lg px-3 py-2 text-left transition hover:bg-[var(--mint-bg-soft)]"><span className="font-bold text-[var(--mint-teal-dark)]">{item.word}</span><span className="min-w-0 truncate text-xs text-muted">{item.meaning}</span></button>)}
          </div>}
        </div>
        <div className="flex gap-2">
          <Button type="submit" variant="outline">搜尋</Button>
          {search && <Button type="button" variant="ghost" onClick={() => { setSearchInput(""); setSearch(""); setSuggestions([]); setSuggestionsOpen(false); }}>清除</Button>}
        </div>
      </form>
      <div className="flex flex-wrap gap-1.5">{LETTERS.map((item) => <button key={item} type="button" onClick={() => setLetter(item)} className={`min-w-9 rounded-lg border px-2.5 py-2 text-xs font-bold transition ${letter === item ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] text-[var(--mint-teal-dark)]" : "border-[var(--mint-line)] bg-white text-muted hover:border-[var(--mint-teal)]"}`}>{item === "all" ? "全部" : item}</button>)}</div>
      {displayMode === "card" && <div className="mt-4 flex flex-wrap gap-2">{([ ["learn", "學習卡"], ["zh2en", "中翻英"], ["en2zh", "英翻中"] ] as const).map(([key, label]) => <Button key={key} size="sm" variant={studyMode === key ? "gold" : "ghost"} onClick={() => { setStudyMode(key); setRevealed(false); }}>{label}</Button>)}</div>}
    </Card>

    {wordsApi.loading && <div className="rounded-2xl border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-soft)] p-4 text-sm text-[var(--mint-teal-dark)]" role="status" aria-live="polite">正在載入{letter === "all" ? "全部" : `字母 ${letter}`} 單字…</div>}
    {wordsApi.error && <ErrorState message={wordsApi.error} onRetry={wordsApi.reload} />}
    {wordsApi.data && !words.length && <EmptyState icon="⌁" title={search ? `找不到「${search}」` : `${letter === "all" ? "這個程度" : `字母 ${letter}`} 尚無單字`} hint="請調整搜尋文字、切換字母，或選擇其他程度。" />}

    {current && displayMode === "overview" && <Card title={`總覽・共 ${wordsApi.data?.total?.toLocaleString() ?? words.length} 個單字`} subtitle="採分頁載入以提升手機速度；每張卡片都可以朗讀、查看例句並詢問 Novi AI。"><div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">{words.map((word) => <article key={word.id} className="rounded-2xl border border-[var(--mint-line)] bg-white p-4 transition hover:border-[var(--mint-teal)]"><div className="flex items-start gap-3"><div className="min-w-0 flex-1"><h2 className="break-words text-lg font-black text-[var(--mint-teal-dark)]">{word.word}</h2>{word.phonetic && <p className="text-xs text-muted">{word.phonetic}</p>}<p className="mt-1 text-sm font-semibold text-[#92400e]">{word.meaning}</p>{word.partOfSpeech && <p className="mt-1 text-xs text-muted">{word.partOfSpeech}</p>}</div><button type="button" title={`朗讀 ${word.word}`} aria-label={`朗讀 ${word.word}`} onClick={() => speak(word.word)} className="rounded-lg border border-[var(--mint-teal)]/40 px-2 py-1.5 text-[var(--mint-teal-dark)] hover:bg-[var(--mint-teal-soft)]">◉</button></div>{word.example && <div className="mt-3 rounded-xl bg-[#f7f9fc] p-2 text-xs leading-5"><p>{word.example}</p>{word.exampleZh && <p className="text-muted">{word.exampleZh}</p>}<button type="button" onClick={() => speak(word.example)} className="mt-1 text-[var(--mint-teal-dark)] hover:underline">朗讀例句</button></div>}<button type="button" onClick={() => { setAiWordId(word.id); setAiQuestion(""); setAiReply(""); }} className="mt-3 rounded-lg border border-[#c4b5fd] px-2.5 py-1.5 text-xs text-[#6d28d9] hover:bg-[#ede9fe]">詢問這個單字的 AI</button>{aiWordId === word.id && <div className="mt-3 rounded-xl border border-[#c4b5fd] bg-[#ede9fe] p-3"><textarea value={aiQuestion} onChange={(event) => setAiQuestion(event.target.value)} rows={2} placeholder="例如：如何記憶？和相似字有什麼不同？" className="w-full rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] p-2 text-xs outline-none" /><Button size="sm" className="mt-2" loading={aiBusy} onClick={() => void askAi(word)}>詢問 Novi</Button>{aiReply && <p className="mt-2 whitespace-pre-wrap text-xs leading-5 text-[#6d28d9]">{aiReply}</p>}</div>}</article>)}</div>{wordsApi.data?.hasMore && <div className="mt-5 flex justify-center"><Button variant="outline" loading={loadingMore} onClick={() => void loadMore()}>載入更多單字</Button></div>}</Card>}

    {current && displayMode === "card" && <Card title={`${progressText}・${current.word}`} subtitle="點擊卡片翻面；每個單字都可朗讀或交給 AI 解釋。"><div className="flex justify-end"><button type="button" onClick={() => speak(current.word)} className="rounded-xl border border-[var(--mint-teal)]/40 px-3 py-2 text-xs text-[var(--mint-teal-dark)] hover:bg-[var(--mint-teal-soft)]">◉ 朗讀單字</button></div><button type="button" onClick={() => setRevealed((value) => !value)} className="mt-3 w-full rounded-[2rem] border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-softer)] p-7 text-left sm:p-10"><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">{studyMode === "zh2en" ? "中文提示" : "ENGLISH WORD"}</p><p className="mt-4 break-words text-3xl font-black text-[#1e293b] sm:text-5xl">{studyMode === "zh2en" ? current.meaning : current.word}</p><p className="mt-3 text-sm text-muted">{current.phonetic} {current.partOfSpeech && `・${current.partOfSpeech}`}</p>{(revealed || studyMode === "learn") && <div className="mt-8 border-t border-[#e2e8f0] pt-5"><p className="text-2xl font-black text-[#92400e]">{studyMode === "zh2en" ? current.word : current.meaning}</p>{current.example && <p className="mt-3 text-sm leading-7 text-muted">{current.example}{current.exampleZh && `（${current.exampleZh}）`}</p>}</div>}</button>{(studyMode === "zh2en" || studyMode === "en2zh") && <p className="mt-3 text-xs text-muted">切換至總覽可直接查看完整例句與 AI 助教。</p>}<div className="mt-5 flex justify-between gap-2"><Button variant="ghost" onClick={previous}>上一個</Button><Button onClick={next}>下一個</Button></div><div className="mt-5 rounded-2xl border border-[#c4b5fd] bg-[#ede9fe] p-3"><div className="flex flex-wrap items-center justify-between gap-2"><p className="text-sm font-semibold text-[#6d28d9]">即時 AI 助教</p><Button size="sm" variant="outline" loading={aiBusy && aiWordId === current.id} onClick={() => void askAi(current)}>快速詢問</Button></div><input value={aiQuestion} onChange={(event) => setAiQuestion(event.target.value)} onKeyDown={(event) => { if (event.key === "Enter") void askAi(current); }} placeholder="例如：如何記憶、常見搭配、和相似字差異" className="mt-2 w-full rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] px-3 py-2 text-xs outline-none" />{aiReply && aiWordId === current.id && <p className="mt-3 whitespace-pre-wrap text-xs leading-5 text-[#6d28d9]">{aiReply}</p>}</div></Card>}
  </div>;
}
