import { and, asc, eq, isNull, sql } from "drizzle-orm";
import { index, integer, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { users } from "@/db/schema";
import { fail, joinCode, notFound } from "./core";
import { bumpAchievement, grantLearningReward, progressActivities, progressDailyTask } from "./economy";
import { listeningAttempts, listeningQuestions, listeningSets, type ListeningZone } from "./listening";

/**
 * Zone PK (IELTS / TOEIC): friend-invite PK ONLY.
 *
 * SCOPE (Wei, 2026-12-07 19:02, final): PK keeps ONLY invite-friends.
 * Stranger random matchmaking is CUT (2026-12-07 18:59 — true
 * realtime is not achievable on Vercel serverless, no async
 * substitute, no fake queue/waiting screen). Bot PK is CUT
 * (2026-12-07 19:02 — all three difficulties removed, no bot
 * accuracy model, no bot UI). What remains: a friend opens a room
 * link/code, joins the same match on the same listening set, both
 * complete it on their own time, scores are compared.
 *
 * Feasibility note (why random was cut, kept for the record):
 * Vercel serverless has no persistent WebSocket connections. The
 * existing online PK "realtime" is an in-process pub/sub
 * (src/server/pk-realtime.ts: a per-instance listeners Map) pushed
 * over SSE, plus 1.2–1.8s client polling in
 * src/app/(app)/pk/page.tsx, plus a presence heartbeat
 * (POST /pk/presence/heartbeat, 90s expiry). An SSE event published
 * on one serverless instance never reaches a client connected to a
 * different instance, so synchronized live timing / live score
 * updates cannot be guaranteed. The exam-PK SSE endpoint works
 * around this by re-reading room state from the DB every 1.5s —
 * i.e. it is DB polling dressed as SSE. That is not true realtime.
 *
 * Friend PK is an async challenge, labelled as such: each player
 * completes the same listening set on their own time (a real
 * listening_attempts row each), then scores are compared. The UI must
 * always carry ZONE_PK_ASYNC_LABEL and must never present this as
 * same-time play.
 *
 * This reuses the honest parts of the existing system — presence
 * (online count only), joinCode() room codes, and the finishPkMatch
 * reward pattern (progressDailyTask "quiz" + grantLearningReward +
 * bumpAchievement "pk_matches").
 *
 * Drizzle definitions live HERE (listening.ts precedent);
 * drizzle/0154_zone_pk.sql is the source of truth for live.
 */

export const ZONE_PK_ASYNC_LABEL = "非同步挑戰（先做完、再比成績）";
export const ZONE_PK_ASYNC_NOTE =
  "這不是即時對戰：雙方在各自的時間完成同一份聽力，成績來自真實作答紀錄，完成後才比成績。";

export const ZONE_PK_MODES = ["friend"] as const;
export type ZonePkMode = (typeof ZONE_PK_MODES)[number];
export type ZonePkStatus = "waiting" | "active" | "finished";

/* ------------------------------------------------------------------ DB */

const idCol = () => uuid("id").primaryKey().defaultRandom();
const createdCol = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const updatedCol = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

export const zonePkChallenges = pgTable(
  "zone_pk_challenges",
  {
    id: idCol(),
    zone: text("zone").notNull(), // 'ielts' | 'toeic'
    setId: uuid("set_id")
      .notNull()
      .references(() => listeningSets.id, { onDelete: "cascade" }),
    mode: text("mode").notNull(), // 'friend' only (random + bot cut 2026-12-07)
    roomCode: text("room_code"), // 6-char joinCode(), single-use per match
    hostUserId: uuid("host_user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    opponentUserId: uuid("opponent_user_id").references(() => users.userId, { onDelete: "set null" }),
    status: text("status").notNull().default("waiting"), // 'waiting' | 'active' | 'finished'
    winnerUserId: uuid("winner_user_id").references(() => users.userId, { onDelete: "set null" }),
    isDraw: integer("is_draw").notNull().default(0),
    rewardsGranted: integer("rewards_granted").notNull().default(0),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    createdAt: createdCol(),
    updatedAt: updatedCol(),
  },
  (t) => [
    uniqueIndex("zone_pk_challenges_room_code_uq").on(t.roomCode),
    index("zone_pk_challenges_waiting_idx").on(t.zone, t.setId, t.mode, t.status),
    index("zone_pk_challenges_host_idx").on(t.hostUserId, t.createdAt),
  ],
);

export const zonePkEntries = pgTable(
  "zone_pk_entries",
  {
    id: idCol(),
    challengeId: uuid("challenge_id")
      .notNull()
      .references(() => zonePkChallenges.id, { onDelete: "cascade" }),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    attemptId: uuid("attempt_id")
      .notNull()
      .references(() => listeningAttempts.id, { onDelete: "restrict" }),
    score: integer("score").notNull(),
    total: integer("total").notNull(),
    submittedAt: timestamp("submitted_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [
    uniqueIndex("zone_pk_entries_challenge_user_uq").on(t.challengeId, t.userId),
    index("zone_pk_entries_challenge_idx").on(t.challengeId),
  ],
);

export type ZonePkScore = { score: number; total: number };
export type ZonePkOutcome = "pending" | "host" | "opponent" | "draw";

/**
 * Pure winner logic. Same listening set ⇒ same total, but compare by
 * accuracy ratio so a (should-not-happen) total mismatch still ranks
 * fairly; an exactly equal ratio is a draw.
 */
export function determineWinner(
  host: ZonePkScore | null,
  opponent: ZonePkScore | null,
): ZonePkOutcome {
  if (!host || !opponent) return "pending";
  const hostRatio = host.total > 0 ? host.score / host.total : 0;
  const opponentRatio = opponent.total > 0 ? opponent.score / opponent.total : 0;
  if (hostRatio === opponentRatio) return "draw";
  return hostRatio > opponentRatio ? "host" : "opponent";
}

export type ZonePkChallengeView = {
  id: string;
  zone: string;
  setId: string;
  mode: string;
  roomCode: string | null;
  status: string;
  hostUserId: string;
  hostDisplayName: string;
  opponentUserId: string | null;
  opponentDisplayName: string | null;
  hostEntry: (ZonePkScore & { attemptId: string; submittedAt: Date }) | null;
  opponentEntry: (ZonePkScore & { attemptId: string; submittedAt: Date }) | null;
  winnerUserId: string | null;
  isDraw: boolean;
  outcome: ZonePkOutcome;
  asyncLabel: string;
  finishedAt: Date | null;
  createdAt: Date;
};

async function questionCountForSet(setId: string): Promise<number> {
  const rows = await db
    .select({ value: sql<number>`count(*)::int` })
    .from(listeningQuestions)
    .where(eq(listeningQuestions.setId, setId));
  return Number(rows[0]?.value ?? 0);
}

async function displayName(userId: string): Promise<string> {
  const row = (await db.select({ name: users.displayName }).from(users).where(eq(users.userId, userId)).limit(1))[0];
  return row?.name ?? "StudyNova 用戶";
}

async function loadChallengeView(challengeId: string): Promise<ZonePkChallengeView> {
  const challenge = (await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.id, challengeId)).limit(1))[0];
  if (!challenge) throw notFound("找不到這場 PK 挑戰");
  const entries = await db
    .select()
    .from(zonePkEntries)
    .where(eq(zonePkEntries.challengeId, challenge.id))
    .orderBy(asc(zonePkEntries.submittedAt));
  const hostEntry = entries.find((e) => e.userId === challenge.hostUserId) ?? null;
  const opponentEntry = challenge.opponentUserId
    ? (entries.find((e) => e.userId === challenge.opponentUserId) ?? null)
    : null;
  const outcome = determineWinner(
    hostEntry ? { score: hostEntry.score, total: hostEntry.total } : null,
    opponentEntry ? { score: opponentEntry.score, total: opponentEntry.total } : null,
  );
  return {
    id: challenge.id,
    zone: challenge.zone,
    setId: challenge.setId,
    mode: challenge.mode,
    roomCode: challenge.roomCode,
    status: challenge.status,
    hostUserId: challenge.hostUserId,
    hostDisplayName: await displayName(challenge.hostUserId),
    opponentUserId: challenge.opponentUserId,
    opponentDisplayName: challenge.opponentUserId ? await displayName(challenge.opponentUserId) : null,
    hostEntry: hostEntry
      ? { score: hostEntry.score, total: hostEntry.total, attemptId: hostEntry.attemptId, submittedAt: hostEntry.submittedAt }
      : null,
    opponentEntry: opponentEntry
      ? { score: opponentEntry.score, total: opponentEntry.total, attemptId: opponentEntry.attemptId, submittedAt: opponentEntry.submittedAt }
      : null,
    winnerUserId: challenge.winnerUserId,
    isDraw: challenge.isDraw === 1,
    outcome,
    asyncLabel: ZONE_PK_ASYNC_LABEL,
    finishedAt: challenge.finishedAt,
    createdAt: challenge.createdAt,
  };
}

function assertParticipant(challenge: typeof zonePkChallenges.$inferSelect, userId: string) {
  if (challenge.hostUserId !== userId && challenge.opponentUserId !== userId) {
    throw fail("SYS_CONFLICT", { message: "你不是這場 PK 挑戰的參賽者。" });
  }
}

/**
 * Create a friend challenge — or, with a friendCode, join an existing
 * waiting one. Returns the challenge and whether the caller joined
 * (true) or created it (false). Friend mode is the ONLY mode
 * (Wei 2026-12-07): random and bot were both cut.
 */
export async function createChallenge(
  zone: ListeningZone,
  setId: string,
  mode: ZonePkMode,
  userId: string,
  opts?: { friendCode?: string },
): Promise<{ challenge: ZonePkChallengeView; joined: boolean }> {
  if (mode !== "friend") {
    throw fail("REQ_VALIDATION", { message: "PK 目前只有邀朋友一種模式。" });
  }
  const set = (await db.select({ id: listeningSets.id }).from(listeningSets).where(eq(listeningSets.id, setId)).limit(1))[0];
  if (!set || (await questionCountForSet(setId)) === 0) {
    throw notFound("找不到這份聽力練習，或它目前沒有題目");
  }

  const friendCode = (opts?.friendCode ?? "").trim().toUpperCase();
  if (friendCode) {
    const room = (
      await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.roomCode, friendCode)).limit(1)
    )[0];
    if (!room) throw notFound("找不到這個房號");
    if (room.mode !== "friend") throw fail("SYS_CONFLICT", { message: "這個房號不是好友 PK 房。" });
    if (room.hostUserId === userId) return { challenge: await loadChallengeView(room.id), joined: false };
    if (room.status === "finished") throw fail("SYS_CONFLICT", { message: "這場好友 PK 已經結束。" });
    if (room.opponentUserId) throw fail("SYS_CONFLICT", { message: "這間好友房已經有人加入了（每場限 2 人）。" });
    const claimed = (
      await db
        .update(zonePkChallenges)
        .set({ opponentUserId: userId, status: "active", updatedAt: new Date() })
        .where(and(eq(zonePkChallenges.id, room.id), isNull(zonePkChallenges.opponentUserId)))
        .returning()
    )[0];
    if (!claimed) throw fail("SYS_CONFLICT", { message: "這間好友房已經有人加入了（每場限 2 人）。" });
    return { challenge: await loadChallengeView(claimed.id), joined: true };
  }
  // New friend room: short random code, single-use per match (one
  // challenge per code; the 2-player slot is the only use).
  let roomCode = joinCode();
  for (let attempt = 0; attempt < 5; attempt += 1) {
    const exists = (await db.select({ id: zonePkChallenges.id }).from(zonePkChallenges).where(eq(zonePkChallenges.roomCode, roomCode)).limit(1))[0];
    if (!exists) break;
    roomCode = joinCode();
  }
  const created = (
    await db
      .insert(zonePkChallenges)
      .values({ zone, setId, mode, roomCode, hostUserId: userId, status: "waiting" })
      .returning()
  )[0];
  return { challenge: await loadChallengeView(created.id), joined: false };
}

