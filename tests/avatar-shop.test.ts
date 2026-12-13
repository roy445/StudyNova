import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { mockGrantNova, mockNovaBalance, mockReserveAvatarChange, mockDb } = vi.hoisted(() => ({
  mockGrantNova: vi.fn(),
  mockNovaBalance: vi.fn(),
  mockReserveAvatarChange: vi.fn(),
  mockDb: {
    selectRows: [] as Array<Record<string, unknown>>,
    insertRows: [] as Array<Record<string, unknown>>,
    selectCalls: 0,
    insertCalls: 0,
  },
}));

vi.mock("@/db", () => ({
  db: {
    select: () => {
      mockDb.selectCalls += 1;
      const chain: Record<string, unknown> = {};
      chain.from = () => chain;
      chain.where = () => chain;
      chain.limit = async () => mockDb.selectRows;
      return chain;
    },
    insert: () => {
      mockDb.insertCalls += 1;
      const chain: Record<string, unknown> = {};
      chain.values = () => chain;
      chain.onConflictDoNothing = () => chain;
      chain.returning = async () => mockDb.insertRows;
      return chain;
    },
    update: () => {
      const chain: Record<string, unknown> = {};
      chain.set = () => chain;
      chain.where = async () => [];
      return chain;
    },
  },
}));

vi.mock("@/server/economy", () => ({
  grantNova: mockGrantNova,
  novaBalance: mockNovaBalance,
  reserveAvatarChange: mockReserveAvatarChange,
}));

import { ALL_FRAMES, BUILTIN_AVATARS, EXCLUSIVE_FRAMES, SHOP_FRAMES, getAvatarFrame, isPurchasableFrame, isValidAvatarChoice } from "@/lib/avatar-frames";
import { isoWeekKey, mondayOfWeek, rankWeeklyTop3, runWeeklyLeaderboardSettlement, weekToSettle, type WeeklyAggregate, type WeeklySettlementStore } from "@/server/weekly-leaderboard-settlement";
import { routes } from "@/server/routes/avatar-shop-routes";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const buyRoute = routes.find((r) => r.path === "/shop/frames/:code/buy" && r.method === "POST");
const shopRoute = routes.find((r) => r.path === "/shop" && r.method === "GET");
const equipRoute = routes.find((r) => r.path === "/shop/frames/:code/equip" && r.method === "POST");

function agg(partial: Partial<WeeklyAggregate> & { userId: string }): WeeklyAggregate {
  return {
    displayName: partial.userId,
    completedQuestions: 0,
    correctAnswers: 0,
    attempts: 1,
    firstCompletedAt: new Date("2026-12-08T00:00:00Z"),
    ...partial,
  };
}

/** Fake settlement store: records awards in memory, honours the settled flag. */
function fakeStore(opts: { aggregates: WeeklyAggregate[]; alreadySettled?: boolean }): { store: WeeklySettlementStore; awards: Array<{ weekKey: string; userId: string; frameCode: string }>; settled: Set<string> } {
  const awards: Array<{ weekKey: string; userId: string; frameCode: string }> = [];
  const settled = new Set<string>(opts.alreadySettled ? ["2026-W50"] : []);
  const store: WeeklySettlementStore = {
    async hasSettlement(weekKey) {
      return settled.has(weekKey);
    },
    async weekAggregates() {
      return opts.aggregates;
    },
    async award({ weekKey, winners }) {
      if (settled.has(weekKey)) return false;
      settled.add(weekKey);
      for (const w of winners) awards.push({ weekKey, userId: w.userId, frameCode: w.frameCode });
      return true;
    },
  };
  return { store, awards, settled };
}

