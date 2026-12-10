"use client";

import { useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";

export const VOA_CREDIT = "來源：VOA Learning English（美國政府作品，公有領域）";

/**
 * VOA daily listening + comprehension quiz.
 *
 * Flow (Wei 2026-12-08): SELECT first, then enter the formal zone.
 * 1) 選擇畫面 — today's story is shown as one card to pick; nothing
 *    plays and no quiz is shown here.
 * 2) 正式 VOA 區 — the immersive focus zone: audio, transcript toggle,
 *    and the story's quiz (3 original multiple-choice questions, instant
 *    feedback per question). Submitting the finished quiz counts toward
 *    the daily goal exactly once (server-guarded); the listen-only
 *    「完成今日聽力」 button is kept for users who only listen.
 * Leaving the formal zone returns to the selection screen.
 *
 * Quiz questions live in migration 0158 (3 per story, 14 stories).
 */

type VoaStory = { id: string; title: string; audioUrl: string; transcript: string; level: string; sourceUrl: string };
type VoaToday = { story: VoaStory | null };
type QuizQuestion = { qIndex: number; question: string; options: string[] };
type QuizResponse = { questions: QuizQuestion[] };
type CheckResult = { correct: boolean; correctAnswer: string; explanation: string };
type QuizSubmitResult = { score: number; total: number; results: Array<{ qIndex: number; correct: boolean; correctAnswer: string; explanation: string }>; voaCompleted: boolean };

type Stage = "select" | "formal";

const LEVEL_LABEL: Record<string, string> = { beginner: "初級", intermediate: "中級" };

export default function VoaDaily() {
  const toast = useToast();
  const today = useApi<VoaToday>("/voa/today");
  const [stage, setStage] = useState<Stage>("select");
  const [showTranscript, setShowTranscript] = useState(false);
  const [completed, setCompleted] = useState(false);
  const [busy, setBusy] = useState(false);

  const story = today.data?.story ?? null;

  // ---- Quiz state (formal zone only) ----
  const quizQuery = useApi<QuizResponse>(stage === "formal" && story ? `/voa/${story.id}/quiz` : null, [stage, story?.id]);
  const questions = quizQuery.data?.questions ?? [];
  const [picked, setPicked] = useState<Record<number, string>>({});
  const [feedback, setFeedback] = useState<Record<number, CheckResult>>({});
  const [checking, setChecking] = useState<Record<number, boolean>>({});
  const [quizResult, setQuizResult] = useState<QuizSubmitResult | null>(null);
  const [quizBusy, setQuizBusy] = useState(false);

  const answeredCount = questions.filter((q) => picked[q.qIndex] !== undefined).length;
  const allAnswered = questions.length > 0 && answeredCount === questions.length;

  const enterFormal = () => {
    if (!story) return;
    setStage("formal");
  };

  const leaveFormal = () => setStage("select");

  const completeListening = async () => {
    if (!story || busy || completed) return;
    setBusy(true);
    try {
      const result = await apiPost<{ completed: boolean }>(`/voa/${story.id}/complete`, {});
      if (result.completed) {
        setCompleted(true);
        toast.push("success", "今日 VOA 聽力已完成！");
      }
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "完成記錄失敗，請稍後再試");
    } finally {
      setBusy(false);
    }
  };

  const checkOne = async (qIndex: number, option: string) => {
    if (!story || feedback[qIndex] || checking[qIndex] || quizResult) return;
    setPicked((prev) => ({ ...prev, [qIndex]: option }));
    setChecking((prev) => ({ ...prev, [qIndex]: true }));
    try {
      const data = await apiPost<CheckResult>(`/voa/${story.id}/quiz/check`, { qIndex, answer: option });
      setFeedback((prev) => ({ ...prev, [qIndex]: data }));
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "檢查失敗，請稍後再試");
    } finally {
      setChecking((prev) => ({ ...prev, [qIndex]: false }));
    }
  };

  const submitQuiz = async () => {
    if (!story || quizBusy || quizResult || !allAnswered) return;
    setQuizBusy(true);
    try {
      const ordered = questions.map((q) => picked[q.qIndex] ?? "");
      const data = await apiPost<QuizSubmitResult>(`/voa/${story.id}/quiz/submit`, { answers: ordered });
      setQuizResult(data);
      if (data.voaCompleted) {
        setCompleted(true);
        toast.push("success", "測驗完成，今日 VOA 已計入每日目標！");
      }
    } catch (error) {
      toast.push("error", error instanceof Error ? error.message : "交卷失敗，請稍後再試");
    } finally {
      setQuizBusy(false);
    }
  };

  return (
    <Card
      title={stage === "formal" ? "正式 VOA 區" : "VOA 每日聽力"}
      subtitle={
        stage === "formal"
          ? "正式測驗區：先聽音檔，再做理解測驗。離開正式區會回到選擇畫面。"
          : "每天一篇 VOA Learning English，先選故事，再進入正式區聽＋做測驗。"
      }
    >
      {today.loading && <Skeleton lines={4} />}
      {today.error && <ErrorState message={today.error} onRetry={today.reload} />}
      {!today.loading && !today.error && !story && (
        <EmptyState title="今日 VOA 聽力尚未準備好" hint="管理員匯入 VOA 故事後，這裡每天會輪播一篇新的聽力。" />
      )}

      {story && stage === "select" && (
        <div className="space-y-4">
          <p className="text-sm font-bold">1・選擇今天的故事</p>
          <button
            type="button"
            onClick={enterFormal}
            className="w-full rounded-2xl border border-[var(--mint-line)] bg-white p-4 text-left transition hover:-translate-y-0.5 hover:border-[var(--mint-teal)]"
          >
            <div className="flex flex-wrap items-start justify-between gap-2">
              <div className="min-w-0">
                <p className="break-words text-lg font-black text-[#1e293b]">{story.title}</p>
                <p className="mt-1 text-xs text-muted">{VOA_CREDIT}</p>
              </div>
              <Badge tone={story.level === "beginner" ? "cyan" : "violet"}>{LEVEL_LABEL[story.level] ?? story.level}</Badge>
            </div>
            <p className="mt-3 text-xs leading-5 text-muted">進入正式區後可播放音檔、查看逐字稿，並做 3 題理解測驗。</p>
          </button>
          <div className="flex flex-wrap items-center gap-3">
            <Button onClick={enterFormal}>進入正式區</Button>
            {completed && <Badge tone="green">✓ 今日 VOA 已完成</Badge>}
          </div>
        </div>
      )}

      {story && stage === "formal" && (
        <div className="space-y-5">
          <div className="flex flex-wrap items-center gap-2">
            <p className="min-w-0 flex-1 break-words text-lg font-black text-[#1e293b]">{story.title}</p>
            <Badge tone={story.level === "beginner" ? "cyan" : "violet"}>{LEVEL_LABEL[story.level] ?? story.level}</Badge>
            <Button variant="ghost" size="sm" onClick={leaveFormal}>
              離開正式區
            </Button>
          </div>
          <p className="text-xs text-muted">{VOA_CREDIT}</p>
          <audio controls preload="none" src={story.audioUrl} className="min-h-11 w-full">
            你的瀏覽器不支援音訊播放，請改用其他瀏覽器。
          </audio>
          <div>
            <Button variant="outline" size="sm" onClick={() => setShowTranscript((value) => !value)}>
              {showTranscript ? "隱藏逐字稿" : "顯示逐字稿"}
            </Button>
            {showTranscript && (
              <div className="mt-3 max-h-72 overflow-y-auto whitespace-pre-wrap rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] p-4 text-sm leading-7 text-[#334155]">
                {story.transcript}
              </div>
            )}
            {!showTranscript && <p className="mt-2 text-xs text-muted">建議先完整聽一次，再對照逐字稿檢查沒聽懂的地方。</p>}
          </div>

          <div className="space-y-4 border-t border-[#e2e8f0] pt-4">
            <div className="flex flex-wrap items-center gap-2">
              <p className="text-sm font-bold">理解測驗</p>
              {questions.length > 0 && (
                <p className="text-xs text-muted">
                  已答 {answeredCount} / {questions.length} 題・答對題數僅供參考，不換算分數
                </p>
              )}
            </div>
            {quizQuery.loading && <Skeleton lines={3} />}
            {quizQuery.error && <ErrorState message={quizQuery.error} onRetry={quizQuery.reload} />}
            {!quizQuery.loading && !quizQuery.error && questions.length === 0 && (
              <p className="text-sm leading-6 text-muted">這篇故事目前沒有測驗題目，聽完後可直接按「完成今日聽力」。</p>
            )}
            {questions.map((q) => {
              const fb = feedback[q.qIndex];
              const chosen = picked[q.qIndex];
              return (
                <div key={q.qIndex} className="rounded-2xl border border-[var(--mint-line)] bg-white p-4">
                  <p className="break-words text-sm font-bold leading-6">
                    第 {q.qIndex + 1} 題・{q.question}
                  </p>
                  <div className="mt-3 grid gap-2 sm:grid-cols-2">
                    {q.options.map((option) => {
                      const isPicked = chosen === option;
                      return (
                        <button
                          key={option}
                          type="button"
                          disabled={Boolean(fb) || Boolean(quizResult)}
                          onClick={() => void checkOne(q.qIndex, option)}
                          className={`min-h-11 rounded-xl border px-3 py-3 text-left text-sm font-semibold transition disabled:cursor-not-allowed disabled:opacity-60 ${isPicked ? (fb ? (fb.correct ? "border-emerald-300/70 bg-emerald-300/10" : "border-red-300/70 bg-red-300/10") : "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)]") : "border-[var(--mint-line)] hover:border-[var(--mint-teal)]"}`}
                        >
                          {option}
                        </button>
                      );
                    })}
                  </div>
                  {checking[q.qIndex] && <p className="mt-2 text-xs text-muted">檢查中…</p>}
                  {fb && (
                    <div className={`mt-3 rounded-xl border p-3 text-sm leading-6 ${fb.correct ? "border-emerald-300/30 bg-emerald-300/[.06]" : "border-red-300/30 bg-red-300/[.06]"}`}>
                      <p className="font-bold">{fb.correct ? "✓ 答對了" : `✗ 答錯了，正確答案：${fb.correctAnswer}`}</p>
                      {fb.explanation && <p className="mt-1 text-xs text-muted">解析：{fb.explanation}</p>}
                    </div>
                  )}
                </div>
              );
            })}
            {quizResult && (
              <div className="rounded-2xl border border-amber-300/30 bg-amber-300/[.06] p-4">
                <p className="text-2xl font-black text-[#92400e]">
                  測驗 {quizResult.score} / {quizResult.total}
                  <span className="ml-2 text-base">（{quizResult.total > 0 ? Math.round((quizResult.score / quizResult.total) * 100) : 0}%）</span>
                </p>
                <p className="mt-1 text-xs leading-5 text-muted">原始答對題數與百分比，僅供參考。測驗完成已計入今日 VOA 目標。</p>
              </div>
            )}
            <div className="flex flex-wrap items-center gap-2">
              {questions.length > 0 && !quizResult && (
                <Button disabled={!allAnswered} loading={quizBusy} className="w-full sm:w-auto" onClick={() => void submitQuiz()}>
                  交卷完成測驗
                </Button>
              )}
              {completed ? (
                <Badge tone="green">✓ 今日 VOA 已完成</Badge>
              ) : (
                <Button variant="outline" loading={busy} className="w-full sm:w-auto" onClick={() => void completeListening()}>
                  完成今日聽力
                </Button>
              )}
              <Button variant="ghost" onClick={leaveFormal}>
                回到選擇畫面
              </Button>
            </div>
            {story.sourceUrl && (
              <a href={story.sourceUrl} target="_blank" rel="noopener noreferrer" className="text-xs text-[var(--mint-teal-dark)] underline">
                在 VOA 官網查看原文 →
              </a>
            )}
          </div>
        </div>
      )}
    </Card>
  );
}
