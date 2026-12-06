/* ----------------------------------------------------------- ONLINE PK */

import { sql } from "drizzle-orm";
import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  jsonb,
  uuid,
  real,
  index,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { questionBanks, questions } from "./quiz";

/** Online PK domain: volatile match state is kept separate from async challenges. */
export const pkRooms = pgTable(
  "pk_rooms",
  {
    id: id(),
    // The reverse FK is added by the migration after both tables exist.
    matchId: uuid("match_id"),
    roomCode: text("room_code").notNull(),
    shareToken: text("share_token").notNull(),
    name: text("name").notNull(),
    visibility: text("visibility").notNull().default("public"),
    passwordHash: text("password_hash").notNull().default(""),
    maxPlayers: integer("max_players").notNull().default(2),
    mode: text("mode").notNull().default("1v1"),
    teamMode: text("team_mode").notNull().default("solo"),
    allowLateJoin: boolean("allow_late_join").notNull().default(false),
    allowSpectators: boolean("allow_spectators").notNull().default(false),
    showRanking: boolean("show_ranking").notNull().default(true),
    hostId: uuid("host_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("waiting"),
    startsAt: timestamp("starts_at", { withTimezone: true }),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_rooms_code_uq").on(t.roomCode), uniqueIndex("pk_rooms_share_uq").on(t.shareToken), index("pk_rooms_status_idx").on(t.status, t.createdAt), index("pk_rooms_host_idx").on(t.hostId)],
);

export const pkMatches = pgTable(
  "pk_matches",
  {
    id: id(),
    roomId: uuid("room_id").references(() => pkRooms.id, { onDelete: "set null" }),
    ownerId: uuid("owner_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("waiting"),
    mode: text("mode").notNull().default("1v1"),
    teamMode: text("team_mode").notNull().default("solo"),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "restrict" }),
    sourceType: text("source_type").notNull().default("bank"), // bank | vocabulary | folder | material
    sourceId: uuid("source_id"),
    subject: text("subject").notNull().default("英文"),
    grade: text("grade").notNull().default(""),
    unit: text("unit").notNull().default(""),
    difficulty: text("difficulty").notNull().default("normal"),
    questionCount: integer("question_count").notNull().default(10),
    questionTimeSec: integer("question_time_sec").notNull().default(30),
    currentQuestion: integer("current_question").notNull().default(0),
    allowLateJoin: boolean("allow_late_join").notNull().default(false),
    allowSpectators: boolean("allow_spectators").notNull().default(false),
    showRanking: boolean("show_ranking").notNull().default(true),
    startsAt: timestamp("starts_at", { withTimezone: true }),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    eventSeq: integer("event_seq").notNull().default(0),
    rewardNova: integer("reward_nova").notNull().default(20),
    rewardXp: integer("reward_xp").notNull().default(40),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("pk_matches_status_idx").on(t.status, t.createdAt), index("pk_matches_owner_idx").on(t.ownerId, t.createdAt), index("pk_matches_live_idx").on(t.status, t.startsAt), index("pk_matches_source_idx").on(t.sourceType, t.sourceId)],
);

export const pkBotProfiles = pgTable(
  "pk_bot_profiles",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    botKey: text("bot_key").notNull(),
    displayName: text("display_name").notNull(),
    avatarUrl: text("avatar_url").notNull().default(""),
    avatarSeed: text("avatar_seed").notNull().default("nova-bot"),
    personality: text("personality").notNull().default("friendly"),
    gradeLevels: jsonb("grade_levels").$type<string[]>().notNull().default([]),
    subjectPreferences: jsonb("subject_preferences").$type<string[]>().notNull().default([]),
    difficulty: text("difficulty").notNull().default("normal"),
    accuracy: real("accuracy").notNull().default(0.72),
    responseMinMs: integer("response_min_ms").notNull().default(850),
    responseMaxMs: integer("response_max_ms").notNull().default(3200),
    questionPreferences: jsonb("question_preferences").$type<Record<string, unknown>>().notNull().default({}),
    winRate: real("win_rate").notNull().default(0),
    botLevel: integer("bot_level").notNull().default(1),
    botXp: integer("bot_xp").notNull().default(0),
    enabled: boolean("enabled").notNull().default(true),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_bot_profiles_key_uq").on(t.botKey), uniqueIndex("pk_bot_profiles_user_uq").on(t.userId), index("pk_bot_profiles_active_idx").on(t.enabled, t.difficulty)],
);

export const pkTeams = pgTable(
  "pk_teams",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    name: text("name").notNull(),
    color: text("color").notNull().default("#37d3ff"),
    score: integer("score").notNull().default(0),
    rank: integer("rank"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_teams_match_name_uq").on(t.matchId, t.name), index("pk_teams_match_idx").on(t.matchId)],
);

export const pkMatchPlayers = pgTable(
  "pk_match_players",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "cascade" }),
    botProfileId: uuid("bot_profile_id").references(() => pkBotProfiles.id, { onDelete: "set null" }),
    teamId: uuid("team_id").references(() => pkTeams.id, { onDelete: "set null" }),
    role: text("role").notNull().default("player"),
    connectionState: text("connection_state").notNull().default("connected"),
    reconnectTokenHash: text("reconnect_token_hash"),
    reconnectExpiresAt: timestamp("reconnect_expires_at", { withTimezone: true }),
    optionOrders: jsonb("option_orders").$type<Record<string, string[]>>().notNull().default({}),
    score: integer("score").notNull().default(0),
    combo: integer("combo").notNull().default(0),
    maxCombo: integer("max_combo").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    answeredCount: integer("answered_count").notNull().default(0),
    totalResponseMs: integer("total_response_ms").notNull().default(0),
    fastestResponseMs: integer("fastest_response_ms"),
    rank: integer("rank"),
    joinedAt: created(),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    currentQuestionStartedAt: timestamp("current_question_started_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_match_players_uq").on(t.matchId, t.userId, t.role), uniqueIndex("pk_match_players_bot_profile_uq").on(t.matchId, t.botProfileId).where(sql`${t.botProfileId} IS NOT NULL`), index("pk_match_players_match_idx").on(t.matchId, t.score), index("pk_match_players_presence_idx").on(t.userId, t.connectionState)],
);

