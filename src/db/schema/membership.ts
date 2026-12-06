/* ------------------------------------------------------- MEMBERSHIP */

import {
  pgTable,
  text,
  integer,
  timestamp,
  uuid,
  index,
} from "drizzle-orm/pg-core";
import { id, updated } from "./helpers";
import { users } from "./auth";

export const memberships = pgTable("memberships", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  tier: text("tier").notNull().default("free"), // free | pro
  expiresAt: timestamp("expires_at", { withTimezone: true }),
  grantedBy: uuid("granted_by").references(() => users.userId, { onDelete: "set null" }),
  updatedAt: updated(),
});

export const proClaimGrants = pgTable(
  "pro_claim_grants",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    grantedBy: uuid("granted_by").references(() => users.userId, { onDelete: "set null" }),
    title: text("title").notNull().default("你收到一份 Nova Pro 資格"),
    days: integer("days").notNull(),
    reason: text("reason").notNull().default(""),
    action: text("action").notNull().default("grant"),
    status: text("status").notNull().default("pending"),
    // This table was created with granted_at (not the generic created_at column).
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
    claimedAt: timestamp("claimed_at", { withTimezone: true }),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
  },
  (t) => [index("pro_claim_user_status_idx").on(t.userId, t.status, t.grantedAt), index("pro_claim_status_idx").on(t.status, t.grantedAt)],
);

/* My-page gift box: one free lottery open per user per Asia/Taipei day.
   The prize table itself lives in platformSettings KV (giftbox_prizes);
   this table is only the winner record. */
