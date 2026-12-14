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

import { ALL_FRAMES, EXCLUSIVE_FRAMES, SHOP_FRAMES, getAvatarFrame, isPurchasableFrame } from "@/lib/avatar-frames";
import { NAME_STYLE_COSMETICS, TITLE_COSMETICS } from "@/lib/cosmetics";
import { DEFAULT_ROBOT_VARIANTS, defaultRobotVariant } from "@/lib/default-robot";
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
  it("has 14 premium shop frames, all with a positive Nova price and purchasable", () => {
    expect(SHOP_FRAMES).toHaveLength(14);
    for (const f of SHOP_FRAMES) {
      expect(f.priceNova).toBeGreaterThan(0);
      expect(isPurchasableFrame(f)).toBe(true);
      expect(f.source).toBe("shop");
    }
    expect(new Set(SHOP_FRAMES.map((f) => f.code)).size).toBe(14);
    // Existing owners keep their frames: the original 8 codes are preserved.
    for (const code of ["mint-ring", "gold-ring", "sakura-ring", "ocean-ring", "violet-ring", "shimmer", "glow-pulse", "rainbow-flow"]) {
      expect(getAvatarFrame(code), code).not.toBeNull();
    }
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

  it("only expensive shop frames are animated; cheap/mid frames are refined static", () => {
    expect(ALL_FRAMES).toHaveLength(23);
    const sorted = [...SHOP_FRAMES].sort((a, b) => a.priceNova - b.priceNova);
    for (const f of sorted) {
      if (f.priceNova < 260) {
        expect(f.kind, f.code).toBe("static");
        expect(f.animationTier, f.code).toBe(0);
        expect(f.motion, f.code).toBe("static");
      } else {
        expect(f.kind, f.code).toBe("animated");
        expect(f.animationTier, f.code).toBeGreaterThanOrEqual(2);
      }
    }
    for (let i = 1; i < sorted.length; i += 1) {
      expect(sorted[i].animationTier).toBeGreaterThanOrEqual(sorted[i - 1].animationTier);
    }
    expect(SHOP_FRAMES[0].animationLabel).toBe("精緻靜態");
    expect(SHOP_FRAMES.at(-1)?.animationLabel).toBe("旗艦動態");
    for (const f of EXCLUSIVE_FRAMES) expect(f.kind).toBe("animated");
    // Exclusive top-3 are animated and clearly different motions.
    expect(new Set(EXCLUSIVE_FRAMES.map((f) => f.motion)).size).toBe(3);
    expect(EXCLUSIVE_FRAMES.map((f) => f.motion)).toEqual(["crown-bounce-shine", "moon-star-orbit", "book-flip-medal-swing"]);
  });

  it("no selectable builtin avatars; default robot is deterministic", () => {
    const framesLib = read("src/lib/avatar-frames.ts");
    expect(framesLib).not.toContain("BUILTIN_AVATARS");
    expect(getAvatarFrame("champion-gold")?.rank).toBe(1);
    expect(getAvatarFrame("mint-ring")?.priceNova).toBe(50);
    expect(getAvatarFrame("nope")).toBeNull();
    expect(DEFAULT_ROBOT_VARIANTS).toHaveLength(3);
    expect(defaultRobotVariant("user-123")).toBe(defaultRobotVariant("user-123"));
    expect(DEFAULT_ROBOT_VARIANTS).toContain(defaultRobotVariant("user-123"));
  });

  it("titles and name styles catalogs are real and priced", () => {
    expect(TITLE_COSMETICS.length).toBeGreaterThanOrEqual(10);
    expect(NAME_STYLE_COSMETICS.length).toBeGreaterThanOrEqual(8);
    expect(new Set(TITLE_COSMETICS.map((t) => t.code)).size).toBe(TITLE_COSMETICS.length);
    expect(new Set(NAME_STYLE_COSMETICS.map((t) => t.code)).size).toBe(NAME_STYLE_COSMETICS.length);
    for (const t of [...TITLE_COSMETICS, ...NAME_STYLE_COSMETICS]) expect(t.priceNova).toBeGreaterThan(0);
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
      balance: number; frames: Array<{ code: string; owned: boolean; equipped: boolean; source: string }>; titles: unknown[]; nameStyles: unknown[]; migrationMissing: boolean;
    };
    expect(res.balance).toBe(200);
    expect(res.migrationMissing).toBe(false);
    expect(res.frames).toHaveLength(23);
    expect((res as { builtinAvatars?: unknown }).builtinAvatars).toBeUndefined();
    expect(res.titles).toHaveLength(TITLE_COSMETICS.length);
    expect(res.nameStyles).toHaveLength(NAME_STYLE_COSMETICS.length);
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

describe("wiring (source assertions)", () => {
  const queueSrc = read("src/server/queue.ts");
  const routerSrc = read("src/server/router.ts");
  const appShellSrc = read("src/components/AppShell.tsx");
  const globalsCss = read("src/app/globals.css");
  const shopPageSrc = read("src/app/(app)/shop/page.tsx");
  const leaderboardSrc = read("src/components/Leaderboard.tsx");
  const userAvatarSrc = read("src/components/UserAvatar.tsx");
  const migrationSrc = read("drizzle/0191_avatar_frames_shop.sql");

  it("registers the monthly settlement cron task (monthly, 1st 00:05); weekly deprecated", () => {
    expect(queueSrc).toContain('"weekly_leaderboard_settlement"');
    expect(queueSrc).toContain("runMonthlyLeaderboardSettlement");
    expect(queueSrc).toContain("每月 1 日 00:05");
  });

  it("registers the avatar-shop routes and adds the shop nav entry", () => {
    expect(routerSrc).toContain('import("./routes/avatar-shop-routes")');
    expect(appShellSrc).toContain('{ href: "/shop", label: "商店", icon: "shop" }');
  });

  it("renders SVG sticker decorations for every frame code, with reduced-motion CSS", () => {
    const frameSrc = read("src/components/AvatarFrame.tsx");
    for (const f of ALL_FRAMES) expect(frameSrc).toContain(`case "${f.code}"`);
    expect(globalsCss).toContain("avatar-sticker-float");
    expect(globalsCss).toContain("prefers-reduced-motion");
    expect(globalsCss).toContain("cosmetic-name-flow");
  });

  it("the shop page previews each frame on the user's own avatar and has buy/equip actions", () => {
    expect(shopPageSrc).toContain("<AvatarFrame");
    expect(shopPageSrc).toContain("<UserAvatar");
    expect(shopPageSrc).toContain("/shop/frames/${code}/buy");
    expect(shopPageSrc).toContain("/shop/frames/${code}/equip");
    expect(shopPageSrc).toContain("Nova 不足");
    expect(shopPageSrc).toContain("每月限定");
    expect(shopPageSrc).toContain("寶箱專屬");
  });

  it("the leaderboard passes avatar choice + equipped frame into UserAvatar", () => {
    expect(leaderboardSrc).toContain("chestAvatarCode={entry.equippedChestAvatarCode}");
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

describe("Wei 2026-12-14 batch wiring", () => {
  it("bottom nav is 個人設定, header share replaces 功能總覽, homepage share removed", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('{ href: "/profile", label: "個人設定", icon: "profile" }');
    expect(shell).not.toContain('label: "我的 Nova"');
    expect(shell).toContain('<ShareInviteButton source="header" variant="header" />');
    // Top-right header avatar is bigger (Wei 2026-12-14).
    expect(shell).toContain("size={38}");
    expect(shell).not.toContain("size={24}");
    const shop = read("src/app/(app)/shop/page.tsx");
    expect(shop).toContain("精緻頭像框");
    expect(shop).toContain("260 Nova 起才有豪華動態");
    expect(shop).not.toContain("全部都會動");
    expect(shell).not.toContain('href="/features"');
    expect(read("src/app/(app)/dashboard/page.tsx")).not.toContain("ShareInviteButton");
    expect(read("src/lib/support-form.ts")).toContain("在「個人設定」頁面可以找到");
    expect(read("src/server/ai-chat-rules.ts")).toContain('{ path: "/profile", label: "個人設定" }');
  });

  it("shop is upload-only with titles and name styles, no builtin picker", () => {
    const shop = read("src/app/(app)/shop/page.tsx");
    expect(shop).toContain("自己上傳就好；沒有上傳時會顯示預設機器人");
    expect(shop).toContain('"/account/avatar", form');
    expect(shop).toContain("🏷️ 稱號");
    expect(shop).toContain("✨ 名稱流動樣式");
    expect(shop).not.toContain("builtinAvatars");
    expect(shop).not.toContain("pickAvatar");
    const userAvatar = read("src/components/UserAvatar.tsx");
    expect(userAvatar).toContain("DefaultRobotAvatar");
    expect(userAvatar).toContain("uploadedAvatarUrl");
  });

  it("leaderboard API + row carry title and name style", () => {
    const routesSrc = read("src/server/routes/leaderboard-routes.ts");
    expect(routesSrc).toContain("equippedTitleCode");
    expect(routesSrc).toContain("equippedNameStyleCode");
    const row = read("src/components/Leaderboard.tsx");
    expect(row).toContain("TitleBadge");
    expect(row).toContain("CosmeticName");
    expect(row).toContain("myOutside");
  });

  it("migration 0205 is idempotent and code tolerates it missing", () => {
    const mig = read("drizzle/0205_titles_name_styles.sql");
    expect(mig).toContain('CREATE TABLE IF NOT EXISTS "user_cosmetic_items"');
    expect(mig).toContain('ADD COLUMN IF NOT EXISTS "equipped_title_code"');
    expect(mig).toContain('CREATE UNIQUE INDEX IF NOT EXISTS "user_cosmetic_item_uq"');
    const display = read("src/server/avatar-display.ts");
    expect(display).toContain("isMissingColumnError");
    expect(read("src/server/routes/avatar-shop-routes.ts")).toContain("cosmeticsMigrationMissing");
  });
});

describe("cosmetics buy/equip/unequip + avatar pick rejection (mocked db)", () => {
  const buyCosmetic = routes.find((r) => r.path === "/shop/cosmetics/:kind/:code/buy");
  const equipCosmetic = routes.find((r) => r.path === "/shop/cosmetics/:kind/:code/equip");
  const unequipCosmetic = routes.find((r) => r.path === "/shop/cosmetics/:kind/unequip");
  const pickRoute = routes.find((r) => r.path === "/shop/avatar/:choice");

  beforeEach(() => {
    mockGrantNova.mockReset();
    mockNovaBalance.mockReset();
    mockDb.selectRows = [];
    mockDb.insertRows = [{ id: "cosmetic-row-1" }];
    mockDb.insertCalls = 0;
    mockGrantNova.mockResolvedValue({ applied: true, balance: 120 });
    mockNovaBalance.mockResolvedValue(120);
  });

  it("buying a title deducts Nova once with idempotency key", async () => {
    const res = await buyCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "title", code: "word-hunter" } } as never);
    expect(mockGrantNova).toHaveBeenCalledWith(expect.objectContaining({ amount: -80, idempotencyKey: "cosmetic:title:u-1:word-hunter" }));
    expect(res).toMatchObject({ owned: true, kind: "title", code: "word-hunter" });
  });

  it("double-buy is blocked without charging", async () => {
    mockDb.selectRows = [{ id: "existing" }];
    await expect(buyCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "name_style", code: "mint-flow" } } as never))
      .rejects.toMatchObject({ message: expect.stringContaining("已經擁有") });
    expect(mockGrantNova).not.toHaveBeenCalled();
  });

  it("insufficient balance does not record ownership", async () => {
    const err = new Error("Nova 點數不足") as Error & { code?: string };
    err.code = "NOVA_INSUFFICIENT";
    mockGrantNova.mockRejectedValue(err);
    await expect(buyCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "title", code: "star-scholar" } } as never))
      .rejects.toMatchObject({ code: "NOVA_INSUFFICIENT" });
    expect(mockDb.insertCalls).toBe(0);
  });

  it("equip requires ownership; unequip clears", async () => {
    mockDb.selectRows = [];
    await expect(equipCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "title", code: "word-hunter" } } as never))
      .rejects.toMatchObject({ message: expect.stringContaining("尚未擁有") });
    mockDb.selectRows = [{ id: "owned" }];
    await expect(equipCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "title", code: "word-hunter" } } as never))
      .resolves.toMatchObject({ equipped: true, code: "word-hunter" });
    await expect(unequipCosmetic?.handler({ requireUser: () => ({ userId: "u-1" }), params: { kind: "title" } } as never))
      .resolves.toMatchObject({ equipped: false, code: null });
  });

  it("avatar pick endpoint rejects builtin selection", async () => {
    await expect(pickRoute?.handler({ requireUser: () => ({ userId: "u-1" }), params: { choice: "fox" } } as never))
      .rejects.toMatchObject({ message: expect.stringContaining("不提供可選圖案") });
  });
});


