import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import { readFileSync } from "node:fs";
import { sql } from "drizzle-orm";
import { assessEmailAddress } from "@/lib/email-address";
import { checkMailRoute, clearMailRouteCacheForTests, type DnsResolver } from "@/server/email-domain-deliverability";

const scratchUrl = process.env.EMAIL_VERIFICATION_SCRATCH_DATABASE_URL ?? "";
const describeScratch = scratchUrl ? describe : describe.skip;

const { pool, scratchDb } = vi.hoisted(() => {
  const { Pool } = require("pg") as typeof import("pg");
  const { drizzle } = require("drizzle-orm/node-postgres") as typeof import("drizzle-orm/node-postgres");
  const url = process.env.EMAIL_VERIFICATION_SCRATCH_DATABASE_URL ?? "postgresql://invalid:invalid@127.0.0.1:5432/invalid";
  const pool = new Pool({ connectionString: url });
  return { pool, scratchDb: drizzle(pool) };
});

vi.mock("@/db", () => ({ db: scratchDb, pool }));

import {
  createEmailCodeChallenge,
  deletePendingRegistration,
  listPendingRegistrationsForAdmin,
  pendingRegistrationStatus,
  resendPendingRegistration,
  sendPendingRegistrationReminders,
  startPendingRegistration,
  validateRegistrationEmail,
  verifyEmailCodeChallenge,
  verifyPendingRegistrationCode,
} from "@/server/email-verification";
import { emailVerificationTemplate, pendingRegistrationReminderTemplate, sendEmailVerificationEmail } from "@/server/email";
import { hashPassword } from "@/server/core";

const mxResolver: DnsResolver = {
  resolveMx: async () => [{ exchange: "mx.example.test", priority: 10 }],
  resolve4: async () => [],
  resolve6: async () => [],
};
const noRouteResolver: DnsResolver = {
  resolveMx: async () => { throw Object.assign(new Error("no mx"), { code: "ENODATA" }); },
  resolve4: async () => { throw Object.assign(new Error("no a"), { code: "ENODATA" }); },
  resolve6: async () => { throw Object.assign(new Error("no aaaa"), { code: "ENODATA" }); },
};
const temporaryDnsResolver: DnsResolver = {
  resolveMx: async () => { throw Object.assign(new Error("servfail"), { code: "ESERVFAIL" }); },
  resolve4: async () => [],
  resolve6: async () => [],
};

