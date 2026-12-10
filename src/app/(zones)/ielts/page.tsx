"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiPatch, apiPost, useApi } from "@/lib/api";
import { SymbolIcon } from "@/components/Symbol";
import ListeningPlayer, { type ListeningRate } from "@/components/ListeningPlayer";
import {
  LISTENING_MODE_META,
  LISTENING_MODES,
  listeningModeStorageKey,
  parseListeningMode,
  questionTimeLimitSec,
  splitScriptIntoSegments,
  type ListeningMode,
  type ListeningSegment,
} from "@/lib/listening-sync";
import VoaDaily from "@/components/VoaDaily";
import ZoneIntro from "@/components/ZoneIntro";
import ZoneInvite from "@/components/ZoneInvite";
import ZoneQuota from "@/components/ZoneQuota";
import ZoneAssistant, { ZoneAssistantFab } from "@/components/ZoneAssistant";
import ZonePk from "@/components/ZonePk";
import SpeakingPractice from "@/components/SpeakingPractice";
import ReadingSection from "@/components/ReadingSection";
import ZoneBottomNav, { type ZoneNavCategory } from "@/components/ZoneBottomNav";
import { sortOrderWithinPart } from "@/lib/toeic-part1-images";
import { ZoneSection } from "@/components/ZoneOverview";
import ZoneCategoryTabs from "@/components/ZoneCategoryTabs";
import ToeicPart1Photo from "@/components/ToeicPart1Photo";
import { computeDailyGoalProgress, computeStreak, daysUntilExam, taipeiDateStr, taipeiTodayStr, ZONE_DAILY_GOAL, ZONE_DAILY_GOAL_TEXT } from "@/lib/zone-progress";

const ZONE = "ielts";
const ZONE_NAME = "IELTS";
const VOCAB_SET_ID = "84d68574-ed2e-4042-b832-df9c3f2da4e0";
const VOCAB_SET_TITLE = "IELTS 核心單字";
const EXAM_DATE_KEY = "ieltsExamDate";
const ENTERED_KEY = "zone-entered:ielts";

const PARTS: Array<{ part: string; label: string }> = [
  { part: "1", label: "Part 1 填表／筆記" },
  { part: "2", label: "Part 2 地圖／計畫標示" },
  { part: "3", label: "Part 3 討論" },
  { part: "4", label: "Part 4 講座" },
];

const DIFFICULTY_LABEL: Record<string, string> = { easy: "簡單", normal: "一般", medium: "中等", hard: "較難" };
const MODE_BADGE_LABEL: Record<string, string> = { exam: "模考", training: "訓練", practice: "訓練", relaxed: "無壓力" };

type ListeningSetSummary = { id: string; zone: string; part: string; title: string; difficulty: string; questionCount: number };
type SetsResponse = { sets: ListeningSetSummary[] };
type PublicQuestion = { qIndex: number; question: string; options: string[] };
type SetDetail = { id: string; zone: string; part: string; title: string; script: string; difficulty: string; questions: PublicQuestion[]; segments?: ListeningSegment[]; segmentsEstimated?: boolean };
type SetResponse = { set: SetDetail };
type SubmitResult = { score: number; total: number; results: Array<{ qIndex: number; correct: boolean; correctAnswer: string; explanation: string }>; attemptId: string };
type VocabProgressEntry = { lastReviewedAt?: string | null };
type VocabProgress = { progress: Record<string, VocabProgressEntry>; dueCount: number };
type HistoryAttempt = { id: string; setId: string; setTitle: string; part: string; score: number; total: number; mode: string; createdAt: string };
type HistoryResponse = { attempts: HistoryAttempt[]; activeDates: string[] };
type ReadingHistoryAttempt = { id: string; passageId: string; passageTitle: string; category: string; score: number; total: number; mode: string; createdAt: string };
type ReadingHistoryResponse = { attempts: ReadingHistoryAttempt[]; activeDates: string[]; officialCount: number };
type WrongItem = { attemptId: string; setId: string; setTitle: string; qIndex: number; question: string; userAnswer: string; correctAnswer: string; explanation: string; attemptedAt: string };
type WrongResponse = { items: WrongItem[]; total: number };
type TeammateResponse = {
  shared: boolean;
  reason: string | null;
  displayName: string | null;
  attempts: number;
  avgPct: number | null;
  best: { score: number; total: number } | null;
  streak: number;
  recent: Array<{ id: string; setTitle: string; score: number; total: number; createdAt: string }>;
};
type SharingResponse = { shareProgress: boolean; unconfigured: boolean };
type DashboardTasks = { tasks: Array<{ code: string; progress: number; target: number }> };

function ProgressRing({ pct, label, sub }: { pct: number; label: string; sub: string }) {
  const size = 92;
  const stroke = 8;
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const clamped = Math.min(100, Math.max(0, pct));
  return (
    <div className="zone-ring" style={{ width: size, height: size }}>
      <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true">
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" strokeWidth={stroke} className="zone-ring-track" />
        <circle
          cx={size / 2}
          cy={size / 2}
          r={r}
          fill="none"
          strokeWidth={stroke}
          strokeLinecap="round"
          strokeDasharray={c}
          strokeDashoffset={c * (1 - clamped / 100)}
          transform={`rotate(-90 ${size / 2} ${size / 2})`}
          className="zone-ring-fill"
        />
      </svg>
      <div className="zone-ring-label">
        <span className="zone-ring-value">{label}</span>
        <span className="zone-ring-sub">{sub}</span>
      </div>
    </div>
  );
}

