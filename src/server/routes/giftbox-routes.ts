import { randomInt } from "node:crypto";
import { z } from "zod";
import { and, asc, desc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import { announcements, giftboxClaims, giftEvents, notifications, platformSettings, users } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, conflict, notFound, todayStr } from "../core";
import { grantMembership, grantNova, grantXp } from "../economy";
import { notify, resolveAudience } from "../notify";
import {
  DEFAULT_GIFT_PRIZES,
  GIFTBOX_PRIZES_KEY,
  giftEventWindow,
  isDateStr,
  isGiftEventActive,
  normalizeGiftPrize,
  parseDailyOpenTime,
  parseGiftPrizes,
  prizeRewardText,
  rollGiftPrize,
  taipeiDateTimeIso,
  type GiftEventStatus,
  type GiftEventWindow,
  type GiftPrize,
} from "../giftbox";

type EventRow = typeof giftEvents.$inferSelect;

/** Default prize table (KV), used to prefill new events. */
async function loadDefaultPrizes(): Promise<GiftPrize[]> {
  const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, GIFTBOX_PRIZES_KEY)).limit(1))[0];
  return parseGiftPrizes(row?.value) ?? DEFAULT_GIFT_PRIZES;
}

function eventPrizes(row: EventRow): GiftPrize[] {
  return parseGiftPrizes(row.prizes) ?? DEFAULT_GIFT_PRIZES;
}

function serializeEvent(row: EventRow, now = new Date()) {
  return {
    id: row.id,
    title: row.title,
    announcementTitle: row.announcementTitle,
    announcementBody: row.announcementBody,
    status: row.status as GiftEventStatus,
    startDate: row.startDate,
    endDate: row.endDate,
    dailyOpenTime: row.dailyOpenTime,
    maxDrawsPerUser: row.maxDrawsPerUser,
    prizes: eventPrizes(row),
    window: giftEventWindow(row, now),
    active: isGiftEventActive(row, now),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  };
}

/** The event users should see: the active one, else the next announced one. */
async function pickVisibleEvent(now = new Date()): Promise<{ event: EventRow | null; upcoming: EventRow | null }> {
  const rows = await db.select().from(giftEvents).where(sql`${giftEvents.status} IN ('scheduled', 'live')`).orderBy(asc(giftEvents.startDate), asc(giftEvents.createdAt));
  const active = rows.find((row) => isGiftEventActive(row, now)) ?? null;
  if (active) return { event: active, upcoming: null };
  const today = todayStr(now);
  const upcoming = rows.find((row) => row.endDate >= today) ?? null;
  return { event: null, upcoming };
}

/**
 * Keep the site-wide announcement in sync with the event. Published
 * (scheduled/live) events get a pinned announcement linking to the
 * dashboard (where the gift popup appears), visible for the whole event
 * window; drafts and ended events have their announcement removed.
 * Returns the announcement id or null. This only inserts/deletes rows
 * in the existing announcements table — it does not change the
 * announcement system itself.
 */
async function syncEventAnnouncement(event: EventRow): Promise<string | null> {
  const published = event.status === "scheduled" || event.status === "live";
  if (!published) {
    if (event.announcementId) {
      await db.delete(announcements).where(eq(announcements.id, event.announcementId)).catch(() => undefined);
    }
    return null;
  }
  const values = {
    title: event.announcementTitle.trim() || event.title,
    body:
      event.announcementBody.trim() ||
      `${event.title}：活動期間每天 ${event.dailyOpenTime} 開放抽獎，大獎是永久 Nova Pro！`,
    link: "/dashboard",
    targetFeature: "all",
    status: "published",
    pinned: true,
    sortOrder: 0,
    startsAt: new Date(taipeiDateTimeIso(event.startDate, "00:00")),
    endsAt: new Date(taipeiDateTimeIso(event.endDate, "23:59")),
  };
  if (event.announcementId) {
    const updated = await db
      .update(announcements)
      .set(values)
      .where(eq(announcements.id, event.announcementId))
      .returning({ id: announcements.id });
    if (updated[0]) return updated[0].id;
  }
  const inserted = await db
    .insert(announcements)
    .values({ ...values, createdBy: event.createdBy })
    .returning({ id: announcements.id });
  return inserted[0]?.id ?? null;
}