export const pkBotSessions = pgTable(
  "pk_bot_sessions",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    playerId: uuid("player_id").notNull().references(() => pkMatchPlayers.id, { onDelete: "cascade" }),
    botProfileId: uuid("bot_profile_id").notNull().references(() => pkBotProfiles.id, { onDelete: "cascade" }),
    state: text("state").notNull().default("active"), // active | finished | cancelled
    lastQuestionIndex: integer("last_question_index").notNull().default(-1),
    lastActionAt: timestamp("last_action_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_bot_sessions_match_profile_uq").on(t.matchId, t.botProfileId), uniqueIndex("pk_bot_sessions_player_uq").on(t.playerId), index("pk_bot_sessions_state_idx").on(t.state, t.updatedAt)],
);

export const pkBotJobs = pgTable(
  "pk_bot_jobs",
  {
    id: id(),
    sessionId: uuid("session_id").notNull().references(() => pkBotSessions.id, { onDelete: "cascade" }),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    questionIndex: integer("question_index").notNull(),
    questionId: uuid("question_id"),
    status: text("status").notNull().default("queued"), // queued | running | completed | failed | cancelled
    availableAt: timestamp("available_at", { withTimezone: true }).notNull().defaultNow(),
    attempts: integer("attempts").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_bot_jobs_idem_uq").on(t.idempotencyKey), index("pk_bot_jobs_due_idx").on(t.status, t.availableAt), index("pk_bot_jobs_match_idx").on(t.matchId, t.questionIndex)],
);

export const pkMatchQuestions = pgTable(
  "pk_match_questions",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    sourceQuestionId: uuid("source_question_id").references(() => questions.id, { onDelete: "set null" }),
    orderIndex: integer("order_index").notNull(),
    type: text("type").notNull().default("single"),
    stem: text("stem").notNull(),
    canonicalOptions: jsonb("canonical_options").$type<string[]>().notNull().default([]),
    canonicalAnswer: text("canonical_answer").notNull(),
    explanation: text("explanation").notNull().default(""),
    sourceLabel: text("source_label").notNull().default(""),
    unit: text("unit").notNull().default(""),
    fingerprint: text("fingerprint").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_match_questions_order_uq").on(t.matchId, t.orderIndex), uniqueIndex("pk_match_questions_fingerprint_uq").on(t.matchId, t.fingerprint), index("pk_match_questions_match_idx").on(t.matchId, t.orderIndex)],
);

export const pkPlayerAnswers = pgTable(
  "pk_player_answers",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    playerId: uuid("player_id").references(() => pkMatchPlayers.id, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => pkMatchQuestions.id, { onDelete: "cascade" }),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "cascade" }),
    selectedOption: text("selected_option").notNull(),
    responseMs: integer("response_ms").notNull().default(0),
    isCorrect: boolean("is_correct").notNull().default(false),
    scoreAwarded: integer("score_awarded").notNull().default(0),
    comboAfter: integer("combo_after").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    answeredAt: timestamp("answered_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("pk_player_answers_once_uq").on(t.matchId, t.questionId, t.userId), uniqueIndex("pk_player_answers_player_once_uq").on(t.matchId, t.questionId, t.playerId).where(sql`${t.playerId} IS NOT NULL`), uniqueIndex("pk_player_answers_idem_uq").on(t.idempotencyKey), index("pk_player_answers_match_idx").on(t.matchId, t.answeredAt)],
);

export const pkMatchScores = pgTable(
  "pk_match_scores",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    score: integer("score").notNull().default(0),
    rank: integer("rank").notNull().default(0),
    combo: integer("combo").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    answeredCount: integer("answered_count").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_match_scores_uq").on(t.matchId, t.userId), index("pk_match_scores_rank_idx").on(t.matchId, t.rank)],
);