describe("frame catalog (no fake frames, real prices)", () => {
  it("has 8 shop frames, all with a positive Nova price and purchasable", () => {
    expect(SHOP_FRAMES).toHaveLength(8);
    for (const f of SHOP_FRAMES) {
      expect(f.priceNova).toBeGreaterThan(0);
      expect(isPurchasableFrame(f)).toBe(true);
      expect(f.source).toBe("shop");
    }
    expect(new Set(SHOP_FRAMES.map((f) => f.code)).size).toBe(8);
  });

  it("has 3 exclusive weekly frames, price 0 and NOT purchasable", () => {
    expect(EXCLUSIVE_FRAMES).toHaveLength(3);
    expect(EXCLUSIVE_FRAMES.map((f) => f.rank)).toEqual([1, 2, 3]);
    for (const f of EXCLUSIVE_FRAMES) {
      expect(f.priceNova).toBe(0);
      expect(isPurchasableFrame(f)).toBe(false);
      expect(f.source).toBe("weekly_top3");
    }
  });

  it("has both static and animated frames in the shop", () => {
    const kinds = new Set(SHOP_FRAMES.map((f) => f.kind));
    expect(kinds.has("static")).toBe(true);
    expect(kinds.has("animated")).toBe(true);
    expect(ALL_FRAMES).toHaveLength(11);
  });

  it("built-in avatars are a fixed set of 8 and only known codes are valid choices", () => {
    expect(BUILTIN_AVATARS).toHaveLength(8);
    expect(new Set(BUILTIN_AVATARS.map((a) => a.code)).size).toBe(8);
    for (const a of BUILTIN_AVATARS) expect(a.emoji.length).toBeGreaterThan(0);
    expect(isValidAvatarChoice("initial")).toBe(true);
    expect(isValidAvatarChoice("fox")).toBe(true);
    expect(isValidAvatarChoice("nope")).toBe(false);
    expect(isValidAvatarChoice(null)).toBe(false);
    expect(getAvatarFrame("champion-gold")?.rank).toBe(1);
    expect(getAvatarFrame("mint-ring")?.priceNova).toBe(50);
    expect(getAvatarFrame("nope")).toBeNull();
  });
});

describe("ISO week math (Taipei)", () => {
  it("isoWeekKey matches the system ISO week for known dates", () => {
    // 2026-12-13 is a Sunday in ISO week 50; 2026-12-14 is Monday of week 51.
    expect(isoWeekKey({ year: 2026, month: 12, day: 13 })).toBe("2026-W50");
    expect(isoWeekKey({ year: 2026, month: 12, day: 14 })).toBe("2026-W51");
    expect(isoWeekKey({ year: 2026, month: 12, day: 7 })).toBe("2026-W50");
    // Year boundary: 2027-01-01 (Friday) is still ISO week 53 of 2026.
    expect(isoWeekKey({ year: 2027, month: 1, day: 1 })).toBe("2026-W53");
    expect(isoWeekKey({ year: 2027, month: 1, day: 4 })).toBe("2027-W01");
  });

  it("mondayOfWeek returns the Monday of the containing week", () => {
    expect(mondayOfWeek({ year: 2026, month: 12, day: 13 })).toEqual({ year: 2026, month: 12, day: 7 });
    expect(mondayOfWeek({ year: 2026, month: 12, day: 14 })).toEqual({ year: 2026, month: 12, day: 14 });
    expect(mondayOfWeek({ year: 2027, month: 1, day: 1 })).toEqual({ year: 2026, month: 12, day: 28 });
  });

  it("weekToSettle on Monday settles the previous full week", () => {
    // Monday 2026-12-14 00:05 Taipei: settle week 2026-W50 (Mon 12/07 – Sun 12/13).
    const now = new Date("2026-12-13T16:05:00Z"); // = 2026-12-14 00:05 Taipei
    const { weekKey, start, end } = weekToSettle(now);
    expect(weekKey).toBe("2026-W50");
    expect(start.toISOString()).toBe("2026-12-06T16:00:00.000Z"); // Mon 12/07 00:00 Taipei
    expect(end.toISOString()).toBe("2026-12-13T16:00:00.000Z"); // Mon 12/14 00:00 Taipei
  });
});

