import { and, desc, eq, ilike, inArray, or, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  emailMessageLogs,
  mailingBulkSends,
  mailingTemplates,
  memberships,
  users,
  userSettings,
} from "@/db/schema";
import { addDaysStr, badRequest, notFound, todayStr } from "./core";
import { sendAccountEmail, smtpConfigured } from "./email";
import { notify, notifyAdmins, pushConfigured, resolveAudience, type NotifyInput } from "./notify";

/* ------------------------------------------------ 寄件專區（手動制） */
/* 全部 mailing 業務邏輯：不活躍旗標、範本渲染、收件人解析、bulk-send 執行、
   手動提醒紀錄寫入。沒有任何自動寄信／自動刪除：提醒候選人門檻（30 天）
   與刪除候選人門檻（提醒後 7 天）都只是名單旗標，動作一律由管理員在
   寄件專區手動觸發。舊 inactive_reminder 自動 job 已停用（見 queue.ts）。 */

export const MAILING_EMAILS_PER_RUN_CAP = 400;
export const INACTIVE_REMINDER_DAYS = 30;
export const INACTIVE_REMINDER_GRACE_DAYS = 7;

const DAY_MS = 86_400_000;
const DEFAULT_APP_URL = "https://study-nova-psi.vercel.app";

export function defaultLoginLink(): string {
  return `${process.env.NEXT_PUBLIC_APP_URL ?? DEFAULT_APP_URL}/login`;
}

function escapeHtml(value: string) {
  return value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char] ?? char));
}

/* ------------------------------------------------------ 不活躍旗標 */

export type InactiveFlag = "reminder-candidate" | "in-window" | "deletion-candidate" | "active";

export interface InactiveFlagInput {
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
  inactiveReminderCount: number;
  inactiveFirstNotifiedAt: Date | null;
}

/** 最後活動 = lastLoginAt／lastSeenAt／createdAt 三取一（從未登入者以註冊日計）。 */
export function lastActivityOf(input: Pick<InactiveFlagInput, "lastLoginAt" | "lastSeenAt" | "createdAt">): Date {
  const candidates = [input.lastLoginAt, input.lastSeenAt, input.createdAt].filter((d): d is Date => d instanceof Date);
  return candidates.sort((a, b) => b.getTime() - a.getTime())[0] ?? input.createdAt;
}

export function daysInactiveOf(input: Pick<InactiveFlagInput, "lastLoginAt" | "lastSeenAt" | "createdAt">, now = new Date()): number {
  return Math.floor((now.getTime() - lastActivityOf(input).getTime()) / DAY_MS);
}

export function daysSinceReminderOf(input: Pick<InactiveFlagInput, "inactiveFirstNotifiedAt">, now = new Date()): number | null {
  if (!input.inactiveFirstNotifiedAt) return null;
  return Math.floor((now.getTime() - input.inactiveFirstNotifiedAt.getTime()) / DAY_MS);
}

/**
 * 旗標（唯一準則）：
 * - daysInactive < 30 → active（不在名單內）
 * - >= 30 且從未手動提醒 → reminder-candidate
 * - 已提醒、7 天內、且提醒後無新活動 → in-window
 * - 已提醒滿 7 天、且提醒後無新活動 → deletion-candidate
 * - 提醒後回來登入過（lastActivity >= inactiveFirstNotifiedAt）→ active
 * deletionScheduledAt（舊自動排程殘留）完全不參與旗標計算。
 */
export function flagForUser(input: InactiveFlagInput, now = new Date()): InactiveFlag {
  if (daysInactiveOf(input, now) < INACTIVE_REMINDER_DAYS) return "active";
  if (input.inactiveReminderCount <= 0 || !input.inactiveFirstNotifiedAt) return "reminder-candidate";
  if (lastActivityOf(input) >= input.inactiveFirstNotifiedAt) return "active";
  const daysSince = daysSinceReminderOf(input, now) ?? 0;
  return daysSince >= INACTIVE_REMINDER_GRACE_DAYS ? "deletion-candidate" : "in-window";
}

/* ------------------------------------------------------ 範本渲染 */

const VARIABLE_RE = /\{\{\s*([A-Za-z0-9_]+)\s*\}\}/g;

