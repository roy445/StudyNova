import { isAppleMobile, isStandaloneDisplay } from "@/lib/pwa-install";
import { cleanVapidKey, decodeBase64Url, isValidVapidPublicKey } from "@/lib/vapid";

/**
 * 開啟推播的共用流程（個人設定 + 「記得開啟提醒」跳窗 + 安裝教學共用）。
 *
 * 2026-12-15 Wei 先回報「按開啟推播轉超久、完全沒反應」，修完逾時與
 * 白話錯誤（569ed79）後又回報「我通知還是開啟不了」。這次稽核找到
 * 幾個程式面可證明的問題，一併修掉：
 *
 * 1. 【使用者手勢遺失】舊流程先 await 讀 /push/config（網路請求），
 *    才呼叫 Notification.requestPermission()。Safari（尤其 iOS 主畫面
 *    App）要求權限詢問必須直接來自使用者點擊，先等網路會讓詢問視窗
 *    不跳出或直接被拒——按了就像沒反應。現在順序改成：同步檢查 →
 *    立刻要權限 → 才讀伺服器設定 → 訂閱。呼叫端在 onClick 裡必須
 *    直接呼叫這個函式，中間不能先 await 任何東西。
 * 2. 【App 內建瀏覽器】從 LINE／Instagram／Facebook／Threads 點進來時
 *    根本沒有 PushManager，舊訊息只說「改用 Chrome」，沒講要先用
 *    外部瀏覽器開啟。現在先辨識內建瀏覽器並給正確下一步。
 * 3. 【舊訂閱誤用】這台裝置若留著舊 VAPID 金鑰的訂閱、且瀏覽器沒回報
 *    applicationServerKey，舊流程會直接沿用：畫面說已開啟，伺服器卻
 *    永遠送不到。現在金鑰對不上或查不到就先退訂再重新訂閱；
 *    subscribe 丟 InvalidStateError（金鑰衝突）時也自動退訂重試一次。
 * 4. 【錯誤訊息丟失代碼】伺服器錯誤（ApiRequestError）以前只顯示中文
 *    訊息本體，錯誤代碼與提示被丟掉，截圖回報時查不到是哪一步。
 *    現在代碼與提示一起顯示。
 *
 * 每一步仍都有逾時與白話中文錯誤，絕不無限轉圈、絕不靜默失敗。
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

/**
 * LINE／Instagram／Facebook／Threads 等 App 的內建瀏覽器沒有推播 API，
 * 在裡面按開啟永遠不會成功，必須先用 Safari／Chrome 開啟。
 */
export function isInAppBrowser(userAgent: string): boolean {
  return /FBAN|FBAV|FB_IAB|Instagram|Line\/|MicroMessenger|Twitter|Snapchat|TikTok|musical_ly|Barcelona|; wv\)|WebView/i.test(userAgent);
}

export const IN_APP_BROWSER_MESSAGE =
  "你現在是在 App 的內建瀏覽器裡（例如 LINE、Instagram、Facebook、Threads），這裡沒辦法開啟通知。請點右上角／右下角的「⋯」或分享按鈕，選「在 Safari／Chrome 開啟」，再到個人設定 → 安全與通知開啟。";

/** Wei 2026-12-15：通知主要是給手機用，他用 Android。提示要直接講 Android 做法，不要只講 Safari。 */
export function isAndroid(userAgent: string): boolean {
  return /Android/i.test(userAgent);
}

/**
 * Samsung Internet（Wei 手機截圖就是 Samsung Browser，2026-12-16）。
 * 它支援 Web Push，但網站通知設定在它自己的選單裡，跟 Chrome 是
 * 兩套互不相通的儲存：叫他去 Chrome 改，回到 Samsung 還是被擋，
 * 就會變成「通知還是開啟不了」。教學必須照他正在用的瀏覽器講。
 */
export function isSamsungInternet(userAgent: string): boolean {
  return /SamsungBrowser\//i.test(userAgent);
}

export function inAppBrowserMessage(userAgent: string): string {
  if (isAndroid(userAgent)) {
    return "你現在是在 App 的內建瀏覽器裡（例如 LINE、Instagram、Facebook、Threads），這裡沒辦法開啟通知。請點右上角「⋯」，選「在 Chrome 開啟」（或複製連結貼到 Chrome），再到個人設定 → 安全與通知按「開啟通知」。";
  }
  return IN_APP_BROWSER_MESSAGE;
}

