import { and, desc, eq, inArray, or, sql } from "drizzle-orm";
import { db } from "@/db";
import { accountDeletionCases, deletedAccounts, users } from "@/db/schema";
import { badRequest, notFound } from "./core";
import { adminLog } from "./economy";
import { accountDeletedEmailTemplate, preDeleteNoticeEmailTemplate, sendAccountEmail } from "./email";
import {
  buildTemplateValues,
  DEFAULT_TEMPLATES,
  htmlToText,
  INACTIVE_REMINDER_GRACE_DAYS,
  listMailingTemplates,
  mailingHtmlShell,
  recordManualReminder,
  renderTemplate,
} from "./mailing";
import { notifyAdmins } from "./notify";

/* ---------------------------------------------- 待刪除清單（手動刪除） */
/* 流程（全部手動，系統永遠不自動刪除）：
 * 1. 管理員寄警告信（寄件專區大量／單封／本清單）→ 案件建立，7 天倒數
 *    （既有政策 INACTIVE_REMINDER_GRACE_DAYS，警告信文案寫的也是 7 天）。
 * 2. 倒數到期 → 出現在待刪除清單「已到期」區，等管理員決定。
 * 3. 管理員先按「寄刪除前通知信」：道歉＋說明原因＋30 分鐘內刪除。
 *    寄出成功才開放刪除按鈕（後端也擋，沒寄不能刪）。
 * 4. 管理員按刪除並確認 → 刪帳號 → 寄刪除完成信（已刪除帳號名稱＋
 *    註冊連結）。不留 deletedAccounts 封鎖紀錄，同 Email 可重新註冊。
 * 5. 警告後使用者重新登入 → 案件自動取消、移出清單、通知管理員
 *    （站內通知＋清單保留「已回來登入」紀錄讓 Wei 看得到）。
 * 每一封信都經 sendAccountEmail，寫進寄送紀錄並標記手動。 */

export const DELETION_GRACE_DAYS = INACTIVE_REMINDER_GRACE_DAYS;
export const OPEN_DELETION_STATUSES = ["warning", "pre_delete_notice_sent"] as const;

export type DeletionPhase = "counting" | "ready" | "notice_sent" | "returned" | "cancelled" | "deleted";

export interface DeletionPhaseInput {
  status: string;
  deadlineAt: Date;
  warningSentAt: Date;
  lastLoginAt: Date | null;
}

/** 案件目前階段（純函數，測試鎖定）。登入時間晚於警告信＝已回來，
 *  即使登入 hook 還沒跑到，清單也先顯示「已回來」而不是可刪除。 */
export function deletionPhaseOf(input: DeletionPhaseInput, now = new Date()): DeletionPhase {
  if (input.status === "deleted") return "deleted";
  if (input.status === "cancelled_login") return "returned";
  if (input.status === "cancelled_admin") return "cancelled";
  if (input.lastLoginAt && input.lastLoginAt > input.warningSentAt) return "returned";
  if (input.status === "pre_delete_notice_sent") return "notice_sent";
  return now >= input.deadlineAt ? "ready" : "counting";
}

/** 倒數剩餘（毫秒，負數＝已到期多久）。 */
export function deletionCountdownMs(deadlineAt: Date, now = new Date()): number {
  return deadlineAt.getTime() - now.getTime();
}

type CaseRow = typeof accountDeletionCases.$inferSelect;

async function getCase(caseId: string): Promise<CaseRow> {
  const row = (await db.select().from(accountDeletionCases).where(eq(accountDeletionCases.id, caseId)).limit(1))[0];
  if (!row) throw notFound("找不到這筆待刪除案件");
  return row;
}

async function getCaseUser(row: CaseRow) {
  if (!row.userId) return null;
  return (await db.select().from(users).where(eq(users.userId, row.userId)).limit(1))[0] ?? null;
}

/** 警告後已登入 → 取消案件（登入 hook 與刪除前檢查共用）。回傳是否取消。 */
export async function cancelCaseIfReturned(row: CaseRow, loginAt: Date): Promise<boolean> {
  if (!OPEN_DELETION_STATUSES.includes(row.status as (typeof OPEN_DELETION_STATUSES)[number])) return false;
  if (loginAt <= row.warningSentAt) return false;
  await db
    .update(accountDeletionCases)
    .set({ status: "cancelled_login", loginAfterWarningAt: loginAt, cancelledAt: loginAt, updatedAt: new Date() })
    .where(eq(accountDeletionCases.id, row.id));
  return true;
}

