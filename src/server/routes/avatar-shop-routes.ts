import { and, asc, desc, eq, gte, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { leaderboardCoupons, membershipHistory, memberships, novaAccounts, novaProExchangeTransactions, novaProExchangePlans, novaTransactions, userAvatarFrames, userAvatarSettings, userCosmeticItems } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, fail, notFound } from "../core";
import { getCommerceAccess, grantNova, novaBalance, requireCommerceAccess } from "../economy";
import { DECOR_BUNDLES, SHOP_BUNDLES, bundleItem, bundlePrice, pickBundlePlan } from "@/lib/shop-bundles";
import { ALL_FRAMES, getAvatarFrame, isPurchasableFrame } from "@/lib/avatar-frames";
import { CHEST_NAME_STYLES, CHEST_TITLES, NAME_STYLE_COSMETICS, TITLE_COSMETICS, getCosmetic, type CosmeticKind } from "@/lib/cosmetics";
import { isMissingColumnError, isMissingRelationError } from "../db-diagnostics";

/**
 * 商店（精緻頭像框 + 稱號 + 名稱流動樣式；低價靜態、高價動態）。
 *
 * Wei 2026-12-14：頭像不提供可選內建圖案，使用者自己上傳
 * （/account/avatar）；沒有上傳時顯示預設機器人。舊的
 * POST /shop/avatar/:choice 直接拒絕，不再讓人選內建頭像。
 *
 * - GET /shop：框／稱號／名稱樣式目錄（含擁有／裝備狀態）+ Nova 餘額。
 * - POST /shop/frames/:code/buy|equip、/shop/frames/unequip：頭像框。
 * - POST /shop/cosmetics/:kind/:code/buy|equip、
 *   /shop/cosmetics/:kind/unequip：稱號（title）／名稱樣式（name_style）。
 *   先查擁有狀態，已擁有不重複扣點；餘額不足由 grantNova 擋下。
 *
 * 0191／0205 遷移還沒跑時：GET 回傳目錄 + migrationMissing /
 * cosmeticsMigrationMissing 提示，買／裝備回報請先執行遷移，
 * 不扣點、不當機；排行榜照常運作。
 */

export type ShopFrameView = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  kind: "static" | "animated";
  animationTier: 0 | 2 | 3;
  animationLabel: string;
  motion: string;
  source: "shop" | "weekly_top3" | "chest";
  rank?: 1 | 2 | 3;
  owned: boolean;
  equipped: boolean;
};

export type ShopCosmeticView = {
  kind: CosmeticKind;
  code: string;
  name: string;
  description: string;
  priceNova: number;
  icon?: string;
  badgeClass?: string;
  className?: string;
  owned: boolean;
  equipped: boolean;
};

export type ShopState = {
  balance: number;
  avatarChoice: string;
  equippedFrameCode: string | null;
  ownedFrameCodes: string[];
  frames: ShopFrameView[];
  titles: ShopCosmeticView[];
  nameStyles: ShopCosmeticView[];
  equippedTitleCode: string | null;
  equippedNameStyleCode: string | null;
  equippedChestAvatarCode: string | null;
  chestTitles: ShopCosmeticView[];
  chestNameStyles: ShopCosmeticView[];
  chestAvatars: Array<{ code: string; name: string; owned: boolean; equipped: boolean }>;
  migrationMissing: boolean;
  cosmeticsMigrationMissing: boolean;
};

function isMissingTableError(err: unknown): boolean {
  return isMissingRelationError(err, ["user_avatar_frames", "user_avatar_settings"]);
}

function isMissingCosmeticsSchemaError(err: unknown): boolean {
  return (
    isMissingRelationError(err, ["user_cosmetic_items", "user_avatar_settings"]) ||
    isMissingColumnError(err, "equipped_title_code", "user_avatar_settings") ||
    isMissingColumnError(err, "equipped_name_style_code", "user_avatar_settings") ||
    isMissingColumnError(err, "equipped_chest_avatar_code", "user_avatar_settings")
  );
}

const MIGRATION_MESSAGE = "頭像框功能尚未啟用：請先在 Neon 執行 drizzle/0191_avatar_frames_shop.sql";
const COSMETICS_MIGRATION_MESSAGE = "稱號與名稱樣式尚未啟用：請先在 Neon 執行 drizzle/0205_titles_name_styles.sql";

