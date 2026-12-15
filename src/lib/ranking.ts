/**
 * 排行榜積分與寶箱目錄（Wei 2026-12-14 核准）。
 * 積分 ≠ Nova 餘額：白名單來源實際獲得 1 Nova = 1 分，花掉不扣分。
 * 月榜分年級（公平競爭），寶箱看終身累計（永不清零）。
 */
export const RANKING_SOURCES = ["question_bank", "daily_checkin", "referral", "referral_first_paper", "referral_tier"] as const;
export type RankingSource = (typeof RANKING_SOURCES)[number];
export function isRankingSource(source: string | null | undefined): source is RankingSource {
  return Boolean(source && (RANKING_SOURCES as readonly string[]).includes(source));
}
/**
 * Wei 2026-12-15「排行榜計分做題中途結算也不算」: a paper only counts
 * toward the leaderboard when EVERY question was answered. Submitting
 * mid-paper (提早交卷) or timing out with blanks still records the score
 * (and still earns its Nova), but earns zero ranking points — otherwise
 * answering a few easy questions and settling early farms the board.
 * Server-counted answered/total only; never trust a client "complete" flag.
 */
export function paperRankingEligible(answered: number, totalQuestions: number): boolean {
  return totalQuestions > 0 && answered >= totalQuestions;
}
/** Nova source for an incomplete paper: deliberately NOT a ranking source. */
export const INCOMPLETE_PAPER_NOVA_SOURCE = "question_bank_incomplete";
/** 低年級卷折算：同級/更高/學測聽力(paperGrade null)=100%，低一級 50%，低兩級 25%。 */
export function rankingDiscount(userGrade: number, paperGrade: number | null | undefined): number {
  if (paperGrade == null || paperGrade >= userGrade) return 1;
  return userGrade - paperGrade === 1 ? 0.5 : 0.25;
}
export function rankingPoints(novaAmount: number, userGrade: number, paperGrade?: number | null): number {
  if (novaAmount <= 0) return 0;
  return Math.floor(novaAmount * rankingDiscount(userGrade, paperGrade));
}
/** 台北月份鍵 YYYY-MM。 */
export function taipeiMonthKey(now = new Date()): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit" }).format(now);
}
export function previousMonthKey(now = new Date()): string {
  const [y, m] = taipeiMonthKey(now).split("-").map(Number);
  const d = new Date(Date.UTC(y, m - 2, 1));
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, "0")}`;
}
export const GRADE_LABELS: Record<number, string> = { 1: "高一", 2: "高二", 3: "高三" };

export type ChestReward =
  | { kind: "frame"; code: string; name: string }
  | { kind: "title"; code: string; name: string }
  | { kind: "name_style"; code: string; name: string }
  | { kind: "avatar"; code: string; name: string };
export type ChestTier = {
  tier: number; threshold: number; name: string; rarity: string; emoji: string; rewards: ChestReward[];
};
/** 固定內容、非抽獎：開箱前看得到全部內容，每箱只能開一次、不可購買。 */
export const CHEST_TIERS: ChestTier[] = [
  { tier: 1, threshold: 500, name: "薄荷寶箱", rarity: "稀有", emoji: "🌿", rewards: [
    { kind: "frame", code: "chest-mint-sprout", name: "薄荷星芽框" },
    { kind: "title", code: "chest-rising-star", name: "初露鋒芒" } ] },
  { tier: 2, threshold: 1000, name: "銀月寶箱", rarity: "稀有", emoji: "🌙", rewards: [
    { kind: "frame", code: "chest-silver-bookmark", name: "銀月書籤框" },
    { kind: "avatar", code: "chest-silver-novi", name: "銀月 Novi 頭像" },
    { kind: "name_style", code: "chest-silver-glow", name: "銀月微光" } ] },
  { tier: 3, threshold: 2500, name: "櫻花寶箱", rarity: "史詩", emoji: "🌸", rewards: [
    { kind: "frame", code: "chest-sakura-crown", name: "櫻花冠冕框" },
    { kind: "title", code: "chest-sakura-scholar", name: "櫻花學霸" },
    { kind: "name_style", code: "chest-sakura-meteor", name: "櫻花流星" } ] },
  { tier: 4, threshold: 5000, name: "極光寶箱", rarity: "史詩", emoji: "🌌", rewards: [
    { kind: "frame", code: "chest-aurora-crown", name: "極光皇冠框" },
    { kind: "avatar", code: "chest-aurora-novi", name: "極光 Novi 頭像" },
    { kind: "title", code: "chest-aurora-conqueror", name: "極光征服者" } ] },
  { tier: 5, threshold: 10000, name: "星河寶箱", rarity: "傳說", emoji: "✨", rewards: [
    { kind: "frame", code: "chest-galaxy-throne", name: "星河王座框" },
    { kind: "name_style", code: "chest-galaxy-shine", name: "星河閃耀" },
    { kind: "title", code: "chest-galaxy-legend", name: "星河傳奇" } ] },
  { tier: 6, threshold: 20000, name: "傳說寶箱", rarity: "傳說", emoji: "👑", rewards: [
    { kind: "frame", code: "chest-legend-throne", name: "傳說王座框" },
    { kind: "avatar", code: "chest-legend-novi", name: "傳說 Novi 頭像" },
    { kind: "name_style", code: "chest-legend-flow", name: "傳說流光" },
    { kind: "title", code: "chest-studynova-legend", name: "StudyNova 傳說" } ] },
];
export function chestTierForLifetime(points: number): number {
  let t = 0; for (const c of CHEST_TIERS) if (points >= c.threshold) t = c.tier; return t;
}
export type RankableRow = { points: number; questions: number; reachedAt: Date | string | null };
/** 同分決勝：完成題數多者優先，再同分先達到該分數者優先。 */
export function compareRankable(a: RankableRow, b: RankableRow): number {
  const t = (v: Date | string | null) => v == null ? Number.POSITIVE_INFINITY : new Date(v).getTime();
  return b.points - a.points || b.questions - a.questions || t(a.reachedAt) - t(b.reachedAt);
}
