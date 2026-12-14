import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { dbSelect } = vi.hoisted(() => ({ dbSelect: vi.fn() }));
vi.mock("@/db", () => ({ db: { select: dbSelect } }));

import { LEADERBOARD_TOP_N, rankLeaderboardRows, routes, type LeaderboardAggregate } from "@/server/routes/leaderboard-routes";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const routeSrc = read("src/server/routes/leaderboard-routes.ts");
const routerSrc = read("src/server/router.ts");
const componentSrc = read("src/components/Leaderboard.tsx");
const pageSrc = read("src/app/(app)/leaderboard/page.tsx");

function agg(partial: Partial<LeaderboardAggregate> & { userId: string }): LeaderboardAggregate {
  return {
    displayName: partial.userId,
    avatarSeed: "nova",
    completedQuestions: 0,
    correctAnswers: 0,
    attempts: 1,
    firstCompletedAt: new Date("2026-12-01T00:00:00Z"),
    ...partial,
  };
}

/** Fake drizzle chain: every builder step returns the chain; limit() resolves the rows. */
function mockDbRows(rows: LeaderboardAggregate[]) {
  const chain: Record<string, unknown> = {};
  chain.from = () => chain;
  chain.innerJoin = () => chain;
  chain.where = () => chain;
  chain.groupBy = () => chain;
  chain.orderBy = () => chain;
  chain.limit = async () => rows;
  dbSelect.mockReturnValue(chain);
}

const leaderboardRoute = routes.find((item) => item.path === "/exam-leaderboard" && item.method === "GET");

describe("rankLeaderboardRows (pure ranking, real aggregates only)", () => {
  it("orders by completed questions desc, then correct answers desc", () => {
    const rows = [
      agg({ userId: "u-low", displayName: "小明", completedQuestions: 10, correctAnswers: 10 }),
      agg({ userId: "u-top", displayName: "小華", completedQuestions: 40, correctAnswers: 30 }),
      agg({ userId: "u-tie", displayName: "小美", completedQuestions: 40, correctAnswers: 35 }),
    ];
    const result = rankLeaderboardRows(rows, "u-low");
    expect(result.entries.map((e) => e.displayName)).toEqual(["小美", "小華", "小明"]);
    expect(result.entries.map((e) => e.rank)).toEqual([1, 2, 3]);
    expect(result.totalUsers).toBe(3);
  });

  it("breaks a full tie by earliest first completion", () => {
    const rows = [
      agg({ userId: "u-late", displayName: "後到", completedQuestions: 20, correctAnswers: 15, firstCompletedAt: new Date("2026-12-03T00:00:00Z") }),
      agg({ userId: "u-early", displayName: "先到", completedQuestions: 20, correctAnswers: 15, firstCompletedAt: new Date("2026-12-01T00:00:00Z") }),
    ];
    const result = rankLeaderboardRows(rows, "u-early");
    expect(result.entries[0]?.displayName).toBe("先到");
    expect(result.entries[1]?.displayName).toBe("後到");
  });

  it("returns the top 20 plus the current user's own rank when outside the top 20", () => {
    const rows = Array.from({ length: 25 }, (_, i) =>
      agg({ userId: `u-${i + 1}`, displayName: `同學${i + 1}`, completedQuestions: 100 - i, correctAnswers: 90 - i, attempts: 2 }),
    );
    const result = rankLeaderboardRows(rows, "u-25");
    expect(result.entries).toHaveLength(LEADERBOARD_TOP_N);
    expect(result.entries[0]?.rank).toBe(1);
    expect(result.entries[19]?.rank).toBe(20);
    expect(result.myRank?.rank).toBe(25);
    expect(result.myRank?.displayName).toBe("同學25");
    expect(result.myRank?.isMe).toBe(true);
    expect(result.totalUsers).toBe(25);
  });

  it("returns an empty list and null myRank when nobody has attempts", () => {
    const result = rankLeaderboardRows([], "u-1");
    expect(result).toEqual({ entries: [], myRank: null, totalUsers: 0 });
  });

  it("never invents users: output contains exactly the input users", () => {
    const rows = [agg({ userId: "u-1", displayName: "阿哲", completedQuestions: 5, correctAnswers: 3 })];
    const result = rankLeaderboardRows(rows, "u-1");
    expect(result.entries.map((e) => e.displayName)).toEqual(["阿哲"]);
    expect(result.entries[0]).not.toHaveProperty("userId");
  });

  it("marks only the current user's row as me", () => {
    const rows = [
      agg({ userId: "u-1", displayName: "甲", completedQuestions: 9, correctAnswers: 9 }),
      agg({ userId: "u-2", displayName: "乙", completedQuestions: 8, correctAnswers: 8 }),
    ];
    const result = rankLeaderboardRows(rows, "u-2");
    expect(result.entries.map((e) => e.isMe)).toEqual([false, true]);
  });
});