/** 渲染 {{變數}}：變數值一律 HTML-escape；未知變數保留原文並列入 missingVariables，不得靜默刪掉。 */
export function renderTemplate(input: string, values: Record<string, string>): { rendered: string; missingVariables: string[] } {
  const missing: string[] = [];
  const rendered = input.replace(VARIABLE_RE, (match, key: string) => {
    if (key in values) return escapeHtml(values[key]);
    if (!missing.includes(key)) missing.push(key);
    return match;
  });
  return { rendered, missingVariables: missing };
}

export function htmlToText(html: string): string {
  return html
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<\/(p|div|h1|h2|h3|li|tr)>/gi, "\n")
    .replace(/<[^>]+>/g, "")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

/** 品牌信頭（沿用 accountEmailTemplate 的版式：深藍信頭＋米白卡片＋頁尾）。 */
export function mailingHtmlShell(input: { bodyHtml: string }): string {
  return `<!doctype html><html><body style="margin:0;background:#f4ebdd;font-family:Arial,'Noto Sans TC',sans-serif;color:#102940"><div style="max-width:620px;margin:32px auto;padding:12px"><div style="background:#fffdf9;border:1px solid #e4d8c7;border-radius:24px;overflow:hidden"><div style="padding:28px 32px;background:#102940;color:white"><div style="font-size:24px;font-weight:800">Study<span style="color:#2cb9b0">Nova</span></div><div style="margin-top:8px;color:#b8dfe0;font-size:13px">讓學習更聰明，讓進步看得見</div></div><div style="padding:32px">${input.bodyHtml}</div><div style="padding:18px 32px;border-top:1px solid #eee5d8;color:#7b8794;font-size:12px">此信由 StudyNova 系統發送，請勿直接回覆。</div></div></div></body></html>`;
}

export interface TemplateValuesInput {
  displayName: string;
  novaId: string;
  email: string;
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
}

/** 範本變數：{{name}} {{novaId}} {{email}} {{daysInactive}} {{lastActiveDate}}
 *  {{deadlineDate}} {{loginLink}} {{reason}}。lastActiveDate／deadlineDate
 *  皆為台北時間 YYYY-MM-DD；deadlineDate 預設＝提醒日＋7 天。 */
export function buildTemplateValues(
  user: TemplateValuesInput,
  overrides: Record<string, string> = {},
  now = new Date(),
): Record<string, string> {
  const lastActivity = lastActivityOf(user);
  return {
    name: user.displayName,
    novaId: user.novaId,
    email: user.email,
    daysInactive: String(daysInactiveOf(user, now)),
    lastActiveDate: todayStr(lastActivity),
    deadlineDate: overrides.deadlineDate ?? addDaysStr(todayStr(now), INACTIVE_REMINDER_GRACE_DAYS),
    loginLink: overrides.loginLink ?? defaultLoginLink(),
    reason: overrides.reason ?? "",
    ...overrides,
  };
}

/* -------------------------------------------------- 預設範本（大聲版） */

/* 文案紅線：不得寫「系統將在 7 天後自動刪除你的帳號」或任何暗示自動刪除
   的字句；只能寫「可能被刪除，由管理員決定」。「7 天」只代表 Wei 給的
   寬限期，不是系統自動執行的倒數。 */
export const DEFAULT_TEMPLATES: Array<{ name: string; scenario: string; subject: string; body: string; variables: string[] }> = [
  {
    name: "不活躍提醒（大聲版）",
    scenario: "inactivity_warning",
    subject: "⚠️ 你的 StudyNova 帳號將被刪除 — 請在 {{deadlineDate}} 前登入",
    body: [
      `<div style="background:#dc2626;color:#fff;text-align:center;padding:20px 16px;border-radius:12px;font-size:26px;font-weight:800">⚠️ 帳號即將刪除</div>`,
      `<p style="font-size:26px;font-weight:800;line-height:1.4;margin:24px 0 8px">請在 {{deadlineDate}} 前重新登入</p>`,
      `<p style="color:#526173;line-height:1.8">{{name}}，你已經 {{daysInactive}} 天沒有登入 StudyNova（上次活動：{{lastActiveDate}}）。</p>`,
      `<p style="line-height:1.8"><strong>如果你在 {{deadlineDate}} 前沒有回來登入，你的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。</strong></p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="display:inline-block;padding:14px 24px;background:#19aaa7;color:white;text-decoration:none;border-radius:12px;font-weight:700">立即登入，保住我的帳號</a></div>`,
      `<p style="color:#7b8794;font-size:13px;line-height:1.7">若按鈕無法使用，請將下方連結貼到瀏覽器：<br>{{loginLink}}</p>`,
      `<p style="color:#526173;line-height:1.8">登入後帳號即恢復正常；如有問題請聯絡客服。</p>`,
    ].join(""),
    variables: ["name", "daysInactive", "lastActiveDate", "deadlineDate", "loginLink"],
  },
];

