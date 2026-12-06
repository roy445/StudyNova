/**
 * 方案額度文字（管理員預覽用）：把 DB 裡設定的學生方案每日上限寫成人話。
 * -1 = 不限量，0 = 未開放，其餘為每日次數。
 * 和 featureState / computeFeatureLimits (src/server/usage-limits.ts) 用同一套語義。
 */
export function formatPlanLimitSide(limit: number): string {
  if (limit < 0) return "不限量";
  if (limit === 0) return "未開放";
  return `${limit}/日`;
}

/** 免費 X/日 · Pro Y/日；Pro-only 功能只顯示 Pro 那一邊；兩邊相同且都是不限量/未開放時合併為一個詞。 */
export function formatPlanLimits(freeDailyLimit: number, proDailyLimit: number, proOnly: boolean): string {
  const free = formatPlanLimitSide(freeDailyLimit);
  const pro = formatPlanLimitSide(proDailyLimit);
  if (proOnly) return `Pro ${pro} · 僅 Pro`;
  if (free === pro && (freeDailyLimit < 0 || freeDailyLimit === 0)) return free;
  return `免費 ${free} · Pro ${pro}`;
}
