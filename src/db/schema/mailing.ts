/* ------------------------------------------------------- MAILING CENTER */

import {
  pgTable,
  text,
  integer,
  timestamp,
  jsonb,
  uuid,
  index,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

/* 寄件專區信件範本。文案只活在這張表（＋ mailing.ts 的 DEFAULT_TEMPLATES），
   不寫死在 migration 內。scenario：inactivity_warning | general |
   announcement | custom。body 支援 {{變數}}（見 src/server/mailing.ts）。 */
export const mailingTemplates = pgTable(
  "mailing_templates",
  {
    id: id(),
    name: text("name").notNull(),
    scenario: text("scenario").notNull(),
    subject: text("subject").notNull().default(""),
    body: text("body").notNull().default(""),
    variables: jsonb("variables").$type<string[]>().notNull().default([]),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("mailing_templates_scenario_idx").on(t.scenario, t.updatedAt)],
);

/* 大量寄送任務。手動制：沒有任何自動寄信／自動刪除。
   subject / body 是寄送當下的快照（範本事後改了也不影響已寄紀錄）；
   逐人寄送結果寫既有的 email_message_logs（kind='mailing_bulk'，
   metadata.mailingBulkSendId），不再另建逐人表。
   status：queued | running | done | partial_capped | failed
   channel：email | notification | both */
export const mailingBulkSends = pgTable(
  "mailing_bulk_sends",
  {
    id: id(),
    templateId: uuid("template_id").references(() => mailingTemplates.id, { onDelete: "set null" }),
    scenario: text("scenario").notNull(),
    channel: text("channel").notNull(),
    subject: text("subject").notNull().default(""),
    body: text("body").notNull().default(""),
    audience: text("audience").notNull().default("users"),
    audienceIds: jsonb("audience_ids").$type<string[]>().notNull().default([]),
    recipientIds: jsonb("recipient_ids").$type<string[]>().notNull().default([]),
    status: text("status").notNull().default("queued"),
    total: integer("total").notNull().default(0),
    sent: integer("sent").notNull().default(0),
    failed: integer("failed").notNull().default(0),
    skipped: integer("skipped").notNull().default(0),
    cap: integer("cap").notNull().default(400),
    error: text("error").notNull().default(""),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [
    index("mailing_bulk_sends_status_idx").on(t.status, t.createdAt),
    index("mailing_bulk_sends_creator_idx").on(t.createdBy, t.createdAt),
  ],
);
