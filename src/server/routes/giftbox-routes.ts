import { randomInt } from "node:crypto";
import { and, desc, eq } from "drizzle-orm";
import { db } from "@/db";
import { giftboxClaims, platformSettings, users } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { conflict } from "../core";
import { todayStr } from "../core";
import { grantMembership, grantNova, grantXp } from "../economy";
import {
  DEFAULT_GIFT_PRIZES,
  GIFTBOX_PRIZES_KEY,
  parseGiftPrizes,
  prizeRewardText,
  rollGiftPrize,
  type GiftPrize,
} from "../giftbox";

/** Prize table from KV, falling back to the default when never saved or invalid. */
async function loadGiftPrizes(): Promise<GiftPrize[]> {
  const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, GIFTBOX_PRIZES_KEY)).limit(1))[0];
  return parseGiftPrizes(row?.value) ?? DEFAULT_GIFT_PRIZES;
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/giftbox/status",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const today = todayStr(new Date());
      const prizes = await loadGiftPrizes();
      const todayClaim = (await db.select().from(giftboxClaims).where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.claimDate, today))).limit(1))[0] ?? null;
      const history = await db.select().from(giftboxClaims).where(eq(giftboxClaims.userId, user.userId)).orderBy(desc(giftboxClaims.grantedAt)).limit(30);
      return {
        prizes,
        canOpen: !todayClaim,
        todayClaim: todayClaim ? { prizeId: todayClaim.prizeId, prizeLabel: todayClaim.prizeLabel, claimDate: todayClaim.claimDate, grantedAt: todayClaim.grantedAt } : null,
        history: history.map((row) => ({ id: row.id, claimDate: row.claimDate, prizeId: row.prizeId, prizeLabel: row.prizeLabel, grantedAt: row.grantedAt })),
      };
    },
  }),

  route({
    method: "POST",
    path: "/giftbox/open",
    auth: "user",
    rate: { limit: 5, windowSec: 60, key: "giftbox-open" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const today = todayStr(new Date());
      const already = (await db.select({ id: giftboxClaims.id, prizeId: giftboxClaims.prizeId, prizeLabel: giftboxClaims.prizeLabel }).from(giftboxClaims).where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.claimDate, today))).limit(1))[0];
      if (already) throw conflict("今日已經開過禮物盒了，請明天再來。");
      const prizes = await loadGiftPrizes();
      const prize = rollGiftPrize(prizes, (max) => randomInt(0, max));
      const idempotencyKey = `giftbox:${user.userId}:${today}`;
      let claimed = false;
      try {
        const inserted = await db.insert(giftboxClaims).values({ userId: user.userId, claimDate: today, prizeId: prize.id, prizeLabel: prize.label }).onConflictDoNothing().returning({ id: giftboxClaims.id });
        if (!inserted[0]) throw conflict("今日已經開過禮物盒了，請明天再來。");
        claimed = true;
        if (prize.nova) await grantNova({ userId: user.userId, amount: prize.nova, reason: `禮物盒：${prize.label}`, source: "giftbox", idempotencyKey });
        if (prize.xp) await grantXp({ userId: user.userId, amount: prize.xp, reason: `禮物盒：${prize.label}`, idempotencyKey });
        if (prize.days) await grantMembership({ userId: user.userId, days: prize.days, actorId: user.userId, reason: `禮物盒：${prize.label}`, action: "extend" });
      } catch (error) {
        // Compensating action: the claim row was ours but a grant failed —
        // remove it so the user can retry today instead of losing the day.
        if (claimed) await db.delete(giftboxClaims).where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.claimDate, today))).catch(() => undefined);
        throw error;
      }
      return { opened: true, prize: { ...prize, rewardText: prizeRewardText(prize) }, claimDate: today };
    },
  }),

  route({
    method: "GET",
    path: "/admin/giftbox/winners",
    auth: "admin",
    handler: async () => {
      const rows = await db
        .select({ id: giftboxClaims.id, userId: giftboxClaims.userId, displayName: users.displayName, novaId: users.novaId, claimDate: giftboxClaims.claimDate, prizeId: giftboxClaims.prizeId, prizeLabel: giftboxClaims.prizeLabel, grantedAt: giftboxClaims.grantedAt })
        .from(giftboxClaims)
        .leftJoin(users, eq(giftboxClaims.userId, users.userId))
        .orderBy(desc(giftboxClaims.grantedAt))
        .limit(100);
      return { winners: rows };
    },
  }),
];