export const pkMatchEvents = pgTable(
  "pk_match_events",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    sequence: integer("sequence").notNull(),
    eventType: text("event_type").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_match_events_seq_uq").on(t.matchId, t.sequence), index("pk_match_events_match_idx").on(t.matchId, t.createdAt)],
);

export const pkMatchmakingQueue = pgTable(
  "pk_matchmaking_queue",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    matchType: text("match_type").notNull().default("1v1"),
    subject: text("subject").notNull().default("英文"),
    grade: text("grade").notNull().default(""),
    unit: text("unit").notNull().default(""),
    difficulty: text("difficulty").notNull().default("normal"),
    rating: integer("rating").notNull().default(1000),
    questionCount: integer("question_count").notNull().default(10),
    questionTimeSec: integer("question_time_sec").notNull().default(30),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "restrict" }),
    matchId: uuid("match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    idempotencyKey: text("idempotency_key").notNull().default(sql`gen_random_uuid()::text`),
    status: text("status").notNull().default("waiting"),
    options: jsonb("options").$type<Record<string, unknown>>().notNull().default({}),
    joinedAt: timestamp("joined_at", { withTimezone: true }).notNull().defaultNow(),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  },
  (t) => [uniqueIndex("pk_matchmaking_user_active_uq").on(t.userId).where(sql`${t.status} IN ('waiting', 'matching')`), uniqueIndex("pk_matchmaking_idempotency_uq").on(t.userId, t.idempotencyKey), index("pk_matchmaking_waiting_idx").on(t.status, t.matchType, t.subject, t.difficulty, t.joinedAt), index("pk_matchmaking_match_idx").on(t.matchId)],
);

export const pkPlayerRatings = pgTable(
  "pk_player_ratings",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    rating: integer("rating").notNull().default(1000),
    realMatches: integer("real_matches").notNull().default(0),
    realWins: integer("real_wins").notNull().default(0),
    realDraws: integer("real_draws").notNull().default(0),
    realLosses: integer("real_losses").notNull().default(0),
    updatedAt: updated(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_player_ratings_user_uq").on(t.userId), index("pk_player_ratings_rank_idx").on(t.rating, t.updatedAt)],
);

export const pkPresence = pgTable(
  "pk_presence",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    sessionKey: text("session_key").notNull(),
    state: text("state").notNull().default("online"),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    currentMatchId: uuid("current_match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    currentRoomId: uuid("current_room_id").references(() => pkRooms.id, { onDelete: "set null" }),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_presence_user_session_uq").on(t.userId, t.sessionKey), index("pk_presence_expiry_idx").on(t.expiresAt), index("pk_presence_match_idx").on(t.currentMatchId, t.state)],
);

export const pkActivities = pgTable(
  "pk_activities",
  {
    id: id(),
    name: text("name").notNull(),
    cover: text("cover").notNull().default("⚔️"),
    subject: text("subject").notNull().default("英文"),
    scope: text("scope").notNull().default(""),
    description: text("description").notNull().default(""),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull(),
    endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
    questionCount: integer("question_count").notNull().default(10),
    difficulty: text("difficulty").notNull().default("normal"),
    eligibility: jsonb("eligibility").$type<Record<string, unknown>>().notNull().default({}),
    rewardNova: integer("reward_nova").notNull().default(50),
    rewardXp: integer("reward_xp").notNull().default(100),
    status: text("status").notNull().default("draft"),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("pk_activities_status_idx").on(t.status, t.startsAt, t.endsAt)],
);

export const pkActivityParticipants = pgTable(
  "pk_activity_participants",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => pkActivities.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    progress: integer("progress").notNull().default(0),
    score: integer("score").notNull().default(0),
    rank: integer("rank"),
    joinedAt: created(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_activity_participants_uq").on(t.activityId, t.userId), index("pk_activity_participants_rank_idx").on(t.activityId, t.rank)],
);

export const pkRewards = pgTable(
  "pk_rewards",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    nova: integer("nova").notNull().default(0),
    xp: integer("xp").notNull().default(0),
    wrongQuestionCount: integer("wrong_question_count").notNull().default(0),
    vocabularyAdded: integer("vocabulary_added").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("pk_rewards_match_user_uq").on(t.matchId, t.userId), uniqueIndex("pk_rewards_idem_uq").on(t.idempotencyKey)],
);

export const pkAuditLogs = pgTable(
  "pk_audit_logs",
  {
    id: id(),
    adminUserId: uuid("admin_user_id").notNull().references(() => users.userId, { onDelete: "restrict" }),
    matchId: uuid("match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    targetUserId: uuid("target_user_id").references(() => users.userId, { onDelete: "set null" }),
    action: text("action").notNull(),
    reason: text("reason").notNull().default(""),
    before: jsonb("before").$type<Record<string, unknown> | null>(),
    after: jsonb("after").$type<Record<string, unknown> | null>(),
    createdAt: created(),
  },
  (t) => [index("pk_audit_logs_match_idx").on(t.matchId, t.createdAt), index("pk_audit_logs_admin_idx").on(t.adminUserId, t.createdAt)],
);
