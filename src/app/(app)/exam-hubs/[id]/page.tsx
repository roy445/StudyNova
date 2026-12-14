"use client";
// Exam hub detail page: timed exam only. No vocabulary here (Wei 2026-12-11:
// only English has vocabulary; the exam-prep zone must not show words).
// Vocabulary lives in the standalone 單字區 (/exam-vocabulary), not here.
//
// Timed-exam UX (Wei 2026-12-11 22:00/22:01):
// - Start shows immediate feedback (spinner + progress bar + step text)
//   while the start calls run; the button cannot be double-clicked. The two
//   start calls are independent (questions do not need the session), so they
//   run in parallel instead of sequentially.
// - A question palette above the question card lists every question number;
//   tap a number to jump. Colors: current = teal filled, answered = green,
//   skipped = pressed 跳過 (explicit only — visiting a question never
//   marks it skipped, Wei 2026-12-12), unanswered = neutral.
// - Early submit (提早交卷) is available on any question before the last
//   one; it confirms with the real answered/unanswered counts, then reuses
//   the same submitTimed path as the final submit.
// - Ending early (結束測驗, Wei 2026-12-12) is a different path: it abandons
//   the attempt WITHOUT recording anything — no submitTimed call, and the
//   server discards the "started" usage-log row (POST timed-abandon) so the
//   attempt never appears in admin analytics or the user's learning map.
//   The timer freezes while the end dialog is open, so auto-submit cannot
//   record the attempt mid-decision.
import { useEffect, useRef, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { apiGet, apiPost, useApi } from "@/lib/api";
import { announceNovaBalance } from "@/lib/nova-balance";
import { Badge, Button, Card, Confirm, ErrorState, Input, Modal, Select, Skeleton, Textarea, useToast } from "@/components/ui";
import { ZoneHeader } from "@/components/brand";
import { FILL_BLANK_MARKER, type FillBlankClient } from "@/lib/question-types";
import { ExamHeader, ExamNotice, ExamOptionImage, ExamQuestionImage, QuestionNumberButton, QuestionNumberLegend, useExamMode } from "@/components/exam-mode";
import { examKindForHub, formatExamClock, isImageOption, resolveExamDurationSeconds } from "@/lib/exam-mode";

type Question = { id: string; type: string; stem: string; options: string[]; points: number; estimatedSeconds: number; images?: Array<{ src: string; alt: string }>; pickCount?: number; blanks?: FillBlankClient[]; wordBank?: string[] };
type HubControls = { name: string; examNumber: string; targetScore: number; announcement: string; allowTimedExam: boolean; allowScoreAnalysis: boolean; formalScope?: { kind?: string; timeLimitSeconds?: number } | null };
type TranslationResult = { questionId: string; studentAnswer: string; referenceAnswer: string; maxPoints: number; status: "judging" | "judged" | "unjudged" | "unanswered"; score?: number | null; reason?: string | null; comment?: string | null; wrongWords?: Array<{ written: string; correct: string }>; suggestions?: string[] };
type EssayResult = { questionId: string; studentAnswer: string; rubric: string; maxPoints: number };
type PerQuestionReview = {
  questionId: string;
  number: number;
  type: string;
  topic: string;
  stem: string;
  answered: boolean;
  correct: boolean | null;
  earnedPoints: number;
  points: number;
  studentAnswer: string | string[];
  correctAnswer: string[];
  blankAnswers?: string[][];
  isFreePoint?: boolean;
  explanation: string;
  hasDetailedExplanation: boolean;
};

type NovaReward = { earned: number; balance: number; dailyCapReached: boolean } | null;
type TimedResult = { novaReward?: NovaReward; score: number | null; total: number | null; percentage: number | null; analysisEnabled: boolean; translations?: TranslationResult[]; translationTotal?: number; essays?: EssayResult[]; freePoints?: Array<{ questionNumber: number; letter: string; answer: string; points: number }>; perQuestion?: PerQuestionReview[] | null };

type PaletteState = "current" | "answered" | "skipped" | "unanswered";


function formatRemaining(seconds: number) {
  // 100-minute GSAT papers read 1:40:00, 段考 60:00 → 59:59.
  return formatExamClock(seconds);
}

/** One question card body, rendered by type (Wei 2026-12-12). */
function QuestionStem({ question, value, onToggle, onFill, onText }: {
  question: Question;
  value: string | string[] | undefined;
  onToggle: (option: string) => void;
  onFill: (blankIndex: number, value: string) => void;
  onText: (value: string) => void;
}) {
  if (question.type === "multiple") {
    const pickCount = question.pickCount ?? question.options.length;
    const selected = (Array.isArray(value) ? value : []) as string[];
    const full = selected.length >= pickCount;
    return (
      <div>
        <p className="whitespace-pre-wrap text-lg font-semibold leading-8">{question.stem}</p>
        <p className="mt-2 text-xs font-bold text-[var(--mint-teal-dark)]">多選題・請選出 {pickCount} 個（全對才給分）</p>
        <p className="mt-1 text-xs text-muted" aria-live="polite">已選 {selected.length} / {pickCount} 個{full ? "・已選滿，點已選的選項可取消" : ""}</p>
        <div className="mt-4 grid grid-cols-2 gap-2">
          {question.options.map((option, optionIndex) => {
            const isSelected = selected.includes(option);
            return (
              <button
                key={option}
                type="button"
                disabled={!isSelected && full}
                onClick={() => onToggle(option)}
                aria-pressed={isSelected}
                className={`flex w-full items-center gap-3 rounded-2xl border px-4 py-3 text-left text-sm leading-6 transition ${isSelected ? "border-[var(--mint-teal)] bg-[var(--mint-teal)]/15 font-semibold" : "border-[var(--mint-line)] bg-white hover:border-[var(--mint-teal)]/70"} disabled:cursor-not-allowed disabled:opacity-60`}
              >
                <span aria-hidden className={`grid h-5 w-5 shrink-0 place-items-center rounded-md border-2 text-xs font-black ${isSelected ? "border-[var(--mint-teal)] bg-[var(--mint-teal)] text-white" : "border-[var(--mint-line)] bg-white text-transparent"}`}>✓</span>
                {isImageOption(option) ? (
                  <span className="min-w-0 flex-1 text-center">
                    <span className="mb-1 block text-xs font-black">({String.fromCharCode(65 + optionIndex)})</span>
                    <ExamOptionImage src={option} alt={`選項 ${String.fromCharCode(65 + optionIndex)}`} />
                  </span>
                ) : (
                  <span className="min-w-0 flex-1">{option}</span>
                )}
              </button>
            );
          })}
        </div>
      </div>
    );
  }
  if (question.type === "fill") {
    const parts = question.stem.split(FILL_BLANK_MARKER);
    const answers = (Array.isArray(value) ? value : []) as string[];
    return (
      <div>
        <p className="mt-2 text-xs font-bold text-[var(--mint-teal-dark)]">填空題・在空格內填入單字（不分大小寫）</p>
        {(question.wordBank ?? []).length > 0 && (
          <div className="mt-3 rounded-2xl border border-[var(--mint-line)] bg-[var(--mint-teal-soft)] p-3">
            <p className="text-xs font-bold text-[var(--mint-teal-dark)]">單字庫</p>
            <div className="mt-2 flex flex-wrap gap-2">
              {(question.wordBank ?? []).map((word) => (
                <span key={word} className="rounded-full border border-[var(--mint-line)] bg-white px-3 py-1 text-sm font-semibold">{word}</span>
              ))}
            </div>
          </div>
        )}
        <div className="mt-3 whitespace-pre-wrap text-lg font-semibold leading-9">
          {parts.map((part, index) => (
            <span key={index}>
              {part}
              {index < parts.length - 1 && (
                <input
                  type="text"
                  aria-label={`第 ${index + 1} 個空格`}
                  value={answers[index] ?? ""}
                  onChange={(event) => onFill(index, event.target.value)}
                  placeholder={question.blanks?.[index]?.hint || "填入單字"}
                  className="focus-ring mx-1 inline-block w-28 rounded-lg border border-[var(--mint-line)] bg-white px-2 py-1 text-center text-base font-semibold"
                />
              )}
            </span>
          ))}
        </div>
      </div>
    );
  }
  if (question.type === "translation") {
    const text = Array.isArray(value) ? value.join(" ") : (value ?? "");
    return (
      <div>
        <p className="whitespace-pre-wrap text-lg font-semibold leading-8">{question.stem}</p>
        <div className="mt-2 flex flex-wrap items-center gap-2">
          <Badge tone="gold">翻譯題・AI 依意思評分</Badge>
          <span className="text-xs text-muted">可以用自己的話寫，意思相近就算對；交卷後由 AI 批改給分。</span>
        </div>
        <Textarea className="mt-4 min-h-28" value={text} onChange={(event) => onText(event.target.value)} placeholder="寫下你的翻譯…" aria-label="你的翻譯" />
      </div>
    );
  }
  if (question.type === "essay") {
    const text = Array.isArray(value) ? value.join(" ") : (value ?? "");
    return (
      <div>
        <p className="whitespace-pre-wrap text-lg font-semibold leading-8">{question.stem}</p>
        <div className="mt-2 flex flex-wrap items-center gap-2">
          <Badge tone="gold">作文・不計分</Badge>
          <span className="text-xs text-muted">這題不計分、不批改；交卷後可對照評分原則自評，也可以問 Novi。</span>
        </div>
        <Textarea className="mt-4 min-h-48" value={text} onChange={(event) => onText(event.target.value)} placeholder="寫下你的英文作文…" aria-label="你的英文作文" />
      </div>
    );
  }
  return (
    <div>
      <p className="whitespace-pre-wrap text-lg font-semibold leading-8">{question.stem}</p>
      {question.options.length ? (
        question.options.some(isImageOption) ? (
          // A–D picture options: clean 2×2 grid at 390px and desktop,
          // each picture contained so tall images cannot overflow.
          <div className="mt-4 grid grid-cols-2 gap-2 sm:gap-3">
            {question.options.map((option, optionIndex) => (
              <button
                key={option}
                type="button"
                aria-pressed={value === option}
                onClick={() => onText(option)}
                className={`rounded-2xl border-2 p-3 text-center transition ${value === option ? "border-[var(--mint-teal)] bg-[var(--mint-teal)]/15" : "border-[var(--mint-line)] bg-white hover:border-[var(--mint-teal)]/70"}`}
              >
                <span className="mb-1 block text-xs font-black">({String.fromCharCode(65 + optionIndex)})</span>
                {isImageOption(option) ? <ExamOptionImage src={option} alt={`選項 ${String.fromCharCode(65 + optionIndex)}`} /> : <span className="text-sm leading-6">{option}</span>}
              </button>
            ))}
          </div>
        ) : (
          <div className="mt-4 grid gap-2 sm:grid-cols-2">
            {question.options.map((option) => (
              <Button key={option} variant={value === option ? "primary" : "outline"} onClick={() => onText(option)}>{option}</Button>
            ))}
          </div>
        )
      ) : (
        <Input className="mt-4" value={Array.isArray(value) ? (value[0] ?? "") : (value ?? "")} onChange={(event) => onText(event.target.value)} placeholder="輸入答案" />
      )}
    </div>
  );
}

/** Highlight the student's wrong words inside their own translation. */
function MarkedTranslation({ text, wrongWords }: { text: string; wrongWords: Array<{ written: string; correct: string }> }) {
  const terms = [...new Set(wrongWords.map((w) => w.written.trim()).filter(Boolean))].sort((a, b) => b.length - a.length);
  if (!terms.length) return <>{text}</>;
  const escaped = terms.map((term) => term.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
  // Word boundaries: a short wrong word (e.g. "an") must not highlight
  // the same letters inside another word (e.g. "and").
  const parts = text.split(new RegExp(`\\b(${escaped.join("|")})\\b`, "gi"));
  const lowerTerms = new Set(terms.map((term) => term.toLocaleLowerCase()));
  return (
    <>
      {parts.map((part, index) =>
        lowerTerms.has(part.toLocaleLowerCase()) ? (
          <mark key={index} className="rounded bg-amber-200 px-0.5 font-semibold text-[#92400e]">{part}</mark>
        ) : (
          <span key={index}>{part}</span>
        ),
      )}
    </>
  );
}

/**
 * The dedicated translation review section (Wei 2026-12-12): all
 * translation feedback lives here, separate from the choice/fill-in
 * result — the student's translation (wrong words marked), the official
 * reference answer, the score, 評語， 錯字 corrections, and 專屬化建議.
 * While judging, an honest 翻譯評分中 state — never a fake score.
 * When judging fails, 未評分 / 請自行對照 with the reference answer and
 * NO score and no invented feedback.
 */
function TranslationReviewSection({ items, judging, onRetry }: {
  items: TranslationResult[];
  judging: boolean;
  onRetry: () => void;
}) {
  const hasUnjudged = items.some((item) => item.status === "unjudged");
  return (
    <Card title="翻譯批改" subtitle="AI 依意思評分：寫法不同、意思相近也算對">
      <div className="space-y-4">
        {items.map((item, index) => (
          <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
            <p className="text-sm font-bold">翻譯第 {index + 1} 題</p>
            {item.status === "judging" && (
              <p className="mt-2 text-sm text-muted" aria-live="polite">翻譯評分中…請稍候。</p>
            )}
            <div className="mt-3">
              <p className="text-xs font-bold text-muted">你的翻譯</p>
              <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">
                {item.studentAnswer ? <MarkedTranslation text={item.studentAnswer} wrongWords={item.wrongWords ?? []} /> : <span className="text-muted">未作答</span>}
              </p>
            </div>
            {item.status === "judged" && item.score !== null && (
              <div className="mt-3 space-y-3">
                <p className="text-sm font-bold">得分 {item.score} / {item.maxPoints} 分</p>
                {item.comment && (
                  <div>
                    <p className="text-xs font-bold text-muted">評語</p>
                    <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.comment}</p>
                  </div>
                )}
                {item.reason && (
                  <div>
                    <p className="text-xs font-bold text-muted">評分說明</p>
                    <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.reason}</p>
                  </div>
                )}
                {(item.wrongWords ?? []).length > 0 && (
                  <div>
                    <p className="text-xs font-bold text-muted">錯字</p>
                    <ul className="mt-1 space-y-1 text-sm leading-7">
                      {(item.wrongWords ?? []).map((word, wordIndex) => (
                        <li key={wordIndex} className="break-words">寫了「<span className="font-semibold text-[#92400e]">{word.written}</span>」→ 應為「<span className="font-semibold">{word.correct}</span>」</li>
                      ))}
                    </ul>
                  </div>
                )}
                {(item.suggestions ?? []).length > 0 && (
                  <div>
                    <p className="text-xs font-bold text-muted">專屬化建議</p>
                    <ul className="mt-1 list-disc space-y-1 pl-5 text-sm leading-7">
                      {(item.suggestions ?? []).map((suggestion, suggestionIndex) => (
                        <li key={suggestionIndex} className="break-words">{suggestion}</li>
                      ))}
                    </ul>
                  </div>
                )}
              </div>
            )}
            {item.status === "unjudged" && (
              <p className="mt-3 rounded-xl bg-amber-50 px-3 py-2 text-sm leading-7 text-[#92400e]">未評分・請自行對照下方參考答案。</p>
            )}
            {item.status === "unanswered" && (
              <p className="mt-3 rounded-xl bg-[var(--mint-teal-soft)] px-3 py-2 text-sm leading-7 text-muted">這題沒有作答，對照下方參考答案看看。</p>
            )}
            <div className="mt-3">
              <p className="text-xs font-bold text-muted">官方參考答案</p>
              <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.referenceAnswer || "（本次考卷未提供參考答案）"}</p>
            </div>
          </div>
        ))}
        {hasUnjudged && !judging && (
          <Button variant="outline" onClick={onRetry}>重新評分翻譯</Button>
        )}
      </div>
    </Card>
  );
}

