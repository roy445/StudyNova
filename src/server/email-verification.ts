import { createHmac, randomBytes, randomInt, timingSafeEqual } from "node:crypto";
import { and, desc, eq, ilike, lt, or, sql } from "drizzle-orm";
import { db } from "@/db";
import { deletedAccounts, pendingEmailRegistrations, users } from "@/db/schema";
import { assessEmailAddress } from "@/lib/email-address";
import { fail, verifyPassword } from "./core";
import { checkMailRoute, type DnsResolver } from "./email-domain-deliverability";
import { DEFAULT_PENDING_REGISTRATION_REMINDER_BODY, DEFAULT_PENDING_REGISTRATION_REMINDER_SUBJECT, sendEmailVerificationEmail, sendPendingRegistrationReminderEmail } from "./email";
import { isMissingRelationError } from "./db-diagnostics";

export const EMAIL_CODE_TTL_MS = 10 * 60_000;
export const EMAIL_CODE_MAX_ATTEMPTS = 5;
export const EMAIL_RESEND_COOLDOWN_MS = 60_000;
export const EMAIL_SEND_WINDOW_MS = 60 * 60_000;
export const EMAIL_SEND_MAX_PER_WINDOW = 5;
export const PENDING_REGISTRATION_RETENTION_MS = 30 * 24 * 60 * 60_000;
export const PENDING_REMINDER_COOLDOWN_MS = 24 * 60 * 60_000;

export type PendingRegistrationRow = typeof pendingEmailRegistrations.$inferSelect;

type SendCodeResult = { sent: boolean; configured: boolean; code?: string; reason?: string };
type SendCode = (input: { to: string; displayName: string; code: string; expiresMinutes: number }) => Promise<SendCodeResult>;

export type EmailVerificationDeps = {
  now?: Date;
  dnsResolver?: DnsResolver;
  sendCode?: SendCode;
};

export function generateEmailVerificationCode(): string {
  return String(randomInt(0, 1_000_000)).padStart(6, "0");
}

export function createEmailCodeChallenge(email: string, code: string, salt = randomBytes(16).toString("base64url")) {
  const codeHash = createHmac("sha256", salt)
    .update(`${email.trim().toLowerCase()}:${code}`)
    .digest("hex");
  return { codeSalt: salt, codeHash };
}

export function verifyEmailCodeChallenge(email: string, code: string, salt: string, expectedHash: string): boolean {
  const actual = Buffer.from(createEmailCodeChallenge(email, code, salt).codeHash, "hex");
  const expected = Buffer.from(expectedHash, "hex");
  return actual.length === expected.length && timingSafeEqual(actual, expected);
}

export async function validateRegistrationEmail(
  input: string,
  options: { confirmTypoDomain?: boolean; dnsResolver?: DnsResolver } = {},
) {
  const assessment = assessEmailAddress(input);
  if (assessment.reason === "invalid_syntax") {
    throw fail("AUTH_EMAIL_INVALID", { message: "Email 格式不正確，請確認後再試。" });
  }
  if (assessment.disposable) {
    throw fail("AUTH_EMAIL_DISPOSABLE", {
      message: "不接受一次性／臨時 Email，請改用你長期使用、能正常收信的 Email。",
      details: { domain: assessment.domain },
    });
  }
  if (assessment.suggestedEmail && !options.confirmTypoDomain) {
    throw fail("AUTH_EMAIL_DOMAIN_TYPO", {
      message: `Email 網域可能打錯了，你是不是想輸入 ${assessment.suggestedEmail}？`,
      details: {
        email: assessment.normalizedEmail,
        suggestedEmail: assessment.suggestedEmail,
        suggestedDomain: assessment.suggestionDomain,
      },
    });
  }

  const mailRoute = await checkMailRoute(assessment.domain, options.dnsResolver);
  if (mailRoute.status === "undeliverable") {
    throw fail("AUTH_EMAIL_UNDELIVERABLE", {
      message: assessment.suggestedEmail
        ? `這個 Email 網域看起來無法收信，你是不是想輸入 ${assessment.suggestedEmail}？`
        : "這個 Email 網域看起來無法收信，請確認拼字或改用其他 Email。",
      details: {
        domain: assessment.domain,
        suggestedEmail: assessment.suggestedEmail,
        mailRoute: mailRoute.method,
      },
    });
  }
  return { ...assessment, mailRoute };
}

