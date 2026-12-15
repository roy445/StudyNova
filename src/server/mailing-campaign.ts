import { and, desc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  couponRedemptions,
  coupons,
  mailingCampaignRecipients,
  mailingCampaigns,
  memberships,
  users,
} from "@/db/schema";
import {
  campaignRates,
  campaignRecipientsCsv,
  claimDeadlineText,
  parseExperienceInput,
  validateExperienceCoupon,
  EXPERIENCE_CLAIM_DAYS,
  type CampaignRecipientRow,
  type CampaignTotals,
} from "@/lib/redesign-campaign";
import { formatTaipeiDate, formatTaipeiDateTime } from "@/lib/date-time";
import { PRO_RIGHTS } from "@/lib/pro-rights";
import { badRequest, notFound, randomToken, sha256 } from "./core";
import { appBaseUrl } from "./email";
import { grantMembership } from "./economy";
import { notify } from "./notify";

/* ------------------------------------------------ 大改版全員信活動 */
/* 一次寄送 = 一筆 mailing_campaigns + 逐人 mailing_campaign_recipients。
   寄送本身走既有 mailing_bulk_sends 佇列（上限 400/輪、續寄、寄送紀錄
   email_message_logs）；這裡只負責：體驗連結驗證、逐人追蹤連結產生、
   開信／點擊／寄信後登入／領取記錄、成效統計與 CSV。
   領取資格權威 = coupons + coupon_redemptions（每帳號一次、總量上限），
   campaign 只做歸因，不另發資格。 */

export type MailingCampaignRow = typeof mailingCampaigns.$inferSelect;

export interface ValidatedExperience {
  code: string;
  couponId: string;
  claimDays: number;
  couponExpiresAt: Date | null;
  remainingRedemptions: number;
  maxRedemptions: number;
  redeemedCount: number;
  recipientCount: number;
  warnings: string[];
}

/** 驗證 Wei 貼上的體驗連結／兌換碼（寄送前與「先檢查」按鈕共用）。
 *  不合格直接 throw 中文原因，絕不帶著領不到的連結寄給全員。 */
export async function validateExperienceLink(input: {
  experienceLink: string;
  recipientCount?: number;
  claimExpiresAt?: Date | null;
  now?: Date;
}): Promise<ValidatedExperience> {
  const parsed = parseExperienceInput(input.experienceLink);
  if (!parsed.ok) throw badRequest(parsed.error);
  const coupon = (await db.select().from(coupons).where(eq(coupons.code, parsed.code)).limit(1))[0] ?? null;
  const result = validateExperienceCoupon(coupon, {
    recipientCount: input.recipientCount,
    claimExpiresAt: input.claimExpiresAt ?? null,
    now: input.now,
  });
  if (!result.ok || !coupon) throw badRequest(result.errors.join(" "));
  return {
    code: parsed.code,
    couponId: coupon.id,
    claimDays: EXPERIENCE_CLAIM_DAYS,
    couponExpiresAt: coupon.endsAt ?? null,
    remainingRedemptions: result.remainingRedemptions,
    maxRedemptions: result.maxRedemptions,
    redeemedCount: result.redeemedCount,
    recipientCount: result.recipientCount,
    warnings: result.warnings,
  };
}

/** 信件 {{claimDeadline}} 文字：Wei 填的截止與兌換碼到期取較早者。 */
export function experienceClaimDeadlineText(input: { claimExpiresAt?: Date | null; couponExpiresAt?: Date | null }): string {
  const candidates = [input.claimExpiresAt, input.couponExpiresAt].filter((d): d is Date => d instanceof Date);
  const earliest = candidates.sort((a, b) => a.getTime() - b.getTime())[0] ?? null;
  return claimDeadlineText(earliest, (d) => formatTaipeiDate(d));
}

