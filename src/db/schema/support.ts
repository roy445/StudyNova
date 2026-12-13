/* ------------------------------------------------------ SUPPORT / FAQ */

import {
  pgTable,
  text,
  timestamp,
  uuid,
  index,
  uniqueIndex,
  jsonb,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { storageObjects } from "./storage";

export const issueReports = pgTable(
  "issue_reports",
  {
    id: id(),
    ticketNo: text("ticket_no").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    contactEmail: text("contact_email").notNull().default(""),
    category: text("category").notNull().default("bug"), // bug | ai | account | payment | weekly | content | tester | suggestion | other
    severity: text("severity").notNull().default("normal"), // low | normal | high | blocker
    title: text("title").notNull(),
    description: text("description").notNull(),
    errorCode: text("error_code").notNull().default(""),
    requestId: text("request_id").notNull().default(""),
    pageUrl: text("page_url").notNull().default(""),
    // Wei 2026-12-13 21:43：回報表單依分類顯示不同欄位；補充資訊存在這裡
    // (drizzle/0203)。0203 未執行前，後端把補充資訊寫進 description（見
    // support-routes fallback），讀取端要容忍欄位不存在。
    details: jsonb("details").$type<Record<string, string>>().notNull().default({}),
    userAgent: text("user_agent").notNull().default(""),
    appVersion: text("app_version").notNull().default(""),
    attachmentId: uuid("attachment_id").references(() => storageObjects.id, { onDelete: "set null" }),
    status: text("status").notNull().default("open"), // open | in_progress | resolved | rejected | duplicate
    adminNote: text("admin_note").notNull().default(""),
    handledBy: uuid("handled_by").references(() => users.userId, { onDelete: "set null" }),
    resolvedAt: timestamp("resolved_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("issue_ticket_uq").on(t.ticketNo),
    index("issue_status_idx").on(t.status, t.createdAt),
    index("issue_user_idx").on(t.userId),
    index("issue_code_idx").on(t.errorCode),
  ],
);

export const accountAppeals = pgTable(
  "account_appeals",
  {
    id: id(),
    ticketNo: text("ticket_no").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    contactEmail: text("contact_email").notNull(),
    blockedReason: text("blocked_reason").notNull().default(""),
    knowsMistake: text("knows_mistake").notNull(),
    whyChance: text("why_chance").notNull(),
    correctivePlan: text("corrective_plan").notNull(),
    additionalEvidence: text("additional_evidence").notNull().default(""),
    status: text("status").notNull().default("open"), // open | reviewing | approved | rejected
    adminNote: text("admin_note").notNull().default(""),
    handledBy: uuid("handled_by").references(() => users.userId, { onDelete: "set null" }),
    handledAt: timestamp("handled_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("appeal_ticket_uq").on(t.ticketNo), index("appeal_status_idx").on(t.status, t.createdAt), index("appeal_user_idx").on(t.userId)],
);
