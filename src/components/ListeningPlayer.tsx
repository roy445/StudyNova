"use client";

import { useEffect, useRef, useState } from "react";
import { COACH_VOICE_PROFILES, loadVoices, pickWarmVoice, speakWarmly, stopWarmSpeech, type WarmVoiceChoice } from "@/lib/warm-voice";
import { getQuestionSpeechText, segmentIndexForTime, totalSegmentSeconds, type ListeningMode, type ListeningQuestion, type ListeningSegment } from "@/lib/listening-sync";

export type { ListeningMode } from "@/lib/listening-sync";
export type ListeningPlaybackStatus = "idle" | "playing" | "finished";

/**
 * Exam-mode single-play rule (pure, unit-tested): in exam mode the play
 * button works exactly once — after playback starts it never plays again.
 * Training and relaxed modes may replay freely.
 */
export function canPlayListening(mode: ListeningMode, hasPlayed: boolean): boolean {
  return mode !== "exam" || !hasPlayed;
}

export type ListeningRate = 0.75 | 1 | 1.25;
export const LISTENING_RATES: ListeningRate[] = [0.75, 1, 1.25];

/** Selected-state style for the read-questions toggle and speed buttons. */
const TEAL_SEL = "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] text-[var(--mint-teal-dark)]";

type ListeningPlayerProps = {
  /** One segment per question, in order, on a single timeline. */
  segments: ListeningSegment[];
  /** Questions for this set, in the same order as `segments` (positional match, not qIndex value). When present, the player can read each question aloud. */
  questions?: ListeningQuestion[];
  mode: ListeningMode;
  lang?: "en-US" | "en-GB";
  /** Playback speed. Applied to <audio> playbackRate and to speechSynthesis utterance.rate. */
  rate?: ListeningRate;
  onRateChange?: (rate: ListeningRate) => void;
  onPlayed?: () => void;
  /** Fired when the whole timeline has played through. */
  onFinished?: () => void;
  /** Fired whenever the currently-playing segment changes. */
  onSegmentChange?: (qIndex: number) => void;
  /** Fired on every playback-status change (idle / playing / finished). */
  onStatusChange?: (status: ListeningPlaybackStatus) => void;
  disabled?: boolean;
};

const STATUS_LABEL: Record<ListeningPlaybackStatus, string> = {
  idle: "尚未播放",
  playing: "播放中",
  finished: "已播放完畢",
};

function formatTime(seconds: number): string {
  if (!Number.isFinite(seconds) || seconds < 0) return "0:00";
  const m = Math.floor(seconds / 60);
  const s = Math.floor(seconds % 60);
  return `${m}:${String(s).padStart(2, "0")}`;
}