export async function createMailingCampaign(input: {
  bulkSendId: string;
  templateId: string | null;
  scenario: string;
  couponId: string;
  code: string;
  claimExpiresAt: Date | null;
  trackingWindowDays: number;
  isTest: boolean;
  createdBy: string;
  recipients: Array<{ userId: string; email: string }>;
}): Promise<MailingCampaignRow> {
  const [campaign] = await db
    .insert(mailingCampaigns)
    .values({
      bulkSendId: input.bulkSendId,
      templateId: input.templateId,
      scenario: input.scenario,
      couponId: input.couponId,
      experienceCodeHash: sha256(input.code),
      claimDays: EXPERIENCE_CLAIM_DAYS,
      linkExpiresAt: input.claimExpiresAt,
      trackingWindowDays: input.trackingWindowDays,
      isTest: input.isTest,
      createdBy: input.createdBy,
    })
    .returning();
  if (input.recipients.length) {
    await db
      .insert(mailingCampaignRecipients)
      .values(
        input.recipients.map((r) => ({
          campaignId: campaign.id,
          userId: r.userId,
          email: r.email,
          tokenHash: "",
          sendStatus: "pending",
        })),
      )
      .onConflictDoNothing();
  }
  return campaign;
}

export async function getCampaignForBulkSend(bulkSendId: string): Promise<MailingCampaignRow | null> {
  return (await db.select().from(mailingCampaigns).where(eq(mailingCampaigns.bulkSendId, bulkSendId)).limit(1))[0] ?? null;
}

/**
 * 寄給某位收件人之前呼叫：產生（或輪替）該人的追蹤 token，只存 hash，
 * 回傳信中要用的逐人領取連結與開信追蹤圖網址。續寄時已寄過的人走既有
 * 去重不會再進到這裡；未寄者換新 token，舊連結（從未寄出）自動失效。
 */
export async function prepareCampaignRecipientLinks(input: {
  campaignId: string;
  userId: string;
  email: string;
}): Promise<{ experienceLink: string; openPixelUrl: string; experienceCode: string; claimDeadline: string }> {
  const token = randomToken(24);
  const tokenHash = sha256(token);
  const existing = (
    await db
      .select({ id: mailingCampaignRecipients.id })
      .from(mailingCampaignRecipients)
      .where(and(eq(mailingCampaignRecipients.campaignId, input.campaignId), eq(mailingCampaignRecipients.userId, input.userId)))
      .limit(1)
  )[0];
  let recipientId: string;
  if (existing) {
    recipientId = existing.id;
    await db
      .update(mailingCampaignRecipients)
      .set({ tokenHash, email: input.email, updatedAt: new Date() })
      .where(eq(mailingCampaignRecipients.id, recipientId));
  } else {
    const [row] = await db
      .insert(mailingCampaignRecipients)
      .values({ campaignId: input.campaignId, userId: input.userId, email: input.email, tokenHash, sendStatus: "pending" })
      .returning({ id: mailingCampaignRecipients.id });
    recipientId = row.id;
  }
  const query = `c=${encodeURIComponent(input.campaignId)}&r=${encodeURIComponent(recipientId)}&t=${encodeURIComponent(token)}`;
  /* 兌換碼與領取截止在寄送當下從 campaign/coupon 查回來帶入，續寄時
     job payload 沒有 variables 也能正確渲染（不靠管理員重貼連結）。 */
  const { campaign, coupon } = await loadCampaignAndCoupon(input.campaignId);
  return {
    experienceLink: `${appBaseUrl()}/experience/claim?${query}`,
    openPixelUrl: `${appBaseUrl()}/api/v1/campaigns/experience/open?${query}`,
    experienceCode: coupon?.code ?? "",
    claimDeadline: experienceClaimDeadlineText({ claimExpiresAt: campaign?.linkExpiresAt ?? null, couponExpiresAt: coupon?.endsAt ?? null }),
  };
}

export async function markCampaignRecipientSent(campaignId: string, userId: string, now = new Date()): Promise<void> {
  await db
    .update(mailingCampaignRecipients)
    .set({ sendStatus: "sent", sentAt: now, failedAt: null, updatedAt: now })
    .where(and(eq(mailingCampaignRecipients.campaignId, campaignId), eq(mailingCampaignRecipients.userId, userId)));
}

export async function markCampaignRecipientFailed(campaignId: string, userId: string, now = new Date()): Promise<void> {
  await db
    .update(mailingCampaignRecipients)
    .set({ sendStatus: "failed", failedAt: now, updatedAt: now })
    .where(
      and(
        eq(mailingCampaignRecipients.campaignId, campaignId),
        eq(mailingCampaignRecipients.userId, userId),
        sql`${mailingCampaignRecipients.sentAt} is null`,
      ),
    );
}

