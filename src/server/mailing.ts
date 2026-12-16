import { and, desc, eq, ilike, inArray, or, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  accountDeletionCases,
  DEFAULT_MAILING_TEMPLATE_SCENARIOS,
  defaultMailingTemplateScenarioCondition,
  emailMessageLogs,
  mailingBulkSends,
  mailingTemplates,
  memberships,
  users,
  userSettings,
} from "@/db/schema";
import { addDaysStr, badRequest, notFound, todayStr } from "./core";
import { getDbErrorInfo } from "./db-errors";
import { appBaseUrl, brandedEmailShell, sendAccountEmail, smtpConfigured } from "./email";
import { notify, notifyAdmins, pushConfigured, resolveAudience, type NotifyInput } from "./notify";
import {
  getCampaignForBulkSend,
  markCampaignRecipientFailed,
  markCampaignRecipientSent,
  prepareCampaignRecipientLinks,
} from "./mailing-campaign";

/* ------------------------------------------------ 寄件專區（手動制） */
/* 全部 mailing 業務邏輯：不活躍旗標、範本渲染、收件人解析、bulk-send 執行、
   手動提醒紀錄寫入。沒有任何自動寄信／自動刪除：提醒候選人門檻（30 天）
   與刪除候選人門檻（提醒後 7 天）都只是名單旗標，動作一律由管理員在
   寄件專區手動觸發。舊 inactive_reminder 自動 job 已停用（見 queue.ts）。 */

export const MAILING_EMAILS_PER_RUN_CAP = 400;
export const INACTIVE_REMINDER_DAYS = 30;
export const INACTIVE_REMINDER_GRACE_DAYS = 7;

const DAY_MS = 86_400_000;

export function defaultLoginLink(): string {
  return `${appBaseUrl()}/login`;
}

function escapeHtml(value: string) {
  return value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char] ?? char));
}

/* ------------------------------------------------------ 不活躍旗標 */

export type InactiveFlag = "reminder-candidate" | "in-window" | "deletion-candidate" | "active";

export interface InactiveFlagInput {
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
  inactiveReminderCount: number;
  inactiveFirstNotifiedAt: Date | null;
}

/** 最後活動 = lastLoginAt／lastSeenAt／createdAt 三取一（從未登入者以註冊日計）。 */
export function lastActivityOf(input: Pick<InactiveFlagInput, "lastLoginAt" | "lastSeenAt" | "createdAt">): Date {
  const candidates = [input.lastLoginAt, input.lastSeenAt, input.createdAt].filter((d): d is Date => d instanceof Date);
  return candidates.sort((a, b) => b.getTime() - a.getTime())[0] ?? input.createdAt;
}

export function daysInactiveOf(input: Pick<InactiveFlagInput, "lastLoginAt" | "lastSeenAt" | "createdAt">, now = new Date()): number {
  return Math.floor((now.getTime() - lastActivityOf(input).getTime()) / DAY_MS);
}

export function daysSinceReminderOf(input: Pick<InactiveFlagInput, "inactiveFirstNotifiedAt">, now = new Date()): number | null {
  if (!input.inactiveFirstNotifiedAt) return null;
  return Math.floor((now.getTime() - input.inactiveFirstNotifiedAt.getTime()) / DAY_MS);
}

/**
 * 旗標（唯一準則）：
 * - daysInactive < 30 → active（不在名單內）
 * - >= 30 且從未手動提醒 → reminder-candidate
 * - 已提醒、7 天內、且提醒後無新活動 → in-window
 * - 已提醒滿 7 天、且提醒後無新活動 → deletion-candidate
 * - 提醒後回來登入過（lastActivity >= inactiveFirstNotifiedAt）→ active
 * deletionScheduledAt（舊自動排程殘留）完全不參與旗標計算。
 */
export function flagForUser(input: InactiveFlagInput, now = new Date()): InactiveFlag {
  if (daysInactiveOf(input, now) < INACTIVE_REMINDER_DAYS) return "active";
  if (input.inactiveReminderCount <= 0 || !input.inactiveFirstNotifiedAt) return "reminder-candidate";
  if (lastActivityOf(input) >= input.inactiveFirstNotifiedAt) return "active";
  const daysSince = daysSinceReminderOf(input, now) ?? 0;
  return daysSince >= INACTIVE_REMINDER_GRACE_DAYS ? "deletion-candidate" : "in-window";
}

/* ------------------------------------------------------ 範本渲染 */

const VARIABLE_RE = /\{\{\s*([A-Za-z0-9_]+)\s*\}\}/g;

/** 渲染 {{變數}}：變數值一律 HTML-escape；未知變數保留原文並列入 missingVariables，不得靜默刪掉。 */
export function renderTemplate(input: string, values: Record<string, string>): { rendered: string; missingVariables: string[] } {
  const missing: string[] = [];
  const rendered = input.replace(VARIABLE_RE, (match, key: string) => {
    if (key in values) return escapeHtml(values[key]);
    if (!missing.includes(key)) missing.push(key);
    return match;
  });
  return { rendered, missingVariables: missing };
}

export function htmlToText(html: string): string {
  return html
    // HTML 版的短文字連結（開啟領取頁面等）在純文字版補回完整網址，
    // 只看純文字的信箱也打得開；按鈕連結不重複補。
    .replace(/<a href="(https?:[^"]+)"[^>]*>(開啟[^<]*)<\/a>/g, "$2（$1）")
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<\/(p|div|h1|h2|h3|li|tr)>/gi, "\n")
    .replace(/<[^>]+>/g, "")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

/** 品牌信頭（全站共用的正式品牌版式：LOGO＋Novi 頭像＋團隊署名＋聯絡方式，見 email.ts 的 brandedEmailShell）。 */
export function mailingHtmlShell(input: { bodyHtml: string }): string {
  return brandedEmailShell({ bodyHtml: input.bodyHtml });
}

export interface TemplateValuesInput {
  displayName: string;
  novaId: string;
  email: string;
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
}

/** 範本變數：{{name}} {{novaId}} {{email}} {{daysInactive}} {{lastActiveDate}}
 *  {{deadlineDate}} {{loginLink}} {{reason}} {{supportLink}} {{questionBankLink}}
 *  加上各情境變數（{{paperTitle}} {{examName}} {{examDate}} {{proDays}}
 *  {{expiryDate}} {{novaAmount}} {{festivalName}} {{maintenanceDate}}
 *  {{maintenanceWindow}}，由管理員在寄送時填寫）。lastActiveDate／deadlineDate
 *  皆為台北時間 YYYY-MM-DD；deadlineDate 預設＝提醒日＋7 天。 */
export function buildTemplateValues(
  user: TemplateValuesInput,
  overrides: Record<string, string> = {},
  now = new Date(),
): Record<string, string> {
  const lastActivity = lastActivityOf(user);
  return {
    name: user.displayName,
    novaId: user.novaId,
    email: user.email,
    daysInactive: String(daysInactiveOf(user, now)),
    lastActiveDate: todayStr(lastActivity),
    deadlineDate: overrides.deadlineDate ?? addDaysStr(todayStr(now), INACTIVE_REMINDER_GRACE_DAYS),
    loginLink: overrides.loginLink ?? defaultLoginLink(),
    reason: overrides.reason ?? "",
    supportLink: overrides.supportLink ?? `${appBaseUrl()}/support`,
    questionBankLink: overrides.questionBankLink ?? `${appBaseUrl()}/question-bank`,
    ...overrides,
  };
}

/* -------------------------------------------------- 預設範本（正式版） */

/* 文案紅線：不得寫「系統將在 7 天後自動刪除你的帳號」或任何暗示自動刪除
   的字句；只能寫「可能被刪除，由管理員決定」。「7 天」只代表 Wei 給的
   寬限期，不是系統自動執行的倒數。所有範本一律用正式語氣（您），內容要
   完整（稱呼、說明、行動、結尾），不是一句話帶過。 */