function pendingResponse(row: PendingRegistrationRow, alreadySent = false) {
  return {
    pendingVerification: true as const,
    email: row.email,
    expiresAt: row.codeExpiresAt.toISOString(),
    resendAvailableAt: row.lastSentAt
      ? new Date(row.lastSentAt.getTime() + EMAIL_RESEND_COOLDOWN_MS).toISOString()
      : new Date().toISOString(),
    alreadySent,
    message: "驗證碼已寄出，請輸入信中的 6 位數驗證碼完成註冊。如果收件匣沒看到，請檢查垃圾郵件／促銷內容。",
  };
}

function sendWindowState(row: PendingRegistrationRow | null, now: Date) {
  if (!row?.sendWindowStartedAt || now.getTime() - row.sendWindowStartedAt.getTime() >= EMAIL_SEND_WINDOW_MS) {
    return { sendCount: 0, sendWindowStartedAt: now };
  }
  return { sendCount: row.sendCount, sendWindowStartedAt: row.sendWindowStartedAt };
}

async function cleanupExpiredPending(now: Date) {
  // Retention is deliberately long (30 days) so Wei can still see and
  // manually follow up half-finished registrations in the mailing centre.
  await db
    .delete(pendingEmailRegistrations)
    .where(lt(pendingEmailRegistrations.pendingExpiresAt, now));
}

async function assertEmailCanRegister(email: string) {
  const existing = await db.select({ id: users.userId }).from(users).where(eq(users.email, email)).limit(1);
  if (existing[0]) throw fail("AUTH_EMAIL_TAKEN");
  const deleted = await db
    .select({ id: deletedAccounts.id })
    .from(deletedAccounts)
    .where(eq(deletedAccounts.identifier, email))
    .limit(1);
  if (deleted[0]) {
    throw fail("AUTH_ACCOUNT_DELETED", { message: "此 Email 對應的帳號已遭到刪除，無法重新註冊。" });
  }
}

async function deliverClaimedCode(row: PendingRegistrationRow, code: string, sendCode: SendCode) {
  const result = await sendCode({
    to: row.email,
    displayName: row.displayName,
    code,
    expiresMinutes: EMAIL_CODE_TTL_MS / 60_000,
  }).catch((error) => ({
    sent: false,
    configured: true,
    code: "SMTP_SEND_FAILED",
    reason: error instanceof Error ? error.message : "寄信失敗",
  }));

  if (!result.sent) {
    await db
      .update(pendingEmailRegistrations)
      .set({
        lastSentAt: null,
        sendCount: sql`GREATEST(${pendingEmailRegistrations.sendCount} - 1, 0)`,
        lastSendStatus: "failed",
        lastSendErrorCode: result.code ?? "SMTP_SEND_FAILED",
        updatedAt: new Date(),
      })
      .where(eq(pendingEmailRegistrations.id, row.id));
    throw fail("AUTH_EMAIL_SEND_FAILED", {
      message: result.configured
        ? "驗證信寄送失敗，帳號尚未建立。請確認 Email 能正常收信，稍後再重新寄送。"
        : "系統尚未設定寄信服務，驗證信無法寄出，帳號尚未建立。請稍後再試。",
      details: { email: row.email, pendingVerification: true, sendFailed: true, smtpCode: result.code ?? null },
    });
  }

  const [updated] = await db
    .update(pendingEmailRegistrations)
    .set({ lastSendStatus: "sent", lastSendErrorCode: null, updatedAt: new Date() })
    .where(eq(pendingEmailRegistrations.id, row.id))
    .returning();
  return updated ?? row;
}