/**
 * Notify every active user when an event is published (status flips into
 * scheduled/live). One in-app notification per user (dedupeKey
 * gift-event:<eventId>:<userId>, kind "giftbox", link /dashboard) plus a
 * push to subscribed users. Best-effort: a failure here never fails the
 * publish — the admin can re-publish (the dedupe key makes a re-notify
 * a no-op for users who already got one).
 */
async function notifyGiftEventPublished(event: EventRow): Promise<void> {
  const userIds = await resolveAudience("all", []);
  for (const userId of userIds) {
    await notify({
      userId,
      kind: "giftbox",
      title: `🎁 ${event.title}`,
      body: `禮物活動開始了！每天 ${event.dailyOpenTime} 開放抽獎，大獎是永久 Nova Pro，記得回來抽獎。`,
      link: "/dashboard",
      dedupeKey: `gift-event:${event.id}:${userId}`,
      push: true,
    }).catch(() => undefined);
  }
}

const eventInputSchema = z
  .object({
    title: z.string().min(1).max(120),
    announcementTitle: z.string().max(120).default(""),
    announcementBody: z.string().max(2000).default(""),
    startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    endDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
    dailyOpenTime: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/).default("20:00"),
    maxDrawsPerUser: z.number().int().min(1).max(10).default(1),
    prizes: z.unknown(),
  })
  .refine((v) => v.startDate === undefined || v.endDate === undefined || v.endDate >= v.startDate, { message: "結束日期不能早於開始日期" });

function parseEventPrizesOrThrow(value: unknown): GiftPrize[] {
  const prizes = parseGiftPrizes(value);
  if (!prizes) throw badRequest("獎品表無效：機率合計必須是 100%，且每列都要有名稱、機率與該種類的獎勵數量（永久 Pro 除外；組合獎勵需明確勾選）。");
  return prizes;
}