describe("rankWeeklyTop3 (pure ranking, same rules as the leaderboard)", () => {
  it("orders by completed questions desc, then correct answers desc, then earliest", () => {
    const rows = [
      agg({ userId: "u-low", displayName: "小明", completedQuestions: 10, correctAnswers: 10 }),
      agg({ userId: "u-top", displayName: "小華", completedQuestions: 40, correctAnswers: 30 }),
      agg({ userId: "u-tie", displayName: "小美", completedQuestions: 40, correctAnswers: 35 }),
      agg({ userId: "u-4", displayName: "阿哲", completedQuestions: 5, correctAnswers: 5 }),
    ];
    const winners = rankWeeklyTop3(rows);
    expect(winners.map((w) => w.displayName)).toEqual(["小美", "小華", "小明"]);
    expect(winners.map((w) => w.rank)).toEqual([1, 2, 3]);
    expect(winners.map((w) => w.frameCode)).toEqual(["champion-gold", "champion-silver", "champion-bronze"]);
  });

  it("returns fewer than 3 winners when fewer users completed exams, and none when empty", () => {
    const one = rankWeeklyTop3([agg({ userId: "u-1", displayName: "甲", completedQuestions: 3, correctAnswers: 3 })]);
    expect(one).toHaveLength(1);
    expect(one[0]?.rank).toBe(1);
    expect(one[0]?.frameCode).toBe("champion-gold");
    expect(rankWeeklyTop3([])).toEqual([]);
  });

  it("never invents users: winners come only from the input rows", () => {
    const winners = rankWeeklyTop3([agg({ userId: "u-1", displayName: "阿哲", completedQuestions: 5, correctAnswers: 3 })]);
    expect(winners.map((w) => w.displayName)).toEqual(["阿哲"]);
  });
});

describe("runWeeklyLeaderboardSettlement (fake store)", () => {
  const monday = new Date("2026-12-13T16:05:00Z"); // Monday 2026-12-14 00:05 Taipei

  it("awards the exclusive frames to the top 3 and records the week", async () => {
    const { store, awards, settled } = fakeStore({
      aggregates: [
        agg({ userId: "u-1", displayName: "小美", completedQuestions: 40, correctAnswers: 35 }),
        agg({ userId: "u-2", displayName: "小華", completedQuestions: 40, correctAnswers: 30 }),
        agg({ userId: "u-3", displayName: "小明", completedQuestions: 10, correctAnswers: 10 }),
        agg({ userId: "u-4", displayName: "阿哲", completedQuestions: 5, correctAnswers: 5 }),
      ],
    });
    const result = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(result.ran).toBe(true);
    if (result.ran) {
      expect(result.weekKey).toBe("2026-W50");
      expect(result.winners.map((w) => w.userId)).toEqual(["u-1", "u-2", "u-3"]);
    }
    expect(awards).toEqual([
      { weekKey: "2026-W50", userId: "u-1", frameCode: "champion-gold" },
      { weekKey: "2026-W50", userId: "u-2", frameCode: "champion-silver" },
      { weekKey: "2026-W50", userId: "u-3", frameCode: "champion-bronze" },
    ]);
    expect(settled.has("2026-W50")).toBe(true);
  });

  it("re-running the same week awards nothing (idempotent)", async () => {
    const { store, awards } = fakeStore({
      aggregates: [agg({ userId: "u-1", displayName: "小美", completedQuestions: 40, correctAnswers: 35 })],
    });
    const first = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(first.ran).toBe(true);
    expect(awards).toHaveLength(1);
    const second = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(second.ran).toBe(false);
    if (!second.ran) expect(second.reason).toBe("already-settled");
    expect(awards).toHaveLength(1);
  });

  it("returns already-settled when the week was settled before", async () => {
    const { store, awards } = fakeStore({
      aggregates: [agg({ userId: "u-1", displayName: "小美", completedQuestions: 40, correctAnswers: 35 })],
      alreadySettled: true,
    });
    const result = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(result.ran).toBe(false);
    expect(awards).toHaveLength(0);
  });

  it("settles with no winners when nobody completed an exam that week", async () => {
    const { store, awards } = fakeStore({ aggregates: [] });
    const result = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(result.ran).toBe(true);
    if (result.ran) expect(result.winners).toEqual([]);
    expect(awards).toHaveLength(0);
  });

  it("reports migration-missing when the settlement tables do not exist", async () => {
    const store: WeeklySettlementStore = {
      async hasSettlement() {
        const err = new Error('relation "weekly_leaderboard_settlements" does not exist') as Error & { code?: string };
        err.code = "42P01";
        throw err;
      },
      async weekAggregates() {
        return [];
      },
      async award() {
        return false;
      },
    };
    const result = await runWeeklyLeaderboardSettlement({ now: monday, store });
    expect(result.ran).toBe(false);
    if (!result.ran) expect(result.reason).toBe("migration-missing");
  });
});

