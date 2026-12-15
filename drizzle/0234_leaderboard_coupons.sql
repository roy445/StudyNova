-- 0234：每月每年級排行榜前 5 名專屬兌換券（Wei 2026-12-15）
-- 每人一張，二選一：領 Nova 點數（依名次 500/400/300/200/100）或兌換任一純裝飾禮包。
-- 可重跑；users 主鍵是 id，外鍵 REFERENCES users(id)。
CREATE TABLE IF NOT EXISTS leaderboard_coupons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  month_key text NOT NULL,
  grade integer NOT NULL,
  rank integer NOT NULL,
  nova_amount integer NOT NULL,
  status text NOT NULL DEFAULT 'available',
  redeemed_choice text,
  bundle_code text,
  expires_at timestamptz NOT NULL,
  redeemed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS leaderboard_coupon_rank_uq ON leaderboard_coupons (month_key, grade, rank);
CREATE UNIQUE INDEX IF NOT EXISTS leaderboard_coupon_user_uq ON leaderboard_coupons (month_key, grade, user_id);
CREATE INDEX IF NOT EXISTS leaderboard_coupon_user_idx ON leaderboard_coupons (user_id, status);
