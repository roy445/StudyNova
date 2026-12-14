import { z } from "zod";
import { and, asc, desc, eq, gte, ilike, inArray, isNull, lte, ne, or, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  dailyWords,
  friends,
  pkActivities,
  pkActivityParticipants,
  pkBotProfiles,
  pkBotJobs,
  pkBotSessions,
  pkAuditLogs,
  pkMatchEvents,
  pkMatchQuestions,
  pkMatchScores,
  pkMatchPlayers,
  pkMatches,
  pkMatchmakingQueue,
  pkPlayerRatings,
  pkPlayerAnswers,
  pkPresence,
  pkRewards,
  pkRooms,
  pkTeams,
  questions,
  questionBanks,
  questionBankMemberships,
  studyMaterials,
  userVocabularies,
  users,
  vocabularyFolderItems,
  vocabularyFolders,
  wrongQuestions,
} from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, conflict, fail, forbidden, joinCode, notFound, randomToken, sha256, todayStr } from "../core";
import { ensureReviewItem } from "../review-service";
import { bumpAchievement, grantLearningReward, progressActivities, progressDailyTask } from "../economy";
import { notify } from "../notify";
import { recordStudy } from "./learning-routes";
import { getPkConfig, type PkConfig } from "../pk-config";
import { calculatePkScore, calculateRanks, matchPlayerCount, normalizePkText, pkOptionOrder, pkQuestionFingerprint, type PkQuestionBlueprint } from "../pk-utils";
import { publishPkEvent, sseResponse } from "../pk-realtime";
import { scheduleBotJobsForMatch } from "../pk-bot-engine";
import { queue } from "../queue";
import { fetchAvatarDisplays } from "../avatar-display";
import { recordQuestionAnswer, recordQuestionAppearance } from "../question-stats";

const matchMode = z.enum(["1v1", "2v2", "3v3", "多人"]);
const teamMode = z.enum(["solo", "team"]);
const visibility = z.enum(["public", "private"]);
const playerState = z.enum(["online", "recently_active"]);

const pkGrade = z.enum(["JUNIOR_HIGH", "SENIOR_HIGH"]);

type MatchInput = {
  mode: z.infer<typeof matchMode>;
  teamMode: z.infer<typeof teamMode>;
  gradeLevel: z.infer<typeof pkGrade>;
  subject: string;
  unit: string;
  difficulty: string;
  questionCount: number;
  questionTimeSec: number;
  allowLateJoin: boolean;
  allowSpectators: boolean;
  showRanking: boolean;
  rewardNova: number;
  rewardXp: number;
  sourceType?: "bank" | "vocabulary" | "material";
  sourceId?: string | null;
  questionBankId?: string | null;
};

type PkQuestionRow = typeof pkMatchQuestions.$inferSelect;

type MatchPlayerView = {
  userId: string;
  displayName: string;
  novaId: string;
  teamId: string | null;
  role: string;
  connectionState: string;
  score: number;
  combo: number;
  maxCombo: number;
  correctCount: number;
  answeredCount: number;
  totalResponseMs: number;
  fastestResponseMs: number | null;
  rank: number | null;
};

function publicQuestion(question: PkQuestionRow, playerId: string, matchId: string) {
  return {
    id: question.id,
    orderIndex: question.orderIndex,
    type: question.type,
    stem: question.stem,
    options: pkOptionOrder(question.canonicalOptions, `${matchId}:${playerId}:${question.id}`),
    sourceLabel: question.sourceLabel,
    unit: question.unit,
  };
}

function settingsError(config: PkConfig, area: keyof PkConfig) {
  if (!config.enabled) throw badRequest("線上 PK 目前由管理員暫停");
  if (area === "quickMatchEnabled" && !config.quickMatchEnabled) throw badRequest("快速配對目前未開放");
  if (area === "friendMatchEnabled" && !config.friendMatchEnabled) throw badRequest("好友 PK 目前未開放");
  if (area === "customRoomEnabled" && !config.customRoomEnabled) throw badRequest("自訂房間目前未開放");
}

function normalizedOptions(options: string[]) {
  return [...new Set(options.map((option) => option.trim()).filter(Boolean))];
}

async function recentQuestionFingerprints(tx: any, subject: string) {
  const since = new Date(Date.now() - 7 * 86_400_000);
  const rows: Array<{ fingerprint: string }> = await tx.select({ fingerprint: pkMatchQuestions.fingerprint }).from(pkMatchQuestions).innerJoin(pkMatches, eq(pkMatches.id, pkMatchQuestions.matchId)).where(and(eq(pkMatches.subject, subject), gte(pkMatchQuestions.createdAt, since))).limit(10_000);
  return new Set(rows.map((row: { fingerprint: string }) => row.fingerprint));
}

async function generateMatchQuestions(tx: any, matchId: string, input: MatchInput, ownerId: string) {
  const fingerprints = await recentQuestionFingerprints(tx, input.subject);
  const sourceType = input.sourceType ?? "bank";
  const sourceId = input.sourceId ?? null;
  const questionBankId = input.questionBankId ?? null;
  const blueprints: Array<PkQuestionBlueprint & { sourceQuestionId?: string }> = [];
  const level = input.gradeLevel === "SENIOR_HIGH" ? "senior" : "junior";

  if (sourceType === "vocabulary") {
    const vocabRows = sourceId
      ? await tx.select({ id: userVocabularies.id, word: userVocabularies.word, meaning: userVocabularies.meaning, example: userVocabularies.example }).from(userVocabularies).innerJoin(vocabularyFolderItems, eq(vocabularyFolderItems.vocabularyId, userVocabularies.id)).where(and(eq(userVocabularies.userId, ownerId), eq(vocabularyFolderItems.folderId, sourceId))).orderBy(sql`random()`).limit(200)
      : await tx.select({ id: userVocabularies.id, word: userVocabularies.word, meaning: userVocabularies.meaning, example: userVocabularies.example }).from(userVocabularies).where(eq(userVocabularies.userId, ownerId)).orderBy(sql`random()`).limit(200);
    for (let i = 0; i < vocabRows.length && blueprints.length < input.questionCount; i += 1) {
      const current = vocabRows[i];
      const distractors = vocabRows.filter((item: any) => item.id !== current.id).map((item: any) => String(item.meaning || "")).filter(Boolean).slice(0, 3);
      const options = [...new Set([String(current.meaning || ""), ...distractors])];
      if (!current.word || !current.meaning || options.length < 2) continue;
      const question = { type: "single", stem: `「${current.word}」的中文意思最接近下列何者？`, options, answer: String(current.meaning), explanation: current.example ? `可搭配例句：${current.example}` : `「${current.word}」的常用意思是「${current.meaning}」。`, sourceLabel: sourceId ? "我的單字資料夾" : "我的單字", unit: "個人單字", subject: "英文" };
      const fp = pkQuestionFingerprint(question);
      if (!fingerprints.has(fp)) blueprints.push({ ...question });
    }
  } else if (sourceType === "material" && sourceId) {
    const material = (await tx.select({ title: studyMaterials.title, content: studyMaterials.content, subject: studyMaterials.subject }).from(studyMaterials).where(and(eq(studyMaterials.id, sourceId), eq(studyMaterials.userId, ownerId))).limit(1))[0];
    if (material) {
      const chunks = String(material.content || "").split(/\n{2,}|(?<=[。！？.!?])\s+/).map((item: string) => item.trim()).filter((item: string) => item.length >= 12).slice(0, 200);
      for (let i = 0; i < chunks.length && blueprints.length < input.questionCount; i += 1) {
        const current = chunks[i];
        const options = [current, ...chunks.filter((_: string, index: number) => index !== i).slice(0, 3)];
        if (options.length < 2) continue;
        const question = { type: "single", stem: `教材「${material.title}」內容辨識：下列哪一段出現在本次教材內容中？`, options, answer: current, explanation: `正確答案取自你選擇的教材「${material.title}」原文。`, sourceLabel: material.title, unit: "我的教材", subject: material.subject || "其他" };
        const fp = pkQuestionFingerprint(question);
        if (!fingerprints.has(fp)) blueprints.push({ ...question });
      }
    }
  } else {
    // The default PK source is the whole published, PK-enabled StudyNova bank,
    // not a PK-only bank. Prefer the requested difficulty, then transparently
    // fill from other difficulties when a small bank/recent-dedupe leaves too
    // few candidates. The level and availableForPk gates still protect scope.
    const sourceRows = await tx.select({ id: questions.id, type: questions.type, stem: questions.stem, options: questions.options, answer: questions.answer, explanation: questions.explanation, sourceLabel: questions.sourceLabel, unit: questions.unit, subject: questions.subject }).from(questions).where(and(questionBankId ? or(eq(questions.bankId, questionBankId), sql`exists (select 1 from question_bank_memberships qbm where qbm.question_id = ${questions.id} and qbm.bank_id = ${questionBankId})`) : sql`true`, eq(questions.level, level), eq(questions.status, "published"), eq(questions.availableForPk, true))).orderBy(sql`case when ${questions.difficulty} = ${input.difficulty} then 0 else 1 end, random()`).limit(Math.min(1000, Math.max(input.questionCount * 20, 200)));
    for (const current of sourceRows) {
      if (blueprints.length >= input.questionCount) break;
      const answer = String(current.answer[0] ?? "").trim();
      const options = normalizedOptions(current.options.map(String));
      if (!current.stem.trim() || !answer || options.length < 2 || !options.some((option) => normalizePkText(option) === normalizePkText(answer))) continue;
      const question: PkQuestionBlueprint = { sourceQuestionId: current.id, type: current.type, stem: current.stem, options, answer, explanation: current.explanation, sourceLabel: current.sourceLabel, unit: current.unit || input.unit, subject: current.subject };
      const fp = pkQuestionFingerprint(question);
      if (fingerprints.has(fp)) continue;
      blueprints.push(question);
    }
  }

  if (blueprints.length < input.questionCount) throw fail("PK_BANK_EMPTY", { details: { available: blueprints.length, requested: input.questionCount, sourceType: input.sourceType } });
  await tx.insert(pkMatchQuestions).values(blueprints.map((question, orderIndex) => ({ matchId, sourceQuestionId: question.sourceQuestionId ?? null, orderIndex, type: question.type, stem: question.stem, canonicalOptions: question.options, canonicalAnswer: question.answer, explanation: question.explanation ?? "", sourceLabel: question.sourceLabel ?? "", unit: question.unit ?? input.unit, fingerprint: pkQuestionFingerprint(question) })));
  for (const question of blueprints) if (question.sourceQuestionId) await recordQuestionAppearance(question.sourceQuestionId);
}
async function questionOrders(tx: any, matchId: string, userId: string) {
  const rows = await tx.select({ id: pkMatchQuestions.id }).from(pkMatchQuestions).where(eq(pkMatchQuestions.matchId, matchId)).orderBy(asc(pkMatchQuestions.orderIndex));
  const result: Record<string, string[]> = {};
  for (const row of rows) {
    const question = (await tx.select().from(pkMatchQuestions).where(eq(pkMatchQuestions.id, row.id)).limit(1))[0];
    if (question) result[question.id] = pkOptionOrder(question.canonicalOptions, `${matchId}:${userId}:${question.id}`);
  }
  return result;
}

