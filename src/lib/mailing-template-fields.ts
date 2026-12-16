/* 寄件專區「範本欄位對應」：選哪個範本，就只出現那個範本主旨／內文
 * 真正用到的 {{變數}} 欄位。以前寄送區把「登入連結＋寬限截止日」寫死
 * 給所有範本，選 Nova Pro 通知也要填寬限日期，就是這個 bug。
 *
 * 分三類：
 * - auto：每位收件人／系統自動帶入（姓名、Nova ID、Email、未登入天數、
 *   上次活動、客服連結），管理員不用填，也不該填（填了會蓋掉逐人資料）。
 * - system：大改版全員信的體驗連結／兌換碼／領取期限，由專用面板處理。
 * - manual：管理員要填的情境欄位，依變數給對應的中文標籤與輸入類型
 *   （Pro 天數是數字、Pro 到期日是日期、考卷名稱是文字…）。
 */

export type MailingFieldKind = "auto" | "system" | "manual";
export type MailingFieldInput = "text" | "number" | "date" | "url";

export interface MailingTemplateField {
  name: string;
  label: string;
  kind: MailingFieldKind;
  input: MailingFieldInput;
  required: boolean;
  hint?: string;
  placeholder?: string;
}

const AUTO_FIELDS: Record<string, string> = {
  name: "收件人姓名",
  novaId: "收件人 Nova ID",
  email: "收件人 Email",
  daysInactive: "未登入天數",
  lastActiveDate: "上次活動日期",
  supportLink: "客服中心連結",
};

const SYSTEM_FIELDS: Record<string, string> = {
  experienceLink: "PRO 體驗領取連結",
  experienceCode: "PRO 體驗兌換碼",
  claimDeadline: "領取期限說明",
};

interface ManualDef {
  label: string;
  input: MailingFieldInput;
  required: boolean;
  hint?: string;
  placeholder?: string;
}

const MANUAL_FIELDS: Record<string, ManualDef> = {
  deadlineDate: { label: "寬限截止日", input: "date", required: true, hint: "台北時間，預設提醒日＋7 天" },
  loginLink: { label: "登入連結", input: "url", required: true, hint: "信裡按鈕會連到這裡，預設登入頁" },
  questionBankLink: { label: "題庫連結", input: "url", required: true, hint: "信裡按鈕會連到這裡，預設題庫大雜燴" },
  paperTitle: { label: "考卷名稱", input: "text", required: true, placeholder: "例如：高一 上學期 第一次段考" },
  paperInfo: { label: "考卷資訊", input: "text", required: false, placeholder: "例如：高一・上學期・第一次段考・80 題" },
  examName: { label: "考試名稱", input: "text", required: true, placeholder: "例如：第一次段考" },
  examDate: { label: "考試日期", input: "date", required: true },
  proDays: { label: "Pro 資格天數", input: "number", required: true, placeholder: "例如：30" },
  expiryDate: { label: "Pro 到期日", input: "date", required: false, hint: "留空會依 Pro 天數自動算（今天＋天數）" },
  novaAmount: { label: "Nova 點數", input: "number", required: true, placeholder: "例如：100" },
  reason: { label: "原因", input: "text", required: false, placeholder: "例如：申訴審核通過" },
  festivalName: { label: "節慶名稱", input: "text", required: true, placeholder: "例如：農曆新年" },
  maintenanceDate: { label: "維護日期", input: "date", required: true },
  maintenanceWindow: { label: "維護時段", input: "text", required: true, placeholder: "例如：凌晨 2:00–4:00（台北時間）" },
};

const VARIABLE_RE = /\{\{\s*([A-Za-z0-9_]+)\s*\}\}/g;

/** 主旨＋內文實際用到的變數（依出現順序去重）。宣告了但沒用到的不算。 */
export function extractTemplateVariables(subject: string, body: string): string[] {
  const seen: string[] = [];
  for (const text of [subject, body]) {
    for (const match of text.matchAll(VARIABLE_RE)) {
      if (!seen.includes(match[1])) seen.push(match[1]);
    }
  }
  return seen;
}

export function mailingFieldFor(name: string): MailingTemplateField {
  if (name in AUTO_FIELDS) {
    return { name, label: AUTO_FIELDS[name], kind: "auto", input: "text", required: false, hint: "依每位收件人自動帶入，不用填" };
  }
  if (name in SYSTEM_FIELDS) {
    return { name, label: SYSTEM_FIELDS[name], kind: "system", input: "text", required: false, hint: "由上方體驗連結面板帶入，不用在這裡填" };
  }
  const def = MANUAL_FIELDS[name];
  if (def) return { name, kind: "manual", ...def };
  return { name, label: `變數 {{${name}}}`, kind: "manual", input: "text", required: true, hint: "自訂變數，寄送前請填寫" };
}

/** 這個範本（以目前編輯中的主旨／內文為準）要顯示的全部欄位。 */
export function mailingTemplateFields(subject: string, body: string): MailingTemplateField[] {
  return extractTemplateVariables(subject, body).map(mailingFieldFor);
}

/** 管理員要填的欄位（auto／system 不出現輸入框）。 */
export function manualMailingFields(subject: string, body: string): MailingTemplateField[] {
  return mailingTemplateFields(subject, body).filter((field) => field.kind === "manual");
}

/**
 * 組寄送變數：只送這個範本用得到的手填欄位（避免上一封的寬限日期之類
 * 殘留值混進下一封），並補上預設值與可推算的值。
 * - deadlineDate 留空 → 提醒日＋7 天（todayPlus7 由呼叫端以台北時間算好）
 * - loginLink／questionBankLink 留空 → 站內預設頁
 * - expiryDate 留空但有 proDays → 今天＋proDays 天
 */
export function buildMailingVariables(input: {
  subject: string;
  body: string;
  values: Record<string, string>;
  origin: string;
  todayPlusDays: (days: number) => string;
}): { variables: Record<string, string>; missing: MailingTemplateField[] } {
  const variables: Record<string, string> = {};
  const missing: MailingTemplateField[] = [];
  for (const field of manualMailingFields(input.subject, input.body)) {
    let value = (input.values[field.name] ?? "").trim();
    if (!value) {
      if (field.name === "deadlineDate") value = input.todayPlusDays(7);
      else if (field.name === "loginLink") value = `${input.origin}/login`;
      else if (field.name === "questionBankLink") value = `${input.origin}/question-bank`;
      else if (field.name === "expiryDate") {
        const days = Number(input.values.proDays);
        if (Number.isFinite(days) && days > 0) value = input.todayPlusDays(Math.floor(days));
      }
    }
    if (value) variables[field.name] = value;
    else if (field.required) missing.push(field);
  }
  return { variables, missing };
}