const BODY_P = "color:#1e293b;line-height:1.85;font-size:16px";
const BODY_MUTED = "color:#475569;font-size:13px;line-height:1.7";
const BODY_BTN = "display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700";

export const DEFAULT_TEMPLATES: Array<{ name: string; scenario: string; subject: string; body: string; variables: string[] }> = [
  {
    name: "不活躍提醒（大聲版）",
    scenario: "inactivity_warning",
    subject: "⚠️ 你的 StudyNova 帳號將被刪除 — 請在 {{deadlineDate}} 前登入",
    body: [
      `<div style="background:#e5484d;color:#fff;text-align:center;padding:20px 16px;border-radius:12px;font-size:26px;font-weight:800">⚠️ 帳號即將刪除</div>`,
      `<p style="font-size:26px;font-weight:800;line-height:1.4;margin:24px 0 8px">請在 {{deadlineDate}} 前重新登入</p>`,
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">感謝您使用 StudyNova。我們注意到您的帳號已經 {{daysInactive}} 天沒有登入（上次活動：{{lastActiveDate}}）。您的帳號內保存了您的學習紀錄、作答進度與 Nova 點數，為了避免這些資料遺失，我們特此來信提醒您。</p>`,
      `<p style="line-height:1.8"><strong>如果您在 {{deadlineDate}} 前沒有回來登入，您的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。</strong></p>`,
      `<p style="${BODY_P}">只要在期限前登入一次，您的帳號就會恢復正常，所有的學習紀錄都會完整保留。登入只需要不到一分鐘，請點擊下方按鈕：</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">立即登入，保住我的帳號</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您已經不再需要這個帳號，可以忽略這封信。若您有任何疑問，或認為這封信有誤，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們，我們會盡快協助您。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "daysInactive", "lastActiveDate", "deadlineDate", "loginLink", "supportLink"],
  },
  {
    name: "新用戶歡迎信",
    scenario: "welcome",
    subject: "歡迎加入 StudyNova — 您的學習之旅從這裡開始",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">歡迎加入 StudyNova！感謝您註冊成為我們的會員。StudyNova 是專為高中生打造的英文題庫，提供段考考卷、學測歷屆與模擬考、聽力練習、單字總匯，以及 AI 學習助手 Novi，協助您用刷題的方式準備英文考試。</p>`,
      `<p style="${BODY_P}">您的帳號已經建立完成。接下來，您可以這樣開始：</p>`,
      `<p style="${BODY_P}">一、前往題庫挑選一份考卷，開始第一次練習。<br>二、作答完成後查看成績與解析，了解自己的強項與弱點。<br>三、遇到不會的題目，隨時詢問 Novi，它會一步一步帶您理解。</p>`,
      `<p style="${BODY_P}">學習沒有捷徑，但有方法。每天花一點時間練習，進步就會慢慢累積。StudyNova 會陪您走過每一次段考。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">立即開始學習</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "loginLink", "supportLink"],
  },
  {
    name: "新考卷上架通知",
    scenario: "new_paper",
    subject: "新考卷上架：{{paperTitle}} — 現在就來練習",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">StudyNova 題庫新增了一份考卷：{{paperTitle}}（{{paperInfo}}）。這份考卷已經可以在題庫中找到，歡迎您前往練習。</p>`,
      `<p style="${BODY_P}">建議您在正式考試前，先用這份考卷完整練習一次，並確實檢討錯題。作答完成後，系統會提供成績與解析，協助您找到需要加強的地方；遇到不懂的題目，也可以詢問 Novi。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{questionBankLink}}" style="${BODY_BTN}">前往題庫開始練習</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{questionBankLink}}" style="color:#0b7a6b;font-weight:700">開啟題庫大雜燴</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "paperTitle", "paperInfo", "questionBankLink", "supportLink"],
  },
  {
    name: "段考提醒",
    scenario: "exam_reminder",
    subject: "段考將近：{{examName}}（{{examDate}}）— 現在開始複習",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">提醒您，{{examName}}將在 {{examDate}} 舉行。距離考試的時間已經不多，建議您從現在開始安排複習，把握每一天。</p>`,
      `<p style="${BODY_P}">複習時，建議您優先完成以下三件事：第一，到題庫挑選相關考卷，完整練習一次；第二，確實檢討每一題錯題，弄清楚自己錯在哪裡；第三，把不熟的單字與文法再看過一遍，遇到不懂的地方就問 Novi。</p>`,
      `<p style="${BODY_P}">考試的準備不在於一次讀很多，而在於每天穩定地累積。現在開始，一天一點，考試當天您會感謝現在的自己。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{questionBankLink}}" style="${BODY_BTN}">前往題庫複習</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{questionBankLink}}" style="color:#0b7a6b;font-weight:700">開啟題庫大雜燴</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 考試順利</p>`,
    ].join(""),
    variables: ["name", "examName", "examDate", "questionBankLink", "supportLink"],
  },
  {
    name: "Nova Pro 通知",
    scenario: "pro_notice",
    subject: "您的 Nova Pro 資格 — {{proDays}} 天",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">恭喜您！您的 StudyNova 帳號已擁有 Nova Pro 資格，有效天數為 {{proDays}} 天，到期日為 {{expiryDate}}。</p>`,
      `<p style="${BODY_P}">Nova Pro 權利包括：學習獎勵雙倍 Nova、AI 使用額度提高、匯出不加浮水印、金色 PRO 身分與更高的使用上限，完整清單在個人頁「PRO 權限」看得到。</p>`,
      `<p style="${BODY_P}">您可以立即登入，開始使用 Pro 會員的各項功能。若您希望延續 Pro 資格，可以在個人頁「PRO 權限」查看續約方式。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">登入使用 Pro</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "proDays", "expiryDate", "loginLink", "supportLink"],
  },
  {
    name: "學習提醒",
    scenario: "study_reminder",
    subject: "已經 {{daysInactive}} 天沒練習了 — 回來刷一題吧",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">好久不見！距離您上次在 StudyNova 練習，已經過了 {{daysInactive}} 天。學習就像運動一樣，停下來一陣子沒關係，最重要的是重新開始。</p>`,
      `<p style="${BODY_P}">不需要一次讀很多，今天只要做一件事就好：挑一份考卷，寫幾題；或是打開單字，複習十個單字。每天一點點，進步就會慢慢回來。</p>`,
      `<p style="${BODY_P}">如果您在學習上遇到困難，Novi 隨時都在，歡迎您回來問它問題。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{questionBankLink}}" style="${BODY_BTN}">回來練習</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{questionBankLink}}" style="color:#0b7a6b;font-weight:700">開啟題庫大雜燴</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "daysInactive", "questionBankLink", "supportLink"],
  },
  {
    name: "系統維護通知",
    scenario: "maintenance",
    subject: "StudyNova 系統維護通知 — {{maintenanceDate}} {{maintenanceWindow}}",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">感謝您使用 StudyNova。為了提供更穩定、更順暢的學習體驗，我們將於 {{maintenanceDate}} {{maintenanceWindow}}（台北時間）進行系統維護。</p>`,
      `<p style="${BODY_P}">維護期間，StudyNova 網站可能暫時無法使用，或部分功能會受到影響。您的帳號資料與學習紀錄不會受到影響，維護完成後即可正常登入使用。</p>`,
      `<p style="${BODY_P}">維護完成後，您不需要做任何設定，直接登入即可繼續學習。造成您的不便，我們深感抱歉，也感謝您的體諒與支持。</p>`,
      `<p style="${BODY_P}">如果您在維護完成後遇到任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "maintenanceDate", "maintenanceWindow", "supportLink"],
  },
  {
    name: "節慶問候",
    scenario: "festival",
    subject: "{{festivalName}}快樂 — StudyNova 祝您佳節愉快",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">{{festivalName}}到了，StudyNova 團隊先祝您佳節愉快，闔家平安。感謝您一直以來對 StudyNova 的支持，您的每一次練習，都是往目標前進的一步。</p>`,
      `<p style="${BODY_P}">佳節期間，也別忘了給自己一點時間休息與充電。如果想保持學習的節奏，每天花幾分鐘複習幾個單字、寫幾題，就很足夠了。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">回 StudyNova 看看</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 佳節愉快，學業進步</p>`,
    ].join(""),
    variables: ["name", "festivalName", "loginLink", "supportLink"],
  },
  {
    name: "Nova 點數獎勵通知",
    scenario: "nova_reward",
    subject: "您獲得了 {{novaAmount}} 點 Nova — 謝謝您的參與",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">恭喜您！您獲得了 {{novaAmount}} 點 Nova（原因：{{reason}}）。感謝您的參與，您的努力值得這份獎勵。</p>`,
      `<p style="${BODY_P}">Nova 點數可以在商店兌換頭像框、稱號、組合包或 PRO 方案。您可以登入帳號，到個人頁面查看目前的 Nova 餘額。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">登入查看 Nova</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "novaAmount", "reason", "loginLink", "supportLink"],
  },
  {
    name: "邀請好友",
    scenario: "invite_friends",
    subject: "邀請好友加入 StudyNova，一起進步",
    body: [
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">學習的路上，有夥伴一起走會走得更遠。邀請您的好友加入 StudyNova，和您一起練習、一起進步。</p>`,
      `<p style="${BODY_P}">登入後，前往邀請頁面取得您的專屬邀請連結，分享給好友即可。好友完成註冊後，您與好友都能獲得獎勵。</p>`,
      `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="${BODY_BTN}">登入取得邀請連結</a></div>`,
      `<p style="${BODY_MUTED}">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
      `<p style="${BODY_P}">如果您在使用上有任何問題，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 聯絡我們。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步</p>`,
    ].join(""),
    variables: ["name", "loginLink", "supportLink"],
  },
  {
    /* 大改版全員信（2026-12-15）：一次寄給全部註冊者。文案只寫目前真的
       上線的功能；{{experienceLink}}／{{experienceCode}}／{{claimDeadline}}
       由寄送時 Wei 貼上的體驗連結帶入（逐人追蹤連結由系統產生，
       見 mailing-campaign.ts），範本本身不寫死任何兌換碼。 */
    name: "大改版全員信（30 天 PRO 體驗）",
    scenario: "redesign_announcement",
    subject: "StudyNova 大改版了 — 謝謝您很早就加入，送您 30 天 PRO 體驗",
    body: [
      `<div style="background:#0B3D36;color:#fff;text-align:center;padding:26px 18px;border-radius:16px"><div style="font-size:13px;letter-spacing:3px;color:#7fe3cf;font-weight:700">STUDYNOVA 大改版</div><div style="font-size:28px;font-weight:800;line-height:1.4;margin-top:8px">高中英文題庫，全面升級</div><div style="font-size:14px;line-height:1.8;color:#d7f2ea;margin-top:8px">題庫、考試、單字、排行榜與個人頁都換了新樣子</div></div>`,
      `<p style="${BODY_P}">{{name}}，您好：</p>`,
      `<p style="${BODY_P}">謝謝您在 StudyNova 還很早期的時候就註冊加入。這段時間我們把網站大改版了一次，這封信把重要的改變一次整理給您；信的最後還有一份專門給早期註冊者的 <strong>30 天 PRO 會員體驗</strong>，記得領取。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">一、題庫大雜燴：考卷都在同一個地方</p>`,
      `<p style="${BODY_P}">段考考卷依年級、學期與第幾次段考整理；學測歷屆試題（111–115 年）與模擬考（依學年度與主辦單位分類）也都收進題庫大雜燴，另外還有獨立的聽力專區。找卷子不用再到處翻，進題庫就能開始刷題。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">二、考試模式：更接近真的考試</p>`,
      `<p style="${BODY_P}">開始作答前會先顯示注意事項；段考計時 60 分鐘、學測依科目計時、聽力固定 50 分鐘並自動播放（不能快轉，和真的聽力考試一樣）。全部題目都作答完才能交卷，題號會用顏色標示作答狀態，比較不容易漏題。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">三、交卷後有解析與評語</p>`,
      `<p style="${BODY_P}">交卷後除了成績與官方答案，還會附上解析與整體評語，幫您看出錯在哪裡、下次怎麼改。解析與評語由 AI 生成，畫面上會清楚標示；答案本身以官方答案為準。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">四、單字總匯可以匯出 PDF</p>`,
      `<p style="${BODY_P}">單字總匯整理了要背的單字，現在可以匯出成 PDF，印出來或存在手機裡隨時複習。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">五、Nova、簽到、排行榜與寶箱</p>`,
      `<p style="${BODY_P}">學習可以賺 Nova 點數；每天簽到有集章進度；排行榜改成每月結算、依年級分開排名（高一和高三不用混在一起比），名次獎勵與累積寶箱也會發放專屬外觀獎勵。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">六、Novi、公告與通知</p>`,
      `<p style="${BODY_P}">AI 助手 Novi 可以直接在頁面上打開聊天，不用跳頁；公告換了新樣式比較好讀；通知按鈕也做得更明顯，有新消息比較不會漏掉。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">七、個人頁與商店重新整理</p>`,
      `<p style="${BODY_P}">個人設定依帳號、學習、安全與通知等分類整理；新增「PRO 權限」頁，一眼看懂您已擁有的權利與 PRO 的權利；商店也新增了組合包，買之前會先扣掉您已經擁有的裝飾，不會重複收費。</p>`,
      `<p style="font-size:18px;font-weight:800;color:#0B3D36;margin:24px 0 6px">八、手機桌面圖示換新 Logo</p>`,
      `<p style="${BODY_P}">如果您之前把 StudyNova 加入手機主畫面，圖示可能還是舊 Logo。把舊圖示刪掉、重新加入主畫面一次，就會換成新的 SN 字標圖示，開啟通知也會比較順。</p>`,
      `<div style="background:#f4faf9;border:2px solid #0e9f8a;border-radius:16px;padding:22px 18px;margin:28px 0;text-align:center"><div style="font-size:20px;font-weight:800;color:#0B3D36;line-height:1.5">早期註冊者專屬：30 天 PRO 會員體驗</div><p style="${BODY_P}">因為您很早就加入，我們送您 30 天 Nova Pro 體驗：學習獎勵雙倍 Nova、AI 額度提高、金色 PRO 身分、匯出不加浮水印等權利，領取後在「PRO 權限」頁都看得到。{{claimDeadline}}每個帳號限領一次；如果您已經是 PRO，30 天會往後延（永久 PRO 不受影響）。</p><div style="margin:18px 0"><a href="{{experienceLink}}" style="${BODY_BTN}">領取 30 天 PRO 體驗</a></div><p style="${BODY_MUTED}">點按鈕後登入即可領取。按鈕打不開時，點這裡：<a href="{{experienceLink}}" style="color:#0b7a6b;font-weight:700">開啟領取頁面</a></p><p style="color:#64748b;font-size:12px;line-height:1.7;margin:10px 0 0">備用兌換碼（連結真的打不開時，登入後到個人頁「PRO 權限」輸入，請勿轉傳）：<span style="font-family:monospace;font-weight:700;color:#0B3D36">{{experienceCode}}</span></p></div>`,
      `<div style="text-align:center;margin:24px 0"><a href="{{questionBankLink}}" style="display:inline-block;padding:12px 22px;background:#ffffff;color:#0B3D36;border:2px solid #0B3D36;text-decoration:none;border-radius:12px;font-weight:700">先去題庫大雜燴看看</a></div>`,
      `<p style="${BODY_P}">使用上有任何問題，或對新版有建議，請透過 <a href="{{supportLink}}" style="color:#0e9f8a">StudyNova 客服中心</a> 告訴我們——早期使用者的意見對我們最重要。</p>`,
      `<p style="${BODY_P}">敬祝 學業進步，也謝謝您陪 StudyNova 走到今天。</p>`,
    ].join(""),
    variables: ["name", "experienceLink", "experienceCode", "claimDeadline", "questionBankLink", "supportLink"],
  },
];

