/* ------------------------------------------------------- MAILING CENTER */

import { sql, type SQL } from "drizzle-orm";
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
  type AnyPgColumn,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { coupons } from "./gift-events";

/** 11 個預設範本情境（與 src/server/mailing.ts 的 DEFAULT_TEMPLATES 一一
 *  對應；兩邊由測試鎖定一致）。管理員自訂範本只能用 general／
 *  announcement／custom，不在這份清單內。
 *  redesign_announcement = 大改版全員信（2026-12-15 新增，SQL 見
 *  drizzle/0233_mailing_campaign.sql，含部分唯一索引更新）。 */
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
  "redesign_announcement",
] as const;

/** 預設情境清單的字面量（給部分唯一索引與 ON CONFLICT 子句共用；索引
 *  判斷式裡不能用參數，只能寫死字串，由上面那份清單推導，避免手寫漂移）。 */
const DEFAULT_SCENARIOS_IN_LIST = DEFAULT_MAILING_TEMPLATE_SCENARIOS.map((s) => `'${s}'`).join(", ");

/** 部分唯一索引／ON CONFLICT 共用的判斷條件：scenario 屬於 11 個預設情境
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

/* ------------------------------------------------ 待刪除清單（手動刪除流程） */

/* 帳號刪除警告流程的案件紀錄。警告信一律由管理員手動寄出（寄件專區大量
   寄送 inactivity_warning、單封帳號通知、或待刪除清單的「寄警告信」），
   寄出成功才建／更新案件並開始 7 天倒數（既有 INACTIVE_REMINDER_GRACE_DAYS
   政策）。倒數到期只是進待刪除清單，系統永遠不自動刪除；刪除前管理員要
   先寄「30 分鐘內刪除」道歉說明信，最後由管理員在後台手動按刪除。
   警告後使用者重新登入 → status=cancelled_login 並通知管理員。
   user_id 刪除帳號後 set null，靠 display_name／email／nova_id 快照留紀錄。
   status：warning（倒數中）| pre_delete_notice_sent（已寄 30 分鐘通知，
   等管理員刪除）| cancelled_login | cancelled_admin | deleted。
   「已到期可刪」由 deadline_at 推導，不另存狀態，避免排程改狀態。 */
export const accountDeletionCases = pgTable(
  "account_deletion_cases",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    displayName: text("display_name").notNull().default(""),
    email: text("email").notNull().default(""),
    novaId: text("nova_id").notNull().default(""),
    status: text("status").notNull().default("warning"),
    reason: text("reason").notNull().default(""),
    warningSentAt: timestamp("warning_sent_at", { withTimezone: true }).notNull().defaultNow(),
    deadlineAt: timestamp("deadline_at", { withTimezone: true }).notNull(),
    loginAfterWarningAt: timestamp("login_after_warning_at", { withTimezone: true }),
    preDeleteNoticeSentAt: timestamp("pre_delete_notice_sent_at", { withTimezone: true }),
    cancelledAt: timestamp("cancelled_at", { withTimezone: true }),
    deletedAt: timestamp("deleted_at", { withTimezone: true }),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    index("account_deletion_cases_status_idx").on(t.status, t.deadlineAt),
    index("account_deletion_cases_user_idx").on(t.userId),
    /* 同一使用者同時只能有一件進行中的案件（warning／已寄刪除前通知）。 */
    uniqueIndex("account_deletion_cases_open_user_uq")
      .on(t.userId)
      .where(sql`${t.status} IN ('warning', 'pre_delete_notice_sent')`),
  ],
);

/* 大改版全員信活動（campaign）：一次寄送 = 一筆 campaign，綁定既有的
   mailing_bulk_sends 任務（佇列／上限／續寄都走既有機制）與 Wei 自己
   產生的體驗兌換碼（coupons，30 天 Pro）。逐封寄送紀錄仍寫既有的
   email_message_logs（kind='mailing_bulk'，metadata 另帶 campaignId），
   這兩張表只記「成效」：開信／點連結／寄信後登入／領取。
   experience_code_hash 只存兌換碼的 sha256，不存明碼連結；
   領取資格的權威仍是 coupons + coupon_redemptions（每帳號一次）。 */
export const mailingCampaigns = pgTable(
  "mailing_campaigns",
  {
    id: id(),
    bulkSendId: uuid("bulk_send_id").references(() => mailingBulkSends.id, { onDelete: "set null" }),
    templateId: uuid("template_id").references(() => mailingTemplates.id, { onDelete: "set null" }),
    scenario: text("scenario").notNull().default("redesign_announcement"),
    couponId: uuid("coupon_id").references(() => coupons.id, { onDelete: "set null" }),
    experienceCodeHash: text("experience_code_hash").notNull().default(""),
    claimDays: integer("claim_days").notNull().default(30),
    linkExpiresAt: timestamp("link_expires_at", { withTimezone: true }),
    trackingWindowDays: integer("tracking_window_days").notNull().default(30),
    isTest: boolean("is_test").notNull().default(false),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("mailing_campaigns_bulk_send_uq").on(t.bulkSendId),
    index("mailing_campaigns_created_idx").on(t.createdAt),
    index("mailing_campaigns_coupon_idx").on(t.couponId),
  ],
);

/* 活動逐人成效：一人一列（unique campaign+user）。
   token_hash = 該收件人信中領取連結／開信圖的追蹤 token 的 sha256，
   明碼只出現在寄給本人的信裡；寄送當下產生並輪替（續寄未寄者換新）。
   send_status：pending | sent | failed | skipped
   claimed_by_user_id：實際領取的帳號（連結被轉寄時可能與收件人不同，
   後台照實顯示，不假裝是收件人本人領的）。 */
export const mailingCampaignRecipients = pgTable(
  "mailing_campaign_recipients",
  {
    id: id(),
    campaignId: uuid("campaign_id").notNull().references(() => mailingCampaigns.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    email: text("email").notNull().default(""),
    tokenHash: text("token_hash").notNull().default(""),
    sendStatus: text("send_status").notNull().default("pending"),
    sentAt: timestamp("sent_at", { withTimezone: true }),
    failedAt: timestamp("failed_at", { withTimezone: true }),
    openedAt: timestamp("opened_at", { withTimezone: true }),
    openCount: integer("open_count").notNull().default(0),
    clickedAt: timestamp("clicked_at", { withTimezone: true }),
    clickCount: integer("click_count").notNull().default(0),
    firstLoginAfterAt: timestamp("first_login_after_at", { withTimezone: true }),
    loginCountAfter: integer("login_count_after").notNull().default(0),
    claimedAt: timestamp("claimed_at", { withTimezone: true }),
    claimedByUserId: uuid("claimed_by_user_id").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("mailing_campaign_recipients_campaign_user_uq").on(t.campaignId, t.userId),
    // 部分唯一：還沒寄出的人 token_hash 是空字串，多人可共存；有 token 後唯一。
    uniqueIndex("mailing_campaign_recipients_token_uq").on(t.tokenHash).where(sql`${t.tokenHash} <> ''`),
    index("mailing_campaign_recipients_user_idx").on(t.userId, t.sentAt),
    index("mailing_campaign_recipients_campaign_claimed_idx").on(t.campaignId, t.claimedAt),
  ],
);
