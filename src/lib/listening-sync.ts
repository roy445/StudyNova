/**
 * Listening sync + modes (listening-sync) — client-safe shared logic.
 *
 * Two ideas live here, used by both the server (seed/route) and the
 * client (player / zone pages), so there is exactly ONE timeline:
 *
 * 1) SEGMENTS — one listening set's script is split into one segment per
 *    question. A segment is { qIndex, text, startSec, endSec, audioUrl,
 *    estimated }. `startSec`/`endSec` are seconds on the set's single
 *    timeline (segments play back-to-back, in order). `audioUrl`, when
 *    present, is a SHORT-LIVED PROXY URL (/api/audio/listening?...),
 *    never a public file URL and never shown to the user.
 *    - `estimated: true` means the boundaries/durations were ESTIMATED
 *      from the text (sentence split + ~150 words/min TTS rate). The UI
 *      must say "同步為預估" in that case.
 *    - `estimated: false` means the Kokoro pipeline measured real
 *      per-segment audio durations (see scripts/kokoro-render/README.md)
 *      and the DB stores those measured values.
 *    Until the pipeline has rendered a set, every set uses estimates —
 *    the same sync logic drives browser TTS and real audio, so when the
 *    MP3s arrive the player automatically lines up on the same timeline.
 *
 * 2) MODES — every listening set offers three modes (Wei 2026-12-07).
 *    The mode is remembered per zone (localStorage) and can be changed
 *    any time before starting a set:
 *    - training 訓練模式： pausable, replayable, transcript visible,
 *      per-question hints + immediate feedback, timer only suggests.
 *    - exam 模仿考試模式： strict — audio plays once, no seeking, each
 *      question has a time limit and auto-advances, score + transcript
 *      only after submitting. Only exam scores count as official record.
 *    - relaxed 無壓力模式： no timer, no score pressure, replay freely,
 *      transcript any time. Completion still counts toward daily tasks,
 *      but wrong answers never enter the wrong-book and no quota is used.
 */

export type ListeningMode = "training" | "exam" | "relaxed";

export type ListeningSegment = {
  qIndex: number;
  /** The slice of the script read for this question. */
  text: string;
  /** Seconds on the set timeline (cumulative, segments back-to-back). */
  startSec: number;
  endSec: number;
  /** Short-lived proxy audio URL, or null (browser TTS fallback). */
  audioUrl: string | null;
  /** True when start/end were estimated from text, not measured audio. */
  estimated: boolean;
};

export type ListeningModeMeta = {
  label: string;
  tagline: string;
  /** Can the audio be paused / replayed? */
  replayable: boolean;
  /** Can the user seek / jump to a segment? */
  seekable: boolean;
  /** Is the transcript visible before submitting? */
  transcriptBeforeSubmit: boolean;
  /** Per-question timer behaviour. */
  timer: "none" | "suggest" | "forced";
  /** Is the answer checked (with explanation) as soon as it is picked? */
  immediateFeedback: boolean;
  /** Does the score count as official record (history / teammate stats)? */
  countsToRecord: boolean;
  /** Do wrong answers go into the wrong-book? */
  countsToWrongBook: boolean;
  /** Does submitting consume one listening quota unit? */
  consumesQuota: boolean;
  /** Does finishing count toward daily tasks / daily goal? */
  countsToDailyTask: boolean;
};

