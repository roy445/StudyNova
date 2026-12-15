/* ----------------------------------------------- COMMUNICATION AUDIT */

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
import { id, created } from "./helpers";
import { users } from "./auth";
import { challenges } from "./social";

export const linkGenerationLogs = pgTable(
  "link_generation_logs",
  {
    id: id(),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    kind: text("kind").notNull(),
    targetType: text("target_type").notNull().default("user"),
    targetId: uuid("target_id"),
    recipient: text("recipient").notNull().default(""),
    url: text("url").notNull(),
    code: text("code").notNull().default(""),
    value: integer("value"),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    reason: text("reason").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("link_logs_created_idx").on(t.createdAt), index("link_logs_kind_idx").on(t.kind)],
);

export const emailMessageLogs = pgTable(
  "email_message_logs",
  {
    id: id(),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    recipient: text("recipient").notNull(),
    displayName: text("display_name").notNull().default(""),
    kind: text("kind").notNull().default("system"),
    /* automatic（系統自動寄出）| manual（管理員手動寄出）| unknown（此欄位
       上線前的舊紀錄，無法回溯）。新寄出的每一封都必須標記，後台寄送紀錄
       靠它分自動／手動。見 drizzle/0232。 */
    origin: text("origin").notNull().default("unknown"),
    subject: text("subject").notNull(),
    textBody: text("text_body").notNull().default(""),
    htmlBody: text("html_body").notNull().default(""),
    status: text("status").notNull().default("pending"),
    providerMessageId: text("provider_message_id").notNull().default(""),
    error: text("error").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    sentAt: timestamp("sent_at", { withTimezone: true }),
  },
  (t) => [index("email_logs_created_idx").on(t.createdAt), index("email_logs_recipient_idx").on(t.recipient)],
);


export const challengeQuestionHistory = pgTable(
  "challenge_question_history",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    questionFingerprint: text("question_fingerprint").notNull(),
    appearedDate: text("appeared_date").notNull().default("1970-01-01"),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    createdAt: created(),
  },
  (t) => [uniqueIndex("challenge_history_question_daily_uq").on(t.userId, t.appearedDate, t.questionFingerprint), index("challenge_history_user_idx").on(t.userId, t.appearedDate, t.createdAt)],
);


export const challengeAnswers = pgTable(
  "challenge_answers",
  {
    id: id(),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    questionIndex: integer("question_index").notNull(),
    correct: boolean("correct").notNull().default(false),
    pointsAwarded: integer("points_awarded").notNull().default(0),
    response: text("response").notNull().default(""),
    answeredAt: timestamp("answered_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("challenge_answer_once_uq").on(t.challengeId, t.userId, t.questionIndex), index("challenge_answers_question_idx").on(t.challengeId, t.questionIndex, t.answeredAt)],
);

export const challengeSettlements = pgTable(
  "challenge_settlements",
  {
    id: id(),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    winnerId: uuid("winner_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    loserId: uuid("loser_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    amount: integer("amount").notNull(),
    winnerPoints: integer("winner_points").notNull().default(0),
    loserPoints: integer("loser_points").notNull().default(0),
    createdAt: created(),
  },
  (t) => [uniqueIndex("challenge_settlement_once_uq").on(t.challengeId)],
);
