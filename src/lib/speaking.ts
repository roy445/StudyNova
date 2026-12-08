/**
 * Speaking Practice (口說練習) — shared client-safe constants.
 *
 * Voice reality, stated plainly: there is no realtime voice socket on this
 * architecture (Vercel serverless + browser speech). A speaking session is a
 * TURN-BASED voice conversation in timed stages that follow the real exam
 * flow: the user speaks (browser SpeechRecognition), the partner
 * (Ivy / Victor) replies as text, and the browser reads that reply aloud
 * (speechSynthesis). One session is capped at 60 minutes of wall-clock
 * time. IELTS has 3 stages (12 + 18 + 30 min); TOEIC Speaking has 5
 * stages (8 + 12 + 12 + 14 + 14 min). Nothing here claims a continuous
 * live call, and nothing here claims "4 x 15 minutes" — that wording was
 * wrong and was removed in 2026-12-07 (see speakingSubtitleForZone).
 */

export const SPEAKING_TICKET_SETTINGS_KEY = "speaking_ticket_settings";

/** Hero image for the speaking zone. Wei generates and uploads this WebP
 *  himself to public/ — until then the UI falls back to a plain gradient
 *  panel and never pretends a picture exists. */
export const SPEAKING_HERO_IMAGE_URL = "/speaking-practice-hero.webp";

/** One ticket = one speaking session. */
export const SPEAKING_SESSION_MINUTES = 60;
/** Re-entering the SAME session within this window does not re-deduct. */
export const SPEAKING_REENTRY_GRACE_MINUTES = 10;

export type SpeakingZone = "ielts" | "toeic";

export const SPEAKING_ASSISTANT_NAMES: Record<SpeakingZone, string> = {
  ielts: "Ivy",
  toeic: "Victor",
};

export const SPEAKING_FEATURES: Record<SpeakingZone, string> = {
  ielts: "ielts_speaking",
  toeic: "toeic_speaking",
};

export type SpeakingStage = {
  id: string;
  label: string;
  /** Suggested minutes inside the 60-minute session; stages sum to 60. */
  minutes: number;
  hint: string;
  /** What this stage trains (shown in the stage breakdown UI). */
  trains: string;
};

/** IELTS Speaking follows the real exam flow: Part 1 interview, Part 2 cue
 *  card (1 min prep + 2 min monologue, repeated across topics), Part 3
 *  discussion. Times are practice targets inside one 60-minute session. */
export const IELTS_SPEAKING_STAGES: SpeakingStage[] = [
  { id: "part1", label: "Part 1 訪談對話", minutes: 12, hint: "簡短自然回答，每題 2-3 句，不要背模板。", trains: "日常話題自然表達、簡短回答" },
  { id: "part2", label: "Part 2 提示卡獨白", minutes: 18, hint: "1 分鐘準備，按「開頭—要點—結尾」講滿 2 分鐘。", trains: "限時獨白組織、提示卡展開" },
  { id: "part3", label: "Part 3 深入討論", minutes: 30, hint: "展開論述，給理由與例子，不要只答 yes / no。", trains: "抽象話題論述、舉例與比較" },
];

/** TOEIC Speaking follows the real exam task types. */
export const TOEIC_SPEAKING_STAGES: SpeakingStage[] = [
  { id: "read-aloud", label: "朗讀短文", minutes: 8, hint: "注意重音、語調與停頓，讀得清楚比讀得快重要。", trains: "發音、重音與語調" },
  { id: "picture", label: "圖片描述", minutes: 12, hint: "先說整體場景，再說人物動作與位置細節。", trains: "觀察描述、位置與動作表達" },
  { id: "qa", label: "問題回答", minutes: 12, hint: "聽清楚問句開頭（Wh- 或 Yes/No），直接回答問題。", trains: "聽懂問句、直接回答" },
  { id: "solution", label: "提出解決方案", minutes: 14, hint: "先指出問題，再提具體可行的解決步驟。", trains: "分析問題、提出可行方案" },
  { id: "opinion", label: "表達意見", minutes: 14, hint: "表明立場，給兩個理由加一個例子作支持。", trains: "表明立場、理由與舉例" },
];

export function speakingStagesForZone(zone: SpeakingZone): SpeakingStage[] {
  return zone === "ielts" ? IELTS_SPEAKING_STAGES : TOEIC_SPEAKING_STAGES;
}

/** Accurate per-zone subtitle for the speaking card (Traditional Chinese).
 *  IELTS: 3 stages, 12 + 18 + 30 = 60 min. TOEIC Speaking: 5 stages,
 *  8 + 12 + 12 + 14 + 14 = 60 min. The old "分 4 段各 15 分鐘" wording
 *  was wrong for both zones and must never come back. */