async function findRecipientByToken(campaignId: string, recipientId: string, token: string) {
  if (!campaignId || !recipientId || !token) return null;
  const row = (
    await db
      .select()
      .from(mailingCampaignRecipients)
      .where(
        and(
          eq(mailingCampaignRecipients.id, recipientId),
          eq(mailingCampaignRecipients.campaignId, campaignId),
          eq(mailingCampaignRecipients.tokenHash, sha256(token)),
        ),
      )
      .limit(1)
  )[0];
  return row ?? null;
}

/** 開信追蹤圖載入時記錄（定義與限制見 lib/redesign-campaign.ts）。 */
export async function recordCampaignOpen(campaignId: string, recipientId: string, token: string, now = new Date()): Promise<boolean> {
  const recipient = await findRecipientByToken(campaignId, recipientId, token);
  if (!recipient) return false;
  await db
    .update(mailingCampaignRecipients)
    .set({
      openedAt: recipient.openedAt ?? now,
      openCount: sql`${mailingCampaignRecipients.openCount} + 1`,
      updatedAt: now,
    })
    .where(eq(mailingCampaignRecipients.id, recipient.id));
  return true;
}

export interface ExperienceClaimStatus {
  valid: boolean;
  expired: boolean;
  claimDays: number;
  linkExpiresAt: string | null;
  alreadyClaimed: boolean;
  claimedAt: string | null;
  membershipExpiresAt: string | null;
  rights: typeof PRO_RIGHTS;
  message: string;
}

async function loadCampaignAndCoupon(campaignId: string) {
  const campaign = (await db.select().from(mailingCampaigns).where(eq(mailingCampaigns.id, campaignId)).limit(1))[0] ?? null;
  if (!campaign) return { campaign: null, coupon: null };
  const coupon = campaign.couponId
    ? (await db.select().from(coupons).where(eq(coupons.id, campaign.couponId)).limit(1))[0] ?? null
    : null;
  return { campaign, coupon };
}

function campaignExpired(campaign: MailingCampaignRow, coupon: typeof coupons.$inferSelect | null, now: Date): boolean {
  if (campaign.linkExpiresAt && campaign.linkExpiresAt <= now) return true;
  if (coupon?.endsAt && coupon.endsAt <= now) return true;
  if (coupon && !coupon.enabled) return true;
  return false;
}

/**
 * 領取頁狀態（同時記錄一次「點連結」：到達領取頁才算點擊，信箱預覽
 * 不會觸發）。未登入也能看狀態，登入後才顯示是否已領取。
 */
export async function getExperienceClaimStatus(input: {
  campaignId: string;
  recipientId: string;
  token: string;
  userId: string | null;
  recordClick?: boolean;
  now?: Date;
}): Promise<ExperienceClaimStatus> {
  const now = input.now ?? new Date();
  const recipient = await findRecipientByToken(input.campaignId, input.recipientId, input.token);
  const { campaign, coupon } = recipient ? await loadCampaignAndCoupon(input.campaignId) : { campaign: null, coupon: null };
  if (!recipient || !campaign) {
    return {
      valid: false, expired: false, claimDays: EXPERIENCE_CLAIM_DAYS, linkExpiresAt: null,
      alreadyClaimed: false, claimedAt: null, membershipExpiresAt: null, rights: PRO_RIGHTS,
      message: "這個領取連結無效或已失效。請從信件裡重新點連結，或登入後到個人頁「PRO 權限」輸入信中的兌換碼。",
    };
  }
  if (input.recordClick !== false) {
    await db
      .update(mailingCampaignRecipients)
      .set({
        clickedAt: recipient.clickedAt ?? now,
        clickCount: sql`${mailingCampaignRecipients.clickCount} + 1`,
        updatedAt: now,
      })
      .where(eq(mailingCampaignRecipients.id, recipient.id));
  }
  const expired = campaignExpired(campaign, coupon, now);
  let alreadyClaimed = false;
  let claimedAt: Date | null = null;
  let membershipExpiresAt: Date | null = null;
  if (input.userId && campaign.couponId) {
    const redemption = (
      await db
        .select()
        .from(couponRedemptions)
        .where(and(eq(couponRedemptions.couponId, campaign.couponId), eq(couponRedemptions.userId, input.userId)))
        .limit(1)
    )[0];
    if (redemption) {
      alreadyClaimed = true;
      claimedAt = redemption.createdAt;
      const membership = (await db.select().from(memberships).where(eq(memberships.userId, input.userId)).limit(1))[0];
      membershipExpiresAt = membership?.tier === "pro" ? membership.expiresAt : null;
    }
  }
  const linkExpiresAt = [campaign.linkExpiresAt, coupon?.endsAt ?? null]
    .filter((d): d is Date => d instanceof Date)
    .sort((a, b) => a.getTime() - b.getTime())[0] ?? null;
  return {
    valid: true,
    expired,
    claimDays: campaign.claimDays,
    linkExpiresAt: linkExpiresAt?.toISOString() ?? null,
    alreadyClaimed,
    claimedAt: claimedAt?.toISOString() ?? null,
    membershipExpiresAt: membershipExpiresAt?.toISOString() ?? null,
    rights: PRO_RIGHTS,
    message: expired
      ? "這個 30 天體驗連結已經過期，無法再領取。如有疑問請聯絡客服中心。"
      : alreadyClaimed
        ? "你已經領取過這份 30 天 PRO 體驗了，每個帳號限領一次。"
        : "登入後按下領取，30 天 PRO 體驗會立即啟用。",
  };
}

