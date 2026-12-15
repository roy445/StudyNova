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
    expect(lib).toContain('navigator.serviceWorker.register("/sw.js")');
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
    expect(lib).toContain("bytes.length !== 65");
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