/** 管理員首次開寄件專區時，若範本表為空才寫入預設範本（避免 migration 與文案耦合）。 */
export async function ensureDefaultTemplates(): Promise<void> {
  const existing = await db.select({ id: mailingTemplates.id }).from(mailingTemplates).limit(1);
  if (existing[0]) return;
  await db.insert(mailingTemplates).values(DEFAULT_TEMPLATES.map((t) => ({ ...t, createdBy: null, updatedBy: null })));
}

/* -------------------------------------------------- 手動提醒紀錄（§12.7） */

/**
 * 提醒寄送成功後才寫：inactiveFirstNotifiedAt 重設為本次寄送時間（重寄＝
 * 重設 7 天寬限期）、inactiveReminderCount +1、清除舊自動排程殘留
 * deletionScheduledAt（此後永不寫入）。寄送失敗不寫，旗標不變。
 * inactiveSecondNotifiedAt 始終不用。
 */
export async function recordManualReminder(userId: string, now = new Date()): Promise<void> {
  await db
    .update(users)
    .set({
      inactiveFirstNotifiedAt: now,
      inactiveReminderCount: sql`${users.inactiveReminderCount} + 1`,
      deletionScheduledAt: null,
      updatedAt: now,
    })
    .where(eq(users.userId, userId));
}

/* ------------------------------------------------------ 不活躍名單 */

export interface InactiveListUser {
  id: string;
  name: string;
  email: string;
  novaId: string;
  grade: number;
  schoolLevel: string;
  tier: string;
  status: string;
  lastActivity: string;
  daysInactive: number;
  inactiveFirstNotifiedAt: string | null;
  inactiveReminderCount: number;
  daysSinceReminder: number | null;
  deletionScheduledAt: string | null;
  flag: InactiveFlag;
  userUrl: string;
}

export interface InactiveCounts {
  reminderCandidates: number;
  inReminderWindow: number;
  deletionCandidates: number;
}

const INACTIVE_FLAG_FILTERS: Record<string, InactiveFlag> = {
  reminder: "reminder-candidate",
  window: "in-window",
  deletion: "deletion-candidate",
};

/** 不活躍名單：母體為 status = "active" 且 role = "student" 且 isSystem = false，
 *  只回傳 daysInactive >= 30 者（flag=all 時亦然）。deletionScheduledAt 原值
 *  照實回傳，僅供顯示「舊自動排程（已失效）」，不參與旗標計算。
 *  「blocked」（能否刪除）不在此預先計算：刪除的唯一權威是既有
 *  POST /admin/users/bulk（action: "delete_account"）。 */