describe("smart email domain checks", () => {
  it("suggests corrections for common provider typos, including gmaip.com", () => {
    expect(assessEmailAddress("student@gmaip.com").suggestedEmail).toBe("student@gmail.com");
    expect(assessEmailAddress("student@gmial.com").suggestedEmail).toBe("student@gmail.com");
    expect(assessEmailAddress("student@gmail.con").suggestedEmail).toBe("student@gmail.com");
    expect(assessEmailAddress("student@hotmial.com").suggestedEmail).toBe("student@hotmail.com");
    expect(assessEmailAddress("student@outlok.com").suggestedEmail).toBe("student@outlook.com");
    expect(assessEmailAddress("student@yahho.com").suggestedEmail).toBe("student@yahoo.com");
    expect(assessEmailAddress("student@yahooo.com").suggestedEmail).toBe("student@yahoo.com");
    expect(assessEmailAddress("student@yaho.com").suggestedEmail).toBe("student@yahoo.com");
    expect(assessEmailAddress("student@icluod.com").suggestedEmail).toBe("student@icloud.com");
  });

  it("allows legitimate rarer Yahoo regional and legacy domains", () => {
    for (const domain of ["yahoo.com.tw", "yahoo.co.jp", "yahoo.co.uk", "yahoo.ca", "yahoo.com.au", "ymail.com", "rocketmail.com"]) {
      const result = assessEmailAddress(`student@${domain}`);
      expect(result.ok).toBe(true);
      expect(result.disposable).toBe(false);
      expect(result.suggestedEmail).toBeNull();
    }
  });

  it("blocks known disposable domains and subdomains", () => {
    expect(assessEmailAddress("student@mailinator.com").disposable).toBe(true);
    expect(assessEmailAddress("student@inbox.mailinator.com").disposable).toBe(true);
    expect(assessEmailAddress("student@temp-mail.org").disposable).toBe(true);
    expect(assessEmailAddress("student@10minutemail.com").disposable).toBe(true);
  });

  it("rejects syntax edge cases without blocking custom domains or plus addressing", () => {
    for (const email of ["student@@gmail.com", "student@gmail", ".student@gmail.com", "student.@gmail.com", "stu..dent@gmail.com", "student@-gmail.com", "student@gmail-.com", "student name@gmail.com"]) {
      expect(assessEmailAddress(email).ok).toBe(false);
    }
    expect(assessEmailAddress("student+class@school.edu.tw").ok).toBe(true);
    expect(assessEmailAddress("student@my-family-domain.example").suggestedEmail).toBeNull();
  });

  it("confirmed typo domain can proceed when mail route exists; code is the real gate", async () => {
    await expect(validateRegistrationEmail("student@gmaip.com", { dnsResolver: mxResolver })).rejects.toMatchObject({ code: "SN-AUTH-1020" });
    const confirmed = await validateRegistrationEmail("student@gmaip.com", { confirmTypoDomain: true, dnsResolver: mxResolver });
    expect(confirmed.normalizedEmail).toBe("student@gmaip.com");
    expect(confirmed.mailRoute.status).toBe("deliverable");
  });

  it("custom/school domain passes with MX, definitive no-route is rejected, temporary DNS failure proceeds as unknown", async () => {
    clearMailRouteCacheForTests();
    await expect(validateRegistrationEmail("student@school.edu.tw", { dnsResolver: mxResolver })).resolves.toMatchObject({ mailRoute: { status: "deliverable" } });
    clearMailRouteCacheForTests();
    await expect(validateRegistrationEmail("student@no-mail.example", { dnsResolver: noRouteResolver })).rejects.toMatchObject({ code: "SN-AUTH-1022" });
    clearMailRouteCacheForTests();
    await expect(checkMailRoute("school.edu.tw", temporaryDnsResolver)).resolves.toMatchObject({ status: "unknown" });
    clearMailRouteCacheForTests();
    await expect(validateRegistrationEmail("student@school.edu.tw", { dnsResolver: temporaryDnsResolver })).resolves.toMatchObject({ mailRoute: { status: "unknown" } });
  });
});

describe("verification code and email copy", () => {
  it("stores only a salted hash and verifies in constant-time helper", () => {
    const challenge = createEmailCodeChallenge("Student@Example.com", "123456", "test-salt");
    expect(challenge.codeHash).not.toContain("123456");
    expect(verifyEmailCodeChallenge("student@example.com", "123456", challenge.codeSalt, challenge.codeHash)).toBe(true);
    expect(verifyEmailCodeChallenge("student@example.com", "654321", challenge.codeSalt, challenge.codeHash)).toBe(false);
  });

  it("verification email contains code, expiry, spam reminder and branded sign-off", () => {
    const email = emailVerificationTemplate({ displayName: "小星", code: "123456", expiresMinutes: 10 });
    expect(email.subject).toContain("註冊驗證碼");
    expect(email.html).toContain("123456");
    expect(email.html).toContain("垃圾郵件");
    expect(email.html).toContain("促銷內容");
    expect(email.html).toContain("StudyNova 團隊 敬上");
    expect(email.text).toContain("10 分鐘內有效");
  });

  it("pending reminder has friendly copy, register/support links and no verification code", () => {
    const email = pendingRegistrationReminderTemplate({ displayName: "小星" });
    expect(email.text).toContain("註冊到一半");
    expect(email.text).toContain("是不是遇到什麼困難");
    expect(email.text).toContain("/register");
    expect(email.text).toContain("/support");
    expect(email.text).toContain("垃圾郵件");
    expect(email.text).not.toMatch(/驗證碼：\d{6}/);
  });

  it("pending status distinguishes waiting, expired and locked", () => {
    const now = new Date("2026-12-14T00:00:00Z");
    expect(pendingRegistrationStatus({ attempts: 0, codeExpiresAt: new Date(now.getTime() + 1000) }, now)).toBe("waiting");
    expect(pendingRegistrationStatus({ attempts: 0, codeExpiresAt: new Date(now.getTime() - 1000) }, now)).toBe("expired");
    expect(pendingRegistrationStatus({ attempts: 5, codeExpiresAt: new Date(now.getTime() + 1000) }, now)).toBe("locked");
  });
});

