-- (IELTS / TOEIC) async challenges — migration 0154.
-- Friend-invite PK ONLY. Stranger random matchmaking was cut by Wei
-- (2026-12-07): true realtime is not achievable on Vercel serverless,
-- so no random mode exists in any form. Bot PK was cut by Wei
-- (2026-12-07): no bot columns, no bot accuracy model, no bot UI.
-- All statements are idempotent. The existing online-PK tables
-- (pk_matches / pk_rooms / pk_matchmaking_queue) are built for
-- synchronous quiz matches with countdowns and per-question bot jobs,
-- so they do NOT fit an async listening challenge (each player
-- completes the same listening set on their own time; scores come from
-- listening_attempts). This adds two small dedicated tables instead,
-- reusing listening_sets / listening_attempts / users.
-- Room codes reuse the existing joinCode() format (6 chars, A–Z/2–9).

CREATE TABLE IF NOT EXISTS "zone_pk_challenges" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "zone" text NOT NULL, -- 'ielts' | 'toeic'
  "set_id" uuid NOT NULL REFERENCES "listening_sets"("id") ON DELETE CASCADE,
  "mode" text NOT NULL, -- 'friend' only (random + bot cut 2026-12-07)
  "room_code" text, -- 6-char code, single-use per match
  "host_user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "opponent_user_id" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "status" text NOT NULL DEFAULT 'waiting', -- 'waiting' | 'active' | 'finished'
  "winner_user_id" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "is_draw" integer NOT NULL DEFAULT 0,
  "rewards_granted" integer NOT NULL DEFAULT 0,
  "finished_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "zone_pk_challenges_room_code_uq"
  ON "zone_pk_challenges" ("room_code");
CREATE INDEX IF NOT EXISTS "zone_pk_challenges_waiting_idx"
  ON "zone_pk_challenges" ("zone", "set_id", "mode", "status");
CREATE INDEX IF NOT EXISTS "zone_pk_challenges_host_idx"
  ON "zone_pk_challenges" ("host_user_id", "created_at");

CREATE TABLE IF NOT EXISTS "zone_pk_entries" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "challenge_id" uuid NOT NULL REFERENCES "zone_pk_challenges"("id") ON DELETE CASCADE,
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "attempt_id" uuid NOT NULL REFERENCES "listening_attempts"("id") ON DELETE RESTRICT,
  "score" integer NOT NULL,
  "total" integer NOT NULL,
  "submitted_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "zone_pk_entries_challenge_user_uq"
  ON "zone_pk_entries" ("challenge_id", "user_id");
CREATE INDEX IF NOT EXISTS "zone_pk_entries_challenge_idx"
  ON "zone_pk_entries" ("challenge_id");