export async function startPendingRegistration(
  input: {
    email: string;
    password: string;
    passwordHash: string;
    displayName: string;
    termsVersion: string;
    testerSignup: boolean;
    referralCode?: string;
    confirmTypoDomain?: boolean;
    ip: string;
    userAgent: string;
  },
  deps: EmailVerificationDeps = {},
) {
  const now = deps.now ?? new Date();
  const assessment = await validateRegistrationEmail(input.email, {
    confirmTypoDomain: input.confirmTypoDomain,
    dnsResolver: deps.dnsResolver,
  });
  const email = assessment.normalizedEmail;
  await assertEmailCanRegister(email);
  await cleanupExpiredPending(now);

  const code = generateEmailVerificationCode();
  const challenge = createEmailCodeChallenge(email, code);
  const claimed = await db.transaction(async (tx) => {
    await tx.execute(sql`SELECT pg_advisory_xact_lock(hashtext(${`pending-registration:${email}`}))`);
    const existing = (
      await tx.select().from(pendingEmailRegistrations).where(eq(pendingEmailRegistrations.email, email)).limit(1)
    )[0] ?? null;

    if (existing?.lastSentAt && now.getTime() - existing.lastSentAt.getTime() < EMAIL_RESEND_COOLDOWN_MS) {
      // A quick resubmit resumes the same pending registration. Only update
      // the stored registration data when the same password is presented;
      // otherwise wait for a fresh code to be sent to the mailbox owner.
      if (verifyPassword(input.password, existing.passwordHash)) {
        const [updated] = await tx
          .update(pendingEmailRegistrations)
          .set({
            displayName: input.displayName,
            termsVersion: input.termsVersion,
            testerSignup: input.testerSignup,
            referralCode: input.referralCode ?? null,
            ip: input.ip,
            userAgent: input.userAgent,
            pendingExpiresAt: new Date(now.getTime() + PENDING_REGISTRATION_RETENTION_MS),
            updatedAt: now,
          })
          .where(eq(pendingEmailRegistrations.id, existing.id))
          .returning();
        return { row: updated ?? existing, code: null as string | null, alreadySent: true };
      }
      return { row: existing, code: null as string | null, alreadySent: true };
    }

    const window = sendWindowState(existing, now);
    if (window.sendCount >= EMAIL_SEND_MAX_PER_WINDOW) {
      throw fail("AUTH_EMAIL_RESEND_COOLDOWN", {
        message: "驗證信寄送次數已達上限，請稍後再試，也請先檢查垃圾郵件／促銷內容。",
        details: {
          email,
          retryAfterSeconds: Math.max(
            1,
            Math.ceil((window.sendWindowStartedAt.getTime() + EMAIL_SEND_WINDOW_MS - now.getTime()) / 1000),
          ),
        },
      });
    }

    const values = {
      email,
      canonicalEmail: assessment.canonicalEmail,
      passwordHash: input.passwordHash,
      displayName: input.displayName,
      termsVersion: input.termsVersion,
      testerSignup: input.testerSignup,
      referralCode: input.referralCode ?? null,
      codeSalt: challenge.codeSalt,
      codeHash: challenge.codeHash,
      codeExpiresAt: new Date(now.getTime() + EMAIL_CODE_TTL_MS),
      attempts: 0,
      sendCount: window.sendCount + 1,
      sendWindowStartedAt: window.sendWindowStartedAt,
      lastSentAt: now,
      lastSendStatus: "sending",
      lastSendErrorCode: null,
      ip: input.ip,
      userAgent: input.userAgent,
      pendingExpiresAt: new Date(now.getTime() + PENDING_REGISTRATION_RETENTION_MS),
      updatedAt: now,
    };
    const [row] = existing
      ? await tx
          .update(pendingEmailRegistrations)
          .set(values)
          .where(eq(pendingEmailRegistrations.id, existing.id))
          .returning()
      : await tx.insert(pendingEmailRegistrations).values(values).returning();
    return { row, code, alreadySent: false };
  });

  if (!claimed.code) return pendingResponse(claimed.row, true);
  const sentRow = await deliverClaimedCode(claimed.row, claimed.code, deps.sendCode ?? sendEmailVerificationEmail);
  return pendingResponse(sentRow, false);
}

