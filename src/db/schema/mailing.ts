/* ------------------------------------------------------- MAILING CENTER */

import { sql, type SQL } from "drizzle-orm";
import {
  pgTable,
  text,
  integer,
  timestamp,
  jsonb,
  uuid,
  index,
  uniqueIndex,
  type AnyPgColumn,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

/** 10 個預設範本情境（與 src/server/mailing.ts 的 DEFAULT_TEMPLATES 一一
 *  對應；兩邊由測試鎖定一致）。管理員自訂範本只能用 general／
 *  announcement／custom，不在這份清單內。 */
export const DEFAULT_MAILING_TEMPLATE_SCENARIOS = [
  "inactivity_warning",
  "welcome",
  "new_paper",
  "exam_reminder",
  "pro_notice",
  "study_reminder",
  "maintenance",
  "festival",
  "nova_reward",
  "invite_friends",
] as const;

/** 預設情境清單的字面量（給部分唯一索引與 ON CONFLICT 子句共用；索引
 *  判斷式裡不能用參數，只能寫死字串，由上面那份清單推導，避免手寫漂移）。 */
const DEFAULT_SCENARIOS_IN_LIST = DEFAULT_MAILING_TEMPLATE_SCENARIOS.map((s) => `'${s}'`).join(", ");

/** 部分唯一索引／ON CONFLICT 共用的判斷條件：scenario 屬於 10 個預設情境
 *  之一。只擋預設情境重複；general／announcement／custom 不受限，可多筆。 */
export function defaultMailingTemplateScenarioCondition(column: AnyPgColumn): SQL {
  return sql`${column} IN (${sql.raw(DEFAULT_SCENARIOS_IN_LIST)})`;
}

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
  (t) => [
    index("mailing_templates_scenario_idx").on(t.scenario, t.updatedAt),
    /* 預設情境每種只能有一筆（部分唯一索引）：擋住並行 seed 與重複建立；
       general／announcement／custom 不在判斷式內，可多筆。對應的 SQL 見
       drizzle/0190_mailing_default_template_unique.sql；建索引前必須先跑
       清重複 SQL（drizzle/mailing_dedupe_default_templates.sql），否則建
       索引會因既有重複而失敗。 */
    uniqueIndex("mailing_templates_default_scenario_uq")
      .on(t.scenario)
      .where(defaultMailingTemplateScenarioCondition(t.scenario)),
  ],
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