describe("POST /shop/frames/:code/buy (mocked db + economy)", () => {
  beforeEach(() => {
    mockGrantNova.mockReset();
    mockNovaBalance.mockReset();
    mockDb.selectRows = [];
    mockDb.insertRows = [{ id: "frame-row-1" }];
    mockDb.selectCalls = 0;
    mockDb.insertCalls = 0;
    mockGrantNova.mockResolvedValue({ applied: true, balance: 150 });
    mockNovaBalance.mockResolvedValue(150);
  });

  const ctx = { requireUser: () => ({ userId: "u-1" }), params: { code: "mint-ring" } } as never;

  it("deducts the frame price via grantNova and records ownership", async () => {
    mockDb.selectRows = []; // not owned yet
    const res = await buyRoute?.handler(ctx);
    expect(mockGrantNova).toHaveBeenCalledTimes(1);
    expect(mockGrantNova).toHaveBeenCalledWith(
      expect.objectContaining({ userId: "u-1", amount: -50, idempotencyKey: "avatar-frame:u-1:mint-ring" }),
    );
    expect(mockDb.insertCalls).toBe(1);
    expect(res).toEqual({ owned: true, frameCode: "mint-ring", balance: 150 });
  });

  it("blocks a second purchase of an owned frame without charging (no double-charge)", async () => {
    mockDb.selectRows = [{ id: "existing" }]; // already owned
    await expect(buyRoute?.handler(ctx)).rejects.toMatchObject({ message: expect.stringContaining("已經擁有這個頭像框") });
    expect(mockGrantNova).not.toHaveBeenCalled();
    expect(mockDb.insertCalls).toBe(0);
  });

  it("rejects buying an exclusive weekly frame (not sold in the shop)", async () => {
    const exclusiveCtx = { requireUser: () => ({ userId: "u-1" }), params: { code: "champion-gold" } } as never;
    await expect(buyRoute?.handler(exclusiveCtx)).rejects.toMatchObject({ message: expect.stringContaining("不在商店販售") });
    expect(mockGrantNova).not.toHaveBeenCalled();
    expect(mockDb.insertCalls).toBe(0);
  });

  it("does not record ownership when the Nova charge fails (insufficient balance)", async () => {
    mockDb.selectRows = [];
    const err = new Error("Nova 點數不足") as Error & { code?: string };
    err.code = "NOVA_INSUFFICIENT";
    mockGrantNova.mockRejectedValue(err);
    await expect(buyRoute?.handler(ctx)).rejects.toMatchObject({ code: "NOVA_INSUFFICIENT" });
    expect(mockDb.insertCalls).toBe(0);
  });

  it("returns 404 for an unknown frame code", async () => {
    const unknownCtx = { requireUser: () => ({ userId: "u-1" }), params: { code: "nope" } } as never;
    await expect(buyRoute?.handler(unknownCtx)).rejects.toMatchObject({ message: "找不到這個頭像框" });
    expect(mockGrantNova).not.toHaveBeenCalled();
  });
});

describe("GET /shop + equip (mocked db)", () => {
  beforeEach(() => {
    mockNovaBalance.mockReset();
    mockNovaBalance.mockResolvedValue(200);
    mockDb.selectRows = [];
  });

  it("returns the catalog with owned/equipped flags and the balance", async () => {
    const res = await shopRoute?.handler({ requireUser: () => ({ userId: "u-1" }) } as never) as {
      balance: number; frames: Array<{ code: string; owned: boolean; equipped: boolean; source: string }>; migrationMissing: boolean;
    };
    expect(res.balance).toBe(200);
    expect(res.migrationMissing).toBe(false);
    expect(res.frames).toHaveLength(11);
    expect(res.frames.find((f) => f.code === "mint-ring")?.owned).toBe(false);
    expect(res.frames.find((f) => f.code === "champion-gold")?.source).toBe("weekly_top3");
  });

  it("equip rejects a frame the user does not own", async () => {
    mockDb.selectRows = []; // not owned
    await expect(equipRoute?.handler({ requireUser: () => ({ userId: "u-1" }), params: { code: "mint-ring" } } as never)).rejects.toMatchObject({
      message: expect.stringContaining("尚未擁有"),
    });
  });
});