/**
 * The essay review section (GSAT 2026-12-13): the essay is never scored
 * and never AI-judged — there is no model answer, only the scoring
 * guide's rubric. The student's text is shown with that rubric for
 * self-review (or to ask Novi). No score is invented, ever.
 */
function EssayReviewSection({ items }: { items: EssayResult[] }) {
  return (
    <Card title="英文作文" subtitle="不計分・請對照評分原則自評">
      <div className="space-y-4">
        {items.map((item, index) => (
          <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
            <p className="text-sm font-bold">作文第 {index + 1} 題（{item.maxPoints} 分，不計分）</p>
            <div className="mt-3">
              <p className="text-xs font-bold text-muted">你的作文</p>
              <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">
                {item.studentAnswer ? item.studentAnswer : <span className="text-muted">未作答</span>}
              </p>
            </div>
            {item.rubric && (
              <div className="mt-3">
                <p className="text-xs font-bold text-muted">評分原則（出自評分指南）</p>
                <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.rubric}</p>
              </div>
            )}
          </div>
        ))}
      </div>
    </Card>
  );
}

const TYPE_LABELS: Record<string, string> = {
  single: "單選題",
  multiple: "多選題",
  fill: "填空題",
  truefalse: "是非題",
  short: "簡答題",
  reading: "閱讀題",
  translation: "翻譯題",
  essay: "作文",
};

