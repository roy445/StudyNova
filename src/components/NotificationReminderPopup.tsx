"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { Button } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { apiGet, apiPost } from "@/lib/api";
import {
  describePushError,
  enablePushNotifications,
  getThisDevicePushSubscribed,
  deniedPermissionMessage,
  inAppBrowserMessage,
  isAndroid,
  isInAppBrowser,
  type PushConfig,
} from "@/lib/push-enable";
import { isAppleMobile, isStandaloneDisplay } from "@/lib/pwa-install";
import {
  decideNotificationReminder,
  NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS,
  NOTIFICATION_REMINDER_SNOOZE_DAYS,
  NOTIFICATION_REMINDER_SNOOZE_KEY,
  notificationReminderSnoozeUntil,
  parseNotificationReminderSnooze,
  type NotificationReminderVariant,
} from "@/lib/notification-reminder";

/**
 * 「記得開啟提醒」跳窗（Wei 2026-12-15）。
 *
 * 已登入、這台裝置還沒開啟推播的學生，進站幾秒後會看到一次；
 * 按「稍後提醒」或關閉後 7 天內不再出現（權限被拒絕的說明版 30 天）。
 * 考試中不出現（AppShell 傳 examMode 進來擋），個人設定頁不出現，
 * 伺服器推播沒設定好時也不出現——學生按了也開不了，不要催錯人。
 *
 * 配色用站內既有 token：薄荷底 #D9F2EE、深綠 #0B3D36、琥珀 #B45309/#FEF3C7。
 */
