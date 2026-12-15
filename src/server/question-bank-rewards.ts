import { and, eq, inArray, sql } from "drizzle-orm";
import { db } from "@/db";
import { examHubUsageLogs, novaTransactions, referrals } from "@/db/schema";
import { listeningAttempts } from "./listening";
import { todayStr } from "./core";
import { grantNova, novaBalance } from "./economy";
import { notify } from "./notify";
import { computePaperReward, REFERRAL_FIRST_PAPER_BONUS } from "@/lib/nova-earning";
import { INCOMPLETE_PAPER_NOVA_SOURCE, paperRankingEligible } from "@/lib/ranking";

/**
 * Nova for completing a question-bank paper (Wei 2026-12-14).
 * Server-side at submit, idempotent per attempt via grantNova's
 * idempotency key — a retried submit never double-grants. Abandoned /
 * early-exit attempts never reach here, so they earn nothing.
 * Daily cap + repeat reduction live in computePaperReward.
 *
 * Leaderboard (Wei 2026-12-15): mid-paper settlement does not count.
 * Only a paper with every question answered uses the ranking-whitelisted
 * "question_bank" source; an incomplete submit (early submit or timeout
 * with blanks) is recorded under INCOMPLETE_PAPER_NOVA_SOURCE, which is
 * not whitelisted — so neither ranking_point_events nor the pre-0207
 * nova_transactions fallback can count it. Nova itself is still granted
 * (Wei only excluded leaderboard scoring), and the daily cap counts both
 * sources so incomplete submits cannot bypass it.
 */
export async function grantPaperCompletionReward(params: {
  userId: string;
  paperTitle: string;
  answered: number;
  /** Server-counted questions on the paper; answered must reach this. */
  totalQuestions: number;
  percentage: number | null;
  priorCompletions: number;
  /** Unique per attempt, e.g. `paper:${sessionId}` / `listening:${attemptId}`. */
  attemptKey: string;
  paperGrade?: number | null;
}): Promise<{ earned: number; balance: number; dailyCapReached: boolean; alreadyGranted: boolean; rankingCounted: boolean; answered: number; totalQuestions: number }> {
  const rankingCounted = paperRankingEligible(params.answered, params.totalQuestions);
  const idempotencyKey = `question-bank:${params.attemptKey}`;
  const existing = (await db.select({ amount: novaTransactions.amount, balanceAfter: novaTransactions.balanceAfter, source: novaTransactions.source }).from(novaTransactions).where(eq(novaTransactions.idempotencyKey, idempotencyKey)).limit(1))[0];
  if (existing) return { earned: existing.amount, balance: await novaBalance(params.userId), dailyCapReached: false, alreadyGranted: true, rankingCounted: existing.source === "question_bank", answered: params.answered, totalQuestions: params.totalQuestions };

  const today = todayStr();
  const start = new Date(`${today}T00:00:00+08:00`);
  const end = new Date(start.getTime() + 86_400_000);
  const todayRows = await db
    .select({ total: sql<number>`coalesce(sum(${novaTransactions.amount}),0)::int` })
    .from(novaTransactions)
    .where(and(eq(novaTransactions.userId, params.userId), inArray(novaTransactions.source, ["question_bank", INCOMPLETE_PAPER_NOVA_SOURCE]), sql`${novaTransactions.createdAt} >= ${start}`, sql`${novaTransactions.createdAt} < ${end}`));
  const reward = computePaperReward({
    answered: params.answered,
    percentage: params.percentage,
    priorCompletions: params.priorCompletions,
    earnedToday: todayRows[0]?.total ?? 0,
  });
  if (reward.earned <= 0) {
    return { earned: 0, balance: await novaBalance(params.userId), dailyCapReached: reward.dailyCapReached, alreadyGranted: false, rankingCounted, answered: params.answered, totalQuestions: params.totalQuestions };
  }
  const res = await grantNova({
    userId: params.userId,
    amount: reward.earned,
    reason: `完成題庫：${params.paperTitle}`,
    source: rankingCounted ? "question_bank" : INCOMPLETE_PAPER_NOVA_SOURCE,
    idempotencyKey,
    paperGrade: params.paperGrade ?? null,
    questions: params.answered,
  });
  // Referral first-paper bonus is itself a ranking source, so an
  // incomplete first paper must not trigger it either.
  if (res.applied && rankingCounted) await maybeGrantReferralFirstPaperBonus(params.userId).catch(() => undefined);
  return { earned: res.applied ? reward.earned : 0, balance: res.balance, dailyCapReached: reward.dailyCapReached, alreadyGranted: !res.applied, rankingCounted, answered: params.answered, totalQuestions: params.totalQuestions };
}

/**
 * Share earning, verifiable only (Wei 2026-12-14 「分享越多就可以獲得」):
 * raw share-button clicks earn nothing (farmable). On top of the existing
 * referral reward (inviter 100 Nova + Pro 3d after the friend registers
 * and uses the product; friend 30), the inviter earns +50 Nova once when
 * the invited friend completes their FIRST question-bank paper.
 */
async function maybeGrantReferralFirstPaperBonus(inviteeId: string) {
  // Count only FULLY answered papers: an earlier incomplete submit must
  // not use up the "first paper" slot, and must not trigger the bonus.
  const [hubCount, listeningCount] = await Promise.all([
    db.select({ c: sql<number>`count(*)::int` }).from(examHubUsageLogs).where(and(
      eq(examHubUsageLogs.userId, inviteeId), eq(examHubUsageLogs.action, "completed"),
      sql`jsonb_typeof(${examHubUsageLogs.metadata} -> 'perQuestion') = 'array'`,
      sql`jsonb_array_length(${examHubUsageLogs.metadata} -> 'perQuestion') > 0`,
      sql`not exists (select 1 from jsonb_array_elements(${examHubUsageLogs.metadata} -> 'perQuestion') e where coalesce((e ->> 'answered')::boolean, false) = false)`,
    )),
    db.select({ c: sql<number>`count(*)::int` }).from(listeningAttempts).where(and(
      eq(listeningAttempts.userId, inviteeId),
      sql`${listeningAttempts.total} > 0`,
      sql`(select count(*) from jsonb_array_elements_text(${listeningAttempts.answers}) a where btrim(a) <> '') >= ${listeningAttempts.total}`,
    )),
  ]);
  // The just-finished complete attempt is already recorded, so first == 1.
  if ((hubCount[0]?.c ?? 0) + (listeningCount[0]?.c ?? 0) !== 1) return;
  const row = (await db.select().from(referrals).where(eq(referrals.inviteeId, inviteeId)).limit(1))[0];
  if (!row || row.inviterId === inviteeId) return;
  const res = await grantNova({
    userId: row.inviterId,
    amount: REFERRAL_FIRST_PAPER_BONUS,
    reason: "好友完成第一份題庫獎勵",
    source: "referral_first_paper",
    idempotencyKey: `referral-first-paper:${row.id}`,
  });
  if (res.applied) {
    await notify({
      userId: row.inviterId,
      kind: "referral",
      title: "🎉 好友完成第一份題庫了！",
      body: `你邀請的好友完成了第一份題庫試卷，你獲得 ${REFERRAL_FIRST_PAPER_BONUS} Nova。分享越多、好友完成越多，獎勵越多。`,
      link: "/invite",
      dedupeKey: `referral-first-paper:${row.id}`,
    }).catch(() => undefined);
  }
}
