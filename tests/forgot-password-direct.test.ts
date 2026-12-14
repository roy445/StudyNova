import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const page = read("src/app/reset-password/page.tsx");
const authRoutes = read("src/server/routes/auth-routes.ts");
const email = read("src/server/email.ts");
const seed = read("src/server/seed.ts");

describe("forgot password sends email directly, no application (Wei 2026-12-14)", () => {
  it("the form is email-only and calls the forgot endpoint, not support tickets", () => {
    expect(page).toContain('apiPost("/auth/password/forgot", { email: normalizedEmail })');
    expect(page).toContain("寄送重設郵件");
    expect(page).not.toContain("/support/issues");
    expect(page).not.toContain("申請原因");
    expect(page).not.toContain("送出重設申請");
    expect(page).not.toContain("管理員確認");
    expect(page).not.toContain("ticketNo");
  });

  it("success copy is generic and mentions spam folder, 30 minutes, single use", () => {
    expect(page).toContain("如果這個 Email 已註冊，我們已寄出重設郵件，裡面有連結與 6 位數驗證碼");
    expect(page).toContain("垃圾郵件／促銷內容");
    expect(page).toContain("連結 30 分鐘有效、驗證碼 10 分鐘有效，都只能用一次");
  });

  it("resend has a 60 second cooldown while the server rate limit stays", () => {
    expect(page).toContain("setCooldown(60)");
    expect(page).toContain("disabled={cooldown > 0}");
    expect(authRoutes).toContain('path: "/auth/password/forgot"');
    expect(authRoutes).toContain('rate: { limit: 5, windowSec: 900, key: "forgot" }');
  });

  it("backend stays anti-enumeration and never returns the token", () => {
    expect(authRoutes).toContain('const generic = { sent: true, message: "如果這個 Email 已註冊，我們已寄出重設郵件，裡面有連結與 6 位數驗證碼。" }');
    expect(authRoutes).toContain("if (!rows[0]) return generic;");
    expect(authRoutes).toContain("password reset delivery failed");
  });

  it("reset email is branded, warns about spam, and its token link is redacted from logs", () => {
    expect(email).toContain("垃圾郵件");
    expect(email).toContain("只能使用一次");
    expect(email).toContain("若您沒有要求重設密碼，請忽略這封信");
    expect(email).toContain("linkRedacted: true");
    expect(email).toContain("redactBody: true");
    expect(email).not.toContain("逾期後必須重新申請");
  });

  it("FAQ seed says direct send, no application or admin approval", () => {
    expect(seed).toContain("直接寄出重設郵件");
    expect(seed).toContain("6 位數驗證碼");
    expect(seed).toContain("不需要申請、也不用等管理員核准");
  });

  it("token form still sets the new password", () => {
    expect(page).toContain('apiPost("/auth/password/reset", { token, password })');
    expect(page).toContain("更新密碼");
  });
});
