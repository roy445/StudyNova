import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { describePushError, PushEnableError, withTimeout } from "@/lib/push-enable";

const lib = readFileSync("src/lib/push-enable.ts", "utf8");
const profile = readFileSync("src/app/(app)/profile/page.tsx", "utf8");
const shell = readFileSync("src/components/AppShell.tsx", "utf8");

describe("push enable never hangs silently", () => {
  it("withTimeout rejects a promise that never resolves, with the plain message", async () => {
    await expect(withTimeout(new Promise(() => undefined), 10, "太久了")).rejects.toThrow("太久了");
    await expect(withTimeout(Promise.resolve(1), 1000, "太久了")).resolves.toBe(1);
  });

  it("registers the service worker on click instead of only awaiting .ready", () => {
    expect(lib).toContain('navigator.serviceWorker.register("/sw.js", { scope: "/", updateViaCache: "none" })');
    expect(lib).toContain("SKIP_WAITING");
    // 每一步都有逾時：權限、註冊、ready、訂閱、儲存
    expect(lib.match(/withTimeout\(/g)?.length).toBeGreaterThanOrEqual(6);
  });

  it("handles denied permission and iOS non-standalone before waiting", () => {
    expect(lib).toContain('Notification.permission === "denied"');
    expect(lib).toContain("加入主畫面");
    expect(lib).toContain("isStandaloneDisplay()");
  });

  it("validates the VAPID public key shape", () => {
    // 形狀檢查已抽到 lib/vapid（client/server 共用），這裡確認有接上。
    const vapid = readFileSync("src/lib/vapid.ts", "utf8");
    expect(vapid).toContain("bytes.length === 65");
    expect(lib).toContain("推播金鑰格式不正確");
  });

  it("translates browser errors into plain Chinese", () => {
    const abort = new Error("Registration failed - push service error"); abort.name = "AbortError";
    expect(describePushError(abort)).toContain("連不上推播服務");
    const denied = new Error("Permission denied"); denied.name = "NotAllowedError";
    expect(describePushError(denied)).toContain("允許");
    expect(describePushError(new PushEnableError("白話訊息"))).toBe("白話訊息");
    expect(describePushError(new Error("something odd"))).toContain("重新整理");
  });

  it("profile and AppShell both use the shared timed flow; profile shows step + error", () => {
    expect(profile).toContain("enablePushNotifications({");
    expect(shell).toContain("enablePushNotifications({");
    expect(profile).toContain("pushStep");
    expect(profile).toContain('role="alert"');
    expect(profile).not.toContain("await navigator.serviceWorker.ready");
    expect(shell).not.toContain("await navigator.serviceWorker.ready");
  });
});

import { deniedPermissionMessage, inAppBrowserMessage, isAndroid, isInAppBrowser, isSamsungInternet, permissionNotGrantedMessage } from "@/lib/push-enable";
import { cleanVapidKey, isValidVapidPrivateKey, isValidVapidPublicKey, vapidConfigValid } from "@/lib/vapid";

const notifyServer = readFileSync("src/server/notify.ts", "utf8");
const popupComponent = readFileSync("src/components/NotificationReminderPopup.tsx", "utf8");

function base64Url(bytes: number[]): string {
  return Buffer.from(bytes).toString("base64").replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
const validPublicKey = base64Url([0x04, ...Array.from({ length: 64 }, (_, i) => i + 1)]);
const validPrivateKey = base64Url(Array.from({ length: 32 }, (_, i) => i + 1));

describe("push enable root-cause fixes (2026-12-15 「還是開啟不了」)", () => {
  it("requests permission before any network await (Safari user-gesture)", () => {
    // requestPermission 必須出現在 loadConfig 的 await 之前，
    // 否則先等 /push/config 會讓 Safari 權限視窗不跳出。
    const permissionAt = lib.indexOf("Notification.requestPermission()");
    const loadConfigAt = lib.indexOf("options.loadConfig()");
    expect(permissionAt).toBeGreaterThan(-1);
    expect(loadConfigAt).toBeGreaterThan(permissionAt);
    // 呼叫端 onClick 直接呼叫，不先 await 設定請求。
    expect(profile).not.toContain("push.data ?? await");
    expect(shell).not.toContain("await withTimeout(\n        apiGet<{ configured: boolean; publicKey: string }>(\"/push/config\")");
    expect(popupComponent).toContain("enablePushNotifications({");
  });

  it("detects in-app browsers and tells the student to open Safari/Chrome", () => {
    expect(isInAppBrowser("Mozilla/5.0 (iPhone) AppleWebKit Line/14.0")).toBe(true);
    expect(isInAppBrowser("Mozilla/5.0 (Linux; Android 14) Instagram 300.0")).toBe(true);
    expect(isInAppBrowser("Mozilla/5.0 (iPhone) FBAN/FBIOS")).toBe(true);
    expect(isInAppBrowser("Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36")).toBe(false);
    expect(lib).toContain("IN_APP_BROWSER_MESSAGE");
    expect(lib).toContain("內建瀏覽器");
  });

  it("only unsubscribes on proven key mismatch, keeps unknown-key subscription (PWA regression)", () => {
    // Samsung PWA 常不回報 applicationServerKey；查不到就退訂會把
    // 以前能用的訂閱弄壞（Wei 2026-12-16：PWA 以前可以）。
    expect(lib).toContain("existingKey && !sameBytes");
    expect(lib).not.toContain("!existingKey || !sameBytes");
    // InvalidStateError（金鑰衝突）自動退訂重試一次。
    expect(lib).toContain('name !== "InvalidStateError"');
    expect(lib).toContain('updateViaCache: "none"');
  });

  it("keeps the server error code and hint instead of dropping them", () => {
    const apiErr = Object.assign(new Error("伺服器推播設定還沒完成，請通知管理員"), {
      code: "SN-ADMIN-9509",
      hint: "管理員：確認 VAPID 設定",
      display: "伺服器推播設定還沒完成，請通知管理員（SN-ADMIN-9509）；管理員：確認 VAPID 設定",
    });
    expect(describePushError(apiErr)).toContain("SN-ADMIN-9509");
    // fetch 的 TypeError 是網路問題，不是瀏覽器不支援。
    expect(describePushError(new TypeError("Failed to fetch"))).toContain("網路連不上");
  });

  it("validates VAPID key shapes and strips pasted quotes", () => {
    expect(isValidVapidPublicKey(validPublicKey)).toBe(true);
    expect(isValidVapidPublicKey(`"${validPublicKey}"`)).toBe(true);
    expect(cleanVapidKey(`  "${validPublicKey}"\n`)).toBe(validPublicKey);
    // 公私鑰貼反、貼到私鑰當公鑰、亂字串都要擋下。
    expect(isValidVapidPublicKey(validPrivateKey)).toBe(false);
    expect(isValidVapidPublicKey("not-a-key")).toBe(false);
    expect(isValidVapidPrivateKey(validPrivateKey)).toBe(true);
    expect(isValidVapidPrivateKey(validPublicKey)).toBe(false);
    expect(vapidConfigValid({ publicKey: validPublicKey, privateKey: validPrivateKey, subject: "mailto:a@b.c" })).toBe(true);
    expect(vapidConfigValid({ publicKey: validPublicKey, privateKey: validPrivateKey, subject: "admin@studynova.ai" })).toBe(false);
    expect(vapidConfigValid({ publicKey: "", privateKey: "", subject: "mailto:a@b.c" })).toBe(false);
  });

  it("server pushConfigured validates format, not just presence", () => {
    expect(notifyServer).toContain("vapidConfigValid({");
    expect(notifyServer).not.toContain("Boolean(process.env.VAPID_PUBLIC_KEY && process.env.VAPID_PRIVATE_KEY)");
  });

  it("profile status distinguishes this device from other devices", () => {
    expect(profile).toContain("getThisDevicePushSubscribed");
    expect(profile).toContain("這台裝置已開啟通知");
    expect(profile).toContain("這台裝置尚未開啟");
    // 測試推播要分清楚：未設定／送出失敗／沒有訂閱／已送出。
    expect(profile).toContain("res.configured");
    expect(profile).toContain("res.failed > 0");
  });
});

describe("Android phone first (Wei 2026-12-15)", () => {
  const androidChrome = "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36";
  it("detects Android and gives Chrome steps, not Safari steps", () => {
    expect(isAndroid(androidChrome)).toBe(true);
    expect(isAndroid("Mozilla/5.0 (iPhone) Safari/604.1")).toBe(false);
    expect(deniedPermissionMessage(androidChrome)).toContain("Android");
    expect(deniedPermissionMessage(androidChrome)).toContain("Chrome");
    expect(deniedPermissionMessage(androidChrome)).toContain("網站設定");
    expect(deniedPermissionMessage(androidChrome)).not.toContain("Safari");
    expect(inAppBrowserMessage(`${androidChrome} Line/14.0`)).toContain("在 Chrome 開啟");
    expect(popupComponent).toContain("deniedPermissionMessage");
    expect(popupComponent).toContain("inAppBrowserMessage");
  });
});

describe("Samsung Internet + quiet-blocked permission (Wei 2026-12-16 「通知還是開啟不了」)", () => {
  const samsung = "Mozilla/5.0 (Linux; Android 14; SM-S918B) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/25.0 Chrome/121.0.0.0 Mobile Safari/537.36";
  const androidChrome = "Mozilla/5.0 (Linux; Android 14) Chrome/120 Mobile Safari/537.36";

  it("detects Samsung Internet and gives Samsung steps, not Chrome steps", () => {
    expect(isSamsungInternet(samsung)).toBe(true);
    expect(isSamsungInternet(androidChrome)).toBe(false);
    const denied = deniedPermissionMessage(samsung);
    expect(denied).toContain("Samsung Internet");
    expect(denied).toContain("網站與下載");
    expect(denied).toContain("去 Chrome 改沒有用");
    // 手機系統層的瀏覽器 App 通知也要確認。
    expect(denied).toContain("應用程式");
    expect(deniedPermissionMessage(androidChrome)).toContain("應用程式");
  });

  it("permission left at default gives site-settings steps instead of retry loop", () => {
    expect(permissionNotGrantedMessage(samsung)).toContain("網站與下載");
    expect(permissionNotGrantedMessage(androidChrome)).toContain("網站設定");
    expect(lib).toContain("permissionNotGrantedMessage(navigator.userAgent, isStandaloneDisplay())");
    expect(lib).not.toContain("還沒允許通知。請再按一次");
  });

  it("AbortError subscribe retries once after clearing stale subscription", () => {
    expect(lib).toContain('name !== "InvalidStateError" && name !== "AbortError"');
    expect(lib).toContain("正在自動重試一次");
    expect(lib).toContain("registration.update()");
  });

  it("passes the VAPID key as Uint8Array, not the underlying ArrayBuffer", () => {
    expect(lib).toContain("function vapidKeyToUint8Array(base64String: string): Uint8Array");
    expect(lib).not.toContain("return bytes.buffer as ArrayBuffer");
  });

  it("standalone PWA denied steps use app settings, not browser menus", () => {
    const denied = deniedPermissionMessage(samsung, true);
    expect(denied).toContain("長按 StudyNova 圖示");
    expect(denied).toContain("應用程式資訊");
    expect(denied).not.toContain("網站與下載");
    expect(permissionNotGrantedMessage(samsung, true)).toContain("長按 StudyNova 圖示");
    expect(lib).toContain("deniedPermissionMessage(navigator.userAgent, isStandaloneDisplay())");
  });

  it("profile denied status shows the browser-specific steps", () => {
    expect(profile).toContain("deniedPermissionMessage(typeof navigator");
  });
});
