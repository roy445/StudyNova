import { and, eq } from "drizzle-orm";
import { db } from "@/db";
import { userAvatarFrames, userAvatarSettings, userCosmeticItems } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, fail, notFound } from "../core";
import { grantNova, novaBalance } from "../economy";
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
