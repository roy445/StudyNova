import { isAppleMobile, isStandaloneDisplay } from "@/lib/pwa-install";

/**
 * 開啟推播的共用流程（個人設定 + AppShell 提示共用）。
 *
 * Wei 2026-12-15 回報「按開啟推播轉超久、完全沒反應」：舊流程直接
 * `await navigator.serviceWorker.ready`，但 SW 註冊被延到 idle（最久 10 秒）
 * 才做，沒註冊時 `.ready` 永遠不 resolve；權限提示被瀏覽器擋下、
 * pushManager.subscribe 連不上推播服務時 promise 也可能一直不回，
 * 按鈕就無限轉圈、沒有任何訊息。
 *
 * 這裡每一步都有逾時與白話中文錯誤，任何一步卡住都會停下來告訴使用者
 * 發生什麼事、可以怎麼做，絕不無限轉圈。
 */

export class PushEnableError extends Error {}

export function withTimeout<T>(promise: Promise<T>, ms: number, timeoutMessage: string): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const timer = setTimeout(() => reject(new PushEnableError(timeoutMessage)), ms);
    promise.then(
      (value) => { clearTimeout(timer); resolve(value); },
      (err) => { clearTimeout(timer); reject(err); },
    );
  });
}

/** 把瀏覽器丟出的英文錯誤翻成白話中文；已經是中文的訊息原樣保留。 */
export function describePushError(err: unknown): string {
  if (err instanceof PushEnableError) return err.message;
  const name = err instanceof Error ? err.name : "";
  const message = err instanceof Error ? err.message : "";
  if (/[一-鿿]/.test(message)) return message;
  if (name === "NotAllowedError") return "通知權限被擋下了。請到瀏覽器（或手機）設定裡，把 StudyNova 的通知改成「允許」，再回來按一次。";
  if (name === "AbortError") return "瀏覽器連不上推播服務，開啟失敗。請確認網路正常、稍等一下再試；一直失敗的話，重新整理頁面或把網站重新加入主畫面再試。";
  if (name === "InvalidStateError") return "這台裝置的舊推播訂閱和現在的設定對不上。請重新整理頁面再按一次；還是不行的話，把網站從主畫面移除、重新加入後再開啟。";
  if (name === "NotSupportedError" || name === "TypeError") return "這個瀏覽器不支援推播通知。請改用最新版 Chrome，或在 iPhone／iPad 上先把網站加入主畫面、再從主畫面圖示開啟。";
  return "開啟通知失敗，請重新整理頁面後再試一次。一直失敗的話，把這段訊息截圖給管理員。";
}

export function vapidKeyToUint8Array(base64String: string): ArrayBuffer {
  const cleaned = base64String.trim().replace(/\s+/g, "");
  const padding = "=".repeat((4 - (cleaned.length % 4)) % 4);
  const base64 = (cleaned + padding).replace(/-/g, "+").replace(/_/g, "/");
  let raw: string;
  try {
    raw = window.atob(base64);
  } catch {
    throw new PushEnableError("伺服器的推播金鑰格式不正確，請通知管理員檢查 VAPID 設定。");
  }
  const bytes = Uint8Array.from(raw, (char) => char.charCodeAt(0));
  // VAPID 公鑰是未壓縮的 P-256 點：65 bytes、第一個 byte 是 0x04。
  if (bytes.length !== 65 || bytes[0] !== 0x04) {
    throw new PushEnableError("伺服器的推播金鑰格式不正確，請通知管理員檢查 VAPID 設定。");
  }
  return bytes.buffer as ArrayBuffer;
}

function sameBytes(left: Uint8Array, right: Uint8Array): boolean {
  return left.length === right.length && left.every((value, index) => value === right[index]);
}

export type PushSubscriptionJson = { endpoint: string; keys: { p256dh: string; auth: string } };