export async function resendPendingRegistration(emailInput: string, deps: EmailVerificationDeps = {}) {
  const now = deps.now ?? new Date();
  const assessment = assessEmailAddress(emailInput);
  if (assessment.reason === "invalid_syntax") throw fail("AUTH_EMAIL_INVALID");
  if (assessment.disposable) throw fail("AUTH_EMAIL_DISPOSABLE", { message: "不接受一次性／臨時 Email，請改用你長期使用、能正常收信的 Email。" });
  const email = assessment.normalizedEmail;
  await assertEmailCanRegister(email);

  const mailRoute = await checkMailRoute(assessment.domain, deps.dnsResolver);
  if (mailRoute.status === "undeliverable") {
    throw fail("AUTH_EMAIL_UNDELIVERABLE", {
      message: "這個 Email 網域看起來無法收信，請確認拼字或改用其他 Email。",
      details: { domain: assessment.domain, suggestedEmail: assessment.suggestedEmail },
    });
  }

  const code = generateEmailVerificationCode();
  const challenge = createEmailCodeChallenge(email, code);
  const claimed = await db.transaction(async (tx) => {
    await tx.execute(sql`SELECT pg_advisory_xact_lock(hashtext(${`pending-registration:${email}`}))`);
    const existing = (
      await tx.select().from(pendingEmailRegistrations).where(eq(pendingEmailRegistrations.email, email)).limit(1)
    )[0];
    if (!existing || existing.pendingExpiresAt <= now) {
      throw fail("AUTH_EMAIL_PENDING_EXPIRED", {
        message: "找不到尚未完成的註冊，或註冊驗證已過期。請重新填寫註冊資料。",
        details: { email },
      });
    }
    if (existing.lastSentAt && now.getTime() - existing.lastSentAt.getTime() < EMAIL_RESEND_COOLDOWN_MS) {
      throw fail("AUTH_EMAIL_RESEND_COOLDOWN", {
        message: "驗證信剛寄出，請先檢查收件匣與垃圾郵件／促銷內容，稍等一下再重新寄送。",
        details: {
          email,
          retryAfterSeconds: Math.max(
            1,
            Math.ceil((existing.lastSentAt.getTime() + EMAIL_RESEND_COOLDOWN_MS - now.getTime()) / 1000),
          ),
        },
      });
    }
    const window = sendWindowState(existing, now);
    if (window.sendCount >= EMAIL_SEND_MAX_PER_WINDOW) {
      throw fail("AUTH_EMAIL_RESEND_COOLDOWN", {
        message: "驗證信寄送次數已達上限，請稍後再試，也請先檢查垃圾郵件／促銷內容。",
        details: {
          email,
          retryAfterSeconds: Math.max(
            1,
            Math.ceil((window.sendWindowStartedAt.getTime() + EMAIL_SEND_WINDOW_MS - now.getTime()) / 1000),
          ),
        },
      });
    }
    const [row] = await tx
      .update(pendingEmailRegistrations)
      .set({
        codeSalt: challenge.codeSalt,
        codeHash: challenge.codeHash,
        codeExpiresAt: new Date(now.getTime() + EMAIL_CODE_TTL_MS),
        attempts: 0,
        sendCount: window.sendCount + 1,
        sendWindowStartedAt: window.sendWindowStartedAt,
        lastSentAt: now,
        lastSendStatus: "sending",
        lastSendErrorCode: null,
        pendingExpiresAt: new Date(now.getTime() + PENDING_REGISTRATION_RETENTION_MS),
        updatedAt: now,
      })
      .where(eq(pendingEmailRegistrations.id, existing.id))
      .returning();
    return row;
  });

  const sentRow = await deliverClaimedCode(claimed, code, deps.sendCode ?? sendEmailVerificationEmail);
  return pendingResponse(sentRow, false);
}

export async function verifyPendingRegistrationCode(
  emailInput: string,
  codeInput: string,
  deps: Pick<EmailVerificationDeps, "now"> = {},
): Promise<PendingRegistrationRow> {
  const now = deps.now ?? new Date();
  const assessment = assessEmailAddress(emailInput);
  if (assessment.reason === "invalid_syntax") throw fail("AUTH_EMAIL_INVALID");
  const email = assessment.normalizedEmail;
  const code = codeInput.trim();
  const row = (
    await db.select().from(pendingEmailRegistrations).where(eq(pendingEmailRegistrations.email, email)).limit(1)
  )[0];
  if (!row || row.pendingExpiresAt <= now) {
    throw fail("AUTH_EMAIL_PENDING_EXPIRED", {
      message: "找不到尚未完成的註冊，或註冊驗證已過期。請重新填寫註冊資料。",
      details: { email },
    });
  }
  if (row.attempts >= EMAIL_CODE_MAX_ATTEMPTS) {
    throw fail("AUTH_EMAIL_CODE_ATTEMPTS", {
      message: "驗證碼錯誤次數太多，這組驗證碼已失效，請重新寄送一組新的。",
      details: { email, attemptsRemaining: 0 },
    });
  }
  if (row.codeExpiresAt <= now) {
    throw fail("AUTH_EMAIL_CODE_EXPIRED", {
      message: "驗證碼已過期，請重新寄送一組新的驗證碼。",
      details: { email, expiresAt: row.codeExpiresAt.toISOString() },
    });
  }
  if (!verifyEmailCodeChallenge(email, code, row.codeSalt, row.codeHash)) {
    const [updated] = await db
      .update(pendingEmailRegistrations)
      .set({
        attempts: sql`${pendingEmailRegistrations.attempts} + 1`,
        updatedAt: now,
      })
      .where(
        and(
          eq(pendingEmailRegistrations.id, row.id),
          eq(pendingEmailRegistrations.codeHash, row.codeHash),
        ),
      )
      .returning({ attempts: pendingEmailRegistrations.attempts });
    const attempts = updated?.attempts ?? row.attempts + 1;
    const attemptsRemaining = Math.max(0, EMAIL_CODE_MAX_ATTEMPTS - attempts);
    if (attemptsRemaining === 0) {
      throw fail("AUTH_EMAIL_CODE_ATTEMPTS", {
        message: "驗證碼錯誤次數太多，這組驗證碼已失效，請重新寄送一組新的。",
        details: { email, attemptsRemaining },
      });
    }
    throw fail("AUTH_EMAIL_CODE_INVALID", {
      message: `驗證碼不正確，還可以再試 ${attemptsRemaining} 次。請確認是最新一封驗證信裡的驗證碼。`,
      details: { email, attemptsRemaining },
    });
  }
  return row;
}