export async function listInactiveUsers(input: {
  flag?: string;
  q?: string;
  page?: number;
  pageSize?: number;
  now?: Date;
}): Promise<{ users: InactiveListUser[]; total: number; page: number; pageSize: number; counts: InactiveCounts }> {
  const now = input.now ?? new Date();
  const page = Math.max(1, input.page ?? 1);
  const pageSize = Math.min(50, Math.max(10, input.pageSize ?? 25));
  const q = (input.q ?? "").trim();
  const like = `%${q}%`;
  const cutoff = new Date(now.getTime() - INACTIVE_REMINDER_DAYS * DAY_MS);
  const lastActivityExpr = sql<Date>`greatest(${users.lastLoginAt}, ${users.lastSeenAt}, ${users.createdAt})`;
  const rows = await db
    .select({
      userId: users.userId,
      novaId: users.novaId,
      email: users.email,
      displayName: users.displayName,
      status: users.status,
      lastLoginAt: users.lastLoginAt,
      lastSeenAt: users.lastSeenAt,
      createdAt: users.createdAt,
      inactiveReminderCount: users.inactiveReminderCount,
      inactiveFirstNotifiedAt: users.inactiveFirstNotifiedAt,
      deletionScheduledAt: users.deletionScheduledAt,
      grade: userSettings.grade,
      schoolLevel: userSettings.schoolLevel,
      tier: memberships.tier,
      lastActivity: lastActivityExpr,
    })
    .from(users)
    .leftJoin(userSettings, eq(userSettings.userId, users.userId))
    .leftJoin(memberships, eq(memberships.userId, users.userId))
    .where(
      and(
        eq(users.status, "active"),
        eq(users.role, "student"),
        eq(users.isSystem, false),
        sql`${lastActivityExpr} <= ${cutoff}`,
        q ? or(ilike(users.novaId, like), ilike(users.email, like), ilike(users.displayName, like)) : sql`true`,
      ),
    )
    .orderBy(sql`${lastActivityExpr} asc`);
  const counts: InactiveCounts = { reminderCandidates: 0, inReminderWindow: 0, deletionCandidates: 0 };
  const mapped: InactiveListUser[] = rows.map((row) => {
    const flag = flagForUser(
      {
        lastLoginAt: row.lastLoginAt,
        lastSeenAt: row.lastSeenAt,
        createdAt: row.createdAt,
        inactiveReminderCount: row.inactiveReminderCount ?? 0,
        inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt,
      },
      now,
    );
    if (flag === "reminder-candidate") counts.reminderCandidates += 1;
    else if (flag === "in-window") counts.inReminderWindow += 1;
    else if (flag === "deletion-candidate") counts.deletionCandidates += 1;
    const lastActivity = lastActivityOf({ lastLoginAt: row.lastLoginAt, lastSeenAt: row.lastSeenAt, createdAt: row.createdAt });
    return {
      id: row.userId,
      name: row.displayName,
      email: row.email,
      novaId: row.novaId,
      grade: row.grade ?? 1,
      schoolLevel: row.schoolLevel ?? "junior",
      tier: row.tier ?? "free",
      status: row.status,
      lastActivity: lastActivity.toISOString(),
      daysInactive: daysInactiveOf({ lastLoginAt: row.lastLoginAt, lastSeenAt: row.lastSeenAt, createdAt: row.createdAt }, now),
      inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt?.toISOString() ?? null,
      inactiveReminderCount: row.inactiveReminderCount ?? 0,
      daysSinceReminder: daysSinceReminderOf({ inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt }, now),
      deletionScheduledAt: row.deletionScheduledAt?.toISOString() ?? null,
      flag,
      userUrl: `/admin/users/${row.userId}`,
    };
  });
  const wantedFlag = INACTIVE_FLAG_FILTERS[input.flag ?? "all"];
  const filtered = wantedFlag ? mapped.filter((u) => u.flag === wantedFlag) : mapped;
  return {
    users: filtered.slice((page - 1) * pageSize, page * pageSize),
    total: filtered.length,
    page,
    pageSize,
    counts,
  };
}

export async function getMailingOverview(now = new Date()) {
  const inactive = await listInactiveUsers({ flag: "all", page: 1, pageSize: 10, now });
  const [stale] = await db
    .select({ count: sql<number>`count(*)::int` })
    .from(users)
    .where(and(eq(users.status, "active"), eq(users.role, "student"), sql`${users.deletionScheduledAt} is not null`));
  const recent = await db
    .select({
      id: mailingBulkSends.id,
      scenario: mailingBulkSends.scenario,
      channel: mailingBulkSends.channel,
      status: mailingBulkSends.status,
      total: mailingBulkSends.total,
      sent: mailingBulkSends.sent,
      failed: mailingBulkSends.failed,
      createdAt: mailingBulkSends.createdAt,
    })
    .from(mailingBulkSends)
    .orderBy(desc(mailingBulkSends.createdAt))
    .limit(5);
  const [templates] = await db.select({ count: sql<number>`count(*)::int` }).from(mailingTemplates);
  return {
    smtpConfigured: smtpConfigured(),
    pushConfigured: pushConfigured(),
    counts: {
      reminderCandidates: inactive.counts.reminderCandidates,
      inReminderWindow: inactive.counts.inReminderWindow,
      deletionCandidates: inactive.counts.deletionCandidates,
      totalInactive30d: inactive.total,
    },
    staleAutoScheduleCount: stale?.count ?? 0,
    recentBulkSends: recent,
    templatesCount: templates?.count ?? 0,
  };
}