export function speakingSubtitleForZone(zone: SpeakingZone, assistantName: string): string {
  if (zone === "ielts") {
    return `與 ${assistantName} 對話・分段語音對話（非即時通話），每場 60 分鐘，共 3 段：Part 1 訪談對話 12 分鐘 → Part 2 提示卡獨白 18 分鐘（1 分鐘準備＋2 分鐘獨白循環）→ Part 3 深入討論 30 分鐘。`;
  }
  return `與 ${assistantName} 對話・分段語音對話（非即時通話），每場 60 分鐘，共 5 段：朗讀短文 8 分鐘 → 圖片描述 12 分鐘 → 問題回答 12 分鐘 → 提出解決方案 14 分鐘 → 表達意見 14 分鐘。`;
}

/** Stage id for an elapsed minute count (client-safe mirror of the
 *  server's stageForElapsedMinutes — same stage boundaries). */
export function speakingStageForElapsedMinutes(zone: SpeakingZone, elapsedMinutes: number): string {
  const stages = speakingStagesForZone(zone);
  let acc = 0;
  for (const stage of stages) {
    acc += stage.minutes;
    if (elapsedMinutes < acc) return stage.id;
  }
  return stages[stages.length - 1].id;
}

/** 1-based stage number (for "第 X / N 段" labels) of a stage id. */
export function speakingStageNumber(zone: SpeakingZone, stageId: string): number {
  const idx = speakingStagesForZone(zone).findIndex((s) => s.id === stageId);
  return idx < 0 ? 1 : idx + 1;
}

export type SpeakingTicketSettings = {
  /** Free users: tickets granted automatically each day (claimed once). */
  freeDailyGrant: number;
  /** Pro users: tickets granted automatically each day (claimed once). */
  proDailyGrant: number;
  /** Bonus tickets for a 7-day learning streak. */
  streak7Bonus: number;
  /** Bonus tickets per qualified invited friend. */
  inviteBonus: number;
  /** Bonus tickets for completing all daily tasks in one day. */
  dailyTasksBonus: number;
  /** Maximum tickets a user can hold; grants above this are not banked. */
  maxTicketsHeld: number;
  /** Session length in minutes (admin-adjustable; default 60). */
  sessionMinutes: number;
  /** Re-entry grace window in minutes (default 10). */
  graceMinutes: number;
};

/**
 * Confirmed defaults (Wei, 2026-12-07): a free user who opens the zone
 * daily earns 1 ticket a day (7/week) plus streak / invite / daily-task
 * bonuses; Pro earns 3 a day. Tickets are never sold in v1 — there is no
 * purchase path at all. All numbers are admin-adjustable via the
 * speaking_ticket_settings platformSettings key; these are only defaults.
 */
export const DEFAULT_SPEAKING_TICKET_SETTINGS: SpeakingTicketSettings = {
  freeDailyGrant: 1,
  proDailyGrant: 3,
  streak7Bonus: 2,
  inviteBonus: 2,
  dailyTasksBonus: 1,
  maxTicketsHeld: 10,
  sessionMinutes: 60,
  graceMinutes: 10,
};

export function sanitizeSpeakingTicketSettings(value: unknown): SpeakingTicketSettings {
  const raw = (value && typeof value === "object" && !Array.isArray(value) ? value : {}) as Partial<SpeakingTicketSettings>;
  const num = (v: unknown, fallback: number) =>
    typeof v === "number" && Number.isFinite(v) && v >= 0 ? Math.floor(v) : fallback;
  return {
    freeDailyGrant: num(raw.freeDailyGrant, DEFAULT_SPEAKING_TICKET_SETTINGS.freeDailyGrant),
    proDailyGrant: num(raw.proDailyGrant, DEFAULT_SPEAKING_TICKET_SETTINGS.proDailyGrant),
    streak7Bonus: num(raw.streak7Bonus, DEFAULT_SPEAKING_TICKET_SETTINGS.streak7Bonus),
    inviteBonus: num(raw.inviteBonus, DEFAULT_SPEAKING_TICKET_SETTINGS.inviteBonus),
    dailyTasksBonus: num(raw.dailyTasksBonus, DEFAULT_SPEAKING_TICKET_SETTINGS.dailyTasksBonus),
    maxTicketsHeld: Math.max(1, num(raw.maxTicketsHeld, DEFAULT_SPEAKING_TICKET_SETTINGS.maxTicketsHeld)),
    sessionMinutes: Math.max(15, Math.min(120, num(raw.sessionMinutes, DEFAULT_SPEAKING_TICKET_SETTINGS.sessionMinutes))),
    graceMinutes: Math.max(0, Math.min(60, num(raw.graceMinutes, DEFAULT_SPEAKING_TICKET_SETTINGS.graceMinutes))),
  };
}