export const LISTENING_MODE_META: Record<ListeningMode, ListeningModeMeta> = {
  training: {
    label: "訓練模式",
    tagline: "慢慢學：可暫停、可重播、可看逐字稿，答錯馬上看講解。",
    replayable: true,
    seekable: true,
    transcriptBeforeSubmit: true,
    timer: "suggest",
    immediateFeedback: true,
    countsToRecord: false,
    countsToWrongBook: true,
    consumesQuota: true,
    countsToDailyTask: true,
  },
  exam: {
    label: "模仿考試模式",
    tagline: "像考試一樣：音檔只播一次、不可拖曳，每題限時，時間到自動切題。",
    replayable: false,
    seekable: false,
    transcriptBeforeSubmit: false,
    timer: "forced",
    immediateFeedback: false,
    countsToRecord: true,
    countsToWrongBook: true,
    consumesQuota: true,
    countsToDailyTask: true,
  },
  relaxed: {
    label: "無壓力模式",
    tagline: "聽完就好：沒計時、沒分數壓力，隨意重播、隨時看逐字稿，不扣額度。",
    replayable: true,
    seekable: true,
    transcriptBeforeSubmit: true,
    timer: "none",
    immediateFeedback: false,
    countsToRecord: false,
    countsToWrongBook: false,
    consumesQuota: false,
    countsToDailyTask: true,
  },
};

export const LISTENING_MODES: ListeningMode[] = ["training", "exam", "relaxed"];

/** Words-per-minute assumed for TTS duration estimates (~150 wpm). */
export const LISTENING_TTS_WPM = 150;
/** Answer grace after a segment's audio ends (exam mode auto-advance). */
export const LISTENING_ANSWER_GRACE_SEC = 15;

/** Title / abbreviation dots that must NOT end a sentence ("Ms. Lin."
 *  must stay one sentence — an earlier version split it and produced a
 *  segment starting with the bare word "Lin."). Protected with a private-use
 *  placeholder before splitting, restored afterwards. The Kokoro renderer
 *  (scripts/kokoro-render/render_listening.py) mirrors these rules exactly
 *  so the server timeline and the rendered audio never diverge. */
const ABBREV_DOT = "\uE000";
const ABBREV_RE = /\b(Mr|Ms|Mrs|Dr|Prof|Sr|Jr|St|Mt|vs|etc|e\.g|i\.e|p\.m|a\.m)\./g;
const INITIAL_RE = /\b([A-Z])\.(?=\s+[A-Z]\.)/g;

/** Split a script into sentences (keeps the punctuation on the sentence). */
export function splitScriptSentences(script: string): string[] {
  const guarded = script.replace(ABBREV_RE, "$1" + ABBREV_DOT).replace(INITIAL_RE, "$1" + ABBREV_DOT);
  return guarded
    .split(/(?<=[.!?。！？；：])\s+|\n+/)
    .map((s) => s.replaceAll(ABBREV_DOT, ".").trim())
    .filter((s) => s.length > 0);
}

function wordsIn(text: string): number {
  return text.split(/\s+/).filter((w) => w.length > 0).length;
}

/** Estimated seconds to speak a text at LISTENING_TTS_WPM (min 4s). */
export function estimateSpeechSeconds(text: string): number {
  const words = wordsIn(text);
  return Math.max(4, Math.round((words / LISTENING_TTS_WPM) * 60));
}

/**
 * Split a set's script into one segment per question (in order), with
 * estimated start/end seconds on a single timeline. Sentences are dealt
 * round-robin as evenly as possible; a script with fewer sentences than
 * questions repeats the whole script slice per question (still honest:
 * estimated: true). Never returns an empty list when questionCount > 0.
 */
export function splitScriptIntoSegments(script: string, questionCount: number): ListeningSegment[] {
  if (questionCount <= 0) return [];
  const sentences = splitScriptSentences(script);
  const chunks: string[] = [];
  if (sentences.length === 0) {
    const slice = script.trim();
    for (let i = 0; i < questionCount; i++) chunks.push(slice);
  } else if (sentences.length <= questionCount) {
    for (let i = 0; i < questionCount; i++) chunks.push(sentences[i % sentences.length]);
  } else {
    const base = Math.floor(sentences.length / questionCount);
    let extra = sentences.length % questionCount;
    let idx = 0;
    for (let i = 0; i < questionCount; i++) {
      const take = base + (extra > 0 ? 1 : 0);
      extra = Math.max(0, extra - 1);
      chunks.push(sentences.slice(idx, idx + take).join(" "));
      idx += take;
    }
  }
  let cursor = 0;
  return chunks.map((text, i) => {
    const duration = estimateSpeechSeconds(text);
    const segment: ListeningSegment = {
      qIndex: i,
      text,
      startSec: cursor,
      endSec: cursor + duration,
      audioUrl: null,
      estimated: true,
    };
    cursor += duration;
    return segment;
  });
}

