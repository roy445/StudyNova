"use client";
import { Suspense, useEffect, useMemo, useRef, useState, type CSSProperties, type ReactNode } from "react";
import { MarqueeText } from "@/components/MarqueeText";
import { Button, Card, EmptyState, ErrorState, Modal, Select, Skeleton, useToast } from "@/components/ui";
import { apiPost, clientVersionHeaders, useApi } from "@/lib/api";
import { buildClozeQuestion, buildClozeQuestions, CLOZE_BLANK, examDurationSec, formatExamCountdown, mistakeItemIds, remainingSeconds, scoreExam, sortVocabItemsByDue, type ClozeQuestion, type VocabReviewProgress } from "@/lib/vocab-review";
import { useRouter, useSearchParams } from "next/navigation";
import { ExamVocabularyFlashcard } from "@/components/ExamVocabularyFlashcard";
import { NoviAvatar } from "@/components/brand";
import { flashcardFaces, resolveReviewSetId } from "@/lib/exam-vocabulary-review";

type Catalog = { enabled: boolean; totalItems: number; sets: Array<{ id: string; title: string; description: string; examLabel: string; itemCount: number; unitCount: number }> };
type Item = { id: string; unitId: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; phrase: string; phraseMeaning: string; example: string; exampleZh: string; metadata?: { importantInfo?: string } };
type Detail = { set: Catalog["sets"][number]; units: Array<{ id: string; title: string; description: string }>; items: Item[] };
type Mode = "cards" | "memory" | "zh2en" | "en2zh" | "learn" | "cloze" | "mistakes" | "exam";
type ViewMode = "flashcard" | "overview";
type Progress = { progress: Record<string, VocabReviewProgress>; dueCount: number };

const LEARN_MAX_ITEMS = 20;
const EXAM_SIZES = [10, 20, 30] as const;
// B 三明治疊層式：每集卡片底邊的「餡料層」顏色，依序循環。
const LAYER_COLORS = ["#fde68a", "#a7e8d8", "#fbcfe8", "#bfdbfe", "#ddd6fe", "#fed7aa"] as const;

type LearnStep = { kind: "recall" | "cloze"; item: Item; question?: ClozeQuestion };
type ExamAnswer = { question: ClozeQuestion; picked: string; correct: boolean };
type ExamResult = { score: number; correct: number; total: number; durationSec: number; saved: boolean; attemptId?: string };
type ExamState = { phase: "setup" | "running" | "done"; size: number; setId: string; questions: ClozeQuestion[]; qIndex: number; picked: string | null; answers: ExamAnswer[]; startedAtMs: number; deadlineMs: number; remaining: number; result: ExamResult | null; saving: boolean };

function ClozeSentence({ sentence }: { sentence: string }) {
  const parts = sentence.split(CLOZE_BLANK);
  return <p className="mt-3 break-words text-xl font-bold leading-9 text-[#1e293b]">{parts.map((part, index) => <span key={index}>{part}{index < parts.length - 1 && <span className="mx-1 inline-block min-w-14 rounded-md border-b-2 border-dashed border-[var(--mint-sky-dark)] px-2 text-center text-[var(--mint-teal-dark)]">______</span>}</span>)}</p>;
}

function ClozePanel({ question, positionLabel, picked, onPick, footer }: { question: ClozeQuestion; positionLabel: string; picked: string | null; onPick: (option: string) => void; footer?: ReactNode }) {
  const answered = picked !== null;
  return <div>
    <p className="text-xs text-muted">{positionLabel}・克漏字：選出最適合填入空格的單字</p>
    <ClozeSentence sentence={question.sentence} />
    {question.sentenceZh && <p className="mt-2 text-sm text-muted">（{question.sentenceZh}）</p>}
    <div className="mt-4 grid gap-2 sm:grid-cols-2">{question.options.map((option) => {
      const isAnswer = option === question.answer;
      const isPicked = option === picked;
      const className = answered && isAnswer ? "border-emerald-300/70 bg-emerald-300/15 text-[var(--mint-teal-dark)]" : answered && isPicked ? "border-red-300/70 bg-red-300/10 text-[#b3261e]" : answered ? "border-[var(--mint-line)] opacity-50" : "border-[var(--mint-line)] hover:border-[var(--mint-teal)]";
      return <button key={option} disabled={answered} onClick={() => onPick(option)} className={`rounded-xl border px-3 py-3 text-left text-sm font-semibold transition ${className}`}>{option}{answered && isAnswer ? " ✓" : ""}{answered && isPicked && !isAnswer ? " ✗" : ""}</button>;
    })}</div>
    {answered && <div className="mt-4 rounded-xl bg-[#f7f9fc] p-3 text-sm leading-6"><p><span className="font-black text-[#92400e]">{question.word}</span><span className="text-muted"> — {question.meaning}</span></p><p className={picked === question.answer ? "text-[var(--mint-teal-dark)]" : "text-[#92400e]"}>{picked === question.answer ? "答對了！" : `正確答案：${question.answer}`}</p></div>}
    {footer}
  </div>;
}

function speak(text: string, onDone?: () => void) {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) { onDone?.(); return; }
  window.speechSynthesis.cancel();
  const voice = new SpeechSynthesisUtterance(text); voice.lang = "en-US"; voice.rate = 0.86;
  voice.onend = () => onDone?.(); voice.onerror = () => onDone?.();
  window.speechSynthesis.speak(voice);
}

function SpeakerIcon({ playing }: { playing: boolean }) {
  return <svg width="18" height="18" viewBox="0 0 24 24" fill="none" aria-hidden="true" className="shrink-0">
    <path d="M4 9.5v5h3.5L12 18.5v-13L7.5 9.5H4Z" fill="currentColor" />
    <path d="M15.5 9.2a4 4 0 0 1 0 5.6" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" className={playing ? "animate-pulse" : "opacity-45"} />
    <path d="M18.2 6.8a7.4 7.4 0 0 1 0 10.4" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" className={playing ? "animate-pulse [animation-delay:160ms]" : "opacity-25"} />
  </svg>;
}

function SpeakButton({ word, speaking, onSpeak, withLabel = false }: { word: string; speaking: boolean; onSpeak: () => void; withLabel?: boolean }) {
  return <button type="button" title={`朗讀 ${word}`} aria-label={`朗讀 ${word}`} aria-pressed={speaking} onClick={onSpeak} className={`inline-flex h-10 items-center justify-center gap-1.5 rounded-full border-[1.5px] text-[13px] font-extrabold transition active:scale-95 ${withLabel ? "px-4" : "w-10"} ${speaking ? "border-[#0e9f8a] bg-[#0e9f8a] text-white shadow-[0_4px_14px_rgba(14,159,138,.35)]" : "border-[#bfe6dc] bg-[#effaf6] text-[#0b7a6b] hover:border-[#0e9f8a] hover:bg-[#d9f2ee]"}`}>
    <SpeakerIcon playing={speaking} />{withLabel && (speaking ? "朗讀中…" : "朗讀")}
  </button>;
}

