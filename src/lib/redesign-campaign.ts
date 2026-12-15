/* 大改版全員信（redesign_announcement）純邏輯：體驗連結解析、成效定義、CSV。
   不碰 DB，方便單元測試；DB 操作在 src/server/mailing-campaign.ts。 */

export const REDESIGN_SCENARIO = "redesign_announcement";
export const EXPERIENCE_CLAIM_DAYS = 30;
export const DEFAULT_TRACKING_WINDOW_DAYS = 30;

export type ParsedExperienceInput =
  | { ok: true; code: string; source: "link" | "code" }
  | { ok: false; error: string };

const CODE_RE = /^[A-Z0-9][A-Z0-9-]{2,39}$/;

/**
 * 解析 Wei 自己產生的會員體驗連結或兌換碼。
 * 接受：完整連結（…/profile?tab=pro&coupon=SN-PRO-XXXX）、相對路徑、
 * 或直接貼兌換碼。只接受 StudyNova 自己的 coupon 連結格式——外部網址、
 * 沒有 coupon 參數的連結一律拒絕，避免把不明連結寄給全部註冊者。
 * 這裡不產生任何代碼：代碼必須是 Wei 在後台產生、DB 裡真的存在的那一組
 * （存在與否由 server 端查 coupons 表驗證）。
 */
export function parseExperienceInput(raw: string): ParsedExperienceInput {
  const value = (raw ?? "").trim();
  if (!value) return { ok: false, error: "請貼上你產生的會員體驗連結（或兌換碼），沒有連結不能寄這封信。" };
  if (/^https?:\/\//i.test(value) || value.startsWith("/")) {
    let url: URL;
    try {
      url = new URL(value, "https://study-nova-psi.vercel.app");
    } catch {
      return { ok: false, error: "體驗連結格式看不懂，請貼上完整的連結。" };
    }
    const host = url.hostname.toLowerCase();
    const isOwnHost = host === "study-nova-psi.vercel.app" || host === "localhost" || host.endsWith(".vercel.app");
    if (!isOwnHost) return { ok: false, error: "體驗連結必須是 StudyNova 自己的連結（study-nova-psi.vercel.app），不能寄外部網站連結給全部註冊者。" };
    const code = (url.searchParams.get("coupon") ?? url.searchParams.get("code") ?? "").trim().toUpperCase();
    if (!code) return { ok: false, error: "這個連結裡沒有兌換碼（coupon 參數）。請用後台「分類連結中心／優惠碼」產生的 Pro 連結，或直接貼兌換碼。" };
    if (!CODE_RE.test(code)) return { ok: false, error: "連結裡的兌換碼格式不正確，請確認連結完整複製。" };
    return { ok: true, code, source: "link" };
  }
  const code = value.toUpperCase();
  if (!CODE_RE.test(code)) return { ok: false, error: "兌換碼格式不正確（英數字與連字號，3–40 字）。請貼上完整連結或兌換碼。" };
  return { ok: true, code, source: "code" };
}

export interface CouponLike {
  kind: string;
  value: number;
  maxRedemptions: number;
  redeemedCount: number;
  enabled: boolean;
  startsAt: Date | string | null;
  endsAt: Date | string | null;
}

export type ExpiryUnit = "minutes" | "days";
/** 有效期限可填天數或分鐘，統一換算分鐘；範圍 10 分鐘～90 天。 */
export function expiryToMinutes(value: number, unit: ExpiryUnit): { ok: true; minutes: number } | { ok: false; error: string } {
  if (!Number.isFinite(value) || value <= 0) return { ok: false, error: "有效期限請填大於 0 的數字。" };
  const minutes = Math.round(unit === "days" ? value * 1440 : value);
  if (minutes < 10) return { ok: false, error: `有效期限太短：你填 ${value} ${unit === "days" ? "天" : "分鐘"}（=${minutes} 分鐘），最少要 10 分鐘。` };
  if (minutes > 129600) return { ok: false, error: `有效期限太長：你填 ${value} ${unit === "days" ? "天" : "分鐘"}（=${minutes} 分鐘），最多 90 天（129600 分鐘）。` };
  return { ok: true, minutes };
}

export interface ExperienceValidation {
  ok: boolean;
  errors: string[];
  warnings: string[];
  remainingRedemptions: number;
  maxRedemptions: number;
  redeemedCount: number;
  recipientCount: number;
}

/**
 * 寄送前驗證 Wei 產生的體驗碼是否真的能讓收件人領 30 天：
 * 必須是 pro 類型、30 天、啟用中、未過期，且剩餘可領次數要夠收件人數
 * （連結中心舊版產生的是一人一次的碼，寄給全員只有第一個人能領——
 * 這裡直接擋下並說清楚怎麼重產）。
 */
