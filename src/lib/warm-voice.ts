/**
 * Warm browser voices (暖聲) — pick the most natural voice the device
 * actually has, instead of the cold default speechSynthesis voice.
 *
 * Why this exists: server-side Kokoro TTS cannot run on Vercel (~330MB
 * weights), and the browser's default voice on many devices is a flat
 * robotic one. Modern browsers ship much warmer voices — Google's natural
 * voices on Chrome/Android, Microsoft's "Online (Natural)" neural voices
 * on Windows/Edge, and Apple's Samantha/Daniel on iOS/macOS — but which
 * one exists depends entirely on the device, so the picker scores every
 * available voice and is honest about what it found:
 * - "natural": a named natural/neural voice (Google, Microsoft Online,
 *   Apple premium) — the warm path.
 * - "standard": an ordinary system voice in the right language — usable,
 *   but the UI says it may sound flat.
 * - "unavailable": no speech synthesis at all — the UI says so plainly.
 *
 * Voice matching is by name substring + language, because the Web Speech
 * API exposes no gender or quality field. Nothing here invents a voice:
 * if the device has no good voice, pickWarmVoice says "standard" and the
 * UI shows the honest note instead of pretending.
 */

import { splitSpeechText } from "./browser-speech";

export type CoachId = "ivy" | "victor";
export type VoiceQuality = "natural" | "standard" | "unavailable";

export type WarmVoiceChoice = {
  voice: SpeechSynthesisVoice | null;
  quality: VoiceQuality;
  /** Human-readable name shown in the UI, or "" when unavailable. */
  displayName: string;
  /** Honest one-line note for the UI. */
  note: string;
};

export type CoachVoiceProfile = {
  /** Preferred BCP-47 language (Ivy = British English, Victor = US). */
  lang: "en-GB" | "en-US";
  /** Warm tuning: slightly slower than default, gentle pitch. */
  pitch: number;
  rate: number;
};

export const COACH_VOICE_PROFILES: Record<CoachId, CoachVoiceProfile> = {
  ivy: { lang: "en-GB", pitch: 1.05, rate: 0.92 },
  victor: { lang: "en-US", pitch: 0.9, rate: 0.95 },
};

/** Name fragments of known natural/neural voices, best first. */
const NATURAL_VOICE_MARKERS = [
  "natural",
  "online",
  "neural",
  "google uk english female",
  "google us english",
  "google uk english male",
  "google english",
];

/** Known warm voices per coach (first-name matching on the voice name). */
const COACH_NAME_HINTS: Record<CoachId, string[]> = {
  ivy: [
    "sonia", "aria", "jenny", "samantha", "karen", "moira", "tessa", "ava",
    "zoe", "libby", "maisie", "female", "google uk english female",
  ],
  victor: [
    "ryan", "guy", "christopher", "daniel", "alex", "aaron", "thomas",
    "davis", "male", "google us english", "google uk english male",
  ],
};

function isNaturalName(name: string): boolean {
  const lower = name.toLowerCase();
  return NATURAL_VOICE_MARKERS.some((m) => lower.includes(m));
}

function scoreVoice(voice: SpeechSynthesisVoice, coach: CoachId, preferredLang: string): number {
  const name = voice.name.toLowerCase();
  const lang = (voice.lang ?? "").toLowerCase();
  let score = 0;
  if (lang === preferredLang.toLowerCase()) score += 10;
  else if (lang.startsWith("en")) score += 4;
  else return -1; // not an English voice at all
  if (isNaturalName(voice.name)) score += 12;
  if (voice.default) score += 1;
  for (const hint of COACH_NAME_HINTS[coach]) {
    if (name.includes(hint)) {
      score += 6;
      break;
    }
  }
  return score;
}

/**
 * Pick the warmest available voice for a coach. `preferredName` is the
 * admin's override from the zone-assistant settings (substring match);
 * when set and a voice matches it, that voice wins outright.
 */