async function activeFriends(userId: string, ids: string[]) {
  if (!ids.length) return [];
  const rows = await db.select({ friendId: friends.friendId }).from(friends).where(and(eq(friends.userId, userId), inArray(friends.friendId, ids)));
  return rows.map((row) => row.friendId);
}

async function ensurePkRating(tx: any, userId: string) {
  await tx.insert(pkPlayerRatings).values({ userId }).onConflictDoNothing({ target: pkPlayerRatings.userId });
  return (await tx.select().from(pkPlayerRatings).where(eq(pkPlayerRatings.userId, userId)).limit(1))[0];
}

function ratingGapForWait(joinedAt: Date, now: Date) {
  const waitedSeconds = Math.max(0, Math.floor((now.getTime() - joinedAt.getTime()) / 1000));
  // Start strict, then widen every ten seconds so a quiet queue does not stall forever.
  return Math.min(600, 100 + Math.floor(waitedSeconds / 10) * 100);
}

async function addBotOpponents(matchId: string, count: number) {
  const profiles = await db.select().from(pkBotProfiles).where(eq(pkBotProfiles.enabled, true)).orderBy(asc(pkBotProfiles.botLevel), asc(pkBotProfiles.createdAt)).limit(Math.max(0, count));
  for (const profile of profiles) {
    const orders = await questionOrders(db, matchId, profile.id);
    const player = (await db.insert(pkMatchPlayers).values({ matchId, userId: profile.userId ?? null, botProfileId: profile.id, role: "bot", connectionState: "connected", optionOrders: orders }).onConflictDoNothing().returning())[0];
    if (!player) continue;
    await db.insert(pkBotSessions).values({ matchId, playerId: player.id, botProfileId: profile.id }).onConflictDoNothing();
  }
}

async function enqueueInitialBotJobs(matchId: string, startsAt: Date) {
  await scheduleBotJobsForMatch(matchId, startsAt);
  const jobs = await db.select({ id: pkBotJobs.id, availableAt: pkBotJobs.availableAt }).from(pkBotJobs).where(and(eq(pkBotJobs.matchId, matchId), eq(pkBotJobs.status, "queued")));
  for (const job of jobs) await queue().enqueue({ name: "pk_bot_turn", payload: { jobId: job.id }, uniqueKey: `pk-bot:${job.id}:${job.availableAt.getTime()}`, runAt: job.availableAt });
}

async function createMatch(ownerId: string, input: MatchInput, roomInput?: { name: string; visibility: z.infer<typeof visibility>; password: string; maxPlayers: number; inviteIds: string[]; roomMode: z.infer<typeof teamMode> }) {
  const config = await getPkConfig();
  if (!config.allowedModes.includes(input.mode)) throw badRequest("這個 PK 模式目前未被管理員允許");
  if (input.questionCount < config.minQuestions || input.questionCount > config.maxQuestions) throw badRequest(`題數必須介於 ${config.minQuestions}～${config.maxQuestions} 題`);
  if (input.questionTimeSec < config.minTimeSec || input.questionTimeSec > config.maxTimeSec) throw badRequest(`每題時間必須介於 ${config.minTimeSec}～${config.maxTimeSec} 秒`);
  if ((roomInput?.inviteIds.length ?? 0) > 0 && !config.friendMatchEnabled) throw badRequest("好友 PK 目前未開放");
  const invited = await activeFriends(ownerId, roomInput?.inviteIds ?? []);
  if (roomInput && invited.length !== roomInput.inviteIds.length) throw forbidden("只能邀請已經成為好友的使用者");

  const result = await db.transaction(async (tx) => {
    const matchRows = await tx.insert(pkMatches).values({ ownerId, status: roomInput ? "waiting" : "matching", mode: input.mode, teamMode: input.teamMode, questionBankId: null, sourceType: "canonical_questions", sourceId: null, subject: "全站題目", grade: input.gradeLevel, unit: input.unit, difficulty: input.difficulty, questionCount: input.questionCount, questionTimeSec: input.questionTimeSec, allowLateJoin: input.allowLateJoin, allowSpectators: input.allowSpectators, showRanking: input.showRanking, rewardNova: input.rewardNova, rewardXp: input.rewardXp }).returning();
    const match = matchRows[0];
    await generateMatchQuestions(tx, match.id, input, ownerId);
    let room = null;
    if (roomInput) {
      const roomRows = await tx.insert(pkRooms).values({ matchId: match.id, roomCode: joinCode(), shareToken: randomToken(12), name: roomInput.name, visibility: roomInput.visibility, passwordHash: roomInput.password ? sha256(roomInput.password) : "", maxPlayers: roomInput.maxPlayers, mode: input.mode, teamMode: roomInput.roomMode, allowLateJoin: input.allowLateJoin, allowSpectators: input.allowSpectators, showRanking: input.showRanking, hostId: ownerId }).returning();
      room = roomRows[0];
      await tx.update(pkMatches).set({ roomId: room.id, teamMode: roomInput.roomMode, updatedAt: new Date() }).where(eq(pkMatches.id, match.id));
    }
    const teamIds: string[] = [];
    if (input.teamMode === "team" || roomInput?.roomMode === "team") {
      for (const team of [{ name: "TEAM NOVA", color: "#1cb0f6" }, { name: "TEAM STAR", color: "#8b5cf6" }]) {
        const teamRows = await tx.insert(pkTeams).values({ matchId: match.id, name: team.name, color: team.color }).returning({ id: pkTeams.id });
        teamIds.push(teamRows[0].id);
      }
    }
    const orders = await questionOrders(tx, match.id, ownerId);
    const playerRows = await tx.insert(pkMatchPlayers).values({ matchId: match.id, userId: ownerId, teamId: teamIds[0] ?? null, optionOrders: orders }).returning();
    return { match: matchRows[0], room, player: playerRows[0], invited };
  });
  publishPkEvent(result.match.id, { type: "match_created", payload: { matchId: result.match.id, status: result.match.status } });
  for (const userId of result.invited) {
    await notify({ userId, kind: "pk_invite", title: `⚔️ ${result.room?.name ?? "線上 PK"} 邀請`, body: "好友邀請你加入線上 PK 等候室。", link: result.room ? `/pk?room=${result.room.shareToken}` : `/pk?match=${result.match.id}`, dedupeKey: `pk-invite:${result.match.id}:${userId}`, push: true });
  }
  return result;
}

async function syncMatch(matchId: string) {
  const match = (await db.select().from(pkMatches).where(eq(pkMatches.id, matchId)).limit(1))[0];
  if (!match) return null;
  if (match.status === "countdown" && match.startsAt && match.startsAt <= new Date()) {
    const rows = await db.update(pkMatches).set({ status: "in_progress", updatedAt: new Date() }).where(and(eq(pkMatches.id, match.id), eq(pkMatches.status, "countdown"))).returning();
    if (rows[0]) {
      const questionStartedAt = new Date();
      await db.update(pkMatchPlayers).set({ currentQuestionStartedAt: questionStartedAt, lastHeartbeatAt: questionStartedAt }).where(and(eq(pkMatchPlayers.matchId, match.id), eq(pkMatchPlayers.role, "player")));
      publishPkEvent(match.id, { type: "match_started", payload: { matchId: match.id, startsAt: rows[0].startsAt?.toISOString() ?? null } });
      return rows[0];
    }
  }
  return match;
}

async function getPlayer(matchId: string, userId: string) {
  return (await db.select().from(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, matchId), eq(pkMatchPlayers.userId, userId), eq(pkMatchPlayers.role, "player"))).limit(1))[0] ?? null;
}

async function accessMatch(matchId: string, userId: string) {
  settingsError(await getPkConfig(), "customRoomEnabled");
  const match = await syncMatch(matchId);
  if (!match) throw notFound("找不到 PK 賽場");
  const player = await getPlayer(matchId, userId);
  if (!player) throw forbidden("你不是這場 PK 的參與者");
  return { match, player };
}