describe("uploaded avatar on leaderboard", () => {
  it("returns avatarUrl for uploaded avatars without exposing userId", () => {
    const objectId = "123e4567-e89b-42d3-a456-426614174000";
    const result = rankLeaderboardRows(
      [agg({ userId: "u-1", displayName: "甲", avatarSeed: `upload:${objectId}`, completedQuestions: 9, correctAnswers: 9 })],
      "u-1",
    );
    expect(result.entries[0]?.avatarUrl).toBe(`/api/v1/account/avatar/u-1?v=${objectId}`);
    expect(result.entries[0]).not.toHaveProperty("userId");
    expect(componentSrc).toContain("avatarUrl={entry.avatarUrl}");
  });
});

describe("GET /exam-leaderboard handler (mocked db, real aggregation shape)", () => {
  beforeEach(() => {
    dbSelect.mockReset();
  });

  it("returns real aggregated rows in order with the current user's rank", async () => {
    const rows = [
      agg({ userId: "u-1", displayName: "小華", completedQuestions: 88, correctAnswers: 70, attempts: 2 }),
      agg({ userId: "u-2", displayName: "小明", completedQuestions: 50, correctAnswers: 40, attempts: 1 }),
    ];
    mockDbRows(rows);
    const response = await leaderboardRoute?.handler({ requireUser: () => ({ userId: "u-2" }) } as never);
    expect(response).toEqual({
      metric: "completedQuestions",
      entries: [
        { rank: 1, displayName: "小華", avatarSeed: "nova", avatarUrl: null, avatarChoice: "initial", equippedFrameCode: null, equippedTitleCode: null, equippedNameStyleCode: null, completedQuestions: 88, correctAnswers: 70, attempts: 2, isMe: false },
        { rank: 2, displayName: "小明", avatarSeed: "nova", avatarUrl: null, avatarChoice: "initial", equippedFrameCode: null, equippedTitleCode: null, equippedNameStyleCode: null, completedQuestions: 50, correctAnswers: 40, attempts: 1, isMe: true },
      ],
      myRank: { rank: 2, displayName: "小明", avatarSeed: "nova", avatarUrl: null, avatarChoice: "initial", equippedFrameCode: null, equippedTitleCode: null, equippedNameStyleCode: null, completedQuestions: 50, correctAnswers: 40, attempts: 1, isMe: true },
      totalUsers: 2,
    });
    // One select for the aggregates, one for the avatar displays (frames/choices).
    expect(dbSelect).toHaveBeenCalledTimes(2);
  });

  it("returns an empty list when no completed attempts exist", async () => {
    mockDbRows([]);
    const response = await leaderboardRoute?.handler({ requireUser: () => ({ userId: "u-9" }) } as never);
    expect(response).toEqual({ metric: "completedQuestions", entries: [], myRank: null, totalUsers: 0 });
  });
});

describe("leaderboard wiring (source guards)", () => {
  it("registers GET /exam-leaderboard as a logged-in-only route with a rate limit", () => {
    expect(leaderboardRoute).toBeDefined();
    expect(routeSrc).toContain('path: "/exam-leaderboard"');
    expect(routeSrc).toContain('auth: "user"');
    expect(routeSrc).toContain("rate: { limit: 60, windowSec: 60 }");
  });

  it("aggregates only completed usage logs — never the unwritten attempts table, never started/abandoned rows", () => {
    expect(routeSrc).toContain("examHubUsageLogs");
    expect(routeSrc).toContain('eq(examHubUsageLogs.action, "completed")');
    expect(routeSrc).not.toContain("examHubAttempts");
    expect(routeSrc).not.toContain('"started"');
  });

  it("ranks by completed questions, tie-broken by correct answers, top 20 + own rank", () => {
    expect(routeSrc).toContain("LEADERBOARD_TOP_N = 20");
    expect(routeSrc).toContain("completedQuestions");
    expect(routeSrc).toContain("correctAnswers");
    expect(routeSrc).toContain("myRank");
  });

  it("exposes no other user's userId or private data", () => {
    expect(routeSrc).not.toMatch(/userId:\s*row\.userId/);
    expect(routeSrc).not.toContain("email");
    expect(routeSrc).not.toContain("novaId");
  });

  it("is registered in router.ts following the existing import pattern", () => {
    expect(routerSrc).toContain('import("./routes/leaderboard-routes")');
  });

  it("does not collide with the existing GET /leaderboard (study-minutes board used by /challenge)", () => {
    expect(routeSrc).not.toContain('path: "/leaderboard"');
    expect(routeSrc).toContain("/exam-leaderboard");
  });

  it("page lives at /leaderboard and fetches the exam leaderboard API", () => {
    expect(pageSrc).toContain('useApi<LeaderboardData>("/exam-leaderboard")');
    expect(pageSrc).toContain("排行榜");
  });

  it("component renders an honest empty state and highlights the current user, with no fake rows", () => {
    expect(componentSrc).toContain("還沒有人完成測驗");
    expect(componentSrc).toContain("先去刷一題吧");
    expect(componentSrc).toContain("我的排名");
    expect(componentSrc).toContain("isMe");
    expect(componentSrc).not.toMatch(/小明|小華|小美|同學1/);
  });
});
