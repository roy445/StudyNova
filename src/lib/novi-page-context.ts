/**
 * 浮動 Novi 聊天室「目前頁面」上下文的客戶端工具（Wei 2026-12-13 13:14：
 * 點右下角直接開始對話，Novi 要看得到使用者正在看的頁面、幫他操作）。
 *
 * 同意規則（沿用站內資料「先同意再讀取」的原則）：第一次開啟浮動聊天室時，
 * 面板會先問「讓 Novi 看到這個頁面嗎？」；選了才記住選擇（localStorage，
 * 允許／不用都記住，不會每次都問），沒選之前絕對不讀頁面文字。關掉後可以
 * 再從面板標頭重新開啟。頁面文字每次送出時現抓現傳，不存在裝置上。
 */

export const NOVI_PAGE_CONSENT_KEY = "novi-page-consent";
export const NOVI_FLOATING_CONVERSATION_KEY = "novi-floating-conversation-id";

export type NoviPageConsent = "granted" | "declined" | null;

/** localStorage 不可用（無痕／被停用）時退回記憶體，避免整個聊天室壞掉。 */
const memoryStore = new Map<string, string>();
function safeStorage(): { getItem: (key: string) => string | null; setItem: (key: string, value: string) => void } {
  try {
    if (typeof window !== "undefined" && window.localStorage) return window.localStorage;
  } catch {
    /* localStorage unavailable: fall through to the in-memory store. */
  }
  return {
    getItem: (key) => memoryStore.get(key) ?? null,
    setItem: (key, value) => {
      memoryStore.set(key, value);
    },
  };
}

/** 使用者對「讓 Novi 看本頁」的總選擇：允許／不用／還沒問過。 */
export function readPageConsent(): NoviPageConsent {
  const value = safeStorage().getItem(NOVI_PAGE_CONSENT_KEY);
  return value === "granted" || value === "declined" ? value : null;
}

export function writePageConsent(value: "granted" | "declined"): void {
  safeStorage().setItem(NOVI_PAGE_CONSENT_KEY, value);
}

/** 浮動聊天室目前用的對話 id（重開面板／重新整理後接續同一個對話）。 */
export function readFloatingConversationId(): string | null {
  return safeStorage().getItem(NOVI_FLOATING_CONVERSATION_KEY);
}

export function writeFloatingConversationId(id: string): void {
  safeStorage().setItem(NOVI_FLOATING_CONVERSATION_KEY, id);
}

export const PAGE_TEXT_MAX_CHARS = 5000;

/** 清理頁面文字：每行去空白、去掉空行、超過上限在完整的一行處截斷。 */
export function cleanPageText(raw: string, maxChars = PAGE_TEXT_MAX_CHARS): string {
  const lines = (raw ?? "")
    .split("\n")
    .map((line) => line.replace(/[ \t]+/g, " ").trim())
    .filter(Boolean);
  const joined = lines.join("\n");
  if (joined.length <= maxChars) return joined;
  const cut = joined.slice(0, maxChars);
  const lastBreak = Math.max(cut.lastIndexOf("\n"), cut.lastIndexOf(" "));
  const trimmed = (lastBreak > maxChars * 0.5 ? cut.slice(0, lastBreak) : cut).trimEnd();
  return `${trimmed}\n…（頁面文字過長，只取前面 ${trimmed.length} 字）`;
}

export type CollectedPageContext = { url: string; title: string; text: string };

/**
 * 讀目前頁面的可見文字（<main> 裡的內容；浮動面板掛在 <main> 外面，
 * 所以不會把聊天室自己的文字讀進去）。沒有 <main> 或讀不到文字時回傳 null。
 */
/** 後台永遠不讀（Wei 2026-12-15）：/admin 與 /admin-access 的頁面文字不收集。 */
export function isAdminPath(pathname: string): boolean {
  return pathname === "/admin" || pathname.startsWith("/admin/") || pathname === "/admin-access" || pathname.startsWith("/admin-access/");
}

export function collectPageText(maxChars = PAGE_TEXT_MAX_CHARS): CollectedPageContext | null {
  if (typeof document === "undefined" || typeof window === "undefined") return null;
  if (isAdminPath(window.location.pathname)) return null;
  const main = document.querySelector("main");
  const text = cleanPageText(main?.innerText ?? "", maxChars);
  if (!text) return null;
  return { url: window.location.pathname, title: document.title, text };
}