describe("POST /shop/avatar/:choice (avatar-change limit)", () => {
  const choiceRoute = routes.find((r) => r.path === "/shop/avatar/:choice" && r.method === "POST");

  beforeEach(() => {
    mockReserveAvatarChange.mockReset();
    mockReserveAvatarChange.mockResolvedValue({ release: vi.fn() });
    mockDb.selectRows = [];
  });

  const choiceCtx = (choice: string) => ({ requireUser: () => ({ userId: "u-1" }), params: { choice } }) as never;

  it("changing to a different built-in avatar consumes one avatar change (same 2/day counter as uploads)", async () => {
    mockDb.selectRows = [{ avatarChoice: "initial" }];
    const res = await choiceRoute?.handler(choiceCtx("fox"));
    expect(mockReserveAvatarChange).toHaveBeenCalledTimes(1);
    expect(mockReserveAvatarChange).toHaveBeenCalledWith("u-1");
    expect(res).toEqual({ avatarChoice: "fox", label: "狐狸" });
  });

  it("picking the avatar already equipped does not consume a change", async () => {
    mockDb.selectRows = [{ avatarChoice: "fox" }];
    const res = await choiceRoute?.handler(choiceCtx("fox"));
    expect(mockReserveAvatarChange).not.toHaveBeenCalled();
    expect(res).toEqual({ avatarChoice: "fox", label: "狐狸" });
  });

  it("blocks the change when the free daily limit is hit (QUOTA_EXHAUSTED)", async () => {
    mockDb.selectRows = [{ avatarChoice: "initial" }];
    const err = new Error("今日更換頭像已達上限（2 次）") as Error & { code?: string };
    err.code = "QUOTA_EXHAUSTED";
    mockReserveAvatarChange.mockRejectedValue(err);
    await expect(choiceRoute?.handler(choiceCtx("panda"))).rejects.toMatchObject({ code: "QUOTA_EXHAUSTED" });
  });

  it("rejects an unknown avatar choice without consuming a change", async () => {
    await expect(choiceRoute?.handler(choiceCtx("nope"))).rejects.toMatchObject({ message: expect.stringContaining("沒有這個頭像選擇") });
    expect(mockReserveAvatarChange).not.toHaveBeenCalled();
  });
});