export function validateExperienceCoupon(
  coupon: CouponLike | null,
  input: { recipientCount?: number; claimExpiresAt?: Date | null; now?: Date } = {},
): ExperienceValidation {
  const now = input.now ?? new Date();
  const errors: string[] = [];
  const warnings: string[] = [];
  if (!coupon) {
    return { ok: false, errors: ["找不到這組兌換碼。請確認連結是你剛在後台產生的那一組，複製時沒有少字。"], warnings, remainingRedemptions: 0, maxRedemptions: 0, redeemedCount: 0, recipientCount: input.recipientCount ?? 0 };
  }
  const remaining = Math.max(0, coupon.maxRedemptions - coupon.redeemedCount);
  if (coupon.kind !== "pro") errors.push("這組碼不是 Pro 資格碼，請產生「Pro 資格」類型的連結。");
  if (coupon.value !== EXPERIENCE_CLAIM_DAYS) errors.push(`這組碼是 ${coupon.value} 天，不是 30 天體驗。請重新產生 30 天的 Pro 連結。`);
  if (!coupon.enabled) errors.push("這組碼已被停用，請重新產生一組。");
  const startsAt = coupon.startsAt ? new Date(coupon.startsAt) : null;
  const endsAt = coupon.endsAt ? new Date(coupon.endsAt) : null;
  if (startsAt && startsAt > now) errors.push("這組碼還沒開始生效，請確認產生時的設定。");
  if (endsAt && endsAt <= now) errors.push("這組碼已經過期，請重新產生一組新的體驗連結。");
  if (input.claimExpiresAt && input.claimExpiresAt <= now) errors.push("你填的領取截止時間已經過去了，請改成未來的時間。");
  if (input.claimExpiresAt && endsAt && input.claimExpiresAt > endsAt) {
    warnings.push("你填的領取截止比兌換碼本身的到期日還晚；實際以兌換碼到期日為準。");
  }
  const recipients = input.recipientCount ?? 0;
  if (recipients > 0 && remaining < recipients) {
    errors.push(
      `可領人數不夠：這組碼總共可領 ${coupon.maxRedemptions} 人、已被領 ${coupon.redeemedCount} 人、還剩 ${remaining} 人；收件人有 ${recipients} 人，還差 ${recipients - remaining} 人。` +
        `請重新產生一組可領人數至少 ${recipients} 人的 Pro 30 天連結（連結產生器「可領人數」填 ${recipients} 以上），再貼回來。`,
    );
  } else if (recipients === 0 && remaining <= 1) {
    warnings.push("這組碼只剩 1 次可領。如果要寄給全部註冊者，請先產生總使用上限足夠的連結。");
  }
  return { ok: errors.length === 0, errors, warnings, remainingRedemptions: remaining, maxRedemptions: coupon.maxRedemptions, redeemedCount: coupon.redeemedCount, recipientCount: recipients };
}

/* ------------------------------------------------------------ 成效定義 */
/* 定義（後台顯示與 README 共用同一份說明，避免數字被誤讀）：
   - 已寄出 sent：SMTP 接受並寫入寄送紀錄的人數（不保證進收件匣）。
   - 已開信 opened：信中追蹤圖被載入。會低估（圖片被擋／純文字閱讀不計）
     也可能高估（部分信箱預先載入圖片）。只能當參考，不能當精確開信率。
   - 已點連結 clicked：點了信中「領取 30 天體驗」按鈕並到達領取頁。
   - 寄信後登入 loggedInAfter：寄出後 trackingWindowDays 天內有成功登入
     （不證明是因為這封信，只證明時間上在寄信之後）。
   - 已領取 claimed：真的領到 30 天 PRO（每帳號一次，含直接在個人頁
     輸入兌換碼領取者）。 */

export interface CampaignTotals {
  recipients: number;
  sent: number;
  failed: number;
  opened: number;
  clicked: number;
  loggedInAfter: number;
  claimed: number;
}

export interface CampaignRates {
  sentRate: number | null;
  openRate: number | null;
  clickRate: number | null;
  loginRate: number | null;
  claimRate: number | null;
  clickToClaimRate: number | null;
}

function rate(numerator: number, denominator: number): number | null {
  if (!denominator) return null;
  return Math.round((numerator / denominator) * 1000) / 10;
}

/** 比率一律以「已寄出」為分母（開信／點擊／登入／領取）；寄出率以收件人為分母。 */
export function campaignRates(totals: CampaignTotals): CampaignRates {
  return {
    sentRate: rate(totals.sent, totals.recipients),
    openRate: rate(totals.opened, totals.sent),
    clickRate: rate(totals.clicked, totals.sent),
    loginRate: rate(totals.loggedInAfter, totals.sent),
    claimRate: rate(totals.claimed, totals.sent),
    clickToClaimRate: rate(totals.claimed, totals.clicked),
  };
}

export interface CampaignRecipientRow {
  name: string;
  novaId: string;
  email: string;
  sendStatus: string;
  sentAt: string | null;
  openedAt: string | null;
  openCount: number;
  clickedAt: string | null;
  clickCount: number;
  firstLoginAfterAt: string | null;
  loginCountAfter: number;
  claimedAt: string | null;
  claimedByNovaId: string | null;
}

function csvCell(value: string | number | null): string {
  const text = value == null ? "" : String(value);
  return /[",\n]/.test(text) ? `"${text.replace(/"/g, '""')}"` : text;
}

/** 成效 CSV（UTF-8 BOM，Excel 直接開不亂碼）。時間由呼叫端先轉台北時間字串。 */
export function campaignRecipientsCsv(rows: CampaignRecipientRow[]): string {
  const header = ["姓名", "Nova ID", "Email", "寄送狀態", "寄出時間", "開信時間", "開信次數", "點連結時間", "點連結次數", "寄信後首次登入", "寄信後登入次數", "領取30天時間", "實際領取帳號"];
  const lines = rows.map((r) =>
    [r.name, r.novaId, r.email, r.sendStatus, r.sentAt, r.openedAt, r.openCount, r.clickedAt, r.clickCount, r.firstLoginAfterAt, r.loginCountAfter, r.claimedAt, r.claimedByNovaId]
      .map(csvCell)
      .join(","),
  );
  return `﻿${[header.join(","), ...lines].join("\n")}\n`;
}

/** 領取截止顯示文字（信件 {{claimDeadline}} 用）：沒設期限就明說沒設，不編日期。 */
export function claimDeadlineText(expiresAt: Date | null, formatDate: (d: Date) => string): string {
  return expiresAt ? `請在 ${formatDate(expiresAt)} 前領取，逾期連結失效。` : "領取期限以領取頁顯示為準，建議盡早領取。";
}