export type PendingRegistrationStatus = "waiting" | "expired" | "locked";

export function pendingRegistrationStatus(row: Pick<PendingRegistrationRow, "attempts" | "codeExpiresAt">, now = new Date()): PendingRegistrationStatus {
  if (row.attempts >= EMAIL_CODE_MAX_ATTEMPTS) return "locked";
  if (row.codeExpiresAt <= now) return "expired";
  return "waiting";
}

export async function listPendingRegistrationsForAdmin(input: {
  q?: string;
  status?: PendingRegistrationStatus | "all";
  limit?: number;
  now?: Date;
} = {}) {
  const now = input.now ?? new Date();
  try {
    await cleanupExpiredPending(now);
  } catch (error) {
    if (isMissingRelationError(error, ["pending_email_registrations"])) {
      return {
        items: [],
        counts: { total: 0, waiting: 0, expired: 0, locked: 0 },
        migrationRequired: true,
        defaultSubject: DEFAULT_PENDING_REGISTRATION_REMINDER_SUBJECT,
        defaultBody: DEFAULT_PENDING_REGISTRATION_REMINDER_BODY,
      };
    }
    throw error;
  }
  const q = input.q?.trim();
  const rows = await db
    .select({
      id: pendingEmailRegistrations.id,
      email: pendingEmailRegistrations.email,
      displayName: pendingEmailRegistrations.displayName,
      testerSignup: pendingEmailRegistrations.testerSignup,
      referralCode: pendingEmailRegistrations.referralCode,
      codeExpiresAt: pendingEmailRegistrations.codeExpiresAt,
      attempts: pendingEmailRegistrations.attempts,
      sendCount: pendingEmailRegistrations.sendCount,
      lastSentAt: pendingEmailRegistrations.lastSentAt,
      lastSendStatus: pendingEmailRegistrations.lastSendStatus,
      reminderCount: pendingEmailRegistrations.reminderCount,
      lastRemindedAt: pendingEmailRegistrations.lastRemindedAt,
      createdAt: pendingEmailRegistrations.createdAt,
      updatedAt: pendingEmailRegistrations.updatedAt,
      pendingExpiresAt: pendingEmailRegistrations.pendingExpiresAt,
    })
    .from(pendingEmailRegistrations)
    .where(
      q
        ? or(
            ilike(pendingEmailRegistrations.email, `%${q}%`),
            ilike(pendingEmailRegistrations.displayName, `%${q}%`),
          )
        : undefined,
    )
    .orderBy(desc(pendingEmailRegistrations.createdAt))
    .limit(Math.min(Math.max(input.limit ?? 100, 1), 200));

  const items = rows.map((row) => ({
    ...row,
    status: pendingRegistrationStatus(row, now),
    codeExpiresAt: row.codeExpiresAt.toISOString(),
    lastSentAt: row.lastSentAt?.toISOString() ?? null,
    lastRemindedAt: row.lastRemindedAt?.toISOString() ?? null,
    createdAt: row.createdAt.toISOString(),
    updatedAt: row.updatedAt.toISOString(),
    pendingExpiresAt: row.pendingExpiresAt.toISOString(),
  }));
  const filtered = input.status && input.status !== "all"
    ? items.filter((item) => item.status === input.status)
    : items;
  return {
    migrationRequired: false,
    defaultSubject: DEFAULT_PENDING_REGISTRATION_REMINDER_SUBJECT,
    defaultBody: DEFAULT_PENDING_REGISTRATION_REMINDER_BODY,
    items: filtered,
    counts: {
      total: items.length,
      waiting: items.filter((item) => item.status === "waiting").length,
      expired: items.filter((item) => item.status === "expired").length,
      locked: items.filter((item) => item.status === "locked").length,
    },
  };
}