describe("avatar upload display + name style + sandwich (Wei 2026-12-14 14:43)", () => {
  it("leaderboard returns avatarUrl and passes it to UserAvatar", () => {
    expect(read("src/server/routes/leaderboard-routes.ts")).toContain("avatarUrl: uploadedAvatarUrl(r.userId, r.avatarSeed)");
    expect(read("src/components/Leaderboard.tsx")).toContain("avatarUrl={entry.avatarUrl}");
  });

  it("uploaded image failure retries once then surfaces an error, not silent robot", () => {
    const src = read("src/components/UserAvatar.tsx");
    expect(src).toContain("retryCount < 1");
    expect(src).toContain("onImageError?.()");
    expect(src).toContain("上傳頭像載入失敗");
    expect(read("src/app/(app)/shop/page.tsx")).toContain("verifyAvatarImageLoads");
    expect(read("src/app/(app)/profile/page.tsx")).toContain("avatarSeedOverride");
    expect(read("src/components/AppShell.tsx")).toContain("effectiveAvatarSeed");
    expect(read("src/server/routes/auth-routes.ts")).toContain("儲存後讀取驗證失敗");
  });

  it("name styles are bold, flashing and flowing", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain("font-weight: 900");
    expect(css).toContain("cosmetic-name-flash");
    expect(css).toContain("cosmetic-name-underline");
  });

  it("homepage sandwich is a collapsed 3D stack with expand toggle", () => {
    const src = read("src/features/study/exam-vocabulary-review-section.tsx");
    expect(src).toContain('data-sandwich-stack="collapsed"');
    expect(src).toContain('data-sandwich-stack="expanded"');
    expect(src).toContain("展開全部");
    expect(src).toContain("收起，疊回三明治");
    expect(src).toContain("useState(false)");
  });
});
