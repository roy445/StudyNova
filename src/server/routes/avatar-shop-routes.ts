import { and, eq } from "drizzle-orm";
import { db } from "@/db";
import { userAvatarFrames, userAvatarSettings } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, fail, notFound } from "../core";
import { grantNova, novaBalance, reserveAvatarChange } from "../economy";
import { ALL_FRAMES, BUILTIN_AVATARS, getAvatarFrame, getBuiltinAvatar, isPurchasableFrame, isValidAvatarChoice } from "@/lib/avatar-frames";

/**
 * 頭像商店（使用者自己的頭像 + 頭像框）。
 *
 * - GET /shop：頭像框目錄（含擁有／裝備狀態）+ Nova 餘額 + 目前頭像選擇。
 * - POST /shop/frames/:code/buy：用 Nova 點數買框。先查擁有狀態，已擁有
 *   不重複扣點；餘額不足由 grantNova 擋下（NOVA_INSUFFICIENT）。
 *   專屬框（weekly_top3）不在商店販售，買不到。
 * - POST /shop/frames/:code/equip：裝備已擁有的框（一次一個）。
 * - POST /shop/frames/unequip：卸下頭像框。
 * - POST /shop/avatar/:choice：換內建頭像（"initial" = 名字首字，或
 *   fox、panda… 等內建代碼）。上傳的自訂頭像仍走 /account/avatar，
 *   優先於內建頭像顯示。
 *
 * 0191 遷移還沒跑時，表不存在：GET 回傳目錄 + migrationMissing 提示，
 * 買／裝備／換頭像回報請先執行遷移，不扣點、不當機。
 */

export type ShopFrameView = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  kind: "static" | "animated";
  source: "shop" | "weekly_top3";
  rank?: 1 | 2 | 3;
  owned: boolean;
  equipped: boolean;
};

export type ShopState = {
  balance: number;
  avatarChoice: string;
  equippedFrameCode: string | null;
  ownedFrameCodes: string[];
  frames: ShopFrameView[];
  builtinAvatars: typeof BUILTIN_AVATARS;
  migrationMissing: boolean;
};

function isMissingTableError(err: unknown): boolean {
  if (!err || typeof err !== "object") return false;
  if ((err as { code?: unknown }).code === "42P01") return true;
  const message = err instanceof Error ? err.message : String(err);
  return (
    (message.includes("user_avatar_frames") || message.includes("user_avatar_settings")) &&
    message.includes("does not exist")
  );
}

const MIGRATION_MESSAGE = "頭像框功能尚未啟用：請先在 Neon 執行 drizzle/0191_avatar_frames_shop.sql";

async function readUserAvatarState(userId: string): Promise<{ avatarChoice: string; equippedFrameCode: string | null; ownedFrameCodes: string[] }> {
  const settings = (await db.select().from(userAvatarSettings).where(eq(userAvatarSettings.userId, userId)).limit(1))[0];
  const owned = await db.select({ frameCode: userAvatarFrames.frameCode }).from(userAvatarFrames).where(eq(userAvatarFrames.userId, userId)).limit(100);
  return {
    avatarChoice: settings?.avatarChoice ?? "initial",
    equippedFrameCode: settings?.equippedFrameCode ?? null,
    ownedFrameCodes: owned.map((o) => o.frameCode),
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
      let state: { avatarChoice: string; equippedFrameCode: string | null; ownedFrameCodes: string[] };
      let migrationMissing = false;
      try {
        state = await readUserAvatarState(user.userId);
      } catch (err) {
        if (!isMissingTableError(err)) throw err;
        migrationMissing = true;
        state = { avatarChoice: "initial", equippedFrameCode: null, ownedFrameCodes: [] };
      }
      const owned = new Set(state.ownedFrameCodes);
      const frames: ShopFrameView[] = ALL_FRAMES.map((f) => ({
        code: f.code,
        name: f.name,
        description: f.description,
        priceNova: f.priceNova,
        kind: f.kind,
        source: f.source,
        rank: f.rank,
        owned: owned.has(f.code),
        equipped: state.equippedFrameCode === f.code,
      }));
      const result: ShopState = {
        balance,
        avatarChoice: state.avatarChoice,
        equippedFrameCode: state.equippedFrameCode,
        ownedFrameCodes: state.ownedFrameCodes,
        frames,
        builtinAvatars: BUILTIN_AVATARS,
        migrationMissing,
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
        throw badRequest("這個頭像框不在商店販售（每週排行榜前 3 名專屬，請參加每週結算爭取）");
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
        if (!owned[0]) throw badRequest("你尚未擁有這個頭像框，請先購買或參加每週排行榜結算");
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
    path: "/shop/avatar/:choice",
    auth: "user",
    rate: { limit: 30, windowSec: 60 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const choice = ctx.params.choice;
      if (!isValidAvatarChoice(choice)) throw badRequest("沒有這個頭像選擇");
      try {
        const current = (await db.select().from(userAvatarSettings).where(eq(userAvatarSettings.userId, user.userId)).limit(1))[0];
        // 已經是這個頭像就不算一次更換。
        if (current?.avatarChoice === choice) {
          const picked = getBuiltinAvatar(choice);
          return { avatarChoice: choice, label: picked?.label ?? "名字首字" };
        }
        // 換內建頭像也計入免費每日 2 次上限（與上傳頭像同一個計數器；
        // PRO／管理員不限）。失敗時把次數還回去。
        const reservation = await reserveAvatarChange(user.userId);
        try {
          await ensureAvatarSettings(user.userId);
          await db
            .update(userAvatarSettings)
            .set({ avatarChoice: choice, updatedAt: new Date() })
            .where(eq(userAvatarSettings.userId, user.userId));
        } catch (err) {
          await reservation.release();
          throw err;
        }
      } catch (err) {
        if (isMissingTableError(err)) throw fail("SYS_DB_SCHEMA_MISMATCH", { message: MIGRATION_MESSAGE });
        throw err;
      }
      const picked = getBuiltinAvatar(choice);
      return { avatarChoice: choice, label: picked?.label ?? "名字首字" };
    },
  }),
];
