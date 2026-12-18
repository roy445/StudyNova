import nodemailer from "nodemailer";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { emailMessageLogs } from "@/db/schema";

/** 寄送來源：automatic＝系統自動寄出（驗證碼、重設密碼、排程公告等）；
 *  manual＝管理員在後台手動寄出。每一封都寫進寄送紀錄並標記來源，
 *  Wei 在後台看得到全部，不可以有沒紀錄的信。 */
export type EmailOrigin = "automatic" | "manual";

export function deriveEmailOrigin(metadata: { actorId?: string | null; origin?: EmailOrigin }): EmailOrigin {
  if (metadata.origin) return metadata.origin;
  return metadata.actorId ? "manual" : "automatic";
}

export type AccountEmailKind = "reactivate" | "password_reset" | "pro_reward" | "inactivity_warning" | "email_verification" | "pending_registration_reminder";

type EmailMessage = { subject: string; html: string; text: string };

function escapeHtml(value: string) {
  return value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[char] ?? char));
}

/* ------------------------------------------------------ 品牌信件版式 */

/* 站外絕對網址：信件裡的圖片一定要用絕對網址，收件端才抓得到。 */
export const DEFAULT_APP_URL = "https://study-nova-psi.vercel.app";

export function appBaseUrl(): string {
  return (process.env.NEXT_PUBLIC_APP_URL ?? DEFAULT_APP_URL).replace(/\/$/, "");
}

/** 站上公開圖片的絕對網址（信件用）。 */
export function brandAssetUrl(path: string): string {
  return `${appBaseUrl()}${path}`;
}

/* 品牌識別：LOGO＝方形標誌（PNG，各家信箱都支援）；IP＝Novi 頭像
   （/brand/novi-stellar-avatar.png，全站 Novi 頭像同一張）。 */
export const STUDY_NOVA_LOGO_URL = "/brand/studynova-logo-sn-mark.png";
export const STUDY_NOVA_NOVI_AVATAR_URL = "/brand/novi-stellar-avatar.png";
export const STUDY_NOVA_CONTACT_EMAIL = "r03259468@gmail.com";

/**
 * 全站共用的正式品牌信件版式（目前網站配色：白底、墨色字、青色主色）：
 * 信頭＝LOGO＋StudyNova 字標＋Novi 頭像，信尾＝團隊署名＋聯絡方式。
 * 圖片旁邊一定保留文字字標，圖片被信箱擋住時品牌名稱仍然看得到。
 * 寄件專區（mailingHtmlShell）與帳號／公告信件都走這一個版式。
 */

/** 信件內文清理（寄出時套用，資料庫裡的舊範本也適用）：
 *  - 備用連結保留（按鈕打不開時可複製到瀏覽器），但以小字、自動換行、
 *    低調底色呈現，不再用正文字級攤滿整個畫面。
 *  - 「請將下方連結貼到瀏覽器」統一成清楚的備用連結說明。 */
export function cleanEmailBodyHtml(html: string): string {
  let out = html
    // 大改版全員信舊範本的不活躍文案（寄給全部註冊者，不該假設對方很久沒回來）
    .replace(/如果您很久沒回來了，帳號與學習紀錄都還在，從 <a[^>]*>登入頁<\/a> 回來就能接著用。/g, "")
    .replace(/點按鈕後登入（或註冊）即可領取/g, "點按鈕後登入即可領取")
    .replace(/若按鈕無法使用，請將下方連結貼到瀏覽器：/g, "按鈕打不開時，複製下方備用連結到瀏覽器：")
    .replace(/如果按鈕無法使用，請將下方連結貼到瀏覽器：/g, "按鈕打不開時，複製下方備用連結到瀏覽器：")
    .replace(/按鈕打不開時，點這裡：/g, "按鈕打不開時，複製下方備用連結到瀏覽器：");
  out = out.replace(/(?<!href=")(?<!href=')https?:\/\/[^\s<"]+/g, (url) =>
    `<a href="${url}" style="display:block;margin-top:6px;padding:8px 10px;background:#f4faf9;border:1px solid #d7e5e1;border-radius:10px;color:#0b7a6b;font-size:11px;line-height:1.6;word-break:break-all;overflow-wrap:anywhere;text-align:left;text-decoration:none">${url}</a>`,
  );
  return out;
}

