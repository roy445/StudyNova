/**
 * 用量限制（usage limits）純函式，可單元測試。
 *
 * 背景：用量限制本來就有完整實作（/admin/features 寫 feature_permissions，
 * featureState/consumeFeature 在執行時讀取），但 Wei 說限制「從來沒有啟用」、
 * 後台也找不到可以控制的地方。查核後發現真正的缺口有兩個：
 * 1) 沒有「生效日」的概念——之前提過的 12/1 從來沒有被接進程式裡；
 * 2) 後台沒有任何地方顯示限制目前到底有沒有在生效。
 * 這裡放生效日的判斷與額度計算：生效日未到之前，數字限制視為尚未開始
 * （不限量），到了生效日自動開始執行；功能開關與 Pro 限制不受生效日影響。
 */

/** platformSettings KV key：用量限制生效日（ISO 字串；null／未設定＝立即生效）。 */
import { computeTotalUsage, type QuotaUsageRow } from "@/lib/plan-limit-text";

export const USAGE_LIMITS_EFFECTIVE_FROM_KEY = "usage_limits_effective_from";

export type FeatureLimitPolicy = {
  freeDailyLimit: number;
  proDailyLimit: number;
  monthlyLimit: number;
};

/**
 * 用量限制現在是否生效。
 * - 沒設定生效日（null/undefined/空字串）→ 立即生效。
 * - 生效日已到（now >= effectiveFrom）→ 生效。
 * - 生效日在未來 → 尚未生效。
 * - 日期字串無法解析 → 視為生效（fail-open：寧可限制生效，也不要因為一筆壞資料就悄悄不限量）。
 */
export function isUsageLimitsActive(effectiveFrom: string | null | undefined, now = new Date()): boolean {
  if (!effectiveFrom) return true;
  const at = Date.parse(effectiveFrom);
  if (Number.isNaN(at)) return true;
  return now.getTime() >= at;
}

/**
 * 依方案與使用紀錄算出今日額度（原本寫在 featureState 裡的計算，原樣抽出）。
 * - 免費看 freeDailyLimit，Pro 看 proDailyLimit；-1 為不限量，0 為未開放。
 * - 每月上限：明確填入者為準；-1 為不限月；未填（0）且有每日額度時以每日 × 30 推算。
 */
export function computeFeatureLimits(
  perm: FeatureLimitPolicy,
  isPro: boolean,
  usageUnlimited: boolean,
): { limit: number; monthlyLimit: number; unlimited: boolean } {
  const limit = isPro ? Number(perm.proDailyLimit ?? 0) : Number(perm.freeDailyLimit ?? 0);
  const monthlyLimit = perm.monthlyLimit < 0 ? -1 : perm.monthlyLimit > 0 ? perm.monthlyLimit : limit > 0 ? limit * 30 : 0;
  const unlimited = Boolean(usageUnlimited) || limit < 0;
  return { limit, monthlyLimit, unlimited };
}

export type DailyFeatureUsageRow = { userId: string; feature: string; count: number };
export type DailyFeatureUsageSummary = { feature: string; users: number; total: number; atLimit: number };

/**
 * 彙整今日各功能的用量（純函式）：給管理員看的 % 數。
 * 管理員帳號本身不受用量限制（featureState 直接回 unlimited），所以後台看不到任何 %；
 * 這裡改看全站學生的實際用量：今日多少人用過、共幾次、其中幾人已用完當日額度。
 * 額度依方案而定（免費看 freeDailyLimit，Pro 看 proDailyLimit）；不限量（-1）或未開放（0）不計入已用完。
 * 每位使用者每天每個功能只有一筆 feature_usage，所以 count 就是該使用者當日的總用量。
 */
export function summarizeDailyFeatureUsage(
  rows: DailyFeatureUsageRow[],
  features: Array<{ feature: string; freeDailyLimit: number; proDailyLimit: number }>,
  proUserIds: ReadonlySet<string>,
): DailyFeatureUsageSummary[] {
  const limits = new Map(features.map((f) => [f.feature, f]));
  const byFeature = new Map<string, { users: Set<string>; total: number; atLimit: Set<string> }>();
  for (const row of rows) {
    const perm = limits.get(row.feature);
    if (!perm) continue;
    let bucket = byFeature.get(row.feature);
    if (!bucket) {
      bucket = { users: new Set(), total: 0, atLimit: new Set() };
      byFeature.set(row.feature, bucket);
    }
    bucket.users.add(row.userId);
    bucket.total += row.count;
    const limit = proUserIds.has(row.userId) ? perm.proDailyLimit : perm.freeDailyLimit;
    if (limit > 0 && row.count >= limit) bucket.atLimit.add(row.userId);
  }
  return [...byFeature.entries()].map(([feature, b]) => ({ feature, users: b.users.size, total: b.total, atLimit: b.atLimit.size }));
}


/**
 * Total usage % for ONE user measured against a plan's daily limits
 * (pure). The admin's own featureState is always unlimited (admin
 * bypass), so the owner never sees a total % bar on his own menu or
 * profile — the bar returns null for him. This helper measures the
 * admin's OWN today usage against the PRO student plan limits, so the
 * admin can see the total % bar working in /admin/features without
 * reintroducing the per-feature plan-limits preview (reverted in
 * 643a46e): only the total is shown, never each feature's student limit.
 * Bonus quota is added to the limit so the % reflects earned quota.
 */
export function totalUsageForUserAsPlan(
  usageRows: DailyFeatureUsageRow[],
  userId: string,
  features: Array<{ feature: string; freeDailyLimit: number; proDailyLimit: number }>,
  plan: "free" | "pro",
  bonusMap: ReadonlyMap<string, number> = new Map(),
): { used: number; limit: number; pct: number; count: number } | null {
  const limits = new Map(features.map((f) => [f.feature, f]));
  const rows: QuotaUsageRow[] = [];
  for (const row of usageRows) {
    if (row.userId !== userId) continue;
    const perm = limits.get(row.feature);
    if (!perm) continue;
    const baseLimit = plan === "pro" ? perm.proDailyLimit : perm.freeDailyLimit;
    if (baseLimit <= 0) continue;
    const bonus = (bonusMap.get(row.feature) ?? 0) + (bonusMap.get("all") ?? 0);
    rows.push({ used: row.count, limit: baseLimit + bonus, unlimited: false, enabled: true });
  }
  return computeTotalUsage(rows);
}
