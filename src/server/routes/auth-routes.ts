import { cookies } from "next/headers";
import { z } from "zod";
import { and, eq, gt, isNull, lt, ne, sql } from "drizzle-orm";
import QRCode from "qrcode";
import { db } from "@/db";
import { users, deletedAccounts, userSettings, passwordResetTokens, pendingEmailRegistrations, sessions, memberships, novaAccounts, assistantProfiles, assistantInventory, assistantItems, accountAppeals, legalDocuments, legalConsents } from "@/db/schema";
import { route, type RouteDef } from "../router";
import {
  fail,
  badRequest,
  conflict,
  forbidden,
  generateNovaId,
  hashPassword,
  notFound,
  randomToken,
  sha256,
  unauthorized,
  verifyPassword,
} from "../core";
import { clearLoginFailures, createSession, destroySession, getAccountLockout, getSession, isAdminRole, recordLoginFailure, SESSION_COOKIE } from "../auth";
import { ensureDailyTasks, ensureUserEconomy, allFeatureStates, novaBalance, reserveAvatarChange } from "../economy";
import { fetchAvatarDisplay } from "../avatar-display";
import { syncOnboardingMemory } from "../novi-memory";
import { notify, resolveAudience } from "../notify";
import { appBaseUrl, sendPasswordResetEmail } from "../email";
import { handleLoginAfterDeletionWarning } from "../deletion-flow";
import { invalidatePasswordResetCodes, issuePasswordResetCode, resetPasswordWithCode } from "../password-reset-code";
import { checkDisplayName } from "../name-moderation";
import { getRegistrationControl } from "../registration";
import { handleReferralRegistration, maybeQualifyReferral } from "../referrals";
import { recordCampaignLogin } from "../mailing-campaign";
import { resendPendingRegistration, startPendingRegistration, verifyPendingRegistrationCode } from "../email-verification";
import { deleteObject, objectOwner, putObject, readObject } from "@/server/storage";

const emailSchema = z.string().email("Email 格式不正確").max(180);
const passwordSchema = z.string().min(8, "密碼至少 8 個字元").max(128);