/** Join a waiting friend challenge by id (host cannot join own). */
export async function joinChallenge(challengeId: string, userId: string): Promise<ZonePkChallengeView> {
  const challenge = (await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.id, challengeId)).limit(1))[0];
  if (!challenge) throw notFound("找不到這場 PK 挑戰");
  if (challenge.hostUserId === userId) return loadChallengeView(challenge.id);
  if (challenge.status === "finished") throw fail("SYS_CONFLICT", { message: "這場 PK 挑戰已經結束。" });
  if (challenge.opponentUserId) throw fail("SYS_CONFLICT", { message: "這場 PK 挑戰已經滿員（每場限 2 人）。" });
  const claimed = (
    await db
      .update(zonePkChallenges)
      .set({ opponentUserId: userId, status: "active", updatedAt: new Date() })
      .where(and(eq(zonePkChallenges.id, challenge.id), isNull(zonePkChallenges.opponentUserId)))
      .returning()
  )[0];
  if (!claimed) throw fail("SYS_CONFLICT", { message: "這場 PK 挑戰已經滿員（每場限 2 人）。" });
  return loadChallengeView(claimed.id);
}

/**
 * Submit your result. The score is NEVER trusted from the client: it is
 * looked up server-side from listening_attempts via attemptId, and the
 * attempt must belong to you and to this challenge's listening set.
 */