function LockIcon({ locked }: { locked: boolean }) {
  return <svg width="16" height="16" viewBox="0 0 24 24" fill="none" aria-hidden="true" className="shrink-0">
    <rect x="5" y="10.5" width="14" height="9.5" rx="2.5" fill="currentColor" />
    <path d={locked ? "M8 10.5V8a4 4 0 0 1 8 0v2.5" : "M8 10.5V8a4 4 0 0 1 7.8-1.3"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" />
    <circle cx="12" cy="15.2" r="1.7" fill={locked ? "#422006" : "#ffffff"} />
  </svg>;
}

function ExamVocabularyPageContent() {
  const toast = useToast(); const catalog = useApi<Catalog>("/exam-vocabulary/catalog"); const router = useRouter(); const searchParams = useSearchParams(); const requestedSet = searchParams.get("set");
  const [selectedSet, setSelectedSet] = useState(""); const detail = useApi<Detail>(selectedSet ? `/exam-vocabulary/${selectedSet}` : null, [selectedSet]);
  const progress = useApi<Progress>(selectedSet ? `/exam-vocabulary/${selectedSet}/progress` : null, [selectedSet]);
  const [unit, setUnit] = useState("all"); const unitScrollRef = useRef<HTMLDivElement>(null); const [unitScrollRatio, setUnitScrollRatio] = useState(0); const [unitScrollable, setUnitScrollable] = useState(false); const syncUnitSlider = () => { const el = unitScrollRef.current; if (!el) return; const max = el.scrollWidth - el.clientWidth; setUnitScrollable(max > 4); setUnitScrollRatio(max > 0 ? el.scrollLeft / max : 0); }; const [mode, setMode] = useState<Mode>("cards"); const [view, setView] = useState<ViewMode>("flashcard");
  const [index, setIndex] = useState(0); const [revealed, setRevealed] = useState(false); const [locked, setLocked] = useState(false); const [speakingWord, setSpeakingWord] = useState<string | null>(null); const speakWord = (word: string) => { setSpeakingWord(word); speak(word, () => setSpeakingWord((prev) => (prev === word ? null : prev))); }; const [answer, setAnswer] = useState(""); const [feedback, setFeedback] = useState<string | null>(null); const [reviewProgress, setReviewProgress] = useState<{ fetched: Progress | null; map: Progress["progress"] }>({ fetched: null, map: {} }); const [session, setSession] = useState<{ key: string; ids: string[]; progressLoaded: boolean; answered: number }>({ key: "", ids: [], progressLoaded: false, answered: 0 });
  const [pdfBusy, setPdfBusy] = useState(false); const [tipOpen, setTipOpen] = useState(false); const [aiItemId, setAiItemId] = useState<string | null>(null); const [aiReply, setAiReply] = useState(""); const [aiQuestion, setAiQuestion] = useState(""); const [aiBusy, setAiBusy] = useState(false);
  const [sessionWrong, setSessionWrong] = useState<string[]>([]);
  const [cloze, setCloze] = useState<{ key: string; questions: ClozeQuestion[]; index: number; picked: string | null; correctCount: number; finished: boolean }>({ key: "", questions: [], index: 0, picked: null, correctCount: 0, finished: false });
  const [learn, setLearn] = useState<{ key: string; steps: LearnStep[]; index: number; picked: string | null }>({ key: "", steps: [], index: 0, picked: null });
  const [exam, setExam] = useState<ExamState>({ phase: "setup", size: 10, setId: "", questions: [], qIndex: 0, picked: null, answers: [], startedAtMs: 0, deadlineMs: 0, remaining: 0, result: null, saving: false });
  const examRef = useRef(exam);
  const submitGuardRef = useRef(false);
  const learnLockRef = useRef(false);
  const submitExamRef = useRef<() => Promise<void>>(async () => undefined);
  const timersRef = useRef<number[]>([]);
  // Merge freshly fetched FSRS progress into the local map (server values win;
  // optimistic entries recorded after an answer survive a stale refetch).
  // Render-time adjustment (React docs pattern): no setState-in-effect.
  if (progress.data && progress.data !== reviewProgress.fetched) { const fetched = progress.data; setReviewProgress({ fetched, map: { ...reviewProgress.map, ...fetched.progress } }); }
  // 深連結 ?set=：目錄載入後，只有真實存在的單字集才自動選取；選取後就不再覆寫使用者自己點選的單字集。
  // Render-time adjustment（React docs pattern）：與上方 progress 合併同一寫法，避免 effect 內同步 setState。
  if (!selectedSet && catalog.data) { const matched = resolveReviewSetId(requestedSet, catalog.data.sets); if (matched) setSelectedSet(matched); }
  const progressMap = reviewProgress.map;
  const sessionKey = `${selectedSet}|${unit}`;
  useEffect(() => { document.querySelector(`[data-unit-option="${unit}"]`)?.scrollIntoView({ behavior: "smooth", inline: "nearest", block: "nearest" }); }, [unit, selectedSet]);
  useEffect(() => { const frame = window.requestAnimationFrame(syncUnitSlider); window.addEventListener("resize", syncUnitSlider); return () => { window.cancelAnimationFrame(frame); window.removeEventListener("resize", syncUnitSlider); }; }, [detail.data, selectedSet]);
  const unitOptions = detail.data ? [{ id: "all", title: "全部單元", count: detail.data.items.length }, ...detail.data.units.map((item) => ({ id: item.id, title: item.title, count: detail.data!.items.filter((word) => word.unitId === item.id).length }))] : [];
  const sessionItems = (detail.data?.items ?? []).filter((item) => unit === "all" || item.unitId === unit);
  if (session.key !== sessionKey) { setSession({ key: sessionKey, ids: sortVocabItemsByDue(sessionItems, progressMap).map((item) => item.id), progressLoaded: Boolean(progress.data), answered: 0 }); } else if (progress.data && !session.progressLoaded && session.answered === 0) { setSession({ ...session, ids: sortVocabItemsByDue(sessionItems, progressMap).map((item) => item.id), progressLoaded: true }); }
  const items = useMemo(() => { const filtered = (detail.data?.items ?? []).filter((item) => unit === "all" || item.unitId === unit); if (!session.ids.length) return filtered; const byId = new Map(filtered.map((item) => [item.id, item])); const ordered = session.ids.map((id) => byId.get(id)).filter((item): item is Item => Boolean(item)); const seen = new Set(ordered.map((item) => item.id)); return [...ordered, ...filtered.filter((item) => !seen.has(item.id))]; }, [detail.data, unit, session.ids]);
  const current = items[index % Math.max(items.length, 1)];
  // Cloze / mistakes queues are built once per mode + set + unit snapshot so
  // answering (which updates progress) never reshuffles the queue mid-drill.
  // Mistakes also rebuilds once the persisted progress finishes loading, so
  // the server-side wrong list is picked up even if it arrived late.
  const practiceKey = `${selectedSet}|${unit}|${items.length}`;
  const clozeKey = `${mode}|${practiceKey}${mode === "mistakes" ? (progress.loading ? "|loading" : "|ready") : ""}`;
  if ((mode === "cloze" || mode === "mistakes") && cloze.key !== clozeKey) {
    const source = mode === "mistakes" ? items.filter((item) => mistakeItemIds(progressMap, sessionWrong).includes(item.id)) : items;
    setCloze({ key: clozeKey, questions: buildClozeQuestions(source, items), index: 0, picked: null, correctCount: 0, finished: false });
  }
  if (mode === "learn" && learn.key !== `learn|${practiceKey}`) {
    const steps: LearnStep[] = [];
    items.slice(0, LEARN_MAX_ITEMS).forEach((item, stepIndex) => {
      steps.push({ kind: "recall", item });
      const question = buildClozeQuestion(item, items, stepIndex % 2 === 0 ? "word" : "meaning");
      if (question) steps.push({ kind: "cloze", item, question });
    });
    setLearn({ key: `learn|${practiceKey}`, steps, index: 0, picked: null });
  }
  useEffect(() => { if (typeof window === "undefined" || window.localStorage.getItem("studynova.exam-vocabulary-tip-v3")) return; const timer = window.setTimeout(() => setTipOpen(true), 0); return () => window.clearTimeout(timer); }, []);
  const selectSet = (id: string) => { setSelectedSet(id); setIndex(0); setUnit("all"); resetCard(); router.replace(`/exam-vocabulary?set=${encodeURIComponent(id)}`, { scroll: false }); };
  const closeTip = () => { setTipOpen(false); window.localStorage.setItem("studynova.exam-vocabulary-tip-v3", "1"); };
  const resetCard = () => { setRevealed(false); setAnswer(""); setFeedback(null); setAiReply(""); setAiItemId(null); };
  const recordOutcome = async (item: Item, correct: boolean, selfRating?: "again" | "hard" | "good" | "easy", recordMode?: string, quiet = false) => { if (!selectedSet) return; if (!correct) setSessionWrong((prev) => (prev.includes(item.id) ? prev : [...prev, item.id])); try { const result = await apiPost<{ item: VocabReviewProgress | null; nextReviewAt: string | null }>(`/exam-vocabulary/${selectedSet}/review`, { itemId: item.id, correct, mode: recordMode ?? mode, selfRating }); const nextItem = result.item; if (nextItem) setReviewProgress((prev) => ({ ...prev, map: { ...prev.map, [item.id]: nextItem } })); setSession((prev) => ({ ...prev, answered: prev.answered + 1 })); } catch { if (!quiet) toast.push("error", "複習進度儲存失敗，請檢查網路後再試一次"); } };
  const later = (fn: () => void, ms: number) => { const id = window.setTimeout(fn, ms); timersRef.current.push(id); };
  const switchMode = (nextMode: Mode) => { timersRef.current.forEach((id) => window.clearTimeout(id)); timersRef.current = []; learnLockRef.current = false; setMode(nextMode); resetCard(); setCloze((prev) => ({ ...prev, picked: null })); setLearn((prev) => ({ ...prev, picked: null })); if (nextMode !== "exam") setExam((prev) => ({ ...prev, phase: "setup", questions: [], qIndex: 0, picked: null, answers: [], result: null, saving: false })); };
  const restartCloze = () => setCloze((prev) => ({ ...prev, key: "" }));
  const restartLearn = () => setLearn((prev) => ({ ...prev, key: "" }));
  const advanceCloze = () => { setCloze((prev) => (prev.index + 1 >= prev.questions.length ? { ...prev, finished: true } : { ...prev, index: prev.index + 1, picked: null })); };
  const recordClozeAnswer = (question: ClozeQuestion, option: string, recordMode: string) => { const correct = option === question.answer; const item = items.find((entry) => entry.id === question.itemId); if (item) void recordOutcome(item, correct, undefined, recordMode, recordMode === "exam"); return correct; };
  const pickCloze = (question: ClozeQuestion, option: string) => { if (cloze.picked !== null) return; const correct = recordClozeAnswer(question, option, mode); setCloze((prev) => ({ ...prev, picked: option, correctCount: prev.correctCount + (correct ? 1 : 0) })); later(() => { setCloze((prev) => (prev.picked === null ? prev : prev.index + 1 >= prev.questions.length ? { ...prev, finished: true } : { ...prev, index: prev.index + 1, picked: null })); }, 500); };
  const pickLearnCloze = (question: ClozeQuestion, option: string) => { if (learn.picked !== null) return; recordClozeAnswer(question, option, "cloze"); setLearn((prev) => ({ ...prev, picked: option })); later(() => { resetCard(); setLearn((prev) => (prev.picked === null ? prev : { ...prev, index: prev.index + 1, picked: null })); }, 500); };
  const gradeLearn = (correct: boolean) => { const step = learn.steps[learn.index]; if (!step || step.kind !== "recall" || learnLockRef.current) return; learnLockRef.current = true; void recordOutcome(step.item, correct, correct ? "good" : "again", "learn"); later(() => { resetCard(); setLearn((prev) => ({ ...prev, index: prev.index + 1, picked: null })); learnLockRef.current = false; }, 350); };
  const startExam = () => { const questions = buildClozeQuestions(items.slice(0, exam.size), items); if (questions.length < 4) { toast.push("error", "這個範圍有例句的單字不足 4 個，無法組成模擬考"); return; } const duration = examDurationSec(questions.length); const now = Date.now(); submitGuardRef.current = false; setExam({ phase: "running", size: exam.size, setId: selectedSet, questions, qIndex: 0, picked: null, answers: [], startedAtMs: now, deadlineMs: now + duration * 1000, remaining: duration, result: null, saving: false }); };
  const submitExam = async () => { const currentExam = examRef.current; if (currentExam.phase !== "running" || submitGuardRef.current) return; submitGuardRef.current = true; const total = currentExam.questions.length; const correct = currentExam.answers.filter((answer) => answer.correct).length; const durationSec = Math.max(0, Math.round((Date.now() - currentExam.startedAtMs) / 1000)); setExam((prev) => ({ ...prev, saving: true })); const local = scoreExam(correct, total); try { const result = await apiPost<{ attempt: { id: string }; score: number; correct: number; total: number }>(`/exam-vocabulary/${currentExam.setId}/mock-exam`, { total, correct, durationSec }); setExam((prev) => ({ ...prev, phase: "done", saving: false, result: { score: result.score, correct: result.correct, total: result.total, durationSec, saved: true, attemptId: result.attempt.id } })); } catch (error) { toast.push("error", error instanceof Error ? error.message : "模擬考成績儲存失敗，僅顯示本地分數"); setExam((prev) => ({ ...prev, phase: "done", saving: false, result: { ...local, durationSec, saved: false } })); } };
  const pickExam = (question: ClozeQuestion, option: string) => { if (exam.phase !== "running" || exam.picked !== null) return; const correct = recordClozeAnswer(question, option, "exam"); setExam((prev) => ({ ...prev, picked: option, answers: [...prev.answers, { question, picked: option, correct }] })); later(() => { const currentExam = examRef.current; if (currentExam.phase !== "running") return; if (currentExam.qIndex + 1 >= currentExam.questions.length) { void submitExamRef.current(); return; } setExam((prev) => ({ ...prev, qIndex: prev.qIndex + 1, picked: null })); }, 500); };
  const next = () => { if (locked) return; setIndex((value) => (value + 1) % Math.max(items.length, 1)); resetCard(); };
  const previous = () => { if (locked) return; setIndex((value) => (value - 1 + items.length) % items.length); resetCard(); };
  const check = () => { if (!current) return; const typed = answer.trim().toLowerCase(); const expected = mode === "zh2en" ? current.word.toLowerCase() : current.meaning.trim().toLowerCase(); const ok = mode === "zh2en" ? typed === expected : expected.includes(typed); setFeedback(ok ? "答對了！" : `答案：${mode === "zh2en" ? current.word : current.meaning}`); void recordOutcome(current, ok); };
  const grade = (correct: boolean) => { if (!current || locked) return; void recordOutcome(current, correct, correct ? "good" : "again"); next(); };
  const exportPdf = async (print: boolean) => { if (!selectedSet || pdfBusy) return; setPdfBusy(true); try { const response = await fetch(`/api/v1/exam-vocabulary/${selectedSet}/pdf${unit !== "all" ? `?unitId=${encodeURIComponent(unit)}` : ""}`, { credentials: "include", headers: clientVersionHeaders() }); if (!response.ok) { let message = "PDF 產生失敗，請稍後再試"; try { const body = await response.json() as { message?: unknown; error?: unknown; hint?: unknown; code?: unknown; requestId?: unknown }; const values = [body.message, body.error, body.hint].filter((value): value is string => typeof value === "string" && value.trim().length > 0); message = values[0] || (typeof body.error === "object" && body.error !== null && "message" in body.error && typeof (body.error as { message?: unknown }).message === "string" ? String((body.error as { message: string }).message) : message); if (body.code && typeof body.code === "string") message += `（${body.code}${typeof body.requestId === "string" ? `・追蹤編號：${body.requestId}` : ""}）`; } catch { /* response may be plain text */ } throw new Error(message); } const blob = await response.blob(); const url = URL.createObjectURL(blob); if (print) { const popup = window.open(url, "_blank", "noopener,noreferrer"); if (!popup) throw new Error("瀏覽器封鎖了列印視窗，請允許此網站開啟新視窗"); } else { const anchor = document.createElement("a"); anchor.href = url; anchor.download = `studynova-${detail.data?.set.title ?? "exam-vocabulary"}.pdf`; document.body.appendChild(anchor); anchor.click(); anchor.remove(); } window.setTimeout(() => URL.revokeObjectURL(url), 60_000); } catch (error) { toast.push("error", error instanceof Error ? error.message : "PDF 匯出失敗"); } finally { setPdfBusy(false); } };
  const askAi = async (item: Item) => { const question = aiQuestion.trim() || `請用繁體中文解釋單字「${item.word}」的意思、用法、常見搭配與一個簡短例句。`; setAiBusy(true); setAiItemId(item.id); setAiReply(""); try { const created = await apiPost<{ conversation: { id: string } }>("/ai/conversations", { title: `單字：${item.word}`, mode: "teacher", allowContext: [] }); const result = await apiPost<{ message: { content: string } }>(`/ai/conversations/${created.conversation.id}/messages`, { content: `${question}\n\n學習單字：${item.word}\n目前中文：${item.meaning}\n片語：${item.phrase || "無"}\n例句：${item.example || "無"}`, featureKey: "learning_ai_chat" }); setAiReply(result.message.content); } catch (error) { toast.push("error", error instanceof Error ? error.message : "AI 暫時無法回答"); } finally { setAiBusy(false); } };
  useEffect(() => { examRef.current = exam; submitExamRef.current = submitExam; });
  useEffect(() => () => { timersRef.current.forEach((id) => window.clearTimeout(id)); timersRef.current = []; }, []);
  useEffect(() => {
    if (exam.phase !== "running") return;
    const timer = window.setInterval(() => {
      const left = remainingSeconds(examRef.current.deadlineMs, Date.now());
      setExam((prev) => (prev.phase === "running" && prev.remaining !== left ? { ...prev, remaining: left } : prev));
      if (left <= 0) { window.clearInterval(timer); void submitExamRef.current(); }
    }, 500);
    return () => window.clearInterval(timer);
  }, [exam.phase, exam.deadlineMs]);
  const availableExamCount = useMemo(() => buildClozeQuestions(items.slice(0, exam.size), items).length, [items, exam.size]);
  const clozeQuestion = cloze.questions[cloze.index];
  const clozePanel = <Card title={mode === "mistakes" ? "錯題複習・克漏字" : "克漏字練習"} subtitle={mode === "mistakes" ? "只練答錯過的單字，答對後會依 FSRS 重新排程" : "用例句考你：選出最適合填入空格的單字，答題會依 FSRS 記錄"}>
    {cloze.questions.length === 0 ? mode === "mistakes" && progress.loading ? <p className="text-sm text-muted">錯題載入中…</p> : mode === "mistakes" ? <EmptyState title="目前沒有錯題" hint="答錯的單字會自動出現在這裡；先去單字卡或克漏字練習，答錯就會被記下來。" /> : <EmptyState title="這個範圍暫時出不了克漏字題目" hint="需要單字附有包含該單字的英文例句，且同範圍至少有 4 個單字可作選項。" /> : cloze.finished ? <div className="space-y-3"><p className="text-2xl font-black">完成！答對 {cloze.correctCount} / {cloze.questions.length} 題</p><p className="text-sm text-muted">答錯的單字已經收進錯題複習，答對的會依 FSRS 延後下次複習。</p><div className="flex flex-wrap gap-2"><Button onClick={restartCloze}>再練一次</Button><Button variant="ghost" onClick={() => switchMode("cards")}>回到單字卡</Button></div></div> : clozeQuestion ? <ClozePanel question={clozeQuestion} positionLabel={`${cloze.index + 1} / ${cloze.questions.length}`} picked={cloze.picked} onPick={(option) => pickCloze(clozeQuestion, option)} footer={<div className="mt-4 flex justify-between gap-2"><Button variant="ghost" onClick={() => switchMode("cards")}>離開練習</Button><Button variant="outline" disabled={!cloze.picked} onClick={advanceCloze}>下一題</Button></div>} /> : null}
  </Card>;
  const learnStep = learn.steps[learn.index];
  const learnQuestion = learnStep && learnStep.kind === "cloze" ? learnStep.question : undefined;
  const learnPanel = learn.steps.length === 0 ? <EmptyState title="這個範圍暫時無法綜合學習" hint="需要單字附有包含該單字的英文例句。" /> : learn.index >= learn.steps.length ? <Card title="綜合學習完成！" subtitle="回想 + 克漏字都練完了"><div className="space-y-3"><p className="text-sm text-muted">答錯的單字已經收進錯題複習，可以到「錯題複習」再練一次。</p><div className="flex flex-wrap gap-2"><Button onClick={restartLearn}>再學一次</Button><Button variant="ghost" onClick={() => switchMode("cards")}>回到單字卡</Button></div></div></Card> : learnStep.kind === "recall" ? <Card className="overflow-hidden" title={`綜合學習 ${learn.index + 1} / ${learn.steps.length}`} subtitle="先回想意思，再翻面自評；下一步是這個單字的克漏字"><ExamVocabularyFlashcard label={`綜合學習：${learnStep.item.word}，點一下翻面看中文意思`} flipped={revealed} onFlip={() => setRevealed((value) => !value)} front={<><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">ENGLISH WORD</p><p className="mt-4 break-words text-3xl font-black tracking-wide text-[#1e293b] sm:text-5xl">{learnStep.item.word}</p><p className="mt-3 break-words text-sm text-muted">{learnStep.item.phonetic} {learnStep.item.partOfSpeech && `・${learnStep.item.partOfSpeech}`}</p></>} back={<><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">中文意思</p><p className="mt-4 break-words text-2xl font-black text-[#92400e] sm:text-3xl">{learnStep.item.meaning}</p>{learnStep.item.phrase && <p className="mt-3 break-words text-sm text-[#6d28d9]">片語：{learnStep.item.phrase}{learnStep.item.phraseMeaning && `｜${learnStep.item.phraseMeaning}`}</p>}{learnStep.item.example && <p className="mt-3 break-words text-sm leading-7 text-muted">{learnStep.item.example}{learnStep.item.exampleZh && `（${learnStep.item.exampleZh}）`}</p>}</>} /><div className="mt-4 flex gap-2"><Button variant="outline" className="flex-1 !rounded-full" onClick={() => gradeLearn(false)}>還不會</Button><Button className="flex-1 !rounded-full" onClick={() => gradeLearn(true)}>會了</Button></div></Card> : learnQuestion ? <Card title={`綜合學習 ${learn.index + 1} / ${learn.steps.length}`} subtitle="克漏字：剛才那個單字，放到句子裡考考你"><ClozePanel question={learnQuestion} positionLabel={`第 ${learn.index + 1} 步，共 ${learn.steps.length} 步`} picked={learn.picked} onPick={(option) => pickLearnCloze(learnQuestion, option)} /></Card> : <EmptyState title="這個單字沒有例句，跳過克漏字" hint="請按下一步繼續。" />;
  const examQuestion = exam.questions[exam.qIndex];
  const examPanel = exam.phase === "setup" ? <Card title="段考模擬考" subtitle="克漏字限時測驗：每題 30 秒，時間到自動交卷，成績記錄到測驗紀錄"><div className="space-y-3"><Select value={String(exam.size)} onChange={(e) => setExam((prev) => ({ ...prev, size: Number(e.target.value) }))}>{EXAM_SIZES.map((size) => <option key={size} value={size}>{size} 題・約 {examDurationSec(size) / 60} 分鐘</option>)}</Select><p className="text-sm text-muted">這個範圍目前可出 {availableExamCount} 題（需要含單字的英文例句）。作答同時會依 FSRS 更新每個單字的複習排程，錯題也會收進錯題複習。</p><Button disabled={availableExamCount < 4} onClick={startExam}>開始模擬考</Button></div></Card> : exam.phase === "running" && examQuestion ? <Card title={`模擬考 ${exam.qIndex + 1} / ${exam.questions.length}`} subtitle="時間到會自動交卷；也可以提前交卷"><div className="mb-3 flex items-center justify-between gap-2"><span className={`text-2xl font-black tabular-nums ${exam.remaining <= 60 ? "text-[#d33131]" : "text-[var(--mint-teal-dark)]"}`}>{formatExamCountdown(exam.remaining)}</span><span className="text-xs text-muted">目前答對 {exam.answers.filter((answer) => answer.correct).length} 題</span></div><ClozePanel question={examQuestion} positionLabel={`第 ${exam.qIndex + 1} 題，共 ${exam.questions.length} 題`} picked={exam.picked} onPick={(option) => pickExam(examQuestion, option)} /><div className="mt-4 flex justify-end"><Button variant="ghost" disabled={exam.saving} onClick={() => void submitExam()}>提前交卷</Button></div></Card> : exam.phase === "done" && exam.result ? <Card title="模擬考成績" subtitle={exam.result.saved ? "成績已記錄到測驗紀錄" : "成績儲存失敗，僅顯示本地分數"}><div className="space-y-4"><div><p className="text-5xl font-black text-[#92400e]">{exam.result.score} <span className="text-xl">分</span></p><p className="mt-1 text-sm text-muted">答對 {exam.result.correct} / {exam.result.total} 題・用時 {exam.result.durationSec} 秒</p></div><div className="space-y-2">{exam.questions.map((question) => { const answer = exam.answers.find((entry) => entry.question.itemId === question.itemId); return <div key={question.itemId} className={`rounded-xl border p-3 text-sm leading-6 ${answer?.correct ? "border-emerald-300/30" : "border-red-300/30"}`}><p className="break-words">{question.sentence}</p><p className="mt-1 text-xs">{answer ? <>你的答案：{answer.picked} {answer.correct ? "✓ 答對" : `✗（正確答案：${question.answer}）`}</> : <>未作答（正確答案：${question.answer}）</>}</p><p className="text-xs text-muted">{question.word} — {question.meaning}</p></div>; })}</div><div className="flex flex-wrap gap-2"><Button onClick={() => setExam((prev) => ({ ...prev, phase: "setup", questions: [], qIndex: 0, picked: null, answers: [], result: null, saving: false }))}>再考一次</Button><Button variant="ghost" onClick={() => switchMode("mistakes")}>複習這次的錯題</Button><Button variant="ghost" onClick={() => switchMode("cards")}>回到單字卡</Button></div></div></Card> : <EmptyState title="模擬考尚未開始" hint="請先選擇題數並開始。" />;
  if (catalog.loading) return <Skeleton lines={8} />;
  if (catalog.error) return <ErrorState message={catalog.error} onRetry={catalog.reload} />;
  if (!catalog.data?.enabled) return <EmptyState icon="▣" title="單字總匯三明治尚在準備中" hint="管理員開放後，這裡會顯示單元與段考全範圍。" />;
  return <div className="zone-theme-exam-vocabulary mx-auto min-w-0 max-w-6xl space-y-5 overflow-hidden rounded-[28px] bg-[#fff8ec] p-3 pb-10 sm:p-5 sm:pb-12">
    <section aria-label="單字總匯三明治" className="relative overflow-hidden rounded-[22px] border-[1.5px] border-[#f1dfba] bg-white p-[18px]">
      <div aria-hidden="true" className="absolute inset-x-0 top-0 h-2 bg-[linear-gradient(90deg,#f6c453_0_34%,#0e9f8a_34%_67%,#f28ba8_67%)]" />
      <p className="mt-1 text-[11px] font-black tracking-[.24em] text-[#b45309]">VOCABULARY SANDWICH</p>
      <h1 className="mt-1.5 text-[28px] font-black leading-tight text-[#1e293b]">單字總匯三明治</h1>
      <p className="mt-1 text-[13.5px] leading-relaxed text-[#78716c]">一層一層疊著背：專注單卡，或切換條列快速掃讀；每個單字都可朗讀並詢問 AI。</p>
      <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
        <p className="text-[13px] text-[#78716c]">共 <strong className="text-[22px] font-black text-[#0b7a6b]">{catalog.data.totalItems.toLocaleString()}</strong> 字・{catalog.data.sets.length} 集・{catalog.data.sets.reduce((sum, set) => sum + set.unitCount, 0)} 單元</p>
        <div className="flex gap-[3px] rounded-xl bg-[#e8f0ee] p-[3px]" role="group" aria-label="顯示方式">
          <button type="button" title="一個一個學習" aria-label="單卡顯示，一個一個學習" aria-pressed={view === "flashcard"} onClick={() => setView("flashcard")} className={`flex h-9 items-center gap-1.5 rounded-[9px] px-3.5 text-[13px] font-bold transition ${view === "flashcard" ? "bg-white text-[#0b7a6b] shadow-[0_1px_5px_rgba(15,60,50,.14)]" : "text-[#64748b] hover:text-[#0b7a6b]"}`}><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true"><rect x="5" y="3" width="14" height="18" rx="2" /><path d="M9 8h6M9 12h6" /></svg>單卡</button>
          <button type="button" title="總覽全部單字" aria-label="條列顯示，總覽全部單字" aria-pressed={view === "overview"} onClick={() => setView("overview")} className={`flex h-9 items-center gap-1.5 rounded-[9px] px-3.5 text-[13px] font-bold transition ${view === "overview" ? "bg-white text-[#0b7a6b] shadow-[0_1px_5px_rgba(15,60,50,.14)]" : "text-[#64748b] hover:text-[#0b7a6b]"}`}><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true"><path d="M8 6h13M8 12h13M8 18h13" /><circle cx="4" cy="6" r="1" fill="currentColor" /><circle cx="4" cy="12" r="1" fill="currentColor" /><circle cx="4" cy="18" r="1" fill="currentColor" /></svg>條列</button>
        </div>
      </div>
    </section>
    <div className="grid gap-3.5 sm:grid-cols-2" aria-label="單字集列表">{catalog.data.sets.map((set, setIndex) => {
      const layerColor = LAYER_COLORS[setIndex % LAYER_COLORS.length];
      const isSelected = selectedSet === set.id;
      return <button key={set.id} type="button" onClick={() => selectSet(set.id)} aria-pressed={isSelected} style={{ "--layer": layerColor } as CSSProperties} className={`flex min-w-0 items-center gap-3 rounded-[17px] border-[1.5px] p-[15px] text-left transition hover:-translate-y-0.5 ${isSelected ? "border-[#0e9f8a] bg-[#effaf6] shadow-[0_5px_0_#0e9f8a,0_12px_22px_rgba(14,159,138,.14)]" : "border-[#eee3cb] bg-white shadow-[0_5px_0_var(--layer),0_10px_18px_rgba(120,90,20,.06)]"}`}>
        <span className="shrink-0 whitespace-nowrap rounded-lg bg-[var(--layer)] px-2 py-1 text-[11px] font-black text-[#44403c]">{set.examLabel}</span>
        <span className="min-w-0 flex-1"><MarqueeText text={set.title} className="text-[15px] font-bold text-[#1e293b]" /><span className="mt-0.5 block text-xs text-[#a8a29e]">{set.unitCount} 單元</span></span>
        <span className="shrink-0 text-[#1e293b]"><strong className="text-lg font-black">{set.itemCount.toLocaleString()}</strong><span className="ml-0.5 text-[11px] text-[#a8a29e]">字</span></span>
        {isSelected ? <span aria-hidden="true" className="grid h-[26px] w-[26px] shrink-0 place-items-center rounded-full bg-[#0e9f8a] text-sm font-black text-white">✓</span> : <span aria-hidden="true" className="shrink-0 text-xl leading-none text-[#d6d3d1]">›</span>}
      </button>;
    })}</div>
    {!selectedSet && <EmptyState icon="▣" title="請選擇一個段考範圍" hint="選擇後可以切換單元，並使用一個一個或總覽模式。" />}
    {detail.loading && <Skeleton lines={8} />}
    {detail.data && <>
      <section aria-label="目前選擇的單字集" className="rounded-[20px] bg-[#123c35] p-[18px] text-[#ecfdf5]">
        <div className="mb-3.5 flex flex-wrap items-start justify-between gap-3">
          <div className="min-w-0">
            <p className="text-[11px] font-black tracking-[.2em] text-[#5eead4]">目前選擇</p>
            <h2 className="mt-1 break-words text-[19px] font-black">{detail.data.set.title}</h2>
            <p className="mt-1 text-[12.5px] leading-relaxed text-[#a7c9c0]">{detail.data.set.unitCount} 單元・{detail.data.items.length.toLocaleString()} 字・選擇單元與學習模式，或產生正式 PDF 總覽</p>
          </div>
        </div>
        <div className="rounded-2xl border border-white/15 bg-white/[.06] p-3.5">
          <div className="mb-1 flex flex-wrap items-baseline justify-between gap-2">
            <h3 className="text-[15px] font-black tracking-wide text-white">選擇單元</h3>
            <p className="text-[12px] font-bold text-[#a7c9c0]">目前：{unit === "all" ? "全部單元" : detail.data.units.find((item) => item.id === unit)?.title ?? "全部單元"}・{items.length.toLocaleString()} 字</p>
          </div>
          <p className="mb-2.5 text-[12.5px] text-[#a7c9c0]">點選單元切換範圍，左右滑動看更多。</p>
          <div ref={unitScrollRef} onScroll={syncUnitSlider} className="flex snap-x gap-2 overflow-x-auto pb-1 pr-10 [-ms-overflow-style:none] [scrollbar-width:none] [&::-webkit-scrollbar]:hidden" role="group" aria-label="選擇單元">
            {unitOptions.map((option) => {
              const isSelected = unit === option.id;
              return <button key={option.id} type="button" data-unit-option={option.id} aria-pressed={isSelected} onClick={() => { setUnit(option.id); setIndex(0); resetCard(); }} className={`min-h-[64px] min-w-[128px] max-w-[190px] shrink-0 snap-start rounded-2xl border p-3 text-left transition active:scale-[.98] ${isSelected ? "border-[#f6c453] bg-[#f6c453] text-[#422006]" : "border-white/20 bg-white/[.08] text-[#ecfdf5] hover:border-white/40 hover:bg-white/[.14]"}`}>
                <span className="flex items-center justify-between gap-2"><MarqueeText text={option.title} className="min-w-0 text-sm font-black" />{isSelected && <span aria-hidden="true" className="grid h-5 w-5 shrink-0 place-items-center rounded-full bg-[#422006] text-[11px] font-black text-[#f6c453]">✓</span>}</span>
                <span className={`mt-1 block text-xs font-bold ${isSelected ? "text-[#713f12]" : "text-[#a7c9c0]"}`}>{option.count.toLocaleString()} 個單字</span>
              </button>;
            })}
          </div>
          {unitScrollable && <input type="range" min={0} max={1000} value={Math.round(unitScrollRatio * 1000)} aria-label="滑動查看更多單元" onChange={(event) => { const el = unitScrollRef.current; if (!el) return; const max = el.scrollWidth - el.clientWidth; el.scrollLeft = (Number(event.target.value) / 1000) * max; }} className="mt-2 h-5 w-full cursor-pointer appearance-none bg-transparent [&::-webkit-slider-runnable-track]:h-1.5 [&::-webkit-slider-runnable-track]:rounded-full [&::-webkit-slider-runnable-track]:bg-white/20 [&::-webkit-slider-thumb]:-mt-[5px] [&::-webkit-slider-thumb]:h-4 [&::-webkit-slider-thumb]:w-14 [&::-webkit-slider-thumb]:appearance-none [&::-webkit-slider-thumb]:rounded-full [&::-webkit-slider-thumb]:bg-[#f6c453] [&::-moz-range-track]:h-1.5 [&::-moz-range-track]:rounded-full [&::-moz-range-track]:bg-white/20 [&::-moz-range-thumb]:h-4 [&::-moz-range-thumb]:w-14 [&::-moz-range-thumb]:rounded-full [&::-moz-range-thumb]:border-0 [&::-moz-range-thumb]:bg-[#f6c453]" />}
        </div>
        <div className="mt-3.5 flex flex-wrap gap-2">
          <button type="button" disabled={pdfBusy} onClick={() => void exportPdf(false)} className="h-11 rounded-xl bg-[#0e9f8a] px-4 text-sm font-extrabold text-white transition hover:bg-[#0b7a6b] disabled:opacity-60">{pdfBusy ? "產生中…" : "下載 PDF（目前單元）"}</button>
          <button type="button" disabled={pdfBusy} onClick={() => void exportPdf(true)} className="h-11 rounded-xl border-[1.5px] border-[#5eead4] bg-transparent px-4 text-sm font-extrabold text-[#5eead4] transition hover:bg-white/10 disabled:opacity-60">列印／匯出</button>
        </div>
        <div className="mt-3.5">
          <h3 className="mb-2 text-[13px] font-black tracking-wide text-white">學習模式</h3>
          {view === "flashcard" && <div className="flex flex-wrap gap-[7px]" role="group" aria-label="學習模式">{([ ["cards", "單字卡"], ["memory", "記憶卡"], ["zh2en", "中翻英"], ["en2zh", "英翻中"], ["learn", "綜合學習"], ["cloze", "克漏字"], ["mistakes", "錯題複習"], ["exam", "模擬考"] ] as const).map(([key, label]) => <button key={key} type="button" aria-pressed={mode === key} onClick={() => switchMode(key)} className={`min-h-9 rounded-full px-3.5 py-2 text-[13px] font-bold transition ${mode === key ? "bg-[#f6c453] text-[#422006]" : "bg-white/10 text-[#d1fae5] hover:bg-white/20"}`}>{label}</button>)}</div>}
        </div>
      </section>
      {view === "overview" ? <Card title={`總覽・${items.length} 個單字`} subtitle="每個單字旁邊都有朗讀與 AI 助教入口"><div className="grid gap-3 sm:grid-cols-2">{items.map((item) => <article key={item.id} className="group rounded-2xl border border-[var(--mint-line)] bg-white p-4 transition hover:border-[var(--mint-teal)]"><div className="flex items-start gap-3"><div className="min-w-0 flex-1"><div className="flex flex-wrap items-baseline gap-2"><h3 className="break-words text-lg font-black text-[var(--mint-teal-dark)]">{item.word}</h3>{item.phonetic && <span className="text-xs text-muted">{item.phonetic}</span>}</div><p className="mt-1 text-sm font-semibold text-[#92400e]">{item.meaning}</p>{item.partOfSpeech && <p className="mt-1 text-xs text-muted">{item.partOfSpeech}</p>}</div><SpeakButton word={item.word} speaking={speakingWord === item.word} onSpeak={() => speakWord(item.word)} /></div>{item.phrase && <p className="mt-3 text-xs text-[#6d28d9]">片語：{item.phrase}{item.phraseMeaning && `｜${item.phraseMeaning}`}</p>}{item.example && <p className="mt-2 text-xs leading-5 text-muted">{item.example}{item.exampleZh && `（${item.exampleZh}）`}</p>}<button onClick={() => { setAiItemId(item.id); setAiQuestion(""); setAiReply(""); }} className="mt-3 rounded-full border-2 border-[#1e293b] bg-[#d9f2ee] px-2.5 py-1.5 text-xs font-bold text-[#0b7a6b] hover:bg-[#eaf7f5]">詢問這個單字的 AI</button>{aiItemId === item.id && <div className="mt-3 rounded-2xl border-2 border-[#1e293b] bg-[#d9f2ee] p-3 shadow-[0_3px_0_#1e293b]"><textarea value={aiQuestion} onChange={(e) => setAiQuestion(e.target.value)} rows={2} placeholder="例如：怎麼記？和 join 有什麼不同？" className="w-full rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] p-2 text-xs outline-none" /><Button size="sm" className="mt-2" loading={aiBusy} onClick={() => void askAi(item)}>詢問 Novi</Button>{aiReply && <p className="mt-2 whitespace-pre-wrap text-xs leading-5 text-[#0b7a6b]">{aiReply}</p>}</div>}</article>)}</div></Card> : mode === "exam" ? examPanel : mode === "cloze" || mode === "mistakes" ? clozePanel : mode === "learn" ? learnPanel : current ? <Card className="overflow-hidden" title={`${index + 1} / ${items.length}`} subtitle={mode === "memory" ? "記憶卡模式：先回想，再翻面查看" : mode === "cards" ? "單字卡：點一下翻面看中文意思" : mode === "zh2en" ? "中翻英：看中文，輸入英文單字" : "英翻中：看英文，輸入中文意思"}><div className="mb-3 flex items-center justify-between gap-2"><span className="text-xs text-muted">{locked ? "已鎖定這個單字，專心看完再按一次「已鎖定」解除" : progress.data ? `已同步 FSRS 複習排程・待複習 ${progress.data.dueCount} 字` : "複習進度同步中…"}</span><div className="flex shrink-0 gap-2"><SpeakButton word={current.word} speaking={speakingWord === current.word} onSpeak={() => speakWord(current.word)} withLabel /><button type="button" title={locked ? "解除鎖定，繼續切換單字" : "鎖定目前單字，暫停切換"} aria-label={locked ? "解除鎖定目前單字" : "鎖定目前單字"} aria-pressed={locked} onClick={() => setLocked((value) => !value)} className={`inline-flex h-10 items-center gap-1.5 rounded-full border-[1.5px] px-4 text-[13px] font-extrabold transition active:scale-95 ${locked ? "border-[#b45309] bg-gradient-to-b from-[#f6c453] to-[#e8a93d] text-[#422006] shadow-[0_4px_14px_rgba(217,164,65,.45)]" : "border-[#e7ddc8] bg-[#fff8ec] text-[#92400e] hover:border-[#d9a441]"}`}><LockIcon locked={locked} />{locked ? "已鎖定" : "鎖定"}</button></div></div>{mode === "memory" && (
        <div className="mb-3 flex items-center gap-2.5 rounded-2xl border-2 border-[#1e293b] bg-[#d9f2ee] p-3 shadow-[0_3px_0_#1e293b]">
          <span className="novi-hero-bob shrink-0"><NoviAvatar size={40} state="happy" /></span>
          <p className="min-w-0 flex-1 text-xs leading-5 text-[#0b7a6b]"><span className="font-black">Novi 在這裡：</span>先回想意思再翻面；卡住了就問我，我陪你想，不直接給答案。</p>
          <Button size="sm" variant="outline" loading={aiBusy && aiItemId === current.id} onClick={() => void askAi(current)}>問 Novi</Button>
        </div>
      )}{(mode === "cards" || mode === "memory") ? <ExamVocabularyFlashcard variant={mode === "memory" ? "memory" : "vocab"} label={mode === "memory" ? `記憶卡：${current.word}，先回想再翻面查看` : `單字卡：${current.word}，點一下翻面看中文意思`} flipped={revealed} onFlip={() => setRevealed((value) => !value)} front={<><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">{flashcardFaces(current, mode).frontLabel}</p><p className="mt-4 break-words text-3xl font-black tracking-wide text-[#1e293b] sm:text-5xl">{flashcardFaces(current, mode).front}</p><p className="mt-3 break-words text-sm text-muted">{current.phonetic} {current.partOfSpeech && `・${current.partOfSpeech}`}</p></>} back={<><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">{flashcardFaces(current, mode).backLabel}</p><p className="mt-4 break-words text-2xl font-black text-[#92400e] sm:text-3xl">{flashcardFaces(current, mode).back}</p>{current.phrase && <p className="mt-3 break-words text-sm text-[#6d28d9]">片語：{current.phrase}{current.phraseMeaning && `｜${current.phraseMeaning}`}</p>}{current.example && <p className="mt-3 break-words text-sm leading-7 text-muted">{current.example}{current.exampleZh && `（${current.exampleZh}）`}</p>}{current.metadata?.importantInfo && <p className="mt-3 rounded-xl bg-amber-300/10 p-3 text-xs text-[#92400e]">重要資訊：{current.metadata.importantInfo}</p>}</>} /> : <button className="relative w-full min-w-0 rounded-[2rem] border border-[var(--mint-teal)]/40 bg-[var(--mint-teal-softer)] p-7 text-left shadow-[0_2px_0_var(--mint-line)] transition hover:border-[var(--mint-teal)] sm:p-10" onClick={() => setRevealed((value) => !value)}><p className="text-xs font-bold tracking-[.22em] text-[var(--mint-teal-dark)]">{mode === "zh2en" ? "中文提示" : "ENGLISH WORD"}</p><p className="mt-4 break-words text-3xl font-black tracking-wide text-[#1e293b] sm:text-5xl">{mode === "zh2en" ? current.meaning : current.word}</p><p className="mt-3 break-words text-sm text-muted">{current.phonetic} {current.partOfSpeech && `・${current.partOfSpeech}`}</p>{revealed && <div className="mt-8 border-t border-[#e2e8f0] pt-5"><p className="break-words text-2xl font-black text-[#92400e]">{mode === "zh2en" ? current.word : current.meaning}</p>{current.phrase && <p className="mt-3 break-words text-sm text-[#6d28d9]">片語：{current.phrase}{current.phraseMeaning && `｜${current.phraseMeaning}`}</p>}{current.example && <p className="mt-3 break-words text-sm leading-7 text-muted">{current.example}{current.exampleZh && `（${current.exampleZh}）`}</p>}{current.metadata?.importantInfo && <p className="mt-3 rounded-xl bg-amber-300/10 p-3 text-xs text-[#92400e]">重要資訊：{current.metadata.importantInfo}</p>}</div>}</button>}{(mode === "cards" || mode === "memory") && <div className="mt-4 flex gap-2"><Button variant="outline" className="flex-1 !rounded-full" disabled={locked} onClick={() => grade(false)}>還不會</Button><Button className="flex-1 !rounded-full" disabled={locked} onClick={() => grade(true)}>會了，下一個</Button></div>}{(mode === "zh2en" || mode === "en2zh") && <div className="mt-4 flex min-w-0 gap-2"><input value={answer} onChange={(e) => setAnswer(e.target.value)} onKeyDown={(e) => e.key === "Enter" && check()} placeholder="輸入答案後按檢查" className="min-w-0 flex-1 rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] px-3 py-2 text-sm outline-none" /><Button onClick={check}>檢查</Button></div>}{feedback && <p className={`mt-3 rounded-xl p-3 text-sm ${feedback.startsWith("答對") ? "bg-emerald-300/10 text-[var(--mint-teal-dark)]" : "bg-amber-300/10 text-[#92400e]"}`}>{feedback}</p>}<div className="mt-4 rounded-2xl border-2 border-[#1e293b] bg-[#d9f2ee] p-3 shadow-[0_3px_0_#1e293b]"><div className="flex flex-wrap items-center justify-between gap-2"><p className="text-sm font-semibold text-[#0b7a6b]">即時 AI 助教</p><Button size="sm" variant="outline" loading={aiBusy && aiItemId === current.id} onClick={() => void askAi(current)}>快速詢問這個單字</Button></div><input value={aiQuestion} onChange={(e) => setAiQuestion(e.target.value)} onKeyDown={(e) => e.key === "Enter" && void askAi(current)} placeholder="例如：如何記憶、常見搭配、和相似字差異" className="mt-2 w-full rounded-lg border border-[#e2e8f0] bg-[#f1f5f9] px-3 py-2 text-xs outline-none" />{aiReply && aiItemId === current.id && <p className="mt-3 whitespace-pre-wrap text-xs leading-5 text-[#0b7a6b]">{aiReply}</p>}</div><div className="mt-5 flex justify-between gap-2"><Button variant="ghost" disabled={locked} onClick={previous}>上一個</Button><Button disabled={locked} onClick={next}>下一個</Button></div></Card> : <EmptyState title="這個範圍尚無單字" hint="請管理員從後台上傳圖片或片語資料。" />}
    </>}
    {tipOpen && <Modal open={tipOpen} onClose={closeTip} title="單字學習中心使用提示"><div className="space-y-4"><p className="text-sm leading-7 text-muted">上方可以切換「單卡」與「條列」顯示。在單字卡中可以朗讀、鎖定單字，或直接詢問 Novi AI。答題或自評後，進度會依 FSRS 排程保存，下次會優先出現到期的單字。綜合學習會輪流出回想卡與克漏字；克漏字用例句考你；答錯的單字會收進「錯題複習」；「模擬考」是限時克漏字測驗，成績會記錄到測驗紀錄。</p><Button full onClick={closeTip}>知道了</Button></div></Modal>}
  </div>;
}

export default function ExamVocabularyPage() {
  return (
    <Suspense fallback={<Skeleton lines={8} />}>
      <ExamVocabularyPageContent />
    </Suspense>
  );
}
