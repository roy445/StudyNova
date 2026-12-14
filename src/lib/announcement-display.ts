/**
 * 公告顯示共用邏輯（純函式，可單元測試）。
 *
 * 後台存的是英文代碼（category=general、importance=critical…），學生端
 * 一律在這裡翻成中文，不可把原始代碼直接印到畫面上。CTA 連結也統一在
 * 這裡解析：ctaUrl 優先、link 次之，只允許站內路徑與 http(s)，擋掉
 * javascript: / data: 這類危險 scheme（後台欄位是自由文字）。
 */

export type AnnouncementDisplayItem = {
  title?: string;
  body?: string;
  link?: string | null;
  ctaLabel?: string | null;
  ctaUrl?: string | null;
  importance?: string | null;
  category?: string | null;
  announcementType?: string | null;
  pinned?: boolean | null;
  startsAt?: string | Date | null;
  endsAt?: string | Date | null;
};

const CATEGORY_LABELS: Record<string, string> = {
  general: "一般公告",
  feature: "新功能",
  update: "系統更新",
  release: "版本更新",
  exam: "考試資訊",
  challenge: "挑戰與競賽",
  activity: "活動",
  reward: "獎勵與 Pro",
  system: "系統與維護",
  maintenance: "系統維護",
  policy: "規則與政策",
  ai: "AI",
  pwa: "PWA",
  security: "安全",
};

const TYPE_LABELS: Record<string, string> = {
  general: "一般公告",
  feature: "新功能",
  update: "系統更新",
  release: "版本更新",
  maintenance: "系統維護",
  exam: "段考",
  activity: "活動",
  ai: "AI",
  pwa: "PWA",
  security: "安全",
};

const IMPORTANCE_LABELS: Record<string, string> = {
  low: "一般公告",
  normal: "公告",
  high: "重要公告",
  critical: "重要公告",
};

export function announcementCategoryLabel(category: string | null | undefined): string {
  const key = (category ?? "").trim().toLowerCase();
  if (!key) return "一般公告";
  // 未知代碼不要原樣印英文；已經是中文就照用。
  return CATEGORY_LABELS[key] ?? (/[\u4e00-\u9fff]/.test(category ?? "") ? (category as string) : "一般公告");
}

export function announcementTypeLabel(type: string | null | undefined): string {
  const key = (type ?? "").trim().toLowerCase();
  if (!key) return "公告";
  return TYPE_LABELS[key] ?? (/[\u4e00-\u9fff]/.test(type ?? "") ? (type as string) : "公告");
}

/** 與 dashboard 跑馬燈同一套「重要」定義：置頂或 high/critical。 */
export function isImportantAnnouncement(item: Pick<AnnouncementDisplayItem, "importance" | "pinned">): boolean {
  return Boolean(item.pinned) || item.importance === "high" || item.importance === "critical";
}

export function announcementImportanceLabel(item: Pick<AnnouncementDisplayItem, "importance" | "pinned">): string {
  if (isImportantAnnouncement(item)) return "重要公告";
  return IMPORTANCE_LABELS[(item.importance ?? "normal").toLowerCase()] ?? "公告";
}

/**
 * 只允許站內路徑（/ 開頭、非 //）與 http(s) 絕對網址。
 * 回傳 null 代表不可用（空值、javascript:、data:、相對路徑等）。
 */
export function safeAnnouncementUrl(raw: string | null | undefined): string | null {
  const value = (raw ?? "").trim();
  if (!value) return null;
  if (value.startsWith("/") && !value.startsWith("//") && !value.startsWith("/\\")) return value;
  try {
    const url = new URL(value);
    if (url.protocol === "https:" || url.protocol === "http:") return url.toString();
  } catch {
    return null;
  }
  return null;
}

export function isExternalAnnouncementUrl(url: string): boolean {
  return /^https?:\/\//i.test(url);
}

export type AnnouncementCta = { href: string; label: string; external: boolean };

/**
 * CTA 解析：後台「CTA URL」優先，留空才沿用「點擊後跳轉頁面」link。
 * link 預設值 /dashboard 又沒填 CTA 文字時不顯示按鈕（避免每則公告都
 * 多一顆沒意義的「前往功能」）；有填 CTA 文字就照顯示，連 /dashboard 也是。
 */
export function resolveAnnouncementCta(item: AnnouncementDisplayItem): AnnouncementCta | null {
  const label = (item.ctaLabel ?? "").trim();
  const href = safeAnnouncementUrl(item.ctaUrl) ?? safeAnnouncementUrl(item.link);
  if (!href) return null;
  if (!label && href === "/dashboard") return null;
  return { href, label: label || "前往查看 →", external: isExternalAnnouncementUrl(href) };
}

/** 圖片網址同樣只允許站內路徑或 http(s)，擋 data:/javascript:。 */
export function safeAnnouncementImage(raw: string | null | undefined): string | null {
  return safeAnnouncementUrl(raw);
}

export type BodySegment = { kind: "text"; text: string } | { kind: "url"; text: string; href: string };

const URL_PATTERN = /https?:\/\/[^\s<>"'）】」』]+/g;
const TRAILING_PUNCT = /[.,;:!?，。；：！？、）】」』]+$/;

/** 把內文切成文字/網址段落，讓網址可點、可複製；句尾標點不吃進網址。 */
export function linkifyAnnouncementBody(body: string): BodySegment[] {
  const segments: BodySegment[] = [];
  let last = 0;
  for (const match of body.matchAll(URL_PATTERN)) {
    const raw = match[0];
    const trimmed = raw.replace(TRAILING_PUNCT, "");
    const start = match.index ?? 0;
    if (start > last) segments.push({ kind: "text", text: body.slice(last, start) });
    if (trimmed) segments.push({ kind: "url", text: trimmed, href: trimmed });
    const rest = raw.slice(trimmed.length);
    if (rest) segments.push({ kind: "text", text: rest });
    last = start + raw.length;
  }
  if (last < body.length) segments.push({ kind: "text", text: body.slice(last) });
  return segments.length ? segments : [{ kind: "text", text: body }];
}

/** 列表/輪播摘要：去掉 markdown 記號與網址，壓成一行。 */
export function announcementExcerpt(body: string | null | undefined, max = 140): string {
  if (!body) return "";
  const flat = body
    .replace(/\[([^\]]+)\]\((?:https?:\/\/[^)]+|\/[^)]*)\)/g, "$1")
    .replace(/https?:\/\/\S+/g, "")
    .replace(/^#{1,6}\s+/gm, "")
    .replace(/\*\*([^*]+)\*\*/g, "$1")
    .replace(/__([^_]+)__/g, "$1")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/^\s*[-*+]\s+/gm, "")
    .replace(/^\s*>\s?/gm, "")
    .replace(/\s+/g, " ")
    .trim();
  if (flat.length <= max) return flat;
  return `${flat.slice(0, max).replace(/\s+\S*$/, "")}…`;
}

export function formatAnnouncementDate(value: string | Date | null | undefined): string {
  if (!value) return "";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "";
  return date.toLocaleString("zh-TW", {
    timeZone: "Asia/Taipei",
    year: "numeric",
    month: "numeric",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  });
}

export function formatAnnouncementDateOnly(value: string | Date | null | undefined): string {
  if (!value) return "";
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "";
  return date.toLocaleDateString("zh-TW", { timeZone: "Asia/Taipei", year: "numeric", month: "numeric", day: "numeric" });
}