type AvatarState = {
  avatarChoice: string;
  equippedFrameCode: string | null;
  ownedFrameCodes: string[];
  equippedTitleCode: string | null;
  equippedNameStyleCode: string | null;
  equippedChestAvatarCode: string | null;
  ownedCosmetics: Array<{ kind: string; code: string }>;
  cosmeticsMigrationMissing: boolean;
};

async function readSettings(userId: string) {
  try {
    return (await db.select().from(userAvatarSettings).where(eq(userAvatarSettings.userId, userId)).limit(1))[0];
  } catch (err) {
    if (!isMissingCosmeticsSchemaError(err) || isMissingRelationError(err, ["user_avatar_settings"])) throw err;
    // 0205 未跑：稱號欄位不存在，退回舊欄位，框照常運作。
    const rows = await db
      .select({ userId: userAvatarSettings.userId, avatarChoice: userAvatarSettings.avatarChoice, equippedFrameCode: userAvatarSettings.equippedFrameCode })
      .from(userAvatarSettings)
      .where(eq(userAvatarSettings.userId, userId))
      .limit(1);
    return rows[0] ? { ...rows[0], equippedTitleCode: null, equippedNameStyleCode: null, equippedChestAvatarCode: null } : undefined;
  }
}

async function readUserAvatarState(userId: string): Promise<AvatarState> {
  const settings = await readSettings(userId);
  const owned = await db.select({ frameCode: userAvatarFrames.frameCode }).from(userAvatarFrames).where(eq(userAvatarFrames.userId, userId)).limit(100);
  let ownedCosmetics: Array<{ kind: string; code: string }> = [];
  let cosmeticsMigrationMissing = false;
  try {
    ownedCosmetics = await db
      .select({ kind: userCosmeticItems.kind, code: userCosmeticItems.code })
      .from(userCosmeticItems)
      .where(eq(userCosmeticItems.userId, userId))
      .limit(100);
  } catch (err) {
    if (!isMissingCosmeticsSchemaError(err)) throw err;
    cosmeticsMigrationMissing = true;
  }
  return {
    avatarChoice: settings?.avatarChoice ?? "initial",
    equippedFrameCode: settings?.equippedFrameCode ?? null,
    ownedFrameCodes: owned.map((o) => o.frameCode),
    equippedTitleCode: settings?.equippedTitleCode ?? null,
    equippedNameStyleCode: settings?.equippedNameStyleCode ?? null,
    equippedChestAvatarCode: settings?.equippedChestAvatarCode ?? null,
    ownedCosmetics,
    cosmeticsMigrationMissing,
  };
}

async function ensureAvatarSettings(userId: string) {
  await db.insert(userAvatarSettings).values({ userId }).onConflictDoNothing();
}


async function bundleViews(userId: string) {
  const access = await getCommerceAccess();
  // 點數不能買點數：PRO 方案價格必須 > 0，0／負價方案不進禮包（避免免費 PRO 洗雙倍獎勵）。
  const plans = access.proPurchaseEnabled
    ? (await db.select().from(novaProExchangePlans).where(eq(novaProExchangePlans.enabled, true)).orderBy(asc(novaProExchangePlans.days))).filter((p) => p.priceNova > 0 && p.days > 0)
    : [];
  let ownedFrames = new Set<string>();
  let ownedCosmetics = new Set<string>();
  let migrationMissing = false;
  try {
    const state = await readUserAvatarState(userId);
    ownedFrames = new Set(state.ownedFrameCodes);
    ownedCosmetics = new Set(state.ownedCosmetics.map((o) => `${o.kind}:${o.code}`));
    migrationMissing = state.cosmeticsMigrationMissing;
  } catch (err) {
    if (!isMissingTableError(err)) throw err;
    migrationMissing = true;
  }
  const bundles = SHOP_BUNDLES.map((def) => {
    const includesPro = def.planRank !== null;
    const plan = includesPro ? pickBundlePlan(plans, def.planRank) : null;
    const items = def.items.map((ref) => {
      const item = bundleItem(ref)!;
      const owned = ref.kind === "frame" ? ownedFrames.has(ref.code) : ownedCosmetics.has(`${ref.kind}:${ref.code}`);
      return { ...item, owned };
    });
    const allOwned = items.every((i) => i.owned);
    const priceNova = includesPro ? (plan ? bundlePrice(plan.priceNova, items) : null) : bundlePrice(0, items);
    const available = !migrationMissing && (!includesPro || Boolean(plan)) && !(allOwned && !includesPro);
    return {
      code: def.code, name: def.name, description: def.description, includesPro, available,
      reason: migrationMissing ? "商店資料表尚未啟用，請管理員先執行遷移。"
        : includesPro && !access.proPurchaseEnabled ? "Nova Pro 自行購買目前暫停，這個含 PRO 的禮包暫停販售；純裝飾包照常。"
        : includesPro && !plan ? "目前沒有可用的 PRO 方案，這個禮包暫停販售；純裝飾包照常。"
        : allOwned && !includesPro ? "這個禮包的裝飾你已經全部擁有，不用再買。"
        : null,
      plan: plan ? { id: plan.id, days: plan.days, priceNova: plan.priceNova } : null,
      items,
      priceNova,
    };
  });
  return { enabled: bundles.some((b) => b.available), reason: migrationMissing ? "商店資料表尚未啟用，請管理員先執行遷移。" : null, bundles };
}