export default function IeltsZonePage() {
  const toast = useToast();
  const setsQuery = useApi<SetsResponse>(`/listening/sets?zone=${ZONE}`);
  const historyQuery = useApi<HistoryResponse>(`/listening/history?zone=${ZONE}`);
  const readingHistoryQuery = useApi<ReadingHistoryResponse>(`/reading/history?zone=${ZONE}`);
  const dashboardQuery = useApi<DashboardTasks>("/dashboard");
  const [selectedSetId, setSelectedSetId] = useState<string | null>(null);
  const detail = useApi<SetResponse>(selectedSetId ? `/listening/sets/${selectedSetId}` : null, [selectedSetId]);
  const vocabProgress = useApi<VocabProgress>(`/exam-vocabulary/${VOCAB_SET_ID}/progress`);
  const [mode, setMode] = useState<ListeningMode>("training");
  const [modeFirstVisit, setModeFirstVisit] = useState(false);
  const [rate, setRate] = useState<ListeningRate>(1);
  const [answers, setAnswers] = useState<Record<number, string>>({});
  const [result, setResult] = useState<SubmitResult | null>(null);
  const [submitBusy, setSubmitBusy] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [currentQ, setCurrentQ] = useState(0);
  const [playerStatus, setPlayerStatus] = useState<"idle" | "playing" | "finished">("idle");
  const [lockedQs, setLockedQs] = useState<number[]>([]);
  const [timeLeft, setTimeLeft] = useState<number | null>(null);
  const [suggestNext, setSuggestNext] = useState(false);
  const [focusedQ, setFocusedQ] = useState<number | null>(null);
  const [showTranscript, setShowTranscript] = useState(false);
  const [feedback, setFeedback] = useState<Record<number, { correct: boolean; correctAnswer: string; explanation: string }>>({});
  const [feedbackBusy, setFeedbackBusy] = useState<Record<number, boolean>>({});
  const [practiceRound, setPracticeRound] = useState(0);
  const questionRefs = useRef<Map<number, HTMLDivElement | null>>(new Map());
  const [logoOk, setLogoOk] = useState(true);

  // 選擇 → 正式測驗流程：首頁是選擇畫面，先選好類別與模式，再進入正式測驗區。
  const [selectedCategory, setSelectedCategory] = useState<ZoneNavCategory>("listening");
  const [examView, setExamView] = useState<"listening" | "reading" | "voa" | "speaking" | "pk" | null>(null);
  const [selectedPart, setSelectedPart] = useState("1");
  const [assistantOpen, setAssistantOpen] = useState(false);

  // Pre-entry invite (once per session) + opening intro.
  const [entered, setEntered] = useState<"unknown" | "no" | "yes">("unknown");
  const [introDone, setIntroDone] = useState(false);
  const [teammate, setTeammate] = useState<{ id: string; displayName: string } | null>(null);
  const teammateQuery = useApi<TeammateResponse>(
    teammate ? `/listening/teammate?zone=${ZONE}&userId=${encodeURIComponent(teammate.id)}` : null,
    [teammate?.id],
  );

  // Wrong-question book (zone-only).
  const [wrongOpen, setWrongOpen] = useState(false);
  const wrongQuery = useApi<WrongResponse>(wrongOpen ? `/listening/wrong?zone=${ZONE}` : null, [wrongOpen]);

  // Sharing consent (default OFF; stored server-side in zone_sharing).
  const sharingQuery = useApi<SharingResponse>("/zone-sharing");
  const [sharingBusy, setSharingBusy] = useState(false);

  // Mock countdown — client-only (localStorage); never a fake date.
  const [examDate, setExamDate] = useState<string>("");

  /* eslint-disable react-hooks/set-state-in-effect -- sessionStorage/localStorage exist only on the client; reading them in this mount effect (not during render) avoids a hydration mismatch. */
  useEffect(() => {
    try {
      const raw = sessionStorage.getItem(ENTERED_KEY);
      if (raw) {
        setTeammate(raw === "alone" ? null : (JSON.parse(raw) as { id: string; displayName: string }));
        setEntered("yes");
      } else {
        setEntered("no");
      }
    } catch {
      setEntered("no");
    }
    try {
      setExamDate(localStorage.getItem(EXAM_DATE_KEY) ?? "");
    } catch {
      /* localStorage 不可用時就不顯示倒數 */
    }
    try {
      const saved = parseListeningMode(localStorage.getItem(listeningModeStorageKey(ZONE)));
      if (saved) setMode(saved);
      else setModeFirstVisit(true);
    } catch {
      setModeFirstVisit(true);
    }
  }, []);
  /* eslint-enable react-hooks/set-state-in-effect */

  const enterZone = (friend: { id: string; displayName: string } | null) => {
    try {
      sessionStorage.setItem(ENTERED_KEY, friend ? JSON.stringify(friend) : "alone");
    } catch {
      /* sessionStorage 不可用時，這次進入仍有效，只是重新整理會再問一次 */
    }
    setTeammate(friend);
    setEntered("yes");
  };

  const changeExamDate = (value: string) => {
    setExamDate(value);
    try {
      if (value) localStorage.setItem(EXAM_DATE_KEY, value);
      else localStorage.removeItem(EXAM_DATE_KEY);
    } catch {
      /* localStorage 不可用時只保留在畫面上 */
    }
  };

  const sets = setsQuery.data?.sets ?? [];
  const set = detail.data?.set ?? null;

  // 在 Part 內的位置（1 起算）＝ sort_order：列表 API 依 sort_order 排序，
  // 用來對照 TOEIC Part 1 照片；拿不到時 ToeicPart1Photo 改用標題對照。
  const selectedSetSortOrder = useMemo(() => {
    if (!set) return null;
    return sortOrderWithinPart(setsQuery.data?.sets ?? [], set.id, set.part);
  }, [setsQuery.data, set]);

  // Segments come from the server when available; otherwise split the
  // script client-side with the same contract (splitScriptIntoSegments).
  const segments: ListeningSegment[] = useMemo(
    () =>
      set?.segments && set.segments.length > 0
        ? set.segments
        : set
          ? splitScriptIntoSegments(set.script, set.questions.length)
          : [],
    [set],
  );
  const currentSegment = segments[currentQ] ?? null;

  const resetAttemptState = () => {
    setAnswers({});
    setResult(null);
    setSubmitError(null);
    setCurrentQ(0);
    setLockedQs([]);
    setTimeLeft(null);
    setSuggestNext(false);
    setFocusedQ(null);
    setShowTranscript(false);
    setFeedback({});
    setFeedbackBusy({});
    setPracticeRound((value) => value + 1);
  };

  // Per-question timer: (re)starts when the playing segment changes;
  // only ticks while audio is actually playing. Exam locks the
  // question and auto-focuses the next one; training only suggests.
  /* eslint-disable react-hooks/set-state-in-effect -- the timer (re)starts on a player event (segment change / mode switch), not during render; the reset belongs in this effect because the limit derives from the new segment. */
  useEffect(() => {
    if (!currentSegment || result || mode === "relaxed") {
      setTimeLeft(null);
      setSuggestNext(false);
      return;
    }
    setTimeLeft(questionTimeLimitSec(currentSegment));
    setSuggestNext(false);
  }, [currentQ, mode, currentSegment, result]);

  useEffect(() => {
    if (timeLeft === null || timeLeft <= 0 || playerStatus !== "playing") return;
    const timer = window.setTimeout(() => setTimeLeft((value) => (value === null ? null : value - 1)), 1000);
    return () => window.clearTimeout(timer);
  }, [timeLeft, playerStatus]);

  useEffect(() => {
    if (timeLeft !== 0 || !set || result) return;
    // Timer expiry is an external event (the countdown reaching zero):
    // locking the question and focusing the next one belongs here.
    if (mode === "exam") {
      setLockedQs((prev) => (prev.includes(currentQ) ? prev : [...prev, currentQ]));
      const next = currentQ + 1;
      if (next < set.questions.length) {
        setFocusedQ(next);
        window.setTimeout(() => {
          questionRefs.current.get(next)?.scrollIntoView({ behavior: "smooth", block: "center" });
        }, 50);
      }
    } else if (mode === "training") {
      setSuggestNext(true);
    }
  }, [timeLeft, mode, currentQ, set, result]);
  /* eslint-enable react-hooks/set-state-in-effect */

  const handleSegmentChange = (qIndex: number) => {
    setCurrentQ(qIndex);
  };

  // Training immediate feedback: check one answer as soon as it is picked.
  const pickAnswer = (qIndex: number, option: string) => {
    if (lockedQs.includes(qIndex) || result || !set) return;
    setAnswers((prev) => ({ ...prev, [qIndex]: option }));
    if (mode !== "training") return;
    setFeedbackBusy((prev) => ({ ...prev, [qIndex]: true }));
    void apiPost<{ correct: boolean; correctAnswer: string; explanation: string }>(`/listening/sets/${set.id}/check`, {
      qIndex,
      answer: option,
      mode: "training",
    })
      .then((res) => setFeedback((prev) => ({ ...prev, [qIndex]: res })))
      .catch(() => undefined)
      .finally(() => setFeedbackBusy((prev) => ({ ...prev, [qIndex]: false })));
  };

  const openSet = (id: string) => {
    setSelectedSetId(id);
    resetAttemptState();
  };

  const selectCategory = (category: ZoneNavCategory) => {
    setSelectedCategory(category);
    setExamView(null);
    setAssistantOpen(false);
    window.scrollTo({ top: 0 });
  };

  const exitExam = () => {
    setExamView(null);
    window.scrollTo({ top: 0 });
  };

  const enterListeningExam = () => {
    if (selectedSetId) setExamView("listening");
  };

  const switchMode = (next: ListeningMode) => {
    setMode(next);
    setModeFirstVisit(false);
    try {
      localStorage.setItem(listeningModeStorageKey(ZONE), next);
    } catch {
      /* localStorage 不可用時只保留在畫面上 */
    }
    resetAttemptState();
  };

  const submit = async () => {
    if (!set || submitBusy) return;
    const unanswered = set.questions.filter((q) => !answers[q.qIndex]);
    if (unanswered.length > 0) {
      toast.push("error", `還有 ${unanswered.length} 題未作答，請先完成所有題目再交卷`);
      return;
    }
    setSubmitBusy(true);
    setSubmitError(null);
    try {
      const payload = await apiPost<SubmitResult>(`/listening/sets/${set.id}/submit`, {
        answers: set.questions.map((q) => answers[q.qIndex] ?? ""),
        mode,
      });
      setResult(payload);
      void historyQuery.reload();
    } catch (error) {
      const message = error instanceof Error ? error.message : "交卷失敗，請稍後再試";
      setSubmitError(message);
      toast.push("error", message);
    } finally {
      setSubmitBusy(false);
    }
  };

  const toggleSharing = async (next: boolean) => {
    setSharingBusy(true);
    try {
      await apiPatch<SharingResponse>("/zone-sharing", { shareProgress: next });
      await sharingQuery.reload();
      toast.push("success", next ? "已允許好友查看你的專區進度" : "已關閉好友查看你的專區進度");
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "分享設定儲存失敗");
    } finally {
      setSharingBusy(false);
    }
  };

  const reviewedCount = vocabProgress.data ? Object.keys(vocabProgress.data.progress).length : null;

  // Daily goal + streak — derived from existing data only, never invented.
  const today = taipeiTodayStr();
  const goal = useMemo(() => {
    const attemptsToday = (historyQuery.data?.attempts ?? []).filter((a) => taipeiDateStr(new Date(a.createdAt)) === today);
    const listeningSetsToday = new Set(attemptsToday.map((a) => a.setId)).size;
    const vocabWordsToday = vocabProgress.data
      ? Object.values(vocabProgress.data.progress).filter((entry) => entry.lastReviewedAt && taipeiDateStr(new Date(entry.lastReviewedAt)) === today).length
      : 0;
    const voaTask = dashboardQuery.data?.tasks.find((t) => t.code === "voa_daily");
    const voaDone = Boolean(voaTask && voaTask.progress >= voaTask.target);
    const readingSetsToday = new Set(
      (readingHistoryQuery.data?.attempts ?? [])
        .filter((a) => taipeiDateStr(new Date(a.createdAt)) === today)
        .map((a) => a.passageId),
    ).size;
    return computeDailyGoalProgress({ listeningSetsToday, vocabWordsToday, voaDone, readingSetsToday });
  }, [historyQuery.data, vocabProgress.data, dashboardQuery.data, readingHistoryQuery.data, today]);
  const streak = useMemo(() => computeStreak(historyQuery.data?.activeDates ?? [], today), [historyQuery.data, today]);

  const daysLeft = examDate ? daysUntilExam(examDate, today) : null;

  if (entered === "unknown") {
    return (
      <div className="zone-ielts mx-auto min-w-0 max-w-6xl px-4 pb-8">
        <Skeleton lines={6} />
      </div>
    );
  }

  if (entered === "no") {
    return (
      <div className="zone-ielts mx-auto min-w-0 max-w-6xl px-4 pb-8">
        <div className="zone-back-row">
          <Link href="/dashboard" className="zone-back">
            ← 返回
          </Link>
        </div>
        <ZoneInvite zoneName={ZONE_NAME} onEnter={enterZone} />
      </div>
    );
  }

  if (!introDone) {
    return (
      <div className="zone-ielts mx-auto min-w-0 max-w-6xl px-4 pb-8">
        <ZoneIntro zone="ielts" zoneName={ZONE_NAME} zoneSubtitle="今天的目標：3 份聽力・10 個單字・1 篇 VOA" logoSrc="/ielts-zone-logo.webp" onDone={() => setIntroDone(true)} />
      </div>
    );
  }

  // 正式測驗區：選好類別與模式後才進入。這裡只有測驗——沒有總覽、沒有
  // 其他區塊、沒有底下導覽、沒有浮動助理，沿用沉浸式專注環境。
  if (examView) {
    return (
      <div className="zone-ielts mx-auto min-w-0 max-w-6xl space-y-5 px-4 pb-8">
        <div className="zone-back-row items-center justify-between">
          <button type="button" onClick={exitExam} className="zone-back">
            ← 離開測驗
          </button>
          <span className="rounded-full border border-[#7cc7e8] bg-[var(--mint-sky-soft)] px-3 py-1 text-xs font-bold text-[#0b6fa4]">
            正式測驗・專注模式
          </span>
        </div>

        {examView === "listening" && !selectedSetId && (
          <EmptyState title="尚未選擇聽力練習" hint="請回到選擇畫面，先選一份練習和模式再進入測驗。" />
        )}
        {examView === "listening" && selectedSetId && (
          <Card
            title={set?.title ?? "聽力練習載入中…"}
            subtitle={`模式：${LISTENING_MODE_META[mode].label} — ${LISTENING_MODE_META[mode].tagline}。先聽音檔，再回答下列題目；全部作答後按交卷。`}
          >
            {detail.loading && <Skeleton lines={6} />}
            {detail.error && <ErrorState message={detail.error} onRetry={detail.reload} />}
            {set && (
              <div className="space-y-5">
                <ToeicPart1Photo zone={set.zone} part={set.part} sortOrder={selectedSetSortOrder} title={set.title} />
                <ListeningPlayer
                  key={`${set.id}:${mode}:${practiceRound}`}
                  segments={segments}
                  questions={set.questions}
                  mode={mode}
                  lang="en-GB"
                  rate={rate}
                  onRateChange={setRate}
                  onSegmentChange={handleSegmentChange}
                  onStatusChange={setPlayerStatus}
                />
                {!result && LISTENING_MODE_META[mode].transcriptBeforeSubmit && (
                  <div>
                    <Button variant="outline" size="sm" onClick={() => setShowTranscript((value) => !value)}>
                      {showTranscript ? "隱藏逐字稿" : "顯示逐字稿"}
                    </Button>
                    {showTranscript && (
                      <div className="mt-3 max-h-72 overflow-y-auto whitespace-pre-wrap rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-4 text-sm leading-7 text-[#334155]">
                        {set.script}
                      </div>
                    )}
                  </div>
                )}
                <ZoneAssistant zone="ielts" context={{ setId: set.id, script: set.script }} />
                {!result && (
                  <div className="space-y-4">
                    {mode !== "relaxed" && playerStatus === "playing" && timeLeft !== null && (
                      <p className="rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2 text-sm font-bold tabular-nums" aria-live="polite">
                        第 {currentQ + 1} 題剩餘時間：{timeLeft} 秒
                        {mode === "exam" ? "（時間到會鎖定這題並自動切到下一題）" : "（只是建議配速，時間到不會鎖定）"}
                      </p>
                    )}
                    {set.questions.map((q) => {
                      const isCurrent = q.qIndex === currentQ;
                      const locked = lockedQs.includes(q.qIndex);
                      const fb = feedback[q.qIndex];
                      return (
                        <div
                          key={q.qIndex}
                          ref={(el) => {
                            questionRefs.current.set(q.qIndex, el);
                          }}
                          className={`rounded-2xl border p-4 ${isCurrent ? "border-[#1cb0f6] bg-[var(--mint-sky-soft)] ring-2 ring-[#7cc7e8]" : focusedQ === q.qIndex ? "border-amber-300/70 bg-amber-300/[.05] ring-2 ring-amber-300/50" : "border-[var(--mint-line)] bg-white"}`}
                        >
                          <div className="flex flex-wrap items-center gap-2">
                            <p className="min-w-0 flex-1 break-words text-sm font-bold leading-6">
                              第 {q.qIndex + 1} 題・{q.question}
                            </p>
                            {isCurrent && <Badge tone="cyan">播放中</Badge>}
                            {locked && <Badge tone="rose">時間到，已鎖定</Badge>}
                          </div>
                          {mode === "training" && suggestNext && isCurrent && (
                            <p className="mt-2 text-xs font-bold text-[#92400e]">建議前往下一題（只是建議，這題還可以繼續作答）。</p>
                          )}
                          <div className="mt-3 grid gap-2 sm:grid-cols-2">
                            {q.options.map((option) => {
                              const picked = answers[q.qIndex] === option;
                              return (
                                <button
                                  key={option}
                                  disabled={locked}
                                  onClick={() => pickAnswer(q.qIndex, option)}
                                  className={`min-h-11 rounded-xl border px-3 py-3 text-left text-sm font-semibold transition disabled:cursor-not-allowed disabled:opacity-50 ${picked ? "border-[#0b6fa4] bg-[#0b6fa4] text-white" : "border-[var(--mint-line)] hover:border-[#7cc7e8]"}`}
                                >
                                  {option}
                                </button>
                              );
                            })}
                          </div>
                          {feedbackBusy[q.qIndex] && <p className="mt-2 text-xs text-muted">檢查中…</p>}
                          {fb && (
                            <div className={`mt-3 rounded-xl border p-3 text-sm leading-6 ${fb.correct ? "border-[#a7f3d0] bg-[#ecfdf5]" : "border-[#fecaca] bg-[#fef2f2]"}`}>
                              <p className="font-bold">{fb.correct ? "✓ 答對了" : `✗ 答錯了，正確答案：${fb.correctAnswer}`}</p>
                              {fb.explanation && <p className="mt-1 text-xs text-muted">解析：{fb.explanation}</p>}
                            </div>
                          )}
                        </div>
                      );
                    })}
                    {set.questions.length === 0 && <EmptyState title="這份練習目前沒有題目" hint="請選擇其他練習，或等管理員補上題目。" />}
                    {submitError && <p className="rounded-xl bg-[var(--mint-red-soft)] p-3 text-sm text-[#b3261e]">{submitError}</p>}
                    <div className="flex flex-wrap gap-2">
                      <Button disabled={set.questions.length === 0} loading={submitBusy} onClick={() => void submit()}>
                        {mode === "relaxed" ? "完成聽力" : "交卷"}
                      </Button>
                      <Button variant="ghost" onClick={exitExam}>
                        回到選擇畫面
                      </Button>
                    </div>
                  </div>
                )}
                {result && (
                  <div className="space-y-4">
                    {mode === "relaxed" ? (
                      <div>
                        <p className="text-2xl font-black text-[var(--mint-teal-dark)]">完成了這份聽力，輕鬆聽就是進步</p>
                        <p className="mt-2 text-sm leading-6 text-muted">
                          這次答對 {result.score} / {result.total} 題（{result.total > 0 ? Math.round((result.score / result.total) * 100) : 0}%）。無壓力模式不計入正式紀錄，錯題也不會進入錯題本。
                        </p>
                      </div>
                    ) : (
                      <div>
                        <p className="text-4xl font-black text-[#92400e]">
                          {result.score} / {result.total}
                          <span className="ml-2 text-xl">（{result.total > 0 ? Math.round((result.score / result.total) * 100) : 0}%）</span>
                        </p>
                        <p className="mt-1 text-xs text-muted">原始答對題數與百分比，僅供參考；不換算雅思級分。</p>
                      </div>
                    )}
                    <div className="space-y-2">
                      {set.questions.map((q) => {
                        const item = result.results.find((entry) => entry.qIndex === q.qIndex);
                        const picked = answers[q.qIndex];
                        return (
                          <div key={q.qIndex} className={`rounded-xl border p-3 text-sm leading-6 ${item?.correct ? "border-[#a7f3d0] bg-[#ecfdf5]" : "border-[#fecaca] bg-[#fef2f2]"}`}>
                            <p className="break-words font-semibold">
                              第 {q.qIndex + 1} 題・{q.question}
                            </p>
                            <p className="mt-1 text-xs">
                              你的答案：{picked ?? "未作答"} {item ? (item.correct ? "✓ 答對" : `✗（正確答案：${item.correctAnswer}）`) : ""}
                            </p>
                            {item?.explanation && <p className="mt-1 text-xs text-muted">解析：{item.explanation}</p>}
                          </div>
                        );
                      })}
                    </div>
                    <div className="rounded-xl border border-[var(--mint-line)] bg-[var(--mint-bg-soft)] p-4">
                      <p className="text-sm font-bold text-[#0b6fa4]">逐字稿</p>
                      <p className="mt-2 whitespace-pre-wrap text-sm leading-7 text-[#334155]">{set.script}</p>
                    </div>
                    <div className="flex flex-wrap gap-2">
                      <Button onClick={resetAttemptState}>
                        再練一次
                      </Button>
                      <Button variant="ghost" onClick={exitExam}>
                        回到選擇畫面
                      </Button>
                    </div>
                  </div>
                )}
              </div>
            )}
          </Card>
        )}
        {examView === "reading" && <ReadingSection zone="ielts" />}
        {examView === "voa" && <VoaDaily />}
        {examView === "speaking" && <SpeakingPractice zone="ielts" assistantName="Ivy" />}
        {examView === "pk" && (
          <ZonePk
        zone="ielts"
            setId={selectedSetId ?? undefined}
            setTitle={set?.title}
            attemptId={result?.attemptId ?? null}
            onStartListening={() => selectCategory("listening")}
          />
        )}

        <div className="flex flex-wrap gap-2">
          <Button variant="ghost" onClick={exitExam}>
            回到選擇畫面
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div className="zone-ielts mx-auto min-w-0 max-w-6xl space-y-5 px-4 pb-28 md:pb-8">
      <div className="zone-back-row">
        <Link href="/dashboard" className="zone-back">
          ← 返回
        </Link>
      </div>

      <Card className="overflow-hidden border border-[var(--mint-line)] border-t-[6px] border-t-[#1cb0f6] bg-white" title="IELTS 專區" subtitle="雅思聽力練習、核心單字與每日 VOA 聽力。">
        <div className="flex flex-wrap items-start gap-4">
          <span className="grid h-16 w-16 shrink-0 place-items-center rounded-2xl bg-[var(--mint-sky-soft)] text-[#0b6fa4] sm:h-20 sm:w-20">
            <SymbolIcon name="ielts" size={44} />
          </span>
          {logoOk && (
            <img src="/ielts-zone-logo.webp" alt="IELTS 專區標誌" onError={() => setLogoOk(false)} className="h-16 w-auto rounded-xl object-cover sm:h-20" />
          )}
          <div className="min-w-0 flex-1">
            <p className="text-sm leading-6 text-[#334155]">依 Part 1–4 分類的聽力練習，搭配 IELTS 核心單字與 VOA 每日聽力，每天練一點。</p>
            <p className="mt-2 text-xs leading-5 text-[#92400e]">非官方教材，與 British Council／IDP／Cambridge 無關；分數為練習預估，僅供參考。</p>
            <p className="mt-1 text-xs leading-5 text-muted">本專區分數僅顯示答對題數與百分比，不換算雅思級分。</p>
          </div>
        </div>
      </Card>

      <ZoneSection title="今日" subtitle="今天的進度與目標，來自你的真實紀錄。">
        <Card title="考試倒數" subtitle="目標考試日期只存在你的裝置上（本機儲存），不會上傳。">
          {daysLeft === null ? (
            <div className="flex flex-wrap items-center gap-3">
              <p className="text-sm leading-6 text-muted">還沒設定考試日期。設定後這裡會顯示距離考試還有幾天。</p>
              <label className="flex items-center gap-2 text-sm">
                設定考試日期
                <input type="date" value={examDate} onChange={(event) => changeExamDate(event.target.value)} className="max-w-full min-h-11 rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2 text-sm" />
              </label>
            </div>
          ) : daysLeft > 0 ? (
            <div className="flex flex-wrap items-center gap-3">
              <p className="text-2xl font-black text-[#0b6fa4]">
                距離考試還有 <span className="text-[#92400e]">{daysLeft}</span> 天
              </p>
              <span className="text-xs text-muted">目標日期：{examDate}</span>
              <label className="flex items-center gap-2 text-sm">
                更改日期
                <input type="date" value={examDate} onChange={(event) => changeExamDate(event.target.value)} className="max-w-full min-h-11 rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2 text-sm" />
              </label>
              <Button size="sm" variant="ghost" onClick={() => changeExamDate("")}>
                清除日期
              </Button>
            </div>
          ) : daysLeft === 0 ? (
            <div className="flex flex-wrap items-center gap-3">
              <p className="text-2xl font-black text-[#92400e]">考試就是今天，加油！</p>
              <Button size="sm" variant="ghost" onClick={() => changeExamDate("")}>
                設定下一次考試日期
              </Button>
            </div>
          ) : (
            <div className="flex flex-wrap items-center gap-3">
              <p className="text-sm leading-6 text-muted">設定的考試日期（{examDate}）已經過了，請設定下一次考試日期。</p>
              <label className="flex items-center gap-2 text-sm">
                設定考試日期
                <input type="date" value={examDate} onChange={(event) => changeExamDate(event.target.value)} className="max-w-full min-h-11 rounded-xl border border-[var(--mint-line)] bg-white px-3 py-2 text-sm" />
              </label>
            </div>
          )}
        </Card>

        <Card title="今日目標" subtitle={`${ZONE_DAILY_GOAL_TEXT}。進度來自你今天的真實紀錄。`}>
          {historyQuery.loading || vocabProgress.loading || readingHistoryQuery.loading ? (
            <Skeleton lines={3} />
          ) : (
            <div className="space-y-4">
              <div className="flex flex-wrap items-center gap-5">
                <ProgressRing pct={(goal.listeningSets / ZONE_DAILY_GOAL.listeningSets) * 100} label={`${goal.listeningSets}/${ZONE_DAILY_GOAL.listeningSets}`} sub="聽力份數" />
                <ProgressRing pct={(goal.vocabWords / ZONE_DAILY_GOAL.vocabWords) * 100} label={`${goal.vocabWords}/${ZONE_DAILY_GOAL.vocabWords}`} sub="單字複習" />
                <ProgressRing pct={goal.voaDone ? 100 : 0} label={goal.voaDone ? "完成" : "未完成"} sub="VOA 聽力" />
              <ProgressRing pct={(goal.readingSets / ZONE_DAILY_GOAL.readingSets) * 100} label={`${goal.readingSets}/${ZONE_DAILY_GOAL.readingSets}`} sub="閱讀篇數" />
                <div className="min-w-0">
                  <p className="text-2xl font-black">
                    今日目標 {goal.doneCount}/4・{goal.pct}%
                  </p>
                  <p className="mt-1 text-sm text-muted">
                    連勝 <span className="font-black text-[#92400e]">{streak}</span> 天
                    {streak === 0 ? "（今天完成一次聽力或 VOA 就開始累積）" : ""}
                  </p>
                  <p className="mt-1 text-xs leading-5 text-muted">連勝天數以台北日期計算：有聽力作答或完成 VOA 的日子才算一天；VOA 完成狀態在重新整理後更新。</p>
                </div>
              </div>
              <div className="h-2 overflow-hidden rounded-full bg-[#f1f5f9]">
                <div className="zone-goal-bar h-full rounded-full" style={{ width: `${goal.pct}%` }} />
              </div>
            </div>
          )}
        </Card>

        <ZoneQuota zone="ielts" zoneName={ZONE_NAME} />
      </ZoneSection>

      <ZoneCategoryTabs
        zone="ielts"
        counts={{ listening: 24, vocab: 7298, reading: 12, voa: 14 }}
        active={selectedCategory}
        onSelect={selectCategory}
      />

        {selectedCategory === "listening" && (
          <div className="space-y-5">
            <div id="zone-listening-panel">
              <Card title="聽力練習" subtitle="先選 Part，再選一份練習和模式；選好後按「開始測驗」進入正式測驗區。">
                <div className="space-y-5">
                  <div className="space-y-2">
                    <p className="text-sm font-bold">選擇 Part</p>
                    <div className="flex flex-wrap gap-2" role="group" aria-label="選擇 Part">
                      {PARTS.map(({ part, label }) => (
                        <button
                          key={part}
                          type="button"
                          aria-pressed={selectedPart === part}
                          onClick={() => setSelectedPart(part)}
                          className={`min-h-11 rounded-full border px-4 text-sm font-bold transition ${selectedPart === part ? "border-[#1cb0f6] bg-[var(--mint-sky-soft)] text-[#0b6fa4]" : "border-[var(--mint-line)] bg-white text-[#334155] hover:border-[#cbd5e1]"}`}
                        >
                          {label}
                        </button>
                      ))}
                    </div>
                  </div>
                  {setsQuery.loading && <Skeleton lines={4} />}
                  {setsQuery.error && <ErrorState message={setsQuery.error} onRetry={setsQuery.reload} />}
                  {!setsQuery.loading && !setsQuery.error && (() => {
                    const partSets = sets.filter((entry) => entry.part === selectedPart);
                    const partLabel = PARTS.find((entry) => entry.part === selectedPart)?.label ?? "";
                    if (partSets.length === 0) {
                      return <EmptyState title={`${partLabel}目前沒有練習`} hint="管理員建立聽力練習後，這裡會顯示可練習的題組。" />;
                    }
                    return (
                      <div className="grid gap-2 sm:grid-cols-2">
                        {partSets.map((entry) => (
                          <button
                            key={entry.id}
                            onClick={() => openSet(entry.id)}
                            className={`rounded-2xl border p-4 text-left transition hover:-translate-y-0.5 ${selectedSetId === entry.id ? "border-[#1cb0f6] bg-[var(--mint-sky-soft)]" : "border-[var(--mint-line)] bg-white hover:border-[#7cc7e8]"}`}
                          >
                            <p className="break-words font-bold">{entry.title}</p>
                            <p className="mt-1 text-xs text-muted">
                              {entry.questionCount} 題・{DIFFICULTY_LABEL[entry.difficulty] ?? entry.difficulty}
                            </p>
                          </button>
                        ))}
                      </div>
                    );
                  })()}
                  {selectedSetId && detail.loading && <Skeleton lines={2} />}
                  {selectedSetId && set && (
                    <div className="rounded-2xl border border-[#7cc7e8] bg-[var(--mint-sky-soft)] p-4">
                      <p className="text-sm font-bold">已選：{set.title}</p>
                      <p className="mt-1 text-xs text-muted">
                        {set.questions.length} 題・{DIFFICULTY_LABEL[set.difficulty] ?? set.difficulty}
                      </p>
                    </div>
                  )}
                  <div className="space-y-2" aria-label="作答模式">
                    <p className="text-sm font-bold">選擇模式</p>
                    {modeFirstVisit && <p className="text-xs leading-5 text-[#92400e]">第一次請選一個模式，之後會記住你的選擇。</p>}
                    <div className="grid gap-2 sm:grid-cols-3">
                      {LISTENING_MODES.map((m) => {
                        const meta = LISTENING_MODE_META[m];
                        const selected = mode === m;
                        return (
                          <button
                            key={m}
                            type="button"
                            aria-pressed={selected}
                            onClick={() => switchMode(m)}
                            className={`min-h-11 rounded-2xl border p-3 text-left transition ${selected ? "border-[#1cb0f6] bg-[var(--mint-sky-soft)]" : "border-[var(--mint-line)] bg-white hover:border-[#7cc7e8]"}`}
                          >
                            <span className="block text-sm font-black">{meta.label}</span>
                            <span className="mt-1 block text-xs leading-5 text-muted">{meta.tagline}</span>
                          </button>
                        );
                      })}
                    </div>
                    <p className="text-xs leading-5 text-muted">模擬考試模式音檔僅能播放一次，逐字稿在交卷後顯示。</p>
                  </div>
                  <div className="flex flex-wrap items-center gap-2">
                    <Button disabled={!selectedSetId} onClick={enterListeningExam}>
                      開始測驗 →
                    </Button>
                    {!selectedSetId && <p className="text-xs text-muted">請先從上面選一份練習。</p>}
                  </div>
                </div>
              </Card>
            </div>

            <Card title="錯題本" subtitle="只列出這個專區聽力作答中答錯的題目，附正確答案與解析。無壓力模式的作答不會進入錯題本。">
              <div className="flex flex-wrap gap-2">
                <Button variant="outline" size="sm" onClick={() => setWrongOpen((value) => !value)}>
                  {wrongOpen ? "收起錯題本" : "打開錯題本"}
                </Button>
                {wrongOpen && (
                  <Button variant="ghost" size="sm" onClick={() => void wrongQuery.reload()}>
                    重新整理
                  </Button>
                )}
              </div>
              {wrongOpen && (
                <div className="mt-4 space-y-3">
                  {wrongQuery.loading && <Skeleton lines={4} />}
                  {wrongQuery.error && <ErrorState message={wrongQuery.error} onRetry={wrongQuery.reload} />}
                  {!wrongQuery.loading && !wrongQuery.error && wrongQuery.data && wrongQuery.data.items.length === 0 && (
                    <EmptyState title="目前沒有錯題" hint="在這個專區答錯題目後，錯題會出現在這裡；答對的題目不會列入。" />
                  )}
                  {!wrongQuery.loading && !wrongQuery.error && wrongQuery.data && wrongQuery.data.items.length > 0 && (
                    <>
                      <p className="text-xs text-muted">共 {wrongQuery.data.total} 題錯題（最近 50 次作答內，最多顯示 100 題）。</p>
                      {wrongQuery.data.items.map((item) => (
                        <div key={`${item.attemptId}-${item.qIndex}`} className="rounded-2xl border border-[#fecaca] bg-[#fef2f2] p-4">
                          <p className="break-words text-sm font-bold leading-6">
                            第 {item.qIndex + 1} 題・{item.question}
                          </p>
                          <p className="mt-1 text-xs leading-5 text-muted">{item.setTitle}</p>
                          <p className="mt-2 text-sm leading-6">你的答案：{item.userAnswer}</p>
                          <p className="mt-1 text-sm leading-6">
                            正確答案：<span className="font-bold text-[var(--mint-teal-dark)]">{item.correctAnswer}</span>
                          </p>
                          {item.explanation && <p className="mt-1 text-xs leading-5 text-muted">解析：{item.explanation}</p>}
                          <div className="mt-3">
                            <Button
                              size="sm"
                              variant="outline"
                              onClick={() => {
                                openSet(item.setId);
                                document.getElementById("zone-listening-panel")?.scrollIntoView({ behavior: "smooth", block: "start" });
                              }}
                            >
                              再練一次（回到這份練習）
                            </Button>
                          </div>
                        </div>
                      ))}
                    </>
                  )}
                </div>
              )}
            </Card>

            <Card title="聽力紀錄" subtitle="聽力作答紀錄，來自真實紀錄。">
              {historyQuery.loading && <Skeleton lines={3} />}
              {historyQuery.error && <ErrorState message={historyQuery.error} onRetry={historyQuery.reload} />}
              {!historyQuery.loading && !historyQuery.error && historyQuery.data && historyQuery.data.attempts.length === 0 && (
                <p className="mt-2 text-sm leading-6 text-muted">還沒有聽力作答紀錄；完成一次交卷後，這裡會顯示最近的成績。</p>
              )}
              {!historyQuery.loading && !historyQuery.error && historyQuery.data && historyQuery.data.attempts.length > 0 && (
                <div className="mt-3 space-y-1.5">
                  {historyQuery.data.attempts.slice(0, 8).map((attempt) => (
                    <p key={attempt.id} className="text-sm leading-6">
                      {attempt.setTitle}：{attempt.score}/{attempt.total}（{attempt.total > 0 ? Math.round((attempt.score / attempt.total) * 100) : 0}%）
                      <span className="text-xs text-muted">・{MODE_BADGE_LABEL[attempt.mode] ?? attempt.mode}</span>
                    </p>
                  ))}
                </div>
              )}
            </Card>
          </div>
        )}

        {selectedCategory === "vocab" && (
          <Card title="單字" subtitle="先練核心單字，聽力遇到生字會少一點。">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="min-w-0">
                <p className="font-bold">{VOCAB_SET_TITLE}</p>
                <p className="mt-1 text-xs text-muted">
                  {vocabProgress.loading
                    ? "進度載入中…"
                    : vocabProgress.data
                      ? `已複習 ${reviewedCount ?? 0} 字・待複習 ${vocabProgress.data.dueCount} 字`
                      : "進度暫時無法載入，仍可直接前往單字學習。"}
                </p>
                <p className="mt-1 text-xs text-muted">單字資料來源：Word Atlas (CC BY 4.0)</p>
                <p className="mt-1 text-xs text-muted">單字複習免費、不扣額度；請從儀表板前往單字學習，完成後回到這裡繼續。</p>
              </div>
            </div>
          </Card>
        )}

        {selectedCategory === "reading" && (
          <Card title="閱讀練習" subtitle="文章閱讀與題目作答，選好後進入正式測驗區。">
            <p className="text-sm leading-6 text-muted">共 12 篇閱讀文章。按開始後進入正式測驗區，在專注環境裡讀文章、做題目。</p>
            <div className="mt-3">
              <Button onClick={() => setExamView("reading")}>開始閱讀 →</Button>
            </div>
          </Card>
        )}

        {selectedCategory === "voa" && (
          <Card title="VOA 每日聽力" subtitle="每天一篇 VOA Learning English，先聽再看逐字稿。">
            <p className="text-sm leading-6 text-muted">今天的故事在正式測驗區裡等你：先完整聽一次，再對照逐字稿檢查沒聽懂的地方，聽完按「完成今日聽力」記錄。</p>
            <div className="mt-3">
              <Button onClick={() => setExamView("voa")}>開始今日 VOA →</Button>
            </div>
          </Card>
        )}

        {selectedCategory === "speaking" && (
          <Card title="口說練習" subtitle="和 Ivy 進行口說對話，依考試流程分段進行。">
            <p className="text-sm leading-6 text-muted">按開始後進入正式測驗區：選主題、開始一場練習，對話內容與總結和文字輸入完全相同。</p>
            <div className="mt-3">
              <Button onClick={() => setExamView("speaking")}>開始口說練習 →</Button>
            </div>
          </Card>
        )}

        {selectedCategory === "pk" && (
          <Card title="PK 挑戰" subtitle="和好友比同一份聽力成績。">
            <p className="text-sm leading-6 text-muted">非同步挑戰：雙方在各自的時間完成同一份聽力，完成後才比成績。按進入後在正式測驗區建立或加入挑戰。</p>
            <div className="mt-3">
              <Button onClick={() => setExamView("pk")}>進入 PK →</Button>
            </div>
          </Card>
        )}
      {selectedCategory === "sharing" && (
      <ZoneSection title="隊友與分享" subtitle="和你一起進專區的好友進度，以及好友能不能看到你的進度。" defaultOpen={teammate !== null}>
        {teammate && (
          <Card title="隊友進度" subtitle={`和 ${teammate.displayName} 一起進來，只顯示對方允許分享的部分。`}>
            {teammateQuery.loading && <Skeleton lines={3} />}
            {teammateQuery.error && <ErrorState message={teammateQuery.error} onRetry={teammateQuery.reload} />}
            {teammateQuery.data && !teammateQuery.data.shared && (
              <p className="text-sm leading-6 text-muted">
                {teammateQuery.data.reason === "not_referred"
                  ? "這位好友不是透過你的邀請連結加入的，所以看不到他的專區進度。"
                  : `${teammate.displayName} 尚未允許好友查看他的專區進度。對方在專區開啟「允許好友查看我的專區進度」後，這裡才會顯示。`}
              </p>
            )}
            {teammateQuery.data?.shared && (
              <div className="space-y-3 text-sm">
                <p>
                  <span className="font-bold">{teammateQuery.data.displayName}</span>・連勝 {teammateQuery.data.streak} 天・累計 {teammateQuery.data.attempts} 次聽力作答
                  {teammateQuery.data.avgPct !== null ? `・平均答對率 ${teammateQuery.data.avgPct}%` : ""}
                  {teammateQuery.data.best ? `・最佳成績 ${teammateQuery.data.best.score}/${teammateQuery.data.best.total}` : ""}
                </p>
                {teammateQuery.data.recent.length > 0 && (
                  <div className="space-y-1.5">
                    {teammateQuery.data.recent.map((item) => (
                      <p key={item.id} className="text-xs leading-5 text-muted">
                        {item.setTitle}：{item.score}/{item.total}（{item.total > 0 ? Math.round((item.score / item.total) * 100) : 0}%）
                      </p>
                    ))}
                  </div>
                )}
              </div>
            )}
          </Card>
        )}

        <Card title="分享設定" subtitle="決定好友能不能在組隊時看到你的專區進度。">
          {sharingQuery.loading && <Skeleton lines={2} />}
          {sharingQuery.error && <ErrorState message={sharingQuery.error} onRetry={sharingQuery.reload} />}
          {sharingQuery.data && (
            <div className="space-y-2 text-sm leading-6">
              <label className="flex cursor-pointer items-start gap-3">
                <input
                  type="checkbox"
                  checked={sharingQuery.data.shareProgress}
                  disabled={sharingBusy}
                  onChange={(event) => void toggleSharing(event.target.checked)}
                  className="mt-1 h-4 w-4 shrink-0 accent-[#1cb0f6]"
                />
                <span>允許好友查看我的專區進度</span>
              </label>
              <p className="text-xs leading-5 text-muted">
                預設關閉。開啟後，透過你的邀請連結加入、並和你一起進專區的好友，才能看到你的聽力次數、平均答對率與連勝天數；他們永遠看不到你的逐題答案與錯題內容。
              </p>
              {sharingQuery.data.unconfigured && (
                <p className="text-xs leading-5 text-[#92400e]">分享設定尚未就緒（migration 0153 還沒執行）：目前一律視為不分享，等 migration 執行後才能開啟。</p>
              )}
            </div>
          )}
        </Card>
      </ZoneSection>
      )}


      <ZoneBottomNav zone="ielts" active={selectedCategory} onSelect={selectCategory} onOpenAssistant={() => setAssistantOpen(true)} />
      <ZoneAssistantFab zone="ielts" open={assistantOpen} onOpenChange={setAssistantOpen} />
    </div>
  );
}