/* ------------------------------------------------------ 收件人解析 */

export interface MailingRecipientPreview {
  id: string;
  name: string;
  email: string;
  novaId: string;
}

/** audience（resolveAudience）與直接指定的 userIds 取聯集去重；只留找得到
 *  且 status = "active" 的使用者。audience 未指定時只取 userIds，不解析
 *  全體（舊預設 "all" 會讓「單一 Email／指定使用者」誤寄給所有人）。 */
export async function resolveMailingRecipients(input: {
  audience?: string;
  audienceIds: string[];
  userIds: string[];
}): Promise<{ ids: string[]; profiles: MailingRecipientPreview[]; warnings: string[] }> {
  const resolved = input.audience ? await resolveAudience(input.audience, input.audienceIds) : [];
  const ids = [...new Set([...resolved, ...input.userIds])];
  if (!ids.length) return { ids: [], profiles: [], warnings: [] };
  const rows = await db
    .select({ userId: users.userId, email: users.email, displayName: users.displayName, novaId: users.novaId })
    .from(users)
    .where(and(inArray(users.userId, ids), eq(users.status, "active")));
  const byId = new Map(rows.map((r) => [r.userId, r]));
  const profiles: MailingRecipientPreview[] = ids
    .map((id) => byId.get(id))
    .filter((r): r is NonNullable<typeof r> => Boolean(r))
    .map((r) => ({ id: r.userId, name: r.displayName, email: r.email, novaId: r.novaId }));
  const warnings: string[] = [];
  const noEmail = profiles.filter((p) => !p.email.trim()).length;
  if (noEmail > 0) warnings.push(`收件人中有 ${noEmail} 人無 email，將跳過`);
  return { ids: profiles.map((p) => p.id), profiles, warnings };
}

/* -------------------------------------------------- 範本預覽（generate） */

export async function generateTemplatePreview(
  templateId: string,
  input: { userId?: string; variables?: Record<string, string>; now?: Date },
): Promise<{ subject: string; body: string; html: string; missingVariables: string[] }> {
  const now = input.now ?? new Date();
  const template = (await db.select().from(mailingTemplates).where(eq(mailingTemplates.id, templateId)).limit(1))[0];
  if (!template) throw notFound("找不到範本");
  const user = input.userId
    ? (await db.select().from(users).where(eq(users.userId, input.userId)).limit(1))[0]
    : null;
  const values = user
    ? buildTemplateValues(user, input.variables ?? {}, now)
    : {
        name: "陳小明",
        novaId: "NV-XXXX-XXXX",
        email: "student@example.com",
        daysInactive: "42",
        lastActiveDate: todayStr(new Date(now.getTime() - 42 * DAY_MS)),
        deadlineDate: addDaysStr(todayStr(now), INACTIVE_REMINDER_GRACE_DAYS),
        loginLink: defaultLoginLink(),
        reason: "（範例原因）",
        ...(input.variables ?? {}),
      };
  const subject = renderTemplate(template.subject, values);
  const body = renderTemplate(template.body, values);
  return {
    subject: subject.rendered,
    body: body.rendered,
    html: mailingHtmlShell({ bodyHtml: body.rendered }),
    missingVariables: [...new Set([...subject.missingVariables, ...body.missingVariables])],
  };
}

/* -------------------------------------------------- 建立 bulk-send 任務 */

export type MailingBulkSendJob = {
  bulkSendId: string;
  variables?: Record<string, string>;
  link?: string;
  push?: boolean;
};