/**
 * 領取 30 天 PRO 體驗（登入後、明確按下按鈕才執行，GET 不發資格，
 * 避免信箱預覽／預先載入就把資格領掉）。
 * 冪等：coupon_redemptions 唯一鍵擋重複；已領過回 alreadyClaimed，
 * 不重複延長。總量由 coupons.maxRedemptions 條件更新擋住。
 */
export async function claimExperience(input: {
  campaignId: string;
  recipientId: string;
  token: string;
  userId: string;
  now?: Date;
}): Promise<{ claimed: boolean; alreadyClaimed: boolean; claimDays: number; membershipExpiresAt: string | null; rights: typeof PRO_RIGHTS }> {
  const now = input.now ?? new Date();
  const recipient = await findRecipientByToken(input.campaignId, input.recipientId, input.token);
  if (!recipient) throw badRequest("這個領取連結無效或已失效。請從信件裡重新點連結，或到個人頁「PRO 權限」輸入信中的兌換碼。");
  const { campaign, coupon } = await loadCampaignAndCoupon(input.campaignId);
  if (!campaign || !coupon) throw badRequest("這份體驗已經不存在，請聯絡客服中心。");
  if (campaignExpired(campaign, coupon, now)) throw badRequest("這個 30 天體驗連結已經過期，無法再領取。");
  if (coupon.kind !== "pro" || coupon.value !== EXPERIENCE_CLAIM_DAYS) throw badRequest("這份體驗設定有誤，請聯絡客服中心。");

  const claimed = await db
    .insert(couponRedemptions)
    .values({ couponId: coupon.id, userId: input.userId })
    .onConflictDoNothing()
    .returning();
  if (!claimed[0]) {
    // 已領過（含直接在個人頁輸入兌換碼）：補上歸因，不重複發資格。
    await markCampaignClaimedForCoupon(coupon.id, input.userId, now);
    const membership = (await db.select().from(memberships).where(eq(memberships.userId, input.userId)).limit(1))[0];
    return {
      claimed: false, alreadyClaimed: true, claimDays: campaign.claimDays,
      membershipExpiresAt: membership?.tier === "pro" ? membership.expiresAt?.toISOString() ?? null : null,
      rights: PRO_RIGHTS,
    };
  }
  const bumped = await db
    .update(coupons)
    .set({ redeemedCount: sql`${coupons.redeemedCount} + 1` })
    .where(and(eq(coupons.id, coupon.id), sql`${coupons.redeemedCount} < ${coupons.maxRedemptions}`))
    .returning({ redeemedCount: coupons.redeemedCount });
  if (!bumped[0]) {
    await db.delete(couponRedemptions).where(eq(couponRedemptions.id, claimed[0].id));
    throw badRequest("這份 30 天體驗的可領名額已經領完了，請聯絡客服中心。");
  }
  try {
    const membership = (await grantMembership({
      userId: input.userId,
      days: EXPERIENCE_CLAIM_DAYS,
      actorId: input.userId,
      reason: "大改版早期註冊者 30 天 PRO 體驗",
      action: "extend",
    }))[0];
    await db
      .update(mailingCampaignRecipients)
      .set({ claimedAt: recipient.claimedAt ?? now, claimedByUserId: input.userId, updatedAt: now })
      .where(eq(mailingCampaignRecipients.id, recipient.id));
    await notify({
      userId: input.userId,
      kind: "membership",
      title: "🎉 30 天 PRO 體驗已啟用",
      body: `謝謝你很早就加入 StudyNova。PRO 體驗到期日：${membership?.expiresAt ? formatTaipeiDate(membership.expiresAt) : "永久"}，權利清單在個人頁「PRO 權限」。`,
      link: "/profile?tab=pro",
      dedupeKey: `redesign-experience:${campaign.id}:${input.userId}`,
    }).catch(() => undefined);
    return {
      claimed: true, alreadyClaimed: false, claimDays: campaign.claimDays,
      membershipExpiresAt: membership?.expiresAt?.toISOString() ?? null,
      rights: PRO_RIGHTS,
    };
  } catch (error) {
    await db.delete(couponRedemptions).where(eq(couponRedemptions.id, claimed[0].id));
    await db.update(coupons).set({ redeemedCount: sql`greatest(${coupons.redeemedCount} - 1, 0)` }).where(eq(coupons.id, coupon.id));
    throw error;
  }
}