export function brandedEmailShell(input: { bodyHtml: string }): string {
  const logoUrl = brandAssetUrl(STUDY_NOVA_LOGO_URL);
  const noviUrl = brandAssetUrl(STUDY_NOVA_NOVI_AVATAR_URL);
  const siteUrl = appBaseUrl();
  return `<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="light"><meta name="supported-color-schemes" content="light"><style>@media only screen and (max-width:600px){.sn-outer{padding:8px!important;margin:12px auto!important}.sn-body{padding:22px 18px!important}.sn-head-l{padding-left:18px!important}.sn-head-r{padding-right:18px!important}.sn-foot{padding-left:18px!important;padding-right:18px!important}}</style></head><body style="margin:0;background:#eef6f4;font-family:Arial,'Noto Sans TC',sans-serif;color:#1e293b"><div class="sn-outer" style="max-width:620px;margin:32px auto;padding:12px"><div style="background:#ffffff;border:1px solid #d7e5e1;border-radius:24px;overflow:hidden"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;background:#ffffff;border-bottom:3px solid #0e9f8a"><tr><td class="sn-head-l" style="padding:20px 8px 20px 32px;vertical-align:middle"><img src="${logoUrl}" alt="StudyNova" width="48" height="48" style="display:block;border:0" /></td><td style="padding:20px 0;vertical-align:middle"><div style="font-size:24px;font-weight:800;color:#1e293b">Study<span style="color:#0e9f8a">Nova</span></div><div style="margin-top:4px;color:#475569;font-size:13px">讓學習更聰明，讓進步看得見</div></td><td class="sn-head-r" style="padding:20px 32px 20px 8px;vertical-align:middle;text-align:right"><img src="${noviUrl}" alt="Novi" width="56" height="56" style="display:block;border:0;border-radius:50%" /></td></tr></table><div class="sn-body" style="padding:32px;font-size:16px">${cleanEmailBodyHtml(input.bodyHtml)}</div><div class="sn-foot" style="padding:20px 32px;border-top:1px solid #e2e8f0"><p style="margin:0 0 4px;color:#1e293b;font-size:14px;font-weight:700">StudyNova 團隊 敬上</p><p style="margin:0;color:#475569;font-size:12px;line-height:1.7">讓學習更聰明，讓進步看得見</p></div><div class="sn-foot" style="padding:16px 32px 20px;color:#475569;font-size:12px;line-height:1.7">此信由 StudyNova 系統發送，請勿直接回覆。<br>聯絡我們：<a href="mailto:${STUDY_NOVA_CONTACT_EMAIL}" style="color:#0b7a6b">${STUDY_NOVA_CONTACT_EMAIL}</a>・<a href="${siteUrl}" style="color:#0b7a6b">study-nova-psi.vercel.app</a></div></div></div></body></html>`;}

