"use client";
import Image from "next/image";
import { useParams } from "next/navigation";
import { useCallback, useEffect, useRef, useState } from "react";
import { ZoneHeader } from "@/components/brand";
import { Button, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { useApi } from "@/lib/api";
import { announceNovaBalance } from "@/lib/nova-balance";

/**
 * GSAT 聽力練習（Wei 2026-12-13）：
 *  1. 考前提醒：先看規則（音檔只能播放不能下載；答過的題不能回頭改；
 *     跳過也不能回來補答），按「開始作答」才進測驗。
 *  2. 專屬播放器：自訂播放 UI＋專屬進度條（播放位置／進度、緩衝、
 *     點按／拖曳快轉、目前時間／總長），不用原生 <audio controls>；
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
  novaReward?: { earned: number; balance: number; dailyCapReached: boolean } | null;
};

/** 從等級說明解析等級（防禦式：解析不到就回 null，不編造）。
 *  來源格式如 "A = 36+ correct; B = 27–35 correct; C = 13–26 correct;
 *  F = fewer than 13 correct" 或中文 "A 答對題數 36.00 題以上（含）…
 *  F 未滿 13.00 題"。只認「以上／+／– 範圍起點」為下限。 */
export function levelFromGradeScale(gradeScale: string, score: number): string | null {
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

/** 自訂播放器：沒有原生 controls、沒有下載、右鍵選單停用。 */
function ListeningPlayer({ src, durationSec }: { src: string; durationSec: number | null }) {
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const trackRef = useRef<HTMLDivElement | null>(null);
  const draggingRef = useRef(false);
  const [playing, setPlaying] = useState(false);
  const [current, setCurrent] = useState(0);
  const [duration, setDuration] = useState(durationSec ?? 0);
  const [buffered, setBuffered] = useState(0);

  const seekToFraction = useCallback((clientX: number) => {
    const audio = audioRef.current;
    const track = trackRef.current;
    if (!audio || !track || !Number.isFinite(audio.duration) || audio.duration <= 0) return;
    const rect = track.getBoundingClientRect();
    const frac = Math.min(1, Math.max(0, (clientX - rect.left) / rect.width));
    audio.currentTime = frac * audio.duration;
    setCurrent(audio.currentTime);
  }, []);

  useEffect(() => {
    const audio = audioRef.current;
    if (!audio) return;
    const onTime = () => setCurrent(audio.currentTime);
    const onMeta = () => { if (Number.isFinite(audio.duration)) setDuration(audio.duration); };
    const onProgress = () => {
      try {
        if (audio.buffered.length > 0) setBuffered(audio.buffered.end(audio.buffered.length - 1));
      } catch { /* ignore */ }
    };
    const onPlay = () => setPlaying(true);
    const onPause = () => setPlaying(false);
    audio.addEventListener("timeupdate", onTime);
    audio.addEventListener("loadedmetadata", onMeta);
    audio.addEventListener("progress", onProgress);
    audio.addEventListener("play", onPlay);
    audio.addEventListener("pause", onPause);
    return () => {
      audio.removeEventListener("timeupdate", onTime);
      audio.removeEventListener("loadedmetadata", onMeta);
      audio.removeEventListener("progress", onProgress);
      audio.removeEventListener("play", onPlay);
      audio.removeEventListener("pause", onPause);
    };
  }, [src]);

  const toggle = () => {
    const audio = audioRef.current;
    if (!audio) return;
    if (audio.paused) void audio.play().catch(() => undefined);
    else audio.pause();
  };

  const frac = duration > 0 ? Math.min(1, current / duration) : 0;
  const bufferedFrac = duration > 0 ? Math.min(1, buffered / duration) : 0;

  return (
    <div
      className="rounded-2xl border-2 border-[#1e293b] bg-white p-3"
      onContextMenu={(e) => e.preventDefault()}
      aria-label="聽力播放器（音檔只能播放，不能下載）"
    >
      {/* 隱藏的 audio：沒有 controls，來源是簽名代理 URL，不是 Blob 直連。 */}
      <audio ref={audioRef} src={src} preload="metadata" onContextMenu={(e) => e.preventDefault()} />
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={toggle}
          className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-[#4338ca] text-lg font-black text-white focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50"
          aria-label={playing ? "暫停" : "播放"}
        >
          {playing ? "❚❚" : "▶"}
        </button>
        <div className="min-w-0 flex-1">
          <div
            ref={trackRef}
            role="slider"
            aria-label="播放進度"
            aria-valuemin={0}
            aria-valuemax={Math.round(duration)}
            aria-valuenow={Math.round(current)}
            tabIndex={0}
            onKeyDown={(e) => {
              const audio = audioRef.current;
              if (!audio || !Number.isFinite(audio.duration)) return;
              if (e.key === "ArrowRight") audio.currentTime = Math.min(audio.duration, audio.currentTime + 5);
              if (e.key === "ArrowLeft") audio.currentTime = Math.max(0, audio.currentTime - 5);
            }}
            onPointerDown={(e) => {
              draggingRef.current = true;
              (e.target as HTMLElement).setPointerCapture?.(e.pointerId);
              seekToFraction(e.clientX);
            }}
            onPointerMove={(e) => { if (draggingRef.current) seekToFraction(e.clientX); }}
            onPointerUp={() => { draggingRef.current = false; }}
            className="relative h-3 w-full cursor-pointer touch-none rounded-full bg-[#e2e8f0] focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50"
          >
            <div className="absolute inset-y-0 left-0 rounded-full bg-[#c7d2fe]" style={{ width: `${bufferedFrac * 100}%` }} />
            <div className="absolute inset-y-0 left-0 rounded-full bg-[#4338ca]" style={{ width: `${frac * 100}%` }} />
            <div
              className="absolute top-1/2 h-5 w-5 -translate-x-1/2 -translate-y-1/2 rounded-full border-2 border-[#4338ca] bg-white shadow"
              style={{ left: `${frac * 100}%` }}
            />
          </div>
          <div className="mt-1 flex items-center justify-between text-xs font-bold text-muted">
            <span>{formatTime(current)}</span>
            <span>{formatTime(duration)}</span>
          </div>
        </div>
      </div>
      <p className="mt-2 text-[11px] leading-4 text-muted">音檔只能播放，不能下載；進度條可以點按或拖曳快轉。</p>
    </div>
  );
}

export default function GsatListeningPage() {
  const params = useParams();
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

  const set = detailApi.data?.set ?? null;
  const questions = set?.questions ?? [];
  const total = questions.length;
  const isLocked = (i: number) => i in answers || skipped.has(i);
  const doneCount = Object.keys(answers).length + skipped.size;

  const startPractice = () => {
    setPhase("practice");
    // 開始作答的手勢內嘗試播放（瀏覽器擋自動播放時，使用者再按播放鍵）。
    requestAnimationFrame(() => {
      const audio = document.querySelector<HTMLAudioElement>("audio");
      if (audio) void audio.play().catch(() => undefined);
    });
  };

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
    else void submitAll(nextAnswers);
  };

  const skipQuestion = () => {
    if (!q) return;
    setSkipped((prev) => new Set(prev).add(current));
    setSelected([]);
    if (current + 1 < total) setCurrent(current + 1);
    else void submitAll(answers);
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

  const loading = detailApi.loading;
  const error = detailApi.error;
  const title = set ? (set.example ? `聽力示例 ${set.example}` : set.title) : "聽力練習";

  // 選項列：有印出的選項就顯示文字／圖片；選項在音檔裡（Q5–8）就只顯示 A–D。
  const optionLetters: string[] = q
    ? (q.options.length > 0 ? q.options.map((_, i) => LETTERS[i]) : LETTERS.slice(0, 4))
    : [];

  return (
    <div className="zone-theme-gsat space-y-6">
      <ZoneHeader zone="gsat" kicker="StudyNova / Listening" title={title} subtitle={set ? `${set.questions.length} 題・聽力限定・答過不能回頭` : undefined} />

      {loading && <Card><Skeleton lines={6} /></Card>}
      {error && <ErrorState message={error} onRetry={() => detailApi.reload()} />}
      {!loading && !error && !set && <Card><EmptyState title="找不到這份聽力練習" hint="可能還沒匯入，或連結不正確。" /></Card>}

      {!loading && !error && set && phase === "rules" && (
        <Card>
          <h2 className="text-base font-black text-[#1e293b]">開始前，請先看規則</h2>
          <ul className="mt-3 space-y-2 text-sm leading-6 text-[#334155]">
            <li>・音檔只能播放，不能下載；請不要嘗試儲存音檔。</li>
            <li>・音檔會連續播放，請一邊聽一邊作答。</li>
            <li>・答過的題目不能回頭改；跳過的題目也不能回來補答。</li>
            <li>・全部 {total} 題都答過（或跳過）後，系統會自動送出並顯示成績與等級。</li>
            {set.audioReady ? null : <li className="font-bold text-[#b45309]">・注意：這份的音檔尚未上傳，現在只能看題目作答；音檔上傳後再回來聽一次。</li>}
          </ul>
          <div className="mt-5">
            <Button onClick={startPractice}>我知道了，開始作答</Button>
          </div>
        </Card>
      )}

      {!loading && !error && set && phase === "practice" && q && (
        <>
          <div className="sticky top-0 z-10 -mx-1 bg-[#f8fafc]/95 px-1 py-2 backdrop-blur">
            {set.audioReady && set.audioUrl ? (
              <ListeningPlayer src={set.audioUrl} durationSec={set.audioDurationSec} />
            ) : (
              <div className="rounded-2xl border-2 border-[#b45309] bg-[#fffbeb] p-3 text-sm font-bold text-[#92400e]">
                音檔尚未上傳，現在只能看題目作答。
              </div>
            )}
          </div>

          {/* 題號盤：只顯示進度，不能點回已答題、不能跳題。 */}
          <div className="flex flex-wrap gap-1.5" aria-label={`已完成 ${doneCount} / ${total} 題`}>
            {questions.map((item, i) => (
              <span
                key={item.qIndex}
                className={`flex h-8 w-8 items-center justify-center rounded-lg border-2 text-xs font-black ${
                  isLocked(i)
                    ? "border-[#4338ca] bg-[#4338ca] text-white"
                    : i === current
                      ? "border-[#4338ca] bg-white text-[#4338ca]"
                      : "border-[#e2e8f0] bg-white text-[#94a3b8]"
                }`}
                aria-label={`第 ${item.paperNumber} 題${isLocked(i) ? "（已鎖定）" : i === current ? "（目前）" : "（未到）"}`}
              >
                {item.paperNumber}
              </span>
            ))}
          </div>

          <Card>
            <p className="text-xs font-bold text-muted">{q.part}・第 {q.paperNumber} 題 / 共 {total} 題{q.type === "multiple" ? "・請選出兩個" : ""}</p>
            {q.questionImage ? (
              <div className="relative mt-3 w-full overflow-hidden rounded-2xl border border-[#e2e8f0]">
                <Image src={q.questionImage} alt={`第 ${q.paperNumber} 題圖片`} width={800} height={600} className="h-auto w-full" unoptimized />
              </div>
            ) : null}
            <p className="mt-3 whitespace-pre-line text-base leading-7 font-bold text-[#1e293b]">{q.question}</p>
            {q.type === "multiple" && q.optionsSpoken ? (
              <p className="mt-2 text-sm leading-6 text-muted">選項在音檔裡念出，請選出兩個符合圖片的選項。</p>
            ) : null}

            <div className="mt-4 grid gap-2">
              {optionLetters.map((letter, i) => {
                const option = q.options.length > 0 ? q.options[i] : null;
                const isImage = typeof option === "string" && /\.(jpg|jpeg|png|webp)$/i.test(option);
                const active = selected.includes(letter);
                return (
                  <button
                    key={letter}
                    type="button"
                    onClick={() => toggleSelect(letter)}
                    disabled={isLocked(current)}
                    aria-pressed={active}
                    className={`flex w-full items-center gap-3 rounded-2xl border-2 p-3 text-left focus:outline-none focus:ring-2 focus:ring-[#4338ca]/50 ${
                      active ? "border-[#4338ca] bg-[#eef2ff]" : "border-[#e2e8f0] bg-white"
                    }`}
                  >
                    <span className={`flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-sm font-black ${active ? "bg-[#4338ca] text-white" : "bg-[#f1f5f9] text-[#475569]"}`}>
                      {letter}
                    </span>
                    {isImage ? (
                      <span className="relative block w-full max-w-[240px] overflow-hidden rounded-xl border border-[#e2e8f0]">
                        <Image src={option as string} alt={`選項 ${letter}`} width={480} height={360} className="h-auto w-full" unoptimized />
                      </span>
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
              {selected.length > 0 && selected.length < pickCount ? (
                <span className="text-xs text-muted">再選 {pickCount - selected.length} 個</span>
              ) : null}
            </div>
            <p className="mt-3 text-xs leading-5 text-muted">按「確認」或「跳過」後，這題就鎖定，不能回頭改。</p>
          </Card>
          {submitError && <ErrorState message={submitError} onRetry={() => void submitAll(answers)} />}
          {submitting && <Card><Skeleton lines={3} /></Card>}
        </>
      )}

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
                {result.novaReward.earned > 0 ? `+${result.novaReward.earned} Nova` : "今日題庫 Nova 已達上限"}・餘額 {result.novaReward.balance} Nova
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