/* 舊版大聲提醒（2026-12-13 之前的預設文案）：只用來判斷資料庫裡的範本
   是否還是未經修改的舊版；是的話就升級成正式版，管理員改過的絕不覆寫。
   舊版有兩種寫法：後端 DEFAULT_TEMPLATES 的 HTML 版，以及寄件專區頁面
   「建立大聲版提醒範本」按鈕寫入的純文字版。 */
export const OLD_INACTIVITY_WARNING_SUBJECT = "⚠️ 你的 StudyNova 帳號將被刪除 — 請在 {{deadlineDate}} 前登入";
export const OLD_INACTIVITY_WARNING_BODY_HTML = [
  `<div style="background:#dc2626;color:#fff;text-align:center;padding:20px 16px;border-radius:12px;font-size:26px;font-weight:800">⚠️ 帳號即將刪除</div>`,
  `<p style="font-size:26px;font-weight:800;line-height:1.4;margin:24px 0 8px">請在 {{deadlineDate}} 前重新登入</p>`,
  `<p style="color:#526173;line-height:1.8">{{name}}，你已經 {{daysInactive}} 天沒有登入 StudyNova（上次活動：{{lastActiveDate}}）。</p>`,
  `<p style="line-height:1.8"><strong>如果你在 {{deadlineDate}} 前沒有回來登入，你的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。</strong></p>`,
  `<div style="text-align:center;margin:28px 0"><a href="{{loginLink}}" style="display:inline-block;padding:14px 24px;background:#19aaa7;color:white;text-decoration:none;border-radius:12px;font-weight:700">立即登入，保住我的帳號</a></div>`,
  `<p style="color:#7b8794;font-size:13px;line-height:1.7">按鈕打不開時，點這裡：<a href="{{loginLink}}" style="color:#0b7a6b;font-weight:700">開啟登入頁</a></p>`,
  `<p style="color:#526173;line-height:1.8">登入後帳號即恢復正常；如有問題請聯絡客服。</p>`,
].join("");
export const OLD_INACTIVITY_WARNING_BODY_TEXT =
  "{{name}}，你已經 {{daysInactive}} 天沒有登入 StudyNova（上次活動：{{lastActiveDate}}）。\n\n請在 {{deadlineDate}} 前重新登入，保住你的帳號。\n\n如果你在 {{deadlineDate}} 前沒有回來登入，你的帳號與全部學習資料可能會被永久刪除，且無法復原。是否刪除由 StudyNova 管理員決定。\n\n立即登入，保住我的帳號：{{loginLink}}\n\n登入後帳號即恢復正常；如有問題請聯絡客服。此信由 StudyNova 系統發送，請勿直接回覆。";