export function deniedPermissionMessage(userAgent: string, standalone = false): string {
  // PWA（主畫面圖示開啟）沒有瀏覽器選單和網址列，叫學生去瀏覽器設定
  // 根本找不到；要講 App 的路徑：長按圖示 → 應用程式資訊 → 通知。
  // Wei 2026-12-16 用 PWA、以前可以開，教學卻只講瀏覽器。
  if (standalone && isAndroid(userAgent)) {
    return "這支 App 的通知權限之前被拒絕了，所以按了也不會跳出詢問視窗。請回到主畫面，長按 StudyNova 圖示 →「應用程式資訊」（或手機「設定」→「應用程式」→「StudyNova」）→「通知」改成允許，再回來按「開啟通知」。";
  }
  if (isSamsungInternet(userAgent)) {
    return "這台手機的 Samsung Internet 之前拒絕了通知權限，所以按了也不會跳出詢問視窗（去 Chrome 改沒有用，兩個瀏覽器分開算）。請在 Samsung Internet 右下角點「☰」→「設定」→「網站與下載」→「通知」，把 StudyNova 從封鎖改成允許；另外到手機「設定」→「應用程式」→「Samsung Internet」→「通知」確認是開啟的，再回來按「開啟通知」。";
  }
  if (isAndroid(userAgent)) {
    return "這台 Android 手機之前拒絕了通知權限，所以按了也不會跳出詢問視窗。請用 Chrome 開啟 StudyNova，點網址列左邊的圖示 →「權限」→「通知」改成「允許」；找不到的話，到 Chrome 右上角「⋮」→「設定」→「網站設定」→「通知」，把 StudyNova 改成允許；另外到手機「設定」→「應用程式」→「Chrome」→「通知」確認是開啟的，再回來按「開啟通知」。";
  }
  return "這台裝置之前拒絕了通知權限，所以按了也不會跳出詢問視窗。請到瀏覽器（或手機）設定裡，把 StudyNova 的通知改成「允許」，再回來按一次。";
}

/**
 * 按了開啟、權限卻停在 default（詢問視窗被關掉，或瀏覽器用安靜方式
 * 擋下詢問）。以前只說「再按一次」，但安靜擋下時按幾次都不會跳窗，
 * 學生就卡死在「開啟不了」。這裡直接給網站設定路徑。
 */
export function permissionNotGrantedMessage(userAgent: string, standalone = false): string {
  if (standalone && isAndroid(userAgent)) {
    return "還沒允許通知，詢問視窗可能被擋下了。請回到主畫面，長按 StudyNova 圖示 →「應用程式資訊」→「通知」確認允許（或手機「設定」→「應用程式」→「StudyNova」→「通知」），再回來按「開啟通知」。";
  }
  if (isSamsungInternet(userAgent)) {
    return "還沒允許通知，而且詢問視窗可能被 Samsung Internet 擋下了，再按一次也不會跳出來。請在 Samsung Internet 右下角點「☰」→「設定」→「網站與下載」→「通知」，確認通知是開啟、StudyNova 不在封鎖名單；再到手機「設定」→「應用程式」→「Samsung Internet」→「通知」確認開啟，然後回來按「開啟通知」。";
  }
  if (isAndroid(userAgent)) {
    return "還沒允許通知，而且詢問視窗可能被 Chrome 安靜擋下了，再按一次也不會跳出來。請點網址列左邊的圖示 →「權限」→「通知」改成「允許」（或到 Chrome「⋮」→「設定」→「網站設定」→「通知」把 StudyNova 改成允許），再到手機「設定」→「應用程式」→「Chrome」→「通知」確認開啟，然後回來按「開啟通知」。";
  }
  return "通知還沒允許。請在跳出的視窗按「允許」；視窗一直沒跳出來的話，到瀏覽器設定把 StudyNova 的通知改成「允許」再回來按開啟。";
}

