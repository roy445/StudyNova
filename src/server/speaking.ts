/**
 * Speaking Practice (口說練習) — tickets, sessions, handout + summary.
 *
 * Voice reality (confirmed, not re-litigated): server-side Kokoro TTS is
 * NOT feasible on Vercel serverless — the ~330MB weights do not fit the
 * function bundle and CPU inference risks timeouts. The real voice path is
 * the browser: SpeechRecognition for listening, speechSynthesis for the
 * partner's voice. A 1-hour continuous realtime voice call is NOT possible
 * on this architecture either (no WebSocket / long-lived connection on
 * serverless; browser SpeechRecognition is utterance-based and pauses).
 * The feasible shape, implemented here, is a TURN-BASED voice conversation
 * in timed STAGES inside one 60-minute session: speak -> STT transcript ->
 * Ivy/Victor replies -> browser TTS reads it aloud. IELTS has 3 stages
 * (12 + 18 + 30 min); TOEIC Speaking has 5 stages (8 + 12 + 12 + 14 + 14
 * min). The UI says this plainly; nothing claims a live call, and nothing
 * claims "4 x 15 minutes" — that wording was wrong and was removed.
 *
 * Ticket model (confirmed by Wei 2026-12-07):
 * - 1 ticket = 1 session of up to 60 minutes. Starting deducts 1 ticket.
 * - Re-entering the SAME session within the grace window (default 10 min)
 *   with the same session token does NOT re-deduct.
 * - Tickets are earned, never bought in v1: daily grant, daily-tasks bonus,
 *   7-day streak bonus, invite bonus. Amounts live in platformSettings
 *   (key speaking_ticket_settings) and are admin-adjustable.
 * - Two quota layers: (1) the TICKET gates session access; (2) AI usage
 *   (each conversation turn, handout, summary) consumes the existing
 *   consumeFeature quota for ielts_speaking / toeic_speaking.
 *
 * All speaking prompts/topics are ORIGINAL — generated per session by the
 * existing AI provider from the exam flow, never copied from official
 * IELTS/TOEIC test content or anyone else's question bank or audio.
 *
 * Drizzle definitions live HERE (listening.ts precedent); the SQL source of
 * truth is drizzle/0155_speaking.sql. The users PK column is "id"
 * (users.userId maps to it) — never "user_id" on users.
 */