/** 既有範本是否還是舊版大聲提醒（未經管理員修改）→ 可以安全升級成正式版。 */
export function inactivityTemplateNeedsUpgrade(existing: { subject: string; body: string }): boolean {
  return (
    existing.subject === OLD_INACTIVITY_WARNING_SUBJECT &&
    (existing.body === OLD_INACTIVITY_WARNING_BODY_HTML || existing.body === OLD_INACTIVITY_WARNING_BODY_TEXT)
  );
}

/** 管理員首次開寄件專區時補齊預設範本（避免 migration 與文案耦合）：
 *  缺少的情境就新增；已存在的不動；只有「不活躍提醒」且仍是舊版短文案時，
 *  才升級成正式版（管理員改過的絕不覆寫）。冪等，可重複執行。
 *
 *  原子性：新增走 INSERT ... ON CONFLICT DO NOTHING（仲裁目標是
 *  mailing_templates_default_scenario_uq 部分唯一索引，見
 *  drizzle/0190）。並行呼叫只會有一個成功寫入，其餘直接跳過——以前的
 *  check-then-insert 在兩個請求同時看到「沒有」時會各寫一筆，就是範本
 *  重複的根源。索引還沒建好前（0190 未跑），ON CONFLICT 沒有仲裁目標
 *  會報 42P10，此時退回舊的 check-then-insert（和以前一樣，不比以前差）；
 *  索引建好後一律走原子路徑。升級只動「最新一筆」正規列，舊重複列留給
 *  清重複 SQL 處理。 */
export async function ensureDefaultTemplates(): Promise<void> {
  for (const t of DEFAULT_TEMPLATES) {
    let inserted = false;
    try {
      const rows = await db
        .insert(mailingTemplates)
        .values({ ...t, createdBy: null, updatedBy: null })
        .onConflictDoNothing({
          target: mailingTemplates.scenario,
          where: defaultMailingTemplateScenarioCondition(mailingTemplates.scenario),
        })
        .returning({ id: mailingTemplates.id });
      inserted = rows.length > 0;
    } catch (error) {
      if (getDbErrorInfo(error).code !== "42P10") throw error;
      const existing = (
        await db
          .select({ id: mailingTemplates.id })
          .from(mailingTemplates)
          .where(eq(mailingTemplates.scenario, t.scenario))
          .limit(1)
      )[0];
      if (!existing) {
        await db.insert(mailingTemplates).values({ ...t, createdBy: null, updatedBy: null });
        inserted = true;
      }
    }
    if (inserted) continue;
    if (t.scenario === "inactivity_warning") {
      const canonical = (
        await db
          .select()
          .from(mailingTemplates)
          .where(eq(mailingTemplates.scenario, "inactivity_warning"))
          .orderBy(desc(mailingTemplates.updatedAt), desc(mailingTemplates.createdAt))
          .limit(1)
      )[0];
      if (canonical && inactivityTemplateNeedsUpgrade(canonical)) {
        await db
          .update(mailingTemplates)
          .set({ subject: t.subject, body: t.body, variables: t.variables, updatedAt: new Date() })
          .where(eq(mailingTemplates.id, canonical.id));
      }
    }
  }
}

export type MailingTemplateRow = typeof mailingTemplates.$inferSelect;

/** 範本清單（去重後）：10 個預設情境每種只留最新一筆（updatedAt、再
 *  createdAt），管理員自訂的 general／announcement／custom 全數保留。
 *  清重複 SQL 跑完之前，後台看起來就是乾淨的；跑完之後結果不變。 */
export async function listMailingTemplates(): Promise<MailingTemplateRow[]> {
  const rows = await db
    .select()
    .from(mailingTemplates)
    .orderBy(desc(mailingTemplates.updatedAt), desc(mailingTemplates.createdAt));
  const seenDefault = new Set<string>();
  return rows.filter((row) => {
    if (!(DEFAULT_MAILING_TEMPLATE_SCENARIOS as readonly string[]).includes(row.scenario)) return true;
    if (seenDefault.has(row.scenario)) return false;
    seenDefault.add(row.scenario);
    return true;
  });
}

/** 預設情境已有範本時拒絕再建：請管理員直接編輯現有範本。general／
 *  announcement／custom 不受限。唯一索引建好後，漏網的並行寫入會報
 *  23505，由呼叫端轉成同樣的 400。 */
export async function assertNoDefaultTemplate(scenario: string): Promise<void> {
  if (!(DEFAULT_MAILING_TEMPLATE_SCENARIOS as readonly string[]).includes(scenario)) return;
  const existing = (
    await db
      .select({ id: mailingTemplates.id })
      .from(mailingTemplates)
      .where(eq(mailingTemplates.scenario, scenario))
      .limit(1)
  )[0];
  if (!existing) return;
  const name = DEFAULT_TEMPLATES.find((t) => t.scenario === scenario)?.name ?? scenario;
  throw badRequest(`已有「${name}」範本，請直接編輯現有範本，不要重複建立。`);
}