describe("registration/admin wiring", () => {
  const authRoutes = readFileSync("src/server/routes/auth-routes.ts", "utf8");
  const adminRoutes = readFileSync("src/server/routes/admin-routes.ts", "utf8");
  const registerClient = readFileSync("src/app/register/RegisterClient.tsx", "utf8");
  const panel = readFileSync("src/app/admin/mailing/PendingRegistrationsPanel.tsx", "utf8");

  it("register creates pending only; verify creates verified user/session/referral", () => {
    expect(authRoutes).toContain("startPendingRegistration");
    expect(authRoutes).toContain('path: "/auth/register/verify"');
    expect(authRoutes).toContain("emailVerifiedAt: now");
    expect(authRoutes).toContain("handleReferralRegistration");
    expect(registerClient).toContain("輸入 Email 驗證碼");
    expect(registerClient).toContain('autoComplete="one-time-code"');
    expect(registerClient).toContain("垃圾郵件");
    expect(registerClient).not.toContain("不需要 Email 驗證");
  });

  it("pending admin endpoints are admin-only and panel never asks for hashes/code", () => {
    expect(adminRoutes).toContain('path: "/admin/mailing/pending-registrations"');
    expect(adminRoutes).toContain('path: "/admin/mailing/pending-registrations/remind"');
    expect(adminRoutes).toContain('path: "/admin/mailing/pending-registrations/:id"');
    expect(panel).toContain("未完成註冊");
    expect(panel).toContain("後台不會顯示驗證碼");
    expect(panel).not.toContain("codeHash");
    expect(panel).not.toContain("passwordHash");
  });
});

