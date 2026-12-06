-- Gift events (admin-sent, FLUXKIT-style). Replaces the daily free draw:
-- events carry their own prize table + announcement + dates, and the box
-- opens every day from daily_open_time (default 20:00) until 23:59 Taipei.
CREATE TABLE IF NOT EXISTS "gift_events" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "title" text NOT NULL,
  "announcement_title" text NOT NULL DEFAULT '',
  "announcement_body" text NOT NULL DEFAULT '',
  "status" text NOT NULL DEFAULT 'draft',
  "start_date" text NOT NULL,
  "end_date" text NOT NULL,
  "daily_open_time" text NOT NULL DEFAULT '20:00',
  "prizes" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "max_draws_per_user" integer NOT NULL DEFAULT 1,
  "announcement_id" uuid,
  "created_by" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "gift_events_status_idx" ON "gift_events" ("status", "start_date");

-- Event draws on the existing claims table. Old daily-draw rows keep
-- event_id NULL and stay valid history.
ALTER TABLE "giftbox_claims" ADD COLUMN IF NOT EXISTS "event_id" uuid REFERENCES "gift_events"("id") ON DELETE SET NULL;
ALTER TABLE "giftbox_claims" ADD COLUMN IF NOT EXISTS "draw_index" integer NOT NULL DEFAULT 0;
-- The old one-draw-per-day unique no longer holds: a user may draw from
-- different events on the same day. Per-event uniqueness replaces it.
-- NOTE: Drizzle created giftbox_claim_user_date_uq as a UNIQUE CONSTRAINT
-- (not a standalone index), so DROP INDEX fails with 2BP01. Drop the
-- constraint instead — that drops its backing index too.
ALTER TABLE "giftbox_claims" DROP CONSTRAINT IF EXISTS "giftbox_claim_user_date_uq";
CREATE UNIQUE INDEX IF NOT EXISTS "giftbox_claim_user_event_draw_uq" ON "giftbox_claims" ("user_id", "event_id", "draw_index");
CREATE INDEX IF NOT EXISTS "giftbox_claim_event_idx" ON "giftbox_claims" ("event_id");