async function couponViews(userId: string) {
  try {
    const rows = await db.select().from(leaderboardCoupons)
      .where(eq(leaderboardCoupons.userId, userId)).orderBy(desc(leaderboardCoupons.createdAt)).limit(24);
    const now = Date.now();
    return {
      migrationMissing: false,
      coupons: rows.map((c) => ({
        id: c.id, monthKey: c.monthKey, grade: c.grade, rank: c.rank, novaAmount: c.novaAmount,
        status: c.status === "available" && new Date(c.expiresAt).getTime() < now ? "expired" : c.status,
        redeemedChoice: c.redeemedChoice, bundleCode: c.bundleCode, expiresAt: c.expiresAt,
      })),
      decorBundles: DECOR_BUNDLES.map((b) => ({ code: b.code, name: b.name })),
    };
  } catch (err) {
    if (!isMissingRelationError(err, ["leaderboard_coupons"])) throw err;
    return { migrationMissing: true, coupons: [], decorBundles: DECOR_BUNDLES.map((b) => ({ code: b.code, name: b.name })) };
  }
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/shop",
    auth: "user",
    rate: { limit: 60, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const balance = await novaBalance(user.userId);
      let state: AvatarState;
      let migrationMissing = false;
      try {
        state = await readUserAvatarState(user.userId);
      } catch (err) {
        if (!isMissingTableError(err)) throw err;
        migrationMissing = true;
        state = {
          avatarChoice: "initial",
          equippedFrameCode: null,
          ownedFrameCodes: [],
          equippedTitleCode: null,
          equippedNameStyleCode: null,
          equippedChestAvatarCode: null,
          ownedCosmetics: [],
          cosmeticsMigrationMissing: true,
        };
      }
      const owned = new Set(state.ownedFrameCodes);
      const frames: ShopFrameView[] = ALL_FRAMES.map((f) => ({
        code: f.code,
        name: f.name,
        description: f.description,
        priceNova: f.priceNova,
        kind: f.kind,
        animationTier: f.animationTier,
        animationLabel: f.animationLabel,
        motion: f.motion,
        source: f.source,
        rank: f.rank,
        owned: owned.has(f.code),
        equipped: state.equippedFrameCode === f.code,
      }));
      const ownedCosmeticKeys = new Set(state.ownedCosmetics.map((o) => `${o.kind}:${o.code}`));
      const titles: ShopCosmeticView[] = TITLE_COSMETICS.map((t) => ({
        kind: "title",
        code: t.code,
        name: t.name,
        description: t.description,
        priceNova: t.priceNova,
        icon: t.icon,
        badgeClass: t.badgeClass,
        owned: ownedCosmeticKeys.has(`title:${t.code}`),
        equipped: state.equippedTitleCode === t.code,
      }));
      const nameStyles: ShopCosmeticView[] = NAME_STYLE_COSMETICS.map((t) => ({
        kind: "name_style",
        code: t.code,
        name: t.name,
        description: t.description,
        priceNova: t.priceNova,
        className: t.className,
        owned: ownedCosmeticKeys.has(`name_style:${t.code}`),
        equipped: state.equippedNameStyleCode === t.code,
      }));
      const result: ShopState = {
        balance,
        avatarChoice: state.avatarChoice,
        equippedFrameCode: state.equippedFrameCode,
        ownedFrameCodes: state.ownedFrameCodes,
        frames,
        titles,
        nameStyles,
        equippedTitleCode: state.equippedTitleCode,
        equippedNameStyleCode: state.equippedNameStyleCode,
        equippedChestAvatarCode: state.equippedChestAvatarCode,
        chestTitles: CHEST_TITLES.map((t) => ({ kind: "title" as const, code: t.code, name: t.name, description: t.description, priceNova: 0, icon: t.icon, badgeClass: t.badgeClass, owned: ownedCosmeticKeys.has(`title:${t.code}`), equipped: state.equippedTitleCode === t.code })),
        chestNameStyles: CHEST_NAME_STYLES.map((t) => ({ kind: "name_style" as const, code: t.code, name: t.name, description: t.description, priceNova: 0, className: t.className, owned: ownedCosmeticKeys.has(`name_style:${t.code}`), equipped: state.equippedNameStyleCode === t.code })),
        chestAvatars: [
          { code: "chest-silver-novi", name: "銀月 Novi 頭像" },
          { code: "chest-aurora-novi", name: "極光 Novi 頭像" },
          { code: "chest-legend-novi", name: "傳說 Novi 頭像" },
        ].map((a) => ({ ...a, owned: ownedCosmeticKeys.has(`avatar:${a.code}`), equipped: state.equippedChestAvatarCode === a.code })),
        migrationMissing,
        cosmeticsMigrationMissing: state.cosmeticsMigrationMissing,
      };
      return result;
    },
  }),


  route({
    method: "GET",
    path: "/shop/bundles",
    auth: "user",
    rate: { limit: 60, windowSec: 60 },
    handler: async (ctx) => bundleViews(ctx.requireUser().userId),
  }),

  route({
    method: "POST",
    path: "/shop/bundles/:code/buy",
    auth: "user",
    rate: { limit: 20, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const def = SHOP_BUNDLES.find((b) => b.code === ctx.params.code);
      if (!def) throw notFound("找不到這個禮包");
      const includesPro = def.planRank !== null;
      // 純裝飾包不含 PRO，PRO 自行購買暫停時照常可買。
      if (includesPro) await requireCommerceAccess("pro_purchase");
      const body = await ctx.json(z.object({ requestId: z.string().uuid() }));
      const result = await db.transaction(async (tx) => {
        const priorTx = (await tx.select().from(novaTransactions).where(eq(novaTransactions.idempotencyKey, `bundle:${body.requestId}`)).limit(1))[0];
        if (priorTx) {
          if (priorTx.userId !== user.userId) throw badRequest("此購買請求識別碼已被使用");
          return { already: true, days: 0, priceNova: -priorTx.amount, balance: priorTx.balanceAfter, expiresAt: null as Date | null };
        }
        const plans = includesPro
          ? (await tx.select().from(novaProExchangePlans).where(eq(novaProExchangePlans.enabled, true)).orderBy(asc(novaProExchangePlans.days))).filter((p) => p.priceNova > 0 && p.days > 0)
          : [];
        const plan = includesPro ? pickBundlePlan(plans, def.planRank) : null;
        if (includesPro && !plan) throw badRequest("目前沒有可用的 PRO 方案，這個禮包暫停販售");
        const ownedFrameRows = await tx.select({ frameCode: userAvatarFrames.frameCode }).from(userAvatarFrames).where(eq(userAvatarFrames.userId, user.userId));
        const ownedCosmeticRows = await tx.select({ kind: userCosmeticItems.kind, code: userCosmeticItems.code }).from(userCosmeticItems).where(eq(userCosmeticItems.userId, user.userId));
        const ownedFrames = new Set(ownedFrameRows.map((r) => r.frameCode));
        const ownedCosmetics = new Set(ownedCosmeticRows.map((r) => `${r.kind}:${r.code}`));
        const items = def.items.map((ref) => ({ ...bundleItem(ref)!, owned: ref.kind === "frame" ? ownedFrames.has(ref.code) : ownedCosmetics.has(`${ref.kind}:${ref.code}`) }));
        const priceNova = bundlePrice(plan?.priceNova ?? 0, items);
        // 點數不能買點數／免費洗獎勵：禮包價格必須 > 0，且禮包永遠不發 Nova。
        if (priceNova <= 0) throw badRequest("這個禮包的裝飾你已經全部擁有，不用再買，不會扣點");
        await tx.insert(novaAccounts).values({ userId: user.userId }).onConflictDoNothing();
        const debited = await tx.update(novaAccounts)
          .set({ balance: sql`${novaAccounts.balance} - ${priceNova}`, lifetimeSpent: sql`${novaAccounts.lifetimeSpent} + ${priceNova}`, updatedAt: new Date() })
          .where(and(eq(novaAccounts.userId, user.userId), gte(novaAccounts.balance, priceNova)))
          .returning({ balance: novaAccounts.balance });
        if (!debited[0]) throw fail("NOVA_INSUFFICIENT");
        await tx.insert(novaTransactions).values({ userId: user.userId, amount: -priceNova, balanceAfter: debited[0].balance, reason: `購買禮包：${def.name}${plan ? `（含 Nova Pro ${plan.days} 天）` : "（純裝飾，不含 PRO）"}`, source: "shop_bundle", actorId: user.userId, idempotencyKey: `bundle:${body.requestId}` });
        for (const item of items) {
          if (item.owned) continue;
          if (item.kind === "frame") await tx.insert(userAvatarFrames).values({ userId: user.userId, frameCode: item.code, source: "shop_bundle" }).onConflictDoNothing();
          else await tx.insert(userCosmeticItems).values({ userId: user.userId, kind: item.kind, code: item.code, source: "shop_bundle" }).onConflictDoNothing();
        }
        let expiresAt: Date | null = null;
        if (plan) {
          await tx.insert(memberships).values({ userId: user.userId, tier: "free" }).onConflictDoNothing();
          const membership = (await tx.select().from(memberships).where(eq(memberships.userId, user.userId)).for("update").limit(1))[0];
          const now = new Date();
          const permanent = membership?.tier === "pro" && !membership.expiresAt;
          const base = membership?.tier === "pro" && membership.expiresAt && new Date(membership.expiresAt) > now ? new Date(membership.expiresAt) : now;
          expiresAt = permanent ? null : new Date(base.getTime() + plan.days * 86_400_000);
          if (!permanent) await tx.update(memberships).set({ tier: "pro", expiresAt, grantedBy: user.userId, updatedAt: now }).where(eq(memberships.userId, user.userId));
          await tx.insert(membershipHistory).values({ userId: user.userId, action: "extend", tier: "pro", days: plan.days, reason: `禮包 ${def.name} 含 Nova Pro ${plan.days} 天`, actorId: user.userId });
          await tx.insert(novaProExchangeTransactions).values({ userId: user.userId, days: plan.days, priceNova, idempotencyKey: body.requestId });
        }
        return { already: false, days: plan?.days ?? 0, priceNova, balance: debited[0].balance, expiresAt };
      });
      return { bundle: def.code, name: def.name, includesPro, ...result, balance: result.balance ?? await novaBalance(user.userId) };
    },
  }),

  route({
    method: "GET",
    path: "/shop/leaderboard-coupons",
    auth: "user",
    rate: { limit: 60, windowSec: 60 },
    handler: async (ctx) => couponViews(ctx.requireUser().userId),
  }),

  route({
    method: "POST",
    path: "/shop/leaderboard-coupons/:id/redeem",
    auth: "user",
    rate: { limit: 20, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        choice: z.enum(["nova", "bundle"]),
        bundleCode: z.string().max(60).optional(),
      }));
      let coupon;
      try {
        coupon = await db.transaction(async (tx) => {
          const row = (await tx.select().from(leaderboardCoupons)
            .where(and(eq(leaderboardCoupons.id, ctx.params.id), eq(leaderboardCoupons.userId, user.userId)))
            .for("update").limit(1))[0];
          if (!row) throw notFound("找不到這張專屬券（只能兌換自己的券）");
          if (row.status !== "available") throw badRequest("這張專屬券已經兌換過了");
          if (new Date(row.expiresAt).getTime() < Date.now()) throw badRequest("這張專屬券已過期");
          if (body.choice === "bundle") {
            const def = DECOR_BUNDLES.find((b) => b.code === body.bundleCode);
            if (!def) throw badRequest("專屬券只能兌換純裝飾禮包（櫻花裝飾包／海洋裝飾包），不能兌換含 PRO 的禮包");
            const ownedFrameRows = await tx.select({ frameCode: userAvatarFrames.frameCode }).from(userAvatarFrames).where(eq(userAvatarFrames.userId, user.userId));
            const ownedCosmeticRows = await tx.select({ kind: userCosmeticItems.kind, code: userCosmeticItems.code }).from(userCosmeticItems).where(eq(userCosmeticItems.userId, user.userId));
            const ownedFrames = new Set(ownedFrameRows.map((r) => r.frameCode));
            const ownedCosmetics = new Set(ownedCosmeticRows.map((r) => `${r.kind}:${r.code}`));
            const items = def.items.map((ref) => ({ ...bundleItem(ref)!, owned: ref.kind === "frame" ? ownedFrames.has(ref.code) : ownedCosmetics.has(`${ref.kind}:${ref.code}`) }));
            if (items.every((i) => i.owned)) throw badRequest("這個裝飾包你已經全部擁有，券還沒用掉，可以改領 Nova 點數或選另一個裝飾包");
            for (const item of items) {
              if (item.owned) continue;
              if (item.kind === "frame") await tx.insert(userAvatarFrames).values({ userId: user.userId, frameCode: item.code, source: "leaderboard_coupon" }).onConflictDoNothing();
              else await tx.insert(userCosmeticItems).values({ userId: user.userId, kind: item.kind, code: item.code, source: "leaderboard_coupon" }).onConflictDoNothing();
            }
            await tx.update(leaderboardCoupons).set({ status: "redeemed", redeemedChoice: "bundle", bundleCode: def.code, redeemedAt: new Date() }).where(eq(leaderboardCoupons.id, row.id));
            return { choice: "bundle" as const, bundleCode: def.code, bundleName: def.name, novaAmount: 0, balance: null as number | null };
          }
          // 領 Nova：來源 leaderboard_coupon 不在排行榜計分白名單，不洗榜；券不可購買。
          await tx.insert(novaAccounts).values({ userId: user.userId }).onConflictDoNothing();
          const credited = await tx.update(novaAccounts)
            .set({ balance: sql`${novaAccounts.balance} + ${row.novaAmount}`, lifetimeEarned: sql`${novaAccounts.lifetimeEarned} + ${row.novaAmount}`, updatedAt: new Date() })
            .where(eq(novaAccounts.userId, user.userId))
            .returning({ balance: novaAccounts.balance });
          await tx.insert(novaTransactions).values({ userId: user.userId, amount: row.novaAmount, balanceAfter: credited[0].balance, reason: `排行榜前 5 名專屬券：${row.monthKey} 高${["", "一", "二", "三"][row.grade] ?? row.grade}第 ${row.rank} 名`, source: "leaderboard_coupon", actorId: user.userId, idempotencyKey: `leaderboard-coupon:${row.id}` });
          await tx.update(leaderboardCoupons).set({ status: "redeemed", redeemedChoice: "nova", redeemedAt: new Date() }).where(eq(leaderboardCoupons.id, row.id));
          return { choice: "nova" as const, bundleCode: null, bundleName: null, novaAmount: row.novaAmount, balance: credited[0].balance };
        });
      } catch (err) {
        if (isMissingRelationError(err, ["leaderboard_coupons"])) throw badRequest("專屬券資料表尚未啟用，請管理員先在 Neon 執行 drizzle/0234_leaderboard_coupons.sql");
        throw err;
      }
      return { redeemed: true, ...coupon, balance: coupon.balance ?? await novaBalance(user.userId) };
    },
  }),

  route({
    method: "POST",
    path: "/shop/frames/:code/buy",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const code = ctx.params.code;
      const frame = getAvatarFrame(code);
      if (!frame) throw notFound("找不到這個頭像框");
      if (!isPurchasableFrame(frame)) {
        throw badRequest("這個頭像框不在商店販售（排行榜／寶箱專屬）");
      }
      try {
        const owned = await db
          .select({ id: userAvatarFrames.id })
          .from(userAvatarFrames)
          .where(and(eq(userAvatarFrames.userId, user.userId), eq(userAvatarFrames.frameCode, code)))
          .limit(1);
        if (owned[0]) throw fail("NOVA_ITEM_OWNED", { message: "你已經擁有這個頭像框了，不會重複扣點" });
      } catch (err) {
        if (isMissingTableError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: MIGRATION_MESSAGE });
        throw err;
      }

      // grantNova 是原子且冪等的：餘額不足直接擋下（NOVA_INSUFFICIENT），
      // 同一個 idempotencyKey 重打不會重複扣點。
      await grantNova({
        userId: user.userId,
        amount: -frame.priceNova,
        reason: `購買頭像框：${frame.name}`,
        source: "shop",
        idempotencyKey: `avatar-frame:${user.userId}:${code}`,
      });

      const rows = await db
        .insert(userAvatarFrames)
        .values({ userId: user.userId, frameCode: code, source: "shop" })
        .onConflictDoNothing()
        .returning({ id: userAvatarFrames.id });
      if (!rows[0]) throw fail("NOVA_ITEM_OWNED", { message: "你已經擁有這個頭像框了" });
      return { owned: true, frameCode: code, balance: await novaBalance(user.userId) };
    },
  }),

  route({
    method: "POST",
    path: "/shop/frames/:code/equip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const code = ctx.params.code;
      const frame = getAvatarFrame(code);
      if (!frame) throw notFound("找不到這個頭像框");
      try {
        const owned = await db
          .select({ id: userAvatarFrames.id })
          .from(userAvatarFrames)
          .where(and(eq(userAvatarFrames.userId, user.userId), eq(userAvatarFrames.frameCode, code)))
          .limit(1);
        if (!owned[0]) throw badRequest("你尚未擁有這個頭像框");
        await ensureAvatarSettings(user.userId);
        await db
          .update(userAvatarSettings)
          .set({ equippedFrameCode: code, updatedAt: new Date() })
          .where(eq(userAvatarSettings.userId, user.userId));
      } catch (err) {
        if (isMissingTableError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: MIGRATION_MESSAGE });
        throw err;
      }
      return { equipped: true, frameCode: code };
    },
  }),

  route({
    method: "POST",
    path: "/shop/frames/unequip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      try {
        await ensureAvatarSettings(user.userId);
        await db
          .update(userAvatarSettings)
          .set({ equippedFrameCode: null, updatedAt: new Date() })
          .where(eq(userAvatarSettings.userId, user.userId));
      } catch (err) {
        if (isMissingTableError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: MIGRATION_MESSAGE });
        throw err;
      }
      return { equipped: false, frameCode: null };
    },
  }),

  route({
    method: "POST",
    path: "/shop/cosmetics/:kind/:code/buy",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const kind = ctx.params.kind as CosmeticKind;
      const code = ctx.params.code;
      if (kind !== "title" && kind !== "name_style") throw badRequest("沒有這種裝飾");
      const item = getCosmetic(kind, code);
      if (!item) throw notFound(kind === "title" ? "找不到這個稱號" : "找不到這個名稱樣式");
      if (item.priceNova <= 0) throw badRequest("這個裝飾是寶箱專屬，不在商店販售，請到排行榜開寶箱取得");
      try {
        const owned = await db
          .select({ id: userCosmeticItems.id })
          .from(userCosmeticItems)
          .where(and(eq(userCosmeticItems.userId, user.userId), eq(userCosmeticItems.kind, kind), eq(userCosmeticItems.code, code)))
          .limit(1);
        if (owned[0]) throw fail("NOVA_ITEM_OWNED", { message: "你已經擁有這個裝飾了，不會重複扣點" });
      } catch (err) {
        if (isMissingCosmeticsSchemaError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: COSMETICS_MIGRATION_MESSAGE });
        throw err;
      }
      await grantNova({
        userId: user.userId,
        amount: -item.priceNova,
        reason: kind === "title" ? `購買稱號：${item.name}` : `購買名稱樣式：${item.name}`,
        source: "shop",
        idempotencyKey: `cosmetic:${kind}:${user.userId}:${code}`,
      });
      const rows = await db
        .insert(userCosmeticItems)
        .values({ userId: user.userId, kind, code, source: "shop" })
        .onConflictDoNothing()
        .returning({ id: userCosmeticItems.id });
      if (!rows[0]) throw fail("NOVA_ITEM_OWNED", { message: "你已經擁有這個裝飾了" });
      return { owned: true, kind, code, balance: await novaBalance(user.userId) };
    },
  }),

  route({
    method: "POST",
    path: "/shop/cosmetics/:kind/:code/equip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const kind = ctx.params.kind as CosmeticKind;
      const code = ctx.params.code;
      if (kind !== "title" && kind !== "name_style") throw badRequest("沒有這種裝飾");
      if (!getCosmetic(kind, code)) throw notFound(kind === "title" ? "找不到這個稱號" : "找不到這個名稱樣式");
      try {
        const owned = await db
          .select({ id: userCosmeticItems.id })
          .from(userCosmeticItems)
          .where(and(eq(userCosmeticItems.userId, user.userId), eq(userCosmeticItems.kind, kind), eq(userCosmeticItems.code, code)))
          .limit(1);
        if (!owned[0]) throw badRequest("你尚未擁有這個裝飾");
        await ensureAvatarSettings(user.userId);
        await db
          .update(userAvatarSettings)
          .set(kind === "title" ? { equippedTitleCode: code, updatedAt: new Date() } : { equippedNameStyleCode: code, updatedAt: new Date() })
          .where(eq(userAvatarSettings.userId, user.userId));
      } catch (err) {
        if (isMissingCosmeticsSchemaError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: COSMETICS_MIGRATION_MESSAGE });
        throw err;
      }
      return { equipped: true, kind, code };
    },
  }),

  route({
    method: "POST",
    path: "/shop/cosmetics/:kind/unequip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const kind = ctx.params.kind as CosmeticKind;
      if (kind !== "title" && kind !== "name_style") throw badRequest("沒有這種裝飾");
      try {
        await ensureAvatarSettings(user.userId);
        await db
          .update(userAvatarSettings)
          .set(kind === "title" ? { equippedTitleCode: null, updatedAt: new Date() } : { equippedNameStyleCode: null, updatedAt: new Date() })
          .where(eq(userAvatarSettings.userId, user.userId));
      } catch (err) {
        if (isMissingCosmeticsSchemaError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: COSMETICS_MIGRATION_MESSAGE });
        throw err;
      }
      return { equipped: false, kind, code: null };
    },
  }),

  route({
    method: "POST",
    path: "/shop/chest-avatar/:code/equip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const code = ctx.params.code;
      if (!["chest-silver-novi", "chest-aurora-novi", "chest-legend-novi"].includes(code)) throw notFound("找不到這個寶箱頭像");
      const owned = await db.select({ id: userCosmeticItems.id }).from(userCosmeticItems)
        .where(and(eq(userCosmeticItems.userId, user.userId), eq(userCosmeticItems.kind, "avatar"), eq(userCosmeticItems.code, code))).limit(1);
      if (!owned[0]) throw badRequest("你尚未擁有這個寶箱頭像，請先到排行榜開寶箱");
      await ensureAvatarSettings(user.userId);
      await db.update(userAvatarSettings).set({ equippedChestAvatarCode: code, updatedAt: new Date() }).where(eq(userAvatarSettings.userId, user.userId));
      return { equipped: true, code };
    },
  }),

  route({
    method: "POST",
    path: "/shop/chest-avatar/unequip",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await ensureAvatarSettings(user.userId);
      await db.update(userAvatarSettings).set({ equippedChestAvatarCode: null, updatedAt: new Date() }).where(eq(userAvatarSettings.userId, user.userId));
      return { equipped: false, code: null };
    },
  }),

  route({
    method: "POST",
    path: "/shop/avatar/:choice",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async () => {
      // Wei 2026-12-14：頭像不提供可選內建圖案，自己上傳就好；
      // 沒有上傳時顯示預設機器人。舊選擇不再接受。
      throw badRequest("頭像不提供可選圖案，請上傳自己的頭像；沒有上傳時會顯示預設機器人");
    },
  }),
];