export async function sendPendingRegistrationReminders(input: {
  ids: string[];
  subject?: string;
  body?: string;
  overrideCooldown?: boolean;
  actorId: string;
  now?: Date;
  sendReminder?: (input: {
    to: string;
    displayName: string;
    subject?: string;
    body?: string;
    actorId?: string | null;
    pendingRegistrationId: string;
  }) => Promise<SendCodeResult>;
}) {
  const now = input.now ?? new Date();
  const ids = Array.from(new Set(input.ids)).slice(0, 50);
  const results: Array<{
    id: string;
    email: string;
    sent: boolean;
    skipped?: "cooldown" | "not_found";
    reason?: string;
    reminderCount?: number;
    lastRemindedAt?: string;
  }> = [];

  for (const id of ids) {
    const row = (
      await db.select().from(pendingEmailRegistrations).where(eq(pendingEmailRegistrations.id, id)).limit(1)
    )[0];
    if (!row) {
      results.push({ id, email: "", sent: false, skipped: "not_found", reason: "找不到這筆未完成註冊" });
      continue;
    }
    if (
      !input.overrideCooldown &&
      row.lastRemindedAt &&
      now.getTime() - row.lastRemindedAt.getTime() < PENDING_REMINDER_COOLDOWN_MS
    ) {
      results.push({
        id,
        email: row.email,
        sent: false,
        skipped: "cooldown",
        reason: "24 小時內已寄過提醒信；如確定要再寄，請勾選強制寄送。",
        reminderCount: row.reminderCount,
        lastRemindedAt: row.lastRemindedAt.toISOString(),
      });
      continue;
    }

    const sendReminder = input.sendReminder ?? sendPendingRegistrationReminderEmail;
    const result = await sendReminder({
      to: row.email,
      displayName: row.displayName,
      subject: input.subject,
      body: input.body,
      actorId: input.actorId,
      pendingRegistrationId: row.id,
    }).catch((error) => ({
      sent: false,
      configured: true,
      code: "SMTP_SEND_FAILED",
      reason: error instanceof Error ? error.message : "寄信失敗",
    }));

    if (!result.sent) {
      results.push({
        id,
        email: row.email,
        sent: false,
        reason: result.reason ?? "提醒信寄送失敗",
        reminderCount: row.reminderCount,
        lastRemindedAt: row.lastRemindedAt?.toISOString(),
      });
      continue;
    }

    const [updated] = await db
      .update(pendingEmailRegistrations)
      .set({
        reminderCount: sql`${pendingEmailRegistrations.reminderCount} + 1`,
        lastRemindedAt: now,
        updatedAt: now,
      })
      .where(eq(pendingEmailRegistrations.id, row.id))
      .returning({
        reminderCount: pendingEmailRegistrations.reminderCount,
        lastRemindedAt: pendingEmailRegistrations.lastRemindedAt,
      });
    results.push({
      id,
      email: row.email,
      sent: true,
      reminderCount: updated?.reminderCount ?? row.reminderCount + 1,
      lastRemindedAt: updated?.lastRemindedAt?.toISOString() ?? now.toISOString(),
    });
  }

  return {
    results,
    sent: results.filter((result) => result.sent).length,
    failed: results.filter((result) => !result.sent && !result.skipped).length,
    skipped: results.filter((result) => result.skipped).length,
  };
}

export async function deletePendingRegistration(id: string) {
  const [deleted] = await db
    .delete(pendingEmailRegistrations)
    .where(eq(pendingEmailRegistrations.id, id))
    .returning({ id: pendingEmailRegistrations.id, email: pendingEmailRegistrations.email });
  return deleted ?? null;
}