export async function startMailingBulkSend(input: {
  adminId: string;
  channel: "email" | "notification" | "both";
  scenario: string;
  templateId?: string | null;
  subject: string;
  body: string;
  audience?: string;
  audienceIds: string[];
  userIds: string[];
  variables?: Record<string, string>;
  link?: string;
  push?: boolean;
  sendAt?: Date | null;
  enqueue: (job: { name: "mailing_bulk_send"; payload: Record<string, unknown>; uniqueKey: string; runAt?: Date }) => Promise<{ queued: boolean }>;
}): Promise<{ bulkSendId: string; queued: boolean; total: number; capped: boolean; status: string }> {
  if (input.channel !== "notification" && !smtpConfigured()) {
    throw badRequest("尚未設定 Gmail SMTP：SMTP_USER 與 SMTP_PASSWORD，無法寄信");
  }
  const { ids } = await resolveMailingRecipients({ audience: input.audience, audienceIds: input.audienceIds, userIds: input.userIds });
  if (!ids.length) throw badRequest("沒有收件人");
  const rows = await db
    .insert(mailingBulkSends)
    .values({
      templateId: input.templateId ?? null,
      scenario: input.scenario,
      channel: input.channel,
      subject: input.subject,
      body: input.body,
      audience: input.audience ?? "users",
      audienceIds: input.audienceIds,
      recipientIds: ids,
      status: "queued",
      total: ids.length,
      cap: MAILING_EMAILS_PER_RUN_CAP,
      createdBy: input.adminId,
    })
    .returning();
  const bulkSend = rows[0];
  const runAt = input.sendAt && input.sendAt > new Date() ? input.sendAt : undefined;
  const { queued } = await input.enqueue({
    name: "mailing_bulk_send",
    payload: { bulkSendId: bulkSend.id, variables: input.variables ?? {}, link: input.link, push: input.push },
    uniqueKey: `mailing-bulk:${bulkSend.id}`,
    runAt,
  });
  return { bulkSendId: bulkSend.id, queued, total: bulkSend.total, capped: bulkSend.total > bulkSend.cap, status: "queued" };
}

/* -------------------------------------------------- bulk-send 執行 */

export interface MailingRecipientProfile {
  userId: string;
  email: string;
  displayName: string;
  novaId: string;
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
  inactiveReminderCount: number;
  inactiveFirstNotifiedAt: Date | null;
}

export type MailingBulkSendRow = typeof mailingBulkSends.$inferSelect;

export interface MailingStore {
  getBulkSend(id: string): Promise<MailingBulkSendRow | null>;
  setRunning(id: string): Promise<void>;
  /** 已有一筆同 bulkSendId 且 status = "sent" 的 email log 的收件 email（小寫）。 */
  listSentEmailRecipients(bulkSendId: string): Promise<Set<string>>;
  getRecipient(userId: string): Promise<MailingRecipientProfile | null>;
  recordReminder(userId: string, now: Date): Promise<void>;
  updateBulkSend(
    id: string,
    patch: { sent: number; failed: number; skipped: number; status: string; error?: string; completedAt?: Date | null },
  ): Promise<void>;
}

export const dbMailingStore: MailingStore = {
  async getBulkSend(id) {
    return (await db.select().from(mailingBulkSends).where(eq(mailingBulkSends.id, id)).limit(1))[0] ?? null;
  },

  async setRunning(id) {
    await db.update(mailingBulkSends).set({ status: "running", updatedAt: new Date() }).where(eq(mailingBulkSends.id, id));
  },

  async listSentEmailRecipients(bulkSendId) {
    const rows = await db
      .select({ recipient: emailMessageLogs.recipient })
      .from(emailMessageLogs)
      .where(
        and(
          eq(emailMessageLogs.kind, "mailing_bulk"),
          eq(emailMessageLogs.status, "sent"),
          sql`${emailMessageLogs.metadata}->>'mailingBulkSendId' = ${bulkSendId}`,
        ),
      );
    return new Set(rows.map((r) => r.recipient.toLowerCase()));
  },

  async getRecipient(userId) {
    const row = (await db.select().from(users).where(eq(users.userId, userId)).limit(1))[0];
    if (!row) return null;
    return {
      userId: row.userId,
      email: row.email,
      displayName: row.displayName,
      novaId: row.novaId,
      lastLoginAt: row.lastLoginAt,
      lastSeenAt: row.lastSeenAt,
      createdAt: row.createdAt,
      inactiveReminderCount: row.inactiveReminderCount ?? 0,
      inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt,
    };
  },

  async recordReminder(userId, now) {
    await recordManualReminder(userId, now);
  },

  async updateBulkSend(id, patch) {
    await db
      .update(mailingBulkSends)
      .set({ sent: patch.sent, failed: patch.failed, skipped: patch.skipped, status: patch.status, error: patch.error ?? "", completedAt: patch.completedAt ?? null, updatedAt: new Date() })
      .where(eq(mailingBulkSends.id, id));
  },
};

