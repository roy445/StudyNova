/* ------------------------------------------------- GIFT EVENTS (2026-12-06)
   Admin-sent gift events (FLUXKIT-style), replacing the daily free draw.
   The admin announces first, then sends the event at irregular times.
   During the event dates the box opens every day from dailyOpenTime
   (default 20:00) until 23:59 Asia/Taipei. No worker: an event whose
   status is scheduled/live and whose dates cover today opens on its own.
   Defined before giftboxClaims because claims reference it.
   announcementId has no Drizzle FK: the announcements table is defined
   later in this file and the app code owns that row's lifecycle. */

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
import { users } from "./auth";

export const giftEvents = pgTable(
  "gift_events",
  {
    id: id(),
    title: text("title").notNull(),
    announcementTitle: text("announcement_title").notNull().default(""),
    announcementBody: text("announcement_body").notNull().default(""),
    status: text("status").notNull().default("draft"), // draft | scheduled | live | ended
    startDate: text("start_date").notNull(), // YYYY-MM-DD, Asia/Taipei, inclusive
    endDate: text("end_date").notNull(), // YYYY-MM-DD, Asia/Taipei, inclusive
    dailyOpenTime: text("daily_open_time").notNull().default("20:00"), // "HH:MM", Asia/Taipei
    prizes: jsonb("prizes").$type<import("../../server/giftbox").GiftPrize[]>().notNull().default([]),
    maxDrawsPerUser: integer("max_draws_per_user").notNull().default(1),
    // Announcement row published for this event (site-wide banner); null when unpublished.
    announcementId: uuid("announcement_id"),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("gift_events_status_idx").on(t.status, t.startDate)],
);

export const giftboxClaims = pgTable(
  "giftbox_claims",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    claimDate: text("claim_date").notNull(), // YYYY-MM-DD Asia/Taipei
    prizeId: text("prize_id").notNull(),
    prizeLabel: text("prize_label").notNull(),
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
    // Event draws (2026-12-06): null for the old daily-draw rows.
    eventId: uuid("event_id").references(() => giftEvents.id, { onDelete: "set null" }),
    // 0-based draw number within the event (supports maxDrawsPerUser > 1).
    drawIndex: integer("draw_index").notNull().default(0),
  },
  (t) => [
    // The old daily-draw unique (userId, claimDate) was dropped in 0143:
    // events let a user draw from different events on the same day, so
    // one draw per day globally no longer holds. History still keeps
    // claimDate for display.
    index("giftbox_claim_date_idx").on(t.claimDate),
    // One draw per (user, event, drawIndex); NULL eventId rows (legacy
    // daily draws) never conflict with each other in Postgres.
    uniqueIndex("giftbox_claim_user_event_draw_uq").on(t.userId, t.eventId, t.drawIndex),
    index("giftbox_claim_event_idx").on(t.eventId),
  ],
);

export const proRenewalRequests = pgTable(
  "pro_renewal_requests",
  {
    id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    wantsRenewal: boolean("wants_renewal").notNull(), reason: text("reason").notNull().default(""),
    requestedFeatures: jsonb("requested_features").$type<string[]>().notNull().default([]), otherFeedback: text("other_feedback").notNull().default(""), submittedAt: timestamp("submitted_at", { withTimezone: true }).notNull().defaultNow(), updatedAt: updated(),
  },
  (t) => [uniqueIndex("pro_renewal_request_user_uq").on(t.userId), index("pro_renewal_request_date_idx").on(t.submittedAt)],
);

export const proExtensionAudits = pgTable("pro_extension_audits", {
  id: id(), adminUserId: uuid("admin_user_id").references(() => users.userId, { onDelete: "set null" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  beforeExpiresAt: timestamp("before_expires_at", { withTimezone: true }), afterExpiresAt: timestamp("after_expires_at", { withTimezone: true }), days: integer("days").notNull(), reason: text("reason").notNull(), adminNote: text("admin_note").notNull().default(""), createdAt: created(),
}, (t) => [index("pro_extension_audit_user_idx").on(t.userId, t.createdAt), index("pro_extension_audit_admin_idx").on(t.adminUserId, t.createdAt)]);

export const proActivationLinks = pgTable("pro_activation_links", {
  id: id(), tokenHash: text("token_hash").notNull(), targetUserId: uuid("target_user_id").references(() => users.userId, { onDelete: "set null" }), targetEmail: text("target_email").notNull().default(""), days: integer("days").notNull().default(3), expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(), usedAt: timestamp("used_at", { withTimezone: true }), createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }), createdAt: created(),
}, (t) => [uniqueIndex("pro_activation_link_hash_uq").on(t.tokenHash), index("pro_activation_link_expiry_idx").on(t.expiresAt), index("pro_activation_link_target_idx").on(t.targetUserId)]);

export const novaProExchangePlans = pgTable("nova_pro_exchange_plans", {
  id: id(),
  days: integer("days").notNull(),
  priceNova: integer("price_nova").notNull(),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
}, (t) => [uniqueIndex("nova_pro_plan_days_uq").on(t.days)]);

export const novaProExchangeTransactions = pgTable("nova_pro_exchange_transactions", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  days: integer("days").notNull(),
  priceNova: integer("price_nova").notNull(),
  idempotencyKey: text("idempotency_key").notNull(),
  createdAt: created(),
}, (t) => [uniqueIndex("nova_pro_exchange_idempotency_uq").on(t.idempotencyKey), index("nova_pro_exchange_user_idx").on(t.userId, t.createdAt)]);

export const membershipHistory = pgTable(
  "membership_history",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    action: text("action").notNull(),
    tier: text("tier").notNull(),
    days: integer("days").notNull().default(0),
    reason: text("reason").notNull().default(""),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [index("membership_hist_user_idx").on(t.userId)],
);

export const featurePermissions = pgTable(
  "feature_permissions",
  {
    id: id(),
    feature: text("feature").notNull(),
    label: text("label").notNull(),
    category: text("category").notNull().default("系統與其他"),
    enabled: boolean("enabled").notNull().default(true),
    testerEnabled: boolean("tester_enabled").notNull().default(false),
    testerDescription: text("tester_description").notNull().default(""),
    proOnly: boolean("pro_only").notNull().default(false),
    freeDailyLimit: integer("free_daily_limit").notNull().default(0),
    proDailyLimit: integer("pro_daily_limit").notNull().default(0),
    monthlyLimit: integer("monthly_limit").notNull().default(0),
    novaCost: integer("nova_cost").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("feature_perm_uq").on(t.feature)],
);

export const featureUsage = pgTable(
  "feature_usage",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    feature: text("feature").notNull(),
    usageDate: text("usage_date").notNull(),
    count: integer("count").notNull().default(0),
    unlimited: boolean("unlimited").notNull().default(false),
  },
  (t) => [uniqueIndex("feature_usage_uq").on(t.userId, t.feature, t.usageDate)],
);

export const coupons = pgTable(
  "coupons",
  {
    id: id(),
    code: text("code").notNull(),
    kind: text("kind").notNull().default("nova"), // nova | pro | xp
    value: integer("value").notNull().default(0),
    maxRedemptions: integer("max_redemptions").notNull().default(1),
    redeemedCount: integer("redeemed_count").notNull().default(0),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull().defaultNow(),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    enabled: boolean("enabled").notNull().default(true),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("coupons_code_uq").on(t.code)],
);

export const couponRedemptions = pgTable(
  "coupon_redemptions",
  {
    id: id(),
    couponId: uuid("coupon_id").notNull().references(() => coupons.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("coupon_redeem_uq").on(t.couponId, t.userId)],
);