async function emitMatchEvent(matchId: string, eventType: string, userId: string | null, payload: Record<string, unknown>) {
  const updated = (await db.update(pkMatches).set({ eventSeq: sql`${pkMatches.eventSeq} + 1`, updatedAt: new Date() }).where(eq(pkMatches.id, matchId)).returning({ sequence: pkMatches.eventSeq }))[0];
  const sequence = updated?.sequence ?? 0;
  await db.insert(pkMatchEvents).values({ matchId, sequence, eventType, userId, payload });
  publishPkEvent(matchId, { type: eventType, payload: { ...payload, sequence }, sequence });
}

async function addWrongForAnswer(userId: string, question: PkQuestionRow) {
  const fp = `pk:${userId}:${question.fingerprint}`;
  const inserted = await db.insert(questions).values({ ownerId: userId, origin: "online_pk", subject: question.sourceLabel.startsWith("daily_words") ? "英文單字" : "線上 PK", topic: "線上 PK 錯題", unit: question.unit, level: "junior", difficulty: "normal", type: question.type, stem: question.stem, options: question.canonicalOptions, answer: [question.canonicalAnswer], explanation: question.explanation, sourceLabel: question.sourceLabel, fingerprint: fp, status: "published" }).onConflictDoNothing().returning({ id: questions.id });
  const questionId = inserted[0]?.id ?? (await db.select({ id: questions.id }).from(questions).where(eq(questions.fingerprint, fp)).limit(1))[0]?.id;
  if (!questionId) return null;
  const wrong = await db.insert(wrongQuestions).values({ userId, questionId, subject: question.sourceLabel.startsWith("daily_words") ? "英文單字" : "線上 PK", reason: "線上 PK 答錯" }).onConflictDoUpdate({ target: [wrongQuestions.userId, wrongQuestions.questionId], set: { wrongCount: sql`${wrongQuestions.wrongCount} + 1`, lastWrongAt: new Date(), resolvedAt: null, nextReviewAt: new Date() } }).returning();
  const wrongRow = wrong[0] ?? (await db.select().from(wrongQuestions).where(and(eq(wrongQuestions.userId, userId), eq(wrongQuestions.questionId, questionId))).limit(1))[0];
  if (wrongRow) await ensureReviewItem({ userId, contentType: "wrong_question", contentId: wrongRow.id, metadata: { source: "online_pk", matchQuestionId: question.id } });
  return wrongRow ?? null;
}

async function updateRealRatings(ranked: Array<{ player: typeof pkMatchPlayers.$inferSelect; rank: number }>) {
  const realPlayers = ranked.filter((row) => row.player.role === "player" && row.player.userId);
  if (realPlayers.length < 2) return;
  await db.transaction(async (tx) => {
    const ratings = new Map<string, typeof pkPlayerRatings.$inferSelect>();
    for (const row of realPlayers) {
      const rating = await ensurePkRating(tx, row.player.userId!);
      ratings.set(row.player.userId!, rating);
    }
    for (const row of realPlayers) {
      const userId = row.player.userId!;
      const current = ratings.get(userId)!;
      const opponents = realPlayers.filter((item) => item.player.userId !== userId).map((item) => ratings.get(item.player.userId!)!.rating);
      const opponentAverage = opponents.reduce((sum, value) => sum + value, 0) / opponents.length;
      const expected = 1 / (1 + 10 ** ((opponentAverage - current.rating) / 400));
      const actual = row.rank === 1 ? 1 : row.rank === realPlayers.length ? 0 : 0.5;
      const delta = Math.max(-40, Math.min(40, Math.round(24 * (actual - expected))));
      await tx.update(pkPlayerRatings).set({ rating: sql`greatest(100, ${pkPlayerRatings.rating} + ${delta})`, realMatches: sql`${pkPlayerRatings.realMatches} + 1`, realWins: sql`${pkPlayerRatings.realWins} + ${row.rank === 1 ? 1 : 0}`, realDraws: sql`${pkPlayerRatings.realDraws} + ${row.rank > 1 && row.rank < realPlayers.length ? 1 : 0}`, realLosses: sql`${pkPlayerRatings.realLosses} + ${row.rank === realPlayers.length ? 1 : 0}`, updatedAt: new Date() }).where(eq(pkPlayerRatings.userId, userId));
    }
  });
}

export async function finishPkMatch(matchId: string) {
  const completed = await db.update(pkMatches).set({ status: "completed", finishedAt: new Date(), updatedAt: new Date() }).where(and(eq(pkMatches.id, matchId), sql`${pkMatches.status} in ('in_progress', 'paused', 'countdown')`, isNull(pkMatches.finishedAt))).returning();
  const match = completed[0] ?? (await db.select().from(pkMatches).where(and(eq(pkMatches.id, matchId), eq(pkMatches.status, "completed"))).limit(1))[0];
  if (!match) return null;
  const players = await db.select({ player: pkMatchPlayers, displayName: users.displayName, novaId: users.novaId, botName: pkBotProfiles.displayName }).from(pkMatchPlayers).leftJoin(users, eq(users.userId, pkMatchPlayers.userId)).leftJoin(pkBotProfiles, eq(pkBotProfiles.id, pkMatchPlayers.botProfileId)).where(eq(pkMatchPlayers.matchId, matchId));
  const ranked = calculateRanks(players.filter((row) => row.player.role !== "spectator").map((row) => row.player));
  const byPlayerId = new Map(ranked.map((row) => [row.player.id, row.rank]));
  if (completed[0]) await updateRealRatings(ranked);
  for (const row of ranked) {
    await db.update(pkMatchPlayers).set({ rank: row.rank, connectionState: "finished", finishedAt: new Date() }).where(eq(pkMatchPlayers.id, row.player.id));
    if (row.player.role !== "player" || !row.player.userId) continue;
    await db.insert(pkMatchScores).values({ matchId, userId: row.player.userId, score: row.player.score, rank: row.rank, combo: row.player.combo, correctCount: row.player.correctCount, answeredCount: row.player.answeredCount }).onConflictDoUpdate({ target: [pkMatchScores.matchId, pkMatchScores.userId], set: { score: row.player.score, rank: row.rank, combo: row.player.combo, correctCount: row.player.correctCount, answeredCount: row.player.answeredCount, updatedAt: new Date() } });
  }
  for (const row of players) {
    if (row.player.role !== "player" || !row.player.userId) continue;
    const answers = await db.select({ questionId: pkPlayerAnswers.questionId, isCorrect: pkPlayerAnswers.isCorrect }).from(pkPlayerAnswers).where(and(eq(pkPlayerAnswers.matchId, matchId), eq(pkPlayerAnswers.userId, row.player.userId)));
    const questionsById = answers.length ? await db.select().from(pkMatchQuestions).where(inArray(pkMatchQuestions.id, answers.map((answer) => answer.questionId))) : [];
    for (const answer of answers.filter((item) => !item.isCorrect)) {
      const question = questionsById.find((item) => item.id === answer.questionId);
      if (question) await addWrongForAnswer(row.player.userId, question);
    }
    const reward = await db.insert(pkRewards).values({ matchId, userId: row.player.userId, nova: match.rewardNova + (byPlayerId.get(row.player.id) === 1 ? 10 : 0), xp: match.rewardXp + (byPlayerId.get(row.player.id) === 1 ? 20 : 0), wrongQuestionCount: answers.filter((item) => !item.isCorrect).length, idempotencyKey: `pk-reward:${matchId}:${row.player.userId}` }).onConflictDoNothing().returning();
    if (reward[0]) {
      await grantLearningReward({ userId: row.player.userId, nova: reward[0].nova, reason: `完成線上 PK：${match.subject}`, idempotencyKey: reward[0].idempotencyKey });
      await progressDailyTask(row.player.userId, "quiz", 1);
      await progressActivities(row.player.userId, "quiz", 1);
      await recordStudy({ userId: row.player.userId, kind: "online_pk", subject: match.subject, minutes: Math.max(1, Math.round(((match.finishedAt?.getTime() ?? Date.now()) - (match.startsAt?.getTime() ?? Date.now())) / 60_000)), detail: { matchId, rank: byPlayerId.get(row.player.id) ?? null } });
      await bumpAchievement(row.player.userId, "pk_matches", 1);
      await notify({ userId: row.player.userId, kind: "pk_result", title: "🏁 PK 結算完成", body: `你在 ${match.subject} PK 取得第 ${byPlayerId.get(row.player.id) ?? "—"} 名。`, link: `/pk?match=${matchId}`, dedupeKey: `pk-result:${matchId}:${row.player.userId}`, push: true });
    }
  }
  await db.update(pkPresence).set({ state: "recently_active", currentMatchId: null, currentRoomId: null, updatedAt: new Date() }).where(eq(pkPresence.currentMatchId, matchId));
  await emitMatchEvent(matchId, "match_finished", null, { matchId });
  return { match, players: ranked.map((row) => ({ ...players.find((item) => item.player.id === row.player.id), rank: row.rank })) };
}

