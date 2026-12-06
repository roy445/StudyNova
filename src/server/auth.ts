import { cookies } from "next/headers";
import { and, eq, gt, gte, lt, sql } from "drizzle-orm";
import { db } from "@/db";
import { sessions, users, memberships, rateLimits } from "@/db/schema";
import { AppError, forbidden, randomToken, sha256, tooMany, unauthorized } from "./core";

export const SESSION_COOKIE = "sn_session";
// 使用明確 30 天長效 session，避免跨日被瀏覽器當成 session cookie 清除。
const SESSION_TTL_MS = 1000 * 60 * 60 * 24 * 30;

export type AuthUser = {
  userId: string;
  novaId: string;
  email: string;
  displayName: string;
  avatarSeed?: string;
  role: string;
  status: string;
  onboarded: boolean;
  isPro: boolean;
  proExpiresAt: Date | null;
};

export type SessionInfo = { user: AuthUser; sessionId: string };

export function isAdminRole(role: string | null | undefined): boolean {
  return role === "admin" || role === "owner" || role === "ADMIN" || role === "SUPER_ADMIN";
}

function cookieOptions(maxAge: number) {
  return {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax" as const,
    path: "/",
    maxAge,
    expires: new Date(Date.now() + Math.max(0, maxAge) * 1000),
    priority: "high" as const,
  };
}

export async function createSession(userId: string, meta: { ip?: string; userAgent?: string } = {}) {
  const token = randomToken(32);
  const expiresAt = new Date(Date.now() + SESSION_TTL_MS);
  await db.insert(sessions).values({
    userId,
    tokenHash: sha256(token),
    ip: (meta.ip ?? "").slice(0, 64),
    userAgent: (meta.userAgent ?? "").slice(0, 200),
    expiresAt,
  });
  await db.update(users).set({ lastSeenAt: new Date(), updatedAt: new Date() }).where(eq(users.userId, userId));
  const store = await cookies();
  store.set(SESSION_COOKIE, token, cookieOptions(Math.floor(SESSION_TTL_MS / 1000)));
  return token;
}

export async function destroySession() {
  const store = await cookies();
  const token = store.get(SESSION_COOKIE)?.value;
  if (token) await db.delete(sessions).where(eq(sessions.tokenHash, sha256(token)));
  store.set(SESSION_COOKIE, "", cookieOptions(0));
}

export async function getSession(): Promise<SessionInfo | null> {
  const store = await cookies();
  const token = store.get(SESSION_COOKIE)?.value;
  if (!token) return null;
  const tokenHash = sha256(token);
  const rows = await db
    .select({
      sessionId: sessions.id,
      rotatedAt: sessions.rotatedAt,
      sessionExpiresAt: sessions.expiresAt,
      userId: users.userId,
      novaId: users.novaId,
      email: users.email,
      displayName: users.displayName,
      lastSeenAt: users.lastSeenAt,
      avatarSeed: users.avatarSeed,
      role: users.role,
      status: users.status,
      blockedUntil: users.blockedUntil,
      onboarded: users.onboarded,
      tier: memberships.tier,
      expiresAt: memberships.expiresAt,
    })
    .from(sessions)
    .innerJoin(users, eq(users.userId, sessions.userId))
    .leftJoin(memberships, eq(memberships.userId, users.userId))
    .where(and(eq(sessions.tokenHash, tokenHash), gt(sessions.expiresAt, new Date())))
    .limit(1);

  const row = rows[0];
  if (!row) return null;
  if (row.status === "blocked" && row.blockedUntil && new Date(row.blockedUntil) <= new Date()) {
    await db.update(users).set({ status: "active", blockedReason: "", blockedAt: null, blockedUntil: null, updatedAt: new Date() }).where(eq(users.userId, row.userId));
    row.status = "active";
  }
  if (row.status === "blocked") {
    await db.delete(sessions).where(eq(sessions.tokenHash, tokenHash));
    try { store.set(SESSION_COOKIE, "", cookieOptions(0)); } catch { /* render context */ }
    return null;
  }

  const now = new Date();
  if (!row.lastSeenAt || new Date(row.lastSeenAt).getTime() < now.getTime() - 60_000) {
    await db.update(users).set({ lastSeenAt: now }).where(eq(users.userId, row.userId));
  }

  // 延長舊版本 cookie，讓已登入使用者不必因為舊的 14 天期限重新登入。
  try {
    store.set(SESSION_COOKIE, token, cookieOptions(Math.floor(SESSION_TTL_MS / 1000)));
  } catch {
    /* read-only render context；API request 會在下一次請求更新 cookie */
  }
  if (new Date(row.sessionExpiresAt).getTime() < Date.now() + SESSION_TTL_MS / 2) {
    await db.update(sessions).set({ expiresAt: new Date(Date.now() + SESSION_TTL_MS) }).where(and(eq(sessions.id, row.sessionId), eq(sessions.tokenHash, tokenHash)));
  }

  const proActive = row.tier === "pro" && (!row.expiresAt || new Date(row.expiresAt) > new Date());
  return {
    sessionId: row.sessionId,
    user: {
      userId: row.userId,
      novaId: row.novaId,
      email: row.email,
      displayName: row.displayName,
      avatarSeed: row.avatarSeed,
      role: row.role,
      status: row.status,
      onboarded: row.onboarded,
      isPro: Boolean(proActive),
      proExpiresAt: row.expiresAt ?? null,
    },
  };
}

export async function requireUser(): Promise<AuthUser> {
  const session = await getSession();
  if (!session) throw unauthorized();
  return session.user;
}

export async function requireAdmin(): Promise<AuthUser> {
  const user = await requireUser();
  if (!isAdminRole(user.role)) throw forbidden("需要管理員權限");
  return user;
}

