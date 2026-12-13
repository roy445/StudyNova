import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { and, eq } from "drizzle-orm";
import { db } from "@/db";
import { featureUsage, memberships, users } from "@/db/schema";
import {
  AVATAR_CHANGE_FEATURE,
  AVATAR_CHANGE_FREE_DAILY_LIMIT,
  reserveAvatarChange,
} from "@/server/economy";

const repoRoot = join(__dirname, "..");

function readSource(relativePath: string): string {
  return readFileSync(join(repoRoot, relativePath), "utf-8");
}

describe("personal settings cleanup (Wei 2026-12-13)", () => {
  it("profile page has no AI Token record", () => {
    const page = readSource("src/app/(app)/profile/page.tsx");
    expect(page).not.toContain("AI Token");
    expect(page).not.toContain("aiUsage");
    expect(page).not.toContain("/ai/usage");
    expect(page).not.toContain("AI Token 使用紀錄");
  });

  it("profile page has no JPEG/WebP client-shrink note; free users see the avatar-change limit", () => {
    const page = readSource("src/app/(app)/profile/page.tsx");
    expect(page).not.toContain("JPEG／PNG／WebP");
    expect(page).not.toContain("不會送到 AI");
    expect(page).not.toContain("在此裝置縮小");
    expect(page).toContain("每天最多更換 2 次頭像");
    expect(page).toContain("Nova Pro 不限次數");
  });

  it("no usage-reminder popup modal is triggered anywhere in the shell", () => {
    const shell = readSource("src/components/AppShell.tsx");
    expect(shell).not.toContain("FEATURE_GUIDANCE");
    expect(shell).not.toContain("FEATURE_STEPS");
    expect(shell).not.toContain("usageGuideOpen");
    expect(shell).not.toContain("sn-feature-guide-seen");
    expect(shell).not.toContain("sn-usage-guide-seen");
    expect(shell).not.toContain("帳號與 Nova 使用提醒");
    expect(shell).not.toContain("使用提醒");
    // The install guide stays, but closing it must not chain into a usage guide.
    expect(shell).not.toContain("setUsageGuideOpen");
  });

  it("avatar change is limited to 2/day for free users, unlimited for PRO (server-side)", () => {
    expect(AVATAR_CHANGE_FEATURE).toBe("avatar_change");
    expect(AVATAR_CHANGE_FREE_DAILY_LIMIT).toBe(2);
    const authRoutes = readSource("src/server/routes/auth-routes.ts");
    expect(authRoutes).toContain("reserveAvatarChange");
    // The limit is enforced in POST /account/avatar, before the file is stored.
    const avatarHandler = authRoutes.slice(authRoutes.indexOf('path: "/account/avatar"'));
    expect(avatarHandler).toContain("reserveAvatarChange(user.userId)");
    expect(avatarHandler).toContain("reservation.release()");
  });

  it("blob upload waits for the blob to appear instead of failing on the first head()", () => {
    const storage = readSource("src/server/storage.ts");
    expect(storage).toContain("headBlobWithRetry");
    const blobRoute = readSource("src/app/api/blob/ai-solution-upload/route.ts");
    expect(blobRoute).toContain("headBlobWithRetry(blob.pathname)");
    expect(blobRoute).not.toContain("await head(blob.pathname)");
    const aiRoutes = readSource("src/server/routes/ai-routes.ts");
    expect(aiRoutes).toContain("headBlobWithRetry(pathname)");
    expect(aiRoutes).not.toContain("await head(pathname)");
  });
});

/* --------------------------- avatar-change limit (scratch Postgres) --------------------------- */

// 執行方式（與 mailing.test.ts 相同模式）：
//   DATABASE_URL=<redacted> AVATAR_LIMIT_SCRATCH_DATABASE_URL=<redacted> pnpm vitest run tests/personal-settings-cleanup.test.ts
// 預設不跑（未設 AVATAR_LIMIT_SCRATCH_DATABASE_URL 時跳過）。
const SCRATCH_URL = process.env.AVATAR_LIMIT_SCRATCH_DATABASE_URL ?? "";
const describeScratch =
  SCRATCH_URL && process.env.DATABASE_URL === SCRATCH_URL ? describe : describe.skip;

describeScratch("reserveAvatarChange (scratch Postgres)", () => {
  it("free user: 1st and 2nd change succeed, 3rd is blocked (SN-QUOTA-4001); release gives the slot back", async () => {
    const stamp = Date.now().toString(36);
    const [freeUser] = await db
      .insert(users)
      .values({
        novaId: `NV-AVLIMIT-${stamp}-free`,
        email: `avlimit-${stamp}-free@example.com`,
        passwordHash: "test-hash",
        displayName: "免費測試",
      })
      .returning({ userId: users.userId });
    try {
      const r1 = await reserveAvatarChange(freeUser.userId);
      const r2 = await reserveAvatarChange(freeUser.userId);
      await expect(reserveAvatarChange(freeUser.userId)).rejects.toMatchObject({
        code: "SN-QUOTA-4001",
      });
      // A failed change releases its slot, so the user can change again.
      await r2.release();
      const r3 = await reserveAvatarChange(freeUser.userId);
      await expect(reserveAvatarChange(freeUser.userId)).rejects.toMatchObject({
        code: "SN-QUOTA-4001",
      });
      // The counter really recorded 2 successful changes today.
      const rows = await db
        .select({ count: featureUsage.count })
        .from(featureUsage)
        .where(
          and(
            eq(featureUsage.userId, freeUser.userId),
            eq(featureUsage.feature, AVATAR_CHANGE_FEATURE),
          ),
        );
      expect(rows).toHaveLength(1);
      expect(rows[0]?.count).toBe(2);
      await r1.release();
      await r3.release();
    } finally {
      await db.delete(featureUsage).where(eq(featureUsage.userId, freeUser.userId));
      await db.delete(users).where(eq(users.userId, freeUser.userId));
    }
  });

  it("PRO user: avatar changes are unlimited", async () => {
    const stamp = Date.now().toString(36);
    const [proUser] = await db
      .insert(users)
      .values({
        novaId: `NV-AVLIMIT-${stamp}-pro`,
        email: `avlimit-${stamp}-pro@example.com`,
        passwordHash: "test-hash",
        displayName: "Pro 測試",
      })
      .returning({ userId: users.userId });
    await db.insert(memberships).values({
      userId: proUser.userId,
      tier: "pro",
      expiresAt: new Date(Date.now() + 30 * 86_400_000),
    });
    try {
      for (let i = 0; i < 5; i++) {
        const reservation = await reserveAvatarChange(proUser.userId);
        await reservation.release();
      }
      // PRO changes do not consume the free counter at all.
      const rows = await db
        .select({ count: featureUsage.count })
        .from(featureUsage)
        .where(eq(featureUsage.userId, proUser.userId));
      expect(rows).toHaveLength(0);
    } finally {
      await db.delete(featureUsage).where(eq(featureUsage.userId, proUser.userId));
      await db.delete(memberships).where(eq(memberships.userId, proUser.userId));
      await db.delete(users).where(eq(users.userId, proUser.userId));
    }
  });
});
