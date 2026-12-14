import { z } from "zod";
import { uploadedAvatarUrl } from "@/lib/avatar-upload";
import { CHEST_TIERS, GRADE_LABELS, taipeiMonthKey } from "@/lib/ranking";
import { fetchAvatarDisplays } from "../avatar-display";
import { badRequest } from "../core";
import { claimChest, claimedChestTiers, currentGrade, fetchBoardRows, lifetimePointsOf, rankRows, runMonthlyLeaderboardSettlement } from "../ranking";
import { route, type RouteDef } from "../router";

export const LEADERBOARD_TOP_N = 20;
export const LEADERBOARD_MAX_RANKED = 500;
// 舊匯出相容（tests / 其他模組可能引用）
export { fetchAvatarDisplays } from "../avatar-display";
export type { AvatarDisplay } from "../avatar-display";

export type LeaderboardEntry = {
  rank: number; displayName: string; avatarSeed: string; avatarUrl: string | null;
  avatarChoice: string; equippedFrameCode: string | null; equippedTitleCode: string | null;
  equippedNameStyleCode: string | null; equippedChestAvatarCode: string | null;
  grade: number; gradeLabel: string; points: number; questions: number;
  lifetimePoints: number; chestTier: number; isMe: boolean;
  // 舊欄位相容
  completedQuestions: number; correctAnswers: number; attempts: number;
};

const boardSchema = z.enum(["grade1", "grade2", "grade3", "honor", "lifetime"]).optional();

export const routes: RouteDef[] = [
  route({
    method: "GET", path: "/exam-leaderboard", auth: "user", rate: { limit: 60, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const myGrade = await currentGrade(user.userId);
      const boardParam = boardSchema.parse(ctx.query.get("board") ?? undefined);
      const board = boardParam ?? (myGrade >= 1 && myGrade <= 3 ? (`grade${myGrade}` as const) : "honor");
      const monthKey = taipeiMonthKey();
      const scope = board === "lifetime" ? "lifetime" : "month";
      const { rows, migrationMissing } = await fetchBoardRows(scope, monthKey);
      const filtered = board.startsWith("grade") ? rows.filter((r) => r.grade === Number(board.slice(5))) : rows;
      const ranked = rankRows(filtered);
      const avatarByUserId = await fetchAvatarDisplays(ranked.slice(0, 100).map((r) => r.userId));
      const toEntry = (r: (typeof ranked)[number]): LeaderboardEntry => {
        const avatar = avatarByUserId.get(r.userId);
        return {
          rank: r.rank, displayName: r.displayName, avatarSeed: r.avatarSeed,
          avatarUrl: uploadedAvatarUrl(r.userId, r.avatarSeed),
          avatarChoice: avatar?.avatarChoice ?? "initial",
          equippedFrameCode: avatar?.equippedFrameCode ?? null,
          equippedTitleCode: avatar?.equippedTitleCode ?? null,
          equippedNameStyleCode: avatar?.equippedNameStyleCode ?? null,
          equippedChestAvatarCode: avatar?.equippedChestAvatarCode ?? null,
          grade: r.grade, gradeLabel: GRADE_LABELS[r.grade] ?? "畢業",
          points: r.points, questions: r.questions, lifetimePoints: r.lifetimePoints,
          chestTier: r.chestTier, isMe: r.userId === user.userId,
          completedQuestions: r.questions, correctAnswers: 0, attempts: 0,
        };
      };
      const entries = ranked.slice(0, LEADERBOARD_TOP_N).map(toEntry);
      const myRow = ranked.find((r) => r.userId === user.userId);
      // 我的頭像設定若不在前 100 也補讀
      if (myRow && !avatarByUserId.has(myRow.userId)) {
        const extra = await fetchAvatarDisplays([myRow.userId]);
        for (const [k, v] of extra) avatarByUserId.set(k, v);
      }
      const myRank = myRow ? toEntry(myRow) : null;
      const above = myRow && myRow.rank > 1 ? ranked[myRow.rank - 2] : null;
      const [lifetimePoints, claimed] = await Promise.all([lifetimePointsOf(user.userId), claimedChestTiers(user.userId)]);
      const nextChest = CHEST_TIERS.find((c) => !claimed.includes(c.tier)) ?? null;
      return {
        metric: "rankingPoints", board, monthKey, myGrade, migrationMissing,
        entries, myRank, totalUsers: ranked.length,
        gapToAbove: above && myRow ? above.points - myRow.points : null,
        lifetimePoints,
        chests: CHEST_TIERS.map((c) => ({
          tier: c.tier, threshold: c.threshold, name: c.name, rarity: c.rarity, emoji: c.emoji,
          rewards: c.rewards, claimed: claimed.includes(c.tier),
          unlockable: lifetimePoints >= c.threshold && !claimed.includes(c.tier),
        })),
        nextChest: nextChest ? { tier: nextChest.tier, name: nextChest.name, threshold: nextChest.threshold, remaining: Math.max(0, nextChest.threshold - lifetimePoints) } : null,
      };
    },
  }),
  route({
    method: "POST", path: "/leaderboard/chests/:tier/claim", auth: "user", rate: { limit: 20, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const tier = Number(ctx.params.tier);
      if (!Number.isInteger(tier) || tier < 1 || tier > 6) throw badRequest("寶箱階級無效");
      try {
        const result = await claimChest(user.userId, tier);
        return { claimed: true, chest: result.chest, lifetimePoints: result.lifetimePoints };
      } catch (err) {
        throw badRequest(err instanceof Error ? err.message : "開寶箱失敗");
      }
    },
  }),
  route({
    method: "POST", path: "/admin/leaderboard/settle-monthly", auth: "admin", rate: { limit: 10, windowSec: 60 },
    handler: async () => runMonthlyLeaderboardSettlement(),
  }),
];