/** 把瀏覽器／伺服器丟出的錯誤翻成白話中文；伺服器錯誤保留代碼與提示。 */
export function describePushError(err: unknown): string {
  if (err instanceof PushEnableError) return err.message;
  // ApiRequestError（src/lib/api.ts）：有 code / hint / display。
  // 以前只回傳中文 message 本體，錯誤代碼被丟掉，截圖也查不到是哪一步。
  const apiErr = err as { code?: unknown; hint?: unknown; display?: unknown } | null;
  if (err instanceof Error && typeof apiErr?.code === "string" && apiErr.code) {
    if (typeof apiErr.display === "string" && apiErr.display) return apiErr.display;
    const hint = typeof apiErr.hint === "string" && apiErr.hint ? `；${apiErr.hint}` : "";
    return `${err.message}（${apiErr.code}）${hint}`;
  }
  const name = err instanceof Error ? err.name : "";
  const message = err instanceof Error ? err.message : "";
  if (/[一-鿿]/.test(message)) return message;
  if (name === "NotAllowedError") return deniedPermissionMessage(typeof navigator !== "undefined" ? navigator.userAgent : "");
  if (name === "AbortError") {
    const ua = typeof navigator !== "undefined" ? navigator.userAgent : "";
    if (isSamsungInternet(ua)) return "Samsung Internet 連不上推播服務，開啟失敗（已經自動重試一次）。請確認網路正常，到手機「設定」→「應用程式」→「Samsung Internet」→「通知」確認開啟，稍等一下再按一次；一直失敗的話，把網站從主畫面移除、重新加入後再試。";
    return "瀏覽器連不上推播服務，開啟失敗（已經自動重試一次）。請確認網路正常、稍等一下再試；一直失敗的話，重新整理頁面或把網站重新加入主畫面再試。";
  }
  if (name === "InvalidStateError") return "這台裝置的舊推播訂閱和現在的設定對不上。請重新整理頁面再按一次；還是不行的話，把網站從主畫面移除、重新加入後再開啟。";
  if (name === "NotSupportedError") return "這個瀏覽器不支援推播通知。請改用最新版 Chrome，或在 iPhone／iPad 上先把網站加入主畫面、再從主畫面圖示開啟。";
  // fetch 的 TypeError 是網路問題，不是瀏覽器不支援（舊版誤判）。
  if (name === "TypeError" && /fetch|network|load failed/i.test(message)) {
    return "網路連不上伺服器，開啟失敗。請確認網路正常，重新整理頁面後再按一次。";
  }
  if (name === "TypeError") return "這個瀏覽器不支援推播通知。請改用最新版 Chrome，或在 iPhone／iPad 上先把網站加入主畫面、再從主畫面圖示開啟。";
  return "開啟通知失敗，請重新整理頁面後再試一次。一直失敗的話，把這段訊息截圖給管理員。";
}

export function vapidKeyToUint8Array(base64String: string): Uint8Array<ArrayBuffer> {
  const bytes = decodeBase64Url(cleanVapidKey(base64String));
  // VAPID 公鑰是未壓縮的 P-256 點：65 bytes、第一個 byte 是 0x04。
  if (!bytes || bytes.length !== 65 || bytes[0] !== 0x04) {
    throw new PushEnableError("伺服器的推播金鑰格式不正確，請通知管理員檢查 VAPID 設定。");
  }
  // 直接傳 Uint8Array（BufferSource），不要傳底層 ArrayBuffer：
  // 部分 Android 瀏覽器（Samsung Internet 等）對 ArrayBuffer 形式
  // 的 applicationServerKey 接受度較差，Uint8Array 是最相容的寫法。
  return new Uint8Array(bytes);
}

function sameBytes(left: Uint8Array, right: Uint8Array): boolean {
  return left.length === right.length && left.every((value, index) => value === right[index]);
}

export type PushConfig = { configured: boolean; publicKey: string; subscriptions?: number };
export type PushSubscriptionJson = { endpoint: string; keys: { p256dh: string; auth: string } };

function assertConfigUsable(config: PushConfig): Uint8Array<ArrayBuffer> {
  if (!config.configured || !cleanVapidKey(config.publicKey)) {
    throw new PushEnableError("伺服器推播設定還沒完成（VAPID 金鑰未設定或格式錯誤），現在還不能開啟通知，請通知管理員。");
  }
  if (!isValidVapidPublicKey(config.publicKey)) {
    throw new PushEnableError("伺服器的推播金鑰格式不正確，請通知管理員檢查 VAPID 設定。");
  }
  return vapidKeyToUint8Array(config.publicKey);
}

/**
 * 這台裝置本機的訂閱狀態（不是帳號在別台裝置的訂閱數）。
 * true = 本機已有訂閱；false = 確定沒有；null = 查不到，不要用猜的。
 */
export async function getThisDevicePushSubscribed(): Promise<boolean | null> {
  try {
    if (!("serviceWorker" in navigator) || !("PushManager" in window)) return null;
    const registration = await withTimeout(
      navigator.serviceWorker.getRegistration("/"),
      5_000,
      "讀取通知狀態太久了",
    );
    if (!registration) return false;
    const subscription = await withTimeout(
      registration.pushManager.getSubscription(),
      5_000,
      "讀取通知狀態太久了",
    );
    return Boolean(subscription);
  } catch {
    return null;
  }
}

