/**
 * Nova earning for completing question-bank papers (Wei 2026-12-14:
 * 「只要每次做題庫都會給NOVA點數…完成越多或是分享越多就可以獲得」).
 *
 * Raised 2026-12-14 after Wei said the first preview paid too little
 * (「點數給太少，調高一點」): about 2.5x. A full 80-question paper
 * at 80% earns 55 Nova first time — one good paper nearly buys a basic
 * frame (50), daily cap 150 keeps it from being farmable in one sitting.
 */
export const PAPER_DAILY_NOVA_CAP = 150;
export const REFERRAL_FIRST_PAPER_BONUS = 50;

export type PaperRewardInput = {
  answered: number;
  percentage: number | null;
  /** Completions of this same paper before this attempt. */
  priorCompletions: number;
  /** Nova already earned from papers today (Taipei day). */
  earnedToday: number;
};

export type PaperReward = {
  base: number;
  scoreBonus: number;
  repeatFactor: number;
  /** Points actually granted after repeat factor + daily cap. */
  earned: number;
  dailyCapReached: boolean;
};

export function computePaperReward(input: PaperRewardInput): PaperReward {
  const answered = Math.max(0, Math.floor(input.answered));
  // 1 Nova per 2 answered questions, at least 5 for a real completion.
  const base = answered === 0 ? 0 : Math.max(5, Math.round(answered / 2));
  const pct = input.percentage ?? 0;
  const scoreBonus = answered === 0 ? 0 : pct >= 90 ? 25 : pct >= 75 ? 15 : pct >= 60 ? 8 : 0;
  const repeatFactor = input.priorCompletions <= 0 ? 1 : input.priorCompletions === 1 ? 0.5 : 0.25;
  const raw = Math.round((base + scoreBonus) * repeatFactor);
  const remaining = Math.max(0, PAPER_DAILY_NOVA_CAP - Math.max(0, input.earnedToday));
  const earned = Math.min(raw, remaining);
  return { base, scoreBonus, repeatFactor, earned, dailyCapReached: raw > remaining };
}
