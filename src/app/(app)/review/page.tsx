"use client";

import Link from "next/link";
import { useEffect, useMemo, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Progress, Skeleton, useToast } from "@/components/ui";
import { apiGet, apiPost, useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";
import {
  buildReviewCard,
  nextReviewLabel,
  reviewRatingPayload,
  REVIEW_RATINGS,
  REVIEW_RATING_KEYS,
  type ExamVocabLookup,
  type KnowledgeNodeLookup,
  type ReviewCardContent,
  type ReviewDueItem,
  type ReviewLookups,
  type VocabLookup,
  type WrongQuestionLookup,
} from "@/lib/review-cards";
import type { ReviewRating } from "@/server/review-scheduler";

type DueResponse = { items: ReviewDueItem[]; count: number };
type ExamVocabDetail = { set: { id: string; title: string }; items: Array<{ id: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; phrase: string; phraseMeaning: string; example: string; exampleZh: string }> };
type WordsAllResponse = { words: Array<{ id: string; word: string; meaning: string; partOfSpeech: string; example: string; exampleZh: string }> };
type MyVocabResponse = { items: Array<{ id: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; example: string; exampleZh: string }> };
type WrongResponse = { items: Array<{ id: string; subject: string; mastery: number; question: { stem: string; options: string[]; answer: string[]; explanation: string } }> };
type GraphResponse = { nodes: Array<{ id: string; title: string; description: string; subject: string }> };
type RatedItem = { rating: ReviewRating; dueAt: string | null };

const EMPTY_ITEMS: ReviewDueItem[] = [];

function metadataString(metadata: Record<string, unknown>, key: string): string {
  const value = metadata[key];
  return typeof value === "string" ? value : "";
}

/**
 * Resolve display content for the due queue from the existing read
 * endpoints. No new API: exam sets come from their detail endpoint, daily
 * words from a word search, my-vocabulary / wrong questions / knowledge
 * nodes from their list endpoints. Anything unresolvable still renders from
 * the item's stored metadata (see buildReviewCard), so every card stays
 * rateable and the FSRS schedule keeps moving.
 */
async function resolveLookups(items: ReviewDueItem[]): Promise<ReviewLookups> {
  const vocabById = new Map<string, VocabLookup>();
  const examVocabById = new Map<string, ExamVocabLookup>();
  const wrongById = new Map<string, WrongQuestionLookup>();
  const nodeById = new Map<string, KnowledgeNodeLookup>();
  const jobs: Array<Promise<void>> = [];

  const examSetIds = [...new Set(items.filter((item) => item.contentType === "exam_vocabulary").map((item) => metadataString(item.metadata, "setId")).filter(Boolean))];
  for (const setId of examSetIds) {
    jobs.push(apiGet<ExamVocabDetail>(`/exam-vocabulary/${setId}`).then((detail) => {
      for (const word of detail.items) examVocabById.set(word.id, { ...word, setTitle: detail.set.title });
    }).catch(() => undefined));
  }

  const dailyWords = [...new Set(items.filter((item) => item.contentType === "vocabulary" && !item.metadata.packageId).map((item) => metadataString(item.metadata, "word")).filter(Boolean))];
  for (const word of dailyWords) {
    jobs.push(apiGet<WordsAllResponse>(`/words/all?q=${encodeURIComponent(word)}&limit=5`).then((result) => {
      const found = result.words.find((entry) => entry.word.toLocaleLowerCase("en-US") === word.toLocaleLowerCase("en-US"));
      if (found) vocabById.set(found.id, { ...found, phonetic: "" });
    }).catch(() => undefined));
  }

  if (items.some((item) => item.contentType === "vocabulary" && item.metadata.packageId)) {
    jobs.push(apiGet<MyVocabResponse>("/my-vocabulary?limit=100").then((result) => {
      for (const entry of result.items) vocabById.set(entry.id, entry);
    }).catch(() => undefined));
  }

  if (items.some((item) => item.contentType === "wrong_question")) {
    jobs.push(apiGet<WrongResponse>("/wrong-questions?limit=50").then((result) => {
      for (const entry of result.items) {
        wrongById.set(entry.id, { stem: entry.question.stem, options: entry.question.options ?? [], answer: entry.question.answer ?? [], explanation: entry.question.explanation ?? "", subject: entry.subject, mastery: entry.mastery });
      }
    }).catch(() => undefined));
  }

  if (items.some((item) => item.contentType === "knowledge_point")) {
    jobs.push(apiGet<GraphResponse>("/knowledge/graph").then((result) => {
      for (const node of result.nodes) nodeById.set(node.id, node);
    }).catch(() => undefined));
  }

  await Promise.all(jobs);
  return { vocabById, examVocabById, wrongById, nodeById };
}

export default function ReviewPage() {
  const toast = useToast();
  const due = useApi<DueResponse>("/review/due?limit=30");
  const [lookups, setLookups] = useState<ReviewLookups | null>(null);
  const [index, setIndex] = useState(0);
  const [revealed, setRevealed] = useState(false);
  const [busy, setBusy] = useState(false);
  const [rated, setRated] = useState<RatedItem[]>([]);
  const [lastFeedback, setLastFeedback] = useState<string | null>(null);
  const shownAtRef = useRef(0);
  const resolvedKeyRef = useRef("");

  const items = due.data?.items ?? EMPTY_ITEMS;
  const total = items.length;
  const current = items[Math.min(index, Math.max(total - 1, 0))];
  const finished = total > 0 && rated.length >= total;

  const cards = useMemo<ReviewCardContent[]>(
    () => (lookups ? items.map((item) => buildReviewCard(item, lookups)) : []),
    [items, lookups],
  );
  const currentCard = cards[Math.min(index, Math.max(cards.length - 1, 0))];

  useEffect(() => {
    if (!due.data || due.data.items.length === 0) return;
    const key = due.data.items.map((item) => item.id).sort().join("|");
    if (resolvedKeyRef.current === key) return;
    resolvedKeyRef.current = key;
    let cancelled = false;
    void resolveLookups(due.data.items).then((resolved) => { if (!cancelled) setLookups(resolved); });
    return () => { cancelled = true; };
  }, [due.data]);

  useEffect(() => {
    shownAtRef.current = Date.now();
  }, [index]);

  const rate = async (rating: ReviewRating) => {
    if (!current || busy || !revealed || finished) return;
    setBusy(true);
    try {
      const result = await apiPost<{ item: { dueAt: string | null } }>(
        `/review/items/${current.id}/review`,
        reviewRatingPayload(rating, Date.now() - shownAtRef.current),
      );
      const nextDue = result.item?.dueAt ?? null;
      setRated((prev) => [...prev, { rating, dueAt: nextDue }]);
      setLastFeedback(`已記錄「${REVIEW_RATINGS.find((option) => option.rating === rating)?.label ?? rating}」・${nextReviewLabel(nextDue)}${nextDue ? `（${formatTaipeiDateTime(nextDue)}）` : ""}`);
      setRevealed(false);
      setIndex((value) => value + 1);
    } catch {
      toast.push("error", "評分儲存失敗，請檢查網路後再試一次");
    } finally {
      setBusy(false);
    }
  };

  useEffect(() => {
    if (!revealed || !current || finished) return;
    const onKey = (event: KeyboardEvent) => {
      const rating = REVIEW_RATING_KEYS[event.key];
      if (rating) { event.preventDefault(); void rate(rating); }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [revealed, current, finished, busy]);

  if (due.loading) return <Skeleton lines={8} />;
  if (due.error) return <ErrorState message={due.error} onRetry={() => void due.reload()} />;
  if (total === 0) {
    return (
      <div className="mx-auto max-w-3xl pb-8">
        <EmptyState
          icon="✓"
          title="今天沒有到期的複習"
          hint="所有排程項目都還沒到期。去學點新東西，FSRS 會在遺忘之前把它排進來。"
          action={<Link href="/dashboard"><Button>回首頁</Button></Link>}
        />
      </div>
    );
  }

  if (finished) {
    const againCount = rated.filter((entry) => entry.rating === "again").length;
    return (
      <div className="mx-auto max-w-3xl space-y-5 pb-8">
        <Card title="今日複習完成！" subtitle={`共完成 ${rated.length} 張卡片，FSRS 已依你的自評排好下一次複習。`}>
          <div className="grid grid-cols-2 gap-2 text-center text-xs sm:grid-cols-4">
            {REVIEW_RATINGS.map((option) => (
              <div key={option.rating} className="glass-soft rounded-xl p-3">
                <p className="text-muted">{option.label}</p>
                <p className="mt-1 text-lg font-bold">{rated.filter((entry) => entry.rating === option.rating).length}</p>
              </div>
            ))}
          </div>
          {againCount > 0 && <p className="mt-3 rounded-xl bg-rose-400/10 p-3 text-sm text-[#d33131]">有 {againCount} 張還沒記住，已經排到最前面，下次會優先出現。</p>}
          <div className="mt-4 flex flex-wrap gap-2">
            <Button onClick={() => { resolvedKeyRef.current = ""; setRated([]); setIndex(0); setLastFeedback(null); void due.reload(); }}>再載入到期項目</Button>
            <Link href="/dashboard"><Button variant="ghost">回首頁</Button></Link>
          </div>
        </Card>
      </div>
    );
  }

  if (!lookups || !current || !currentCard) return <Skeleton lines={8} />;

  return (
    <div className="mx-auto min-w-0 max-w-3xl space-y-5 overflow-hidden pb-8">
      <Card title="今日複習" subtitle="先回想，再翻面查看答案，然後誠實自評——FSRS 會依你的評分決定下次出現的時間。">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <span className="text-xs text-muted">第 {Math.min(index + 1, total)} / {total} 張・已完成 {rated.length} 張</span>
          <Badge tone="cyan">{currentCard.kindLabel}</Badge>
        </div>
        <Progress value={rated.length} max={total} tone="cyan" />
        {lastFeedback && <p className="mt-2 text-xs text-[#2f7a00]">{lastFeedback}</p>}
      </Card>

      <Card title={currentCard.context || currentCard.kindLabel} subtitle={`複習次數 ${current.reps} 次・上次評分 ${current.lastRating || "尚未評分"}`}>
        <button
          type="button"
          onClick={() => setRevealed((value) => !value)}
          className="w-full min-w-0 rounded-[2rem] border border-cyan-300/30 bg-[radial-gradient(circle_at_18%_0%,rgba(112,224,255,.35),transparent_38%),linear-gradient(145deg,#315b8a,#273b70)] p-7 text-left shadow-[0_18px_70px_rgba(0,0,0,.28)] transition hover:border-cyan-200/70 sm:p-10"
        >
          <p className="text-xs font-bold tracking-[.22em] text-[#0b6fa4]">{revealed ? "答案" : "題目・點一下翻面"}</p>
          <p className="mt-4 break-words whitespace-pre-wrap text-2xl font-black tracking-wide text-white sm:text-4xl">{currentCard.front}</p>
          {currentCard.frontSub && <p className="mt-3 break-words whitespace-pre-wrap text-sm text-muted">{currentCard.frontSub}</p>}
          {revealed && (
            <div className="mt-8 border-t border-[#e2e8f0] pt-5">
              <p className="break-words whitespace-pre-wrap text-xl font-black text-[#92400e]">{currentCard.back}</p>
              {currentCard.backLines.map((line) => (
                <p key={line} className="mt-3 break-words text-sm leading-7 text-muted">{line}</p>
              ))}
            </div>
          )}
          {!revealed && <p className="mt-8 text-xs text-muted">先在心裡說出答案，再點卡片確認。</p>}
        </button>

        {revealed ? (
          <div className="mt-4">
            <p className="text-sm font-semibold">你記得的程度？</p>
            <div className="mt-2 grid grid-cols-2 gap-2 sm:grid-cols-4">
              {REVIEW_RATINGS.map((option, position) => (
                <button
                  key={option.rating}
                  type="button"
                  disabled={busy}
                  onClick={() => void rate(option.rating)}
                  className={`rounded-xl border px-3 py-3 text-left transition disabled:opacity-50 ${option.tone}`}
                >
                  <span className="block text-sm font-bold">{option.label}<span className="ml-1 text-[10px] opacity-60">({position + 1})</span></span>
                  <span className="mt-1 block text-[11px] leading-4 opacity-80">{option.hint}</span>
                </button>
              ))}
            </div>
            <p className="mt-2 text-xs text-muted">也可以按鍵盤 1–4 快速評分。</p>
          </div>
        ) : (
          <Button className="mt-4" full onClick={() => setRevealed(true)}>看答案</Button>
        )}
      </Card>

      <p className="text-center text-xs text-muted">評分會即時寫入 FSRS 排程；關掉頁面也不會遺失進度。</p>
    </div>
  );
}