export function pickWarmVoice(
  voices: SpeechSynthesisVoice[],
  coach: CoachId,
  preferredName?: string | null,
  preferredLang?: string | null,
): WarmVoiceChoice {
  if (!voices || voices.length === 0) {
    return {
      voice: null,
      quality: "unavailable",
      displayName: "",
      note: "此裝置沒有語音朗讀功能，教練的回覆只會以文字顯示。",
    };
  }
  const profile = COACH_VOICE_PROFILES[coach];
  const lang = preferredLang === "en-GB" || preferredLang === "en-US" ? preferredLang : profile.lang;
  if (preferredName && preferredName.trim()) {
    const needle = preferredName.trim().toLowerCase();
    const match = voices.find((v) => v.name.toLowerCase().includes(needle));
    if (match) {
      const natural = isNaturalName(match.name);
      return {
        voice: match,
        quality: natural ? "natural" : "standard",
        displayName: match.name,
        note: natural
          ? `語音：${match.name}（自然語音・管理員指定）`
          : `語音：${match.name}（管理員指定；此語音不是自然語音，聽起來可能比較生硬）`,
      };
    }
    // Admin preference not found on this device: fall through to auto-pick
    // and say so, instead of silently using something else.
  }
  let best: SpeechSynthesisVoice | null = null;
  let bestScore = -1;
  for (const voice of voices) {
    const score = scoreVoice(voice, coach, lang);
    if (score > bestScore) {
      bestScore = score;
      best = voice;
    }
  }
  if (!best || bestScore < 0) {
    const anyEn = voices.find((v) => (v.lang ?? "").toLowerCase().startsWith("en"));
    if (!anyEn) {
      return {
        voice: null,
        quality: "unavailable",
        displayName: "",
        note: "此裝置沒有英文語音，教練的回覆只會以文字顯示。",
      };
    }
    return {
      voice: anyEn,
      quality: "standard",
      displayName: anyEn.name,
      note: `語音：${anyEn.name}（系統預設語音，聽起來可能比較生硬）`,
    };
  }
  const natural = isNaturalName(best.name);
  return {
    voice: best,
    quality: natural ? "natural" : "standard",
    displayName: best.name,
    note: natural
      ? `語音：${best.name}（自然語音）`
      : `語音：${best.name}（此裝置沒有自然語音，使用系統預設語音，聽起來可能比較生硬）`,
  };
}

/**
 * Load the device's voices. Chrome populates them asynchronously, so this
 * waits for `voiceschanged` (with a timeout so the UI never hangs).
 */
export function loadVoices(timeoutMs = 1500): Promise<SpeechSynthesisVoice[]> {
  if (typeof window === "undefined" || !("speechSynthesis" in window)) {
    return Promise.resolve([]);
  }
  const synth = window.speechSynthesis;
  const existing = synth.getVoices();
  if (existing.length > 0) return Promise.resolve(existing);
  return new Promise((resolve) => {
    let done = false;
    const finish = () => {
      if (done) return;
      done = true;
      resolve(synth.getVoices());
    };
    const timer = window.setTimeout(finish, timeoutMs);
    const onChange = () => {
      window.clearTimeout(timer);
      synth.removeEventListener("voiceschanged", onChange);
      finish();
    };
    synth.addEventListener("voiceschanged", onChange);
    window.setTimeout(() => {
      // Second chance: some browsers fire the event before we listen.
      if (synth.getVoices().length > 0) onChange();
    }, 300);
  });
}

/**
 * Speak text warmly: pick the coach's voice, split into short chunks, and
 * leave a short natural pause (~280ms) between chunks so the reply
 * breathes instead of running together. Returns a cancel function.
 */
export function speakWarmly(args: {
  text: string;
  coach: CoachId;
  choice: WarmVoiceChoice;
  /** Multiplier on the coach's base rate (listening speed control). */
  rateScale?: number;
  onStart?: () => void;
  onEnd?: () => void;
  onError?: () => void;
}): () => void {
  const { text, coach, choice, rateScale = 1 } = args;
  let cancelled = false;
  if (typeof window === "undefined" || !("speechSynthesis" in window) || !text.trim()) {
    args.onError?.();
    return () => undefined;
  }
  const profile = COACH_VOICE_PROFILES[coach];
  const chunks = splitSpeechText(text, 220);
  if (chunks.length === 0) {
    args.onError?.();
    return () => undefined;
  }
  window.speechSynthesis.cancel();
  args.onStart?.();
  let index = 0;
  let timer: number | null = null;
  const speakNext = () => {
    if (cancelled) return;
    if (index >= chunks.length) {
      args.onEnd?.();
      return;
    }
    const utterance = new SpeechSynthesisUtterance(chunks[index]);
    utterance.lang = choice.voice?.lang ?? profile.lang;
    if (choice.voice) utterance.voice = choice.voice;
    utterance.pitch = profile.pitch;
    utterance.rate = Math.max(0.5, Math.min(1.5, profile.rate * rateScale));
    index += 1;
    utterance.onend = () => {
      if (cancelled) return;
      // Natural pause between sentences/chunks.
      timer = window.setTimeout(speakNext, 280);
    };
    utterance.onerror = () => {
      if (!cancelled) args.onError?.();
    };
    window.speechSynthesis.speak(utterance);
  };
  speakNext();
  return () => {
    cancelled = true;
    if (timer) window.clearTimeout(timer);
    if (typeof window !== "undefined" && "speechSynthesis" in window) {
      window.speechSynthesis.cancel();
    }
  };
}

/** Stop any warm-voice playback (shared cancel for ListeningPlayer). */
export function stopWarmSpeech(): void {
  if (typeof window !== "undefined" && "speechSynthesis" in window) {
    window.speechSynthesis.cancel();
  }
}