/** 直接在個人頁輸入兌換碼領取時，也把活動歸因補上（成效不漏記）。 */
export async function markCampaignClaimedForCoupon(couponId: string, userId: string, now = new Date()): Promise<void> {
  const campaigns = await db.select({ id: mailingCampaigns.id }).from(mailingCampaigns).where(eq(mailingCampaigns.couponId, couponId));
  for (const campaign of campaigns) {
    await db
      .update(mailingCampaignRecipients)
      .set({ claimedAt: sql`coalesce(${mailingCampaignRecipients.claimedAt}, ${now})`, claimedByUserId: userId, updatedAt: now })
      .where(and(eq(mailingCampaignRecipients.campaignId, campaign.id), eq(mailingCampaignRecipients.userId, userId)));
  }
}

/**
 * 登入成功後記錄「寄信後登入」：只記寄出後 trackingWindowDays 天內的登入。
 * 這只證明時間順序，不證明是這封信造成的（後台文案照此說明）。
 * Fire-and-forget：失敗絕不能影響登入。
 */
export async function recordCampaignLogin(userId: string, now = new Date()): Promise<void> {
  await db.execute(sql`
    UPDATE "mailing_campaign_recipients" r
    SET "first_login_after_at" = COALESCE(r."first_login_after_at", ${now}),
        "login_count_after" = r."login_count_after" + 1,
        "updated_at" = ${now}
    FROM "mailing_campaigns" c
    WHERE r."campaign_id" = c."id"
      AND r."user_id" = ${userId}
      AND r."sent_at" IS NOT NULL
      AND r."sent_at" <= ${now}
      AND ${now} <= r."sent_at" + (c."tracking_window_days" || ' days')::interval
  `);
}

/* ------------------------------------------------------------ 成效統計 */

export async function listMailingCampaigns(limit = 20) {
  const rows = await db
    .select()
    .from(mailingCampaigns)
    .orderBy(desc(mailingCampaigns.createdAt))
    .limit(Math.min(50, Math.max(1, limit)));
  return Promise.all(rows.map(async (campaign) => ({ campaign, totals: await campaignTotals(campaign.id) })));
}

async function campaignTotals(campaignId: string): Promise<CampaignTotals> {
  const [row] = await db
    .select({
      recipients: sql<number>`count(*)::int`,
      sent: sql<number>`count(*) filter (where ${mailingCampaignRecipients.sentAt} is not null)::int`,
      failed: sql<number>`count(*) filter (where ${mailingCampaignRecipients.sendStatus} = 'failed')::int`,
      opened: sql<number>`count(*) filter (where ${mailingCampaignRecipients.openedAt} is not null)::int`,
      clicked: sql<number>`count(*) filter (where ${mailingCampaignRecipients.clickedAt} is not null)::int`,
      loggedInAfter: sql<number>`count(*) filter (where ${mailingCampaignRecipients.firstLoginAfterAt} is not null)::int`,
      claimed: sql<number>`count(*) filter (where ${mailingCampaignRecipients.claimedAt} is not null)::int`,
    })
    .from(mailingCampaignRecipients)
    .where(eq(mailingCampaignRecipients.campaignId, campaignId));
  return row ?? { recipients: 0, sent: 0, failed: 0, opened: 0, clicked: 0, loggedInAfter: 0, claimed: 0 };
}