/**
 * 登入成功時呼叫：若使用者在待刪除流程中，取消案件、移出清單，並通知
 * 管理員（站內通知）。失敗只記 log，不擋登入——清單的階段推導也會把
 * 「警告後有登入」顯示成已回來，不會誤刪。
 */
export async function handleLoginAfterDeletionWarning(user: { userId: string; displayName: string; email: string }): Promise<void> {
  try {
    const rows = await db
      .select()
      .from(accountDeletionCases)
      .where(and(eq(accountDeletionCases.userId, user.userId), inArray(accountDeletionCases.status, [...OPEN_DELETION_STATUSES])));
    for (const row of rows) {
      const cancelled = await cancelCaseIfReturned(row, new Date());
      if (!cancelled) continue;
      await notifyAdmins({
        kind: "deletion_case_returned",
        title: "待刪除使用者回來登入了",
        body: `${user.displayName}（${user.email}）在收到刪除警告信後重新登入，已自動移出待刪除清單，倒數取消，不會刪除。`,
        link: "/admin/mailing",
        dedupeKey: `deletion-returned:${row.id}`,
      });
    }
  } catch (error) {
    console.error("[deletion-flow] login hook failed", { userId: user.userId, error });
  }
}

export interface DeletionCaseListItem {
  id: string;
  userId: string | null;
  displayName: string;
  email: string;
  novaId: string;
  status: string;
  phase: DeletionPhase;
  reason: string;
  warningSentAt: string;
  deadlineAt: string;
  countdownMs: number;
  lastLoginAt: string | null;
  loginAfterWarningAt: string | null;
  preDeleteNoticeSentAt: string | null;
  deletedAt: string | null;
  createdAt: string;
}

/** 待刪除清單：進行中案件（倒數中／已到期／已寄刪除前通知）＋最近
 *  30 天內回來登入而取消的案件（讓 Wei 看到提示），已刪除的不列。 */
export async function listDeletionCases(now = new Date()): Promise<{ cases: DeletionCaseListItem[]; graceDays: number }> {
  const rows = await db
    .select({ item: accountDeletionCases, lastLoginAt: users.lastLoginAt })
    .from(accountDeletionCases)
    .leftJoin(users, eq(users.userId, accountDeletionCases.userId))
    .where(
      or(
        inArray(accountDeletionCases.status, [...OPEN_DELETION_STATUSES]),
        and(
          eq(accountDeletionCases.status, "cancelled_login"),
          sql`${accountDeletionCases.cancelledAt} >= ${new Date(now.getTime() - 30 * 86_400_000)}`,
        ),
      ),
    )
    .orderBy(desc(accountDeletionCases.warningSentAt))
    .limit(200);
  const cases = rows.map(({ item, lastLoginAt }) => ({
    id: item.id,
    userId: item.userId,
    displayName: item.displayName,
    email: item.email,
    novaId: item.novaId,
    status: item.status,
    phase: deletionPhaseOf({ status: item.status, deadlineAt: item.deadlineAt, warningSentAt: item.warningSentAt, lastLoginAt }, now),
    reason: item.reason,
    warningSentAt: item.warningSentAt.toISOString(),
    deadlineAt: item.deadlineAt.toISOString(),
    countdownMs: deletionCountdownMs(item.deadlineAt, now),
    lastLoginAt: lastLoginAt?.toISOString() ?? null,
    loginAfterWarningAt: item.loginAfterWarningAt?.toISOString() ?? null,
    preDeleteNoticeSentAt: item.preDeleteNoticeSentAt?.toISOString() ?? null,
    deletedAt: item.deletedAt?.toISOString() ?? null,
    createdAt: item.createdAt.toISOString(),
  }));
  const phaseOrder: Record<DeletionPhase, number> = { notice_sent: 0, ready: 1, counting: 2, returned: 3, cancelled: 4, deleted: 5 };
  cases.sort((a, b) => phaseOrder[a.phase] - phaseOrder[b.phase] || a.deadlineAt.localeCompare(b.deadlineAt));
  return { cases, graceDays: DELETION_GRACE_DAYS };
}

/** 從待刪除清單（再）寄警告信：用寄件專區的不活躍提醒範本（管理員改過
 *  的版本優先），寄出成功後倒數重設為新的 7 天。 */