/** 寫入範本時違反預設情境唯一索引（23505）→ 轉成同一句 400，別讓它
 *  變成 500。 */
export function isDefaultTemplateConflict(error: unknown): boolean {
  return getDbErrorInfo(error).code === "23505";
}

/* -------------------------------------------------- 手動提醒紀錄（§12.7） */

/**
 * 提醒寄送成功後才寫：inactiveFirstNotifiedAt 重設為本次寄送時間（重寄＝
 * 重設 7 天寬限期）、inactiveReminderCount +1、清除舊自動排程殘留
 * deletionScheduledAt（此後永不寫入）。寄送失敗不寫，旗標不變。
 * inactiveSecondNotifiedAt 始終不用。
 */
export async function recordManualReminder(userId: string, now = new Date(), actorId?: string | null): Promise<void> {
  await db
    .update(users)
    .set({
      inactiveFirstNotifiedAt: now,
      inactiveReminderCount: sql`${users.inactiveReminderCount} + 1`,
      deletionScheduledAt: null,
      updatedAt: now,
    })
    .where(eq(users.userId, userId));
  await upsertDeletionCaseOnWarning(userId, now, actorId ?? null);
}

/**
 * 警告信寄出成功 → 待刪除案件開始（或重設）7 天倒數。所有警告路徑都經過
 * recordManualReminder（大量寄送 inactivity_warning、單封帳號通知、待刪除
 * 清單的寄警告信），所以案件在這裡統一建立，不會漏。重寄警告信＝倒數
 * 重設、清除先前的刪除前通知狀態（要重新走 30 分鐘通知那一步）。
 * 案件表還沒建好（0232 未跑）時只記 log，不擋提醒紀錄本身。
 */
export async function upsertDeletionCaseOnWarning(userId: string, now = new Date(), actorId: string | null = null): Promise<void> {
  try {
    const user = (await db.select({ displayName: users.displayName, email: users.email, novaId: users.novaId }).from(users).where(eq(users.userId, userId)).limit(1))[0];
    if (!user) return;
    const deadlineAt = new Date(now.getTime() + INACTIVE_REMINDER_GRACE_DAYS * DAY_MS);
    await db
      .insert(accountDeletionCases)
      .values({
        userId,
        displayName: user.displayName,
        email: user.email,
        novaId: user.novaId,
        status: "warning",
        reason: "久未登入，經提醒後仍未回來，由管理員決定刪除",
        warningSentAt: now,
        deadlineAt,
        createdBy: actorId,
      })
      .onConflictDoUpdate({
        target: accountDeletionCases.userId,
        targetWhere: sql`${accountDeletionCases.status} IN ('warning', 'pre_delete_notice_sent')`,
        set: {
          displayName: user.displayName,
          email: user.email,
          novaId: user.novaId,
          status: "warning",
          warningSentAt: now,
          deadlineAt,
          loginAfterWarningAt: null,
          preDeleteNoticeSentAt: null,
          cancelledAt: null,
          updatedAt: now,
        },
      });
  } catch (error) {
    console.error("[mailing] failed to upsert deletion case on warning", { userId, error });
  }
}

/* ------------------------------------------------------ 不活躍名單 */

export interface InactiveListUser {
  id: string;
  name: string;
  email: string;
  novaId: string;
  grade: number;
  schoolLevel: string;
  tier: string;
  status: string;
  lastActivity: string;
  daysInactive: number;
  inactiveFirstNotifiedAt: string | null;
  inactiveReminderCount: number;
  daysSinceReminder: number | null;
  deletionScheduledAt: string | null;
  flag: InactiveFlag;
  userUrl: string;
}

export interface InactiveCounts {
  reminderCandidates: number;
  inReminderWindow: number;
  deletionCandidates: number;
}

const INACTIVE_FLAG_FILTERS: Record<string, InactiveFlag> = {
  reminder: "reminder-candidate",
  window: "in-window",
  deletion: "deletion-candidate",
};

/** 不活躍名單：母體為 status = "active" 且 role = "student" 且 isSystem = false，
 *  只回傳 daysInactive >= 30 者（flag=all 時亦然）。deletionScheduledAt 原值
 *  照實回傳，僅供顯示「舊自動排程（已失效）」，不參與旗標計算。
 *  「blocked」（能否刪除）不在此預先計算：刪除的唯一權威是既有
 *  POST /admin/users/bulk（action: "delete_account"）。 */
export async function listInactiveUsers(input: {
  flag?: string;
  q?: string;
  page?: number;
  pageSize?: number;
  now?: Date;
}): Promise<{ users: InactiveListUser[]; total: number; page: number; pageSize: number; counts: InactiveCounts }> {
  const now = input.now ?? new Date();
  const page = Math.max(1, input.page ?? 1);
  const pageSize = Math.min(50, Math.max(10, input.pageSize ?? 25));
  const q = (input.q ?? "").trim();
  const like = `%${q}%`;
  const cutoff = new Date(now.getTime() - INACTIVE_REMINDER_DAYS * DAY_MS);
  const lastActivityExpr = sql<Date>`greatest(${users.lastLoginAt}, ${users.lastSeenAt}, ${users.createdAt})`;
  const rows = await db
    .select({
      userId: users.userId,
      novaId: users.novaId,
      email: users.email,
      displayName: users.displayName,
      status: users.status,
      lastLoginAt: users.lastLoginAt,
      lastSeenAt: users.lastSeenAt,
      createdAt: users.createdAt,
      inactiveReminderCount: users.inactiveReminderCount,
      inactiveFirstNotifiedAt: users.inactiveFirstNotifiedAt,
      deletionScheduledAt: users.deletionScheduledAt,
      grade: userSettings.grade,
      schoolLevel: userSettings.schoolLevel,
      tier: memberships.tier,
      lastActivity: lastActivityExpr,
    })
    .from(users)
    .leftJoin(userSettings, eq(userSettings.userId, users.userId))
    .leftJoin(memberships, eq(memberships.userId, users.userId))
    .where(
      and(
        eq(users.status, "active"),
        eq(users.role, "student"),
        eq(users.isSystem, false),
        sql`${lastActivityExpr} <= ${cutoff}`,
        q ? or(ilike(users.novaId, like), ilike(users.email, like), ilike(users.displayName, like)) : sql`true`,
      ),
    )
    .orderBy(sql`${lastActivityExpr} asc`);
  const counts: InactiveCounts = { reminderCandidates: 0, inReminderWindow: 0, deletionCandidates: 0 };
  const mapped: InactiveListUser[] = rows.map((row) => {
    const flag = flagForUser(
      {
        lastLoginAt: row.lastLoginAt,
        lastSeenAt: row.lastSeenAt,
        createdAt: row.createdAt,
        inactiveReminderCount: row.inactiveReminderCount ?? 0,
        inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt,
      },
      now,
    );
    if (flag === "reminder-candidate") counts.reminderCandidates += 1;
    else if (flag === "in-window") counts.inReminderWindow += 1;
    else if (flag === "deletion-candidate") counts.deletionCandidates += 1;
    const lastActivity = lastActivityOf({ lastLoginAt: row.lastLoginAt, lastSeenAt: row.lastSeenAt, createdAt: row.createdAt });
    return {
      id: row.userId,
      name: row.displayName,
      email: row.email,
      novaId: row.novaId,
      grade: row.grade ?? 1,
      schoolLevel: row.schoolLevel ?? "junior",
      tier: row.tier ?? "free",
      status: row.status,
      lastActivity: lastActivity.toISOString(),
      daysInactive: daysInactiveOf({ lastLoginAt: row.lastLoginAt, lastSeenAt: row.lastSeenAt, createdAt: row.createdAt }, now),
      inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt?.toISOString() ?? null,
      inactiveReminderCount: row.inactiveReminderCount ?? 0,
      daysSinceReminder: daysSinceReminderOf({ inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt }, now),
      deletionScheduledAt: row.deletionScheduledAt?.toISOString() ?? null,
      flag,
      userUrl: `/admin/users/${row.userId}`,
    };
  });
  const wantedFlag = INACTIVE_FLAG_FILTERS[input.flag ?? "all"];
  const filtered = wantedFlag ? mapped.filter((u) => u.flag === wantedFlag) : mapped;
  return {
    users: filtered.slice((page - 1) * pageSize, page * pageSize),
    total: filtered.length,
    page,
    pageSize,
    counts,
  };
}

