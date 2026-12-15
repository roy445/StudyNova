import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import {
  decideNotificationReminder,
  notificationReminderSnoozeUntil,
  parseNotificationReminderSnooze,
  NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS,
  NOTIFICATION_REMINDER_SNOOZE_DAYS,
  type NotificationReminderInput,
} from "@/lib/notification-reminder";

const popup = readFileSync("src/components/NotificationReminderPopup.tsx", "utf8");
const shell = readFileSync("src/components/AppShell.tsx", "utf8");

const base: NotificationReminderInput = {
  permission: "default",
  thisDeviceSubscribed: false,
  configured: true,
  inAppBrowser: false,
  appleMobile: false,
  standalone: false,
  snoozeUntil: null,
  now: 1_000_000,
  examMode: false,
  pathname: "/dashboard",
};

describe("記得開啟提醒 popup decision", () => {
  it("shows the enable variant to a logged-in student who has not enabled push", () => {
    expect(decideNotificationReminder(base)).toMatchObject({ show: true, variant: "enable" });
    expect(decideNotificationReminder({ ...base, permission: "granted", thisDeviceSubscribed: false }))
      .toMatchObject({ show: true, variant: "enable" });
  });

  it("never shows during an exam or on the profile page", () => {
    expect(decideNotificationReminder({ ...base, examMode: true }).show).toBe(false);
    expect(decideNotificationReminder({ ...base, pathname: "/profile" }).show).toBe(false);
  });

  it("respects the snooze window and shows again after it expires", () => {
    const until = notificationReminderSnoozeUntil("enable", base.now);
    expect(until - base.now).toBe(NOTIFICATION_REMINDER_SNOOZE_DAYS * 24 * 60 * 60 * 1000);
    expect(decideNotificationReminder({ ...base, snoozeUntil: until }).show).toBe(false);
    expect(decideNotificationReminder({ ...base, snoozeUntil: until, now: until + 1 }).show).toBe(true);
  });

  it("denied permission gets the settings-guidance variant with a longer snooze", () => {
    expect(decideNotificationReminder({ ...base, permission: "denied" }))
      .toMatchObject({ show: true, variant: "denied" });
    const until = notificationReminderSnoozeUntil("denied", base.now);
    expect(until - base.now).toBe(NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS * 24 * 60 * 60 * 1000);
    expect(NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS).toBeGreaterThan(NOTIFICATION_REMINDER_SNOOZE_DAYS);
  });

  it("iOS non-standalone and in-app browsers get guidance, not a doomed enable button", () => {
    expect(decideNotificationReminder({ ...base, appleMobile: true, standalone: false }))
      .toMatchObject({ show: true, variant: "ios-home-screen" });
    expect(decideNotificationReminder({ ...base, appleMobile: true, standalone: true }))
      .toMatchObject({ show: true, variant: "enable" });
    expect(decideNotificationReminder({ ...base, inAppBrowser: true, permission: "unsupported" }))
      .toMatchObject({ show: true, variant: "in-app-browser" });
  });

  it("does not nag when already subscribed, unsupported, or the server is not configured", () => {
    expect(decideNotificationReminder({ ...base, permission: "granted", thisDeviceSubscribed: true }).show).toBe(false);
    expect(decideNotificationReminder({ ...base, permission: "granted", thisDeviceSubscribed: null }).show).toBe(false);
    expect(decideNotificationReminder({ ...base, permission: "unsupported" }).show).toBe(false);
    // 伺服器沒設定好是管理員的問題，不要催學生按一顆開不了的按鈕。
    expect(decideNotificationReminder({ ...base, configured: false }).show).toBe(false);
    expect(decideNotificationReminder({ ...base, configured: null }).show).toBe(false);
  });

  it("parses snooze values defensively", () => {
    expect(parseNotificationReminderSnooze("12345")).toBe(12345);
    expect(parseNotificationReminderSnooze(null)).toBeNull();
    expect(parseNotificationReminderSnooze("abc")).toBeNull();
    expect(parseNotificationReminderSnooze("-1")).toBeNull();
  });

  it("popup uses the site palette, snooze copy, profile link and inline errors", () => {
    expect(popup).toContain("記得開啟提醒");
    expect(popup).toContain("稍後提醒");
    expect(popup).toContain("/profile?tab=security");
    expect(popup).toContain('role="alert"');
    expect(popup).toContain("#D9F2EE");
    expect(popup).toContain("#0B3D36");
    expect(popup).toContain("#FEF3C7");
    // 考試中不出現：AppShell 把 examMode 傳進來，元件 render 前擋下。
    expect(shell).toContain("<NotificationReminderPopup");
    expect(shell).toContain("examMode={examMode}");
    expect(popup).toContain("if (variant === \"none\" || examMode || suppressed) return null;");
    // 舊四階段詢問視窗已移除，不再有 emoji 情緒勒索流程。
    expect(shell).not.toContain("notificationPromptStage");
  });
});