function uploadedAvatarObjectId(seed: string): string | null {
  return /^upload:([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(seed)?.[1] ?? null;
}

function avatarImageSignatureMatches(data: Buffer, mimeType: string): boolean {
  if (mimeType === "image/jpeg") return data.length >= 3 && data[0] === 0xff && data[1] === 0xd8 && data[2] === 0xff;
  if (mimeType === "image/png") return data.length >= 8 && data.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
  if (mimeType === "image/webp") return data.length >= 12 && data.toString("ascii", 0, 4) === "RIFF" && data.toString("ascii", 8, 12) === "WEBP";
  return false;
}

async function createUniqueNovaId(): Promise<string> {
  for (let i = 0; i < 12; i += 1) {
    const candidate = generateNovaId();
    const exists = await db.select({ id: users.userId }).from(users).where(eq(users.novaId, candidate)).limit(1);
    if (!exists[0]) return candidate;
  }
  throw fail("AUTH_NOVAID_GENERATE_FAILED");
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/auth/registration-status",
    auth: "none",
    // Public on/off flag only; short CDN cache absorbs register-page bursts.
    cacheControl: "public, max-age=30, s-maxage=60, stale-while-revalidate=300",
    handler: async () => ({ registration: await getRegistrationControl() }),
  }),

  route({
    method: "POST",
    path: "/auth/register",
    auth: "none",
    rate: { limit: 10, windowSec: 600, key: "register" },
    handler: async (ctx) => {
      const body = await ctx.json(
        z.object({
          email: emailSchema,
          password: passwordSchema,
          displayName: z.string().min(1, "請輸入顯示名稱").max(40),
          termsVersion: z.string().min(1).max(40),
          termsReadComplete: z.literal(true),
          termsAccepted: z.literal(true),
          testerSignup: z.boolean().default(false),
          referralCode: z.string().trim().max(32).optional(),
          confirmTypoDomain: z.boolean().default(false),
        }),
      );
      const registration = await getRegistrationControl();
      if (!registration.enabled) {
        throw fail("AUTH_REGISTRATION_CLOSED", {
          message: registration.reason || undefined,
          details: { reopeningAt: registration.reopeningAt, notice: registration.notice },
        });
      }
      const terms = (await db.select({ version: legalDocuments.version }).from(legalDocuments).where(eq(legalDocuments.slug, "registration_terms")).limit(1))[0];
      if (!terms || terms.version !== body.termsVersion) throw fail("AUTH_TERMS_UPDATE_REQUIRED", { message: "註冊條款已更新，請重新閱讀最新版本。" });
      const registrationName = checkDisplayName(body.displayName);
      if (!registrationName.ok) throw badRequest("這個名稱不符合 StudyNova 名稱規範，請改用不含髒話、不雅文字或聯絡方式的名稱。", { reason: registrationName.reason });
      return startPendingRegistration({
        email: body.email,
        password: body.password,
        passwordHash: hashPassword(body.password),
        displayName: body.displayName.trim(),
        termsVersion: terms.version,
        testerSignup: body.testerSignup,
        referralCode: body.referralCode,
        confirmTypoDomain: body.confirmTypoDomain,
        ip: ctx.ip,
        userAgent: ctx.req.headers.get("user-agent") ?? "",
      });
    },
  }),

  route({
    method: "POST",
    path: "/auth/register/verify",
    auth: "none",
    rate: { limit: 20, windowSec: 600, key: "register-verify" },
    handler: async (ctx) => {
      const body = await ctx.json(
        z.object({
          email: emailSchema,
          code: z.string().trim().regex(/^\d{6}$/, "請輸入 6 位數驗證碼"),
        }),
      );
      const pending = await verifyPendingRegistrationCode(body.email, body.code);
      const terms = (await db.select({ version: legalDocuments.version }).from(legalDocuments).where(eq(legalDocuments.slug, "registration_terms")).limit(1))[0];
      if (!terms || terms.version !== pending.termsVersion) {
        throw fail("AUTH_TERMS_UPDATE_REQUIRED", { message: "註冊條款已更新，請重新閱讀最新版本後再註冊。" });
      }
      const registrationName = checkDisplayName(pending.displayName);
      if (!registrationName.ok) throw badRequest("這個名稱不符合 StudyNova 名稱規範，請重新註冊並改用其他名稱。", { reason: registrationName.reason });

      const novaId = await createUniqueNovaId();
      const now = new Date();
      const user = await db.transaction(async (tx) => {
        const [claimed] = await tx
          .delete(pendingEmailRegistrations)
          .where(
            and(
              eq(pendingEmailRegistrations.id, pending.id),
              eq(pendingEmailRegistrations.codeHash, pending.codeHash),
              lt(pendingEmailRegistrations.attempts, 5),
              gt(pendingEmailRegistrations.codeExpiresAt, now),
            ),
          )
          .returning();
        if (!claimed) {
          throw fail("AUTH_EMAIL_PENDING_EXPIRED", { message: "這組驗證碼已失效或註冊已完成，請重新登入或重新註冊。" });
        }
        const [created] = await tx
          .insert(users)
          .values({
            novaId,
            email: claimed.email,
            emailVerifiedAt: now,
            passwordHash: claimed.passwordHash,
            displayName: claimed.displayName,
            role: claimed.testerSignup ? "tester" : "student",
          })
          .returning({ userId: users.userId, novaId: users.novaId, displayName: users.displayName, role: users.role });
        if (!created) throw fail("SYS_INTERNAL");
        await tx.insert(legalConsents).values({
          userId: created.userId,
          documentSlug: "registration_terms",
          documentVersion: claimed.termsVersion,
          consentType: "registration",
          ip: claimed.ip || ctx.ip,
          userAgent: claimed.userAgent || (ctx.req.headers.get("user-agent") ?? ""),
        });
        await tx.insert(userSettings).values({ userId: created.userId }).onConflictDoNothing();
        return { ...created, tester: claimed.testerSignup, referralCode: claimed.referralCode };
      });

      await ensureUserEconomy(user.userId);
      await ensureDailyTasks(user.userId);
      await notify({
        userId: user.userId,
        kind: "system",
        title: "🎉 歡迎加入 StudyNova！",
        body: `你的 NOVA ID 是 ${user.novaId}，把它分享給同學就能加好友。`,
        link: "/onboarding",
        dedupeKey: `welcome:${user.userId}`,
      });
      const adminIds = await resolveAudience("admin", []);
      const adminNotifications = await Promise.allSettled(adminIds.map((adminId) => notify({
        userId: adminId,
        kind: "account",
        title: "👤 新會員註冊",
        body: `${user.displayName}（${user.novaId}）剛完成 Email 驗證並註冊，請查看會員資料。`,
        link: `/admin/users/${user.userId}`,
        dedupeKey: `admin-new-user:${user.userId}:${adminId}`,
      })));
      const failedAdminNotifications = adminNotifications.filter((result) => result.status === "rejected");
      if (failedAdminNotifications.length) console.error("[registration] admin notification failed", { userId: user.userId, failed: failedAdminNotifications.length });
      await createSession(user.userId, { ip: ctx.ip, userAgent: ctx.req.headers.get("user-agent") ?? "" });
      if (user.referralCode) {
        await handleReferralRegistration({ inviteeId: user.userId, inviteeDisplayName: user.displayName, code: user.referralCode }).catch((err) =>
          console.error("[registration] referral failed", { userId: user.userId, err }),
        );
      }
      return {
        userId: user.userId,
        novaId: user.novaId,
        displayName: user.displayName,
        role: user.role,
        tester: user.tester,
        onboarded: false,
        emailVerified: true,
      };
    },
  }),

  route({
    method: "POST",
    path: "/auth/register/resend",
    auth: "none",
    rate: { limit: 10, windowSec: 600, key: "register-resend" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({ email: emailSchema }));
      return resendPendingRegistration(body.email);
    },
  }),

  route({
    method: "POST",
    path: "/auth/login",
    auth: "none",
    rate: { limit: 15, windowSec: 300, key: "login" },
    handler: async (ctx) => {
      const body = await ctx.json(
        z.object({ identifier: z.string().min(3, "請輸入 NOVA ID 或 Email").max(180), password: z.string().min(1).max(128) }),
      );
      const identifier = body.identifier.trim();
      const isEmail = identifier.includes("@");
      // 帳號級鎖定：同一帳號 15 分鐘內連續失敗 5 次就暫時鎖定（不論攻擊來自多少 IP）。
      const lockout = await getAccountLockout(identifier);
      if (lockout) {
        throw fail("AUTH_LOGIN_LOCKED", {
          message: `登入失敗次數過多，帳號已暫時鎖定，請於 ${Math.max(1, Math.ceil(lockout.remainingMs / 60000))} 分鐘後再試`,
          details: { lockedUntil: lockout.lockedUntil.toISOString() },
        });
      }
      const rows = await db
        .select()
        .from(users)
        .where(isEmail ? eq(users.email, identifier.toLowerCase()) : eq(users.novaId, identifier.toUpperCase()))
        .limit(1);
      const user = rows[0];
      const deleted = await db.select().from(deletedAccounts).where(eq(deletedAccounts.identifier, isEmail ? identifier.toLowerCase() : identifier.toUpperCase())).limit(1);
      if (deleted[0]) throw fail("AUTH_ACCOUNT_DELETED", { message: `此帳號已遭到刪除，原因：${deleted[0].reason}`, details: { reason: deleted[0].reason, deletedAt: deleted[0].deletedAt.toISOString() } });
      // Generic error – never disclose whether the account exists.
      const generic = fail("AUTH_INVALID_CREDENTIALS");
      if (!user) {
        if (isEmail) {
          const pending = (await db.select().from(pendingEmailRegistrations).where(eq(pendingEmailRegistrations.email, identifier.toLowerCase())).limit(1))[0];
          if (pending && pending.pendingExpiresAt > new Date() && verifyPassword(body.password, pending.passwordHash)) {
            throw fail("AUTH_EMAIL_VERIFICATION_REQUIRED", {
              message: "你的註冊還差 Email 驗證，帳號尚未正式建立。請回到註冊頁輸入 6 位數驗證碼；沒看到信也請檢查垃圾郵件／促銷內容。",
              details: { email: pending.email },
            });
          }
        }
        hashPassword("timing-equalizer");
        throw generic;
      }
      if (!verifyPassword(body.password, user.passwordHash)) {
        await recordLoginFailure(identifier);
        throw generic;
      }
      const loginNameCheck = checkDisplayName(user.displayName);
      if (!loginNameCheck.ok) {
        await db.update(users).set({ status: "blocked", blockedReason: `名稱審查違規：${loginNameCheck.reason}`, blockedAt: new Date(), blockedUntil: null, nameModerationStatus: "blocked", nameModerationReason: loginNameCheck.reason, nameLastCheckedAt: new Date(), updatedAt: new Date() }).where(eq(users.userId, user.userId));
        throw fail("AUTH_ACCOUNT_BLOCKED", { message: "此帳號因名稱違反社群規範，已被永久封鎖", details: { userId: user.userId, novaId: user.novaId, reason: loginNameCheck.reason } });
      }
      if (user.status === "blocked" && user.blockedUntil && new Date(user.blockedUntil) <= new Date()) {
        await db.update(users).set({ status: "active", blockedReason: "", blockedAt: null, blockedUntil: null, updatedAt: new Date() }).where(eq(users.userId, user.userId));
        user.status = "active";
      }
      if (user.status === "blocked") {
        throw fail("AUTH_ACCOUNT_BLOCKED", {
          message: "很抱歉，此帳號已被封鎖",
          details: { userId: user.userId, novaId: user.novaId, email: user.email, reason: user.blockedReason || "未提供具體原因", blockedAt: user.blockedAt?.toISOString?.() ?? null },
        });
      }

      await ensureUserEconomy(user.userId);
      const firstLogin = !user.lastLoginAt;
      /* 待刪除流程中回來登入 → 取消案件、移出清單、通知管理員（不擋登入）。 */
      await handleLoginAfterDeletionWarning(user);
      await db.update(users).set({ lastLoginAt: new Date(), inactiveReminderCount: 0, inactiveFirstNotifiedAt: null, inactiveSecondNotifiedAt: null, deletionScheduledAt: null, updatedAt: new Date() }).where(eq(users.userId, user.userId));
      await clearLoginFailures(identifier);
      await createSession(user.userId, { ip: ctx.ip, userAgent: ctx.req.headers.get("user-agent") ?? "" });
      // Referral qualification (anti-abuse): if this user registered via an
      // invite and has now used the product at least once, grant the
      // inviter reward. Fire-and-forget — a failure here must never delay
      // or fail the login; it retries on the next login.
      void maybeQualifyReferral(user.userId).catch(() => undefined);
      // 大改版活動成效：寄信後追蹤期內的登入（fire-and-forget，失敗不影響登入）。
      void recordCampaignLogin(user.userId).catch(() => undefined);
      return { userId: user.userId, novaId: user.novaId, displayName: user.displayName, role: user.role, onboarded: user.onboarded, firstLogin };
    },
  }),

  route({
    method: "POST",
    path: "/auth/logout",
    auth: "optional",
    handler: async () => {
      await destroySession();
      return { loggedOut: true };
    },
  }),

  route({
    method: "POST",
    path: "/auth/admin-login",
    auth: "none",
    rate: { limit: 10, windowSec: 300, key: "admin-login" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({ identifier: z.string().min(3).max(180), password: z.string().min(1).max(128) }));
      const identifier = body.identifier.trim();
      const isEmail = identifier.includes("@");
      const lockout = await getAccountLockout(identifier);
      if (lockout) {
        throw fail("AUTH_LOGIN_LOCKED", {
          message: `登入失敗次數過多，帳號已暫時鎖定，請於 ${Math.max(1, Math.ceil(lockout.remainingMs / 60000))} 分鐘後再試`,
          details: { lockedUntil: lockout.lockedUntil.toISOString() },
        });
      }
      const user = (await db.select().from(users).where(isEmail ? eq(users.email, identifier.toLowerCase()) : eq(users.novaId, identifier.toUpperCase())).limit(1))[0];
      const generic = fail("AUTH_INVALID_CREDENTIALS");
      if (!user) throw generic;
      if (!verifyPassword(body.password, user.passwordHash)) {
        await recordLoginFailure(identifier);
        throw generic;
      }
      if (!isAdminRole(user.role)) throw forbidden("此入口只允許管理員使用");
      if (user.status !== "active") throw fail("AUTH_ACCOUNT_BLOCKED", { message: "此管理員帳號目前無法登入。" });
      /* 待刪除流程中回來登入 → 取消案件、移出清單、通知管理員（不擋登入）。 */
      await handleLoginAfterDeletionWarning(user);
      await db.update(users).set({ lastLoginAt: new Date(), inactiveReminderCount: 0, inactiveFirstNotifiedAt: null, inactiveSecondNotifiedAt: null, deletionScheduledAt: null, updatedAt: new Date() }).where(eq(users.userId, user.userId));
      await clearLoginFailures(identifier);
      await createSession(user.userId, { ip: ctx.ip, userAgent: ctx.req.headers.get("user-agent") ?? "" });
      return { displayName: user.displayName, role: user.role, redirectTo: "/admin" };
    },
  }),

  route({
    method: "GET",
    path: "/auth/usage-rules",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const document = (await db.select().from(legalDocuments).where(eq(legalDocuments.slug, "usage_rules")).limit(1))[0];
      if (!document) return { required: false, consented: true, document: null };
      const consentRows = await db.select({ id: legalConsents.id, agreedAt: legalConsents.agreedAt }).from(legalConsents).where(and(eq(legalConsents.userId, user.userId), eq(legalConsents.documentSlug, "usage_rules"), eq(legalConsents.documentVersion, document.version))).limit(1);
      const consent = consentRows[0];
      return { required: !consent, consented: Boolean(consent), document };
    },
  }),

  route({
    method: "POST",
    path: "/auth/usage-rules/consent",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ version: z.string().min(1).max(40), readComplete: z.literal(true), accepted: z.literal(true) }));
      const document = (await db.select({ version: legalDocuments.version }).from(legalDocuments).where(eq(legalDocuments.slug, "usage_rules")).limit(1))[0];
      if (!document || document.version !== body.version) throw fail("AUTH_TERMS_UPDATE_REQUIRED", { message: "使用規章已更新，請重新閱讀最新版本。" });
      await db.insert(legalConsents).values({ userId: user.userId, documentSlug: "usage_rules", documentVersion: body.version, consentType: "usage", ip: ctx.ip, userAgent: ctx.req.headers.get("user-agent") ?? "" });
      return { consented: true, version: body.version };
    },
  }),

  route({
    method: "GET",
    path: "/auth/me",
    auth: "optional",
    handler: async () => {
      const session = await getSession();
      if (!session) return { user: null };
      const u = session.user;
      await ensureUserEconomy(u.userId);
      const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, u.userId)).limit(1))[0] ?? null;
      const profile = (await db.select().from(assistantProfiles).where(eq(assistantProfiles.userId, u.userId)).limit(1))[0] ?? null;
      const balance = await novaBalance(u.userId);
      // 頭像顯示（上傳圖／預設機器人 + 裝備框／稱號／名稱樣式）：導覽列、個人頁、PK 都靠這裡顯示。
      const avatar = await fetchAvatarDisplay(u.userId);
      return {
        user: { ...u, proExpiresAt: u.proExpiresAt, avatarChoice: avatar.avatarChoice, equippedFrameCode: avatar.equippedFrameCode, equippedTitleCode: avatar.equippedTitleCode, equippedNameStyleCode: avatar.equippedNameStyleCode },
        settings,
        novi: profile,
        nova: balance,
      };
    },
  }),

  route({
    method: "GET",
    path: "/auth/sessions",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db
        .select({ id: sessions.id, ip: sessions.ip, userAgent: sessions.userAgent, createdAt: sessions.createdAt, expiresAt: sessions.expiresAt })
        .from(sessions)
        .where(eq(sessions.userId, user.userId));
      return { sessions: rows };
    },
  }),

  route({
    method: "DELETE",
    path: "/auth/sessions/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await db.delete(sessions).where(and(eq(sessions.id, ctx.params.id), eq(sessions.userId, user.userId)));
      return { revoked: true };
    },
  }),

  route({
    method: "POST",
    path: "/auth/password/forgot",
    auth: "none",
    rate: { limit: 5, windowSec: 900, key: "forgot" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({ email: emailSchema }));
      const rows = await db.select().from(users).where(eq(users.email, body.email.toLowerCase().trim())).limit(1);
      const generic = { sent: true, message: "如果這個 Email 已註冊，我們已寄出重設郵件，裡面有連結與 6 位數驗證碼。" } as Record<string, unknown>;
      if (!rows[0]) return generic;
      const token = randomToken(32);
      await db.insert(passwordResetTokens).values({
        userId: rows[0].userId,
        tokenHash: sha256(token),
        expiresAt: new Date(Date.now() + 30 * 60_000),
      });
      const link = `/reset-password?token=${token}`;
      await notify({
        userId: rows[0].userId,
        kind: "security",
        title: "🔐 密碼重設連結",
        body: "30 分鐘內有效，僅能使用一次。",
        link,
        dedupeKey: `reset:${token.slice(0, 12)}`,
      });
      // Email links always use the production app origin (in manifest scope)
      // so Android/desktop link capturing can open the installed PWA.
      // The 6-digit code is the cross-platform path: finish inside the
      // installed app without a browser hop (iOS links open Safari only).
      const resetCode = await issuePasswordResetCode(rows[0].userId, rows[0].email);
      const emailResult = await sendPasswordResetEmail({
        to: rows[0].email,
        displayName: rows[0].displayName,
        link: `${appBaseUrl()}${link}`,
        expiresText: "30 分鐘",
        resetCode: resetCode ?? undefined,
        resetCodeExpiresText: "10 分鐘",
      });
      if (emailResult.sent) return generic;
      // 不可把 token 放進未驗證請求的 response；寄信失敗只記錄安全診斷，維持 generic response。
      console.error("[auth] password reset delivery failed");
      return generic;
    },
  }),

  route({
    method: "POST",
    path: "/auth/password/reset",
    auth: "none",
    rate: { limit: 10, windowSec: 900, key: "reset" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({ token: z.string().min(10).max(200), password: passwordSchema }));
      const tokenHash = sha256(body.token);
      const rows = await db
        .select()
        .from(passwordResetTokens)
        .where(and(eq(passwordResetTokens.tokenHash, tokenHash), isNull(passwordResetTokens.usedAt), gt(passwordResetTokens.expiresAt, new Date())))
        .limit(1);
      const record = rows[0];
      if (!record) throw fail("AUTH_RESET_TOKEN_INVALID");
      const used = await db
        .update(passwordResetTokens)
        .set({ usedAt: new Date() })
        .where(and(eq(passwordResetTokens.id, record.id), isNull(passwordResetTokens.usedAt)))
        .returning({ id: passwordResetTokens.id });
      if (!used[0]) throw fail("AUTH_RESET_TOKEN_USED");
      await db.update(users).set({ passwordHash: hashPassword(body.password), updatedAt: new Date() }).where(eq(users.userId, record.userId));
      await db.delete(sessions).where(eq(sessions.userId, record.userId));
      await invalidatePasswordResetCodes(record.userId);
      return { reset: true };
    },
  }),

  route({
    method: "POST",
    path: "/auth/password/reset-code",
    auth: "none",
    rate: { limit: 10, windowSec: 900, key: "reset-code" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({
        email: emailSchema,
        code: z.string().trim().regex(/^\d{6}$/, "請輸入 6 位數驗證碼"),
        password: passwordSchema,
      }));
      return resetPasswordWithCode(body);
    },
  }),

  route({
    method: "POST",
    path: "/auth/password/change",
    auth: "user",
    rate: { limit: 10, windowSec: 900 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ current: z.string().min(1).max(128), next: passwordSchema }));
      const rows = await db.select().from(users).where(eq(users.userId, user.userId)).limit(1);
      if (!rows[0] || !verifyPassword(body.current, rows[0].passwordHash)) throw fail("AUTH_PASSWORD_WRONG");
      const token = (await cookies()).get(SESSION_COOKIE)?.value;
      const currentTokenHash = token ? sha256(token) : null;
      await db.transaction(async (tx) => {
        await tx.update(users).set({ passwordHash: hashPassword(body.next), updatedAt: new Date() }).where(eq(users.userId, user.userId));
        await tx.delete(sessions).where(currentTokenHash ? and(eq(sessions.userId, user.userId), ne(sessions.tokenHash, currentTokenHash)) : eq(sessions.userId, user.userId));
      });
      return { changed: true, otherSessionsRevoked: true };
    },
  }),

  route({
    method: "GET",
    path: "/account/nova-id-qr",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const origin = new URL(ctx.req.url).origin;
      const link = `${origin}/add-friend?novaId=${user.novaId}`;
      const svg = await QRCode.toString(link, { type: "svg", margin: 1, color: { dark: "#0b1120", light: "#ffffff" } });
      return { novaId: user.novaId, link, svg };
    },
  }),

  route({
    method: "GET",
    path: "/account/settings",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await db.insert(userSettings).values({ userId: user.userId }).onConflictDoNothing();
      const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, user.userId)).limit(1))[0];
      const quotas = await allFeatureStates(user.userId);
      return { settings, quotas };
    },
  }),

  route({
    method: "PATCH",
    path: "/account/settings",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          schoolLevel: z.enum(["junior", "senior"]).optional(),
          schoolName: z.string().trim().max(120).optional(),
          grade: z.number().int().min(1).max(3).optional(),
          preferredName: z.string().trim().max(40).optional(),
          learningStyle: z.string().trim().max(120).optional(),
          explanationPreference: z.enum(["simple_then_deep", "detailed", "examples_first", "visual_first"]).optional(),
          proactiveAiReminders: z.boolean().optional(),
          dailyGoalMinutes: z.number().int().min(10).max(600).optional(),
          favoriteSubjects: z.array(z.string().max(20)).max(12).optional(),
          englishLevel: z.enum(["A1", "A2", "B1", "B2", "C1"]).optional(),
          dailyWordCount: z.number().int().min(3).max(60).optional(),
          reminderTime: z.string().regex(/^\d{2}:\d{2}$/).optional(),
          aiReminderFrequency: z.enum(["low", "normal", "high"]).optional(),
          theme: z.enum(["dark", "light"]).optional(),
          reducedMotion: z.boolean().optional(),
        }),
      );
      if (body.preferredName !== undefined) {
        const preferredNameCheck = checkDisplayName(body.preferredName);
        if (!preferredNameCheck.ok) throw badRequest("這個稱呼不符合名稱規範，請改用不含髒話或不雅文字的稱呼。", { reason: preferredNameCheck.reason });
      }
      await db.insert(userSettings).values({ userId: user.userId }).onConflictDoNothing();
      const updated = await db
        .update(userSettings)
        .set({ ...body, updatedAt: new Date() })
        .where(eq(userSettings.userId, user.userId))
        .returning();
      await db.update(users).set({ onboarded: true, updatedAt: new Date() }).where(eq(users.userId, user.userId));
      // 註冊問卷答案同步寫進 Novi 長期記憶（Wei 2026-12-13：問的問題要記住，
      // 不然就白問了）。記憶寫入失敗不能拖垮設定存檔，只記 log。
      if (updated[0]) {
        try {
          await syncOnboardingMemory(user.userId, updated[0]);
        } catch (error) {
          console.error("[account/settings] onboarding memory sync failed", { userId: user.userId, error: error instanceof Error ? error.message : "unknown" });
        }
      }
      return { settings: updated[0] };
    },
  }),

  route({
    method: "PATCH",
    path: "/account/profile",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({ displayName: z.string().min(1).max(40).optional(), bio: z.string().max(200).optional() }),
      );
      if (body.displayName !== undefined) {
        const profileNameCheck = checkDisplayName(body.displayName);
        if (!profileNameCheck.ok) throw badRequest("這個名稱不符合 StudyNova 名稱規範，請改用不含髒話、不雅文字或聯絡方式的名稱。", { reason: profileNameCheck.reason });
      }
      const updated = await db
        .update(users)
        .set({ ...body, ...(body.displayName ? { nameModerationStatus: "clear", nameModerationReason: "", nameLastCheckedAt: new Date() } : {}), updatedAt: new Date() })
        .where(eq(users.userId, user.userId))
        .returning({ displayName: users.displayName, bio: users.bio, novaId: users.novaId });
      return { profile: updated[0] };
    },
  }),

  route({
    method: "POST",
    path: "/account/avatar",
    auth: "user",
    rate: { limit: 8, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const form = await ctx.formData();
      const file = form.get("file");
      if (!(file instanceof File)) throw badRequest("請選擇一張頭像圖片");
      const mimeType = file.type.toLowerCase().split(";")[0].trim();
      if (!file.size || file.size > 1_500_000) throw fail("FILE_TOO_LARGE", { message: "頭像圖片不可超過 1.5 MB，請選擇較小的圖片。" });
      if (!["image/jpeg", "image/png", "image/webp"].includes(mimeType)) throw badRequest("頭像只接受 JPEG、PNG 或 WebP 圖片");
      const data = Buffer.from(await file.arrayBuffer());
      if (!avatarImageSignatureMatches(data, mimeType)) throw badRequest("圖片內容與檔案格式不符，請重新選擇圖片");

      const current = (await db.select({ avatarSeed: users.avatarSeed }).from(users).where(eq(users.userId, user.userId)).limit(1))[0];
      if (!current) throw notFound("找不到使用者資料");
      // 免費版每天最多更換 2 次頭像（台北午夜重置）；Nova Pro 與管理員不限次數。
      // 先佔位再存檔：存檔失敗就釋放額度，失敗的上傳不燒掉一次更換次數。
      const reservation = await reserveAvatarChange(user.userId);
      const extension = mimeType === "image/jpeg" ? "jpg" : mimeType === "image/png" ? "png" : "webp";
      try {
        const stored = await putObject({ userId: user.userId, filename: `profile-avatar.${extension}`, mimeType, data, allow: ["image"] });
        // 存完立刻讀回來確認真的可讀，避免「上傳成功卻顯示預設機器人」。
        try {
          const verified = await readObject(stored.id);
          if (verified.userId !== user.userId || verified.mimeType !== mimeType || verified.data.byteLength !== data.byteLength) {
            throw fail("FILE_READ_FAILED", { message: "頭像儲存後讀取驗證失敗，請重新上傳一次。" });
          }
        } catch (error) {
          await deleteObject(stored.id, user.userId, false).catch(() => undefined);
          throw error;
        }
        const nextSeed = `upload:${stored.id}`;
        try {
          await db.update(users).set({ avatarSeed: nextSeed, updatedAt: new Date() }).where(eq(users.userId, user.userId));
        } catch (error) {
          await deleteObject(stored.id, user.userId, false).catch(() => undefined);
          throw error;
        }
        const previousId = uploadedAvatarObjectId(current.avatarSeed);
        if (previousId && previousId !== stored.id) await deleteObject(previousId, user.userId, false).catch(() => undefined);
        return { avatarSeed: nextSeed, avatarUrl: `/api/v1/account/avatar/${encodeURIComponent(user.userId)}?v=${stored.id}` };
      } catch (error) {
        await reservation.release();
        throw error;
      }
    },
  }),

  route({
    method: "DELETE",
    path: "/account/avatar",
    auth: "user",
    rate: { limit: 20, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const current = (await db.select({ avatarSeed: users.avatarSeed }).from(users).where(eq(users.userId, user.userId)).limit(1))[0];
      if (!current) throw notFound("找不到使用者資料");
      await db.update(users).set({ avatarSeed: "nova", updatedAt: new Date() }).where(eq(users.userId, user.userId));
      const previousId = uploadedAvatarObjectId(current.avatarSeed);
      if (previousId) await deleteObject(previousId, user.userId, false).catch(() => undefined);
      return { avatarSeed: "nova" };
    },
  }),

  route({
    method: "GET",
    path: "/account/avatar/:userId",
    auth: "user",
    rate: { limit: 300, windowSec: 3600 },
    handler: async (ctx) => {
      ctx.requireUser();
      const targetUserId = ctx.params.userId;
      const target = (await db.select({ avatarSeed: users.avatarSeed }).from(users).where(eq(users.userId, targetUserId)).limit(1))[0];
      const objectId = target ? uploadedAvatarObjectId(target.avatarSeed) : null;
      if (!objectId) return new Response("Not found", { status: 404 });
      const owner = await objectOwner(objectId);
      if (owner?.userId !== targetUserId || !["image/jpeg", "image/png", "image/webp"].includes(owner.mimeType)) return new Response("Not found", { status: 404 });
      // Immutable versioned URL: answer revalidation with 304 instead of
      // re-sending the image bytes from origin.
      const etag = `"${objectId}"`;
      if (ctx.req.headers.get("if-none-match") === etag) return new Response(null, { status: 304, headers: { etag, "cache-control": "private, max-age=31536000, immutable" } });
      const image = await readObject(objectId);
      if (image.userId !== targetUserId) return new Response("Not found", { status: 404 });
      return new Response(new Uint8Array(image.data) as unknown as BodyInit, {
        headers: {
          "content-type": image.mimeType,
          etag,
          "content-length": String(image.data.byteLength),
          // URL is versioned (?v=<objectId>), so a changed avatar is a new URL:
          // safe to keep in the browser for a year. Still private (never CDN).
          "cache-control": "private, max-age=31536000, immutable",
          "x-content-type-options": "nosniff",
          "cross-origin-resource-policy": "same-site",
          "referrer-policy": "no-referrer",
        },
      });
    },
  }),

  route({
    method: "GET",
    path: "/account/overview",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const nova = (await db.select().from(novaAccounts).where(eq(novaAccounts.userId, user.userId)).limit(1))[0];
      const membership = (await db.select().from(memberships).where(eq(memberships.userId, user.userId)).limit(1))[0];
      const novi = (await db.select().from(assistantProfiles).where(eq(assistantProfiles.userId, user.userId)).limit(1))[0];
      return { nova, membership, novi };
    },
  }),

  route({
    method: "DELETE",
    path: "/account",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ password: z.string().min(1) }));
      const rows = await db.select().from(users).where(eq(users.userId, user.userId)).limit(1);
      if (!rows[0] || !verifyPassword(body.password, rows[0].passwordHash)) throw fail("AUTH_PASSWORD_WRONG");
      if (rows[0].role === "owner") throw fail("AUTH_OWNER_PROTECTED");
      await db.transaction(async (tx) => {
        const deletedAt = new Date();
        for (const [identifierType, identifier] of [["email", rows[0].email.toLowerCase()], ["nova_id", rows[0].novaId]] as const) {
          await tx.insert(deletedAccounts).values({ identifierType, identifier, reason: "self_delete", deletedAt }).onConflictDoUpdate({
            target: [deletedAccounts.identifierType, deletedAccounts.identifier],
            set: { reason: "self_delete", deletedAt },
          });
        }
        await tx.delete(users).where(eq(users.userId, user.userId));
      });
      await destroySession();
      return { deleted: true };
    },
  }),

  route({
    method: "GET",
    path: "/users/:novaId/public",
    auth: "user",
    handler: async (ctx) => {
      const rows = await db
        .select({ userId: users.userId, novaId: users.novaId, displayName: users.displayName, avatarSeed: users.avatarSeed, bio: users.bio, createdAt: users.createdAt })
        .from(users)
        .where(eq(users.novaId, ctx.params.novaId.toUpperCase()))
        .limit(1);
      if (!rows[0]) throw fail("ACCT_NOT_FOUND");
      const novi = (await db.select({ skin: assistantProfiles.skin, core: assistantProfiles.core, effect: assistantProfiles.effect, float: assistantProfiles.float, title: assistantProfiles.title, badge: assistantProfiles.badge }).from(assistantProfiles).where(eq(assistantProfiles.userId, rows[0].userId)).limit(1))[0];
      const inventory = await db.select({ code: assistantItems.code, name: assistantItems.name, category: assistantItems.category }).from(assistantInventory).innerJoin(assistantItems, eq(assistantItems.id, assistantInventory.itemId)).where(eq(assistantInventory.userId, rows[0].userId));
      const m = (await db.select().from(memberships).where(eq(memberships.userId, rows[0].userId)).limit(1))[0];
      const isPro = m?.tier === "pro" && (!m.expiresAt || new Date(m.expiresAt) > new Date());
      // 公開名片的頭像顯示（上傳圖／預設機器人 + 裝備框／稱號／名稱樣式）。
      const avatar = await fetchAvatarDisplay(rows[0].userId);
      return { profile: { ...rows[0], ...novi, isPro: Boolean(isPro), inventory, avatarChoice: avatar.avatarChoice, equippedFrameCode: avatar.equippedFrameCode, equippedTitleCode: avatar.equippedTitleCode, equippedNameStyleCode: avatar.equippedNameStyleCode } };
    },
  }),

  route({
    method: "POST",
    path: "/auth/block-appeals",
    auth: "none",
    rate: { limit: 3, windowSec: 86400, key: "block-appeal" },
    handler: async (ctx) => {
      const body = await ctx.json(z.object({
        userId: z.string().uuid().optional(), identifier: z.string().min(3).max(180), contactEmail: emailSchema,
        blockedReason: z.string().min(1).max(500), knowsMistake: z.string().min(20).max(3000),
        whyChance: z.string().min(20).max(3000), correctivePlan: z.string().min(20).max(3000), additionalEvidence: z.string().max(3000).optional(),
      }));
      const identifier = body.identifier.trim();
      const target = body.userId
        ? (await db.select().from(users).where(eq(users.userId, body.userId)).limit(1))[0]
        : (await db.select().from(users).where(identifier.includes("@") ? eq(users.email, identifier.toLowerCase()) : eq(users.novaId, identifier.toUpperCase())).limit(1))[0];
      if (!target || target.status !== "blocked") throw badRequest("找不到可申訴的封鎖帳號");
      const ticketNo = `AP-${new Date().toISOString().slice(0, 10).replaceAll("-", "")}-${randomToken(5).toUpperCase()}`;
      const row = await db.insert(accountAppeals).values({ ticketNo, userId: target.userId, contactEmail: body.contactEmail.toLowerCase().trim(), blockedReason: body.blockedReason, knowsMistake: body.knowsMistake, whyChance: body.whyChance, correctivePlan: body.correctivePlan, additionalEvidence: body.additionalEvidence ?? "" }).returning({ ticketNo: accountAppeals.ticketNo, createdAt: accountAppeals.createdAt });
      return { ticketNo: row[0].ticketNo, createdAt: row[0].createdAt, message: "感謝您的耐心填寫，我們將在 10 日之內給您答覆，敬請留意您的聯絡信箱。" };
    },
  }),
];
