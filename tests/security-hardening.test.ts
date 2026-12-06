import { describe, expect, it, vi } from "vitest";

// auth.ts 會 import next/headers 與 @/db（連線池）；這裡只測純邏輯與記憶體 store，
// 不連真實資料庫，所以把這兩個來源 mock 掉。schema 只在函式內部用到，給佔位物件即可。
vi.mock("next/headers", () => ({ cookies: vi.fn() }));
vi.mock("@/db", () => ({ db: {} }));
vi.mock("@/db/schema", () => ({ sessions: {}, users: {}, memberships: {}, rateLimits: {} }));

import { assertRealFileType, isTextMime, normalizeMime } from "@/server/file-type-check";
import {
  clearLoginFailures,
  clientIp,
  getAccountLockout,
  LOGIN_LOCKOUT_MAX_FAILURES,
  LOGIN_LOCKOUT_WINDOW_SEC,
  recordLoginFailure,
  type LoginFailureStore,
} from "@/server/auth";
import { assertCsrfSafe } from "@/server/csrf";
import nextConfig from "../next.config";

/** 真實檔案的最小檔頭（已用 file-type@22.3.0 對照真實檔案驗證過會被辨識）。 */
const PNG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, 0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0]);
const JPEG = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 16, 0x4a, 0x46, 0x49, 0x46, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]);
const PDF = Buffer.from("%PDF-1.7\n%âãÏÓ\n");
const ZIP = Buffer.from([0x50, 0x4b, 0x03, 0x04, 20, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
const MP4 = Buffer.from([0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6f, 0x6d, 0, 0, 0, 0, 0x69, 0x73, 0x6f, 0x6d, 0x69, 0x73, 0x6f, 0x32]);
const MP3 = Buffer.from([0xff, 0xfb, 0x90, 0x00, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
const M4A = Buffer.from([0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70, 0x4d, 0x34, 0x41, 0x20, 0, 0, 0, 0, 0x4d, 0x34, 0x41, 0x20, 0x69, 0x73, 0x6f, 0x6d]);
const WAV = Buffer.concat([Buffer.from("RIFF"), Buffer.from([36, 0, 0, 0]), Buffer.from("WAVE"), Buffer.from("fmt "), Buffer.from([16, 0, 0, 0, 1, 0, 1, 0, 0x40, 0x1f, 0, 0, 0x80, 0x3e, 0, 0, 2, 0, 16, 0])]);
const GIF = Buffer.from([0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 1, 0, 1, 0, 0x80, 0, 0, 0, 0, 0, 0, 0, 0, 0x21, 0xf9, 0x04, 1, 0, 0, 0, 0, 0x2c, 0, 0, 0, 0, 1, 0, 1, 0, 0, 2, 2, 0x44, 0x01, 0, 0x3b]);
const WEBP = Buffer.concat([Buffer.from("RIFF"), Buffer.from([20, 0, 0, 0]), Buffer.from("WEBP"), Buffer.from("VP8 "), Buffer.from([12, 0, 0, 0, 0x9d, 0x01, 0x2a, 1, 0, 1, 0, 0x34, 0x25, 0xa0, 0x02, 0x74, 0x01, 0x0e, 0xfe, 0x00, 0x00])]);
const HEIC = Buffer.from([0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70, 0x68, 0x65, 0x69, 0x63, 0, 0, 0, 0, 0x68, 0x65, 0x69, 0x63, 0x6d, 0x69, 0x66, 0x31]);
const AVIF = Buffer.from([0, 0, 0, 24, 0x66, 0x74, 0x79, 0x70, 0x61, 0x76, 0x69, 0x66, 0, 0, 0, 0, 0x61, 0x76, 0x69, 0x66, 0x6d, 0x69, 0x66, 0x31]);
const HTML = Buffer.from("<!DOCTYPE html><html><head><title>x</title></head><body>hi</body></html>");
const TEXT = Buffer.from("hello world, this is plain text.");
const JSON_TEXT = Buffer.from('{"hello":"world"}');

function createMemoryStore(): LoginFailureStore {
  const rows = new Map<string, Date[]>();
  return {
    async recordFailure(bucket, at) {
      const list = rows.get(bucket) ?? [];
      list.push(new Date(at));
      rows.set(bucket, list);
    },
    async failureTimes(bucket, since) {
      return (rows.get(bucket) ?? [])
        .filter((d) => d.getTime() >= since.getTime())
        .sort((a, b) => a.getTime() - b.getTime());
    },
    async clearBucket(bucket) {
      rows.delete(bucket);
    },
  };
}

describe("magic-byte 檔案類型檢查", () => {
  it("合法上傳通過：PNG / JPEG / PDF / ZIP / MP4 / MP3 / M4A / WAV / GIF / WEBP / HEIC / AVIF", async () => {
    await expect(assertRealFileType(PNG, "image/png")).resolves.toBeUndefined();
    await expect(assertRealFileType(JPEG, "image/jpeg")).resolves.toBeUndefined();
    await expect(assertRealFileType(PDF, "application/pdf")).resolves.toBeUndefined();
    await expect(assertRealFileType(ZIP, "application/zip")).resolves.toBeUndefined();
    await expect(assertRealFileType(MP4, "video/mp4")).resolves.toBeUndefined();
    await expect(assertRealFileType(MP3, "audio/mpeg")).resolves.toBeUndefined();
    await expect(assertRealFileType(M4A, "audio/mp4")).resolves.toBeUndefined();
    await expect(assertRealFileType(WAV, "audio/wav")).resolves.toBeUndefined();
    await expect(assertRealFileType(GIF, "image/gif")).resolves.toBeUndefined();
    await expect(assertRealFileType(WEBP, "image/webp")).resolves.toBeUndefined();
    await expect(assertRealFileType(HEIC, "image/heic")).resolves.toBeUndefined();
    await expect(assertRealFileType(AVIF, "image/avif")).resolves.toBeUndefined();
  });

  it("MIME 別名視為同一種：image/jpg、audio/x-m4a", async () => {
    expect(normalizeMime("image/jpg")).toBe("image/jpeg");
    expect(normalizeMime("audio/x-m4a")).toBe("audio/mp4");
    await expect(assertRealFileType(JPEG, "image/jpg")).resolves.toBeUndefined();
    await expect(assertRealFileType(M4A, "audio/x-m4a")).resolves.toBeUndefined();
  });

  it("純文字沒有 magic number，放行 text / json", async () => {
    expect(isTextMime("text/plain")).toBe(true);
    expect(isTextMime("application/json")).toBe(true);
    await expect(assertRealFileType(TEXT, "text/plain")).resolves.toBeUndefined();
    await expect(assertRealFileType(JSON_TEXT, "application/json")).resolves.toBeUndefined();
  });

  it("宣稱與實際不符就拒絕（SN-FILE-7009）", async () => {
    await expect(assertRealFileType(PNG, "image/jpeg")).rejects.toMatchObject({ code: "SN-FILE-7009" });
    await expect(assertRealFileType(JPEG, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7009" });
    await expect(assertRealFileType(ZIP, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7009" });
    // HTML 改名成 .png：file-type 辨識不出，宣稱又不是純文字 → 拒絕。
    await expect(assertRealFileType(HTML, "image/png")).rejects.toMatchObject({ code: "SN-FILE-7009" });
  });
});

describe("clientIp", () => {
  const req = (headers: Record<string, string>) =>
    new Request("https://study-nova-psi.vercel.app/api/v1/auth/login", { headers });

  it("優先信任 x-real-ip", () => {
    expect(clientIp(req({ "x-real-ip": "1.2.3.4", "x-forwarded-for": "9.9.9.9, 5.6.7.8" }))).toBe("1.2.3.4");
  });

  it("沒有 x-real-ip 時取 XFF 最後一個值，忽略客戶端偽造的第一個值", () => {
    expect(clientIp(req({ "x-forwarded-for": "9.9.9.9, 5.6.7.8" }))).toBe("5.6.7.8");
    expect(clientIp(req({ "x-forwarded-for": "203.0.113.1, 198.51.100.2, 192.0.2.3" }))).toBe("192.0.2.3");
  });

  it("單一 XFF 值直接取用；沒有任何 header 回傳 0.0.0.0", () => {
    expect(clientIp(req({ "x-forwarded-for": "5.6.7.8" }))).toBe("5.6.7.8");
    expect(clientIp(req({}))).toBe("0.0.0.0");
  });
});

describe("帳號級登入鎖定", () => {
  const t0 = new Date("2026-12-06T12:00:00Z");
  const at = (seconds: number) => new Date(t0.getTime() + seconds * 1000);

  it(`未滿 ${LOGIN_LOCKOUT_MAX_FAILURES} 次不鎖定；滿 ${LOGIN_LOCKOUT_MAX_FAILURES} 次鎖定 ${LOGIN_LOCKOUT_WINDOW_SEC / 60} 分鐘`, async () => {
    const store = createMemoryStore();
    for (let i = 0; i < LOGIN_LOCKOUT_MAX_FAILURES - 1; i++) {
      await recordLoginFailure("roy@example.com", store, at(i));
      expect(await getAccountLockout("roy@example.com", store, at(i))).toBeNull();
    }
    await recordLoginFailure("roy@example.com", store, at(4));
    const lock = await getAccountLockout("roy@example.com", store, at(4));
    expect(lock).not.toBeNull();
    // 第 5 新的失敗是最早的那一次（t0），鎖定到 t0 + 15 分鐘。
    expect(lock!.lockedUntil.getTime()).toBe(t0.getTime() + LOGIN_LOCKOUT_WINDOW_SEC * 1000);
    expect(lock!.remainingMs).toBe(LOGIN_LOCKOUT_WINDOW_SEC * 1000 - 4000);
  });

  it("鎖定期內仍鎖定；視窗過後自動解鎖", async () => {
    const store = createMemoryStore();
    for (let i = 0; i < LOGIN_LOCKOUT_MAX_FAILURES; i++) await recordLoginFailure("roy@example.com", store, at(i));
    expect(await getAccountLockout("roy@example.com", store, at(899))).not.toBeNull();
    expect(await getAccountLockout("roy@example.com", store, at(900))).toBeNull();
    expect(await getAccountLockout("roy@example.com", store, at(901))).toBeNull();
  });

  it("清除失敗計數後不再鎖定；不同帳號互不影響；大小寫視為同一帳號", async () => {
    const store = createMemoryStore();
    for (let i = 0; i < 3; i++) await recordLoginFailure("ROY@Example.com", store, at(i));
    await clearLoginFailures("roy@example.com", store);
    expect(await getAccountLockout("roy@example.com", store, at(3))).toBeNull();
    expect(await getAccountLockout("ROY@Example.com", store, at(3))).toBeNull();
    for (let i = 0; i < LOGIN_LOCKOUT_MAX_FAILURES; i++) await recordLoginFailure("other@example.com", store, at(i));
    expect(await getAccountLockout("other@example.com", store, at(4))).not.toBeNull();
    expect(await getAccountLockout("roy@example.com", store, at(4))).toBeNull();
  });
});

describe("CSRF Origin 檢查", () => {
  const url = "https://study-nova-psi.vercel.app/api/v1/auth/login";
  const post = (headers: Record<string, string> = {}) => new Request(url, { method: "POST", headers });

  it("跨來源 POST 被擋（SN-REQ-2010）", () => {
    expect(() => assertCsrfSafe(post({ Origin: "https://evil.example.com" }), "/auth/login")).toThrowError(
      expect.objectContaining({ code: "SN-REQ-2010" }),
    );
  });

  it("本站來源 POST 放行；沒有 Origin / Referer 的非瀏覽器呼叫放行", () => {
    expect(() => assertCsrfSafe(post({ Origin: "https://study-nova-psi.vercel.app" }), "/auth/login")).not.toThrow();
    expect(() => assertCsrfSafe(post(), "/auth/login")).not.toThrow();
  });

  it("GET 不改狀態，跨來源也放行", () => {
    const get = new Request(url, { method: "GET", headers: { Origin: "https://evil.example.com" } });
    expect(() => assertCsrfSafe(get, "/auth/login")).not.toThrow();
  });

  it("Referer 跨來源被擋；本站 Referer 放行", () => {
    expect(() =>
      assertCsrfSafe(post({ Referer: "https://evil.example.com/page" }), "/auth/login"),
    ).toThrowError(expect.objectContaining({ code: "SN-REQ-2010" }));
    expect(() =>
      assertCsrfSafe(post({ Referer: "https://study-nova-psi.vercel.app/dashboard" }), "/auth/login"),
    ).not.toThrow();
  });

  it("secret 驗證的 /system/cron 不受 Origin 檢查影響", () => {
    const cron = new Request("https://study-nova-psi.vercel.app/api/v1/system/cron", {
      method: "POST",
      headers: { Origin: "https://evil.example.com", "x-cron-secret": "secret" },
    });
    expect(() => assertCsrfSafe(cron, "/system/cron")).not.toThrow();
  });

  it("NEXT_PUBLIC_SITE_URL 的來源放行", () => {
    const previous = process.env.NEXT_PUBLIC_SITE_URL;
    process.env.NEXT_PUBLIC_SITE_URL = "https://study-nova-psi.vercel.app";
    try {
      const preview = new Request("https://preview-123.vercel.app/api/v1/auth/login", {
        method: "POST",
        headers: { Origin: "https://study-nova-psi.vercel.app" },
      });
      expect(() => assertCsrfSafe(preview, "/auth/login")).not.toThrow();
    } finally {
      if (previous === undefined) delete process.env.NEXT_PUBLIC_SITE_URL;
      else process.env.NEXT_PUBLIC_SITE_URL = previous;
    }
  });
});

describe("CSP Report-Only", () => {
  it("回傳 Content-Security-Policy-Report-Only（不強制執行），且沒有強制版 CSP", async () => {
    const headers = await nextConfig.headers?.();
    expect(headers).toBeDefined();
    const root = (headers ?? []).find((entry) => entry.source === "/:path*");
    expect(root).toBeDefined();
    const reportOnly = root!.headers.find((h) => h.key === "Content-Security-Policy-Report-Only");
    expect(reportOnly).toBeDefined();
    expect(reportOnly!.value).toContain("default-src 'self'");
    expect(reportOnly!.value).toContain("report-uri /api/csp-report");
    expect(reportOnly!.value).toContain("https://fonts.googleapis.com");
    expect(reportOnly!.value).toContain("https://fonts.gstatic.com");
    expect(root!.headers.some((h) => h.key === "Content-Security-Policy")).toBe(false);
  });
});
