import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { resolvePwaInstallState } from "@/lib/pwa-install";
import { absoluteAppLink, accountEmailTemplate } from "@/server/email";
import { createEmailCodeChallenge, verifyEmailCodeChallenge } from "@/server/email-verification";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const manifest = JSON.parse(read("public/manifest.webmanifest")) as Record<string, unknown>;
const page = read("src/app/reset-password/page.tsx");
const login = read("src/app/login/LoginClient.tsx");
const authRoutes = read("src/server/routes/auth-routes.ts");
const resetCode = read("src/server/password-reset-code.ts");
const email = read("src/server/email.ts");
const sw = read("public/sw.js");
const sql = read("drizzle/0206_password_reset_codes.sql");
const guidance = read("src/components/PwaOpenGuidance.tsx");

describe("PWA link capturing manifest (Wei 2026-12-14)", () => {
  it("keeps existing identity/scope and opts into link capturing", () => {
    expect(manifest.id).toBe("/dashboard");
    expect(manifest.start_url).toBe("/dashboard");
    expect(manifest.scope).toBe("/");
    expect(manifest.display).toBe("standalone");
    expect(manifest.handle_links).toBe("preferred");
    expect(manifest.launch_handler).toEqual({ client_mode: ["navigate-existing", "auto"] });
  });

  it("declares itself as a related webapp for installed detection", () => {
    expect(manifest.related_applications).toEqual([
      {
        platform: "webapp",
        url: "https://study-nova-psi.vercel.app/manifest.webmanifest",
        id: "https://study-nova-psi.vercel.app/dashboard",
      },
    ]);
    expect(manifest.prefer_related_applications).toBe(false);
  });
});

describe("installed detection states", () => {
  it("standalone wins", () => {
    expect(resolvePwaInstallState({ standalone: true, relatedAppsSupported: false })).toBe("standalone");
  });
  it("installed webapp detected in browser", () => {
    expect(resolvePwaInstallState({ standalone: false, relatedAppsSupported: true, relatedApps: [{ platform: "webapp" }] })).toBe("installed");
  });
  it("empty related apps means not installed on Chromium", () => {
    expect(resolvePwaInstallState({ standalone: false, relatedAppsSupported: true, relatedApps: [] })).toBe("not-installed");
  });
  it("unsupported (iOS Safari) is not proof of not-installed", () => {
    expect(resolvePwaInstallState({ standalone: false, relatedAppsSupported: false })).toBe("unsupported");
    expect(guidance).toContain("無法偵測你是否已安裝");
    expect(guidance).toContain("iPhone 的信件連結只會在 Safari 開啟");
  });
  it("guidance is shown on reset and login, hidden when standalone", () => {
    expect(page).toContain("PwaOpenGuidance");
    expect(login).toContain("PwaOpenGuidance");
    expect(guidance).toContain('state === "standalone"');
    expect(guidance).toContain("回到桌面開啟 StudyNova");
  });
});

describe("in-app password reset code", () => {
  it("code challenge is salted and verifiable, wrong code fails", () => {
    const challenge = createEmailCodeChallenge("Student@Example.com", "123456");
    expect(challenge.codeHash).not.toContain("123456");
    expect(verifyEmailCodeChallenge("student@example.com", "123456", challenge.codeSalt, challenge.codeHash)).toBe(true);
    expect(verifyEmailCodeChallenge("student@example.com", "654321", challenge.codeSalt, challenge.codeHash)).toBe(false);
  });

  it("forgot email contains both link and code, logs redact both", () => {
    const mail = accountEmailTemplate({
      kind: "password_reset",
      displayName: "小明",
      link: "https://study-nova-psi.vercel.app/reset-password?token=secret-token",
      expiresText: "30 分鐘",
      resetCode: "123456",
      resetCodeExpiresText: "10 分鐘",
    });
    expect(mail.html).toContain("123456");
    expect(mail.html).toContain("在 StudyNova App 裡輸入這組驗證碼");
    expect(mail.text).toContain("123456");
    expect(mail.text).toContain("iPhone 連結只會在 Safari 開啟");
    expect(email).toContain("redactBody: true");
    expect(email).toContain("codeRedacted: Boolean(input.resetCode)");
  });

  it("email links are absolute and in scope", () => {
    expect(absoluteAppLink("/announcements/abc")).toBe("https://study-nova-psi.vercel.app/announcements/abc");
    expect(absoluteAppLink("https://study-nova-psi.vercel.app/faq")).toBe("https://study-nova-psi.vercel.app/faq");
    expect(authRoutes).toContain("`${appBaseUrl()}${link}`");
  });

  it("reset-code endpoint is rate limited and generic on failure", () => {
    expect(authRoutes).toContain('path: "/auth/password/reset-code"');
    expect(authRoutes).toContain('rate: { limit: 10, windowSec: 900, key: "reset-code" }');
    expect(resetCode).toContain("PASSWORD_RESET_CODE_MAX_ATTEMPTS = 5");
    expect(resetCode).toContain("PASSWORD_RESET_CODE_TTL_MS = 10 * 60_000");
    expect(resetCode).toContain("attempts: sql`${passwordResetCodes.attempts} + 1`");
    expect(resetCode).toContain('fail("AUTH_RESET_CODE_INVALID")');
    expect(resetCode).toContain("db.delete(sessions)");
    expect(resetCode).toContain("invalidatePasswordResetCodes(user.userId)");
  });

  it("missing 0206 table degrades to link-only instead of breaking reset", () => {
    expect(resetCode).toContain("isPasswordResetCodeTableMissing");
    expect(resetCode).toContain("sending reset link only");
    expect(resetCode).toContain('fail("AUTH_RESET_CODE_UNAVAILABLE")');
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS password_reset_codes");
    expect(sql).toContain("CREATE INDEX IF NOT EXISTS prc_user_idx");
  });

  it("reset page completes inside the app with code + new password", () => {
    expect(page).toContain('apiPost("/auth/password/reset-code", { email: normalizedEmail, code: code.trim(), password })');
    expect(page).toContain("我已經有驗證碼了");
    expect(page).toContain("用驗證碼更新密碼");
    expect(page).toContain("回到桌面開啟 App 登入即可");
    expect(page).toContain('apiPost("/auth/password/reset", { token, password })');
  });

  it("service worker never caches reset token navigation or queues auth posts", () => {
    expect(sw).toContain('url.pathname === "/reset-password" && url.searchParams.has("token")');
    expect(sw).toContain('url.pathname.startsWith("/api/v1/auth/")');
    expect(sw).toContain("never persist them in the");
  });
});
