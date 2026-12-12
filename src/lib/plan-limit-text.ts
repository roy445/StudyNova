/**
 * 今日總用量：有限額功能的已用 / 上限合計。
 * 只計入「已啟用且有每日上限」的功能；不限量（unlimited）、未開放（limit <= 0）
 * 與停用的功能不計入。
 * 沒有任何有限額功能時回傳 null（例如管理員帳號全部不限量，或用量限制尚未生效），
 * 呼叫端不顯示總用量列。
 * 和 featureState / computeFeatureLimits (src/server/usage-limits.ts) 用同一套語義：
 * -1 = 不限量，0 = 未開放，其餘為每日次數。
 */
/**
 * 詢問 AI 的額度（Wei 2026-12-12）：用量機制只留詢問 AI。
 * 只有這兩個功能還受每日／每月上限限制；其他功能的 featureState
 * 一律回 unlimited（見 src/server/economy.ts），額度顯示也只列這兩個。
 * Pro 門檻與功能開關不受影響，Nova 扣點也不變。
 */
export const AI_QUOTA_FEATURES: readonly string[] = ["ai_solution", "ai_solution_upload"];

/** 這個功能是否還受用量限制（詢問 AI 的兩個功能）。 */
export function isAiQuotaFeature(feature: string): boolean {
  return AI_QUOTA_FEATURES.includes(feature);
}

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