export async function getMailingOverview(now = new Date()) {
  const inactive = await listInactiveUsers({ flag: "all", page: 1, pageSize: 10, now });
  const [stale] = await db
    .select({ count: sql<number>`count(*)::int` })
    .from(users)
    .where(and(eq(users.status, "active"), eq(users.role, "student"), sql`${users.deletionScheduledAt} is not null`));
  const recent = await db
    .select({
      id: mailingBulkSends.id,
      scenario: mailingBulkSends.scenario,
      channel: mailingBulkSends.channel,
      status: mailingBulkSends.status,
      total: mailingBulkSends.total,
      sent: mailingBulkSends.sent,
      failed: mailingBulkSends.failed,
      createdAt: mailingBulkSends.createdAt,
    })
    .from(mailingBulkSends)
    .orderBy(desc(mailingBulkSends.createdAt))
    .limit(5);
  const templates = await listMailingTemplates();
  return {
    smtpConfigured: smtpConfigured(),
    pushConfigured: pushConfigured(),
    counts: {
      reminderCandidates: inactive.counts.reminderCandidates,
      inReminderWindow: inactive.counts.inReminderWindow,
      deletionCandidates: inactive.counts.deletionCandidates,
      totalInactive30d: inactive.total,
    },
    staleAutoScheduleCount: stale?.count ?? 0,
    recentBulkSends: recent,
    // 去重後的筆數：與範本管理看到的清單一致（重複列不算兩次）。
    templatesCount: templates.length,
  };
}

/* ------------------------------------------------------ 收件人解析 */

export interface MailingRecipientPreview {
  id: string;
  name: string;
  email: string;
  novaId: string;
}

/** audience（resolveAudience）與直接指定的 userIds 取聯集去重；只留找得到
 *  且 status = "active" 的使用者。audience 未指定時只取 userIds，不解析
 *  全體（舊預設 "all" 會讓「單一 Email／指定使用者」誤寄給所有人）。 */
export async function resolveMailingRecipients(input: {
  audience?: string;
  audienceIds: string[];
  userIds: string[];
}): Promise<{ ids: string[]; profiles: MailingRecipientPreview[]; warnings: string[] }> {
  const resolved = input.audience ? await resolveAudience(input.audience, input.audienceIds) : [];
  const ids = [...new Set([...resolved, ...input.userIds])];
  if (!ids.length) return { ids: [], profiles: [], warnings: [] };
  const rows = await db
    .select({ userId: users.userId, email: users.email, displayName: users.displayName, novaId: users.novaId })
    .from(users)
    .where(and(inArray(users.userId, ids), eq(users.status, "active")));
  const byId = new Map(rows.map((r) => [r.userId, r]));
  const profiles: MailingRecipientPreview[] = ids
    .map((id) => byId.get(id))
    .filter((r): r is NonNullable<typeof r> => Boolean(r))
    .map((r) => ({ id: r.userId, name: r.displayName, email: r.email, novaId: r.novaId }));
  const warnings: string[] = [];
  const noEmail = profiles.filter((p) => !p.email.trim()).length;
  if (noEmail > 0) warnings.push(`收件人中有 ${noEmail} 人無 email，將跳過`);
  return { ids: profiles.map((p) => p.id), profiles, warnings };
}

/* -------------------------------------------------- 範本預覽（generate） */

export async function generateTemplatePreview(
  templateId: string,
  input: { userId?: string; variables?: Record<string, string>; now?: Date },
): Promise<{ subject: string; body: string; html: string; missingVariables: string[] }> {
  const now = input.now ?? new Date();
  const template = (await db.select().from(mailingTemplates).where(eq(mailingTemplates.id, templateId)).limit(1))[0];
  if (!template) throw notFound("找不到範本");
  const user = input.userId
    ? (await db.select().from(users).where(eq(users.userId, input.userId)).limit(1))[0]
    : null;
  const values = user
    ? buildTemplateValues(user, input.variables ?? {}, now)
    : {
        name: "陳小明",
        novaId: "NV-XXXX-XXXX",
        email: "student@example.com",
        daysInactive: "42",
        lastActiveDate: todayStr(new Date(now.getTime() - 42 * DAY_MS)),
        deadlineDate: addDaysStr(todayStr(now), INACTIVE_REMINDER_GRACE_DAYS),
        loginLink: defaultLoginLink(),
        reason: "（範例原因）",
        supportLink: `${appBaseUrl()}/support`,
        questionBankLink: `${appBaseUrl()}/question-bank`,
        paperTitle: "高一英文 第一次段考",
        paperInfo: "高一・上學期・第一次段考・80 題",
        examName: "第一次段考",
        examDate: addDaysStr(todayStr(now), 14),
        proDays: "30",
        expiryDate: addDaysStr(todayStr(now), 30),
        novaAmount: "100",
        festivalName: "農曆新年",
        maintenanceDate: addDaysStr(todayStr(now), 3),
        maintenanceWindow: "凌晨 2:00–4:00（台北時間）",
        // 大改版全員信預覽範例值：只是預覽長相，不是真的兌換碼；真正寄送時
        // 由 Wei 貼上的體驗連結逐人產生追蹤連結帶入。
        experienceLink: `${appBaseUrl()}/experience/claim?preview=1`,
        experienceCode: "（寄送時帶入你產生的兌換碼）",
        claimDeadline: "領取期限以領取頁顯示為準，建議盡早領取。",
        ...(input.variables ?? {}),
      };
  const subject = renderTemplate(template.subject, values);
  const body = renderTemplate(template.body, values);
  return {
    subject: subject.rendered,
    body: body.rendered,
    html: mailingHtmlShell({ bodyHtml: body.rendered }),
    missingVariables: [...new Set([...subject.missingVariables, ...body.missingVariables])],
  };
}

/* -------------------------------------------------- 建立 bulk-send 任務 */

export type MailingBulkSendJob = {
  bulkSendId: string;
  variables?: Record<string, string>;
  link?: string;
  push?: boolean;
};

