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
//   skipped (visited but unanswered) = amber, unanswered = neutral.
// - Early submit (提早交卷) is available on any question before the last
//   one; it confirms with the real answered/unanswered counts, then reuses
//   the same submitTimed path as the final submit.
import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import { apiGet, apiPost, useApi } from "@/lib/api";
import { Badge, Button, Card, Confirm, ErrorState, Input, Skeleton, useToast } from "@/components/ui";

type Question = { id: string; type: string; stem: string; options: string[]; points: number; estimatedSeconds: number; images?: Array<{ src: string; alt: string }> };
type HubControls = { name: string; examNumber: string; targetScore: number; announcement: string; allowTimedExam: boolean; allowScoreAnalysis: boolean };

type PaletteState = "current" | "answered" | "skipped" | "unanswered";

const PALETTE_LABEL: Record<PaletteState, string> = { current: "目前題目", answered: "已作答", skipped: "已跳過", unanswered: "未作答" };

function formatRemaining(seconds: number) {
  return `${Math.floor(seconds / 60).toString().padStart(2, "0")}:${(seconds % 60).toString().padStart(2, "0")}`;
}

export default function ExamHubDetailPage() {
  const params = useParams<{ id: string }>();
  const toast = useToast();
  const api = useApi<{ hub: HubControls }>(`/exam-hubs/${params.id}`);
  const [timed, setTimed] = useState<{ sessionId: string; timeLimitSeconds: number; startedAt: string } | null>(null);
  const [timedQuestions, setTimedQuestions] = useState<Question[]>([]);
  const [timedAnswers, setTimedAnswers] = useState<Record<string, string>>({});
  const [timedIndex, setTimedIndex] = useState(0);
  const [visited, setVisited] = useState<ReadonlySet<number>>(new Set());
  const [remaining, setRemaining] = useState(0);
  const [timedResult, setTimedResult] = useState<{ score: number | null; total: number | null; percentage: number | null; analysisEnabled: boolean } | null>(null);
  const [starting, setStarting] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [confirmEarlySubmit, setConfirmEarlySubmit] = useState(false);

  const hasAnswer = (question: Question) => {
    const value = timedAnswers[question.id];
    return value !== undefined && value !== "";
  };
  const answeredCount = timedQuestions.filter(hasAnswer).length;
  const unansweredCount = timedQuestions.length - answeredCount;

  function paletteState(index: number): PaletteState {
    if (index === timedIndex) return "current";
    const question = timedQuestions[index];
    if (question && hasAnswer(question)) return "answered";
    if (visited.has(index)) return "skipped";
    return "unanswered";
  }

  function goToQuestion(index: number) {
    setTimedIndex(index);
    setVisited((prev) => {
      if (prev.has(index)) return prev;
      const next = new Set(prev);
      next.add(index);
      return next;
    });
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
      setTimed(session);
      setTimedQuestions(data.questions);
      setTimedAnswers({});
      setTimedIndex(0);
      setVisited(new Set([0]));
      setRemaining(session.timeLimitSeconds);
      setTimedResult(null);
    } catch (err) {
      toast.push("error", err instanceof Error ? err.message : "無法開始限時段考");
    } finally {
      setStarting(false);
    }
  }

  async function submitTimed() {
    if (!timed || submitting) return;
    setSubmitting(true);
    try {
      const response = await apiPost<{ score: number | null; total: number | null; percentage: number | null; analysisEnabled: boolean }>(`/exam-hubs/${params.id}/timed-attempt`, { sessionId: timed.sessionId, answers: timedAnswers, durationSeconds: timed.timeLimitSeconds - remaining });
      setTimedResult(response);
      setTimed(null);
      toast.push("success", `限時段考完成：${response.score}/${response.total}`);
    } catch (err) {
      toast.push("error", err instanceof Error ? err.message : "提交限時段考失敗");
    } finally {
      setSubmitting(false);
    }
  }

  useEffect(() => { if (!timed || remaining <= 0) return; const timer = window.setInterval(() => setRemaining((value) => Math.max(0, value - 1)), 1000); return () => window.clearInterval(timer); }, [timed, remaining]);
  // Auto-submit is intentionally triggered when the countdown reaches zero.
  // submitTimed is intentionally not a dependency: it is re-created every
  // render, and the submitting guard inside it prevents double submission.
  // eslint-disable-next-line react-hooks/set-state-in-effect, react-hooks/exhaustive-deps
  useEffect(() => { if (timed && remaining === 0) void submitTimed(); }, [timed, remaining]);

  if (api.loading) return <Card><Skeleton lines={8} /></Card>;
  if (api.error) return <ErrorState message={api.error} onRetry={api.reload} />;
  if (!api.data) return null;

  return (
    <div className="space-y-4">
      <header>
        <p className="text-xs uppercase tracking-[0.2em] text-[var(--mint-teal-dark)]">今天想來點刷刷題</p>
        <h1 className="mt-1 text-2xl font-bold">{api.data.hub.name}</h1>
        <p className="text-sm text-muted">{api.data.hub.examNumber}・目標 {api.data.hub.targetScore} 分{timedQuestions.length > 0 ? `・限時段考共 ${timedQuestions.length} 題` : ""}</p>
        {api.data.hub.announcement && <p className="mt-2 rounded-xl bg-[var(--mint-teal-soft)] p-3 text-sm">{api.data.hub.announcement}</p>}
      </header>

      {api.data.hub.allowTimedExam && (
        <Card className="!border-[3px] !border-[#1e293b] bg-[#fef3c7]">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <Badge tone="gold">限時段考考題專區</Badge>
              <p className="mt-2 text-sm text-muted">正式題目會計時，開始與完成時間、作答者和成績會記錄到管理員分析。</p>
            </div>
            <Button variant="game-gold" loading={starting} disabled={Boolean(timed) || starting} onClick={() => void startTimed()}>
              {timed ? `剩餘 ${formatRemaining(remaining)}` : starting ? "正在準備題目…" : "開始限時段考"}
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
            {timedQuestions.map((question, index) => {
              const state = paletteState(index);
              return (
                <button
                  key={question.id}
                  type="button"
                  onClick={() => goToQuestion(index)}
                  aria-label={`第 ${index + 1} 題：${PALETTE_LABEL[state]}`}
                  title={`第 ${index + 1} 題：${PALETTE_LABEL[state]}`}
                  className={`flex h-9 w-9 items-center justify-center rounded-full border text-xs font-black transition ${state === "current" ? "scale-110 border-[var(--mint-teal-dark)] bg-[var(--mint-teal-dark)] text-white" : state === "answered" ? "border-emerald-200/70 bg-emerald-400/25 text-[var(--mint-teal-dark)]" : state === "skipped" ? "border-amber-200/70 bg-amber-400/25 text-[#92400e]" : "border-[var(--mint-line)] bg-white text-[var(--mint-muted)] hover:border-[var(--mint-teal)]"}`}
                >
                  {index + 1}
                </button>
              );
            })}
          </div>
          <div className="mt-4 flex flex-wrap gap-x-4 gap-y-2 text-xs text-muted">
            <span><i className="mr-1.5 inline-block h-2.5 w-2.5 rounded-full bg-[var(--mint-teal-dark)] align-middle" />目前題目</span>
            <span><i className="mr-1.5 inline-block h-2.5 w-2.5 rounded-full bg-emerald-400 align-middle" />已作答</span>
            <span><i className="mr-1.5 inline-block h-2.5 w-2.5 rounded-full bg-amber-400 align-middle" />已跳過</span>
            <span><i className="mr-1.5 inline-block h-2.5 w-2.5 rounded-full bg-[#cbd5e1] align-middle" />未作答</span>
          </div>
        </Card>
      )}

      {timed && timedQuestions[timedIndex] && (
        <Card title={`第 ${timedIndex + 1} / ${timedQuestions.length} 題`} subtitle="時間到會自動提交">
          {(timedQuestions[timedIndex].images ?? []).length > 0 && (
            <div className="mb-3 space-y-2">
              {(timedQuestions[timedIndex].images ?? []).map((img) => (
                // eslint-disable-next-line @next/next/no-img-element -- 題目圖片是原卷圖檔（Wei 上傳的靜態 png），不需要 next/image 的最佳化管線
                <img key={img.src} src={img.src} alt={img.alt} className="max-w-full rounded-xl border border-[#e2e8f0]" onError={(event) => { (event.currentTarget as HTMLImageElement).style.display = "none"; }} />
              ))}
            </div>
          )}
          <p className="whitespace-pre-wrap text-lg font-semibold leading-8">{timedQuestions[timedIndex].stem}</p>
          {timedQuestions[timedIndex].options.length ? (
            <div className="mt-4 grid gap-2 sm:grid-cols-2">
              {timedQuestions[timedIndex].options.map((option) => (
                <Button key={option} variant={timedAnswers[timedQuestions[timedIndex].id] === option ? "primary" : "outline"} onClick={() => setTimedAnswers((value) => ({ ...value, [timedQuestions[timedIndex].id]: option }))}>{option}</Button>
              ))}
            </div>
          ) : (
            <Input className="mt-4" value={timedAnswers[timedQuestions[timedIndex].id] ?? ""} onChange={(event) => setTimedAnswers((value) => ({ ...value, [timedQuestions[timedIndex].id]: event.target.value }))} placeholder="輸入答案" />
          )}
          <div className="mt-4 flex flex-wrap gap-2">
            <Button variant="outline" disabled={timedIndex === 0} onClick={() => goToQuestion(timedIndex - 1)}>上一題</Button>
            {timedIndex < timedQuestions.length - 1 ? (
              <>
                <Button onClick={() => goToQuestion(timedIndex + 1)}>下一題</Button>
                <Button variant="ghost" disabled={submitting} onClick={() => setConfirmEarlySubmit(true)}>提早交卷</Button>
              </>
            ) : (
              <Button variant="game-gold" loading={submitting} onClick={() => void submitTimed()}>提交限時段考</Button>
            )}
          </div>
        </Card>
      )}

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
          <p className="text-sm text-muted">得分 {timedResult.score} / {timedResult.total}，紀錄已保存。</p>
        </Card>
      )}
    </div>
  );
}