export async function sendDeletionWarning(caseId: string, adminId: string) {
  const row = await getCase(caseId);
  const user = await getCaseUser(row);
  if (!user) throw badRequest("這個帳號已經不存在，無法寄警告信");
  if (user.role !== "student" || user.isSystem) throw badRequest("管理員／系統帳號不在刪除流程內");
  const templates = await listMailingTemplates();
  const template =
    templates.find((t) => t.scenario === "inactivity_warning") ??
    DEFAULT_TEMPLATES.find((t) => t.scenario === "inactivity_warning")!;
  const values = buildTemplateValues(user);
  const subject = renderTemplate(template.subject, values).rendered;
  const body = renderTemplate(template.body, values).rendered;
  const result = await sendAccountEmail(
    user.email,
    { subject, html: mailingHtmlShell({ bodyHtml: body }), text: htmlToText(body) },
    { actorId: adminId, kind: "inactivity_warning", origin: "manual", displayName: user.displayName, metadata: { source: "deletion_flow", deletionCaseId: row.id, userId: user.userId } },
  );
  if (!result.sent) return { sent: false, reason: result.reason ?? "警告信寄送失敗，倒數沒有重設" };
  await recordManualReminder(user.userId, new Date(), adminId);
  await adminLog({ actorId: adminId, action: "deletion_case.warning_sent", targetType: "user", targetId: user.userId, reason: row.reason });
  return { sent: true, deadlineAt: new Date(Date.now() + DELETION_GRACE_DAYS * 86_400_000).toISOString() };
}

/** 寄刪除前通知信（道歉＋原因＋30 分鐘內刪除）。倒數未到期、或使用者
 *  已回來登入時擋下；寄出成功才標記，之後才開放刪除。 */
export async function sendPreDeleteNotice(caseId: string, adminId: string, reason?: string) {
  const row = await getCase(caseId);
  const user = await getCaseUser(row);
  if (!user) throw badRequest("這個帳號已經不存在");
  const now = new Date();
  if (user.lastLoginAt && user.lastLoginAt > row.warningSentAt) {
    await cancelCaseIfReturned(row, user.lastLoginAt);
    throw badRequest("這位使用者在警告信之後已經重新登入，案件已取消並移出待刪除清單，不會刪除");
  }
  if (now < row.deadlineAt) {
    throw badRequest(`倒數還沒到期（截止 ${row.deadlineAt.toISOString()}），不能寄刪除前通知信`);
  }
  const finalReason = (reason?.trim() || row.reason).slice(0, 300);
  const result = await sendAccountEmail(user.email, preDeleteNoticeEmailTemplate({ displayName: user.displayName, reason: finalReason }), {
    actorId: adminId,
    kind: "deletion_pre_notice",
    origin: "manual",
    displayName: user.displayName,
    metadata: { source: "deletion_flow", deletionCaseId: row.id, userId: user.userId },
  });
  if (!result.sent) return { sent: false, reason: result.reason ?? "刪除前通知信寄送失敗，刪除按鈕維持鎖定" };
  await db
    .update(accountDeletionCases)
    .set({ status: "pre_delete_notice_sent", preDeleteNoticeSentAt: now, reason: finalReason, updatedAt: now })
    .where(eq(accountDeletionCases.id, row.id));
  await adminLog({ actorId: adminId, action: "deletion_case.pre_delete_notice_sent", targetType: "user", targetId: user.userId, reason: finalReason });
  return { sent: true, preDeleteNoticeSentAt: now.toISOString() };
}

/**
 * 管理員手動刪除（待刪除清單專用）。強制順序：刪除前通知信必須已寄出，
 * 使用者警告後登入過就取消並拒絕。刪除後寄完成信（已刪除帳號名稱＋
 * 註冊連結）；不寫 deletedAccounts 封鎖紀錄，同 Email 可重新註冊。
 */
