"use client";
import { useParams, useRouter } from "next/navigation";
import { useCallback, useEffect, useRef, useState } from "react";
import { ZoneHeader } from "@/components/brand";
import { Button, Card, Confirm, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { ExamHeader, ExamNotice, ExamOptionImage, ExamQuestionImage, QuestionNumberButton, QuestionNumberLegend, useExamMode, type QuestionNumberState } from "@/components/exam-mode";
import { isImageOption, LISTENING_EXAM_SECONDS, LISTENING_EXIT_PATH } from "@/lib/exam-mode";
import { useApi } from "@/lib/api";
import { announceNovaBalance } from "@/lib/nova-balance";

/**
 * GSAT 聽力練習（Wei 2026-12-13）：
 *  1. 考前提醒：先看規則（音檔只能播放不能下載、不能拖動進度；答過的題不能回頭改；
 *     跳過也不能回來補答），按「開始作答」才進測驗。
 *  2. 專屬播放器（Wei 2026-12-14）：按下注意事項的開始鍵後自動播放，
 *     沒有播放／暫停鍵、不能拖進度；只有播放狀態＋進度顯示（播放位置／
 *     緩衝、目前時間／總長），不用原生 <audio controls>；
 *     沒有下載按鈕、不顯示直接檔案連結、播放器上停用右鍵選單。
 *     音檔走簽名代理（/api/audio/gsat-listening），Blob 直連不外洩。
 *  3. 聽力限定、不能回頭：答過（或跳過）的題目鎖定，題號盤只顯示
 *     進度、不能點回已答題目，也不能跳到後面的題目；一次只做當前題。
 *  4. 送出後看成績：答對題數、等級（從該份的等級說明解析，解析不到
 *     就只顯示等級說明原文、不編造）、逐題對照。
 * 寫作試卷不在這裡（走 /exam-hubs/:id），那邊保持正常來回作答。
 */

type ListeningQuestion = {
  qIndex: number; paperNumber: number; part: string; type: "single" | "multiple";
  question: string; options: string[]; questionImage: string | null; optionsSpoken: boolean;
};
type ListeningSetDetail = {
  id: string; title: string; example: number | null; audioDurationSec: number | null;
  audioReady: boolean; audioUrl: string | null; gradeScale: string; questions: ListeningQuestion[];
};
type SubmitResult = {
  score: number; total: number;
  results: Array<{ questionId: string; correct: boolean; expected: string; given: string; explanation: string }>;
  attemptId: string; gradeScale: string;
  novaReward?: { earned: number; balance: number; dailyCapReached: boolean; rankingCounted?: boolean } | null;
};

/** 從等級說明解析等級（防禦式：解析不到就回 null，不編造）。
 *  來源格式如 "A = 36+ correct; B = 27–35 correct; C = 13–26 correct;
 *  F = fewer than 13 correct" 或中文 "A 答對題數 36.00 題以上（含）…
 *  F 未滿 13.00 題"。只認「以上／+／– 範圍起點」為下限。 */
function levelFromGradeScale(gradeScale: string, score: number): string | null {
  if (!gradeScale) return null;
  const mins = new Map<string, number>();
  // 上限等級（「未滿 / fewer than N」）：分數低於 N 時就是這個等級（通常是 F）。
  const maxes = new Map<string, number>();
  for (const letter of ["A", "B", "C", "D", "E", "F"]) {
    const m = gradeScale.match(new RegExp(`${letter}[^0-9A-F]{0,24}?([0-9]+(?:\\.[0-9]+)?)`));
    if (!m) continue;
    const idx = m.index ?? 0;
    const matched = m[0];
    const window = gradeScale.slice(idx, idx + matched.length + 12);
    if (/未滿|fewer than|less than|below/i.test(window)) {
      // 上限不取整：分數是整數，「未滿 12.5」就是 < 12.5（12 達標、13 不達標）。
      maxes.set(letter, Number(m[1]));
      continue;
    }
    const after = gradeScale.slice(idx + matched.length, idx + matched.length + 12);
    if (/以上|\+|–|-|~|to/i.test(after) || /以上/.test(gradeScale.slice(idx, idx + matched.length + 8))) {
      // 下限取無條件進位：門檻 26.5 代表整數分數要 27 才達標（26 < 26.5）。
      mins.set(letter, Math.ceil(Number(m[1])));
    }
  }
  if (mins.size === 0 && maxes.size === 0) return null;
  let best: string | null = null;
  let bestMin = -1;
  for (const [letter, min] of mins) {
    if (score >= min && min > bestMin) { best = letter; bestMin = min; }
  }
  if (best) return best;
  // 低於所有下限：先看有沒有「未滿」等級適用（分數 < 其上限）。
  let under: string | null = null;
  let underMax = Infinity;
  for (const [letter, max] of maxes) {
    if (score < max && max < underMax) { under = letter; underMax = max; }
  }
  if (under) return under;
  // 沒有「未滿」等級：回最低下限的等級。
  const lowest = [...mins.entries()].sort((a, b) => a[1] - b[1])[0];
  return lowest ? lowest[0] : null;
}

function formatTime(sec: number): string {
  if (!Number.isFinite(sec) || sec < 0) return "0:00";
  const m = Math.floor(sec / 60);
  const s = Math.floor(sec % 60);
  return `${m}:${String(s).padStart(2, "0")}`;
}

const LETTERS = ["A", "B", "C", "D", "E", "F"];

/**
 * 播放器（Wei 2026-12-14）：開始鍵（使用者手勢）後自動播放；沒有
 * 播放／暫停／快轉／倒退控制，進度只能看。任何跳轉都拉回最後播放
 * 位置；被系統中斷（來電、媒體鍵）時嘗試自動續播，真的播不了才
 * 顯示「繼續播放」——那是恢復，不是暫停控制。沒有下載、右鍵停用。
 */
function ListeningPlayer({ src, durationSec, onDuration }: {
  src: string;
  durationSec: number | null;
  onDuration: (seconds: number) => void;
}) {
  // Freeze the first signed URL for the whole exam: detail refetches
  // (60s cache expiry / shell sync) return a NEW signed URL, and swapping
  // <audio src> mid-play reloads the file from 0:00 — the restart bug.
  const [stableSrc] = useState(src);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const lastPlayedRef = useRef(0);
  const revertingRef = useRef(false);
  const endedRef = useRef(false);
  const resumeAttemptRef = useRef(0);
  const [playing, setPlaying] = useState(false);
  const [ended, setEnded] = useState(false);
  const [interrupted, setInterrupted] = useState(false);
  const [current, setCurrent] = useState(0);
  const [duration, setDuration] = useState(durationSec ?? 0);
  const [buffered, setBuffered] = useState(0);

  useEffect(() => {
    const audio = audioRef.current;
    if (!audio) return;
    const tryPlay = () => {
      void audio.play().then(() => setInterrupted(false)).catch(() => setInterrupted(true));
    };
    const onTime = () => {
      // 正常播放才更新「最後播放位置」；跳轉造成的 timeupdate 不採用。
      if (!revertingRef.current && audio.currentTime >= lastPlayedRef.current - 0.5) {
        lastPlayedRef.current = audio.currentTime;
      }
      setCurrent(lastPlayedRef.current);
    };
    const onSeeking = () => {
      // 任何快轉／倒退（拖曳、鍵盤、媒體鍵）都拉回最後播放位置。
      if (revertingRef.current) return;
      if (Math.abs(audio.currentTime - lastPlayedRef.current) > 0.5) {
        revertingRef.current = true;
        audio.currentTime = lastPlayedRef.current;
        window.setTimeout(() => { revertingRef.current = false; }, 0);
      }
    };
    const onMeta = () => {
      if (Number.isFinite(audio.duration) && audio.duration > 0) {
        setDuration(audio.duration);
        onDuration(audio.duration);
      }
    };
    const onProgress = () => {
      try {
        if (audio.buffered.length > 0) setBuffered(audio.buffered.end(audio.buffered.length - 1));
      } catch { /* ignore */ }
    };
    const onPlay = () => { setPlaying(true); setInterrupted(false); };
    const onPause = () => {
      setPlaying(false);
      // 不能暫停：播完前被暫停（媒體鍵、系統中斷）就嘗試續播；
      // 節流避免與系統互搶造成迴圈，失敗才顯示恢復按鈕。
      if (endedRef.current || audio.ended) return;
      const now = Date.now();
      if (now - resumeAttemptRef.current > 1500) {
        resumeAttemptRef.current = now;
        window.setTimeout(tryPlay, 250);
      } else {
        setInterrupted(true);
      }
    };
    const onEnded = () => { endedRef.current = true; setEnded(true); setPlaying(false); setInterrupted(false); };
    const onError = () => {
      // Stream hiccup: reload the SAME frozen URL and seek back to the
      // last played position instead of restarting from 0:00.
      if (endedRef.current) return;
      const at = lastPlayedRef.current;
      revertingRef.current = true;
      audio.load();
      const restore = () => {
        try { audio.currentTime = at; } catch { /* metadata not ready */ }
        revertingRef.current = false;
        tryPlay();
      };
      audio.addEventListener("loadedmetadata", restore, { once: true });
      window.setTimeout(() => { revertingRef.current = false; }, 3000);
    };
    audio.addEventListener("timeupdate", onTime);
    audio.addEventListener("seeking", onSeeking);
    audio.addEventListener("loadedmetadata", onMeta);
    audio.addEventListener("progress", onProgress);
    audio.addEventListener("play", onPlay);
    audio.addEventListener("pause", onPause);
    audio.addEventListener("ended", onEnded);
    audio.addEventListener("error", onError);
    // 自動播放：掛載緊接在注意事項「開始」點擊之後（使用者手勢內）。
    tryPlay();
    return () => {
      audio.removeEventListener("timeupdate", onTime);
      audio.removeEventListener("seeking", onSeeking);
      audio.removeEventListener("loadedmetadata", onMeta);
      audio.removeEventListener("progress", onProgress);
      audio.removeEventListener("play", onPlay);
      audio.removeEventListener("pause", onPause);
      audio.removeEventListener("ended", onEnded);
      audio.removeEventListener("error", onError);
    };
    // onDuration is a stable callback from the page.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stableSrc]);

  const resume = () => {
    const audio = audioRef.current;
    if (!audio || endedRef.current) return;
    void audio.play().then(() => setInterrupted(false)).catch(() => setInterrupted(true));
  };

  const frac = duration > 0 ? Math.min(1, current / duration) : 0;
  const bufferedFrac = duration > 0 ? Math.min(1, buffered / duration) : 0;

  return (
    <div
      className="rounded-2xl border-2 border-[#1e293b] bg-white p-3 shadow-[0_3px_0_#1e293b]"
      onContextMenu={(e) => e.preventDefault()}
      aria-label="聽力播放器（音檔自動播放，不能暫停、快轉或下載）"
    >
      {/* 隱藏的 audio：沒有 controls，來源是簽名代理 URL，不是 Blob 直連。 */}
      <audio ref={audioRef} src={stableSrc} preload="auto" onContextMenu={(e) => e.preventDefault()} />
      <div className="flex items-center gap-3">
        <span
          aria-live="polite"
          className={`flex h-11 shrink-0 items-center justify-center rounded-full px-3 text-xs font-black text-white ${ended ? "bg-[#64748b]" : playing ? "bg-[#4338ca]" : "bg-[#b45309]"}`}
        >
          {ended ? "已播完" : playing ? "▶ 播放中" : "音檔中斷"}
        </span>
        <div className="min-w-0 flex-1">
          <div
            role="progressbar"
            aria-label="播放進度（不能拖動）"
            aria-valuemin={0}
            aria-valuemax={Math.round(duration)}
            aria-valuenow={Math.round(current)}
            className="relative h-3 w-full cursor-not-allowed touch-none select-none rounded-full bg-[#e2e8f0]"
          >
            <div className="absolute inset-y-0 left-0 rounded-full bg-[#c7d2fe]" style={{ width: `${bufferedFrac * 100}%` }} />
            <div className="absolute inset-y-0 left-0 rounded-full bg-[#4338ca]" style={{ width: `${frac * 100}%` }} />
          </div>
          <div className="mt-1 flex items-center justify-between text-xs font-bold tabular-nums text-muted">
            <span>{formatTime(current)}</span>
            <span>{formatTime(duration)}</span>
          </div>
        </div>
      </div>
      {interrupted && !ended && (
        <button
          type="button"
          onClick={resume}
          className="focus-ring mt-2 w-full rounded-xl border-2 border-[#b45309] bg-[#fffbeb] px-3 py-2 text-sm font-black text-[#92400e]"
        >
          音檔被中斷，點此繼續播放
        </button>
      )}
      <p className="mt-2 text-[11px] leading-4 text-muted">音檔自動播放，不能暫停、快轉、倒退或下載；進度條不能拖動或快轉，只能看。</p>
    </div>
  );
}

export default function GsatListeningPage() {
  const params = useParams();
  const router = useRouter();
  const id = String(params.id ?? "");
  const detailApi = useApi<{ set: ListeningSetDetail }>(id ? `/gsat-listening/sets/${id}` : null);
  const [phase, setPhase] = useState<"rules" | "practice" | "result">("rules");
  const [current, setCurrent] = useState(0);
  // 已答的題（index -> 答案字母）；跳過的題另記。locked = 已答或已跳過。
  // 不用 useEffect 初始化陣列——題數在資料回來後才知道，effect 內
  // setState 會造成連鎖渲染（eslint react-hooks/set-state-in-effect）。
  const [answers, setAnswers] = useState<Record<number, string>>({});
  const [skipped, setSkipped] = useState<ReadonlySet<number>>(new Set());
  const [selected, setSelected] = useState<string[]>([]);
  const [submitting, setSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [result, setResult] = useState<SubmitResult | null>(null);
  const [confirmExit, setConfirmExit] = useState(false);
  // Exam timer (Wei 2026-12-14): audio length + finish grace, counted
  // from the 注意事項 start click; timeout auto-submits what is answered.
  const [deadline, setDeadline] = useState<number | null>(null);
  const [remaining, setRemaining] = useState<number | null>(null);
  const startedAtRef = useRef<number | null>(null);
  const autoSubmittedRef = useRef(false);
  // Hide top/bottom nav + Novi FAB during the exam; restore on result.
  useExamMode(phase === "practice");

  const set = detailApi.data?.set ?? null;
  const questions = set?.questions ?? [];
  const total = questions.length;
  const isLocked = (i: number) => i in answers || skipped.has(i);
  const doneCount = Object.keys(answers).length + skipped.size;

  const startPractice = () => {
    // The notice start click is the user gesture: the player mounts and
    // autoplays inside it, and the exam timer starts from this moment.
    const now = Date.now();
    startedAtRef.current = now;
    autoSubmittedRef.current = false;
    // Wei 2026-12-14: every listening exam is fixed 50 minutes.
    setDeadline(now + LISTENING_EXAM_SECONDS * 1000);
    setRemaining(LISTENING_EXAM_SECONDS);
    setPhase("practice");
  };

  // If the stored duration was missing, the player's metadata fills it in
  // and the deadline is anchored to the original start click.
  const handleAudioDuration = useCallback((_seconds: number) => {
    // Timer is fixed 50 minutes; audio metadata no longer moves it.
  }, []);

  const q = questions[current];
  const pickCount = q?.type === "multiple" ? 2 : 1;

  const toggleSelect = (letter: string) => {
    if (!q || isLocked(current)) return;
    setSelected((prev) => {
      if (prev.includes(letter)) return prev.filter((l) => l !== letter);
      if (prev.length >= pickCount) return [...prev.slice(1), letter];
      return [...prev, letter];
    });
  };

  const confirmAnswer = () => {
    if (!q || selected.length === 0) return;
    const answer = [...selected].sort().join("");
    const nextAnswers = { ...answers, [current]: answer };
    setAnswers(nextAnswers);
    setSelected([]);
    if (current + 1 < total) setCurrent(current + 1);
  };

  const skipQuestion = () => {
    if (!q) return;
    setSkipped((prev) => new Set(prev).add(current));
    setSelected([]);
    if (current + 1 < total) setCurrent(current + 1);
  };

  const submitAll = async (finalAnswers: Record<number, string>) => {
    setSubmitting(true);
    setSubmitError(null);
    try {
      const res = await fetch(`/api/gsat-listening/sets/${id}/submit`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ answers: questions.map((_, i) => finalAnswers[i] ?? "") }),
      });
      const body = await res.json().catch(() => null);
      if (!res.ok) throw new Error(body?.error?.message ?? body?.message ?? "送出失敗，請再試一次。");
      setResult(body as SubmitResult);
      if (body?.novaReward) announceNovaBalance(body.novaReward.balance);
      setPhase("result");
    } catch (e) {
      setSubmitError(e instanceof Error ? e.message : "送出失敗，請再試一次。");
    } finally {
      setSubmitting(false);
    }
  };

  // Countdown tick + timeout auto-submit (honest: unanswered = blank,
  // a failed submit keeps the answers on screen with a retry).
  useEffect(() => {
    if (phase !== "practice" || deadline === null) return;
    const tick = () => setRemaining(Math.max(0, Math.ceil((deadline - Date.now()) / 1000)));
    tick();
    const timer = window.setInterval(tick, 500);
    return () => window.clearInterval(timer);
  }, [phase, deadline]);

  useEffect(() => {
    if (phase !== "practice" || remaining !== 0 || autoSubmittedRef.current) return;
    autoSubmittedRef.current = true;
    void submitAll(answers);
    // submitAll/answers are read at timeout; re-running on every answer
    // would re-arm the timeout.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [phase, remaining]);

  const loading = detailApi.loading;
  const error = detailApi.error;
  const title = set ? (set.example ? `聽力示例 ${set.example}` : set.title) : "聽力練習";

  // 選項列：有印出的選項就顯示文字／圖片；選項在音檔裡（Q5–8）就只顯示 A–D。
  const optionLetters: string[] = q
    ? (q.options.length > 0 ? q.options.map((_, i) => LETTERS[i]) : LETTERS.slice(0, 4))
    : [];

  const hasImageOptions = Boolean(q && q.options.some((option) => isImageOption(option)));
  const listeningDurationLabel = "50 分鐘";

  return (
    <div className="zone-theme-gsat space-y-4">
      {phase === "practice" && set ? (
        <ExamHeader
          title={title}
          remainingSeconds={remaining}
          progressLabel={`已完成 ${doneCount}/${total}`}
          progressFraction={total ? doneCount / total : 0}
          onExit={() => setConfirmExit(true)}
        />
      ) : phase === "result" || !set ? (
        <ZoneHeader zone="gsat" kicker="StudyNova / Listening" title={title} subtitle={set ? `${set.questions.length} 題・聽力限定・答過不能回頭` : undefined} />
      ) : null}

      {loading && <Card><Skeleton lines={6} /></Card>}
      {error && <ErrorState message={error} onRetry={() => detailApi.reload()} />}
      {!loading && !error && !set && <Card><EmptyState title="找不到這份聽力練習" hint="可能還沒匯入，或連結不正確。" /></Card>}

      {!loading && !error && set && phase === "rules" && (
        <ExamNotice
          kind="listening"
          title={title}
          questionCount={total}
          durationLabel={listeningDurationLabel}
          startLabel="我已閱讀，開始聽力考試"
          extraRules={[
            `全部 ${total} 題都作答後才能送出試卷；考試時間固定 50 分鐘，時間到會自動交卷，未作答以未作答計分。`,
            ...(set.audioReady ? [] : ["注意：這份的音檔尚未上傳，現在只能看題目作答；音檔上傳後再回來聽一次。"]),
          ]}
          onStart={startPractice}
          onCancel={() => router.push(LISTENING_EXIT_PATH)}
        />
      )}

      {!loading && !error && set && phase === "practice" && q && (
        <>
          <div className="sticky top-[68px] z-10 -mx-1 bg-white/95 px-1 py-2 backdrop-blur">
            {set.audioReady && set.audioUrl ? (
              <ListeningPlayer src={set.audioUrl} durationSec={set.audioDurationSec} onDuration={handleAudioDuration} />
            ) : (
              <div className="rounded-2xl border-2 border-[#b45309] bg-[#fffbeb] p-3 text-sm font-bold text-[#92400e]">
                音檔尚未上傳，現在只能看題目作答。
              </div>
            )}
          </div>

          {/* 題號盤：只顯示進度，不能點回已答題、不能跳題。 */}
          <div className="flex flex-wrap gap-1.5" aria-label={`已完成 ${doneCount} / ${total} 題`}>
            {questions.map((item, i) => {
              const state: QuestionNumberState = i === current && !isLocked(i) ? "current" : skipped.has(i) ? "skipped" : isLocked(i) ? "locked" : "unanswered";
              return <QuestionNumberButton key={item.qIndex} number={item.paperNumber} state={state} />;
            })}
          </div>
          <QuestionNumberLegend states={["current", "locked", "skipped", "unanswered"]} />

          <Card>
            <p className="text-xs font-bold text-muted">{q.part}・第 {q.paperNumber} 題 / 共 {total} 題{q.type === "multiple" ? "・請選出兩個" : ""}</p>
            {q.questionImage ? (
              <div className="mt-3">
                <ExamQuestionImage src={q.questionImage} alt={`第 ${q.paperNumber} 題圖片`} />
              </div>
            ) : null}
            <p className="mt-3 whitespace-pre-line text-base leading-7 font-bold text-[#1e293b]">{q.question}</p>
            {q.type === "multiple" && q.optionsSpoken ? (
              <p className="mt-2 text-sm leading-6 text-muted">選項在音檔裡念出，請選出兩個符合圖片的選項。</p>
            ) : null}

            <div className={`mt-4 grid gap-2 ${hasImageOptions ? "grid-cols-2 sm:gap-3" : ""}`}>
              {optionLetters.map((letter, i) => {
                const option = q.options.length > 0 ? q.options[i] : null;
                const isImage = typeof option === "string" && isImageOption(option);
                const active = selected.includes(letter);
                return (
                  <button
                    key={letter}
                    type="button"
                    onClick={() => toggleSelect(letter)}
                    disabled={isLocked(current)}
                    aria-pressed={active}
                    className={`flex w-full ${isImage ? "flex-col items-stretch gap-2 text-center" : "items-center gap-3 text-left"} rounded-2xl border-2 p-3 focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50 ${
                      active ? "border-[#4338ca] bg-[#eef2ff]" : "border-[#e2e8f0] bg-white"
                    }`}
                  >
                    <span className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-sm font-black ${active ? "bg-[#4338ca] text-white" : "bg-[#f1f5f9] text-[#475569]"}`}>
                      {letter}
                    </span>
                    {isImage ? (
                      <ExamOptionImage src={option as string} alt={`選項 ${letter}`} />
                    ) : (
                      <span className="min-w-0 flex-1 text-sm leading-6 text-[#1e293b]">{option ?? "（聽音檔作答）"}</span>
                    )}
                  </button>
                );
              })}
            </div>

            <div className="mt-4 flex flex-wrap items-center gap-2">
              <Button onClick={confirmAnswer} disabled={selected.length === 0 || selected.length < pickCount || isLocked(current) || submitting}>
                確認並下一題
              </Button>
              <Button variant="secondary" onClick={skipQuestion} disabled={isLocked(current) || submitting}>
                跳過這題
              </Button>
              <Button onClick={() => void submitAll(answers)} disabled={doneCount < total || submitting}>
                送出試卷（{doneCount}/{total}）
              </Button>
              {doneCount < total ? <span className="text-xs text-muted">全部 {total} 題作答後才能送出，還剩 {total - doneCount} 題</span> : null}
              {selected.length > 0 && selected.length < pickCount ? (
                <span className="text-xs text-muted">再選 {pickCount - selected.length} 個</span>
              ) : null}
            </div>
            <p className="mt-3 text-xs leading-5 text-muted">按「確認」或「跳過」後，這題就鎖定，不能回頭改。</p>
          </Card>
          {remaining === 0 && (
            <p role="status" className="rounded-2xl border-2 border-[#b91c1c] bg-[#fee2e2] px-4 py-3 text-sm font-black text-[#b91c1c]">
              時間已到，正在自動交卷…若交卷失敗，請用下方重試（未作答以未作答計分）。
            </p>
          )}
          {submitError && <ErrorState message={submitError} onRetry={() => void submitAll(answers)} />}
          {submitting && <Card><Skeleton lines={3} /></Card>}
        </>
      )}

      <Confirm
        open={confirmExit}
        title="離開聽力考試？"
        description="你這次的作答將不會被記錄"
        onCancel={() => setConfirmExit(false)}
        onConfirm={() => { setConfirmExit(false); router.push(LISTENING_EXIT_PATH); }}
        danger
      />

      {!loading && !error && set && phase === "result" && result && (
        <>
          <Card>
            <h2 className="text-base font-black text-[#1e293b]">成績</h2>
            <p className="mt-2 text-3xl font-black text-[#4338ca]">{result.score} / {result.total} 題</p>
            {(() => {
              const level = levelFromGradeScale(result.gradeScale, result.score);
              return level ? <p className="mt-1 text-base font-black text-[#1e293b]">等級：{level}</p> : null;
            })()}
            {result.novaReward && (
              <p className="mt-2 inline-flex items-center gap-1 rounded-full border-2 border-[#1e293b] bg-[#fef3c7] px-3 py-1 text-sm font-black text-[#92400e]">
                {result.novaReward.earned > 0 ? `+${result.novaReward.earned} Nova` : "今日題庫 Nova 已達上限"}・餘額 {result.novaReward.balance} Nova{result.novaReward.rankingCounted === false ? "・未答滿，本次不計排行榜積分" : ""}
              </p>
            )}
            {result.gradeScale ? (
              <p className="mt-2 whitespace-pre-line text-xs leading-5 text-muted">等級說明：{result.gradeScale}</p>
            ) : null}
          </Card>
          <Card>
            <h2 className="mb-3 text-base font-black text-[#1e293b]">逐題對照</h2>
            <div className="space-y-2">
              {questions.map((item, i) => {
                const r = result.results[i];
                const given = answers[i] ?? "";
                return (
                  <div key={item.qIndex} className="rounded-2xl border border-[#e2e8f0] bg-white p-3">
                    <p className="text-sm font-black text-[#1e293b]">
                      第 {item.paperNumber} 題 {r ? (r.correct ? "✓ 答對" : "✗ 答錯") : ""}
                    </p>
                    <p className="mt-1 text-xs leading-5 text-muted">
                      你的答案：{given || "（跳過）"}・正確答案：{r ? r.expected : "—"}
                    </p>
                  </div>
                );
              })}
            </div>
          </Card>
        </>
      )}
    </div>
  );
}
