import { describe, expect, it, vi } from "vitest";
import { readFileSync } from "node:fs";
import { createElement, type ReactNode } from "react";
import { renderToStaticMarkup } from "react-dom/server";

// next/link has no Next runtime in this node test env — render it as a plain a.
vi.mock("next/link", () => ({
  default: (props: Record<string, unknown>) =>
    createElement("a", { href: props.href as string, className: props.className as string }, props.children as ReactNode),
}));

// next/navigation has no Next runtime here — stub the hooks the auth pages use.
vi.mock("next/navigation", () => ({
  useRouter: () => ({ replace: () => undefined, refresh: () => undefined }),
  useSearchParams: () => ({ get: () => null }),
}));

// Brand + UI are heavy visual components; stub them so the test renders the
// page structure (form + notice) without pulling in images or CSS.
vi.mock("@/components/brand", () => ({
  NoviAvatar: () => createElement("span", null, "Novi"),
  Wordmark: () => createElement("span", null, "StudyNova"),
  StarField: () => null,
}));

vi.mock("@/components/ui", () => ({
  Button: (props: Record<string, unknown>) =>
    createElement("button", { type: (props.type as string) ?? "button", disabled: props.disabled as boolean | undefined }, props.children as ReactNode),
  Field: (props: Record<string, unknown>) =>
    createElement("div", null, props.label as ReactNode, props.children as ReactNode),
  Input: (props: Record<string, unknown>) =>
    createElement("input", { placeholder: props.placeholder as string | undefined }),
  useToast: () => ({ push: () => undefined }),
}));

vi.mock("@/lib/api", () => ({
  ApiRequestError: class ApiRequestError extends Error {
    code: string;
    details?: unknown;
    constructor(code = "ERR", message = "error") {
      super(message);
      this.code = code;
    }
  },
  apiGet: async () => ({}),
  apiPost: async () => ({}),
  errorMessage: () => "error",
  shareContent: async () => "copied",
  trackAnalytics: () => undefined,
}));

import LoginClient from "@/app/login/LoginClient";
import RegisterClient from "@/app/register/RegisterClient";

const loginPageSrc = readFileSync("src/app/login/page.tsx", "utf8");
const loginClientSrc = readFileSync("src/app/login/LoginClient.tsx", "utf8");
const registerPageSrc = readFileSync("src/app/register/page.tsx", "utf8");
const registerClientSrc = readFileSync("src/app/register/RegisterClient.tsx", "utf8");

const MAINTENANCE_ON = {
  enabled: true,
  category: "maintenance",
  title: "StudyNova 正在維修冷氣",
  reason: "資料庫升級",
  description: "我們正在進行系統維護與更新，請稍候。",
  badgeText: "系統維護中，請稍候",
  estimatedRecoveryAt: "2031-01-02T15:04:05.000Z",
  notice: "請稍後再回來看看！",
  startedAt: "2031-01-02T12:00:00.000Z",
  updatedByName: "管理員",
  updatedAt: "2031-01-02T12:00:00.000Z",
} as const;

const MAINTENANCE_OFF = { ...MAINTENANCE_ON, enabled: false };
const MAINTENANCE_ON_NO_TIME = { ...MAINTENANCE_ON, estimatedRecoveryAt: null };

function renderLogin(maintenance: unknown): string {
  return renderToStaticMarkup(createElement(LoginClient, { maintenance } as never));
}

function renderRegister(maintenance: unknown): string {
  return renderToStaticMarkup(createElement(RegisterClient, { maintenance } as never));
}

