"use client";

import { useEffect, useRef, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";
import { getCivicsQuestionImages } from "@/lib/civics-question-images";
import { isMissingTableError } from "@/lib/content-errors";
import { LISTENING_MODE_META, LISTENING_MODES, type ListeningMode } from "@/lib/listening-sync";

/**
 * Reading section for the IELTS / TOEIC zones (Phase 2 starter bank).
 *
 * Flow (Wei 2026-12-08): SELECT first, then enter the formal zone.
 * 1) 選擇畫面 — pick a passage (and a mode: 訓練／模擬考／無壓力) first.
 *    No passage text and no questions are shown here.
 * 2) 正式閱讀區 — the immersive focus zone: only the chosen passage,
 *    its questions, a mode badge, and (in exam mode) a countdown. The
 *    passage list and mode picker are gone until you leave.
 * 3) 成績 — raw score only (correct count + %), never converted to a
 *    band or TOEIC score. Leaving returns to the selection screen.
 *
 * All passages and questions are ORIGINAL StudyNova content (migration
 * 0157: 12 passages per zone, 4 questions each).
 */

type ReadingZone = "ielts" | "toeic";
type Stage = "select" | "formal";

type PassageListItem = { id: string; zone: string; category: string; title: string; difficulty: string; questionCount: number };
type PassageList = { passages: PassageListItem[] };
type PublicQuestion = { qIndex: number; question: string; options: string[] };
type PassageDetail = { id: string; zone: string; category: string; title: string; passage: string; difficulty: string; questions: PublicQuestion[] };
type PassageResponse = { passage: PassageDetail };
type SubmitResult = { score: number; total: number; results: Array<{ qIndex: number; correct: boolean; correctAnswer: string; explanation: string }>; attemptId: string };
type CheckResult = { correct: boolean; correctAnswer: string; explanation: string };

const CATEGORY_LABEL: Record<string, string> = {
  academic: "學術類",
  general: "一般訓練類",
  workplace: "職場溝通",
  business: "商業文件",
  grammar: "文法單元",
  "reading-test": "閱讀測驗",
  civics: "公民段考",
};

const CATEGORIES: Record<ReadingZone, string[]> = {
  ielts: ["academic", "general"],
  toeic: ["workplace", "business", "grammar", "reading-test", "civics"],
};

const DIFFICULTY_LABEL: Record<string, string> = { normal: "一般", hard: "較難" };

const DISCLAIMER: Record<ReadingZone, string> = {
  ielts: "非官方教材，與 British Council／IDP／Cambridge 無關；分數為原始答對題數，僅供參考，不換算雅思級分。",
  toeic: "非官方教材，與 ETS 無關；分數為原始答對題數，僅供參考，不換算多益分數。",
};

// Civics exam (0162, category 'civics', carried in the TOEIC zone): the
// TOEIC disclaimer above would be wrong here ("不換算多益分數" on a 公民
// paper), so the civics passage overrides it wherever it is shown.
const CIVICS_DISCLAIMER =
  "明倫高中 113-1 期末考 公民與社會原題（每題 2 分，滿分 100 分）；分數為原始答對題數，僅供參考。";

/**
 * Figures attached to a reading question (currently only the Civics exam
 * Q31 圖1/圖2). A missing file hides silently and shows a muted line
 * instead — never a broken-image icon.
 */
function QuestionImages({ title, qIndex }: { title: string; qIndex: number }) {
  const images = getCivicsQuestionImages(title, qIndex);
  const [failed, setFailed] = useState<Record<string, boolean>>({});
  if (images.length === 0) return null;
  return (
    <div className="mt-3 space-y-2">
      {images.map((img) =>
        failed[img.src] ? (
          <p key={img.src} className="text-xs text-muted">
            （題目圖片尚未上傳：{img.src}）
          </p>
        ) : (
          <img
            key={img.src}
            src={img.src}
            alt={img.alt}
            className="max-w-full rounded-xl border border-[#e2e8f0]"
            onError={() => setFailed((prev) => ({ ...prev, [img.src]: true }))}
          />
        ),
      )}
    </div>
  );
}

/**
 * Exam mode: 20 minutes base; full reading tests get ~45s per question
 * (TOEIC reading pace: 100 questions / 75 minutes). Existing 4-question
 * passages stay at 20 minutes. Training only suggests this pace.
 */
const EXAM_BASE_SECONDS = 20 * 60;
const EXAM_SECONDS_PER_QUESTION = 45;
function examSecondsFor(questionCount: number): number {
  return Math.max(EXAM_BASE_SECONDS, questionCount * EXAM_SECONDS_PER_QUESTION);
}

function formatCountdown(totalSeconds: number): string {
  const minutes = Math.floor(totalSeconds / 60);
  const seconds = totalSeconds % 60;
  return `${minutes}:${String(seconds).padStart(2, "0")}`;
}

export default function ReadingSection({ zone }: { zone: ReadingZone }) {
  const toast = useToast();
  const accent = zone === "ielts" ? "cyan" : "violet";
  const selectedRing =
    zone === "ielts" ? "border-cyan-300/70 bg-cyan-300/10" : "border-violet-300/70 bg-violet-300/10";
  const hoverRing =
    zone === "ielts" ? "hover:border-cyan-300/35" : "hover:border-violet-300/35";

  // ---- Stage 1: selection ----
  const [stage, setStage] = useState<Stage>("select");
  const [category, setCategory] = useState<string | null>(null);
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [mode, setMode] = useState<ListeningMode>("training");
  const listQuery = useApi<PassageList>(
    `/reading/passages?zone=${zone}${category ? `&category=${category}` : ""}`,
    [zone, category],
  );
  const passages = listQuery.data?.passages ?? [];
  const selectedPassage = passages.find((p) => p.id === selectedId) ?? null;

  // ---- Stage 2: formal zone ----
  const detail = useApi<PassageResponse>(stage === "formal" && selectedId ? `/reading/passages/${selectedId}` : null, [stage, selectedId]);
  const passage = detail.data?.passage ?? null;
  const [answers, setAnswers] = useState<Record<number, string>>({});
  const answersRef = useRef<Record<number, string>>({});
  const [feedback, setFeedback] = useState<Record<number, CheckResult>>({});
  const [feedbackBusy, setFeedbackBusy] = useState<Record<number, boolean>>({});
  const [result, setResult] = useState<SubmitResult | null>(null);
  const [submitBusy, setSubmitBusy] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [secondsLeft, setSecondsLeft] = useState(EXAM_BASE_SECONDS);
  const submittedRef = useRef(false);
  const examSecondsSetRef = useRef<string | null>(null);

  const pickAnswer = (qIndex: number, option: string) => {
    if (result) return;
    setAnswers((prev) => {
      const next = { ...prev, [qIndex]: option };
      answersRef.current = next;
      return next;
    });
  };

  const enterFormal = () => {
    if (!selectedId) return;
    setAnswers({});
    answersRef.current = {};
    setFeedback({});
    setFeedbackBusy({});
    setResult(null);
    setSubmitError(null);
    setSecondsLeft(EXAM_BASE_SECONDS);
    submittedRef.current = false;
    examSecondsSetRef.current = null;
    setStage("formal");
  };

  const leaveFormal = () => {
    setStage("select");
    setResult(null);
    setSubmitError(null);
  };

  const submit = async () => {
    if (!passage || submitBusy || submittedRef.current) return;
    submittedRef.current = true;
    setSubmitBusy(true);
    setSubmitError(null);
    try {
      const ordered = passage.questions.map((q) => answersRef.current[q.qIndex] ?? "");
      const data = await apiPost<SubmitResult>(`/reading/passages/${passage.id}/submit`, { answers: ordered, mode });
      setResult(data);
    } catch (error) {
      submittedRef.current = false;
      setSubmitError(error instanceof Error ? error.message : "交卷失敗，請稍後再試");
    } finally {
      setSubmitBusy(false);
    }
  };
  const submitRef = useRef(submit);
  // Keep the latest submit in the ref (after render, not during it) so
  // the exam countdown can auto-submit with fresh answers.
  useEffect(() => {
    submitRef.current = submit;
  });

  // Exam length follows the loaded passage (declared before the countdown
  // effect so the timer starts with the right length, not the 20-min base).
  useEffect(() => {
    if (stage !== "formal" || mode !== "exam" || !passage || result) return;
    if (examSecondsSetRef.current === passage.id) return;
    examSecondsSetRef.current = passage.id;
    setSecondsLeft(examSecondsFor(passage.questions.length));
  }, [stage, mode, passage, result]);

  // Exam countdown: forced timer, auto-submits at zero. Training only
  // suggests the same pace and never locks anything.
  useEffect(() => {
    if (stage !== "formal" || mode !== "exam" || result || !passage) return;
    const timer = window.setInterval(() => {
      setSecondsLeft((prev) => {
        if (prev <= 1) {
          window.clearInterval(timer);
          void submitRef.current();
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => window.clearInterval(timer);
  }, [stage, mode, result, passage]);

  const checkOne = async (qIndex: number) => {
    const answer = answers[qIndex];
    if (!passage || !answer || feedback[qIndex] || feedbackBusy[qIndex]) return;
    setFeedbackBusy((prev) => ({ ...prev, [qIndex]: true }));
    try {
      const data = await apiPost<CheckResult>(`/reading/passages/${passage.id}/check`, { qIndex, answer, mode: "training" });
      setFeedback((prev) => ({ ...prev, [qIndex]: data }));
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "檢查失敗，請稍後再試");
    } finally {
      setFeedbackBusy((prev) => ({ ...prev, [qIndex]: false }));
    }
  };

  const pct = result && result.total > 0 ? Math.round((result.score / result.total) * 100) : 0;

  return (
    <Card
      title={stage === "formal" ? "正式閱讀區" : "閱讀練習"}
      subtitle={
        stage === "formal"
          ? "正式測驗區：請專心閱讀與作答。離開正式區會回到選擇畫面。"
          : "先選一篇文章和一個模式，再進入正式閱讀區。"
      }
    >
      <p className="mb-4 text-xs leading-5 text-[#92400e]">
        {stage === "formal" && passage?.category === "civics"
          ? CIVICS_DISCLAIMER
          : category === "civics"
            ? CIVICS_DISCLAIMER
            : DISCLAIMER[zone]}
      </p>

      {stage === "select" && (
        <div className="space-y-5">
          <div className="space-y-2" aria-label="選擇文章分類">
            <p className="text-sm font-bold">1・選擇文章分類</p>
            <div className="flex flex-wrap gap-2">
              <button
                type="button"
                aria-pressed={category === null}
                onClick={() => setCategory(null)}
                className={`min-h-11 rounded-xl border px-3 py-2 text-sm font-semibold ${category === null ? selectedRing : "border-[#e2e8f0] hover:border-white/30"}`}
              >
                全部
              </button>
              {CATEGORIES[zone].map((c) => (
                <button
                  key={c}
                  type="button"
                  aria-pressed={category === c}
                  onClick={() => setCategory(c)}
                  className={`min-h-11 rounded-xl border px-3 py-2 text-sm font-semibold ${category === c ? selectedRing : "border-[#e2e8f0] hover:border-white/30"}`}
                >
                  {CATEGORY_LABEL[c] ?? c}
                </button>
              ))}
            </div>
          </div>

          <div className="space-y-2" aria-label="選擇文章">
            <p className="text-sm font-bold">2・選擇文章</p>
            {listQuery.loading && <Skeleton lines={4} />}
            {listQuery.error && !isMissingTableError(listQuery.error) && (
              <ErrorState message={listQuery.error} onRetry={listQuery.reload} />
            )}
            {listQuery.error && isMissingTableError(listQuery.error) && (
              <EmptyState
                title="目前沒有閱讀文章"
                hint="閱讀文章尚未上架，請稍後再回來看看。"
                action={
                  <Button size="sm" variant="outline" onClick={() => void listQuery.reload()}>
                    重新整理
                  </Button>
                }
              />
            )}
            {!listQuery.loading && !listQuery.error && passages.length === 0 && (
              <EmptyState title="目前沒有閱讀文章" hint="閱讀文章尚未上架，請稍後再回來看看。" />
            )}
            {!listQuery.loading && !listQuery.error && passages.length > 0 && (
              <div className="grid gap-2 sm:grid-cols-2">
                {passages.map((entry) => (
                  <button
                    key={entry.id}
                    type="button"
                    aria-pressed={selectedId === entry.id}
                    onClick={() => setSelectedId(entry.id)}
                    className={`rounded-2xl border p-4 text-left transition hover:-translate-y-0.5 ${selectedId === entry.id ? selectedRing : `border-[#e2e8f0] bg-[#f7f9fc] ${hoverRing}`}`}
                  >
                    <p className="break-words font-bold">{entry.title}</p>
                    <p className="mt-1 text-xs text-muted">
                      {CATEGORY_LABEL[entry.category] ?? entry.category}・{entry.questionCount} 題・{DIFFICULTY_LABEL[entry.difficulty] ?? entry.difficulty}
                    </p>
                  </button>
                ))}
              </div>
            )}
          </div>

          <div className="space-y-2" aria-label="選擇模式">
            <p className="text-sm font-bold">3・選擇模式</p>
            <div className="grid gap-2 sm:grid-cols-3">
              {LISTENING_MODES.map((m) => {
                const meta = LISTENING_MODE_META[m];
                const selected = mode === m;
                return (
                  <button
                    key={m}
                    type="button"
                    aria-pressed={selected}
                    onClick={() => setMode(m)}
                    className={`min-h-11 rounded-2xl border p-3 text-left transition ${selected ? selectedRing : "border-[#e2e8f0] bg-[#f7f9fc] hover:border-white/30"}`}
                  >
                    <span className="block text-sm font-black">{meta.label}</span>
                    <span className="mt-1 block text-xs leading-5 text-muted">{meta.tagline}</span>
                  </button>
                );
              })}
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <Button disabled={!selectedPassage} onClick={enterFormal}>
              進入正式閱讀區
            </Button>
            {selectedPassage && (
              <p className="text-sm text-muted">
                已選：{selectedPassage.title}・{LISTENING_MODE_META[mode].label}
              </p>
            )}
            {!selectedPassage && <p className="text-sm text-muted">請先選一篇文章。</p>}
          </div>
        </div>
      )}

      {stage === "formal" && (
        <div className="space-y-5">
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone={accent}>{LISTENING_MODE_META[mode].label}</Badge>
            {mode === "exam" && !result && (
              <p className="rounded-xl border border-[#e2e8f0] bg-[#f7f9fc] px-3 py-2 text-sm font-bold tabular-nums" aria-live="polite">
                剩餘時間：{formatCountdown(secondsLeft)}（時間到自動交卷）
              </p>
            )}
            {mode === "training" && !result && passage && <p className="text-xs text-muted">建議 {Math.ceil(examSecondsFor(passage.questions.length) / 60)} 分鐘內完成（只是建議，時間到不會鎖定）。</p>}
            <span className="flex-1" />
            <Button variant="ghost" size="sm" onClick={leaveFormal}>
              離開正式區
            </Button>
          </div>

          {detail.loading && <Skeleton lines={6} />}
          {detail.error && <ErrorState message={detail.error} onRetry={detail.reload} />}
          {passage && !result && (
            <div className="space-y-5">
              <div>
                <h3 className="break-words text-lg font-black text-[#1e293b]">{passage.title}</h3>
                <p className="mt-1 text-xs text-muted">
                  {CATEGORY_LABEL[passage.category] ?? passage.category}・{passage.questions.length} 題・{DIFFICULTY_LABEL[passage.difficulty] ?? passage.difficulty}
                </p>
                <div className="mt-3 max-h-96 overflow-y-auto whitespace-pre-wrap rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-4 text-sm leading-7 text-[#334155]">
                  {passage.passage}
                </div>
              </div>
              {passage.questions.map((q) => {
                const fb = feedback[q.qIndex];
                const picked = answers[q.qIndex];
                return (
                  <div key={q.qIndex} className="rounded-2xl border border-[#e2e8f0] bg-[#f7f9fc] p-4">
                    <p className="break-words text-sm font-bold leading-6">
                      第 {q.qIndex + 1} 題・{q.question}
                    </p>
                    <QuestionImages title={passage.title} qIndex={q.qIndex} />
                    <div className="mt-3 grid gap-2 sm:grid-cols-2">
                      {q.options.map((option) => {
                        const isPicked = picked === option;
                        return (
                          <button
                            key={option}
                            type="button"
                            onClick={() => pickAnswer(q.qIndex, option)}
                            className={`min-h-11 rounded-xl border px-3 py-3 text-left text-sm font-semibold transition ${isPicked ? selectedRing : "border-[#e2e8f0] hover:border-white/30"}`}
                          >
                            {option}
                          </button>
                        );
                      })}
                    </div>
                    {mode === "training" && !fb && (
                      <div className="mt-3">
                        <Button variant="outline" size="sm" disabled={!picked || feedbackBusy[q.qIndex]} onClick={() => void checkOne(q.qIndex)}>
                          {feedbackBusy[q.qIndex] ? "檢查中…" : "檢查這題"}
                        </Button>
                      </div>
                    )}
                    {fb && (
                      <div className={`mt-3 rounded-xl border p-3 text-sm leading-6 ${fb.correct ? "border-emerald-300/30 bg-emerald-300/[.06]" : "border-red-300/30 bg-red-300/[.06]"}`}>
                        <p className="font-bold">{fb.correct ? "✓ 答對了" : `✗ 答錯了，正確答案：${fb.correctAnswer}`}</p>
                        {fb.explanation && <p className="mt-1 text-xs text-muted">解析：{fb.explanation}</p>}
                      </div>
                    )}
                  </div>
                );
              })}
              {passage.questions.length === 0 && <EmptyState title="這篇文章目前沒有題目" hint="請回到選擇畫面換一篇文章。" />}
              {submitError && <p className="rounded-xl bg-red-300/10 p-3 text-sm text-red-100">{submitError}</p>}
              <div className="flex flex-wrap gap-2">
                <Button disabled={passage.questions.length === 0} loading={submitBusy} onClick={() => void submit()}>
                  {mode === "relaxed" ? "完成閱讀" : "交卷"}
                </Button>
                <Button variant="ghost" onClick={leaveFormal}>
                  回到選擇畫面
                </Button>
              </div>
            </div>
          )}

          {passage && result && (
            <div className="space-y-4">
              {mode === "relaxed" ? (
                <div>
                  <p className="text-2xl font-black text-[#2f7a00]">完成了這篇閱讀，輕鬆讀就是進步</p>
                  <p className="mt-2 text-sm leading-6 text-muted">
                    這次答對 {result.score} / {result.total} 題（{pct}%）。無壓力模式不計入正式紀錄，錯題也不會進入錯題本。
                  </p>
                </div>
              ) : (
                <div>
                  <p className="text-4xl font-black text-[#92400e]">
                    {result.score} / {result.total}
                    <span className="ml-2 text-xl">（{pct}%）</span>
                  </p>
                  <p className="mt-1 text-xs text-muted">原始答對題數與百分比，僅供參考；{passage.category === "civics" ? "每題 2 分，滿分 100 分。" : zone === "ielts" ? "不換算雅思級分。" : "不換算多益分數。"}</p>
                  {mode === "exam" && <p className="mt-1 text-xs text-muted">模擬考成績已計入正式紀錄。</p>}
                </div>
              )}
              <div className="space-y-2">
                {passage.questions.map((q) => {
                  const item = result.results.find((entry) => entry.qIndex === q.qIndex);
                  const picked = answers[q.qIndex];
                  return (
                    <div key={q.qIndex} className={`rounded-xl border p-3 text-sm leading-6 ${item?.correct ? "border-emerald-300/30" : "border-red-300/30"}`}>
                      <p className="break-words font-semibold">
                        第 {q.qIndex + 1} 題・{q.question}
                      </p>
                      <QuestionImages title={passage.title} qIndex={q.qIndex} />
                      <p className="mt-1 text-xs">
                        你的答案：{picked ?? "未作答"} {item ? (item.correct ? "✓ 答對" : `✗（正確答案：${item.correctAnswer}）`) : ""}
                      </p>
                      {item?.explanation && <p className="mt-1 text-xs text-muted">解析：{item.explanation}</p>}
                    </div>
                  );
                })}
              </div>
              <div className="flex flex-wrap gap-2">
                <Button onClick={leaveFormal}>返回選擇畫面</Button>
                <Button variant="outline" onClick={enterFormal}>
                  再做一次這篇
                </Button>
              </div>
            </div>
          )}
        </div>
      )}
    </Card>
  );
}
