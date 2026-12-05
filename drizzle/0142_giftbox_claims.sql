CREATE TABLE IF NOT EXISTS "giftbox_claims" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "claim_date" text NOT NULL,
  "prize_id" text NOT NULL,
  "prize_label" text NOT NULL,
  "granted_at" timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT "giftbox_claim_user_date_uq" UNIQUE ("user_id", "claim_date")
);

CREATE INDEX IF NOT EXISTS "giftbox_claim_date_idx"
  ON "giftbox_claims" ("claim_date");
