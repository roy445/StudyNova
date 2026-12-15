/**
 * 「記得開啟提醒」跳窗的顯示判斷（純函式，可測）。
 *
 * Wei 2026-12-15：「現在請加入一個跳窗提示，說記得開啟提醒。」
 * 原本只有新註冊帳號會在 10 秒後看到四階段詢問視窗，既有學生永遠看不到；
 * 這裡改成：已登入、這台裝置還沒開啟推播的學生都會看到，但按「稍後提醒」
 * 後 7 天內不再出現，不會每次進站都煩人。
 *
 * 判斷原則（誠實、不誤導）：
 * - 考試中、已在個人設定頁：不跳。
 * - 伺服器推播沒設定好（configured=false）或讀不到設定：不跳，
 *   學生按了也開不了，問題在管理員那邊，個人設定卡片會講清楚。
 * - 權限已被拒絕（denied）：跳「去設定改允許」的說明版，
 *   稍後提醒間隔拉長到 30 天，不一直催一件他要去系統設定才能做的事。
 * - iPhone／iPad 未加入主畫面、App 內建瀏覽器：跳對應的教學版，
 *   不要給一顆按了必失敗的「開啟通知」按鈕假裝可以開。
 * - 這台裝置已訂閱：不跳（用本機訂閱狀態判斷，不是看帳號在別台裝置
 *   有沒有訂閱——舊版個人設定就是這樣誤報「已開啟」的）。
 */

export type NotificationReminderVariant =
  | "enable"
  | "denied"
  | "ios-home-screen"
  | "in-app-browser"
  | "none";

export const NOTIFICATION_REMINDER_SNOOZE_KEY = "sn-notification-reminder-snooze-until";
export const NOTIFICATION_REMINDER_SNOOZE_DAYS = 7;
export const NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS = 30;

export type NotificationReminderInput = {
  /** Notification.permission；瀏覽器沒有 Notification API 時傳 "unsupported"。 */
  permission: "granted" | "denied" | "default" | "unsupported";
  /** 這台裝置本機有沒有推播訂閱；null = 查不到（不要用猜的催人）。 */
  thisDeviceSubscribed: boolean | null;
  /** 伺服器 VAPID 是否設定正確；null = 還沒讀到／讀取失敗。 */
  configured: boolean | null;
  inAppBrowser: boolean;
  appleMobile: boolean;
  standalone: boolean;
  snoozeUntil: number | null;
  now: number;
  examMode: boolean;
  pathname: string;
};

export function decideNotificationReminder(
  input: NotificationReminderInput,
): { show: boolean; variant: NotificationReminderVariant; reason: string } {
  const none = (reason: string) => ({ show: false, variant: "none" as const, reason });
  if (input.examMode) return none("exam-mode");
  if (input.pathname === "/profile" || input.pathname.startsWith("/profile/")) return none("already-on-profile");
  if (input.snoozeUntil !== null && input.snoozeUntil > input.now) return none("snoozed");
  if (input.configured !== true) return none("server-not-configured");
  if (input.inAppBrowser) return { show: true, variant: "in-app-browser", reason: "in-app-browser" };
  if (input.appleMobile && !input.standalone) return { show: true, variant: "ios-home-screen", reason: "ios-not-standalone" };
  if (input.permission === "unsupported") return none("unsupported-browser");
  if (input.permission === "denied") return { show: true, variant: "denied", reason: "permission-denied" };
  if (input.permission === "granted") {
    if (input.thisDeviceSubscribed === true) return none("already-subscribed");
    if (input.thisDeviceSubscribed === null) return none("subscription-unknown");
    return { show: true, variant: "enable", reason: "granted-but-not-subscribed" };
  }
  return { show: true, variant: "enable", reason: "permission-default" };
}

/** 按「稍後提醒」後下次可以再出現的時間；denied 版間隔較長。 */
export function notificationReminderSnoozeUntil(
  variant: NotificationReminderVariant,
  now: number,
): number {
  const days = variant === "denied"
    ? NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS
    : NOTIFICATION_REMINDER_SNOOZE_DAYS;
  return now + days * 24 * 60 * 60 * 1000;
}

export function parseNotificationReminderSnooze(raw: string | null): number | null {
  if (!raw) return null;
  const value = Number(raw);
  return Number.isFinite(value) && value > 0 ? value : null;
}
