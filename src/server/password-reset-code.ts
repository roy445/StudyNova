import { and, desc, eq, gt, isNull, lt, sql } from "drizzle-orm";
import { db } from "@/db";
import { passwordResetCodes, passwordResetTokens, sessions, users } from "@/db/schema";
import { isMissingRelationError } from "./db-diagnostics";
import { createEmailCodeChallenge, generateEmailVerificationCode, verifyEmailCodeChallenge } from "./email-verification";
import { fail, hashPassword } from "./core";

export const PASSWORD_RESET_CODE_TTL_MS = 10 * 60_000;
export const PASSWORD_RESET_CODE_MAX_ATTEMPTS = 5;

const RESET_CODE_TABLE = ["password_reset_codes"] as const;

export function isPasswordResetCodeTableMissing(error: unknown): boolean {
  return isMissingRelationError(error, RESET_CODE_TABLE);
}

/**
 * Issue a fresh 6-digit reset code, invalidating older unused codes.
 * Returns null when drizzle/0206 has not been run yet, so the caller can
 * still send the link-only email instead of breaking password reset.
 */
export async function issuePasswordResetCode(userId: string, email: string): Promise<string | null> {
  const code = generateEmailVerificationCode();
  const challenge = createEmailCodeChallenge(email, code);
  const now = new Date();
  try {
    await db.transaction(async (tx) => {
      await tx
        .update(passwordResetCodes)
        .set({ usedAt: now })
        .where(and(eq(passwordResetCodes.userId, userId), isNull(passwordResetCodes.usedAt)));
      await tx.insert(passwordResetCodes).values({
        userId,
        codeSalt: challenge.codeSalt,
        codeHash: challenge.codeHash,
        attempts: 0,
        expiresAt: new Date(now.getTime() + PASSWORD_RESET_CODE_TTL_MS),
      });
    });
    return code;
  } catch (error) {
    if (isPasswordResetCodeTableMissing(error)) {
      console.error("[auth] password_reset_codes table missing; sending reset link only. Run drizzle/0206_password_reset_codes.sql");
      return null;
    }
    throw error;
  }
}

export async function invalidatePasswordResetCodes(userId: string): Promise<void> {
  try {
    await db
      .update(passwordResetCodes)
      .set({ usedAt: new Date() })
      .where(and(eq(passwordResetCodes.userId, userId), isNull(passwordResetCodes.usedAt)));
  } catch (error) {
    if (!isPasswordResetCodeTableMissing(error)) throw error;
  }
}

function invalidCode() {
  // One generic error for unknown email / wrong / expired / exhausted code:
  // the endpoint must not reveal whether the account exists.
  return fail("AUTH_RESET_CODE_INVALID");
}

/**
 * Verify the newest code for the account and, on success, set the new
 * password, revoke every session, and invalidate reset links + codes.
 */
export async function resetPasswordWithCode(input: { email: string; code: string; password: string }) {
  const email = input.email.trim().toLowerCase();
  const user = (await db.select({ userId: users.userId, email: users.email }).from(users).where(eq(users.email, email)).limit(1))[0];
  if (!user) throw invalidCode();

  let record: typeof passwordResetCodes.$inferSelect | undefined;
  try {
    record = (await db
      .select()
      .from(passwordResetCodes)
      .where(and(eq(passwordResetCodes.userId, user.userId), isNull(passwordResetCodes.usedAt)))
      .orderBy(desc(passwordResetCodes.createdAt))
      .limit(1))[0];
  } catch (error) {
    if (isPasswordResetCodeTableMissing(error)) throw fail("AUTH_RESET_CODE_UNAVAILABLE");
    throw error;
  }

  const now = new Date();
  if (!record || record.expiresAt <= now || record.attempts >= PASSWORD_RESET_CODE_MAX_ATTEMPTS) {
    throw invalidCode();
  }

  if (!verifyEmailCodeChallenge(user.email, input.code, record.codeSalt, record.codeHash)) {
    await db
      .update(passwordResetCodes)
      .set({ attempts: sql`${passwordResetCodes.attempts} + 1` })
      .where(and(
        eq(passwordResetCodes.id, record.id),
        isNull(passwordResetCodes.usedAt),
        lt(passwordResetCodes.attempts, PASSWORD_RESET_CODE_MAX_ATTEMPTS),
      ));
    throw invalidCode();
  }

  const claimed = await db
    .update(passwordResetCodes)
    .set({ usedAt: now })
    .where(and(
      eq(passwordResetCodes.id, record.id),
      isNull(passwordResetCodes.usedAt),
      lt(passwordResetCodes.attempts, PASSWORD_RESET_CODE_MAX_ATTEMPTS),
      gt(passwordResetCodes.expiresAt, now),
    ))
    .returning({ id: passwordResetCodes.id });
  if (!claimed[0]) throw invalidCode();

  await db.update(users).set({ passwordHash: hashPassword(input.password), updatedAt: new Date() }).where(eq(users.userId, user.userId));
  await db.delete(sessions).where(eq(sessions.userId, user.userId));
  await db
    .update(passwordResetTokens)
    .set({ usedAt: new Date() })
    .where(and(eq(passwordResetTokens.userId, user.userId), isNull(passwordResetTokens.usedAt)));
  await invalidatePasswordResetCodes(user.userId);
  return { reset: true as const };
}
