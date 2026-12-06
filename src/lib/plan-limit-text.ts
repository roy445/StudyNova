/**
 * 今日總用量：有限額功能的已用 / 上限合計。
 * 只計入「已啟用且有每日上限」的功能；不限量（unlimited）、未開放（limit <= 0）
 * 與停用的功能不計入。
 * 沒有任何有限額功能時回傳 null（例如管理員帳號全部不限量，或用量限制尚未生效），
 * 呼叫端不顯示總用量列。
 * 和 featureState / computeFeatureLimits (src/server/usage-limits.ts) 用同一套語義：
 * -1 = 不限量，0 = 未開放，其餘為每日次數。
 */
export type QuotaUsageRow = {
  used: number;
  limit: number;
  unlimited: boolean;
  enabled?: boolean;
};

export function computeTotalUsage(
  rows: readonly QuotaUsageRow[],
): { used: number; limit: number; pct: number; count: number } | null {
  const limited = rows.filter((q) => q.enabled !== false && !q.unlimited && q.limit > 0);
  if (limited.length === 0) return null;
  const used = limited.reduce((sum, q) => sum + q.used, 0);
  const limit = limited.reduce((sum, q) => sum + q.limit, 0);
  return { used, limit, pct: Math.min(100, Math.round((used / Math.max(1, limit)) * 100)), count: limited.length };
}

/** 總用量文字：「已用/上限 · X%」。 */
export function formatTotalUsage(total: { used: number; limit: number; pct: number }): string {
  return `${total.used}/${total.limit} · ${total.pct}%`;
}
