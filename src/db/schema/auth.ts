/* ------------------------------------------------------------------ AUTH */

import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  jsonb,
  uuid,
  index,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";

export const users = pgTable(
  "users",
  {
    userId: id(),
    novaId: text("nova_id").notNull(),
    email: text("email").notNull(),
    emailVerifiedAt: timestamp("email_verified_at", { withTimezone: true }),
    passwordHash: text("password_hash").notNull(),
    displayName: text("display_name").notNull(),
    nameModerationStatus: text("name_moderation_status").notNull().default("clear"), // clear | warned | blocked
    nameModerationReason: text("name_moderation_reason").notNull().default(""),
    nameLastCheckedAt: timestamp("name_last_checked_at", { withTimezone: true }),
    nameWarningCount: integer("name_warning_count").notNull().default(0),
    role: text("role").notNull().default("student"), // student | tester | admin | owner
    status: text("status").notNull().default("active"), // active | blocked
    isSystem: boolean("is_system").notNull().default(false),
    blockedReason: text("blocked_reason").notNull().default(""),
    contentWarningCount: integer("content_warning_count").notNull().default(0),
    contentLastWarningAt: timestamp("content_last_warning_at", { withTimezone: true }),
    deletedReason: text("deleted_reason").notNull().default(""),
    deletedAt: timestamp("deleted_at", { withTimezone: true }),
    blockedAt: timestamp("blocked_at", { withTimezone: true }),
    blockedUntil: timestamp("blocked_until", { withTimezone: true }),
    avatarSeed: text("avatar_seed").notNull().default("nova"),
    bio: text("bio").notNull().default(""),
    onboarded: boolean("onboarded").notNull().default(false),
    lastLoginAt: timestamp("last_login_at", { withTimezone: true }),
    lastSeenAt: timestamp("last_seen_at", { withTimezone: true }),
    inactiveReminderCount: integer("inactive_reminder_count").notNull().default(0),
    inactiveFirstNotifiedAt: timestamp("inactive_first_notified_at", { withTimezone: true }),
    inactiveSecondNotifiedAt: timestamp("inactive_second_notified_at", { withTimezone: true }),
    deletionScheduledAt: timestamp("deletion_scheduled_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("users_nova_id_uq").on(t.novaId),
    uniqueIndex("users_email_uq").on(t.email),
    index("users_role_idx").on(t.role),
  ],
);

/**
 * Registration is pending until the 6-digit email code is entered.
 * No real user/session/rewards exist before verification succeeds.
 * Only a salted hash of the code is stored; never the plaintext code.
 */
export const pendingEmailRegistrations = pgTable(
  "pending_email_registrations",
  {
    id: id(),
    email: text("email").notNull(),
    canonicalEmail: text("canonical_email").notNull(),
    passwordHash: text("password_hash").notNull(),
    displayName: text("display_name").notNull(),
    termsVersion: text("terms_version").notNull(),
    testerSignup: boolean("tester_signup").notNull().default(false),
    referralCode: text("referral_code"),
    codeSalt: text("code_salt").notNull(),
    codeHash: text("code_hash").notNull(),
    codeExpiresAt: timestamp("code_expires_at", { withTimezone: true }).notNull(),
    attempts: integer("attempts").notNull().default(0),
    sendCount: integer("send_count").notNull().default(0),
    sendWindowStartedAt: timestamp("send_window_started_at", { withTimezone: true }),
    lastSentAt: timestamp("last_sent_at", { withTimezone: true }),
    lastSendStatus: text("last_send_status").notNull().default("pending"),
    lastSendErrorCode: text("last_send_error_code"),
    reminderCount: integer("reminder_count").notNull().default(0),
    lastRemindedAt: timestamp("last_reminded_at", { withTimezone: true }),
    ip: text("ip").notNull().default(""),
    userAgent: text("user_agent").notNull().default(""),
    pendingExpiresAt: timestamp("pending_expires_at", { withTimezone: true }).notNull(),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("pending_email_registrations_email_uq").on(t.email),
    uniqueIndex("pending_email_registrations_canonical_uq").on(t.canonicalEmail),
    index("pending_email_registrations_expires_idx").on(t.pendingExpiresAt),
  ],
);

export const deletedAccounts = pgTable(
  "deleted_accounts",
  {
    id: id(),
    identifierType: text("identifier_type").notNull(),
    identifier: text("identifier").notNull(),
    reason: text("reason").notNull(),
    deletedAt: timestamp("deleted_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("deleted_accounts_identifier_uq").on(t.identifierType, t.identifier), index("deleted_accounts_deleted_idx").on(t.deletedAt)],
);

export const sessions = pgTable(
  "sessions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    userAgent: text("user_agent").notNull().default(""),
    ip: text("ip").notNull().default(""),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    rotatedAt: timestamp("rotated_at", { withTimezone: true }).notNull().defaultNow(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("sessions_token_uq").on(t.tokenHash), index("sessions_user_idx").on(t.userId)],
);

export const analyticsEvents = pgTable(
  "analytics_events",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    sessionKey: text("session_key").notNull().default(""),
    eventName: text("event_name").notNull(),
    route: text("route").notNull().default(""),
    durationMs: integer("duration_ms"),
    metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
    occurredAt: timestamp("occurred_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [index("analytics_event_time_idx").on(t.occurredAt), index("analytics_event_name_idx").on(t.eventName, t.occurredAt), index("analytics_event_user_idx").on(t.userId, t.occurredAt), index("analytics_event_session_idx").on(t.sessionKey, t.occurredAt)],
);

export const passwordResetTokens = pgTable(
  "password_reset_tokens",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    usedAt: timestamp("used_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("prt_token_uq").on(t.tokenHash), index("prt_user_idx").on(t.userId)],
);

/**
 * Short in-app password-reset codes. Email contains both a link and a
 * 6-digit code; the code lets an installed PWA finish reset without a
 * browser hop (especially iOS, where mail links open Safari and storage is
 * separate). Only a salted HMAC of the code is stored.
 */
export const passwordResetCodes = pgTable(
  "password_reset_codes",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    codeSalt: text("code_salt").notNull(),
    codeHash: text("code_hash").notNull(),
    attempts: integer("attempts").notNull().default(0),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    usedAt: timestamp("used_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [index("prc_user_idx").on(t.userId, t.createdAt), index("prc_expires_idx").on(t.expiresAt)],
);

export const userSettings = pgTable("user_settings", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  schoolLevel: text("school_level").notNull().default("junior"), // junior | senior
  schoolName: text("school_name").notNull().default(""),
  grade: integer("grade").notNull().default(1),
  preferredName: text("preferred_name").notNull().default(""),
  learningStyle: text("learning_style").notNull().default(""),
  explanationPreference: text("explanation_preference").notNull().default("simple_then_deep"),
  proactiveAiReminders: boolean("proactive_ai_reminders").notNull().default(true),
  dailyGoalMinutes: integer("daily_goal_minutes").notNull().default(45),
  favoriteSubjects: jsonb("favorite_subjects").$type<string[]>().notNull().default([]),
  englishLevel: text("english_level").notNull().default("A2"),
  dailyWordCount: integer("daily_word_count").notNull().default(10),
  reminderTime: text("reminder_time").notNull().default("20:00"),
  aiReminderFrequency: text("ai_reminder_frequency").notNull().default("normal"),
  theme: text("theme").notNull().default("dark"),
  reducedMotion: boolean("reduced_motion").notNull().default(false),
  updatedAt: updated(),
});
