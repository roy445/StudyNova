import { asc, desc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import { examHubUsageLogs, users } from "@/db/schema";
import { fetchAvatarDisplays, type AvatarDisplay } from "../avatar-display";
import { uploadedAvatarUrl } from "@/lib/avatar-upload";
import { route, type RouteDef } from "../router";

/**
 * 全站排行榜（限時段考完成紀錄）。
 *
 * 排名指標：已完成題數 = SUM(total) —— 只算真正完成過的限時段考。
 * 同題數時以答對題數 SUM(score) 決勝，再同分則以較早完成者優先。
 *
 * 資料來源是 examHubUsageLogs 中 action = "completed" 的列：
 * 限時段考交卷（timed-attempt）會把該列寫成 completed；中途結束
 * （timed-abandon）只會刪除仍是 started 的列，所以放棄的測驗永遠
 * 不會出現在排行榜。排行榜只顯示 displayName 與排名指標，不暴露
 * 其他使用者的任何私人資料，也不回傳其他使用者的 userId；
 * 上傳頭像改回傳 avatarUrl（圖片網址），前端不用 userId 也能顯示。
 */
export const LEADERBOARD_TOP_N = 20;
export const LEADERBOARD_MAX_RANKED = 500;

export type LeaderboardAggregate = {
  userId: string;
  displayName: string;
  avatarSeed: string;
  completedQuestions: number;
  correctAnswers: number;
  attempts: number;
  firstCompletedAt: Date | string | null;
};

export type LeaderboardEntry = {
  rank: number;
  displayName: string;
  avatarSeed: string;
  /** 上傳頭像圖片 URL；沒上傳時為 null（顯示預設機器人）。 */
  avatarUrl: string | null;
  /** 舊欄位相容；顯示層忽略，沒上傳頭像時顯示預設機器人。 */
  avatarChoice: string;
  /** 裝備中的頭像框代碼（未裝框時為 null）。 */
  equippedFrameCode: string | null;
  /** 裝備中的稱號代碼（未裝備／0205 未跑時為 null）。 */
  equippedTitleCode: string | null;
  /** 裝備中的名稱樣式代碼（未裝備／0205 未跑時為 null）。 */
  equippedNameStyleCode: string | null;
  completedQuestions: number;
  correctAnswers: number;
  attempts: number;
  isMe: boolean;
};

export type LeaderboardResult = {
  entries: LeaderboardEntry[];
  myRank: LeaderboardEntry | null;
  totalUsers: number;
};

function firstCompletedTime(value: Date | string | null | undefined): number {
  if (value == null) return Number.POSITIVE_INFINITY;
  const time = new Date(value).getTime();
  return Number.isNaN(time) ? Number.POSITIVE_INFINITY : time;
}

export type { AvatarDisplay } from "../avatar-display";

/**
 * 純函式排名：依已完成題數 desc、答對題數 desc、首次完成時間 asc
 * 排序後依序給名次（1..N），回傳前 20 名與目前使用者的名次。
 * 沒有任何完成紀錄的使用者不會出現在輸入裡，也就不會上榜。
 * avatarByUserId 提供每人的頭像選擇與裝備框（沒有時用預設值）。
 */
export function rankLeaderboardRows(
  rows: LeaderboardAggregate[],
  currentUserId: string,
  avatarByUserId: Map<string, AvatarDisplay> = new Map(),
): LeaderboardResult {
  const sorted = [...rows].sort(
    (a, b) =>
      b.completedQuestions - a.completedQuestions ||
      b.correctAnswers - a.correctAnswers ||
      firstCompletedTime(a.firstCompletedAt) - firstCompletedTime(b.firstCompletedAt),
  );
  const ranked: LeaderboardEntry[] = sorted.map((row, index) => {
    const avatar = avatarByUserId.get(row.userId);
    return {
      rank: index + 1,
      displayName: row.displayName,
      avatarSeed: row.avatarSeed,
      avatarUrl: uploadedAvatarUrl(row.userId, row.avatarSeed),
      avatarChoice: avatar?.avatarChoice ?? "initial",
      equippedFrameCode: avatar?.equippedFrameCode ?? null,
      equippedTitleCode: avatar?.equippedTitleCode ?? null,
      equippedNameStyleCode: avatar?.equippedNameStyleCode ?? null,
      completedQuestions: row.completedQuestions,
      correctAnswers: row.correctAnswers,
      attempts: row.attempts,
      isMe: row.userId === currentUserId,
    };
  });
  return {
    entries: ranked.slice(0, LEADERBOARD_TOP_N),
    myRank: ranked.find((row) => row.isMe) ?? null,
    totalUsers: ranked.length,
  };
}

/** 讀取一批使用者的頭像設定（共用模組，見 ../avatar-display）。 */
export { fetchAvatarDisplays } from "../avatar-display";

async function fetchLeaderboardAggregates(): Promise<LeaderboardAggregate[]> {
  return db
    .select({
      userId: examHubUsageLogs.userId,
      displayName: users.displayName,
      avatarSeed: users.avatarSeed,
      completedQuestions: sql<number>`coalesce(sum(${examHubUsageLogs.total}), 0)::int`,
      correctAnswers: sql<number>`coalesce(sum(${examHubUsageLogs.score}), 0)::int`,
      attempts: sql<number>`count(*)::int`,
      firstCompletedAt: sql<Date | null>`min(${examHubUsageLogs.completedAt})`,
    })
    .from(examHubUsageLogs)
    .innerJoin(users, eq(examHubUsageLogs.userId, users.userId))
    .where(eq(examHubUsageLogs.action, "completed"))
    .groupBy(examHubUsageLogs.userId, users.displayName, users.avatarSeed)
    .orderBy(
      desc(sql`coalesce(sum(${examHubUsageLogs.total}), 0)`),
      desc(sql`coalesce(sum(${examHubUsageLogs.score}), 0)`),
      asc(sql`min(${examHubUsageLogs.completedAt})`),
    )
    .limit(LEADERBOARD_MAX_RANKED);
}

export const routes: RouteDef[] = [
  // 注意：GET /leaderboard 已被 social-routes 佔用（每週讀書分鐘 + XP
  // 榜，/challenge 頁在使用），先註冊者勝出，所以這裡用不衝突的
  // /exam-leaderboard；頁面路由仍是 /leaderboard。
  route({
    method: "GET",
    path: "/exam-leaderboard",
    auth: "user",
    rate: { limit: 60, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await fetchLeaderboardAggregates();
      const avatarByUserId = await fetchAvatarDisplays(rows.map((r) => r.userId));
      const { entries, myRank, totalUsers } = rankLeaderboardRows(rows, user.userId, avatarByUserId);
      return { metric: "completedQuestions", entries, myRank, totalUsers };
    },
  }),
];