/** Total timeline seconds of a segment list. */
export function totalSegmentSeconds(segments: ListeningSegment[]): number {
  return segments.length === 0 ? 0 : segments[segments.length - 1].endSec;
}

/** Which segment (index) is playing at `timeSec` on the timeline. */
export function segmentIndexForTime(segments: ListeningSegment[], timeSec: number): number {
  if (segments.length === 0) return 0;
  for (let i = 0; i < segments.length; i++) {
    if (timeSec < segments[i].endSec) return i;
  }
  return segments.length - 1;
}

/**
 * Exam-mode per-question time limit (seconds): the segment's own audio
 * duration plus LISTENING_ANSWER_GRACE_SEC to answer, at least 20s.
 * Training uses the same number only as a "suggested" pace; relaxed
 * has no limit at all.
 */
export function questionTimeLimitSec(segment: ListeningSegment): number {
  return Math.max(20, Math.round(segment.endSec - segment.startSec) + LISTENING_ANSWER_GRACE_SEC);
}

/** LocalStorage key remembering the user's last listening mode per zone. */
export function listeningModeStorageKey(zone: "ielts" | "toeic"): string {
  return `listening-mode:${zone}`;
}

export function parseListeningMode(value: unknown): ListeningMode | null {
  return value === "training" || value === "exam" || value === "relaxed" ? value : null;
}

/* ------------------------------------------------------- question reading */

/**
 * One listening question as the client sees it (stem + options, no
 * answer/explanation — same shape as the server's PublicQuestion).
 * The player matches questions to segments by ARRAY POSITION (segments[i]
 * ↔ questions[i]), not by qIndex value: stored qIndex values are not
 * guaranteed to be 0-based.
 */
export type ListeningQuestion = {
  qIndex: number;
  question: string;
  options: string[];
};

const OPTION_LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

/**
 * Speech text for reading one question aloud: stem first, then each
 * option with its letter ("Option A: ..."). Options in the DB are bare
 * strings with no letter prefix, so the letters are added here.
 * `displayNumber` is the 1-based number shown/spoken for the question
 * (defaults to qIndex + 1, the 0-based segment convention).
 */
export function getQuestionSpeechText(question: ListeningQuestion, displayNumber = question.qIndex + 1): string {
  const stem = question.question.trim();
  const options = (question.options ?? []).map((o) => o.trim()).filter((o) => o.length > 0);
  const parts = [`Question ${displayNumber}. ${stem}`];
  options.forEach((option, i) => {
    parts.push(`Option ${OPTION_LETTERS[i] ?? String(i + 1)}: ${option}.`);
  });
  return parts.join(" ");
}

/**
 * A question as a speech segment on the listening timeline, alongside the
 * passage segments. Today the question is read with browser speech
 * (audioUrl null); a future Kokoro render can fill audioUrl with a proxy
 * URL and the player can play it instead of TTS without changing the
 * timeline shape.
 */
export type QuestionAudioSegment = {
  kind: "question";
  qIndex: number;
  /** Browser-TTS speech text (stem + options). */
  speechText: string;
  /** Estimated seconds to speak the question (same ~150 wpm estimate). */
  estimatedSec: number;
  /** Future Kokoro question audio (proxy URL), or null (browser TTS). */
  audioUrl: string | null;
};

/** Build the speech segment for one question (browser TTS for now). */
export function buildQuestionAudioSegment(question: ListeningQuestion, displayNumber = question.qIndex + 1): QuestionAudioSegment {
  const speechText = getQuestionSpeechText(question, displayNumber);
  return {
    kind: "question",
    qIndex: question.qIndex,
    speechText,
    estimatedSec: estimateSpeechSeconds(speechText),
    audioUrl: null,
  };
}