export async function startMailingBulkSend(input: {
  adminId: string;
  channel: "email" | "notification" | "both";
  scenario: string;
  templateId?: string | null;
  subject: string;
  body: string;
  audience?: string;
  audienceIds: string[];
  userIds: string[];
  variables?: Record<string, string>;
  link?: string;
  push?: boolean;
  sendAt?: Date | null;
  /** 活動（campaign）建立 hook：在任務建立後、排入佇列前呼叫，拿到已解析
   *  的收件人清單。hook 失敗會把任務標記 failed 並 throw，絕不寄出沒有
   *  成效追蹤的大改版信。 */
  onBulkSendCreated?: (input: { bulkSendId: string; recipients: MailingRecipientPreview[] }) => Promise<void>;
  enqueue: (job: { name: "mailing_bulk_send"; payload: Record<string, unknown>; uniqueKey: string; runAt?: Date }) => Promise<{ queued: boolean }>;
}): Promise<{ bulkSendId: string; queued: boolean; total: number; capped: boolean; status: string }> {
  if (input.channel !== "notification" && !smtpConfigured()) {
    throw badRequest("尚未設定 Gmail SMTP：SMTP_USER 與 SMTP_PASSWORD，無法寄信");
  }
  const { ids, profiles } = await resolveMailingRecipients({ audience: input.audience, audienceIds: input.audienceIds, userIds: input.userIds });
  if (!ids.length) throw badRequest("沒有收件人");
  const rows = await db
    .insert(mailingBulkSends)
    .values({
      templateId: input.templateId ?? null,
      scenario: input.scenario,
      channel: input.channel,
      subject: input.subject,
      body: input.body,
      audience: input.audience ?? "users",
      audienceIds: input.audienceIds,
      recipientIds: ids,
      status: "queued",
      total: ids.length,
      cap: MAILING_EMAILS_PER_RUN_CAP,
      createdBy: input.adminId,
    })
    .returning();
  const bulkSend = rows[0];
  if (input.onBulkSendCreated) {
    try {
      await input.onBulkSendCreated({ bulkSendId: bulkSend.id, recipients: profiles });
    } catch (error) {
      await db.update(mailingBulkSends).set({ status: "failed", error: "活動建立失敗，未寄出", updatedAt: new Date() }).where(eq(mailingBulkSends.id, bulkSend.id));
      throw error;
    }
  }
  const runAt = input.sendAt && input.sendAt > new Date() ? input.sendAt : undefined;
  const { queued } = await input.enqueue({
    name: "mailing_bulk_send",
    payload: { bulkSendId: bulkSend.id, variables: input.variables ?? {}, link: input.link, push: input.push },
    uniqueKey: `mailing-bulk:${bulkSend.id}`,
    runAt,
  });
  return { bulkSendId: bulkSend.id, queued, total: bulkSend.total, capped: bulkSend.total > bulkSend.cap, status: "queued" };
}

/* -------------------------------------------------- bulk-send 執行 */

export interface MailingRecipientProfile {
  userId: string;
  email: string;
  displayName: string;
  novaId: string;
  lastLoginAt: Date | null;
  lastSeenAt: Date | null;
  createdAt: Date;
  inactiveReminderCount: number;
  inactiveFirstNotifiedAt: Date | null;
}

export type MailingBulkSendRow = typeof mailingBulkSends.$inferSelect;

export interface MailingStore {
  getBulkSend(id: string): Promise<MailingBulkSendRow | null>;
  setRunning(id: string): Promise<void>;
  /** 已有一筆同 bulkSendId 且 status = "sent" 的 email log 的收件 email（小寫）。 */
  listSentEmailRecipients(bulkSendId: string): Promise<Set<string>>;
  getRecipient(userId: string): Promise<MailingRecipientProfile | null>;
  recordReminder(userId: string, now: Date, actorId?: string | null): Promise<void>;
  updateBulkSend(
    id: string,
    patch: { sent: number; failed: number; skipped: number; status: string; error?: string; completedAt?: Date | null },
  ): Promise<void>;
  /* 大改版活動（campaign）成效追蹤：選填，舊測試 fake store 不實作也不受影響。
     getCampaignId 回 null = 這次寄送沒有活動，走原本流程。 */
  getCampaignId?(bulkSendId: string): Promise<string | null>;
  prepareCampaignLinks?(input: { campaignId: string; userId: string; email: string }): Promise<{ experienceLink: string; openPixelUrl: string; experienceCode: string; claimDeadline: string }>;
  markCampaignSent?(campaignId: string, userId: string, now: Date): Promise<void>;
  markCampaignFailed?(campaignId: string, userId: string, now: Date): Promise<void>;
}

export const dbMailingStore: MailingStore = {
  async getBulkSend(id) {
    return (await db.select().from(mailingBulkSends).where(eq(mailingBulkSends.id, id)).limit(1))[0] ?? null;
  },

  async setRunning(id) {
    await db.update(mailingBulkSends).set({ status: "running", updatedAt: new Date() }).where(eq(mailingBulkSends.id, id));
  },

  async listSentEmailRecipients(bulkSendId) {
    const rows = await db
      .select({ recipient: emailMessageLogs.recipient })
      .from(emailMessageLogs)
      .where(
        and(
          eq(emailMessageLogs.kind, "mailing_bulk"),
          eq(emailMessageLogs.status, "sent"),
          sql`${emailMessageLogs.metadata}->>'mailingBulkSendId' = ${bulkSendId}`,
        ),
      );
    return new Set(rows.map((r) => r.recipient.toLowerCase()));
  },

  async getRecipient(userId) {
    const row = (await db.select().from(users).where(eq(users.userId, userId)).limit(1))[0];
    if (!row) return null;
    return {
      userId: row.userId,
      email: row.email,
      displayName: row.displayName,
      novaId: row.novaId,
      lastLoginAt: row.lastLoginAt,
      lastSeenAt: row.lastSeenAt,
      createdAt: row.createdAt,
      inactiveReminderCount: row.inactiveReminderCount ?? 0,
      inactiveFirstNotifiedAt: row.inactiveFirstNotifiedAt,
    };
  },

  async recordReminder(userId, now, actorId) {
    await recordManualReminder(userId, now, actorId);
  },

  async updateBulkSend(id, patch) {
    await db
      .update(mailingBulkSends)
      .set({ sent: patch.sent, failed: patch.failed, skipped: patch.skipped, status: patch.status, error: patch.error ?? "", completedAt: patch.completedAt ?? null, updatedAt: new Date() })
      .where(eq(mailingBulkSends.id, id));
  },

  async getCampaignId(bulkSendId) {
    const campaign = await getCampaignForBulkSend(bulkSendId);
    return campaign?.id ?? null;
  },

  async prepareCampaignLinks(input) {
    return prepareCampaignRecipientLinks(input);
  },

  async markCampaignSent(campaignId, userId, now) {
    await markCampaignRecipientSent(campaignId, userId, now);
  },

  async markCampaignFailed(campaignId, userId, now) {
    await markCampaignRecipientFailed(campaignId, userId, now);
  },
};

export type MailingEmailSender = (
  to: string,
  message: { subject: string; html: string; text: string },
  meta: { actorId: string | null; kind: string; displayName: string; metadata: Record<string, unknown>; origin?: "automatic" | "manual" },
) => Promise<{ sent: boolean; configured: boolean }>;

async function defaultSendEmail(
  to: string,
  message: { subject: string; html: string; text: string },
  meta: { actorId: string | null; kind: string; displayName: string; metadata: Record<string, unknown>; origin?: "automatic" | "manual" },
): Promise<{ sent: boolean; configured: boolean }> {
  return sendAccountEmail(to, message, meta);
}

export interface MailingBulkSendResult {
  bulkSendId: string;
  status: string;
  sent: number;
  failed: number;
  skipped: number;
  capped: boolean;
  detail: string;
}

/**
 * 執行一個 bulk-send 任務（queue.ts 的 mailing_bulk_send handler 只做轉呼叫）。
 *
 * - 冪等：status = "done" 直接回傳不重寄；email 靠同 bulkSendId＋同 recipient
 *   且 status = "sent" 的 emailMessageLogs 跳過，通知靠 notif_dedupe_uq。
 * - 單人失敗不中斷整批（catch 後記 failed + 1，繼續下一人）。
 * - Gmail 上限：每輪（單一任務的一次執行）最多寄 MAILING_EMAILS_PER_RUN_CAP
 *   封 email（計每次 sendAccountEmail 呼叫）；達到即停，任務 status =
 *   "partial_capped"，剩餘收件人由管理員隔天從同一任務續寄（resume 重新
 *   enqueue，走上述去重，不會重寄）。
 * - scenario = "inactivity_warning" 且 email 寄出成功後，立即對該使用者寫
 *   手動提醒紀錄（recordManualReminder：重設 7 天寬限期、次數 +1、清除舊
 *   自動排程殘留）。
 * - 通知通道的 link／push 與 send 端的 variables 覆寫由 job payload 攜帶
 *   （mailing_bulk_sends 表依規格 §12.2 沒有這些欄位）；缺省時 link 依
 *   scenario 預設（inactivity_warning → /login，其餘 → /dashboard），push 預設 true。
 */