export function accountEmailTemplate(input: { kind: AccountEmailKind; displayName: string; link: string; expiresText?: string; note?: string; resetCode?: string; resetCodeExpiresText?: string }) {
  const title = input.kind === "reactivate" ? "你的 StudyNova 帳號已重新啟動" : input.kind === "password_reset" ? "StudyNova 密碼重設通知" : input.kind === "inactivity_warning" ? "StudyNova 帳號即將永久刪除" : "你獲得了 StudyNova Pro 資格";
  const intro = input.kind === "reactivate" ? "恭喜你！你的 StudyNova 帳號已完成重新啟動，現在可以重新登入並繼續學習。" : input.kind === "password_reset" ? "我們收到密碼重設要求，請點擊下方按鈕設定新密碼。" : input.kind === "inactivity_warning" ? "我們注意到你的帳號已經很久沒有登入或使用 StudyNova。請在 7 天內重新登入保留帳號；逾期未登入，帳號與相關資料可能會被永久刪除，是否刪除由 StudyNova 管理員決定。" : "恭喜你！你已獲得 StudyNova Nova Pro 資格，點擊下方按鈕即可啟用。";
  const note = input.note ? `<p style="color:#526173;line-height:1.8">${escapeHtml(input.note)}</p>` : "";
  const expires = input.expiresText ? `<p style="color:#7b8794;font-size:13px">請注意：此連結將在 ${escapeHtml(input.expiresText)} 後失效，逾期後請回到登入頁重新寄送。</p>` : "";
  const buttonText = input.kind === "reactivate" ? "重新啟動帳號" : input.kind === "password_reset" ? "設定新密碼" : input.kind === "inactivity_warning" ? "立即重新登入" : "啟用 Pro 資格";
  const resetCodeBlock = input.kind === "password_reset" && input.resetCode ? `<div style="text-align:center;margin:24px 0;padding:20px;border:2px solid #0e9f8a;border-radius:16px;background:#f4faf9"><div style="font-size:13px;color:#64748b;margin-bottom:8px">在 StudyNova App 裡輸入這組驗證碼（不用點連結）</div><div style="font-size:40px;line-height:1.1;font-weight:900;letter-spacing:10px;color:#0b6fa4">${escapeHtml(input.resetCode)}</div><div style="font-size:13px;color:#64748b;margin-top:10px">驗證碼 ${escapeHtml(input.resetCodeExpiresText ?? "10 分鐘")}內有效，請勿提供給任何人</div></div><p style="color:#526173;line-height:1.8">已把 StudyNova 加入桌面／主畫面的話，建議直接開啟桌面上的 StudyNova App，點「忘記密碼」後輸入上方驗證碼與新密碼，全程都在 App 裡完成，不用跳到瀏覽器再退出重登。iPhone 的信件連結只會在 Safari 開啟，無法自動跳到主畫面 App，所以更建議用驗證碼。</p>` : "";
  const resetExtra = input.kind === "password_reset" ? `<p style="color:#526173;line-height:1.8">此連結只能使用一次。完成設定後，所有裝置都會被登出，請用新密碼重新登入。如果收件匣沒有看到這封信，請檢查<strong>垃圾郵件</strong>或<strong>促銷內容</strong>資料夾。若您沒有要求重設密碼，請忽略這封信，您的密碼不會被更改。</p>` : "";
  const html = brandedEmailShell({
    bodyHtml: `<p style="font-size:18px;font-weight:700">${escapeHtml(input.displayName)}，您好：</p><p style="color:#526173;line-height:1.8">${intro}</p>${note}<div style="text-align:center;margin:28px 0"><a href="${escapeHtml(input.link)}" style="display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700">${buttonText}</a></div>${resetCodeBlock}${expires}${resetExtra}<p style="color:#7b8794;font-size:13px;line-height:1.7">按鈕打不開時，複製下方備用連結到瀏覽器：${escapeHtml(input.link)}</p>`,
  });
  return { subject: `${title}｜StudyNova`, html, text: `${input.displayName}，您好：\n\n${intro}\n\n${input.kind === "password_reset" && input.resetCode ? `在 StudyNova App 裡輸入這組驗證碼（不用點連結）：${input.resetCode}\n驗證碼 ${input.resetCodeExpiresText ?? "10 分鐘"}內有效，請勿提供給任何人。已把 StudyNova 加入桌面／主畫面的話，直接開啟桌面上的 App，點「忘記密碼」後輸入驗證碼與新密碼即可； iPhone 連結只會在 Safari 開啟，無法自動跳到主畫面 App。\n\n` : ""}連結：${input.link}\n${input.expiresText ? `請注意：此連結將在 ${input.expiresText} 後失效，逾期後請回到登入頁重新寄送。` : ""}${input.kind === "password_reset" ? "\n此連結只能使用一次。完成設定後，所有裝置都會被登出，請用新密碼重新登入。如果收件匣沒有看到這封信，請檢查垃圾郵件或促銷內容資料夾。若您沒有要求重設密碼，請忽略這封信，您的密碼不會被更改。" : ""}` };
}