export type MailingEmailSender = (
  to: string,
  message: { subject: string; html: string; text: string },
  meta: { actorId: string | null; kind: string; displayName: string; metadata: Record<string, unknown> },
) => Promise<{ sent: boolean; configured: boolean }>;

async function defaultSendEmail(
  to: string,
  message: { subject: string; html: string; text: string },
  meta: { actorId: string | null; kind: string; displayName: string; metadata: Record<string, unknown> },
): Promise<{ sent: boolean; configured: boolean }> {
  return sendAccountEmail(to, message, meta);
}

export interface MailingBulkSendResult {
  bulkSendId: string;
  status: string;
  sent: number;
  failed: number;
  skipped: number;
  capped: boolean;
  detail: string;
}

/**
 * 執行一個 bulk-send 任務（queue.ts 的 mailing_bulk_send handler 只做轉呼叫）。
 *
 * - 冪等：status = "done" 直接回傳不重寄；email 靠同 bulkSendId＋同 recipient
 *   且 status = "sent" 的 emailMessageLogs 跳過，通知靠 notif_dedupe_uq。
 * - 單人失敗不中斷整批（catch 後記 failed + 1，繼續下一人）。
 * - Gmail 上限：每輪（單一任務的一次執行）最多寄 MAILING_EMAILS_PER_RUN_CAP
 *   封 email（計每次 sendAccountEmail 呼叫）；達到即停，任務 status =
 *   "partial_capped"，剩餘收件人由管理員隔天從同一任務續寄（resume 重新
 *   enqueue，走上述去重，不會重寄）。
 * - scenario = "inactivity_warning" 且 email 寄出成功後，立即對該使用者寫
 *   手動提醒紀錄（recordManualReminder：重設 7 天寬限期、次數 +1、清除舊
 *   自動排程殘留）。
 * - 通知通道的 link／push 與 send 端的 variables 覆寫由 job payload 攜帶
 *   （mailing_bulk_sends 表依規格 §12.2 沒有這些欄位）；缺省時 link 依
 *   scenario 預設（inactivity_warning → /login，其餘 → /dashboard），push 預設 true。
 */