function formatReviewAnswer(value: string | string[] | undefined): string {
  if (Array.isArray(value)) return value.filter(Boolean).join("、") || "未作答";
  return value && value.trim() ? value : "未作答";
}

/**
 * 逐題檢討 (Wei 2026-12-13): every auto-scored question with the student's
 * answer, the correct answer, and its 詳解. The stored explanation is
 * only a minimal answer fact for the papers imported so far, so the
 * section shows that fact as 「正確答案」 and honestly says
 * 「尚無詳細解析」 when there is no detailed text — never a fabricated
 * explanation. Translation/essay rows are not listed here (they have
 * their own review sections); only their per-question rows are skipped.
 */
function PerQuestionReviewSection({ items }: { items: PerQuestionReview[] }) {
  const reviewable = items.filter((item) => item.type !== "translation" && item.type !== "essay");
  const [showAll, setShowAll] = useState(false);
  if (!reviewable.length) return null;
  const wrongFirst = [...reviewable].sort((a, b) => Number(a.correct === true) - Number(b.correct === true) || a.number - b.number);
  const visible = showAll ? wrongFirst : wrongFirst.slice(0, 10);
  return (
    <Card title="逐題檢討" subtitle="每題的作答、正確答案與詳解">
      <div className="space-y-4">
        {visible.map((item) => (
          <div key={item.questionId} className="rounded-2xl border border-[var(--mint-line)] p-4">
            <div className="flex flex-wrap items-center gap-2">
              <p className="text-sm font-bold">第 {item.number} 題 · {TYPE_LABELS[item.type] ?? item.type}</p>
              <span className={`rounded-full px-2 py-0.5 text-xs font-bold ${item.correct === true ? "bg-[var(--mint-teal-soft)] text-[#0b6e5d]" : item.answered ? "bg-red-50 text-[#b91c1c]" : "bg-slate-100 text-muted"}`}>
                {item.correct === true ? `答對（${item.earnedPoints}/${item.points} 分）` : item.answered ? `答錯（${item.earnedPoints}/${item.points} 分）` : `未作答（0/${item.points} 分）`}
              </span>
              {item.isFreePoint && <span className="rounded-full bg-amber-50 px-2 py-0.5 text-xs font-bold text-[#92400e]">此題送分</span>}
            </div>
            <p className="mt-2 whitespace-pre-wrap break-words text-sm leading-7">{item.stem}</p>
            <div className="mt-3 space-y-1 text-sm leading-7">
              <p><span className="text-xs font-bold text-muted">你的答案：</span><span className={item.correct === true ? "" : "font-semibold text-[#b91c1c]"}>{formatReviewAnswer(item.studentAnswer)}</span></p>
              <p><span className="text-xs font-bold text-muted">正確答案：</span><span className="font-semibold">{item.blankAnswers ? item.blankAnswers.map((answers) => answers.join(" 或 ")).join("；") : formatReviewAnswer(item.correctAnswer)}</span></p>
            </div>
            <div className="mt-3">
              <p className="text-xs font-bold text-muted">詳解</p>
              {item.hasDetailedExplanation ? (
                <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.explanation}</p>
              ) : item.explanation.trim() ? (
                <p className="mt-1 whitespace-pre-wrap break-words text-sm leading-7">{item.explanation}</p>
              ) : (
                <p className="mt-1 text-sm leading-7 text-muted">尚無詳細解析</p>
              )}
            </div>
          </div>
        ))}
        {wrongFirst.length > 10 && (
          <Button variant="outline" onClick={() => setShowAll((value) => !value)}>
            {showAll ? "收起" : `查看全部 ${wrongFirst.length} 題`}
          </Button>
        )}
      </div>
    </Card>
  );
}