export function assertOwner(ownerId: string | null | undefined, user: AuthUser) {
  if (!ownerId) throw forbidden();
  if (ownerId !== user.userId && user.role !== "owner" && user.role !== "admin") throw forbidden();
}

/** Strict ownership: even admins cannot read private student content. */
export function assertStrictOwner(ownerId: string | null | undefined, user: AuthUser) {
  if (!ownerId || ownerId !== user.userId) throw forbidden("這不是你的資料");
}

export async function purgeExpiredSessions() {
  await db.delete(sessions).where(lt(sessions.expiresAt, new Date()));
}

/* --------------------------------------------------------- rate limit */

export async function rateLimit(bucketKey: string, limit: number, windowSec: number) {
  const windowStart = new Date(Math.floor(Date.now() / (windowSec * 1000)) * windowSec * 1000);
  const rows = await db
    .insert(rateLimits)
    .values({ bucket: bucketKey, windowStart, count: 1 })
    .onConflictDoUpdate({
      target: [rateLimits.bucket, rateLimits.windowStart],
      set: { count: sql`${rateLimits.count} + 1` },
    })
    .returning({ count: rateLimits.count });
  if ((rows[0]?.count ?? 1) > limit) throw tooMany();
}

export function clientIp(req: Request): string {
  const h = req.headers;
  // Vercel 會把真實 IP 寫進 x-real-ip，並附加在 X-Forwarded-For 的最後一個值；
  // 客戶端只能偽造 XFF 前面的值，所以絕對不取第一個。
  const realIp = h.get("x-real-ip")?.trim();
  if (realIp) return realIp;
  const forwarded = (h.get("x-forwarded-for") ?? "")
    .split(",")
    .map((part) => part.trim())
    .filter(Boolean);
  if (forwarded.length) return forwarded[forwarded.length - 1];
  return "0.0.0.0";
}

/* --------------------------------------------------------- 登入鎖定 */

/**
 * 帳號級登入鎖定：同一帳號連續登入失敗達 5 次，鎖定 15 分鐘（時間到自動解鎖）。
 * 沿用現有的 rate_limits 表（不新增資料表、不需要 migration），以帳號為 bucket；
 * 失敗時間用精確時間戳記（而非 rateLimit() 的對齊視窗），所以 15 分鐘是真正的
 * 滑動視窗——對齊視窗會讓橫跨邊界的失敗逃過鎖定。
 */
export const LOGIN_LOCKOUT_MAX_FAILURES = 5;
export const LOGIN_LOCKOUT_WINDOW_SEC = 900;

export function normalizeLoginIdentifier(identifier: string): string {
  const trimmed = identifier.trim();
  return trimmed.includes("@") ? trimmed.toLowerCase() : trimmed.toUpperCase();
}

function loginFailureBucket(identifier: string): string {
  return `login-fail:${normalizeLoginIdentifier(identifier)}`;
}

/** 失敗記錄的存取介面（預設走 DB；測試可傳入記憶體假實作）。 */
export type LoginFailureStore = {
  recordFailure(bucket: string, at: Date): Promise<void>;
  failureTimes(bucket: string, since: Date): Promise<Date[]>;
  clearBucket(bucket: string): Promise<void>;
};

export const dbLoginFailureStore: LoginFailureStore = {
  async recordFailure(bucket, at) {
    await db.insert(rateLimits).values({ bucket, windowStart: at, count: 1 });
  },
  async failureTimes(bucket, since) {
    const rows = await db
      .select({ windowStart: rateLimits.windowStart })
      .from(rateLimits)
      .where(and(eq(rateLimits.bucket, bucket), gte(rateLimits.windowStart, since)))
      .orderBy(rateLimits.windowStart);
    return rows.map((row) => new Date(row.windowStart));
  },
  async clearBucket(bucket) {
    await db.delete(rateLimits).where(eq(rateLimits.bucket, bucket));
  },
};

/** 登入失敗時記一次；回傳 15 分鐘內的累計失敗次數。 */
export async function recordLoginFailure(
  identifier: string,
  store: LoginFailureStore = dbLoginFailureStore,
  now = new Date(),
): Promise<number> {
  const bucket = loginFailureBucket(identifier);
  await store.recordFailure(bucket, now);
  const times = await store.failureTimes(bucket, new Date(now.getTime() - LOGIN_LOCKOUT_WINDOW_SEC * 1000));
  return times.length;
}

/** 帳號是否正在鎖定期內；回傳鎖定到期的時間（未鎖定回傳 null）。 */
export async function getAccountLockout(
  identifier: string,
  store: LoginFailureStore = dbLoginFailureStore,
  now = new Date(),
): Promise<{ lockedUntil: Date; remainingMs: number } | null> {
  const times = await store.failureTimes(
    loginFailureBucket(identifier),
    new Date(now.getTime() - LOGIN_LOCKOUT_WINDOW_SEC * 1000),
  );
  if (times.length < LOGIN_LOCKOUT_MAX_FAILURES) return null;
  const sorted = [...times].sort((a, b) => b.getTime() - a.getTime());
  const fifthNewest = sorted[LOGIN_LOCKOUT_MAX_FAILURES - 1];
  const lockedUntil = new Date(fifthNewest.getTime() + LOGIN_LOCKOUT_WINDOW_SEC * 1000);
  if (lockedUntil.getTime() <= now.getTime()) return null;
  return { lockedUntil, remainingMs: lockedUntil.getTime() - now.getTime() };
}

/** 登入成功後清除該帳號的失敗計數。 */
export async function clearLoginFailures(
  identifier: string,
  store: LoginFailureStore = dbLoginFailureStore,
): Promise<void> {
  await store.clearBucket(loginFailureBucket(identifier));
}

export { AppError };