export async function enablePushNotifications(options: {
  configured: boolean;
  publicKey: string;
  saveSubscription: (subscription: PushSubscriptionJson) => Promise<unknown>;
  onStep?: (step: string) => void;
}): Promise<void> {
  const step = options.onStep ?? (() => undefined);

  if (!options.configured || !options.publicKey.trim()) {
    throw new PushEnableError("伺服器還沒設定推播金鑰（VAPID），現在還不能開啟通知，請通知管理員。");
  }
  // iOS 只有從主畫面圖示開啟（standalone）才有推播；在 Safari 分頁裡
  // 按了也沒用，先講清楚，不要讓使用者等。
  if (isAppleMobile(navigator.userAgent) && !isStandaloneDisplay()) {
    throw new PushEnableError("iPhone／iPad 要先把 StudyNova 加入主畫面，再從主畫面的圖示開啟，才能開啟通知：在 Safari 點「分享」→「加入主畫面」，然後點主畫面上的 StudyNova 圖示進來再按一次。");
  }
  if (!("serviceWorker" in navigator) || !("PushManager" in window) || !("Notification" in window)) {
    throw new PushEnableError("這個瀏覽器不支援推播通知。請改用最新版 Chrome，或在 iPhone／iPad 上先把網站加入主畫面、再從主畫面圖示開啟。");
  }

  if (Notification.permission === "denied") {
    throw new PushEnableError("這台裝置之前拒絕了通知權限，所以按了也不會跳出詢問視窗。請到瀏覽器（或手機）設定裡，把 StudyNova 的通知改成「允許」，再回來按一次。");
  }
  if (Notification.permission !== "granted") {
    step("請在跳出的視窗按「允許」…");
    const permission = await withTimeout(
      Notification.requestPermission(),
      30_000,
      "等不到通知權限視窗：可能被瀏覽器擋下了。請看網址列旁邊有沒有鈴鐺／通知圖示，點它改成「允許」；或到瀏覽器設定開啟 StudyNova 的通知，再回來按一次。",
    );
    if (permission === "denied") {
      throw new PushEnableError("你拒絕了通知權限。想開啟的話，到瀏覽器（或手機）設定把 StudyNova 的通知改成「允許」，再回來按一次。");
    }
    if (permission !== "granted") {
      throw new PushEnableError("還沒允許通知。請再按一次，並在跳出的視窗按「允許」。");
    }
  }

  // 不要只等 serviceWorker.ready：註冊被延到 idle 時它永遠不回。
  // 按下按鈕就主動註冊，並等它真的啟用，逾時就講清楚。
  step("正在準備通知服務…");
  const registration = await withTimeout(
    navigator.serviceWorker.register("/sw.js"),
    10_000,
    "通知服務準備太久了。請重新整理頁面再按一次；一直這樣的話，把網站從主畫面移除、重新加入後再試。",
  );
  if (!registration.active) {
    registration.waiting?.postMessage({ type: "SKIP_WAITING" });
    await withTimeout(
      navigator.serviceWorker.ready,
      10_000,
      "通知服務一直沒有啟用。請把 StudyNova 完全關掉再重新開啟，然後再按一次開啟通知。",
    );
  }

  const applicationServerKey = vapidKeyToUint8Array(options.publicKey);
  step("正在訂閱這台裝置…");
  let existing = await withTimeout(
    registration.pushManager.getSubscription(),
    8_000,
    "讀取這台裝置的通知訂閱太久了。請重新整理頁面再按一次。",
  );
  const existingKey = existing?.options.applicationServerKey;
  if (existing && existingKey && !sameBytes(new Uint8Array(existingKey), new Uint8Array(applicationServerKey))) {
    await withTimeout(existing.unsubscribe(), 8_000, "清除舊的通知訂閱太久了。請重新整理頁面再按一次。").catch(() => undefined);
    existing = null;
  }
  const subscription = existing ?? await withTimeout(
    registration.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey }),
    15_000,
    "訂閱通知太久了，可能是網路或瀏覽器的推播服務暫時連不上。請確認網路正常，稍等一下再按一次。",
  );
  const json = subscription.toJSON() as { endpoint?: string; keys?: { p256dh?: string; auth?: string } };
  if (!json.endpoint || !json.keys?.p256dh || !json.keys.auth) {
    throw new PushEnableError("瀏覽器沒有回傳完整的通知訂閱資料。請重新整理頁面再按一次。");
  }

  step("正在儲存訂閱…");
  await withTimeout(
    options.saveSubscription({ endpoint: json.endpoint, keys: { p256dh: json.keys.p256dh, auth: json.keys.auth } }),
    10_000,
    "儲存通知訂閱太久了。請確認網路正常，再按一次開啟通知。",
  );
}
