-- 0153_zone_sharing.sql — Zone progress sharing consent (IELTS / TOEIC Phase 1).
-- Idempotent: safe to re-run. One row per user; default OFF (no sharing
-- until the user explicitly turns it on in the zone).
-- The users PK column is "id" (users.userId maps to it).

CREATE TABLE IF NOT EXISTS zone_sharing (
  user_id uuid PRIMARY KEY REFERENCES "users"("id") ON DELETE CASCADE,
  share_progress boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now()
);