describe("auth pages read the maintenance state server-side", () => {
  it("login/page.tsx fetches the state and passes it to the client", () => {
    expect(loginPageSrc).toContain("getMaintenanceState");
    expect(loginPageSrc).toContain("<LoginClient maintenance={maintenance} />");
  });

  it("register/page.tsx fetches the state and passes it to the client", () => {
    expect(registerPageSrc).toContain("getMaintenanceState");
    expect(registerPageSrc).toContain("<RegisterClient maintenance={maintenance} />");
  });

  it("both pages are force-dynamic so the notice is never a stale build-time render", () => {
    expect(loginPageSrc).toContain('export const dynamic = "force-dynamic"');
    expect(registerPageSrc).toContain('export const dynamic = "force-dynamic"');
  });

  it("the client components only type-import the server maintenance module (no db code in the client bundle)", () => {
    for (const src of [loginClientSrc, registerClientSrc]) {
      expect(src).toContain("import type { MaintenanceState }");
      expect(src).not.toMatch(/import \{[^}]*getMaintenanceState[^}]*\} from "@\/server\/maintenance"/);
      expect(src).not.toContain('from "@/db"');
    }
  });
});

describe("login page during maintenance", () => {
  it("shows the maintenance notice with the honest wording", () => {
    const html = renderLogin(MAINTENANCE_ON);
    expect(html).toContain("網站目前維護中");
    expect(html).toContain("登入後仍會看到維護畫面，請稍後再來。");
    expect(html).toContain("預計恢復時間：");
  });

  it("shows the notice without a recovery time when none is announced", () => {
    const html = renderLogin(MAINTENANCE_ON_NO_TIME);
    expect(html).toContain("登入後仍會看到維護畫面，請稍後再來。");
    expect(html).not.toContain("預計恢復時間");
  });

  it("shows no notice when maintenance is off or the state is missing", () => {
    expect(renderLogin(MAINTENANCE_OFF)).not.toContain("網站目前維護中");
    expect(renderLogin(null)).not.toContain("網站目前維護中");
  });

  it("login still works during maintenance — the form is not blocked or redirected", () => {
    const html = renderLogin(MAINTENANCE_ON);
    expect(html).toContain("登入");
    expect(html).toContain("NOVA ID 或 Email");
    expect(loginClientSrc).toContain('apiPost<{ onboarded: boolean; displayName: string; firstLogin?: boolean }>("/auth/login"');
    expect(loginPageSrc).not.toContain("redirect(");
  });
});

describe("register page during maintenance", () => {
  it("shows the maintenance notice with the honest wording", () => {
    const html = renderRegister(MAINTENANCE_ON);
    expect(html).toContain("網站目前維護中");
    expect(html).toContain("註冊後仍會看到維護畫面，請稍後再來。");
    expect(html).toContain("預計恢復時間：");
  });

  it("shows the notice without a recovery time when none is announced", () => {
    const html = renderRegister(MAINTENANCE_ON_NO_TIME);
    expect(html).toContain("註冊後仍會看到維護畫面，請稍後再來。");
    expect(html).not.toContain("預計恢復時間");
  });

  it("shows no notice when maintenance is off or the state is missing", () => {
    expect(renderRegister(MAINTENANCE_OFF)).not.toContain("網站目前維護中");
    expect(renderRegister(null)).not.toContain("網站目前維護中");
  });

  it("registration still works during maintenance — the form is not blocked or redirected", () => {
    const html = renderRegister(MAINTENANCE_ON);
    expect(html).toContain("寄送驗證碼");
    expect(html).toContain("顯示名稱");
    expect(registerClientSrc).toContain('apiPost<PendingVerification>("/auth/register"');
    expect(registerClientSrc).toContain('"/auth/register/verify"');
    expect(registerPageSrc).not.toContain("redirect(");
  });
});

describe("notice layout (390px)", () => {
  it("the notice lives in the fluid auth card — no fixed width that could overflow a phone", () => {
    for (const src of [loginClientSrc, registerClientSrc]) {
      expect(src).toContain("w-full max-w-md");
      expect(src).toContain('role="status"');
    }
    expect(loginClientSrc).not.toMatch(/role="status"[^>]*w-\[/);
    expect(registerClientSrc).not.toMatch(/role="status"[^>]*w-\[/);
  });
});