export async function submitPkResult(
  challengeId: string,
  userId: string,
  attemptId: string,
): Promise<ZonePkChallengeView> {
  const challenge = (await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.id, challengeId)).limit(1))[0];
  if (!challenge) throw notFound("找不到這場 PK 挑戰");
  assertParticipant(challenge, userId);
  if (challenge.status === "finished") return loadChallengeView(challenge.id);
  const attempt = (await db.select().from(listeningAttempts).where(eq(listeningAttempts.id, attemptId)).limit(1))[0];
  if (!attempt) throw notFound("找不到這次聽力作答紀錄");
  if (attempt.userId !== userId) throw fail("SYS_CONFLICT", { message: "這次作答紀錄不是你的。" });
  if (attempt.setId !== challenge.setId) {
    throw fail("REQ_VALIDATION", { message: "這次作答不是這場 PK 指定的聽力練習。" });
  }
  await db
    .insert(zonePkEntries)
    .values({ challengeId: challenge.id, userId, attemptId: attempt.id, score: attempt.score, total: attempt.total })
    .onConflictDoNothing({ target: [zonePkEntries.challengeId, zonePkEntries.userId] });

  const view = await loadChallengeView(challenge.id);
  const bothIn = Boolean(view.hostEntry) && Boolean(view.opponentEntry);
  if (!bothIn) return view;

  // Finish: determine winner, then grant rewards exactly once.
  const outcome = view.outcome;
  const winnerUserId =
    outcome === "host" ? challenge.hostUserId : outcome === "opponent" ? challenge.opponentUserId : null;
  const finished = (
    await db
      .update(zonePkChallenges)
      .set({
        status: "finished",
        winnerUserId,
        isDraw: outcome === "draw" ? 1 : 0,
        finishedAt: new Date(),
        updatedAt: new Date(),
      })
      .where(and(eq(zonePkChallenges.id, challenge.id), eq(zonePkChallenges.status, "active")))
      .returning()
  )[0];
  // The challenge flips waiting → active when the friend joins, so a
  // finishable challenge is always "active" here.
  if (finished) {
    const claimed = (
      await db
        .update(zonePkChallenges)
        .set({ rewardsGranted: 1, updatedAt: new Date() })
        .where(and(eq(zonePkChallenges.id, challenge.id), eq(zonePkChallenges.rewardsGranted, 0)))
        .returning({ id: zonePkChallenges.id })
    )[0];
    if (claimed) {
      const players = [challenge.hostUserId, challenge.opponentUserId].filter((id): id is string => Boolean(id));
      for (const playerId of players) {
        await recordPkRewards(playerId, challenge.id, winnerUserId === playerId);
      }
    }
  }
  return loadChallengeView(challenge.id);
}