describe("wiring (source assertions)", () => {
  const queueSrc = read("src/server/queue.ts");
  const routerSrc = read("src/server/router.ts");
  const appShellSrc = read("src/components/AppShell.tsx");
  const globalsCss = read("src/app/globals.css");
  const shopPageSrc = read("src/app/(app)/shop/page.tsx");
  const leaderboardSrc = read("src/components/Leaderboard.tsx");
  const userAvatarSrc = read("src/components/UserAvatar.tsx");
  const migrationSrc = read("drizzle/0191_avatar_frames_shop.sql");

  it("registers the weekly settlement cron task (weekly, Monday 00:05)", () => {
    expect(queueSrc).toContain('"weekly_leaderboard_settlement"');
    expect(queueSrc).toContain("runWeeklyLeaderboardSettlement");
    expect(queueSrc).toContain("每週一 00:05");
  });

  it("registers the avatar-shop routes and adds the shop nav entry", () => {
    expect(routerSrc).toContain('import("./routes/avatar-shop-routes")');
    expect(appShellSrc).toContain('{ href: "/shop", label: "商店", icon: "shop" }');
  });

  it("defines CSS for every frame code, with keyframes for the animated ones", () => {
    for (const f of ALL_FRAMES) expect(globalsCss).toContain(`.avatar-frame-${f.code}`);
    expect(globalsCss).toContain("@keyframes avatar-frame-shimmer");
    expect(globalsCss).toContain("@keyframes avatar-frame-glow");
    expect(globalsCss).toContain("@keyframes avatar-frame-hue");
    expect(globalsCss).toContain("@keyframes avatar-frame-glow-gold");
  });

  it("the shop page previews each frame on the user's own avatar and has buy/equip actions", () => {
    expect(shopPageSrc).toContain("<AvatarFrame");
    expect(shopPageSrc).toContain("<UserAvatar");
    expect(shopPageSrc).toContain("/shop/frames/${code}/buy");
    expect(shopPageSrc).toContain("/shop/frames/${code}/equip");
    expect(shopPageSrc).toContain("Nova 不足");
    expect(shopPageSrc).toContain("每週限定");
  });

  it("the leaderboard passes avatar choice + equipped frame into UserAvatar", () => {
    expect(leaderboardSrc).toContain("avatarChoice={entry.avatarChoice}");
    expect(leaderboardSrc).toContain("frameCode={entry.equippedFrameCode}");
    expect(userAvatarSrc).toContain("avatarChoice");
    expect(userAvatarSrc).toContain("frameCode");
    expect(userAvatarSrc).toContain("AvatarFrame");
  });

  it("migration 0191 creates the three tables idempotently", () => {
    expect(migrationSrc).toContain('CREATE TABLE IF NOT EXISTS "user_avatar_frames"');
    expect(migrationSrc).toContain('CREATE TABLE IF NOT EXISTS "user_avatar_settings"');
    expect(migrationSrc).toContain('CREATE TABLE IF NOT EXISTS "weekly_leaderboard_settlements"');
    expect(migrationSrc).toContain('CREATE UNIQUE INDEX IF NOT EXISTS "user_avatar_frame_uq"');
    expect(migrationSrc).toContain('CREATE UNIQUE INDEX IF NOT EXISTS "weekly_settlement_week_uq"');
  });

  it("equipped frame reaches every avatar surface (nav, profile, public card, PK)", () => {
    const authRoutesSrc = read("src/server/routes/auth-routes.ts");
    const pkRoutesSrc = read("src/server/routes/pk-routes.ts");
    const layoutSrc = read("src/app/(app)/layout.tsx");
    const profileSrc = read("src/app/(app)/profile/page.tsx");
    const novaSrc = read("src/app/(public)/nova/[novaId]/page.tsx");
    const pkPageSrc = read("src/app/(app)/pk/page.tsx");
    const avatarDisplaySrc = read("src/server/avatar-display.ts");
    // Shared helper exists and tolerates the pre-migration (missing table) case.
    expect(avatarDisplaySrc).toContain("fetchAvatarDisplay");
    expect(avatarDisplaySrc).toContain("isMissingRelationError");
    expect(avatarDisplaySrc).toContain("user_avatar_settings");
    // /auth/me (nav + profile + PK self) and the public profile return the frame.
    expect(authRoutesSrc).toContain("avatarChoice: avatar.avatarChoice");
    expect(authRoutesSrc).toContain("equippedFrameCode: avatar.equippedFrameCode");
    // PK match players carry the frame; bots get the default.
    expect(pkRoutesSrc).toContain("avatarByUserId");
    expect(pkRoutesSrc).toContain("equippedFrameCode: avatar?.equippedFrameCode ?? null");
    // Server layout loads the frame into the shell user; AppShell renders it.
    expect(layoutSrc).toContain("fetchAvatarDisplay");
    expect(appShellSrc).toContain("equippedFrameCode?: string | null");
    expect(appShellSrc).toContain("frameCode={user.equippedFrameCode}");
    // Profile page, public card and PK player card pass the frame into UserAvatar.
    expect(profileSrc).toContain("frameCode={me.data?.user.equippedFrameCode}");
    expect(novaSrc).toContain("frameCode={data.equippedFrameCode}");
    expect(pkPageSrc).toContain("frameCode={player?.equippedFrameCode}");
  });
});