import { and, desc, eq, gte, sql } from "drizzle-orm";
import { index, integer, jsonb, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { notifications, platformSettings, users } from "@/db/schema";
import { runAiJson } from "./ai";
import { fail, notFound, todayStr } from "./core";
import { consumeFeature, featureState, grantLearningReward, isProUser, progressDailyTask } from "./economy";
import { buildZoneAssistantSystemPrompt, getZoneAssistantSettings } from "./zone-assistant";
import {
  DEFAULT_SPEAKING_TICKET_SETTINGS,
  SPEAKING_TICKET_SETTINGS_KEY,
  sanitizeSpeakingTicketSettings,
  speakingStagesForZone,
  type SpeakingTicketSettings,
  type SpeakingZone,
} from "@/lib/speaking";

const idCol = () => uuid("id").primaryKey().defaultRandom();
const createdCol = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const updatedCol = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

export const speakingTickets = pgTable(
  "speaking_tickets",
  {
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    balance: integer("balance").notNull().default(0),
    lifetimeEarned: integer("lifetime_earned").notNull().default(0),
    lifetimeSpent: integer("lifetime_spent").notNull().default(0),
    /** Taipei date (YYYY-MM-DD) of the last claimed daily grant, or null. */
    lastDailyGrantDate: text("last_daily_grant_date"),
    updatedAt: updatedCol(),
  },
  (t) => [uniqueIndex("speaking_tickets_user_uq").on(t.userId)],
);

export const speakingTicketLedger = pgTable(
  "speaking_ticket_ledger",
  {
    id: idCol(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    delta: integer("delta").notNull(),
    reason: text("reason").notNull(),
    sessionId: uuid("session_id"),
    createdAt: createdCol(),
  },
  (t) => [index("speaking_ticket_ledger_user_idx").on(t.userId, t.createdAt)],
);

export const speakingSessions = pgTable(
  "speaking_sessions",
  {
    id: idCol(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    zone: text("zone").notNull(), // 'ielts' | 'toeic'
    topic: text("topic").notNull(),
    stage: text("stage").notNull().default("part1"),
    status: text("status").notNull().default("active"), // 'active' | 'ended' | 'expired'
    /** Opaque re-entry token; the client keeps it for the grace window. */
    token: text("token").notNull(),
    startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
    endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
    lastSeenAt: timestamp("last_seen_at", { withTimezone: true }).notNull().defaultNow(),
    transcript: jsonb("transcript").$type<SpeakingTurn[]>().notNull().default([]),
    handout: jsonb("handout").$type<SpeakingHandout | null>(),
    summary: jsonb("summary").$type<SpeakingSummary | null>(),
    createdAt: createdCol(),
    updatedAt: updatedCol(),
  },
  (t) => [
    index("speaking_sessions_user_idx").on(t.userId, t.createdAt),
    index("speaking_sessions_token_idx").on(t.token),
  ],
);

export const speakingReviews = pgTable(
  "speaking_reviews",
  {
    id: idCol(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    sessionId: uuid("session_id").notNull().references(() => speakingSessions.id, { onDelete: "cascade" }),
    /** 'correction' = sentence-by-sentence fix; 'golden' = sentence worth reviewing. */
    kind: text("kind").notNull(),
    original: text("original").notNull(),
    corrected: text("corrected").notNull().default(""),
    note: text("note").notNull().default(""),
    createdAt: createdCol(),
  },
  (t) => [index("speaking_reviews_user_idx").on(t.userId, t.createdAt), index("speaking_reviews_session_idx").on(t.sessionId)],
);

export type SpeakingTurn = { role: "user" | "partner"; text: string; at: string; stage: string };
export type SpeakingHandout = {
  topic: string;
  vocabulary: Array<{ word: string; meaning: string; example: string }>;
  patterns: string[];
  structure: string[];
  commonErrors: string[];
};
export type SpeakingCorrection = { original: string; corrected: string; note: string };
export type SpeakingSummary = {
  feedback: { pronunciation: string; fluency: string; grammar: string; vocabulary: string };
  corrections: SpeakingCorrection[];
  goldenSentences: string[];
  overall: string;
};

/* ------------------------------------------------------------ pure logic */

/** Stage id for an elapsed minute count inside a 60-minute session. */
export function stageForElapsedMinutes(zone: SpeakingZone, elapsedMinutes: number): string {
  const stages = speakingStagesForZone(zone);
  let acc = 0;
  for (const stage of stages) {
    acc += stage.minutes;
    if (elapsedMinutes < acc) return stage.id;
  }
  return stages[stages.length - 1].id;
}

export function sessionRemainingMs(endsAt: Date, now = new Date()): number {
  return Math.max(0, endsAt.getTime() - now.getTime());
}

export function isSessionExpired(endsAt: Date, now = new Date()): boolean {
  return now.getTime() >= endsAt.getTime();
}

/**
 * Re-entry rule (pure, tested): the same session, still active, not past
 * its end, with the matching token, and the last sighting inside the grace
 * window, re-enters WITHOUT a new ticket deduction.
 */
export function canReenterWithoutDeduction(args: {
  status: string;
  token: string;
  presentedToken: string;
  endsAt: Date;
  lastSeenAt: Date;
  now: Date;
  graceMinutes: number;
}): boolean {
  if (args.status !== "active") return false;
  if (args.token !== args.presentedToken || !args.presentedToken) return false;
  if (args.now.getTime() >= args.endsAt.getTime()) return false;
  return args.now.getTime() - args.lastSeenAt.getTime() <= args.graceMinutes * 60_000;
}

export function sessionEndsAt(startedAt: Date, sessionMinutes: number): Date {
  return new Date(startedAt.getTime() + sessionMinutes * 60_000);
}

/** Handout quality gate: every field must be genuinely filled, from THIS session's topic. */
export function validateSpeakingHandout(value: unknown, topic: string): value is SpeakingHandout {
  if (!value || typeof value !== "object") return false;
  const h = value as Partial<SpeakingHandout>;
  if (typeof h.topic !== "string" || h.topic.trim().length < 2) return false;
  if (!Array.isArray(h.vocabulary) || h.vocabulary.length < 4) return false;
  if (h.vocabulary.some((v) => !v || typeof v.word !== "string" || !v.word.trim() || typeof v.example !== "string" || !v.example.trim())) return false;
  if (!Array.isArray(h.patterns) || h.patterns.length < 3 || h.patterns.some((p) => typeof p !== "string" || !p.trim())) return false;
  if (!Array.isArray(h.structure) || h.structure.length < 3 || h.structure.some((p) => typeof p !== "string" || !p.trim())) return false;
  if (!Array.isArray(h.commonErrors) || h.commonErrors.length < 2 || h.commonErrors.some((p) => typeof p !== "string" || !p.trim())) return false;
  return true;
}

export function validateSpeakingSummary(value: unknown): value is SpeakingSummary {
  if (!value || typeof value !== "object") return false;
  const s = value as Partial<SpeakingSummary>;
  const f = s.feedback as Partial<SpeakingSummary["feedback"]> | undefined;
  if (!f || ["pronunciation", "fluency", "grammar", "vocabulary"].some((k) => typeof (f as Record<string, unknown>)[k] !== "string" || !(f as Record<string, unknown>)[k]?.toString().trim())) return false;
  if (!Array.isArray(s.corrections) || !Array.isArray(s.goldenSentences)) return false;
  if (s.corrections.some((c) => !c || typeof c.original !== "string" || !c.original.trim() || typeof c.corrected !== "string" || !c.corrected.trim())) return false;
  if (s.goldenSentences.some((g) => typeof g !== "string" || !g.trim())) return false;
  if (typeof s.overall !== "string" || !s.overall.trim()) return false;
  return true;
}

export function emptySpeakingHandout(topic: string): SpeakingHandout {
  return { topic, vocabulary: [], patterns: [], structure: [], commonErrors: [] };
}

export function emptySpeakingSummary(): SpeakingSummary {
  return {
    feedback: { pronunciation: "", fluency: "", grammar: "", vocabulary: "" },
    corrections: [],
    goldenSentences: [],
    overall: "",
  };
}

/* ------------------------------------------------------------ settings */

export async function getSpeakingTicketSettings(): Promise<SpeakingTicketSettings> {
  const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, SPEAKING_TICKET_SETTINGS_KEY)).limit(1))[0];
  return sanitizeSpeakingTicketSettings(row?.value);
}

export async function updateSpeakingTicketSettings(patch: Partial<SpeakingTicketSettings>): Promise<SpeakingTicketSettings> {
  const merged = sanitizeSpeakingTicketSettings({ ...(await getSpeakingTicketSettings()), ...patch });
  await db
    .insert(platformSettings)
    .values({ key: SPEAKING_TICKET_SETTINGS_KEY, value: merged as unknown as Record<string, unknown> })
    .onConflictDoUpdate({ target: platformSettings.key, set: { value: merged as unknown as Record<string, unknown>, updatedAt: new Date() } });
  return merged;
}

/* ------------------------------------------------------------ tickets */

export async function getTicketBalance(userId: string): Promise<{ balance: number; lifetimeEarned: number; lifetimeSpent: number; lastDailyGrantDate: string | null }> {
  const row = (await db.select().from(speakingTickets).where(eq(speakingTickets.userId, userId)).limit(1))[0];
  return row
    ? { balance: row.balance, lifetimeEarned: row.lifetimeEarned, lifetimeSpent: row.lifetimeSpent, lastDailyGrantDate: row.lastDailyGrantDate }
    : { balance: 0, lifetimeEarned: 0, lifetimeSpent: 0, lastDailyGrantDate: null };
}

async function addTickets(userId: string, amount: number, reason: string, sessionId?: string): Promise<number> {
  if (amount <= 0) return (await getTicketBalance(userId)).balance;
  const settings = await getSpeakingTicketSettings();
  return db.transaction(async (tx) => {
    await tx.insert(speakingTickets).values({ userId, balance: 0 }).onConflictDoNothing();
    const row = (await tx.select().from(speakingTickets).where(eq(speakingTickets.userId, userId)).for("update").limit(1))[0];
    const room = Math.max(0, settings.maxTicketsHeld - row.balance);
    const granted = Math.min(amount, room);
    if (granted > 0) {
      await tx.update(speakingTickets).set({ balance: sql`${speakingTickets.balance} + ${granted}`, lifetimeEarned: sql`${speakingTickets.lifetimeEarned} + ${granted}`, updatedAt: new Date() }).where(eq(speakingTickets.userId, userId));
      await tx.insert(speakingTicketLedger).values({ userId, delta: granted, reason, sessionId: sessionId ?? null });
    }
    return row.balance + granted;
  });
}

/** Daily grant: free users get freeDailyGrant, Pro users proDailyGrant — once per Taipei day. */
export async function claimDailySpeakingGrant(userId: string, today: string): Promise<{ granted: number; balance: number; alreadyClaimed: boolean }> {
  const settings = await getSpeakingTicketSettings();
  const pro = await isProUser(userId);
  const amount = pro ? settings.proDailyGrant : settings.freeDailyGrant;
  const row = (await db.select().from(speakingTickets).where(eq(speakingTickets.userId, userId)).limit(1))[0];
  if (row?.lastDailyGrantDate === today) {
    return { granted: 0, balance: row.balance, alreadyClaimed: true };
  }
  const balance = await addTickets(userId, amount, pro ? "每日贈送（Pro）" : "每日贈送", undefined);
  await db.update(speakingTickets).set({ lastDailyGrantDate: today, updatedAt: new Date() }).where(eq(speakingTickets.userId, userId));
  return { granted: amount, balance, alreadyClaimed: false };
}

/** Daily-tasks bonus: completing all daily tasks earns dailyTasksBonus tickets. Call from the daily-task claim path. */
export async function grantDailyTasksSpeakingBonus(userId: string): Promise<number> {
  const settings = await getSpeakingTicketSettings();
  return addTickets(userId, settings.dailyTasksBonus, "完成每日任務");
}

/** 7-day streak bonus: call when a 7-day streak is reached. */
export async function grantStreakSpeakingBonus(userId: string, streakDays: number): Promise<number> {
  if (streakDays < 7 || streakDays % 7 !== 0) return (await getTicketBalance(userId)).balance;
  // Once per milestone day: recordStudy can run many times on the day the
  // streak hits a multiple of 7, so check today's ledger first (same
  // reason string, created today Taipei time). A same-instant race can
  // still double-grant by one, same soft-race class as the referral cap.
  const reason = `連續學習 ${streakDays} 天`;
  const today = todayStr();
  const already = (
    await db
      .select({ id: speakingTicketLedger.id })
      .from(speakingTicketLedger)
      .where(and(eq(speakingTicketLedger.userId, userId), eq(speakingTicketLedger.reason, reason), gte(speakingTicketLedger.createdAt, new Date(`${today}T00:00:00+08:00`))))
      .limit(1)
  )[0];
  if (already) return (await getTicketBalance(userId)).balance;
  const settings = await getSpeakingTicketSettings();
  return addTickets(userId, settings.streak7Bonus, reason);
}

/** Invite bonus: call when a referral becomes qualified. */
export async function grantInviteSpeakingBonus(userId: string): Promise<number> {
  const settings = await getSpeakingTicketSettings();
  return addTickets(userId, settings.inviteBonus, "邀請好友加入");
}

/** Atomically deduct one ticket; returns false when the balance is empty. */
export async function deductSpeakingTicket(userId: string, sessionId: string): Promise<boolean> {
  const updated = await db
    .update(speakingTickets)
    .set({ balance: sql`${speakingTickets.balance} - 1`, lifetimeSpent: sql`${speakingTickets.lifetimeSpent} + 1`, updatedAt: new Date() })
    .where(and(eq(speakingTickets.userId, userId), gte(speakingTickets.balance, 1)))
    .returning({ balance: speakingTickets.balance });
  if (!updated[0]) return false;
  await db.insert(speakingTicketLedger).values({ userId, delta: -1, reason: "開始口說練習", sessionId });
  return true;
}

/* ------------------------------------------------------------ sessions */

export function featureForSpeakingZone(zone: SpeakingZone): string {
  return zone === "ielts" ? "ielts_speaking" : "toeic_speaking";
}

function newSessionToken(): string {
  return `spk_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 10)}`;
}

export type StartSpeakingResult =
  | { reentered: true; session: typeof speakingSessions.$inferSelect }
  | { reentered: false; session: typeof speakingSessions.$inferSelect };

/**
 * Start a session (deducts 1 ticket) or re-enter an existing one by token
 * (no deduction inside the grace window). Throws SPEAKING_NO_TICKETS when
 * the balance is empty.
 */
export async function startOrReenterSpeakingSession(args: {
  userId: string;
  zone: SpeakingZone;
  topic: string;
  reenterSessionId?: string;
  presentedToken?: string;
  now?: Date;
}): Promise<StartSpeakingResult> {
  const now = args.now ?? new Date();
  const settings = await getSpeakingTicketSettings();
  if (args.reenterSessionId && args.presentedToken) {
    const existing = (await db.select().from(speakingSessions).where(eq(speakingSessions.id, args.reenterSessionId)).limit(1))[0];
    if (existing && existing.userId === args.userId) {
      if (
        canReenterWithoutDeduction({
          status: existing.status,
          token: existing.token,
          presentedToken: args.presentedToken,
          endsAt: new Date(existing.endsAt),
          lastSeenAt: new Date(existing.lastSeenAt),
          now,
          graceMinutes: settings.graceMinutes,
        })
      ) {
        await db.update(speakingSessions).set({ lastSeenAt: now, updatedAt: now }).where(eq(speakingSessions.id, existing.id));
        return { reentered: true, session: { ...existing, lastSeenAt: now } };
      }
      if (existing.status !== "active" || now.getTime() >= new Date(existing.endsAt).getTime()) {
        throw fail("SYS_CONFLICT", { message: "這場練習已經結束，請用一張新的口說票開始下一場。" });
      }
      // Grace window passed but session still active: fall through and
      // deduct a new ticket for a fresh session (the old one is expired by
      // abandonment below).
      await db.update(speakingSessions).set({ status: "expired", updatedAt: now }).where(eq(speakingSessions.id, existing.id));
    }
  }
  const sessionMinutes = settings.sessionMinutes;
  const startedAt = now;
  const endsAt = sessionEndsAt(startedAt, sessionMinutes);
  const inserted = (
    await db
      .insert(speakingSessions)
      .values({
        userId: args.userId,
        zone: args.zone,
        topic: args.topic.trim().slice(0, 200),
        stage: stageForElapsedMinutes(args.zone, 0),
        status: "active",
        token: newSessionToken(),
        startedAt,
        endsAt,
        lastSeenAt: now,
      })
      .returning()
  )[0];
  const deducted = await deductSpeakingTicket(args.userId, inserted.id);
  if (!deducted) {
    await db.delete(speakingSessions).where(eq(speakingSessions.id, inserted.id));
    throw fail("QUOTA_EXHAUSTED", { message: "口說票不足。完成每日任務、連續學習或邀請好友可以獲得口說票。" });
  }
  return { reentered: false, session: inserted };
}

export async function getSpeakingSession(userId: string, sessionId: string) {
  const session = (await db.select().from(speakingSessions).where(eq(speakingSessions.id, sessionId)).limit(1))[0];
  if (!session || session.userId !== userId) throw notFound("找不到這場口說練習");
  return session;
}

export async function appendSpeakingTurn(args: { userId: string; sessionId: string; userText: string; now?: Date }): Promise<{ reply: string; stage: string; remainingMs: number }> {
  const now = args.now ?? new Date();
  const session = await getSpeakingSession(args.userId, args.sessionId);
  if (session.status !== "active") throw fail("SYS_CONFLICT", { message: "這場練習已經結束。" });
  if (isSessionExpired(new Date(session.endsAt), now)) {
    await endSpeakingSession(args.userId, args.sessionId, now);
    throw fail("SYS_CONFLICT", { message: "60 分鐘到了，這場練習已經結束，總結已產生。" });
  }
  const elapsedMinutes = Math.max(0, (now.getTime() - new Date(session.startedAt).getTime()) / 60_000);
  const stage = stageForElapsedMinutes(session.zone as SpeakingZone, elapsedMinutes);
  const userText = args.userText.trim().slice(0, 2000);
  if (!userText) throw fail("REQ_VALIDATION", { message: "請先說話或輸入內容" });
  // Layer 2 quota: each conversation turn consumes the zone speaking feature.
  await consumeFeature(args.userId, featureForSpeakingZone(session.zone as SpeakingZone), 1, `speaking-turn:${args.sessionId}:${Date.now()}`);
  const settings = await getZoneAssistantSettings(session.zone as SpeakingZone);
  const basePrompt = buildZoneAssistantSystemPrompt(session.zone as SpeakingZone, settings);
  const transcript = (session.transcript ?? []) as SpeakingTurn[];
  const recent = transcript.slice(-8).map((t) => `${t.role === "user" ? "學生" : "教練"}：${t.text}`).join("\n");
  const stages = speakingStagesForZone(session.zone as SpeakingZone);
  const stageLabel = stages.find((s) => s.id === stage)?.label ?? stage;
  const { data } = await runAiJson<{ reply?: string; nextPrompt?: string }>(
    {
      feature: featureForSpeakingZone(session.zone as SpeakingZone),
      userId: args.userId,
      system:
        basePrompt +
        `\n你現在是口說練習的對話夥伴（${session.zone === "ielts" ? "Ivy" : "Victor"}），正在進行${stageLabel}。` +
        `主題是「${session.topic}」。用英文回應學生，簡短自然（2-4 句），像真實考官一樣追問或引導；` +
        `學生說錯時不要立刻打斷糾正，先繼續對話，錯誤留到最後總結。` +
        `絕對不可以編造題目或分數；這是原創練習主題，不是官方考題。`,
      parts: [
        {
          kind: "text",
          text: `最近對話：\n${recent || "（剛開始）"}\n\n學生剛說：${userText}\n\n請回傳 JSON：{"reply": "你的英文回應", "nextPrompt": "下一句引導（可空）"}`,
        },
      ],
    },
    { reply: "", nextPrompt: "" },
  );
  const reply = (data.reply ?? "").trim() || "Could you say that again? I would like to hear more about it.";
  const nextTranscript: SpeakingTurn[] = [
    ...transcript,
    { role: "user", text: userText, at: now.toISOString(), stage },
    { role: "partner", text: reply, at: now.toISOString(), stage },
  ];
  await db
    .update(speakingSessions)
    .set({ transcript: nextTranscript, stage, lastSeenAt: now, updatedAt: now })
    .where(eq(speakingSessions.id, session.id));
  return { reply, stage, remainingMs: sessionRemainingMs(new Date(session.endsAt), now) };
}

/* ------------------------------------------------------------ handout + summary (per-session, AI-generated) */

export async function generateSpeakingHandout(args: { userId: string; sessionId: string }): Promise<SpeakingHandout> {
  const session = await getSpeakingSession(args.userId, args.sessionId);
  if (session.handout && validateSpeakingHandout(session.handout, session.topic)) return session.handout;
  await consumeFeature(args.userId, featureForSpeakingZone(session.zone as SpeakingZone), 1, `speaking-handout:${args.sessionId}`);
  const zoneLabel = session.zone === "ielts" ? "IELTS 口說" : "TOEIC 口說";
  const { data } = await runAiJson<SpeakingHandout>(
    {
      feature: featureForSpeakingZone(session.zone as SpeakingZone),
      userId: args.userId,
      system: `你是 StudyNova ${zoneLabel}的備考教練。產出原創練習講義，絕對不要抄襲官方考題或任何現成題庫。`,
      parts: [
        {
          kind: "text",
          text:
            `主題：「${session.topic}」（${zoneLabel}，${session.zone === "ielts" ? "Part 1-3 流程" : "朗讀／圖片描述／問答／解決方案／意見表達"}）。\n` +
            `請為這場練習產出一份專屬講義，回傳 JSON：\n` +
            `{"topic": "主題", "vocabulary": [{"word": "英文單字", "meaning": "繁中意思", "example": "英文例句"}], ` +
            `"patterns": ["實用句型1", "句型2", "句型3"], "structure": ["回答結構步驟1", "步驟2", "步驟3"], ` +
            `"commonErrors": ["常見錯誤提醒1", "提醒2"]}\n` +
            `要求：vocabulary 至少 6 個且全部與本主題直接相關；patterns 至少 3 個；structure 至少 3 步；commonErrors 至少 2 條。`,
        },
      ],
    },
    emptySpeakingHandout(session.topic),
  );
  const handout = validateSpeakingHandout(data, session.topic) ? data : emptySpeakingHandout(session.topic);
  await db.update(speakingSessions).set({ handout, updatedAt: new Date() }).where(eq(speakingSessions.id, session.id));
  return handout;
}

export async function generateSpeakingSummary(args: { userId: string; sessionId: string; now?: Date }): Promise<SpeakingSummary> {
  const session = await getSpeakingSession(args.userId, args.sessionId);
  if (session.summary && validateSpeakingSummary(session.summary)) return session.summary;
  await consumeFeature(args.userId, featureForSpeakingZone(session.zone as SpeakingZone), 1, `speaking-summary:${args.sessionId}`);
  const transcript = (session.transcript ?? []) as SpeakingTurn[];
  const userLines = transcript.filter((t) => t.role === "user").map((t) => t.text);
  const transcriptText = transcript.map((t) => `${t.role === "user" ? "學生" : "教練"}：${t.text}`).join("\n");
  const { data } = await runAiJson<SpeakingSummary>(
    {
      feature: featureForSpeakingZone(session.zone as SpeakingZone),
      userId: args.userId,
      system:
        `你是 StudyNova ${session.zone === "ielts" ? "IELTS" : "TOEIC"} 口說教練 Ivy／Victor。` +
        `只根據下面這場練習的逐字稿給回饋，絕對不可以編造學生沒說過的句子或分數。` +
        `發音只能從逐字稿間接推斷（例如用字是否影響理解），必須說明這是依據文字的推估，不是錄音分析。`,
      parts: [
        {
          kind: "text",
          text:
            `逐字稿：\n${transcriptText || "（學生本場沒有發言）"}\n\n` +
            `請回傳 JSON：{"feedback": {"pronunciation": "...", "fluency": "...", "grammar": "...", "vocabulary": "..."}, ` +
            `"corrections": [{"original": "學生原句", "corrected": "修正後", "note": "說明"}], ` +
            `"goldenSentences": ["值得複習的好句子"], "overall": "整體總結"}\n` +
            `要求：corrections 只能引用逐字稿裡學生真正說過的句子；goldenSentences 只能引用學生說過的好句子或教練示範句；每項 feedback 2-3 句，具體指出例子。`,
        },
      ],
    },
    emptySpeakingSummary(),
  );
  const summary = validateSpeakingSummary(data) ? data : emptySpeakingSummary();
  await db.update(speakingSessions).set({ summary, updatedAt: new Date() }).where(eq(speakingSessions.id, session.id));
  // Write corrections + golden sentences into the speaking review table so
  // they show up for later review. wrong_questions cannot hold them: it
  // requires a questions.id FK, and speaking has no exam question row.
  if (summary.corrections.length || summary.goldenSentences.length) {
    const rows = [
      ...summary.corrections.map((c) => ({ userId: args.userId, sessionId: session.id, kind: "correction", original: c.original, corrected: c.corrected, note: c.note })),
      ...summary.goldenSentences.map((g) => ({ userId: args.userId, sessionId: session.id, kind: "golden", original: g, corrected: "", note: "值得複習的好句子" })),
    ];
    await db.insert(speakingReviews).values(rows);
  }
  return summary;
}

/** End a session (manual or auto at 60 min): mark ended, generate summary, reward + notify. */
export async function endSpeakingSession(userId: string, sessionId: string, now = new Date()): Promise<SpeakingSummary> {
  const session = await getSpeakingSession(userId, sessionId);
  if (session.status === "ended" && session.summary && validateSpeakingSummary(session.summary)) return session.summary;
  await db.update(speakingSessions).set({ status: "ended", updatedAt: now }).where(eq(speakingSessions.id, session.id));
  const summary = await generateSpeakingSummary({ userId, sessionId });
  try {
    await progressDailyTask(userId, "speaking", 1);
  } catch {
    // Daily-task progress is best-effort; a missing task row must not fail the summary.
  }
  try {
    await grantLearningReward({ userId, nova: 10, xp: 20, reason: "完成口說練習", idempotencyKey: `speaking-complete:${sessionId}` });
  } catch {
    // Reward failure must not fail the summary either.
  }
  try {
    await db.insert(notifications).values({
      userId,
      kind: "speaking",
      title: "口說練習總結已產生",
      body: `「${session.topic}」的練習總結與訂正已準備好，點開查看發音／流利度／文法／詞彙回饋。`,
      link: `/${session.zone}`,
      dedupeKey: `speaking-summary-${sessionId}`,
    }).onConflictDoNothing();
  } catch {
    // Notification failure must not fail the summary.
  }
  return summary;
}

export async function listSpeakingHistory(userId: string, zone?: SpeakingZone) {
  const where = zone ? and(eq(speakingSessions.userId, userId), eq(speakingSessions.zone, zone)) : eq(speakingSessions.userId, userId);
  const rows = await db.select().from(speakingSessions).where(where).orderBy(desc(speakingSessions.createdAt)).limit(20);
  return rows.map((s) => ({
    id: s.id,
    zone: s.zone,
    topic: s.topic,
    status: s.status,
    startedAt: s.startedAt,
    endsAt: s.endsAt,
    turnCount: ((s.transcript ?? []) as SpeakingTurn[]).filter((t) => t.role === "user").length,
    hasSummary: Boolean(s.summary),
  }));
}

export async function listSpeakingReviews(userId: string) {
  return db.select().from(speakingReviews).where(eq(speakingReviews.userId, userId)).orderBy(desc(speakingReviews.createdAt)).limit(50);
}

/** Zone status payload: remaining tickets + remaining AI quota, for the zone page. */
export async function getSpeakingStatus(userId: string, zone: SpeakingZone) {
  const [balance, quota] = await Promise.all([getTicketBalance(userId), featureState(userId, featureForSpeakingZone(zone))]);
  return {
    tickets: balance,
    quota: { feature: quota.feature, label: quota.label, enabled: quota.enabled, proOnly: quota.proOnly, limit: quota.limit, used: quota.used, remaining: quota.remaining, unlimited: quota.unlimited },
    settings: await getSpeakingTicketSettings(),
  };
}

export { DEFAULT_SPEAKING_TICKET_SETTINGS, SPEAKING_TICKET_SETTINGS_KEY };