describeScratch("email verification service (scratch Postgres)", () => {
  const suffix = `${Date.now()}-${Math.floor(Math.random() * 100000)}`;
  const emailFor = (name: string) => `${name}-${suffix}@school.example`;
  const password = "correct-password";
  const passwordHash = hashPassword(password);

  async function start(name: string, now: Date, sendCode: (input: { code: string }) => Promise<{ sent: boolean; configured: boolean; code?: string; reason?: string }>) {
    return startPendingRegistration(
      {
        email: emailFor(name),
        password,
        passwordHash,
        displayName: "測試學生",
        termsVersion: "test",
        testerSignup: false,
        referralCode: "REF123",
        ip: "127.0.0.1",
        userAgent: "vitest",
      },
      { now, dnsResolver: mxResolver, sendCode: async (input) => sendCode(input) },
    );
  }

  beforeAll(async () => {
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS users (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      nova_id text NOT NULL UNIQUE,
      email text NOT NULL UNIQUE,
      password_hash text NOT NULL,
      display_name text NOT NULL,
      role text NOT NULL DEFAULT 'student',
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    )`);
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS deleted_accounts (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      identifier_type text NOT NULL,
      identifier text NOT NULL,
      reason text NOT NULL,
      deleted_at timestamptz NOT NULL DEFAULT now(),
      UNIQUE(identifier_type, identifier)
    )`);
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS email_message_logs (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      actor_id uuid,
      recipient text NOT NULL,
      display_name text NOT NULL DEFAULT '',
      kind text NOT NULL DEFAULT 'system',
      subject text NOT NULL,
      text_body text NOT NULL DEFAULT '',
      html_body text NOT NULL DEFAULT '',
      status text NOT NULL DEFAULT 'pending',
      provider_message_id text NOT NULL DEFAULT '',
      error text NOT NULL DEFAULT '',
      metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
      created_at timestamptz NOT NULL DEFAULT now(),
      sent_at timestamptz
    )`);
    const migration = readFileSync("drizzle/0204_email_verification.sql", "utf8");
    await scratchDb.execute(sql.raw(migration));
    await scratchDb.execute(sql.raw(migration));
  });

  afterAll(async () => {
    await scratchDb.execute(sql`DELETE FROM pending_email_registrations WHERE email LIKE ${`%-${suffix}@school.example`}`);
    await scratchDb.execute(sql`DELETE FROM email_message_logs WHERE recipient LIKE ${`%-${suffix}@school.example`}`);
    await scratchDb.execute(sql`DELETE FROM users WHERE email LIKE ${`%-${suffix}@school.example`}`);
    await pool.end();
  });

  it("migration is re-run-safe and backfills existing users as verified", async () => {
    const email = emailFor("legacy");
    await scratchDb.execute(sql`INSERT INTO users (nova_id, email, password_hash, display_name, email_verified_at)
      VALUES (${`NV-LEGACY-${suffix}`}, ${email}, 'x', '舊會員', NULL)
      ON CONFLICT (email) DO UPDATE SET email_verified_at = NULL`);
    const migration = readFileSync("drizzle/0204_email_verification.sql", "utf8");
    await scratchDb.execute(sql.raw(migration));
    const rows = await scratchDb.execute(sql`SELECT email_verified_at FROM users WHERE email = ${email}`);
    expect((rows.rows[0] as { email_verified_at: unknown }).email_verified_at).toBeTruthy();
  });

  it("pending creation does not create a user and does not store plaintext code", async () => {
    let sentCode = "";
    const now = new Date();
    const result = await start("pending", now, async ({ code }) => { sentCode = code; return { sent: true, configured: true }; });
    expect(result.pendingVerification).toBe(true);
    const users = await scratchDb.execute(sql`SELECT id FROM users WHERE email = ${emailFor("pending")}`);
    expect(users.rows).toHaveLength(0);
    const pending = await scratchDb.execute(sql`SELECT code_hash, code_salt, reminder_count FROM pending_email_registrations WHERE email = ${emailFor("pending")}`);
    expect(pending.rows).toHaveLength(1);
    expect(JSON.stringify(pending.rows[0])).not.toContain(sentCode);
    await expect(verifyPendingRegistrationCode(emailFor("pending"), sentCode, { now })).resolves.toMatchObject({ email: emailFor("pending") });
  });

  it("wrong attempts lock after five and expired code is rejected", async () => {
    let sentCode = "";
    const now = new Date();
    await start("attempts", now, async ({ code }) => { sentCode = code; return { sent: true, configured: true }; });
    const wrong = sentCode === "000000" ? "111111" : "000000";
    for (let i = 0; i < 4; i += 1) {
      await expect(verifyPendingRegistrationCode(emailFor("attempts"), wrong, { now })).rejects.toMatchObject({ code: "SN-AUTH-1024" });
    }
    await expect(verifyPendingRegistrationCode(emailFor("attempts"), wrong, { now })).rejects.toMatchObject({ code: "SN-AUTH-1026" });
    await expect(verifyPendingRegistrationCode(emailFor("attempts"), sentCode, { now })).rejects.toMatchObject({ code: "SN-AUTH-1026" });

    let expiryCode = "";
    await start("expiry", now, async ({ code }) => { expiryCode = code; return { sent: true, configured: true }; });
    await expect(
      verifyPendingRegistrationCode(emailFor("expiry"), expiryCode, { now: new Date(now.getTime() + 11 * 60_000) }),
    ).rejects.toMatchObject({ code: "SN-AUTH-1025" });
  });

  it("resend cooldown applies and a new code invalidates the old code", async () => {
    const codes: string[] = [];
    const now = new Date();
    await start("resend", now, async ({ code }) => { codes.push(code); return { sent: true, configured: true }; });
    await expect(
      resendPendingRegistration(emailFor("resend"), { now: new Date(now.getTime() + 1000), dnsResolver: mxResolver, sendCode: async () => ({ sent: true, configured: true }) }),
    ).rejects.toMatchObject({ code: "SN-AUTH-1027" });
    await resendPendingRegistration(emailFor("resend"), {
      now: new Date(now.getTime() + 61_000),
      dnsResolver: mxResolver,
      sendCode: async ({ code }) => { codes.push(code); return { sent: true, configured: true }; },
    });
    expect(codes).toHaveLength(2);
    if (codes[0] !== codes[1]) {
      await expect(verifyPendingRegistrationCode(emailFor("resend"), codes[0], { now: new Date(now.getTime() + 62_000) })).rejects.toMatchObject({ code: "SN-AUTH-1024" });
    }
    await expect(verifyPendingRegistrationCode(emailFor("resend"), codes[1], { now: new Date(now.getTime() + 62_000) })).resolves.toBeTruthy();
  });

  it("SMTP failure is honest, creates no user, and allows immediate retry", async () => {
    const now = new Date();
    await expect(start("smtp", now, async () => ({ sent: false, configured: false, code: "SMTP_NOT_CONFIGURED", reason: "not configured" })))
      .rejects.toMatchObject({ code: "SN-AUTH-1028" });
    const users = await scratchDb.execute(sql`SELECT id FROM users WHERE email = ${emailFor("smtp")}`);
    expect(users.rows).toHaveLength(0);
    const pending = await scratchDb.execute(sql`SELECT last_send_status, last_sent_at FROM pending_email_registrations WHERE email = ${emailFor("smtp")}`);
    expect((pending.rows[0] as { last_send_status: string }).last_send_status).toBe("failed");
    expect((pending.rows[0] as { last_sent_at: unknown }).last_sent_at).toBeNull();
    await expect(start("smtp", new Date(now.getTime() + 1000), async () => ({ sent: true, configured: true }))).resolves.toMatchObject({ pendingVerification: true });
  });

  it("admin list hides hashes; manual reminder tracks success/cooldown/failure; delete works", async () => {
    const now = new Date();
    await start("admin", now, async () => ({ sent: true, configured: true }));
    const list = await listPendingRegistrationsForAdmin({ q: emailFor("admin"), now });
    expect(list.items).toHaveLength(1);
    expect(JSON.stringify(list.items[0])).not.toContain("codeHash");
    expect(JSON.stringify(list.items[0])).not.toContain("passwordHash");
    expect(JSON.stringify(list.items[0])).not.toContain("codeSalt");
    const id = list.items[0].id;

    const sentBodies: string[] = [];
    const first = await sendPendingRegistrationReminders({
      ids: [id],
      actorId: "00000000-0000-0000-0000-000000000001",
      now,
      sendReminder: async (input) => { sentBodies.push(input.body ?? ""); return { sent: true, configured: true }; },
    });
    expect(first.sent).toBe(1);
    const second = await sendPendingRegistrationReminders({
      ids: [id],
      actorId: "00000000-0000-0000-0000-000000000001",
      now: new Date(now.getTime() + 1000),
      sendReminder: async () => ({ sent: true, configured: true }),
    });
    expect(second.skipped).toBe(1);
    const failed = await sendPendingRegistrationReminders({
      ids: [id],
      actorId: "00000000-0000-0000-0000-000000000001",
      now: new Date(now.getTime() + 2000),
      overrideCooldown: true,
      sendReminder: async () => ({ sent: false, configured: false, code: "SMTP_NOT_CONFIGURED", reason: "not configured" }),
    });
    expect(failed.failed).toBe(1);
    const after = await listPendingRegistrationsForAdmin({ q: emailFor("admin"), now });
    expect(after.items[0].reminderCount).toBe(1);
    expect(after.items[0].lastRemindedAt).toBe(now.toISOString());
    await expect(deletePendingRegistration(id)).resolves.toMatchObject({ email: emailFor("admin") });
  });

  it("verification code is redacted from email logs", async () => {
    const previousUser = process.env.SMTP_USER;
    const previousPassword = process.env.SMTP_PASSWORD;
    delete process.env.SMTP_USER;
    delete process.env.SMTP_PASSWORD;
    try {
      const result = await sendEmailVerificationEmail({ to: emailFor("log"), displayName: "測試學生", code: "654321", expiresMinutes: 10 });
      expect(result.sent).toBe(false);
      const logs = await scratchDb.execute(sql`SELECT text_body, html_body, kind FROM email_message_logs WHERE recipient = ${emailFor("log")} ORDER BY created_at DESC LIMIT 1`);
      expect(logs.rows).toHaveLength(1);
      expect(JSON.stringify(logs.rows[0])).not.toContain("654321");
      expect((logs.rows[0] as { kind: string }).kind).toBe("email_verification");
    } finally {
      if (previousUser === undefined) delete process.env.SMTP_USER; else process.env.SMTP_USER = previousUser;
      if (previousPassword === undefined) delete process.env.SMTP_PASSWORD; else process.env.SMTP_PASSWORD = previousPassword;
    }
  });
});