export async function runMailingBulkSend(
  bulkSendId: string,
  opts: {
    now?: Date;
    store?: MailingStore;
    sendEmail?: MailingEmailSender;
    sendNotification?: (input: NotifyInput) => Promise<boolean>;
    notifyAdminsFn?: typeof notifyAdmins;
    job?: { variables?: Record<string, string>; link?: string; push?: boolean };
  } = {},
): Promise<MailingBulkSendResult> {
  const now = opts.now ?? new Date();
  const store = opts.store ?? dbMailingStore;
  const sendEmail = opts.sendEmail ?? defaultSendEmail;
  const sendNotification = opts.sendNotification ?? notify;
  const notifyAdminsFn = opts.notifyAdminsFn ?? notifyAdmins;
  const job = opts.job ?? {};
  const row = await store.getBulkSend(bulkSendId);
  if (!row) throw new Error(`找不到大量寄送任務 ${bulkSendId}`);
  if (row.status === "done") {
    return { bulkSendId: row.id, status: "done", sent: row.sent, failed: row.failed, skipped: row.skipped, capped: false, detail: `大量寄送 ${row.id} 已完成，不重複寄送` };
  }
  let sent = row.sent;
  let failed = row.failed;
  let skipped = row.skipped;
  const wantsEmail = row.channel === "email" || row.channel === "both";
  const wantsNotification = row.channel === "notification" || row.channel === "both";
  const link = typeof job.link === "string" && job.link ? job.link : row.scenario === "inactivity_warning" ? "/login" : "/dashboard";
  const push = job.push !== false;
  try {
    await store.setRunning(row.id);
    const sentEmails = await store.listSentEmailRecipients(row.id);
    let emailAttempts = 0;
    let capped = false;
    for (const userId of row.recipientIds) {
      if (capped) break;
      const profile = await store.getRecipient(userId);
      if (!profile) {
        failed += 1;
        console.error("[mailing] bulk-send recipient missing", { bulkSendId: row.id, userId });
        continue;
      }
      const values = buildTemplateValues(profile, job.variables ?? {}, now);
      const subject = renderTemplate(row.subject, values).rendered;
      const body = renderTemplate(row.body, values).rendered;
      if (wantsEmail) {
        if (!profile.email.trim()) {
          failed += 1;
        } else if (sentEmails.has(profile.email.toLowerCase())) {
          skipped += 1;
        } else {
          if (emailAttempts >= row.cap) {
            capped = true;
            break;
          }
          emailAttempts += 1;
          try {
            const result = await sendEmail(
              profile.email,
              { subject, html: mailingHtmlShell({ bodyHtml: body }), text: htmlToText(body) },
              { actorId: row.createdBy, kind: "mailing_bulk", displayName: profile.displayName, metadata: { mailingBulkSendId: row.id, templateId: row.templateId, scenario: row.scenario } },
            );
            if (result.sent) {
              sent += 1;
              sentEmails.add(profile.email.toLowerCase());
              if (row.scenario === "inactivity_warning") {
                try {
                  await store.recordReminder(profile.userId, now);
                } catch (error) {
                  console.error("[mailing] failed to record manual reminder", { bulkSendId: row.id, userId: profile.userId, error });
                }
              }
            } else {
              failed += 1;
            }
          } catch (error) {
            failed += 1;
            console.error("[mailing] bulk-send email failed", { bulkSendId: row.id, userId: profile.userId, error });
          }
        }
      }
      if (wantsNotification) {
        try {
          const created = await sendNotification({
            userId: profile.userId,
            kind: "mailing_bulk",
            title: subject,
            body,
            link,
            push,
            dedupeKey: `mailing-bulk:${row.id}:${profile.userId}`,
          });
          if (created) sent += 1;
          else skipped += 1;
        } catch (error) {
          failed += 1;
          console.error("[mailing] bulk-send notification failed", { bulkSendId: row.id, userId: profile.userId, error });
        }
      }
    }
    const status = capped ? "partial_capped" : "done";
    const sentEmailTotal = sentEmails.size;
    const remaining = Math.max(0, row.total - sentEmailTotal);
    await store.updateBulkSend(row.id, { sent, failed, skipped, status, completedAt: capped ? null : now });
    const detail = capped
      ? `大量寄送已達單輪上限 ${row.cap}：已寄 ${sentEmailTotal}／共 ${row.total}，剩餘 ${remaining} 人請明天再從同一任務續寄`
      : `大量寄送 ${row.id} 完成：成功 ${sent}，失敗 ${failed}，跳過 ${skipped}`;
    try {
      await notifyAdminsFn({
        kind: "mailing_bulk_done",
        title: "大量寄送完成",
        body: capped
          ? `大量寄送已達單輪上限 ${row.cap}：已寄 ${sentEmailTotal}／共 ${row.total}，剩餘 ${remaining} 人請明天再從同一任務續寄。`
          : `大量寄送完成：成功 ${sent}，失敗 ${failed}，跳過 ${skipped}，共 ${row.total} 位收件人。`,
        link: "/admin/mailing",
        dedupeKey: `mailing-bulk-done:${row.id}:${status}`,
      });
    } catch (error) {
      console.error("[mailing] failed to notify admins of bulk-send completion", { bulkSendId: row.id, error });
    }
    return { bulkSendId: row.id, status, sent, failed, skipped, capped, detail };
  } catch (error) {
    const message = error instanceof Error ? error.message.slice(0, 300) : "unknown";
    try {
      await store.updateBulkSend(row.id, { sent, failed, skipped, status: "failed", error: message, completedAt: null });
    } catch {
      /* 失敗紀錄本身失敗時不掩蓋原始錯誤 */
    }
    throw error;
  }
}