export async function runMailingBulkSend(
  bulkSendId: string,
  opts: {
    now?: Date;
    store?: MailingStore;
    sendEmail?: MailingEmailSender;
    sendNotification?: (input: NotifyInput) => Promise<boolean>;
    notifyAdminsFn?: typeof notifyAdmins;
    job?: { variables?: Record<string, string>; link?: string; push?: boolean };
  } = {},
): Promise<MailingBulkSendResult> {
  const now = opts.now ?? new Date();
  const store = opts.store ?? dbMailingStore;
  const sendEmail = opts.sendEmail ?? defaultSendEmail;
  const sendNotification = opts.sendNotification ?? notify;
  const notifyAdminsFn = opts.notifyAdminsFn ?? notifyAdmins;
  const job = opts.job ?? {};
  const row = await store.getBulkSend(bulkSendId);
  if (!row) throw new Error(`找不到大量寄送任務 ${bulkSendId}`);
  if (row.status === "done") {
    return { bulkSendId: row.id, status: "done", sent: row.sent, failed: row.failed, skipped: row.skipped, capped: false, detail: `大量寄送 ${row.id} 已完成，不重複寄送` };
  }
  let sent = row.sent;
  let failed = row.failed;
  let skipped = row.skipped;
  const wantsEmail = row.channel === "email" || row.channel === "both";
  const wantsNotification = row.channel === "notification" || row.channel === "both";
  const link = typeof job.link === "string" && job.link ? job.link : row.scenario === "inactivity_warning" ? "/login" : "/dashboard";
  const push = job.push !== false;
  try {
    await store.setRunning(row.id);
    const sentEmails = await store.listSentEmailRecipients(row.id);
    /* 大改版活動：有 campaign 才做逐人追蹤連結／開信圖／成效記錄；
       查不到 campaign（一般寄送）完全走原本流程。查 campaign 失敗時
       若 scenario 是大改版就直接失敗，不要寄出無法追蹤、連結可能錯誤的信。 */
    let campaignId: string | null = null;
    if (store.getCampaignId) {
      try {
        campaignId = await store.getCampaignId(row.id);
      } catch (error) {
        if (row.scenario === "redesign_announcement") throw error;
        console.error("[mailing] campaign lookup failed", { bulkSendId: row.id, error });
      }
    }
    if (row.scenario === "redesign_announcement" && wantsEmail && !campaignId) {
      throw new Error("大改版全員信找不到活動紀錄，已停止寄送（請從寄件專區重新寄送，不要直接續寄舊任務）");
    }
    let emailAttempts = 0;
    let capped = false;
    for (const userId of row.recipientIds) {
      if (capped) break;
      const profile = await store.getRecipient(userId);
      if (!profile) {
        failed += 1;
        console.error("[mailing] bulk-send recipient missing", { bulkSendId: row.id, userId });
        continue;
      }
      let values = buildTemplateValues(profile, job.variables ?? {}, now);
      let openPixelUrl = "";
      const willEmail = wantsEmail && profile.email.trim() && !sentEmails.has(profile.email.toLowerCase());
      if (campaignId && willEmail && store.prepareCampaignLinks) {
        const links = await store.prepareCampaignLinks({ campaignId, userId: profile.userId, email: profile.email });
        values = { ...values, experienceLink: links.experienceLink, experienceCode: links.experienceCode, claimDeadline: links.claimDeadline };
        openPixelUrl = links.openPixelUrl;
      }
      const subject = renderTemplate(row.subject, values).rendered;
      const body = renderTemplate(row.body, values).rendered;
      if (wantsEmail) {
        if (!profile.email.trim()) {
          failed += 1;
        } else if (sentEmails.has(profile.email.toLowerCase())) {
          skipped += 1;
        } else {
          if (emailAttempts >= row.cap) {
            capped = true;
            break;
          }
          emailAttempts += 1;
          try {
            const pixel = openPixelUrl ? `<img src="${openPixelUrl}" width="1" height="1" alt="" style="display:none" />` : "";
            const result = await sendEmail(
              profile.email,
              { subject, html: mailingHtmlShell({ bodyHtml: body + pixel }), text: htmlToText(body) },
              { actorId: row.createdBy, kind: "mailing_bulk", origin: "manual", displayName: profile.displayName, metadata: { mailingBulkSendId: row.id, templateId: row.templateId, scenario: row.scenario, ...(campaignId ? { campaignId } : {}) } },
            );
            if (result.sent) {
              sent += 1;
              sentEmails.add(profile.email.toLowerCase());
              if (campaignId && store.markCampaignSent) {
                try { await store.markCampaignSent(campaignId, profile.userId, now); }
                catch (error) { console.error("[mailing] failed to mark campaign sent", { bulkSendId: row.id, userId: profile.userId, error }); }
              }
              if (row.scenario === "inactivity_warning") {
                try {
                  await store.recordReminder(profile.userId, now, row.createdBy);
                } catch (error) {
                  console.error("[mailing] failed to record manual reminder", { bulkSendId: row.id, userId: profile.userId, error });
                }
              }
            } else {
              failed += 1;
              if (campaignId && store.markCampaignFailed) {
                try { await store.markCampaignFailed(campaignId, profile.userId, now); } catch { /* 成效記錄失敗不影響寄送結果 */ }
              }
            }
          } catch (error) {
            failed += 1;
            if (campaignId && store.markCampaignFailed) {
              try { await store.markCampaignFailed(campaignId, profile.userId, now); } catch { /* 同上 */ }
            }
            console.error("[mailing] bulk-send email failed", { bulkSendId: row.id, userId: profile.userId, error });
          }
        }
      }
      if (wantsNotification) {
        try {
          const created = await sendNotification({
            userId: profile.userId,
            kind: "mailing_bulk",
            title: subject,
            body,
            link,
            push,
            dedupeKey: `mailing-bulk:${row.id}:${profile.userId}`,
          });
          if (created) sent += 1;
          else skipped += 1;
        } catch (error) {
          failed += 1;
          console.error("[mailing] bulk-send notification failed", { bulkSendId: row.id, userId: profile.userId, error });
        }
      }
    }
    const status = capped ? "partial_capped" : "done";
    const sentEmailTotal = sentEmails.size;
    const remaining = Math.max(0, row.total - sentEmailTotal);
    await store.updateBulkSend(row.id, { sent, failed, skipped, status, completedAt: capped ? null : now });
    const detail = capped
      ? `大量寄送已達單輪上限 ${row.cap}：已寄 ${sentEmailTotal}／共 ${row.total}，剩餘 ${remaining} 人請明天再從同一任務續寄`
      : `大量寄送 ${row.id} 完成：成功 ${sent}，失敗 ${failed}，跳過 ${skipped}`;
    try {
      await notifyAdminsFn({
        kind: "mailing_bulk_done",
        title: "大量寄送完成",
        body: capped
          ? `大量寄送已達單輪上限 ${row.cap}：已寄 ${sentEmailTotal}／共 ${row.total}，剩餘 ${remaining} 人請明天再從同一任務續寄。`
          : `大量寄送完成：成功 ${sent}，失敗 ${failed}，跳過 ${skipped}，共 ${row.total} 位收件人。`,
        link: "/admin/mailing",
        dedupeKey: `mailing-bulk-done:${row.id}:${status}`,
      });
    } catch (error) {
      console.error("[mailing] failed to notify admins of bulk-send completion", { bulkSendId: row.id, error });
    }
    return { bulkSendId: row.id, status, sent, failed, skipped, capped, detail };
  } catch (error) {
    const message = error instanceof Error ? error.message.slice(0, 300) : "unknown";
    try {
      await store.updateBulkSend(row.id, { sent, failed, skipped, status: "failed", error: message, completedAt: null });
    } catch {
      /* 失敗紀錄本身失敗時不掩蓋原始錯誤 */
    }
    throw error;
  }
}