async function loadEventOrThrow(id: string): Promise<EventRow> {
  const row = (await db.select().from(giftEvents).where(eq(giftEvents.id, id)).limit(1))[0];
  if (!row) throw notFound("找不到這個禮物活動");
  return row;
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/giftbox/live",
    auth: "none",
    // Public live flag + title only; 60s CDN cache (event start may lag <1min).
    cacheControl: "public, max-age=30, s-maxage=60, stale-while-revalidate=300",
    handler: async () => {
      const now = new Date();
      const rows = await db.select().from(giftEvents).where(sql`${giftEvents.status} IN ('scheduled', 'live')`).orderBy(asc(giftEvents.startDate)).limit(5);
      const live = rows.find((row) => isGiftEventActive(row, now)) ?? null;
      return { live: Boolean(live), event: live ? { id: live.id, title: live.title } : null };
    },
  }),

  route({
    method: "GET",
    path: "/giftbox/status",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const now = new Date();
      const { event, upcoming } = await pickVisibleEvent(now);
      const shown = event ?? upcoming;
      let drawsUsed = 0;
      let myClaim: { prizeId: string; prizeLabel: string; claimDate: string; grantedAt: Date } | null = null;
      let window: GiftEventWindow | null = null;
      if (shown) {
        window = giftEventWindow(shown, now);
        const mine = await db
          .select()
          .from(giftboxClaims)
          .where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.eventId, shown.id)))
          .orderBy(desc(giftboxClaims.grantedAt));
        drawsUsed = mine.length;
        if (mine[0]) {
          myClaim = { prizeId: mine[0].prizeId, prizeLabel: mine[0].prizeLabel, claimDate: mine[0].claimDate, grantedAt: mine[0].grantedAt };
        }
      }
      const history = await db.select().from(giftboxClaims).where(eq(giftboxClaims.userId, user.userId)).orderBy(desc(giftboxClaims.grantedAt)).limit(30);
      const canOpen = Boolean(event && window?.state === "open" && drawsUsed < event.maxDrawsPerUser);
      // Popup flag: show the gift popup once per visible event per user —
      // when the event is visible, the user still has draws left, and the
      // gift notification for this event is unread (or was never sent, for
      // events published before this feature). Dismissing the popup marks
      // that notification read (POST /giftbox/popup-dismiss).
      let popup = { show: false, eventId: null as string | null };
      if (shown && drawsUsed < shown.maxDrawsPerUser) {
        const dismissed = (
          await db
            .select({ readAt: notifications.readAt })
            .from(notifications)
            .where(and(eq(notifications.userId, user.userId), eq(notifications.dedupeKey, `gift-event:${shown.id}:${user.userId}`)))
            .limit(1)
        )[0];
        popup = { show: !dismissed || !dismissed.readAt, eventId: shown.id };
      }
      return {
        event: shown ? { ...serializeEvent(shown, now), drawsUsed, drawsLeft: Math.max(0, shown.maxDrawsPerUser - drawsUsed) } : null,
        upcoming: upcoming ? serializeEvent(upcoming, now) : null,
        window,
        canOpen,
        popup,
        myClaim,
        history: history.map((row) => ({ id: row.id, eventId: row.eventId, claimDate: row.claimDate, prizeId: row.prizeId, prizeLabel: row.prizeLabel, grantedAt: row.grantedAt })),
      };
    },
  }),

  route({
    method: "POST",
    path: "/giftbox/popup-dismiss",
    auth: "user",
    rate: { limit: 20, windowSec: 60, key: "giftbox-popup-dismiss" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ eventId: z.string().uuid() }));
      const event = await loadEventOrThrow(body.eventId);
      const dedupeKey = `gift-event:${event.id}:${user.userId}`;
      const existing = (
        await db
          .select({ id: notifications.id })
          .from(notifications)
          .where(and(eq(notifications.userId, user.userId), eq(notifications.dedupeKey, dedupeKey)))
          .limit(1)
      )[0];
      if (existing) {
        await db.update(notifications).set({ readAt: new Date() }).where(eq(notifications.id, existing.id));
      } else {
        // No notification row (event published before this feature, or the
        // user was created after the publish): record the dismissal so the
        // popup does not show again for this event.
        await db
          .insert(notifications)
          .values({
            userId: user.userId,
            kind: "giftbox",
            title: `🎁 ${event.title}`,
            body: "",
            link: "/dashboard",
            dedupeKey,
            channel: "in_app",
            readAt: new Date(),
          })
          .onConflictDoNothing();
      }
      return { ok: true };
    },
  }),

  route({
    method: "POST",
    path: "/giftbox/open",
    auth: "user",
    rate: { limit: 5, windowSec: 60, key: "giftbox-open" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ eventId: z.string().uuid() }));
      const event = await loadEventOrThrow(body.eventId);
      const now = new Date();
      const today = todayStr(now);
      if (!isGiftEventActive(event, now)) throw conflict("這個禮物活動目前沒有開放。");
      const window = giftEventWindow(event, now);
      if (window.state !== "open") {
        if (window.state === "waiting") throw conflict(`今日開獎時間是 ${window.opensAt}，請準時再來。`);
        if (window.state === "upcoming") throw conflict("這個禮物活動還沒開始。");
        throw conflict("這個禮物活動已經結束了。");
      }
      const existing = await db.select({ id: giftboxClaims.id }).from(giftboxClaims).where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.eventId, event.id)));
      if (existing.length >= event.maxDrawsPerUser) throw conflict("這個活動你已經抽過了。");
      const prizes = eventPrizes(event);
      // Normalize the rolled tier before granting/returning it: a
      // non-combo prize grants only its kind's amount, whatever stray
      // non-kind amounts a legacy/hand-edited row may carry.
      const prize = normalizeGiftPrize(rollGiftPrize(prizes, (max) => randomInt(0, max)));
      // Insert with the next drawIndex; on a race (two opens at once) the
      // unique index rejects the second insert and we retry once with a
      // fresh count instead of letting the user lose the draw.
      let drawIndex = existing.length;
      let claimId: string | null = null;
      for (let attempt = 0; attempt < 2 && !claimId; attempt++) {
        const idempotencyKey = `giftbox:${user.userId}:${event.id}:${drawIndex}`;
        const inserted = await db
          .insert(giftboxClaims)
          .values({ userId: user.userId, claimDate: today, prizeId: prize.id, prizeLabel: prize.label, eventId: event.id, drawIndex })
          .onConflictDoNothing()
          .returning({ id: giftboxClaims.id });
        if (inserted[0]) {
          claimId = inserted[0].id;
          try {
            // Defence in depth on top of normalizeGiftPrize: an amount
            // is granted only when it matches the prize kind, or the
            // prize is an explicit combo. Permanent Pro never also
            // grants days.
            const grantsKind = (kind: GiftPrize["kind"]) => prize.kind === kind || prize.combo === true;
            if (prize.nova && grantsKind("nova")) await grantNova({ userId: user.userId, amount: prize.nova, reason: `禮物盒：${event.title} — ${prize.label}`, source: "giftbox", idempotencyKey });
            if (prize.xp && grantsKind("xp")) await grantXp({ userId: user.userId, amount: prize.xp, reason: `禮物盒：${event.title} — ${prize.label}`, idempotencyKey });
            if (prize.kind === "membership_permanent") {
              await grantMembership({ userId: user.userId, days: 0, actorId: user.userId, reason: `禮物盒：${event.title} — ${prize.label}`, action: "grant", permanent: true });
            } else if (prize.days && grantsKind("membership")) {
              await grantMembership({ userId: user.userId, days: prize.days, actorId: user.userId, reason: `禮物盒：${event.title} — ${prize.label}`, action: "extend" });
            }
          } catch (error) {
            // Compensating action: the claim row was ours but a grant
            // failed — remove it so the user can retry instead of losing
            // the draw.
            await db.delete(giftboxClaims).where(eq(giftboxClaims.id, claimId)).catch(() => undefined);
            throw error;
          }
        } else {
          const recount = await db.select({ id: giftboxClaims.id }).from(giftboxClaims).where(and(eq(giftboxClaims.userId, user.userId), eq(giftboxClaims.eventId, event.id)));
          if (recount.length >= event.maxDrawsPerUser) throw conflict("這個活動你已經抽過了。");
          drawIndex = recount.length;
        }
      }
      if (!claimId) throw conflict("這個活動你已經抽過了。");
      return { opened: true, prize: { ...prize, rewardText: prizeRewardText(prize) }, eventId: event.id, claimDate: today };
    },
  }),

  route({
    method: "GET",
    path: "/admin/giftbox/events",
    auth: "admin",
    handler: async () => {
      const events = await db.select().from(giftEvents).orderBy(desc(giftEvents.startDate), desc(giftEvents.createdAt));
      const counts = await db.select({ eventId: giftboxClaims.eventId, count: sql<number>`count(*)::int` }).from(giftboxClaims).where(sql`${giftboxClaims.eventId} IS NOT NULL`).groupBy(giftboxClaims.eventId);
      const countById = new Map(counts.map((row) => [row.eventId, row.count]));
      return { events: events.map((row) => ({ ...serializeEvent(row), draws: countById.get(row.id) ?? 0 })) };
    },
  }),

  route({
    method: "POST",
    path: "/admin/giftbox/events",
    auth: "admin",
    handler: async (ctx) => {
      const admin = ctx.requireUser();
      const body = await ctx.json(eventInputSchema);
      const prizes = parseEventPrizesOrThrow(body.prizes);
      if (!isDateStr(body.startDate) || !isDateStr(body.endDate)) throw badRequest("日期格式必須是 YYYY-MM-DD");
      if (parseDailyOpenTime(body.dailyOpenTime) === null) throw badRequest("每日開放時間格式必須是 HH:MM");
      const inserted = (
        await db
          .insert(giftEvents)
          .values({
            title: body.title,
            announcementTitle: body.announcementTitle,
            announcementBody: body.announcementBody,
            status: "draft",
            startDate: body.startDate,
            endDate: body.endDate,
            dailyOpenTime: body.dailyOpenTime,
            maxDrawsPerUser: body.maxDrawsPerUser,
            prizes,
            createdBy: admin.userId,
          })
          .returning()
      )[0];
      return { event: serializeEvent(inserted) };
    },
  }),

  route({
    method: "PUT",
    path: "/admin/giftbox/events/:id",
    auth: "admin",
    handler: async (ctx) => {
      const event = await loadEventOrThrow(ctx.params.id);
      const body = await ctx.json(
        eventInputSchema.partial().extend({ status: z.enum(["draft", "scheduled", "live", "ended"]).optional() }),
      );
      // Ended events are locked except for status changes (re-opening).
      const nonStatusKeys = (["title", "announcementTitle", "announcementBody", "startDate", "endDate", "dailyOpenTime", "maxDrawsPerUser", "prizes"] as const).filter(
        (key) => body[key] !== undefined,
      );
      if (event.status === "ended" && nonStatusKeys.length > 0) throw conflict("已結束的活動只能改回狀態（重新開放），不能再改內容。");
      const patch: Partial<typeof event> = {};
      if (body.title !== undefined) patch.title = body.title;
      if (body.announcementTitle !== undefined) patch.announcementTitle = body.announcementTitle;
      if (body.announcementBody !== undefined) patch.announcementBody = body.announcementBody;
      if (body.startDate !== undefined) {
        if (!isDateStr(body.startDate)) throw badRequest("日期格式必須是 YYYY-MM-DD");
        patch.startDate = body.startDate;
      }
      if (body.endDate !== undefined) {
        if (!isDateStr(body.endDate)) throw badRequest("日期格式必須是 YYYY-MM-DD");
        patch.endDate = body.endDate;
      }
      if (body.dailyOpenTime !== undefined) {
        if (parseDailyOpenTime(body.dailyOpenTime) === null) throw badRequest("每日開放時間格式必須是 HH:MM");
        patch.dailyOpenTime = body.dailyOpenTime;
      }
      if (body.maxDrawsPerUser !== undefined) patch.maxDrawsPerUser = body.maxDrawsPerUser;
      if (body.status !== undefined) patch.status = body.status;
      const nextStart = patch.startDate ?? event.startDate;
      const nextEnd = patch.endDate ?? event.endDate;
      if (nextEnd < nextStart) throw badRequest("結束日期不能早於開始日期");
      if (body.prizes !== undefined) {
        const drawCount = (await db.select({ c: sql<number>`count(*)::int` }).from(giftboxClaims).where(eq(giftboxClaims.eventId, event.id)))[0]?.c ?? 0;
        if (drawCount > 0) throw conflict("已經有人抽過這個活動了，不能再改獎品表。");
        patch.prizes = parseEventPrizesOrThrow(body.prizes);
      }
      const updated = (
        await db
          .update(giftEvents)
          .set({ ...patch, updatedAt: new Date() })
          .where(eq(giftEvents.id, event.id))
          .returning()
      )[0];
      const announcementId = await syncEventAnnouncement(updated);
      const finalEvent =
        announcementId !== updated.announcementId
          ? (await db.update(giftEvents).set({ announcementId }).where(eq(giftEvents.id, event.id)).returning())[0]
          : updated;
      // Publish transition (draft/ended -> scheduled/live): notify every
      // active user. Best-effort — a notification failure never fails the
      // publish.
      const wasPublished = event.status === "scheduled" || event.status === "live";
      if (!wasPublished && (finalEvent.status === "scheduled" || finalEvent.status === "live")) {
        await notifyGiftEventPublished(finalEvent).catch(() => undefined);
      }
      return { event: serializeEvent(finalEvent) };
    },
  }),

  route({
    method: "GET",
    path: "/admin/giftbox/events/:id/analytics",
    auth: "admin",
    handler: async (ctx) => {
      const event = await loadEventOrThrow(ctx.params.id);
      const rows = await db.select().from(giftboxClaims).where(eq(giftboxClaims.eventId, event.id)).orderBy(desc(giftboxClaims.grantedAt));
      const uniqueDrawers = new Set(rows.map((row) => row.userId)).size;
      const perDayMap = new Map<string, number>();
      const prizeMap = new Map<string, { prizeLabel: string; count: number }>();
      for (const row of rows) {
        perDayMap.set(row.claimDate, (perDayMap.get(row.claimDate) ?? 0) + 1);
        const slot = prizeMap.get(row.prizeId) ?? { prizeLabel: row.prizeLabel, count: 0 };
        slot.count += 1;
        prizeMap.set(row.prizeId, slot);
      }
      const total = rows.length;
      return {
        event: serializeEvent(event),
        totalDraws: total,
        uniqueDrawers,
        perDay: [...perDayMap.entries()].map(([date, count]) => ({ date, count })).sort((a, b) => (a.date < b.date ? -1 : 1)),
        distribution: [...prizeMap.entries()]
          .map(([prizeId, slot]) => ({ prizeId, prizeLabel: slot.prizeLabel, count: slot.count, percent: total > 0 ? Math.round((slot.count / total) * 1000) / 10 : 0 }))
          .sort((a, b) => b.count - a.count),
      };
    },
  }),

  route({
    method: "GET",
    path: "/admin/giftbox/events/:id/winners",
    auth: "admin",
    handler: async (ctx) => {
      const event = await loadEventOrThrow(ctx.params.id);
      const rows = await db
        .select({ id: giftboxClaims.id, userId: giftboxClaims.userId, displayName: users.displayName, novaId: users.novaId, claimDate: giftboxClaims.claimDate, prizeId: giftboxClaims.prizeId, prizeLabel: giftboxClaims.prizeLabel, grantedAt: giftboxClaims.grantedAt })
        .from(giftboxClaims)
        .leftJoin(users, eq(giftboxClaims.userId, users.userId))
        .where(eq(giftboxClaims.eventId, event.id))
        .orderBy(desc(giftboxClaims.grantedAt))
        .limit(100);
      return { event: serializeEvent(event), winners: rows };
    },
  }),

  route({
    method: "GET",
    path: "/admin/giftbox/winners",
    auth: "admin",
    handler: async () => {
      const rows = await db
        .select({ id: giftboxClaims.id, userId: giftboxClaims.userId, displayName: users.displayName, novaId: users.novaId, eventId: giftboxClaims.eventId, eventTitle: giftEvents.title, claimDate: giftboxClaims.claimDate, prizeId: giftboxClaims.prizeId, prizeLabel: giftboxClaims.prizeLabel, grantedAt: giftboxClaims.grantedAt })
        .from(giftboxClaims)
        .leftJoin(users, eq(giftboxClaims.userId, users.userId))
        .leftJoin(giftEvents, eq(giftboxClaims.eventId, giftEvents.id))
        .orderBy(desc(giftboxClaims.grantedAt))
        .limit(100);
      return { winners: rows };
    },
  }),
];