export async function enablePushNotifications(options: {
  /** 點擊前已讀好的設定（可為 null）；只用來在要權限前先擋下明顯錯誤。 */
  cachedConfig?: PushConfig | null;
  /** 要到權限後才讀的最新設定，避免先等網路遺失使用者手勢。 */
  loadConfig: () => Promise<PushConfig>;
  saveSubscription: (subscription: PushSubscriptionJson) => Promise<unknown>;
  onStep?: (step: string) => void;
}): Promise<void> {
  const step = options.onStep ?? (() => undefined);

  // ---- 以下到 requestPermission 之前全部同步執行，不 await 任何東西 ----
  // Safari 要求權限詢問直接來自使用者點擊；先等網路請求會讓詢問視窗
  // 不跳出。呼叫端也必須在 onClick 裡直接呼叫本函式。
  if (isInAppBrowser(navigator.userAgent)) {
    throw new PushEnableError(inAppBrowserMessage(navigator.userAgent));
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
    throw new PushEnableError(deniedPermissionMessage(navigator.userAgent, isStandaloneDisplay()));
  }
  // 已知伺服器沒設定好就不要先跟學生要權限、要完才說開不了。
  if (options.cachedConfig) assertConfigUsable(options.cachedConfig);

  if (Notification.permission !== "granted") {
    step("請在跳出的視窗按「允許」…");
    const permission = await withTimeout(
      Notification.requestPermission(),
      30_000,
      "等不到通知權限視窗：可能被瀏覽器擋下了。請看網址列旁邊有沒有鈴鐺／通知圖示，點它改成「允許」；或到瀏覽器設定開啟 StudyNova 的通知，再回來按一次。",
    );
    if (permission === "denied") {
      throw new PushEnableError(`你拒絕了通知權限。${deniedPermissionMessage(navigator.userAgent, isStandaloneDisplay())}`);
    }
    if (permission !== "granted") {
      // default：視窗被關掉或被瀏覽器安靜擋下。只說再按一次會卡死，
      // 直接給這個瀏覽器的網站通知設定路徑。
      throw new PushEnableError(permissionNotGrantedMessage(navigator.userAgent, isStandaloneDisplay()));
    }
  }

  // ---- 權限到手後才讀伺服器設定（網路等待不會再影響權限詢問） ----
  step("正在讀取通知設定…");
  const config = await withTimeout(
    options.loadConfig(),
    10_000,
    "讀取通知設定太久了。請確認網路正常，重新整理頁面再按一次。",
  );
  const applicationServerKey = assertConfigUsable(config);

  // 不要只等 serviceWorker.ready：註冊被延到 idle 時它永遠不回。
  // 按下按鈕就主動註冊，並等它真的啟用，逾時就講清楚。
  step("正在準備通知服務…");
  const registration = await withTimeout(
    navigator.serviceWorker.register("/sw.js", { scope: "/", updateViaCache: "none" }),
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

  step("正在訂閱這台裝置…");
  const subscribe = () => withTimeout(
    registration.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey }),
    15_000,
    "訂閱通知太久了，可能是網路或瀏覽器的推播服務暫時連不上。請確認網路正常，稍等一下再按一次。",
  );
  let existing = await withTimeout(
    registration.pushManager.getSubscription(),
    8_000,
    "讀取這台裝置的通知訂閱太久了。請重新整理頁面再按一次。",
  );
  if (existing) {
    const existingKey = existing.options.applicationServerKey;
    // 只有「證明金鑰對不上」才退訂重訂。瀏覽器沒回報金鑰（Samsung
    // Internet PWA 常見）不代表訂閱壞掉：以前能用的訂閱被我們主動
    // 退掉、重新訂閱又失敗，就變成「以前可以、現在開不了」
    // （Wei 2026-12-16 PWA 回歸）。查不到金鑰就沿用既有訂閱，
    // 存回伺服器即可。
    if (existingKey && !sameBytes(new Uint8Array(existingKey), new Uint8Array(applicationServerKey))) {
      await withTimeout(existing.unsubscribe(), 8_000, "清除舊的通知訂閱太久了。請重新整理頁面再按一次。").catch(() => undefined);
      existing = null;
    }
  }
  let subscription = existing;
  if (!subscription) {
    try {
      subscription = await subscribe();
    } catch (err) {
      // InvalidStateError：既有訂閱綁著不同金鑰，退掉舊的再訂一次。
      // AbortError：推播服務註冊失敗（Android/Samsung Internet 常見），
      // 多半是暫時性的：清掉殘留訂閱、更新 service worker 後自動
      // 重試一次，不要第一次失敗就叫學生自己想辦法。
      const name = err instanceof Error ? err.name : "";
      if (name !== "InvalidStateError" && name !== "AbortError") throw err;
      step("訂閱沒有成功，正在自動重試一次…");
      const stale = await registration.pushManager.getSubscription().catch(() => null);
      if (stale) await withTimeout(stale.unsubscribe(), 8_000, "清除舊的通知訂閱太久了。請重新整理頁面再按一次。").catch(() => undefined);
      await withTimeout(registration.update(), 8_000, "更新通知服務太久了。請重新整理頁面再按一次。").catch(() => undefined);
      subscription = await subscribe();
    }
  }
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