export function absoluteAppLink(link: string): string {
  // Email links must be absolute and in manifest scope so supported
  // Android/desktop PWAs can capture them into the installed app.
  if (/^https?:\/\//i.test(link)) return link;
  return `${appBaseUrl()}${link.startsWith("/") ? link : `/${link}`}`;
}

export function systemAnnouncementEmailTemplate(input: { displayName: string; title: string; body: string; link: string; category?: string; tags?: string[] }) {
  const link = absoluteAppLink(input.link);
  const tags = input.tags?.length ? `<div style="margin:18px 0">${input.tags.map((tag) => `<span style="display:inline-block;margin:0 6px 6px 0;padding:5px 10px;border-radius:999px;background:#d9f2ee;color:#0b7a6b;font-size:12px">#${escapeHtml(tag)}</span>`).join("")}</div>` : "";
  const categoryLabel = `<p style="margin:0 0 8px;color:#0b7a6b;font-size:13px;font-weight:700">${escapeHtml(input.category ?? "系統公告")}</p>`;
  const html = brandedEmailShell({
    bodyHtml: `<p style="font-size:14px;color:#526173">${escapeHtml(input.displayName)}，您好：</p>${categoryLabel}<h1 style="font-size:26px;line-height:1.35;color:#1e293b;margin:0 0 8px">${escapeHtml(input.title)}</h1>${tags}<p style="color:#526173;line-height:2;white-space:pre-line">${escapeHtml(input.body)}</p><div style="text-align:center;margin:30px 0"><a href="${escapeHtml(link)}" style="display:inline-block;padding:14px 26px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700">立即查看公告</a></div><p style="color:#7b8794;font-size:13px">按鈕打不開時，複製下方備用連結到瀏覽器：${escapeHtml(link)}</p>`,
  });
  return { subject: `📢 ${input.title}｜StudyNova`, html, text: `${input.displayName}，您好：\n\n${input.title}\n\n${input.body}\n\n立即查看：${link}\n\nStudyNova 敬上` };
}

export function accountLinkCopy(input: { kind: "password_reset" | "appeal" | "reactivate" | "pro_reward" | "nova_reward"; link: string; value?: number; expiresText?: string; reason?: string }) {
  const message = input.kind === "pro_reward"
    ? `恭喜你！你已獲得 Nova Pro ${input.value ?? 30} 天。\n原因：${input.reason ?? "StudyNova 學習獎勵"}`
    : input.kind === "nova_reward"
      ? `恭喜你！你已獲得 ${input.value ?? 100} Nova 點數。\n原因：${input.reason ?? "StudyNova 學習獎勵"}`
      : input.kind === "reactivate"
        ? `恭喜你！你的 StudyNova 帳號已重新啟動。\n原因：${input.reason ?? "申訴審核通過"}`
        : input.kind === "appeal"
          ? "如果你認為帳號遭到誤封，可以透過以下連結提交正式申訴。"
          : "請透過以下連結重設你的 StudyNova 密碼。";
  return `${message}\n\n連結：${input.link}${input.expiresText ? `\n請注意：此連結將在 ${input.expiresText} 後失效，逾期後請回到登入頁重新寄送。` : ""}\n\nStudyNova 敬上`;
}

export const PRO_RENEWAL_LETTER_SUBJECT = "StudyNova Nova Pro 續約完成";

/**
 * The Pro renewal letter email. The body is the admin-reviewed letter text,
 * verbatim — what the admin previews is exactly what the member receives.
 */
export function proRenewalLetterEmailTemplate(input: { displayName: string; letter: string }) {
  const html = brandedEmailShell({
    bodyHtml: `<p style="color:#526173;line-height:2;white-space:pre-line">${escapeHtml(input.letter)}</p>`,
  });
  return { subject: PRO_RENEWAL_LETTER_SUBJECT, html, text: input.letter };
}

function smtpConfig() {
  const user = process.env.SMTP_USER?.trim();
  const password = process.env.SMTP_PASSWORD?.replace(/\s/g, "");
  if (!user || !password) return null;
  const port = Number(process.env.SMTP_PORT ?? "465");
  return {
    host: process.env.SMTP_HOST ?? "smtp.gmail.com",
    port,
    secure: process.env.SMTP_SECURE ? process.env.SMTP_SECURE !== "false" : port === 465,
    auth: { user, pass: password },
    from: process.env.EMAIL_FROM ?? `StudyNova <${user}>`,
  };
}

export function smtpConfigured() {
  return Boolean(smtpConfig());
}

export function smtpFailureReason(error: unknown) {
  const err = (typeof error === "object" && error !== null ? error : {}) as Record<string, unknown>;
  const code = "code" in err ? String(err.code) : "UNKNOWN";
  const responseCode = typeof err.responseCode === "number" ? err.responseCode : Number(err.responseCode) || null;
  const response = String(err.response ?? err.message ?? "").slice(0, 500);
  const base = { code, responseCode, response };
  // 認證／連線先判：535 5.7.8 不能誤判成擋信。
  if (code === "EAUTH" || responseCode === 535) return { ...base, category: "auth", reason: "Gmail SMTP 認證失敗：請確認 SMTP_USER 是完整 Gmail 地址，SMTP_PASSWORD 是 16 位應用程式密碼，不是 Gmail 登入密碼" };
  if (code === "ECONNECTION" || code === "ESOCKET" || code === "ETIMEDOUT") return { ...base, category: "connection", reason: `Gmail SMTP 連線失敗（${code}）：請確認 SMTP_HOST、SMTP_PORT、SMTP_SECURE 與 Vercel Production 環境變數` };
  if (/4\.2\.2|5\.2\.2|out of storage|mailbox full|over quota/i.test(response) || responseCode === 452) return { ...base, category: "mailbox_full", reason: `收件人信箱已滿（${responseCode ?? 452}），這封沒寄到。不是寄件設定問題，不用改密碼或環境變數；對方清出空間後再寄。` };
  if (/5\.1\.[123]|user unknown|no such user|does not exist|disabled/i.test(response)) return { ...base, category: "address_invalid", reason: `收件地址不存在或已停用（${responseCode ?? 550}），這封沒寄到。先確認地址有沒有打錯，不要一直重寄同一地址。` };
  if (/4\.7\.0|5\.4\.5|rate limit|too many|quota exceeded.*send/i.test(response) || responseCode === 421) return { ...base, category: "rate_limited", reason: `寄送量暫時被限制（${responseCode ?? 421}），這封沒寄到。先停一下、稍後再寄，不要連續重試。` };
  if (/5\.7\./.test(response) || (responseCode !== null && responseCode >= 500)) return { ...base, category: "blocked", reason: `對方信箱擋下這封信（${responseCode ?? 550}），這封沒寄到。不是收件人信箱滿，也不是密碼問題。` };
  if (responseCode !== null && responseCode >= 400) return { ...base, category: "temporary", reason: "對方信箱伺服器暫時拒收，這封沒寄到。稍後再寄一次就好，不用改寄件設定。" };
  return { ...base, category: "unknown", reason: `寄信失敗（${code}）。原始回應已記在寄送紀錄，照那串代碼查，不要先改密碼。` };
}

/**
 * 寄信唯一入口。順序是刻意的：先把紀錄寫進 email_message_logs（status
 * pending），寫成功才真的寄，寄完再更新狀態。紀錄寫不進去就不寄——
 * 不可以有後台看不到的信（Wei 2026-12-15 要求：自動寄的也要進寄送紀錄）。
 * 代價：drizzle/0232 的 origin 欄位還沒跑之前寄信會被擋下並回報原因，
 * 所以 SQL 要在部署前／同時跑，不要先推程式。
 */
export async function sendAccountEmail(to: string, email: EmailMessage, metadata: { actorId?: string | null; kind?: string; displayName?: string; metadata?: Record<string, unknown>; redactBody?: boolean; origin?: EmailOrigin } = {}) {
  const loggedTextBody = metadata.redactBody ? "[信件內容已遮蔽：包含一次性驗證碼或重設連結]" : email.text;
  const loggedHtmlBody = metadata.redactBody ? "[信件內容已遮蔽：包含一次性驗證碼或重設連結]" : email.html;
  const origin = deriveEmailOrigin(metadata);
  const base = { actorId: metadata.actorId ?? null, recipient: to, displayName: metadata.displayName ?? "", kind: metadata.kind ?? "account", origin, subject: email.subject, textBody: loggedTextBody, htmlBody: loggedHtmlBody, metadata: metadata.metadata ?? {} };
  let logId: string;
  try {
    const [row] = await db.insert(emailMessageLogs).values({ ...base, status: "pending" }).returning({ id: emailMessageLogs.id });
    logId = row.id;
  } catch (error) {
    console.error("[email] message log insert failed; email NOT sent", error);
    return { sent: false, configured: smtpConfigured(), code: "EMAIL_LOG_FAILED", reason: "寄送紀錄寫入失敗，為了不寄出沒有紀錄的信，這封信已取消寄送。請確認資料庫與 drizzle/0232 是否已執行。" };
  }
  const finishLog = async (patch: Partial<typeof emailMessageLogs.$inferInsert>) => {
    try {
      await db.update(emailMessageLogs).set(patch).where(eq(emailMessageLogs.id, logId));
    } catch (error) {
      console.error("[email] message log update failed (pending record remains visible in admin)", { logId, error });
    }
  };
  const config = smtpConfig();
  if (!config) {
    await finishLog({ status: "not_configured", error: "SMTP_NOT_CONFIGURED" });
    return { sent: false, configured: false, reason: "尚未設定 Gmail SMTP：SMTP_USER 與 SMTP_PASSWORD", code: "SMTP_NOT_CONFIGURED" };
  }
  try {
    const transporter = nodemailer.createTransport({ host: config.host, port: config.port, secure: config.secure, auth: config.auth });
    const result = await transporter.sendMail({ from: config.from, to, subject: email.subject, html: email.html, text: email.text });
    await finishLog({ status: "sent", providerMessageId: result.messageId, sentAt: new Date() });
    return { sent: true, configured: true, id: result.messageId };
  } catch (error) {
    const failure = smtpFailureReason(error);
    await finishLog({ status: "failed", error: failure.reason, metadata: { ...(metadata.metadata ?? {}), code: failure.code, category: failure.category, responseCode: failure.responseCode, response: failure.response } });
    console.error("[email] Gmail SMTP send failed", { code: failure.code, host: config.host, port: config.port, secure: config.secure, userConfigured: Boolean(config.auth.user), fromConfigured: Boolean(config.from) });
    return { sent: false, configured: true, code: failure.code, reason: failure.reason };
  }
}

export async function sendPasswordResetEmail(input: { to: string; displayName: string; link: string; expiresText: string; resetCode?: string; resetCodeExpiresText?: string }) {
  // Reset link carries a single-use token: never persist it in email logs.
  return sendAccountEmail(
    input.to,
    accountEmailTemplate({ kind: "password_reset", displayName: input.displayName, link: input.link, expiresText: input.expiresText, resetCode: input.resetCode, resetCodeExpiresText: input.resetCodeExpiresText }),
    { kind: "password_reset", origin: "automatic", displayName: input.displayName, metadata: { linkRedacted: true, codeRedacted: Boolean(input.resetCode) }, redactBody: true },
  );
}


export function emailVerificationTemplate(input: { displayName: string; code: string; expiresMinutes: number }) {
  const subject = "StudyNova 註冊驗證碼";
  const html = brandedEmailShell({
    bodyHtml: `<p style="font-size:18px;font-weight:700">${escapeHtml(input.displayName)}，您好：</p>
<p style="color:#526173;line-height:1.8">感謝您註冊 StudyNova。請回到註冊頁面，輸入下方 6 位數驗證碼完成 Email 驗證。驗證完成後，帳號才會正式建立。</p>
<div style="text-align:center;margin:28px 0;padding:20px;border:2px solid #0e9f8a;border-radius:16px;background:#f4faf9">
  <div style="font-size:13px;color:#64748b;margin-bottom:8px">您的驗證碼</div>
  <div style="font-size:40px;line-height:1.1;font-weight:900;letter-spacing:10px;color:#0b6fa4">${escapeHtml(input.code)}</div>
  <div style="font-size:13px;color:#64748b;margin-top:10px">${input.expiresMinutes} 分鐘內有效，請勿提供給任何人</div>
</div>
<p style="color:#526173;line-height:1.8">如果收件匣沒有看到這封信，請檢查<strong>垃圾郵件</strong>或<strong>促銷內容</strong>資料夾。若您沒有註冊 StudyNova，請忽略這封信，不要把驗證碼提供給任何人。</p>`,
  });
  const text = `${input.displayName}，您好：\n\n感謝您註冊 StudyNova。請回到註冊頁面，輸入下方 6 位數驗證碼完成 Email 驗證。驗證完成後，帳號才會正式建立。\n\n驗證碼：${input.code}\n${input.expiresMinutes} 分鐘內有效，請勿提供給任何人。\n\n如果收件匣沒有看到這封信，請檢查垃圾郵件或促銷內容資料夾。若您沒有註冊 StudyNova，請忽略這封信，不要把驗證碼提供給任何人。\n\nStudyNova 團隊 敬上\n聯絡我們：${STUDY_NOVA_CONTACT_EMAIL}`;
  return { subject: `${subject}｜StudyNova`, html, text };
}

export async function sendEmailVerificationEmail(input: { to: string; displayName: string; code: string; expiresMinutes: number }) {
  return sendAccountEmail(
    input.to,
    emailVerificationTemplate(input),
    {
      kind: "email_verification",
      origin: "automatic",
      displayName: input.displayName,
      metadata: { codeRedacted: true },
      redactBody: true,
    },
  );
}

export const DEFAULT_PENDING_REGISTRATION_REMINDER_SUBJECT = "你的 StudyNova 註冊好像還差最後一步";
export const DEFAULT_PENDING_REGISTRATION_REMINDER_BODY = `{{name}}，您好：

我們發現你好像註冊到一半而已欸，是不是遇到什麼困難？你的 StudyNova 帳號還沒有完成 Email 驗證，所以目前還不算註冊成功，帳號也尚未正式建立。

請先檢查收件匣，也別忘了看看垃圾郵件或促銷內容資料夾，裡面應該有一封 StudyNova 寄出的 6 位數驗證碼信。找到後，回到註冊頁面輸入驗證碼就能完成註冊；如果驗證碼已經過期，也可以在註冊頁重新寄送一組新的。

繼續註冊：{{registerLink}}

如果還是卡住，或一直收不到驗證信，歡迎透過客服／回報問題頁面聯絡我們，我們會協助你處理：
{{supportLink}}

也可以直接寄信到 {{contactEmail}}。

如果你沒有註冊 StudyNova，請忽略這封信即可。

祝學習順利！`;

export function pendingRegistrationReminderTemplate(input: {
  displayName: string;
  subject?: string;
  body?: string;
}) {
  const registerLink = `${appBaseUrl()}/register`;
  const supportLink = `${appBaseUrl()}/support`;
  const subject = (input.subject?.trim() || DEFAULT_PENDING_REGISTRATION_REMINDER_SUBJECT).slice(0, 160);
  const rawBody = (input.body?.trim() || DEFAULT_PENDING_REGISTRATION_REMINDER_BODY)
    .replaceAll("{{name}}", input.displayName)
    .replaceAll("{{registerLink}}", registerLink)
    .replaceAll("{{supportLink}}", supportLink)
    .replaceAll("{{contactEmail}}", STUDY_NOVA_CONTACT_EMAIL)
    .slice(0, 8000);
  const paragraphs = rawBody
    .split(/\n{2,}/)
    .map((paragraph) => `<p style="color:#526173;line-height:1.9;white-space:pre-line">${escapeHtml(paragraph)}</p>`)
    .join("");
  const html = brandedEmailShell({
    bodyHtml: `${paragraphs}
<div style="text-align:center;margin:28px 0">
  <a href="${escapeHtml(registerLink)}" style="display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700;margin:0 4px 8px">回到註冊頁繼續</a>
  <a href="${escapeHtml(supportLink)}" style="display:inline-block;padding:14px 24px;background:#ffffff;color:#0b7a6b;text-decoration:none;border:2px solid #0e9f8a;border-radius:12px;font-weight:700;margin:0 4px 8px">聯絡客服／回報問題</a>
</div>`,
  });
  return { subject: `${subject}｜StudyNova`, html, text: `${rawBody}\n\nStudyNova 團隊 敬上\n聯絡我們：${STUDY_NOVA_CONTACT_EMAIL}` };
}

export async function sendPendingRegistrationReminderEmail(input: {
  to: string;
  displayName: string;
  subject?: string;
  body?: string;
  actorId?: string | null;
  pendingRegistrationId: string;
}) {
  return sendAccountEmail(
    input.to,
    pendingRegistrationReminderTemplate(input),
    {
      actorId: input.actorId ?? null,
      kind: "pending_registration_reminder",
      origin: "manual",
      displayName: input.displayName,
      metadata: { pendingRegistrationId: input.pendingRegistrationId },
    },
  );
}

/* ------------------------------------------------ 帳號刪除流程信件 */

/**
 * 刪除前通知信：管理員在待刪除清單按下刪除之前先寄這封——道歉、說明
 * 原因、告知帳號將在 30 分鐘內被刪除。寄出成功後後台才開放刪除按鈕
 * （見 src/server/deletion-flow.ts），順序由系統擋住，不靠人工記得。
 */
export function preDeleteNoticeEmailTemplate(input: { displayName: string; reason: string }) {
  const reason = input.reason.trim() || "帳號長時間未登入使用";
  const loginLink = `${appBaseUrl()}/login`;
  const supportLink = `${appBaseUrl()}/support`;
  const html = brandedEmailShell({
    bodyHtml: `<p style="font-size:18px;font-weight:700">${escapeHtml(input.displayName)}，您好：</p>
<p style="color:#526173;line-height:1.9">很抱歉，我們要通知您一件不太好的消息：您的 StudyNova 帳號即將被刪除。</p>
<p style="color:#526173;line-height:1.9">刪除原因：<strong>${escapeHtml(reason)}</strong>。我們先前已經寄過提醒信，希望您能回來登入保留帳號，但一直沒有等到您回來。為了整理長期未使用的帳號，管理員決定刪除這個帳號。</p>
<div style="text-align:center;margin:24px 0;padding:20px;border:2px solid #e5484d;border-radius:16px;background:#fff5f5">
  <div style="font-size:20px;font-weight:800;color:#c81e1e">您的帳號將在 30 分鐘內被刪除</div>
  <div style="font-size:13px;color:#64748b;margin-top:8px">刪除後，學習紀錄、作答進度與 Nova 點數都會一併移除，無法復原。</div>
</div>
<p style="color:#526173;line-height:1.9">如果您現在立刻登入，還有機會保住帳號；登入後請盡快透過客服中心聯絡我們，告訴我們您想保留帳號，我們會停止刪除。</p>
<div style="text-align:center;margin:28px 0">
  <a href="${escapeHtml(loginLink)}" style="display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700;margin:0 4px 8px">立即登入</a>
  <a href="${escapeHtml(supportLink)}" style="display:inline-block;padding:14px 24px;background:#ffffff;color:#0b7a6b;text-decoration:none;border:2px solid #0e9f8a;border-radius:12px;font-weight:700;margin:0 4px 8px">聯絡客服</a>
</div>
<p style="color:#526173;line-height:1.9">造成您的不便，我們真的很抱歉。如果帳號最後還是被刪除了，之後想再使用 StudyNova，隨時歡迎您重新註冊，我們會寄一封信附上註冊連結。</p>
<p style="color:#7b8794;font-size:13px;line-height:1.7">按鈕打不開時，複製下方備用連結到瀏覽器：${escapeHtml(loginLink)}</p>`,
  });
  const text = `${input.displayName}，您好：\n\n很抱歉，我們要通知您一件不太好的消息：您的 StudyNova 帳號即將被刪除。\n\n刪除原因：${reason}。我們先前已經寄過提醒信，希望您能回來登入保留帳號，但一直沒有等到您回來。為了整理長期未使用的帳號，管理員決定刪除這個帳號。\n\n您的帳號將在 30 分鐘內被刪除。刪除後，學習紀錄、作答進度與 Nova 點數都會一併移除，無法復原。\n\n如果您現在立刻登入，還有機會保住帳號；登入後請盡快透過客服中心聯絡我們，告訴我們您想保留帳號，我們會停止刪除。\n立即登入：${loginLink}\n聯絡客服：${supportLink}\n\n造成您的不便，我們真的很抱歉。如果帳號最後還是被刪除了，之後想再使用 StudyNova，隨時歡迎您重新註冊，我們會寄一封信附上註冊連結。\n\nStudyNova 團隊 敬上\n聯絡我們：${STUDY_NOVA_CONTACT_EMAIL}`;
  return { subject: "很抱歉，您的 StudyNova 帳號將在 30 分鐘內被刪除｜StudyNova", html, text };
}

/**
 * 刪除完成通知信：寫明已刪除的帳號名稱，下方附註冊連結，想再用可以
 * 重新註冊（待刪除流程刪除不留封鎖紀錄，同一個 Email 可以再註冊）。
 */
export function accountDeletedEmailTemplate(input: { displayName: string; novaId: string; reason: string }) {
  const reason = input.reason.trim() || "帳號長時間未登入使用";
  const registerLink = `${appBaseUrl()}/register`;
  const html = brandedEmailShell({
    bodyHtml: `<p style="font-size:18px;font-weight:700">${escapeHtml(input.displayName)}，您好：</p>
<p style="color:#526173;line-height:1.9">您的 StudyNova 帳號已經刪除完成。很抱歉造成您的不便，也謝謝您曾經使用 StudyNova。</p>
<div style="margin:24px 0;padding:20px;border:1px solid #e2e8f0;border-radius:16px;background:#f4faf9">
  <div style="font-size:13px;color:#64748b">已刪除帳號名稱</div>
  <div style="font-size:22px;font-weight:800;color:#1e293b;margin-top:4px">${escapeHtml(input.displayName)}</div>
  <div style="font-size:13px;color:#64748b;margin-top:6px">Nova ID：${escapeHtml(input.novaId)}・刪除原因：${escapeHtml(reason)}</div>
</div>
<p style="color:#526173;line-height:1.9">帳號的學習紀錄、作答進度與 Nova 點數都已一併移除，無法復原。如果您之後還想使用 StudyNova，歡迎重新註冊一個新帳號，重新開始學習：</p>
<div style="text-align:center;margin:28px 0">
  <a href="${escapeHtml(registerLink)}" style="display:inline-block;padding:14px 24px;background:#0e9f8a;color:white;text-decoration:none;border-radius:12px;font-weight:700">重新註冊 StudyNova</a>
</div>
<p style="color:#7b8794;font-size:13px;line-height:1.7">按鈕打不開時，複製下方備用連結到瀏覽器：${escapeHtml(registerLink)}</p>
<p style="color:#526173;line-height:1.9">如果您認為這次刪除有誤，或有任何疑問，歡迎回信或透過客服中心聯絡我們。</p>`,
  });
  const text = `${input.displayName}，您好：\n\n您的 StudyNova 帳號已經刪除完成。很抱歉造成您的不便，也謝謝您曾經使用 StudyNova。\n\n已刪除帳號名稱：${input.displayName}\nNova ID：${input.novaId}\n刪除原因：${reason}\n\n帳號的學習紀錄、作答進度與 Nova 點數都已一併移除，無法復原。如果您之後還想使用 StudyNova，歡迎重新註冊一個新帳號，重新開始學習：\n${registerLink}\n\n如果您認為這次刪除有誤，或有任何疑問，歡迎回信或透過客服中心聯絡我們。\n\nStudyNova 團隊 敬上\n聯絡我們：${STUDY_NOVA_CONTACT_EMAIL}`;
  return { subject: "您的 StudyNova 帳號已刪除｜StudyNova", html, text };
}