async function matchPayload(matchId: string, userId: string) {
  const match = await syncMatch(matchId);
  if (!match) throw notFound("找不到 PK 賽場");
  const player = await getPlayer(matchId, userId);
  if (!player) throw forbidden("你不是這場 PK 的參與者");
  let reconnectToken: string | null = null;
  if (player.role === "player" && (!player.reconnectTokenHash || !player.reconnectExpiresAt || player.reconnectExpiresAt < new Date())) {
    reconnectToken = randomToken(32);
    await db.update(pkMatchPlayers).set({ reconnectTokenHash: sha256(reconnectToken), reconnectExpiresAt: new Date(Date.now() + 24 * 60 * 60_000) }).where(eq(pkMatchPlayers.id, player.id));
  }
  const staleBefore = new Date(Date.now() - 45_000);
  if (["countdown", "in_progress", "paused"].includes(match.status)) {
    await db.update(pkMatchPlayers).set({ connectionState: "disconnected" }).where(and(eq(pkMatchPlayers.matchId, matchId), eq(pkMatchPlayers.role, "player"), eq(pkMatchPlayers.connectionState, "connected"), lte(pkMatchPlayers.lastHeartbeatAt, staleBefore)));
  }
  const players = await db.select({ player: pkMatchPlayers, displayName: users.displayName, novaId: users.novaId, avatarSeed: users.avatarSeed, botName: pkBotProfiles.displayName }).from(pkMatchPlayers).leftJoin(users, eq(users.userId, pkMatchPlayers.userId)).leftJoin(pkBotProfiles, eq(pkBotProfiles.id, pkMatchPlayers.botProfileId)).where(eq(pkMatchPlayers.matchId, matchId)).orderBy(asc(pkMatchPlayers.rank), desc(pkMatchPlayers.score));
  // 對戰雙方頭像顯示（上傳圖／預設機器人 + 裝備框；Bot 用預設機器人）。
  const humanIds = players
    .filter((row) => row.player.role !== "bot")
    .map((row) => row.player.userId)
    .filter((id): id is string => id != null);
  const avatarByUserId = await fetchAvatarDisplays(humanIds);
  const questionRows = await db.select().from(pkMatchQuestions).where(eq(pkMatchQuestions.matchId, matchId)).orderBy(asc(pkMatchQuestions.orderIndex));
  const room = (match.roomId
    ? (await db.select().from(pkRooms).where(eq(pkRooms.id, match.roomId)).limit(1))[0]
    : (await db.select().from(pkRooms).where(eq(pkRooms.matchId, match.id)).limit(1))[0]) ?? null;
  const answerCount = await db.select({ count: sql<number>`count(*)::int` }).from(pkPlayerAnswers).where(and(eq(pkPlayerAnswers.matchId, matchId), eq(pkPlayerAnswers.userId, userId)));
  const ownAnsweredCount = Number(answerCount[0]?.count ?? 0);
  const answerReview = ownAnsweredCount >= match.questionCount || match.status === "completed"
    ? await db.select({ questionId: pkPlayerAnswers.questionId, selectedOption: pkPlayerAnswers.selectedOption, isCorrect: pkPlayerAnswers.isCorrect, correctAnswer: pkMatchQuestions.canonicalAnswer, explanation: pkMatchQuestions.explanation })
      .from(pkPlayerAnswers)
      .innerJoin(pkMatchQuestions, eq(pkMatchQuestions.id, pkPlayerAnswers.questionId))
      .where(and(eq(pkPlayerAnswers.matchId, matchId), eq(pkPlayerAnswers.userId, userId)))
      .orderBy(asc(pkMatchQuestions.orderIndex))
    : [];
  return {
    match: { id: match.id, roomId: match.roomId, status: match.status, mode: match.mode, teamMode: match.teamMode, subject: match.subject, grade: match.grade, unit: match.unit, difficulty: match.difficulty, questionCount: match.questionCount, questionTimeSec: match.questionTimeSec, currentQuestion: match.currentQuestion, startsAt: match.startsAt, endsAt: match.endsAt, finishedAt: match.finishedAt, allowLateJoin: match.allowLateJoin, allowSpectators: match.allowSpectators, showRanking: match.showRanking },
    room: room ? { id: room.id, name: room.name, roomCode: room.roomCode, shareToken: room.shareToken, visibility: room.visibility, maxPlayers: room.maxPlayers, status: room.status, hostId: room.hostId } : null,
    me: { userId, score: player.score, combo: player.combo, maxCombo: player.maxCombo, correctCount: player.correctCount, answeredCount: ownAnsweredCount, rank: player.rank },
    reconnectToken,
    players: players.map((row) => {
      const avatar = row.player.role === "bot" || row.player.userId == null ? null : avatarByUserId.get(row.player.userId);
      return { ...row.player, userId: row.player.role === "bot" ? `bot:${row.player.botProfileId ?? row.player.id}` : row.player.userId, displayName: row.player.role === "bot" ? `${row.botName || "PK Bot"} 🤖` : row.displayName, novaId: row.player.role === "bot" ? `${row.botName || "PK-BOT"}-BOT` : row.novaId, avatarSeed: row.player.role === "bot" ? "nova" : row.avatarSeed, avatarChoice: avatar?.avatarChoice ?? "initial", equippedFrameCode: avatar?.equippedFrameCode ?? null, optionOrders: undefined };
    }),
    questions: questionRows.map((question) => publicQuestion(question, userId, matchId)),
    answerReview,
  };
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/pk/sources",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const banks = await db.select({ id: questionBanks.id, name: questionBanks.name, subject: questionBanks.subject, grade: questionBanks.grade, level: questionBanks.educationLevel, scope: questionBanks.scope, questionCount: sql<number>`count(${questions.id})::int` }).from(questionBanks).leftJoin(questions, eq(questions.bankId, questionBanks.id)).where(and(eq(questionBanks.status, "published"), or(eq(questionBanks.visibility, "public"), eq(questionBanks.createdBy, user.userId)))).groupBy(questionBanks.id).orderBy(desc(questionBanks.updatedAt)).limit(100);
      const folders = await db.select({ id: vocabularyFolders.id, name: vocabularyFolders.name, questionCount: sql<number>`count(${vocabularyFolderItems.vocabularyId})::int` }).from(vocabularyFolders).leftJoin(vocabularyFolderItems, eq(vocabularyFolderItems.folderId, vocabularyFolders.id)).where(eq(vocabularyFolders.userId, user.userId)).groupBy(vocabularyFolders.id).orderBy(desc(vocabularyFolders.updatedAt));
      const vocabularyCount = await db.select({ count: sql<number>`count(*)::int` }).from(userVocabularies).where(eq(userVocabularies.userId, user.userId));
      const materials = await db.select({ id: studyMaterials.id, title: studyMaterials.title, subject: studyMaterials.subject, contentLength: sql<number>`length(${studyMaterials.content})::int` }).from(studyMaterials).where(and(eq(studyMaterials.userId, user.userId), eq(studyMaterials.status, "ready"))).orderBy(desc(studyMaterials.updatedAt)).limit(100);
      return { banks, vocabulary: { id: "all", name: "我的全部單字", questionCount: Number(vocabularyCount[0]?.count ?? 0) }, folders, materials };
    },
  }),
  route({
    method: "POST",
    path: "/pk/self-test",
    auth: "user",
    rate: { limit: 20, windowSec: 3600, key: "pk-self-test" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const config = await getPkConfig();
      settingsError(config, "customRoomEnabled");
      const body = await ctx.json(z.object({ gradeLevel: pkGrade, difficulty: z.enum(["easy", "normal", "hard"]).default("normal"), questionCount: z.number().int().min(5).max(50).default(10), questionTimeSec: z.number().int().min(5).max(120).default(30) }));
      const result = await createMatch(user.userId, { mode: "1v1", teamMode: "solo", gradeLevel: body.gradeLevel, subject: "全站題目", unit: "", difficulty: body.difficulty, questionCount: body.questionCount, questionTimeSec: body.questionTimeSec, allowLateJoin: false, allowSpectators: false, showRanking: false, rewardNova: 0, rewardXp: 0 });
      const startsAt = new Date(Date.now() + 3000);
      await db.update(pkMatches).set({ status: "countdown", startsAt, updatedAt: new Date() }).where(eq(pkMatches.id, result.match.id));
      return { matchId: result.match.id, status: "ready", preparation: { estimatedSeconds: 3, message: "題目已建立完成，3 秒後開始自我測驗。" } };
    },
  }),
  route({
    method: "POST",
    path: "/pk/bot-match",
    auth: "user",
    rate: { limit: 20, windowSec: 3600, key: "pk-bot-match" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const config = await getPkConfig();
      if (!config.enabled || !config.botEnabled) throw badRequest("Bot 練習場目前由管理員暫停");
      const body = await ctx.json(z.object({ mode: matchMode.default("1v1"), gradeLevel: pkGrade, difficulty: z.enum(["easy", "normal", "hard"]).default("normal"), teamMode: teamMode.default("solo"), questionCount: z.number().int().min(5).max(50).default(config.minQuestions), questionTimeSec: z.number().int().min(5).max(120).default(config.minTimeSec) }));
      const targetCount = matchPlayerCount(body.mode);
      const available = await db.select({ count: sql<number>`count(*)::int` }).from(pkBotProfiles).where(eq(pkBotProfiles.enabled, true));
      if (Number(available[0]?.count ?? 0) < targetCount - 1) throw badRequest("目前沒有足夠的 Bot Profile 可建立這個模式");
      const result = await createMatch(user.userId, { mode: body.mode, teamMode: body.teamMode, gradeLevel: body.gradeLevel, subject: "全站題目", unit: "", difficulty: body.difficulty, questionCount: body.questionCount, questionTimeSec: body.questionTimeSec, allowLateJoin: false, allowSpectators: false, showRanking: true, rewardNova: config.defaultRewardNova, rewardXp: config.defaultRewardXp });
      await addBotOpponents(result.match.id, targetCount - 1);
      const startsAt = new Date(Date.now() + 3_000);
      await db.update(pkMatches).set({ status: "countdown", startsAt, updatedAt: new Date() }).where(eq(pkMatches.id, result.match.id));
      await enqueueInitialBotJobs(result.match.id, startsAt);
      void queue().drain(1);
      await emitMatchEvent(result.match.id, "match_found", null, { matchId: result.match.id, playerCount: targetCount, bot: true, explicitBotMatch: true });
      await emitMatchEvent(result.match.id, "countdown_started", null, { startsAt: startsAt.toISOString(), bot: true });
      return { matchId: result.match.id, status: "ready", bot: true, playerCount: targetCount, preparation: { estimatedSeconds: 3, message: "Bot 練習場已建立；Bot 會由背景 worker 依 Profile 速度與正確率作答。" } };
    },
  }),
  route({
    method: "GET",
    path: "/pk/overview",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const config = await getPkConfig();
      const now = new Date();
      const [online, pkOnline, matching, waitingRooms, liveMatches] = await Promise.all([
        db.select({ count: sql<number>`count(distinct ${pkPresence.userId})::int` }).from(pkPresence).where(and(gte(pkPresence.expiresAt, now), inArray(pkPresence.state, ["online", "recently_active"]))),
        db.select({ count: sql<number>`count(distinct ${pkPresence.userId})::int` }).from(pkPresence).where(and(gte(pkPresence.expiresAt, now), inArray(pkPresence.state, ["online", "recently_active"]), sql`${pkPresence.currentMatchId} is not null`)),
        db.select({ count: sql<number>`count(distinct ${pkMatchmakingQueue.userId})::int` }).from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.status, "waiting"), gte(pkMatchmakingQueue.expiresAt, now))),
        db.select({ count: sql<number>`count(*)::int` }).from(pkRooms).where(eq(pkRooms.status, "waiting")),
        db.select({ count: sql<number>`count(*)::int` }).from(pkMatches).where(sql`${pkMatches.status} in ('countdown', 'in_progress', 'paused')`),
      ]);
      const live = await db.select({ id: pkMatches.id, subject: pkMatches.subject, mode: pkMatches.mode, status: pkMatches.status, startsAt: pkMatches.startsAt, questionCount: pkMatches.questionCount }).from(pkMatches).where(sql`${pkMatches.status} in ('countdown', 'in_progress', 'paused')`).orderBy(desc(pkMatches.startsAt)).limit(8);
      const my = (await db.select({ id: pkMatches.id }).from(pkMatchPlayers).innerJoin(pkMatches, eq(pkMatches.id, pkMatchPlayers.matchId)).where(and(eq(pkMatchPlayers.userId, user.userId), sql`${pkMatches.status} in ('waiting', 'matching', 'countdown', 'in_progress', 'paused')`)).limit(1))[0] ?? null;
      const activities = await db.select().from(pkActivities).where(and(eq(pkActivities.status, "published"), lte(pkActivities.startsAt, now), gte(pkActivities.endsAt, now))).orderBy(asc(pkActivities.startsAt)).limit(6);
      return { config, online: Number(online[0]?.count ?? 0), pkOnline: Number(pkOnline[0]?.count ?? 0), matchmaking: Number(matching[0]?.count ?? 0), waitingRooms: Number(waitingRooms[0]?.count ?? 0), liveMatches: Number(liveMatches[0]?.count ?? 0), live, activities, myMatchId: my?.id ?? null };
    },
  }),
  route({
    method: "GET",
    path: "/pk/presence/summary",
    auth: "user",
    handler: async () => {
      const now = new Date();
      const rows = await db.select({ count: sql<number>`count(distinct ${pkPresence.userId})::int` }).from(pkPresence).where(and(gte(pkPresence.expiresAt, now), inArray(pkPresence.state, ["online", "recently_active"])));
      return { online: Number(rows[0]?.count ?? 0), asOf: now.toISOString() };
    },
  }),
  route({
    method: "POST",
    path: "/pk/presence/heartbeat",
    auth: "user",
    // Presence is a lightweight keep-alive. Allow multiple tabs and visibility changes without blocking matchmaking.
    rate: { limit: 30, windowSec: 60, key: "pk-presence" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sessionKey: z.string().min(8).max(120), state: playerState.default("online"), currentMatchId: z.string().uuid().nullable().optional(), currentRoomId: z.string().uuid().nullable().optional(), metadata: z.record(z.string(), z.unknown()).optional() }));
      const now = new Date();
      const expiresAt = new Date(now.getTime() + 90_000);
      const [matchRef, roomRef] = await Promise.all([
        body.currentMatchId ? db.select({ id: pkMatches.id }).from(pkMatches).where(eq(pkMatches.id, body.currentMatchId)).limit(1) : Promise.resolve([]),
        body.currentRoomId ? db.select({ id: pkRooms.id }).from(pkRooms).where(eq(pkRooms.id, body.currentRoomId)).limit(1) : Promise.resolve([]),
      ]);
      const currentMatchId = matchRef[0]?.id ?? null;
      const currentRoomId = roomRef[0]?.id ?? null;
      const row = await db.insert(pkPresence).values({ userId: user.userId, sessionKey: body.sessionKey, state: body.state, lastHeartbeatAt: now, expiresAt, currentMatchId, currentRoomId, metadata: (body.metadata ?? {}) as Record<string, unknown> }).onConflictDoUpdate({ target: [pkPresence.userId, pkPresence.sessionKey], set: { state: body.state, lastHeartbeatAt: now, expiresAt, currentMatchId, currentRoomId, metadata: (body.metadata ?? {}) as Record<string, unknown>, updatedAt: now } }).returning({ id: pkPresence.id });
      if (body.currentMatchId) await db.update(pkMatchPlayers).set({ connectionState: "connected", lastHeartbeatAt: now }).where(and(eq(pkMatchPlayers.matchId, body.currentMatchId), eq(pkMatchPlayers.userId, user.userId)));
      return { present: Boolean(row[0]), expiresAt };
    },
  }),
  route({
    method: "GET",
    path: "/pk/matchmaking/status",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const now = new Date();
      const queue = (await db.select().from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.userId, user.userId), sql`${pkMatchmakingQueue.status} in ('waiting', 'matching', 'matched')`, sql`${pkMatchmakingQueue.expiresAt} >= ${now}`)).orderBy(desc(pkMatchmakingQueue.joinedAt)).limit(1))[0] ?? null;
      if (!queue) return { queue: null, matched: false, matchId: null };
      if (queue.status !== "matched") return { queue: { id: queue.id, status: queue.status, mode: queue.matchType, grade: queue.grade, difficulty: queue.difficulty, joinedAt: queue.joinedAt }, matched: false, matchId: null };
      const match = (await db.select({ id: pkMatches.id, status: pkMatches.status }).from(pkMatchPlayers).innerJoin(pkMatches, eq(pkMatches.id, pkMatchPlayers.matchId)).where(and(eq(pkMatchPlayers.userId, user.userId), gte(pkMatches.createdAt, queue.joinedAt), sql`${pkMatches.status} in ('matching', 'countdown', 'in_progress', 'paused')`)).orderBy(desc(pkMatches.createdAt)).limit(1))[0] ?? null;
      if (!match) {
        await db.update(pkMatchmakingQueue).set({ status: "cancelled", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.id, queue.id), eq(pkMatchmakingQueue.status, "matched")));
        return { queue: null, matched: false, matchId: null, recoveredStaleTicket: true };
      }
      return { queue: { id: queue.id, status: queue.status, mode: queue.matchType, grade: queue.grade, difficulty: queue.difficulty, joinedAt: queue.joinedAt }, matched: Boolean(match), matchId: match?.id ?? null, matchStatus: match?.status ?? null };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matchmaking/join",
    auth: "user",
    rate: { limit: 20, windowSec: 3600, key: "pk-matchmaking-join" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const config = await getPkConfig();
      settingsError(config, "quickMatchEnabled");
      const body = await ctx.json(z.object({ mode: matchMode, gradeLevel: pkGrade, difficulty: z.enum(["easy", "normal", "hard"]).default("normal"), teamMode: teamMode.default("solo"), idempotencyKey: z.string().min(8).max(120).optional() }));
      if (!config.allowedModes.includes(body.mode)) throw badRequest("這個 PK 模式目前未開放");
      const now = new Date();
      const idempotencyKey = body.idempotencyKey ?? randomToken(16);
      const pair = await db.transaction(async (tx) => {
        await tx.update(pkMatchmakingQueue).set({ status: "cancelled" }).where(and(eq(pkMatchmakingQueue.userId, user.userId), eq(pkMatchmakingQueue.status, "waiting"), sql`${pkMatchmakingQueue.expiresAt} < ${now}`));
        const sameRequest = (await tx.select().from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.userId, user.userId), eq(pkMatchmakingQueue.idempotencyKey, idempotencyKey))).limit(1))[0];
        if (sameRequest) {
          if (sameRequest.status === "matched" && sameRequest.matchId) {
            const linkedMatch = (await tx.select({ id: pkMatches.id, status: pkMatches.status }).from(pkMatches).where(and(eq(pkMatches.id, sameRequest.matchId), sql`${pkMatches.status} in ('matching', 'countdown', 'in_progress', 'paused')`)).limit(1))[0];
            if (linkedMatch) return { own: sameRequest, candidate: null, existingMatchId: linkedMatch.id };
          }
          if (sameRequest.status === "matched") await tx.update(pkMatchmakingQueue).set({ status: "cancelled", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.id, sameRequest.id), eq(pkMatchmakingQueue.status, "matched")));
          else return { own: sameRequest, candidate: null, existingMatchId: null };
        }
        let existing: typeof pkMatchmakingQueue.$inferSelect | undefined = (await tx.select().from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.userId, user.userId), sql`${pkMatchmakingQueue.status} in ('waiting', 'matching', 'matched')`, gte(pkMatchmakingQueue.expiresAt, now))).orderBy(desc(pkMatchmakingQueue.joinedAt)).limit(1))[0];
        if (existing?.status === "matched") {
          const linkedMatch = existing.matchId ? (await tx.select({ id: pkMatches.id, status: pkMatches.status }).from(pkMatches).where(and(eq(pkMatches.id, existing.matchId), sql`${pkMatches.status} in ('matching', 'countdown', 'in_progress', 'paused')`)).limit(1))[0] : null;
          if (linkedMatch) return { own: existing, candidate: null, existingMatchId: linkedMatch.id };
          await tx.update(pkMatchmakingQueue).set({ status: "cancelled", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.id, existing.id), eq(pkMatchmakingQueue.status, "matched")));
          existing = undefined;
        }
        const ownRating = await ensurePkRating(tx, user.userId);
        const rows = existing ? [] : await tx.insert(pkMatchmakingQueue).values({ userId: user.userId, matchType: body.mode, questionBankId: null, subject: "全站題目", grade: body.gradeLevel, unit: "", difficulty: body.difficulty, rating: ownRating.rating, questionCount: config.minQuestions, questionTimeSec: config.minTimeSec, options: { teamMode: body.teamMode }, idempotencyKey, expiresAt: new Date(now.getTime() + 5 * 60_000) }).onConflictDoNothing().returning();
        const own = existing ?? rows[0] ?? (await tx.select().from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.userId, user.userId), sql`${pkMatchmakingQueue.status} in ('waiting', 'matching', 'matched')`)).orderBy(desc(pkMatchmakingQueue.joinedAt)).limit(1))[0];
        if (!own) {
          const retryKey = randomToken(16);
          const retry = (await tx.insert(pkMatchmakingQueue).values({ userId: user.userId, matchType: body.mode, questionBankId: null, subject: "全站題目", grade: body.gradeLevel, unit: "", difficulty: body.difficulty, rating: ownRating.rating, questionCount: config.minQuestions, questionTimeSec: config.minTimeSec, options: { teamMode: body.teamMode }, idempotencyKey: retryKey, expiresAt: new Date(now.getTime() + 5 * 60_000) }).onConflictDoNothing().returning())[0];
          if (!retry) throw conflict("你的真人配對狀態無法建立，請重新操作。");
          return { own: retry, candidate: null, existingMatchId: null };
        }
        if (own.status !== "waiting") return { own, candidate: null, existingMatchId: null };
        const ownGap = ratingGapForWait(own.joinedAt, now);
        const candidates = await tx.select().from(pkMatchmakingQueue).where(and(eq(pkMatchmakingQueue.status, "waiting"), eq(pkMatchmakingQueue.matchType, body.mode), eq(pkMatchmakingQueue.subject, own.subject), eq(pkMatchmakingQueue.grade, body.gradeLevel), eq(pkMatchmakingQueue.difficulty, body.difficulty), ne(pkMatchmakingQueue.userId, user.userId), gte(pkMatchmakingQueue.expiresAt, now), sql`COALESCE((${pkMatchmakingQueue.options}->>'teamMode'), 'solo') = ${body.teamMode}`, sql`abs(${pkMatchmakingQueue.rating} - ${ownRating.rating}) <= 600`)).orderBy(asc(pkMatchmakingQueue.joinedAt)).limit(30).for("update", { skipLocked: true });
        const candidate = candidates.find((item: typeof pkMatchmakingQueue.$inferSelect) => Math.abs(item.rating - ownRating.rating) <= Math.max(ownGap, ratingGapForWait(item.joinedAt, now)));
        if (!candidate) return { own, candidate: null, existingMatchId: null };
        const claimed = await tx.update(pkMatchmakingQueue).set({ status: "matched", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.id, candidate.id), eq(pkMatchmakingQueue.status, "waiting"))).returning();
        if (!claimed[0]) return { own, candidate: null, existingMatchId: null };
        const ownClaimed = (await tx.update(pkMatchmakingQueue).set({ status: "matched", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.id, own.id), eq(pkMatchmakingQueue.status, "waiting"))).returning())[0];
        if (!ownClaimed) throw conflict("配對狀態已變更，請重新搜尋。");
        return { own: ownClaimed, candidate: claimed[0], existingMatchId: null };
      });
      if (pair.existingMatchId) return { queue: pair.own, matched: true, matchId: pair.existingMatchId, message: "已恢復你原本的真人 PK。" };
      if (!pair.candidate) return { queue: pair.own, matched: false, message: "正在尋找相同條件的真人對手……" };
      try {
        const match = await createMatch(user.userId, { mode: body.mode, teamMode: body.teamMode, gradeLevel: body.gradeLevel, subject: "全站題目", unit: "", difficulty: body.difficulty, questionCount: config.minQuestions, questionTimeSec: config.minTimeSec, allowLateJoin: false, allowSpectators: false, showRanking: true, rewardNova: config.defaultRewardNova, rewardXp: config.defaultRewardXp });
        await db.insert(pkMatchPlayers).values({ matchId: match.match.id, userId: pair.candidate.userId, optionOrders: await questionOrders(db, match.match.id, pair.candidate.userId) }).onConflictDoNothing();
        await db.update(pkMatchmakingQueue).set({ matchId: match.match.id }).where(and(inArray(pkMatchmakingQueue.id, [pair.own.id, pair.candidate.id]), eq(pkMatchmakingQueue.status, "matched")));
        const startsAt = new Date(Date.now() + 3_000);
        const countdownMatch = (await db.update(pkMatches).set({ status: "countdown", startsAt, updatedAt: new Date() }).where(and(eq(pkMatches.id, match.match.id), eq(pkMatches.status, "matching"))).returning())[0];
        if (!countdownMatch) throw conflict("真人配對已建立，但賽場狀態無法進入倒數，請重新搜尋。");
        await emitMatchEvent(match.match.id, "match_found", null, { matchId: match.match.id, playerCount: 2, realOpponent: true });
        await emitMatchEvent(match.match.id, "countdown_started", null, { startsAt: startsAt.toISOString(), realOpponent: true });
        return { queue: pair.own, matched: true, matchId: match.match.id, message: "已找到對手，3 秒後開始！" };
      } catch (error) {
        await db.update(pkMatchmakingQueue).set({ status: "cancelled" }).where(and(inArray(pkMatchmakingQueue.id, [pair.own.id, pair.candidate.id]), eq(pkMatchmakingQueue.status, "matched")));
        throw error;
      }
    },
  }),
  route({
    method: "POST",
    path: "/pk/matchmaking/cancel",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const now = new Date();
      const cancelled = await db.update(pkMatchmakingQueue).set({ status: "cancelled", lastHeartbeatAt: now }).where(and(eq(pkMatchmakingQueue.userId, user.userId), sql`${pkMatchmakingQueue.status} in ('waiting', 'matching', 'matched')`)).returning({ id: pkMatchmakingQueue.id });
      return { cancelled: cancelled.length > 0, cancelledCount: cancelled.length };
    },
  }),
  route({
    method: "POST",
    path: "/pk/rooms",
    auth: "user",
    rate: { limit: 20, windowSec: 3600, key: "pk-room-create" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const config = await getPkConfig();
      settingsError(config, "customRoomEnabled");
      const body = await ctx.json(z.object({ name: z.string().min(1).max(80), visibility, password: z.string().max(80).default(""), maxPlayers: z.number().int().min(2).max(12).default(8), mode: matchMode, teamMode: teamMode.default("solo"), gradeLevel: pkGrade, difficulty: z.enum(["easy", "normal", "hard"]).default("normal"), allowLateJoin: z.boolean().default(false), allowSpectators: z.boolean().default(false), showRanking: z.boolean().default(true), inviteIds: z.array(z.string().uuid()).max(20).default([]), sourceType: z.enum(["bank", "vocabulary", "material"]).default("bank"), sourceId: z.string().uuid().nullable().optional(), questionBankId: z.string().uuid().nullable().optional() }));
      if (body.visibility === "private" && !body.password) throw badRequest("私人房間請設定房間密碼，或使用分享連結邀請");
      const activeRooms = await db.select({ count: sql<number>`count(*)::int` }).from(pkRooms).where(and(eq(pkRooms.hostId, user.userId), sql`${pkRooms.status} in ('waiting', 'started', 'locked')`));
      if (Number(activeRooms[0]?.count ?? 0) >= 5) throw conflict("每個帳號最多同時建立 5 個 PK 房間，請先刪除或結束現有房間");
      const result = await createMatch(user.userId, { mode: body.mode, teamMode: body.teamMode, gradeLevel: body.gradeLevel, subject: "全站題目", unit: "", difficulty: body.difficulty, questionCount: config.minQuestions, questionTimeSec: config.minTimeSec, allowLateJoin: body.allowLateJoin, allowSpectators: body.allowSpectators, showRanking: body.showRanking, rewardNova: config.defaultRewardNova, rewardXp: config.defaultRewardXp, sourceType: body.sourceType, sourceId: body.sourceId ?? null, questionBankId: body.questionBankId ?? null }, { name: body.name, visibility: body.visibility, password: body.password, maxPlayers: Math.min(config.maxPlayers, body.maxPlayers), inviteIds: body.inviteIds, roomMode: body.teamMode });
      return { match: result.match, room: result.room, shareUrl: `/pk?room=${result.room?.shareToken ?? ""}` };
    },
  }),
  route({
    method: "GET",
    path: "/pk/rooms/mine",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rooms = await db.select({ room: pkRooms, matchStatus: pkMatches.status, playerCount: sql<number>`count(${pkMatchPlayers.id}) filter (where ${pkMatchPlayers.role} = 'player')::int` }).from(pkRooms).innerJoin(pkMatches, eq(pkMatches.id, pkRooms.matchId)).leftJoin(pkMatchPlayers, eq(pkMatchPlayers.matchId, pkMatches.id)).where(eq(pkRooms.hostId, user.userId)).groupBy(pkRooms.id, pkMatches.id).orderBy(desc(pkRooms.createdAt)).limit(20);
      return { rooms: rooms.map((row) => ({ ...row.room, passwordHash: undefined, matchStatus: row.matchStatus, playerCount: Number(row.playerCount ?? 0) })) };
    },
  }),
  route({
    method: "DELETE",
    path: "/pk/rooms/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const room = (await db.select().from(pkRooms).where(and(eq(pkRooms.id, ctx.params.id), eq(pkRooms.hostId, user.userId))).limit(1))[0];
      if (!room) throw notFound("找不到你建立的 PK 房間");
      if (!room.matchId) throw conflict("這個房間目前沒有對應賽場");
      const match = (await db.select().from(pkMatches).where(eq(pkMatches.id, room.matchId)).limit(1))[0];
      if (match && ["in_progress", "countdown", "paused"].includes(match.status)) throw conflict("PK 已開始，不能刪除進行中的房間");
      await db.transaction(async (tx) => {
        await tx.update(pkRooms).set({ status: "closed", updatedAt: new Date() }).where(eq(pkRooms.id, room.id));
        await tx.update(pkMatches).set({ status: "cancelled", finishedAt: new Date(), updatedAt: new Date() }).where(eq(pkMatches.id, room.matchId!));
      });
      publishPkEvent(room.matchId, { type: "room_deleted", payload: { roomId: room.id } });
      return { deleted: true, roomId: room.id };
    },
  }),
  route({
    method: "POST",
    path: "/pk/rooms/:id/kick",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ userId: z.string().uuid() }));
      const room = (await db.select().from(pkRooms).where(and(eq(pkRooms.id, ctx.params.id), eq(pkRooms.hostId, user.userId))).limit(1))[0];
      if (!room || !room.matchId) throw notFound("找不到你建立的 PK 房間");
      if (body.userId === user.userId) throw badRequest("房主不能踢出自己");
      const match = (await db.select().from(pkMatches).where(eq(pkMatches.id, room.matchId)).limit(1))[0];
      if (!match || ["completed", "cancelled"].includes(match.status)) throw conflict("這個房間已經結束");
      const removed = await db.update(pkMatchPlayers).set({ role: "spectator", connectionState: "disconnected", finishedAt: new Date() }).where(and(eq(pkMatchPlayers.matchId, room.matchId), eq(pkMatchPlayers.userId, body.userId), eq(pkMatchPlayers.role, "player"))).returning({ id: pkMatchPlayers.id });
      if (!removed[0]) throw notFound("找不到這位房間成員");
      await emitMatchEvent(room.matchId, "player_kicked", user.userId, { userId: body.userId, roomId: room.id });
      return { kicked: true, userId: body.userId };
    },
  }),
  route({
    method: "POST",
    path: "/pk/rooms/join",
    auth: "user",
    rate: { limit: 30, windowSec: 3600, key: "pk-room-join" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ roomCode: z.string().max(20).optional(), shareToken: z.string().max(120).optional(), password: z.string().max(80).default("") }));
      if (!body.roomCode && !body.shareToken) throw badRequest("請輸入房間碼或分享連結");
      const room = (await db.select().from(pkRooms).where(body.shareToken ? eq(pkRooms.shareToken, body.shareToken) : eq(pkRooms.roomCode, body.roomCode!.toUpperCase())).limit(1))[0];
      if (!room || !room.matchId) throw notFound("找不到這個 PK 房間");
      if (room.passwordHash && sha256(body.password) !== room.passwordHash) throw forbidden("房間密碼不正確");
      const match = (await db.select().from(pkMatches).where(eq(pkMatches.id, room.matchId)).limit(1))[0];
      if (!match) throw notFound("找不到對應賽場");
      const lateJoinAllowed = room.status === "started" && match.allowLateJoin && ["countdown", "in_progress"].includes(match.status);
      if (room.status !== "waiting" && !lateJoinAllowed) throw conflict("這個房間目前已經開始或關閉");
      const current = await db.select({ count: sql<number>`count(*)::int` }).from(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, room.matchId), eq(pkMatchPlayers.role, "player")));
      if (Number(current[0]?.count ?? 0) >= room.maxPlayers) throw conflict("房間人數已滿");
      const existing = await getPlayer(match.id, user.userId);
      if (!existing) await db.insert(pkMatchPlayers).values({ matchId: match.id, userId: user.userId, optionOrders: await questionOrders(db, match.id, user.userId), currentQuestionStartedAt: match.status === "in_progress" ? new Date() : null }).onConflictDoNothing();
      await emitMatchEvent(match.id, "player_joined", user.userId, { playerCount: Number(current[0]?.count ?? 0) + (existing ? 0 : 1) });
      return { matchId: match.id, room: { ...room, passwordHash: undefined }, joined: !existing };
    },
  }),
  route({
    method: "GET",
    path: "/pk/rooms/share/:token",
    auth: "user",
    handler: async (ctx) => {
      const room = (await db.select({ id: pkRooms.id, name: pkRooms.name, roomCode: pkRooms.roomCode, shareToken: pkRooms.shareToken, visibility: pkRooms.visibility, maxPlayers: pkRooms.maxPlayers, mode: pkRooms.mode, teamMode: pkRooms.teamMode, status: pkRooms.status, matchId: pkRooms.matchId, requiresPassword: sql<boolean>`${pkRooms.passwordHash} <> ''` }).from(pkRooms).where(eq(pkRooms.shareToken, ctx.params.token)).limit(1))[0];
      if (!room) throw notFound("找不到 PK 分享連結");
      return { room };
    },
  }),
  route({
    method: "GET",
    path: "/pk/matches/:id",
    auth: "user",
    handler: async (ctx) => matchPayload(ctx.params.id, ctx.requireUser().userId),
  }),
  route({
    method: "GET",
    path: "/pk/matches/:id/events",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await accessMatch(ctx.params.id, user.userId);
      const lastEventId = Number(ctx.req.headers.get("last-event-id") ?? "0");
      const replay = await db.select({ eventType: pkMatchEvents.eventType, payload: pkMatchEvents.payload, sequence: pkMatchEvents.sequence }).from(pkMatchEvents).where(and(eq(pkMatchEvents.matchId, ctx.params.id), sql`${pkMatchEvents.sequence} > ${Number.isFinite(lastEventId) ? lastEventId : 0}`)).orderBy(asc(pkMatchEvents.sequence)).limit(100);
      return sseResponse(ctx.params.id, ctx.req.signal, replay.map((event) => ({ type: event.eventType, payload: event.payload, sequence: event.sequence })));
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/start",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const access = await accessMatch(ctx.params.id, user.userId);
      if (access.match.ownerId !== user.userId) throw forbidden("只有房主可以開始 PK");
      if (!["waiting", "matching"].includes(access.match.status)) throw conflict("這場 PK 目前不能開始");
      const count = await db.select({ count: sql<number>`count(*)::int` }).from(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), eq(pkMatchPlayers.role, "player")));
      if (Number(count[0]?.count ?? 0) < 2) throw badRequest("至少需要 2 位真實玩家才能開始，系統不會建立假玩家");
      const startsAt = new Date(Date.now() + 3_000);
      const updated = await db.update(pkMatches).set({ status: "countdown", startsAt, updatedAt: new Date() }).where(and(eq(pkMatches.id, ctx.params.id), sql`${pkMatches.status} in ('waiting', 'matching')`)).returning();
      if (!updated[0]) throw conflict("另一位玩家已經改變了賽場狀態");
      await db.update(pkRooms).set({ status: "started", startsAt, updatedAt: new Date() }).where(eq(pkRooms.matchId, ctx.params.id));
      await emitMatchEvent(ctx.params.id, "countdown_started", user.userId, { startsAt: startsAt.toISOString() });
      return { match: updated[0] };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/heartbeat",
    auth: "user",
    rate: { limit: 8, windowSec: 60, key: "pk-match-heartbeat" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await accessMatch(ctx.params.id, user.userId);
      const now = new Date();
      await db.update(pkMatchPlayers).set({ connectionState: "connected", lastHeartbeatAt: now }).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), eq(pkMatchPlayers.userId, user.userId)));
      return { connected: true, at: now };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/reconnect",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ reconnectToken: z.string().min(16).max(200) }));
      const access = await accessMatch(ctx.params.id, user.userId);
      if (!access.player.reconnectTokenHash || access.player.reconnectTokenHash !== sha256(body.reconnectToken) || !access.player.reconnectExpiresAt || access.player.reconnectExpiresAt < new Date()) throw forbidden("重連憑證已失效，請重新登入後加入賽場");
      const now = new Date();
      await db.update(pkMatchPlayers).set({ connectionState: "connected", lastHeartbeatAt: now }).where(eq(pkMatchPlayers.id, access.player.id));
      await emitMatchEvent(ctx.params.id, "player_reconnected", user.userId, { userId: user.userId });
      return { reconnected: true, at: now, match: await matchPayload(ctx.params.id, user.userId) };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/leave",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const access = await accessMatch(ctx.params.id, user.userId);
      if (["completed", "cancelled"].includes(access.match.status)) return { left: true };
      if (["waiting", "matching"].includes(access.match.status)) await db.delete(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), eq(pkMatchPlayers.userId, user.userId)));
      else await db.update(pkMatchPlayers).set({ connectionState: "disconnected", lastHeartbeatAt: new Date() }).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), eq(pkMatchPlayers.userId, user.userId)));
      await emitMatchEvent(ctx.params.id, "player_left", user.userId, { userId: user.userId });
      return { left: true };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/answer",
    auth: "user",
    rate: { limit: 240, windowSec: 3600, key: "pk-answer" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ questionId: z.string().uuid(), selectedOption: z.string().min(1).max(500), responseMs: z.number().int().min(0).max(120_000), idempotencyKey: z.string().min(8).max(160) }));
      const access = await accessMatch(ctx.params.id, user.userId);
      if (access.match.status !== "in_progress") throw conflict(access.match.status === "countdown" ? "倒數尚未結束，請等 GO 後作答" : "這場 PK 目前不在作答狀態");
      const question = (await db.select().from(pkMatchQuestions).where(and(eq(pkMatchQuestions.id, body.questionId), eq(pkMatchQuestions.matchId, ctx.params.id))).limit(1))[0];
      if (!question) throw badRequest("題目不屬於這場 PK");
      const previousAnswers = await db.select({ id: pkPlayerAnswers.id }).from(pkPlayerAnswers).where(and(eq(pkPlayerAnswers.matchId, ctx.params.id), eq(pkPlayerAnswers.userId, user.userId)));
      if (previousAnswers.length !== question.orderIndex) throw conflict("請依照題目順序作答");
      const existing = (await db.select().from(pkPlayerAnswers).where(and(eq(pkPlayerAnswers.idempotencyKey, body.idempotencyKey), eq(pkPlayerAnswers.matchId, ctx.params.id), eq(pkPlayerAnswers.userId, user.userId))).limit(1))[0];
      if (existing) return { accepted: false, replay: true, isCorrect: existing.isCorrect, scoreAwarded: existing.scoreAwarded, combo: existing.comboAfter, score: access.player.score };
      const serverElapsedMs = access.player.currentQuestionStartedAt ? Math.max(0, Date.now() - access.player.currentQuestionStartedAt.getTime()) : access.match.questionTimeSec * 1000;
      const withinTime = serverElapsedMs <= access.match.questionTimeSec * 1000 + 1_000;
      const skipped = body.selectedOption === "__SKIPPED__";
      const isCorrect = !skipped && withinTime && normalizePkText(body.selectedOption) === normalizePkText(question.canonicalAnswer);
      const result = skipped ? { points: 0, combo: 0 } : calculatePkScore({ correct: isCorrect, elapsedMs: serverElapsedMs, comboBefore: access.player.combo, questionTimeSec: access.match.questionTimeSec });
      const answerRows = await db.insert(pkPlayerAnswers).values({ matchId: ctx.params.id, playerId: access.player.id, questionId: question.id, userId: user.userId, selectedOption: body.selectedOption, responseMs: serverElapsedMs, isCorrect, scoreAwarded: result.points, comboAfter: result.combo, idempotencyKey: body.idempotencyKey }).onConflictDoNothing().returning();
      if (!answerRows[0]) return { accepted: false, replay: true, isCorrect: false, scoreAwarded: 0, combo: access.player.combo, score: access.player.score };
      if (question.sourceQuestionId) await recordQuestionAnswer(question.sourceQuestionId, isCorrect, serverElapsedMs);
      const nextQuestionStartedAt = new Date();
      const updated = (await db.update(pkMatchPlayers).set({ score: sql`${pkMatchPlayers.score} + ${result.points}`, combo: result.combo, maxCombo: sql`greatest(${pkMatchPlayers.maxCombo}, ${result.combo})`, correctCount: sql`${pkMatchPlayers.correctCount} + ${isCorrect ? 1 : 0}`, answeredCount: sql`${pkMatchPlayers.answeredCount} + 1`, totalResponseMs: sql`${pkMatchPlayers.totalResponseMs} + ${serverElapsedMs}`, fastestResponseMs: access.player.fastestResponseMs === null ? serverElapsedMs : sql`least(${pkMatchPlayers.fastestResponseMs}, ${serverElapsedMs})`, lastHeartbeatAt: nextQuestionStartedAt, currentQuestionStartedAt: nextQuestionStartedAt }).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), eq(pkMatchPlayers.userId, user.userId))).returning())[0];
      if (!updated) throw conflict("玩家狀態已改變，請重新連線");
      await db.insert(pkMatchScores).values({ matchId: ctx.params.id, userId: user.userId, score: updated.score, rank: updated.rank ?? 0, combo: updated.combo, correctCount: updated.correctCount, answeredCount: updated.answeredCount }).onConflictDoUpdate({ target: [pkMatchScores.matchId, pkMatchScores.userId], set: { score: updated.score, combo: updated.combo, correctCount: updated.correctCount, answeredCount: updated.answeredCount, updatedAt: new Date() } });
      if (body.responseMs < 250) await emitMatchEvent(ctx.params.id, "anomaly_detected", user.userId, { kind: "very_fast_answer", responseMs: body.responseMs, questionId: question.id });
      await emitMatchEvent(ctx.params.id, "answer_submitted", user.userId, { userId: user.userId, score: updated.score, combo: updated.combo, answeredCount: updated.answeredCount });
      const totalPlayers = await db.select({ count: sql<number>`count(*)::int` }).from(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), inArray(pkMatchPlayers.role, ["player", "bot"])));
      const completedPlayers = await db.select({ count: sql<number>`count(*)::int` }).from(pkMatchPlayers).where(and(eq(pkMatchPlayers.matchId, ctx.params.id), inArray(pkMatchPlayers.role, ["player", "bot"]), gte(pkMatchPlayers.answeredCount, access.match.questionCount)));
      if (Number(totalPlayers[0]?.count ?? 0) > 0 && Number(totalPlayers[0]?.count ?? 0) === Number(completedPlayers[0]?.count ?? 0)) await finishPkMatch(ctx.params.id);
      return { accepted: true, replay: false, isCorrect, scoreAwarded: result.points, combo: result.combo, score: updated.score, serverResponseMs: serverElapsedMs, finished: Boolean((await db.select({ status: pkMatches.status }).from(pkMatches).where(eq(pkMatches.id, ctx.params.id)).limit(1))[0]?.status === "completed") };
    },
  }),
  route({
    method: "POST",
    path: "/pk/matches/:id/review",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await accessMatch(ctx.params.id, user.userId);
      const body = await ctx.json(z.object({ action: z.enum(["review", "vocabulary"]), questionIds: z.array(z.string().uuid()).min(1).max(50), folderId: z.string().uuid().nullable().optional(), newFolderName: z.string().max(80).optional() }));
      const rows = await db.select({ answer: pkPlayerAnswers, question: pkMatchQuestions }).from(pkPlayerAnswers).innerJoin(pkMatchQuestions, eq(pkMatchQuestions.id, pkPlayerAnswers.questionId)).where(and(eq(pkPlayerAnswers.matchId, ctx.params.id), eq(pkPlayerAnswers.userId, user.userId), eq(pkPlayerAnswers.isCorrect, false), inArray(pkPlayerAnswers.questionId, body.questionIds)));
      if (!rows.length) return { added: 0, skipped: body.questionIds.length };
      let folderId = body.folderId ?? null;
      if (folderId) {
        const folder = (await db.select({ id: vocabularyFolders.id }).from(vocabularyFolders).where(and(eq(vocabularyFolders.id, folderId), eq(vocabularyFolders.userId, user.userId))).limit(1))[0];
        if (!folder) throw forbidden("這個單字資料夾不屬於你");
      }
      if (body.action === "vocabulary" && !folderId) {
        const folder = await db.insert(vocabularyFolders).values({ userId: user.userId, name: body.newFolderName?.trim() || "PK 錯題" }).onConflictDoNothing().returning({ id: vocabularyFolders.id });
        folderId = folder[0]?.id ?? (await db.select({ id: vocabularyFolders.id }).from(vocabularyFolders).where(and(eq(vocabularyFolders.userId, user.userId), eq(vocabularyFolders.name, body.newFolderName?.trim() || "PK 錯題"))).limit(1))[0]?.id ?? null;
      }
      let added = 0;
      for (const row of rows) {
        if (body.action === "review") {
          const wrong = await addWrongForAnswer(user.userId, row.question);
          if (wrong) added += 1;
          continue;
        }
        const word = (await db.select().from(dailyWords).where(ilike(dailyWords.word, row.question.canonicalAnswer)).limit(1))[0];
        if (!word) continue;
        const vocabulary = await db.insert(userVocabularies).values({ userId: user.userId, word: word.word, normalizedWord: normalizePkText(word.word), partOfSpeech: word.partOfSpeech, meaning: word.meaning, example: word.example, exampleZh: word.exampleZh }).onConflictDoNothing().returning({ id: userVocabularies.id });
        const vocabularyId = vocabulary[0]?.id ?? (await db.select({ id: userVocabularies.id }).from(userVocabularies).where(and(eq(userVocabularies.userId, user.userId), eq(userVocabularies.normalizedWord, normalizePkText(word.word)))).limit(1))[0]?.id;
        if (vocabularyId && folderId) await db.insert(vocabularyFolderItems).values({ folderId, vocabularyId }).onConflictDoNothing();
        if (vocabularyId) added += 1;
      }
      await db.update(pkRewards).set({ vocabularyAdded: sql`${pkRewards.vocabularyAdded} + ${added}` }).where(and(eq(pkRewards.matchId, ctx.params.id), eq(pkRewards.userId, user.userId)));
      return { added, skipped: Math.max(0, rows.length - added), folderId };
    },
  }),
  route({
    method: "GET",
    path: "/pk/activities",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const now = new Date();
      const activities = await db.select().from(pkActivities).where(and(eq(pkActivities.status, "published"), lte(pkActivities.startsAt, now), gte(pkActivities.endsAt, now))).orderBy(asc(pkActivities.endsAt)).limit(20);
      const joined = activities.length ? await db.select().from(pkActivityParticipants).where(and(eq(pkActivityParticipants.userId, user.userId), inArray(pkActivityParticipants.activityId, activities.map((activity) => activity.id)))) : [];
      return { activities: activities.map((activity) => ({ ...activity, participation: joined.find((row) => row.activityId === activity.id) ?? null })) };
    },
  }),
];