export default function ExamHubDetailPage() {
  const params = useParams<{ id: string }>();
  const router = useRouter();
  const toast = useToast();
  const api = useApi<{ hub: HubControls }>(`/exam-hubs/${params.id}`);
  const [timed, setTimed] = useState<{ sessionId: string; timeLimitSeconds: number; startedAt: string } | null>(null);
  const [timedQuestions, setTimedQuestions] = useState<Question[]>([]);
  // One answer per question: a string for single-choice / translation, an
  // array for multi-select (the selected options) and fill-in (one typed
  // word per blank, in blank order).
  const [timedAnswers, setTimedAnswers] = useState<Record<string, string | string[]>>({});
  const [timedIndex, setTimedIndex] = useState(0);
  const [skipped, setSkipped] = useState<ReadonlySet<number>>(new Set());
  const [remaining, setRemaining] = useState(0);
  const [timedResult, setTimedResult] = useState<TimedResult | null>(null);
  const [exportFormat, setExportFormat] = useState("csv");
  const [translationResults, setTranslationResults] = useState<TranslationResult[] | null>(null);
  const [judgingTranslations, setJudgingTranslations] = useState(false);
  const [lastSessionId, setLastSessionId] = useState<string | null>(null);
  const [starting, setStarting] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [confirmEarlySubmit, setConfirmEarlySubmit] = useState(false);
  const [confirmEnd, setConfirmEnd] = useState(false);
  const [ending, setEnding] = useState(false);
  // 注意事項 gate (Wei 2026-12-14): the exam never starts directly —
  // rules first (Novi hidden for fairness, timer, auto-submit), then
  // the start button inside the notice begins the timed session.
  const [showNotice, setShowNotice] = useState(false);
  const timedOutRef = useRef(false);
  // Hide top/bottom nav + Novi FAB from the notice through the exam;
  // the shell restores them as soon as the attempt is submitted/ended.
  useExamMode(showNotice || Boolean(timed));

  const hasAnswer = (question: Question) => {
    const value = timedAnswers[question.id];
    if (Array.isArray(value)) return value.some((item) => item.trim() !== "");
    return value !== undefined && value.trim() !== "";
  };
  const answeredCount = timedQuestions.filter(hasAnswer).length;
  const unansweredCount = timedQuestions.length - answeredCount;

  function paletteState(index: number): PaletteState {
    if (index === timedIndex) return "current";
    const question = timedQuestions[index];
    if (question && hasAnswer(question)) return "answered";
    if (skipped.has(index)) return "skipped";
    return "unanswered";
  }

  function goToQuestion(index: number) {
    // Jumping only moves: it never marks a question skipped (Wei 2026-12-12).
    setTimedIndex(index);
  }

  function skipQuestion() {
    // Skipped is explicit only: pressing 跳過 marks the current question
    // skipped (amber) and advances. An answered question cannot be skipped.
    const question = timedQuestions[timedIndex];
    if (!question || hasAnswer(question)) return;
    setSkipped((prev) => {
      const next = new Set(prev);
      next.add(timedIndex);
      return next;
    });
    if (timedIndex < timedQuestions.length - 1) setTimedIndex(timedIndex + 1);
  }

  function answerCurrent(value: string | string[]) {
    // Answering clears the skipped state: a skipped question that gets an
    // answer becomes answered (green), never amber.
    const question = timedQuestions[timedIndex];
    if (!question) return;
    setTimedAnswers((answers) => ({ ...answers, [question.id]: value }));
    setSkipped((prev) => {
      if (!prev.has(timedIndex)) return prev;
      const next = new Set(prev);
      next.delete(timedIndex);
      return next;
    });
  }

  function toggleMultipleOption(question: Question, option: string) {
    const current = (timedAnswers[question.id] as string[] | undefined) ?? [];
    answerCurrent(current.includes(option) ? current.filter((item) => item !== option) : [...current, option]);
  }

  function setFillBlank(question: Question, blankIndex: number, value: string) {
    const current = (timedAnswers[question.id] as string[] | undefined) ?? [];
    const next = [...current];
    next[blankIndex] = value;
    answerCurrent(next);
  }

  /** Judge the submitted translations (async — the result card is already showing). */
  async function judgeTranslations(sessionId: string, submitted: TranslationResult[]) {
    if (!submitted.some((item) => item.status === "judging" || item.status === "unjudged")) return;
    setJudgingTranslations(true);
    try {
      const judged = await apiPost<{ judgments: TranslationResult[] }>(`/exam-hubs/${params.id}/timed-judge`, { sessionId });
      setTranslationResults(judged.judgments);
    } catch {
      // The whole judging call failed: keep the reference answers, mark
      // every still-judging item 未評分 — never a fake score, never a crash.
      setTranslationResults((current) => (current ?? []).map((item) => (item.status === "judging" ? { ...item, status: "unjudged" } : item)));
    } finally {
      setJudgingTranslations(false);
    }
  }

  async function startTimed() {
    if (starting || timed) return;
    setStarting(true);
    try {
      // The two calls are independent (the questions fetch does not need the
      // session), so they run in parallel — previously sequential, which made
      // the start feel twice as slow. Feedback shows from the first click.
      const [session, data] = await Promise.all([
        apiPost<{ sessionId: string; timeLimitSeconds: number; startedAt: string }>(`/exam-hubs/${params.id}/timed-start`, {}),
        apiGet<{ questions: Question[] }>(`/exam-hubs/${params.id}/questions`),
      ]);
      if (!data.questions.length) { toast.push("error", "目前尚未發布段考題目"); return; }
      timedOutRef.current = false;
      setShowNotice(false);
      setTimed(session);
      setTimedQuestions(data.questions);
      setTimedAnswers({});
      setTimedIndex(0);
      setSkipped(new Set());
      setRemaining(session.timeLimitSeconds);
      setTimedResult(null);
      setTranslationResults(null);
      setJudgingTranslations(false);
    } catch (err) {
      toast.push("error", err instanceof Error ? err.message : "無法開始限時段考");
    } finally {
      setStarting(false);
    }
  }

  async function submitTimed() {
    if (!timed || submitting) return;
    const sessionId = timed.sessionId;
    setSubmitting(true);
    try {
      const response = await apiPost<TimedResult>(`/exam-hubs/${params.id}/timed-attempt`, { sessionId, answers: timedAnswers, durationSeconds: timed.timeLimitSeconds - remaining });
      setTimedResult(response);
      if (response.novaReward) announceNovaBalance(response.novaReward.balance);
      setTimed(null);
      setLastSessionId(sessionId);
      toast.push("success", `限時段考完成：${response.score}/${response.total}`);
      // Translation judging runs after the result shows (async, never
      // blocks it): the auto-scored result is visible immediately, the
      // translation items show 翻譯評分中 until the judgments return.
      const submittedTranslations = response.translations ?? [];
      if (submittedTranslations.length) {
        setTranslationResults(submittedTranslations);
        void judgeTranslations(sessionId, submittedTranslations);
      }
    } catch (err) {
      toast.push("error", err instanceof Error ? err.message : "提交限時段考失敗");
    } finally {
      setSubmitting(false);
    }
  }

  async function endTimed() {
    // Abandon the attempt with zero recording (Wei 2026-12-12): no
    // submitTimed call, no result. The dialog stays open — and the timer
    // frozen — until the server confirms the "started" row is discarded, so
    // auto-submit cannot record the attempt while the call is in flight.
    // If the discard fails, stay in the exam (nothing is lost) and say so.
    if (!timed || ending) return;
    setEnding(true);
    try {
      await apiPost(`/exam-hubs/${params.id}/timed-abandon`, { sessionId: timed.sessionId });
      setTimed(null);
      setConfirmEnd(false);
      router.push("/exam-hubs");
    } catch (err) {
      toast.push("error", err instanceof Error ? err.message : "無法結束測驗，請再試一次");
    } finally {
      setEnding(false);
    }
  }

  // The countdown freezes while the end dialog is open: the student is
  // deciding, not answering, and a timeout mid-decision must not record an
  // attempt they are trying to abandon.
  useEffect(() => { if (!timed || remaining <= 0 || confirmEnd) return; const timer = window.setInterval(() => setRemaining((value) => Math.max(0, value - 1)), 1000); return () => window.clearInterval(timer); }, [timed, remaining, confirmEnd]);
  // Auto-submit is intentionally triggered when the countdown reaches zero.
  // submitTimed is intentionally not a dependency: it is re-created every
  // render, and the submitting guard inside it prevents double submission.
  // The !confirmEnd guard keeps a timeout from recording an attempt the
  // student is in the middle of abandoning (the timer is frozen then, but
  // this is the belt-and-braces check).
  useEffect(() => {
    if (timed && remaining === 0 && !confirmEnd && !timedOutRef.current) {
      timedOutRef.current = true;
      toast.push("info", "時間到，正在自動交卷…");
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [timed, remaining, confirmEnd]);
  // eslint-disable-next-line react-hooks/set-state-in-effect, react-hooks/exhaustive-deps
  useEffect(() => { if (timed && remaining === 0 && !confirmEnd) void submitTimed(); }, [timed, remaining, confirmEnd]);

  // Combined total (auto + translation) only when every translation is
  // judged — a 0.5-step translation score is never silently folded into
  // the auto total while a judgment is still pending or missing.
  const allTranslationsJudged = Boolean(translationResults?.length) && (translationResults ?? []).every((item) => item.status === "judged");
  const combinedScore = allTranslationsJudged && timedResult ? (timedResult.score ?? 0) + (translationResults ?? []).reduce((sum, item) => sum + (item.score ?? 0), 0) : null;
  const combinedTotal = allTranslationsJudged && timedResult ? (timedResult.total ?? 0) + (translationResults ?? []).reduce((sum, item) => sum + item.maxPoints, 0) : null;

  if (api.loading) return <Card><Skeleton lines={8} /></Card>;
  if (api.error) return <ErrorState message={api.error} onRetry={api.reload} />;
  if (!api.data) return null;

  const examKind = examKindForHub(api.data.hub.formalScope, api.data.hub.examNumber);
  const examDurationSeconds = resolveExamDurationSeconds(api.data.hub.formalScope, api.data.hub.examNumber);
  const examDurationLabel = `${Math.round(examDurationSeconds / 60)} 分鐘`;

  // 注意事項 first (Wei 2026-12-14): no exam starts without the rules
  // screen. Nav + Novi are already hidden by useExamMode above.
  if (showNotice && !timed) {
    return (
      <div className="zone-theme-exam-hub space-y-4">
        <ExamNotice
          kind={examKind}
          title={api.data.hub.name}
          durationLabel={examDurationLabel}
          starting={starting}
          onStart={() => void startTimed()}
          onCancel={() => setShowNotice(false)}
        />
        {starting && (
          <div className="mx-auto w-full max-w-2xl" aria-live="polite">
            <div className="h-2 overflow-hidden rounded-full bg-[#e2e8f0]">
              <div className="h-full w-1/2 animate-pulse rounded-full bg-[#0e9f8a]" />
            </div>
            <p className="mt-2 text-xs text-muted">正在建立考試並載入題目，請稍候…</p>
          </div>
        )}
      </div>
    );
  }

  return (
    <div className="zone-theme-exam-hub space-y-4">
      {timed ? (
        <ExamHeader
          title={api.data.hub.name}
          remainingSeconds={remaining}
          progressLabel={`已作答 ${answeredCount}/${timedQuestions.length}`}
          progressFraction={timedQuestions.length ? answeredCount / timedQuestions.length : 0}
          onExit={() => setConfirmEnd(true)}
        />
      ) : (
      <ZoneHeader zone="exam-hub" kicker="今天想來點刷刷題" title={api.data.hub.name} subtitle={`${api.data.hub.examNumber}・目標 ${api.data.hub.targetScore} 分${timedQuestions.length > 0 ? `・限時段考共 ${timedQuestions.length} 題` : ""}`}>
        {api.data.hub.announcement && <p className="mt-2 rounded-xl bg-[var(--zone-accent-soft)] p-3 text-sm">{api.data.hub.announcement}</p>}
      </ZoneHeader>
      )}

      {timed && remaining === 0 && (
        <p role="status" className="rounded-2xl border-2 border-[#b91c1c] bg-[#fee2e2] px-4 py-3 text-sm font-black text-[#b91c1c]">
          時間已到，正在自動交卷…若交卷失敗，請按下方「提交」再試一次（未作答以未作答計分）。
        </p>
      )}

      {!timed && api.data.hub.allowTimedExam && (
        <Card className="!border-[3px] !border-[#1e293b] bg-[#fef3c7]">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <Badge tone="gold">{examKind === "gsat" ? "學測英文寫作試卷" : "限時段考考題專區"}・限時 {examDurationLabel}</Badge>
            </div>
            <Button variant="game-gold" loading={starting} disabled={Boolean(timed) || starting} onClick={() => setShowNotice(true)}>
              {timed ? `剩餘 ${formatRemaining(remaining)}` : starting ? "正在準備題目…" : examKind === "gsat" ? "開始學測英文" : "開始限時段考"}
            </Button>
          </div>
          {starting && (
            <div className="mt-3" aria-live="polite">
              <div className="h-2 overflow-hidden rounded-full bg-[#e2e8f0]">
                <div className="h-full w-1/2 animate-pulse rounded-full bg-[#0e9f8a]" />
              </div>
              <p className="mt-2 text-xs text-muted">正在建立考試並載入題目，請稍候…</p>
            </div>
          )}
        </Card>
      )}

      {timed && timedQuestions.length > 0 && (
        <Card
          title="題號總覽"
          subtitle={`已作答 ${answeredCount} / ${timedQuestions.length} 題`}
          action={<span className="rounded-full bg-[#fef3c7] px-3 py-1 text-xs font-black tabular-nums text-[#92400e]">剩餘 {formatRemaining(remaining)}</span>}
        >
          <div className="flex flex-wrap gap-2" aria-label="題號總覽">
            {timedQuestions.map((question, index) => (
              <QuestionNumberButton key={question.id} number={index + 1} state={paletteState(index)} onClick={() => goToQuestion(index)} />
            ))}
          </div>
          <div className="mt-4"><QuestionNumberLegend states={["current", "answered", "skipped", "unanswered"]} /></div>
        </Card>
      )}

      {timed && timedQuestions[timedIndex] && (
        <Card title={`第 ${timedIndex + 1} / ${timedQuestions.length} 題`} subtitle="時間到會自動提交">
          {(timedQuestions[timedIndex].images ?? []).length > 0 && (
            <div className="mb-3 space-y-2">
              {(timedQuestions[timedIndex].images ?? []).map((img) => (
                <ExamQuestionImage key={img.src} src={img.src} alt={img.alt} />
              ))}
            </div>
          )}
          <QuestionStem question={timedQuestions[timedIndex]} value={timedAnswers[timedQuestions[timedIndex].id]} onToggle={(option) => toggleMultipleOption(timedQuestions[timedIndex], option)} onFill={(blankIndex, value) => setFillBlank(timedQuestions[timedIndex], blankIndex, value)} onText={(value) => answerCurrent(value)} />
          <div className="mt-4 flex flex-wrap gap-2">
            <Button variant="outline" disabled={timedIndex === 0} onClick={() => goToQuestion(timedIndex - 1)}>上一題</Button>
            {timedIndex < timedQuestions.length - 1 ? (
              <>
                <Button onClick={() => goToQuestion(timedIndex + 1)}>下一題</Button>
                <Button variant="gold" disabled={hasAnswer(timedQuestions[timedIndex])} onClick={() => skipQuestion()}>跳過</Button>
                <Button variant="ghost" disabled={submitting} onClick={() => setConfirmEarlySubmit(true)}>提早交卷</Button>
                <Button variant="outline" disabled={submitting} onClick={() => setConfirmEnd(true)}>結束測驗</Button>
              </>
            ) : (
              <>
                <Button variant="gold" disabled={hasAnswer(timedQuestions[timedIndex])} onClick={() => skipQuestion()}>跳過</Button>
                <Button variant="game-gold" loading={submitting} onClick={() => void submitTimed()}>提交限時段考</Button>
                <Button variant="outline" disabled={submitting} onClick={() => setConfirmEnd(true)}>結束測驗</Button>
              </>
            )}
          </div>
        </Card>
      )}

      <Modal open={confirmEnd} onClose={() => { if (!ending) setConfirmEnd(false); }} title="結束測驗？">
        <p className="text-sm leading-6 text-[#64748b]">
          現在結束，這次測驗不會被記錄：管理員分析不會有這次的分數，你的學習紀錄也不會留下這次作答，已經作答的題目同樣不會保存。確定要結束嗎？
        </p>
        <div className="mt-4 flex justify-end gap-2">
          <Button variant="ghost" disabled={ending} onClick={() => setConfirmEnd(false)}>繼續作答</Button>
          <Button variant="danger" disabled={ending} onClick={() => void endTimed()}>{ending ? "結束中…" : "確定結束"}</Button>
        </div>
      </Modal>

      <Confirm
        open={confirmEarlySubmit}
        title="提早交卷？"
        description={`已作答 ${answeredCount} / ${timedQuestions.length} 題，還有 ${unansweredCount} 題未作答。確定要提早交卷嗎？未作答的題目會以未作答計分。`}
        onCancel={() => setConfirmEarlySubmit(false)}
        onConfirm={() => { setConfirmEarlySubmit(false); void submitTimed(); }}
        danger
      />

      {timedResult && api.data.hub.allowScoreAnalysis && (
        <Card title="⭐ 限時段考結果">
          <p className="text-3xl font-black tabular-nums text-[#92400e]">{timedResult.percentage}%</p>
          {timedResult.novaReward && (
            <p className="mt-2 inline-flex items-center gap-1 rounded-full border-2 border-[#1e293b] bg-[#fef3c7] px-3 py-1 text-sm font-black text-[#92400e]">
              {timedResult.novaReward.earned > 0 ? `+${timedResult.novaReward.earned} Nova` : "今日題庫 Nova 已達上限"}・餘額 {timedResult.novaReward.balance} Nova
            </p>
          )}
          <p className="text-sm text-muted">自動計分 {timedResult.score} / {timedResult.total} 分{(timedResult.translationTotal ?? 0) > 0 ? `；翻譯題另外 ${timedResult.translationTotal} 分，由 AI 依意思評分，見下方「翻譯批改」` : ""}{(timedResult.essays ?? []).length > 0 ? `；作文 ${timedResult.essays?.reduce((sum, item) => sum + item.maxPoints, 0)} 分不計分，見下方「英文作文」` : ""}，紀錄已保存。</p>
          {(timedResult.freePoints ?? []).length > 0 && (
            <div className="mt-3 space-y-2">
              {(timedResult.freePoints ?? []).map((item) => (
                <p key={item.questionNumber} className="rounded-xl bg-[var(--mint-teal-soft)] px-3 py-2 text-sm leading-7">
                  第 {item.questionNumber} 題：此題送分 — 正確答案：{item.letter ? `(${item.letter}) ` : ""}{item.answer}（{item.points} 分）
                </p>
              ))}
            </div>
          )}
          {combinedScore !== null && combinedTotal !== null && (
            <p className="mt-2 text-sm font-bold">總分（含翻譯）：{combinedScore} / {combinedTotal} 分</p>
          )}
          {(translationResults ?? []).some((item) => item.status === "unjudged") && (
            <p className="mt-2 text-sm text-muted">有翻譯題未評分，總分不含翻譯題；請對照下方參考答案。</p>
          )}
          <div className="mt-3 flex flex-wrap items-center gap-2 border-t border-[var(--line)] pt-3">
            <Button size="sm" onClick={() => router.push(`/exam-hubs/${params.id}/report${lastSessionId ? `?session=${lastSessionId}` : ""}`)}>查看學習報表</Button>
            <span className="text-[11px] text-muted">含弱點分析、精華重點與圖表，可下載圖片或 PDF。</span>
          </div>
          <div className="mt-3 flex flex-wrap items-center gap-2 border-t border-[var(--line)] pt-3">
            <span className="text-xs font-semibold">匯出我的作答分析</span>
            <Select className="w-auto min-w-36" value={exportFormat} onChange={(e) => setExportFormat(e.target.value)}>
              <option value="csv">CSV</option>
              <option value="xlsx">XLSX（Excel）</option>
              <option value="pdf">PDF</option>
              <option value="json">JSON</option>
              <option value="docx">DOCX（Word）</option>
              <option value="txt">TXT</option>
              <option value="md">Markdown</option>
            </Select>
            <Button size="sm" variant="outline" onClick={() => window.location.assign(`/api/v1/exam-hubs/${params.id}/my-usage/export?format=${exportFormat}`)}>下載檔案</Button>
            <span className="text-[11px] text-muted">只含你自己在這份試卷的作答紀錄（使用者 ID、姓名、年級、作答日期與時間）。</span>
          </div>
        </Card>
      )}

      {timedResult?.perQuestion && timedResult.perQuestion.length > 0 && (
        <PerQuestionReviewSection items={timedResult.perQuestion} />
      )}

      {translationResults && translationResults.length > 0 && (
        <TranslationReviewSection
          items={translationResults}
          judging={judgingTranslations}
          onRetry={() => { if (lastSessionId) void judgeTranslations(lastSessionId, translationResults); }}
        />
      )}

      {timedResult?.essays && timedResult.essays.length > 0 && (
        <EssayReviewSection items={timedResult.essays} />
      )}
    </div>
  );
}