export default function NotificationReminderPopup({
  examMode,
  pathname,
  suppressed = false,
}: {
  examMode: boolean;
  pathname: string;
  /** 使用規章／安裝教學等其他視窗開著時先不要疊上來。 */
  suppressed?: boolean;
}) {
  const [variant, setVariant] = useState<NotificationReminderVariant>("none");
  const [step, setStep] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [done, setDone] = useState(false);
  const [copied, setCopied] = useState(false);
  const configRef = useRef<PushConfig | null>(null);
  const checkedRef = useRef(false);

  useEffect(() => {
    if (checkedRef.current || examMode || suppressed) return;
    checkedRef.current = true;
    let cancelled = false;
    // 新註冊帳號早一點提醒（舊四階段視窗的位置），既有學生等久一點，
    // 不要一進站就被跳窗擋住。
    const isNewAccount = sessionStorage.getItem("sn-new-account-notification-pending") === "1";
    const delay = isNewAccount ? 3_500 : 6_000;
    const timer = window.setTimeout(() => {
      void (async () => {
        try {
          sessionStorage.removeItem("sn-new-account-notification-pending");
          let snoozeUntil: number | null = null;
          try {
            snoozeUntil = parseNotificationReminderSnooze(localStorage.getItem(NOTIFICATION_REMINDER_SNOOZE_KEY));
          } catch { /* private mode：當作沒延後過 */ }
          const config = await apiGet<PushConfig>("/push/config").catch(() => null);
          if (cancelled) return;
          configRef.current = config;
          const permission = "Notification" in window ? Notification.permission : "unsupported";
          const subscribed = permission === "granted" ? await getThisDevicePushSubscribed() : false;
          if (cancelled) return;
          const decision = decideNotificationReminder({
            permission,
            thisDeviceSubscribed: subscribed,
            configured: config ? config.configured : null,
            inAppBrowser: isInAppBrowser(navigator.userAgent),
            appleMobile: isAppleMobile(navigator.userAgent),
            standalone: isStandaloneDisplay(),
            snoozeUntil,
            now: Date.now(),
            examMode: false, // 考試中上面已擋；顯示前 render 再擋一次
            pathname,
          });
          if (decision.show) setVariant(decision.variant);
        } catch {
          // 提醒跳窗讀不到狀態就安靜不出現，不要影響學習。
        }
      })();
    }, delay);
    return () => { cancelled = true; window.clearTimeout(timer); };
    // 只在進站時檢查一次；examMode/suppressed 變化由 render 擋顯示。
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  if (variant === "none" || examMode || suppressed) return null;

  const snoozeDays = variant === "denied"
    ? NOTIFICATION_REMINDER_DENIED_SNOOZE_DAYS
    : NOTIFICATION_REMINDER_SNOOZE_DAYS;

  function snooze() {
    try {
      localStorage.setItem(
        NOTIFICATION_REMINDER_SNOOZE_KEY,
        String(notificationReminderSnoozeUntil(variant, Date.now())),
      );
    } catch { /* private mode：關掉就好 */ }
    setVariant("none");
  }

  function enable() {
    // 必須在點擊當下直接呼叫：Safari 要求權限詢問來自使用者手勢，
    // 先 await 網路請求會讓詢問視窗不跳出（見 lib/push-enable）。
    setError(null);
    setStep("正在開啟通知…");
    enablePushNotifications({
      cachedConfig: configRef.current,
      loadConfig: () => apiGet<PushConfig>("/push/config", { fresh: true }),
      saveSubscription: (subscription) => apiPost("/push/subscribe", subscription),
      onStep: setStep,
    }).then(() => {
      try { localStorage.removeItem(NOTIFICATION_REMINDER_SNOOZE_KEY); } catch { /* ignore */ }
      setStep(null);
      setDone(true);
      window.dispatchEvent(new Event("studynova:sync"));
      window.setTimeout(() => setVariant("none"), 1_800);
    }).catch((err: unknown) => {
      setStep(null);
      setError(describePushError(err));
      // 權限剛被拒絕：切到說明版，告訴他去哪裡改，不要一直給同一顆按鈕。
      if ("Notification" in window && Notification.permission === "denied") setVariant("denied");
    });
  }

  async function copyLink() {
    try {
      await navigator.clipboard.writeText(window.location.origin);
      setCopied(true);
    } catch {
      setError(`複製失敗，請手動複製網址：${window.location.origin}`);
    }
  }

  const title = done
    ? "通知已開啟"
    : variant === "denied"
      ? "通知被擋下了"
      : variant === "ios-home-screen"
        ? "先把 StudyNova 加入主畫面"
        : variant === "in-app-browser"
          ? "請用瀏覽器開啟 StudyNova"
          : "記得開啟提醒";

  return (
    <div
      className="fixed inset-0 z-[140] flex items-end justify-center bg-[#0B3D36]/45 p-3 sm:items-center sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-label={title}
    >
      <div className="anim-pop w-full max-w-md overflow-hidden rounded-[24px] border-2 border-[#0B3D36] bg-white shadow-[0_4px_0_#0B3D36,0_16px_40px_rgba(11,61,54,0.25)]">
        <div className="flex items-start gap-3 bg-[#D9F2EE] px-5 pb-4 pt-5">
          <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border-2 border-[#0B3D36] bg-[#0E9F8A] text-white shadow-[0_3px_0_#0B3D36]">
            <SymbolIcon name="bell" size={24} />
          </span>
          <div className="min-w-0 flex-1">
            <span className="inline-flex rounded-full border border-[#B45309]/40 bg-[#FEF3C7] px-2.5 py-0.5 text-[11px] font-black tracking-wide text-[#B45309]">
              記得開啟提醒
            </span>
            <h2 className="mt-1.5 text-lg font-black leading-snug text-[#0B3D36]">{title}</h2>
          </div>
          <button
            type="button"
            onClick={snooze}
            aria-label={`關閉，${snoozeDays} 天後再提醒`}
            className="focus-ring min-h-10 shrink-0 rounded-full border-[1.5px] border-[#0B3D36]/25 bg-white px-3 py-2 text-xs font-bold text-[#0B3D36] hover:bg-[#F4FAF9]"
          >
            ✕
          </button>
        </div>

        <div className="space-y-4 px-5 py-4 text-sm leading-7 text-[#334155]">
          {done && <p className="font-bold text-[#0B7A6B]">✅ 這台裝置已開啟通知，公告、簽到與學習提醒會即時通知你。</p>}

          {!done && variant === "enable" && (
            <p>開啟通知後，公告、簽到提醒與重要學習訊息會即時通知你，不用一直回來刷頁面。之後想關，隨時可以到個人設定調整。</p>
          )}
          {!done && variant === "denied" && (
            <>
              <p>{deniedPermissionMessage(typeof navigator !== "undefined" ? navigator.userAgent : "", isStandaloneDisplay())}</p>
              <p className="rounded-xl bg-[#FEF3C7] px-3 py-2 text-[13px] font-bold leading-6 text-[#B45309]">
                改好之後，到「個人設定 → 安全與通知」按「開啟通知」就完成了。
              </p>
            </>
          )}
          {!done && variant === "ios-home-screen" && (
            <>
              <p>iPhone／iPad 要先把 StudyNova 加入主畫面，才能開啟通知：</p>
              <ol className="list-decimal space-y-1 pl-5 font-bold text-[#0B3D36]">
                <li>在 Safari 點「分享」按鈕</li>
                <li>選「加入主畫面」→「加入」</li>
                <li>點主畫面上的 StudyNova 圖示進來，再開啟通知</li>
              </ol>
            </>
          )}
          {!done && variant === "in-app-browser" && (
            <p>{inAppBrowserMessage(typeof navigator !== "undefined" ? navigator.userAgent : "")}</p>
          )}

          {error && (
            <p role="alert" className="rounded-xl border-2 border-[#e5484d] bg-white p-3 text-sm font-bold leading-6 text-[#7a2e25]">
              {error}
            </p>
          )}

          {!done && (
            <div className="space-y-2">
              {variant === "enable" && (
                <Button size="lg" full className="!bg-[#0B3D36]" loading={step !== null} onClick={enable}>
                  {step ?? "開啟通知"}
                </Button>
              )}
              {variant === "in-app-browser" && (
                <Button size="lg" full className="!bg-[#0B3D36]" onClick={() => void copyLink()}>
                  {copied ? "已複製連結" : isAndroid(typeof navigator !== "undefined" ? navigator.userAgent : "") ? "複製連結，貼到 Chrome 開啟" : "複製連結，用瀏覽器開啟"}
                </Button>
              )}
              {(variant === "denied" || variant === "ios-home-screen") && (
                <Link
                  href="/profile?tab=security"
                  onClick={() => setVariant("none")}
                  className="focus-ring flex min-h-[52px] w-full items-center justify-center rounded-full border-2 border-[#1e293b] bg-[#0B3D36] px-6 text-base font-extrabold text-white shadow-[0_4px_0_#1e293b] transition-all hover:bg-[#0B7A6B] active:translate-y-[2px] active:shadow-none"
                >
                  前往個人設定 → 安全與通知
                </Link>
              )}
              <div className="flex items-center justify-between gap-2 pt-1">
                <button
                  type="button"
                  onClick={snooze}
                  className="focus-ring min-h-11 rounded-full px-3 text-sm font-bold text-[#64748b] hover:bg-[#F4FAF9] hover:text-[#0B3D36]"
                >
                  稍後提醒（{snoozeDays} 天後再提醒）
                </button>
                {variant === "enable" && (
                  <Link
                    href="/profile?tab=security"
                    onClick={() => setVariant("none")}
                    className="focus-ring flex min-h-11 items-center rounded-full px-3 text-sm font-bold text-[#0B7A6B] hover:bg-[#F4FAF9]"
                  >
                    到個人設定開啟
                  </Link>
                )}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