export async function getCampaignStats(campaignId: string, input: { page?: number; pageSize?: number } = {}) {
  const campaign = (await db.select().from(mailingCampaigns).where(eq(mailingCampaigns.id, campaignId)).limit(1))[0];
  if (!campaign) throw notFound("找不到這次寄送活動");
  const page = Math.max(1, input.page ?? 1);
  const pageSize = Math.min(200, Math.max(10, input.pageSize ?? 50));
  const totals = await campaignTotals(campaignId);
  const claimer = users;
  const rows = await db
    .select({
      recipient: mailingCampaignRecipients,
      name: users.displayName,
      novaId: users.novaId,
    })
    .from(mailingCampaignRecipients)
    .leftJoin(users, eq(users.userId, mailingCampaignRecipients.userId))
    .where(eq(mailingCampaignRecipients.campaignId, campaignId))
    .orderBy(desc(mailingCampaignRecipients.claimedAt), desc(mailingCampaignRecipients.clickedAt), desc(mailingCampaignRecipients.sentAt))
    .limit(pageSize)
    .offset((page - 1) * pageSize);
  const claimerIds = [...new Set(rows.map((r) => r.recipient.claimedByUserId).filter((v): v is string => Boolean(v)))];
  const claimerRows = claimerIds.length
    ? await db.select({ userId: claimer.userId, novaId: claimer.novaId }).from(claimer).where(sql`${claimer.userId} = any(${sql.raw(`ARRAY[${claimerIds.map((i) => `'${i.replace(/'/g, "")}'`).join(",")}]::uuid[]`)})`)
    : [];
  const claimerNovaId = new Map(claimerRows.map((r) => [r.userId, r.novaId]));
  return {
    campaign: {
      id: campaign.id,
      bulkSendId: campaign.bulkSendId,
      scenario: campaign.scenario,
      claimDays: campaign.claimDays,
      linkExpiresAt: campaign.linkExpiresAt?.toISOString() ?? null,
      trackingWindowDays: campaign.trackingWindowDays,
      isTest: campaign.isTest,
      createdAt: campaign.createdAt.toISOString(),
    },
    totals,
    rates: campaignRates(totals),
    page,
    pageSize,
    recipients: rows.map((r) => ({
      id: r.recipient.id,
      userId: r.recipient.userId,
      name: r.name ?? "",
      novaId: r.novaId ?? "",
      email: r.recipient.email,
      sendStatus: r.recipient.sendStatus,
      sentAt: r.recipient.sentAt?.toISOString() ?? null,
      openedAt: r.recipient.openedAt?.toISOString() ?? null,
      openCount: r.recipient.openCount,
      clickedAt: r.recipient.clickedAt?.toISOString() ?? null,
      clickCount: r.recipient.clickCount,
      firstLoginAfterAt: r.recipient.firstLoginAfterAt?.toISOString() ?? null,
      loginCountAfter: r.recipient.loginCountAfter,
      claimedAt: r.recipient.claimedAt?.toISOString() ?? null,
      claimedByNovaId: r.recipient.claimedByUserId ? claimerNovaId.get(r.recipient.claimedByUserId) ?? null : null,
    })),
  };
}

export async function exportCampaignCsv(campaignId: string): Promise<string> {
  const stats = await getCampaignStats(campaignId, { page: 1, pageSize: 200 });
  // 全部收件人分頁撈完（全員信規模小；上限保護避免無限迴圈）。
  const all = [...stats.recipients];
  let page = 2;
  while (all.length < stats.totals.recipients && page <= 100) {
    const next = await getCampaignStats(campaignId, { page, pageSize: 200 });
    if (!next.recipients.length) break;
    all.push(...next.recipients);
    page += 1;
  }
  const fmt = (v: string | null) => (v ? formatTaipeiDateTime(v) : null);
  const rows: CampaignRecipientRow[] = all.map((r) => ({
    name: r.name,
    novaId: r.novaId,
    email: r.email,
    sendStatus: r.sendStatus,
    sentAt: fmt(r.sentAt),
    openedAt: fmt(r.openedAt),
    openCount: r.openCount,
    clickedAt: fmt(r.clickedAt),
    clickCount: r.clickCount,
    firstLoginAfterAt: fmt(r.firstLoginAfterAt),
    loginCountAfter: r.loginCountAfter,
    claimedAt: fmt(r.claimedAt),
    claimedByNovaId: r.claimedByNovaId,
  }));
  return campaignRecipientsCsv(rows);
}
