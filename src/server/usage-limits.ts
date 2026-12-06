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