export default function ListeningPlayer({
  segments,
  questions = [],
  mode,
  lang = "en-US",
  rate = 1,
  onRateChange,
  onPlayed,
  onFinished,
  onSegmentChange,
  onStatusChange,
  disabled = false,
}: ListeningPlayerProps) {
  const [status, setStatus] = useState<ListeningPlaybackStatus>("idle");
  const [hasPlayed, setHasPlayed] = useState(false);
  const [unsupported, setUnsupported] = useState(false);
  const [error, setError] = useState("");
  const [speed, setSpeed] = useState<ListeningRate>(rate);
  const [voiceChoice, setVoiceChoice] = useState<WarmVoiceChoice | null>(null);
  const [elapsed, setElapsed] = useState(0);
  const [paused, setPaused] = useState(false);
  const [currentIdx, setCurrentIdx] = useState(0);
  // Read each question aloud (browser speech) after its passage segment.
  // Default on: training / relaxed get it, and exam reads each question
  // once as part of the single playthrough.
  const [readQuestions, setReadQuestions] = useState(true);
  // Real audio failed to load/play: show an honest error + TTS fallback.
  const [audioFailed, setAudioFailed] = useState(false);
  // User picked the browser-TTS fallback after an audio failure: the whole
  // timeline stays on TTS (same "one source for the timeline" rule).
  const [ttsFallback, setTtsFallback] = useState(false);
  // Index of the question currently being read aloud, or null.
  const [readingQuestionIdx, setReadingQuestionIdx] = useState<number | null>(null);
  const audioRef = useRef<HTMLAudioElement | null>(null);
  const warmCancelRef = useRef<(() => void) | null>(null);
  const audioSegRef = useRef(0);
  const currentIdxRef = useRef(0);
  const statusRef = useRef<ListeningPlaybackStatus>("idle");
  const resumeIdxRef = useRef(0);
  const ttsSegStartRef = useRef(0);
  const ttsTimerRef = useRef<number | null>(null);
  const readQuestionsRef = useRef(true);
  // Questions already read aloud in this playthrough (exam: each once).
  const questionSpokenRef = useRef<Set<number>>(new Set());
  const coachId = lang === "en-GB" ? ("ivy" as const) : ("victor" as const);

  // Real audio only when EVERY segment carries a proxy URL; otherwise the
  // whole timeline falls back to warm-voice browser TTS. A mixed set never
  // half-plays: the player picks one source for the entire timeline.
  const useAudio = segments.length > 0 && segments.every((s) => s.audioUrl);
  const effectiveUseAudio = useAudio && !ttsFallback;
  const hasQuestions = questions.length > 0;
  const estimated = segments.some((s) => s.estimated);
  const total = totalSegmentSeconds(segments);
  const canPlay = !disabled && segments.length > 0 && canPlayListening(mode, hasPlayed);
  const seekable = mode !== "exam";

  function setCurrentSegment(idx: number) {
    const clamped = Math.max(0, Math.min(segments.length - 1, idx));
    if (clamped !== currentIdxRef.current) {
      currentIdxRef.current = clamped;
      setCurrentIdx(clamped);
      onSegmentChange?.(clamped);
    }
  }

  function setStatusBoth(next: ListeningPlaybackStatus) {
    statusRef.current = next;
    setStatus(next);
    onStatusChange?.(next);
  }

  // Keep a real <audio> element at the chosen speed, even mid-playback.
  useEffect(() => {
    if (audioRef.current) audioRef.current.playbackRate = speed;
  }, [speed]);

  // Load the device's voices once so TTS uses the warmest available
  // voice instead of the cold default (see src/lib/warm-voice.ts).
  useEffect(() => {
    let alive = true;
    void loadVoices().then((voices) => {
      if (!alive) return;
      setVoiceChoice(pickWarmVoice(voices, coachId, null, lang));
    });
    return () => {
      alive = false;
    };
    // lang/coach are fixed per zone page; intentionally run once.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // A new set or a mode switch resets the player (exam single-play
  // included: switching away from exam and back starts a fresh play).
  /* eslint-disable react-hooks/set-state-in-effect -- the reset runs on a new set / mode switch (an external change to the player's input), not during render. */
  useEffect(() => {
    warmCancelRef.current?.();
    stopWarmSpeech();
    if (audioRef.current) {
      audioRef.current.pause();
      audioRef.current.removeAttribute("src");
      audioRef.current.load();
    }
    if (ttsTimerRef.current) window.clearInterval(ttsTimerRef.current);
    audioSegRef.current = 0;
    currentIdxRef.current = 0;
    resumeIdxRef.current = 0;
    statusRef.current = "idle";
    setStatus("idle");
    setHasPlayed(false);
    setPaused(false);
    setElapsed(0);
    setCurrentIdx(0);
    setError("");
    setUnsupported(false);
    setAudioFailed(false);
    setTtsFallback(false);
    setReadingQuestionIdx(null);
    questionSpokenRef.current = new Set();
  }, [segments, mode]);
  /* eslint-enable react-hooks/set-state-in-effect */

  // Cancel any speech and stop real audio on unmount — never leave audio playing.
  useEffect(() => {
    const audio = audioRef.current;
    return () => {
      warmCancelRef.current?.();
      stopWarmSpeech();
      if (ttsTimerRef.current) window.clearInterval(ttsTimerRef.current);
      if (audio) audio.pause();
    };
  }, []);

  function finish() {
    if (ttsTimerRef.current) window.clearInterval(ttsTimerRef.current);
    setElapsed(total);
    setPaused(false);
    setStatusBoth("finished");
    onPlayed?.();
    onFinished?.();
  }

  // --- Question reading: each question read aloud (browser speech). ---

  function toggleReadQuestions() {
    const next = !readQuestions;
    setReadQuestions(next);
    readQuestionsRef.current = next;
  }

  /** Honest audio failure: back to idle (never a fake "playing" state), an error message, and the TTS fallback offer. */
  function handleAudioFailure(message: string) {
    setStatusBoth("idle");
    setError(message);
    setAudioFailed(true);
  }

  /** After real audio fails, continue the timeline with browser TTS from the current segment (exam: still a single playthrough, no replay). */
  function playTtsFallback() {
    setAudioFailed(false);
    setError("");
    setTtsFallback(true);
    speakSegment(currentIdxRef.current);
  }

  /** Read one question aloud with the warm browser voice, then call onDone. Never stalls the timeline: a TTS error shows an honest message and still advances. */
  function speakQuestion(idx: number, onDone: () => void) {
    const question = questions[idx];
    if (!question) {
      onDone();
      return;
    }
    if (typeof window === "undefined" || !("speechSynthesis" in window)) {
      setError("此裝置不支援語音朗讀，已跳過題目朗讀。");
      onDone();
      return;
    }
    const profile = COACH_VOICE_PROFILES[coachId];
    const choice = voiceChoice ?? pickWarmVoice(window.speechSynthesis.getVoices(), coachId, null, lang);
    setVoiceChoice(choice);
    if (!choice.voice) {
      setError("此裝置沒有可用的英文語音，已跳過題目朗讀。");
      onDone();
      return;
    }
    setReadingQuestionIdx(idx);
    warmCancelRef.current = speakWarmly({
      text: getQuestionSpeechText(question, idx + 1),
      coach: coachId,
      choice,
      rateScale: speed / profile.rate,
      onEnd: () => {
        setReadingQuestionIdx(null);
        onDone();
      },
      onError: () => {
        setReadingQuestionIdx(null);
        setError("題目朗讀失敗，已繼續播放。");
        onDone();
      },
    });
  }

  /** Read this segment's question once (if enabled and not read yet in this playthrough), then continue. */
  function maybeReadQuestion(idx: number, onDone: () => void) {
    if (!readQuestionsRef.current || !questions[idx] || questionSpokenRef.current.has(idx)) {
      onDone();
      return;
    }
    questionSpokenRef.current.add(idx);
    speakQuestion(idx, onDone);
  }

  function changeSpeed(next: ListeningRate) {
    setSpeed(next);
    onRateChange?.(next);
  }

  // --- Real audio path: one <audio> element, src swapped per segment. ---

  function playAudioSegment(idx: number) {
    const audio = audioRef.current;
    const segment = segments[idx];
    if (!audio || !segment?.audioUrl) return;
    audioSegRef.current = idx;
    setCurrentSegment(idx);
    setElapsed(segment.startSec);
    audio.src = segment.audioUrl;
    audio.playbackRate = speed;
    audio.currentTime = 0;
    setStatusBoth("playing");
    setPaused(false);
    void audio.play().catch(() => {
      handleAudioFailure("音檔暫時無法播放，請稍後再試。");
    });
  }

  function handleAudioEnded() {
    const idx = audioSegRef.current;
    // Read this segment's question aloud (browser speech) before moving on;
    // in exam mode this is part of the single playthrough, read once.
    maybeReadQuestion(idx, () => {
      const next = idx + 1;
      if (next < segments.length) {
        playAudioSegment(next);
      } else {
        finish();
      }
    });
  }

  function handleAudioTimeUpdate() {
    const audio = audioRef.current;
    if (!audio) return;
    const segment = segments[audioSegRef.current];
    if (!segment) return;
    const time = segment.startSec + audio.currentTime;
    setElapsed(time);
    setCurrentSegment(segmentIndexForTime(segments, time));
  }

  // --- Browser TTS path: speak each segment's text in order. ---

  function stopTtsTimer() {
    if (ttsTimerRef.current) {
      window.clearInterval(ttsTimerRef.current);
      ttsTimerRef.current = null;
    }
  }

  function speakSegment(idx: number) {
    if (typeof window === "undefined" || !("speechSynthesis" in window)) {
      setUnsupported(true);
      setStatusBoth("idle");
      return;
    }
    const segment = segments[idx];
    if (!segment) return;
    const text = segment.text.trim();
    if (!text) {
      // Empty segment: skip ahead instead of stalling the timeline.
      if (idx + 1 < segments.length) speakSegment(idx + 1);
      else finish();
      return;
    }
    const profile = COACH_VOICE_PROFILES[coachId];
    const choice = voiceChoice ?? pickWarmVoice(window.speechSynthesis.getVoices(), coachId, null, lang);
    setVoiceChoice(choice);
    if (!choice.voice) {
      setUnsupported(true);
      setStatusBoth("idle");
      return;
    }
    setCurrentSegment(idx);
    setStatusBoth("playing");
    setPaused(false);
    ttsSegStartRef.current = Date.now();
    // Estimated elapsed inside this segment, scaled by the actual speech
    // rate (coach base rate × user speed) so the progress bar tracks the
    // voice instead of running ahead of it.
    const duration = Math.max(1, segment.endSec - segment.startSec);
    stopTtsTimer();
    ttsTimerRef.current = window.setInterval(() => {
      const inside = Math.min(duration, ((Date.now() - ttsSegStartRef.current) / 1000) * speed * profile.rate);
      setElapsed(segment.startSec + inside);
    }, 200);
    warmCancelRef.current = speakWarmly({
      text,
      coach: coachId,
      choice,
      // User speed (0.75x/1x/1.25x) wins over the coach's warm base rate,
      // so utterance.rate ends up at `speed`.
      rateScale: speed / profile.rate,
      onEnd: () => {
        stopTtsTimer();
        setElapsed(segment.endSec);
        maybeReadQuestion(idx, () => {
          if (idx + 1 < segments.length) speakSegment(idx + 1);
          else finish();
        });
      },
      onError: () => {
        stopTtsTimer();
        setStatusBoth("idle");
        setError("語音播放失敗，請改用其他裝置或瀏覽器再試一次。");
      },
    });
  }

  function play() {
    if (!canPlay) return;
    setError("");
    setAudioFailed(false);
    setUnsupported(false);
    setHasPlayed(true);
    const startIdx = mode === "exam" ? 0 : resumeIdxRef.current;
    if (effectiveUseAudio) {
      playAudioSegment(startIdx);
      return;
    }
    speakSegment(startIdx);
  }

  function pauseAudio() {
    if (audioRef.current) {
      audioRef.current.pause();
      setPaused(true);
    }
  }

  function resumeAudio() {
    if (audioRef.current) {
      setPaused(false);
      void audioRef.current.play().catch(() => {
        handleAudioFailure("音檔暫時無法播放，請稍後再試。");
      });
    }
  }

  function stop() {
    if (audioRef.current) {
      audioRef.current.pause();
      audioRef.current.currentTime = 0;
    }
    warmCancelRef.current?.();
    stopWarmSpeech();
    stopTtsTimer();
    // Remember where we stopped so training/relaxed can resume there.
    resumeIdxRef.current = currentIdxRef.current;
    // Stopping does not reset hasPlayed: exam mode stays single-play.
    setStatusBoth("idle");
    setPaused(false);
    setReadingQuestionIdx(null);
  }

  function seekToSegment(idx: number) {
    if (!seekable || status === "finished") return;
    const clamped = Math.max(0, Math.min(segments.length - 1, idx));
    // A seek cancels any question being read aloud; jumping back to a
    // segment re-reads its question the next time that segment plays.
    warmCancelRef.current?.();
    stopWarmSpeech();
    setReadingQuestionIdx(null);
    questionSpokenRef.current.delete(clamped);
    if (effectiveUseAudio) {
      // Restart the timeline at this segment; if it was playing, keep playing.
      const wasPlaying = statusRef.current === "playing" && !paused;
      if (audioRef.current) audioRef.current.pause();
      setHasPlayed(true);
      if (wasPlaying) playAudioSegment(clamped);
      else {
        audioSegRef.current = clamped;
        setCurrentSegment(clamped);
        setElapsed(segments[clamped].startSec);
        resumeIdxRef.current = clamped;
        if (audioRef.current) {
          audioRef.current.src = segments[clamped].audioUrl ?? "";
          audioRef.current.currentTime = 0;
        }
      }
      return;
    }
    // TTS: cancel the current utterance and speak from this segment.
    warmCancelRef.current?.();
    stopWarmSpeech();
    stopTtsTimer();
    setHasPlayed(true);
    resumeIdxRef.current = clamped;
    if (statusRef.current === "playing") speakSegment(clamped);
    else {
      setCurrentSegment(clamped);
      setElapsed(segments[clamped].startSec);
    }
  }

  function seekByRatio(ratio: number) {
    if (total <= 0) return;
    const time = Math.max(0, Math.min(total, ratio * total));
    seekToSegment(segmentIndexForTime(segments, time));
  }

  const progressPct = total > 0 ? Math.min(100, (elapsed / total) * 100) : 0;

  return (
    <div className="space-y-3" onContextMenu={(e) => e.preventDefault()}>
      <audio
        ref={audioRef}
        preload="metadata"
        controlsList="nodownload"
        onEnded={handleAudioEnded}
        onTimeUpdate={handleAudioTimeUpdate}
        onPlaying={() => {
          // Real playback actually started: clear any earlier failure state.
          setError("");
          setAudioFailed(false);
        }}
        onError={() => {
          // Ignore the error fired when the element is unloaded on a set /
          // mode change (no src): only a real load failure counts.
          if (!audioRef.current?.currentSrc) return;
          handleAudioFailure("音檔暫時無法播放，請稍後再試。");
        }}
      />

      {mode === "exam" ? (
        <p className="rounded-xl border border-amber-300/40 bg-amber-300/10 px-3 py-2 text-sm font-bold text-[#92400e]">
          模仿考試模式：音檔僅能播放一次{hasPlayed ? "（已播放過，無法重播）" : "，開始播放後無法重播"}；不可拖曳進度。
        </p>
      ) : mode === "relaxed" ? (
        <p className="text-sm text-muted">無壓力模式：沒有計時、沒有分數壓力，可以重複播放，隨時可以暫停。</p>
      ) : (
        <p className="text-sm text-muted">訓練模式：可以重複播放，隨時可以暫停；點一段就能重聽那一段。</p>
      )}

      {hasQuestions ? (
        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            aria-pressed={readQuestions}
            disabled={mode === "exam" && hasPlayed}
            onClick={toggleReadQuestions}
            className={`min-h-11 rounded-xl border px-4 text-sm font-bold ${readQuestions ? TEAL_SEL : "border-[var(--mint-line)] bg-white"}`}
          >
            {readQuestions ? "✓ 朗讀題目：開" : "朗讀題目：關"}
          </button>
          <span className="text-xs text-muted">題目以瀏覽器語音朗讀（非預錄音檔）；模仿考試模式中，題目只會在唯一一次播放中朗讀一次。</span>
        </div>
      ) : null}
      {readingQuestionIdx !== null ? (
        <p aria-live="polite" className="text-sm font-semibold text-[var(--mint-teal-dark)]">
          正在朗讀第 {readingQuestionIdx + 1} 題題目（瀏覽器語音）…
        </p>
      ) : null}

      <div className="flex flex-wrap items-center gap-2">
        <button
          type="button"
          onClick={play}
          disabled={!canPlay}
          aria-label={status === "playing" ? "播放中" : mode === "exam" && hasPlayed ? "模仿考試模式僅能播放一次" : "播放聽力"}
          className="min-h-14 w-full rounded-full bg-[var(--mint-teal-dark)] px-5 text-base font-bold text-white transition active:scale-[0.98] disabled:cursor-not-allowed disabled:opacity-50 sm:w-auto"
        >
          {status === "playing" ? "播放中…" : mode === "exam" && hasPlayed ? "模仿考試模式僅能播放一次" : "▶ 播放聽力"}
        </button>
        {status === "playing" && effectiveUseAudio ? (
          paused ? (
            <button type="button" onClick={resumeAudio} className="min-h-11 min-w-11 rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] px-4 text-sm font-bold">
              繼續播放
            </button>
          ) : (
            <button type="button" onClick={pauseAudio} className="min-h-11 min-w-11 rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] px-4 text-sm font-bold">
              暫停
            </button>
          )
        ) : null}
        {status === "playing" ? (
          <button type="button" onClick={stop} className="min-h-11 min-w-11 rounded-xl border border-[#e2e8f0] bg-[#f1f5f9] px-4 text-sm font-bold">
            ■ 停止{mode === "exam" && !effectiveUseAudio ? "（結束本次播放）" : ""}
          </button>
        ) : null}
        <span aria-live="polite" className="text-sm font-semibold">
          {STATUS_LABEL[status]}
        </span>
      </div>

      {total > 0 ? (
        <div>
          {seekable ? (
            <button
              type="button"
              aria-label={`播放進度 ${Math.round(progressPct)}%，點一下跳到該位置`}
              onClick={(e) => {
                const rect = e.currentTarget.getBoundingClientRect();
                const ratio = (e.clientX - rect.left) / rect.width;
                seekByRatio(ratio);
              }}
              className="block h-11 w-full cursor-pointer"
            >
              <span className="block h-3 overflow-hidden rounded-full bg-[var(--mint-line)]">
                <span className="block h-full rounded-full bg-[var(--mint-sky)]" style={{ width: `${progressPct}%` }} />
              </span>
            </button>
          ) : (
            <div className="flex h-11 w-full items-center" aria-label={`播放進度 ${Math.round(progressPct)}%`}>
              <span className="block h-3 w-full overflow-hidden rounded-full bg-[var(--mint-line)]">
                <span className="block h-full rounded-full bg-[var(--mint-sky)]" style={{ width: `${progressPct}%` }} />
              </span>
            </div>
          )}
          <p className="text-xs tabular-nums text-muted">
            {formatTime(elapsed)} / {formatTime(total)}
            {segments.length > 0 ? `・第 ${currentIdx + 1} 段，共 ${segments.length} 段${status === "playing" ? "・播放中" : ""}` : ""}
            {estimated ? "・同步為預估" : ""}
          </p>
        </div>
      ) : !effectiveUseAudio && status === "playing" ? (
        <p className="text-xs text-muted">瀏覽器朗讀中：無法拖曳進度（預錄音檔上傳後會有進度條）。</p>
      ) : null}

      {segments.length > 0 ? (
        <ol className="space-y-1.5" aria-label="分段播放">
          {segments.map((segment, i) => {
            const isCurrent = i === currentIdx;
            const isPast = i < currentIdx;
            const label = `第 ${i + 1} 段${isCurrent ? "・播放中" : isPast ? "・已播放" : ""}（約 ${Math.max(1, Math.round(segment.endSec - segment.startSec))} 秒）`;
            const classes = `flex w-full items-center justify-between gap-2 rounded-xl border px-3 py-2 text-left text-sm ${
              isCurrent ? "border-[var(--mint-teal)] bg-[var(--mint-teal-soft)] font-bold text-[var(--mint-teal-dark)]" : "border-[var(--mint-line)] bg-white text-[#334155]"
            }`;
            return (
              <li key={segment.qIndex}>
                {seekable ? (
                  <button type="button" onClick={() => seekToSegment(i)} aria-label={seekable ? `${label}，點一下重聽這一段` : label} className={`${classes} min-h-11`}>
                    <span className="min-w-0 truncate">{label}</span>
                    <span className="shrink-0 text-xs text-muted">{isCurrent ? "播放中" : "重聽"}</span>
                  </button>
                ) : (
                  <span className={`${classes} min-h-11`}>
                    <span className="min-w-0 truncate">{label}</span>
                    <span className="shrink-0 text-xs text-muted">{isCurrent ? "播放中" : isPast ? "已播放" : ""}</span>
                  </span>
                )}
              </li>
            );
          })}
        </ol>
      ) : null}

      <div className="flex flex-wrap items-center gap-2" aria-label="播放速度">
        <span className="text-sm">速度：</span>
        {LISTENING_RATES.map((value) => (
          <button
            key={value}
            type="button"
            aria-pressed={speed === value}
            aria-label={`播放速度 ${value} 倍`}
            onClick={() => changeSpeed(value)}
            className={`min-h-11 min-w-11 rounded-full border px-3 text-sm font-bold ${speed === value ? TEAL_SEL : "border-[var(--mint-line)] bg-white"}`}
          >
            {value}x
          </button>
        ))}
      </div>

      {!effectiveUseAudio && voiceChoice ? <p className="text-xs text-muted">{voiceChoice.note}</p> : null}
      {unsupported ? <p role="alert" className="rounded-xl bg-[var(--mint-red-soft)] p-3 text-sm text-[#b3261e]">此裝置不支援語音播放</p> : null}
      {error ? <p role="alert" className="rounded-xl bg-[var(--mint-red-soft)] p-3 text-sm text-[#b3261e]">{error}</p> : null}
      {audioFailed ? (
        <div className="space-y-2 rounded-xl border border-amber-300/40 bg-amber-300/10 p-3">
          <p className="text-sm text-[#92400e]">可以改用瀏覽器朗讀繼續練習（裝置語音合成，不是預錄音檔）。</p>
          <button
            type="button"
            onClick={playTtsFallback}
            className="min-h-11 rounded-full bg-[var(--mint-teal-dark)] px-4 text-sm font-bold text-white transition active:scale-[0.98]"
          >
            改用瀏覽器朗讀
          </button>
        </div>
      ) : null}
    </div>
  );
}