export async function deleteDeletionCaseUser(caseId: string, admin: { userId: string; displayName: string }, reason?: string) {
  const row = await getCase(caseId);
  const user = await getCaseUser(row);
  if (!user) throw badRequest("這個帳號已經不存在");
  if (user.userId === admin.userId) throw badRequest("不能刪除目前登入中的管理員帳號");
  if (user.role === "owner" || user.role === "admin" || user.isSystem) throw badRequest("管理員／系統帳號不能從待刪除清單刪除");
  if (user.lastLoginAt && user.lastLoginAt > row.warningSentAt) {
    await cancelCaseIfReturned(row, user.lastLoginAt);
    throw badRequest("這位使用者在警告信之後已經重新登入，案件已取消並移出待刪除清單，不會刪除");
  }
  if (!row.preDeleteNoticeSentAt || row.status !== "pre_delete_notice_sent") {
    throw badRequest("還沒寄刪除前通知信（道歉＋30 分鐘內刪除說明），請先寄出再刪除");
  }
  const finalReason = (reason?.trim() || row.reason).slice(0, 300);
  const snapshot = { displayName: user.displayName, email: user.email, novaId: user.novaId };
  await notifyAdmins({
    kind: "security",
    title: "管理員刪除帳號通知",
    body: `管理員 ${admin.displayName} 已從待刪除清單刪除帳號 ${snapshot.displayName}（${snapshot.email}）。原因：${finalReason}`,
    link: "/admin/mailing",
    dedupeKey: `account-delete:${user.userId}:${Date.now()}`,
  });
  /* 先標記案件已刪除（user_id 會被 FK set null，快照欄位保留），再刪帳號。 */
  await db
    .update(accountDeletionCases)
    .set({ status: "deleted", deletedAt: new Date(), reason: finalReason, updatedAt: new Date() })
    .where(eq(accountDeletionCases.id, row.id));
  await db.delete(users).where(eq(users.userId, user.userId));
  /* 清掉可能殘留的封鎖紀錄，讓同一個 Email 之後可以重新註冊
     （完成信裡附了註冊連結，連結不能是死的）。 */
  await db
    .delete(deletedAccounts)
    .where(
      or(
        and(eq(deletedAccounts.identifierType, "email"), eq(deletedAccounts.identifier, snapshot.email.toLowerCase())),
        and(eq(deletedAccounts.identifierType, "nova_id"), eq(deletedAccounts.identifier, snapshot.novaId.toUpperCase())),
      ),
    );
  await adminLog({ actorId: admin.userId, action: "deletion_case.deleted", targetType: "user", targetId: user.userId, reason: finalReason, before: snapshot });
  const email = await sendAccountEmail(snapshot.email, accountDeletedEmailTemplate({ ...snapshot, reason: finalReason }), {
    actorId: admin.userId,
    kind: "account_deleted",
    origin: "manual",
    displayName: snapshot.displayName,
    metadata: { source: "deletion_flow", deletionCaseId: row.id, deletedNovaId: snapshot.novaId },
  });
  return { deleted: true, displayName: snapshot.displayName, emailSent: email.sent, emailReason: email.sent ? undefined : email.reason };
}

/** 管理員手動取消案件（移出待刪除清單，倒數作廢）。 */
export async function cancelDeletionCase(caseId: string, adminId: string) {
  const row = await getCase(caseId);
  if (!OPEN_DELETION_STATUSES.includes(row.status as (typeof OPEN_DELETION_STATUSES)[number])) {
    throw badRequest("這筆案件已經結束，不需要取消");
  }
  await db
    .update(accountDeletionCases)
    .set({ status: "cancelled_admin", cancelledAt: new Date(), updatedAt: new Date() })
    .where(eq(accountDeletionCases.id, row.id));
  if (row.userId) {
    await db
      .update(users)
      .set({ inactiveReminderCount: 0, inactiveFirstNotifiedAt: null, deletionScheduledAt: null, updatedAt: new Date() })
      .where(eq(users.userId, row.userId));
  }
  await adminLog({ actorId: adminId, action: "deletion_case.cancelled", targetType: "user", targetId: row.userId ?? "", reason: row.reason });
  return { cancelled: true };
}

/** 一般會員管理的批量刪除防呆：進行中案件的使用者只能從待刪除清單刪
 *  （確保 30 分鐘通知信與完成信不被跳過）。回傳擋下原因或 null。 */
export async function deletionCaseBlockReason(userId: string): Promise<string | null> {
  try {
    const row = (
      await db
        .select({ id: accountDeletionCases.id })
        .from(accountDeletionCases)
        .where(and(eq(accountDeletionCases.userId, userId), inArray(accountDeletionCases.status, [...OPEN_DELETION_STATUSES])))
        .limit(1)
    )[0];
    return row ? "這位使用者在待刪除清單流程中，請到寄件專區「待刪除清單」先寄刪除前通知信，再從那裡刪除" : null;
  } catch (error) {
    console.error("[deletion-flow] block check failed", { userId, error });
    return null;
  }
}