export async function getPkResult(challengeId: string, userId: string): Promise<ZonePkChallengeView> {
  const challenge = (await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.id, challengeId)).limit(1))[0];
  if (!challenge) throw notFound("找不到這場 PK 挑戰");
  assertParticipant(challenge, userId);
  return loadChallengeView(challenge.id);
}

/** Resolve a friend room code to its challenge id (public, pre-join). */
export async function getChallengeByRoomCode(roomCode: string): Promise<{ id: string; zone: string; setId: string; mode: string; status: string; hostDisplayName: string } | null> {
  const code = roomCode.trim().toUpperCase();
  if (!code) return null;
  const row = (await db.select().from(zonePkChallenges).where(eq(zonePkChallenges.roomCode, code)).limit(1))[0];
  if (!row) return null;
  return {
    id: row.id,
    zone: row.zone,
    setId: row.setId,
    mode: row.mode,
    status: row.status,
    hostDisplayName: await displayName(row.hostUserId),
  };
}

/**
 * PK result rewards — mirrors finishPkMatch in pk-routes.ts: the
 * existing "quiz" daily task (no PK-specific task exists), the
 * activity metric "quiz", and achievement metric "pk_matches".
 * Winner 20 Nova / 40 XP, other finisher 10 / 20 (Pro doubles both
 * inside grantLearningReward). Idempotent per challenge+player.
 */
export async function recordPkRewards(userId: string, challengeId: string, won: boolean) {
  await progressDailyTask(userId, "quiz", 1);
  await progressActivities(userId, "quiz", 1);
  await bumpAchievement(userId, "pk_matches", 1);
  await grantLearningReward({
    userId,
    nova: won ? 20 : 10,
    xp: won ? 40 : 20,
    reason: `完成 IELTS / TOEIC PK 挑戰（${won ? "獲勝" : "完賽"}）`,
    idempotencyKey: `zone-pk-reward:${challengeId}:${userId}`,
  });
  return { won, nova: won ? 20 : 10, xp: won ? 40 : 20 };
}
