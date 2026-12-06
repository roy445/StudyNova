/**
 * Shared "report a problem with context" helper.
 *
 * Any page can build a /support link that prefills the report form with the
 * page and the relevant details (document id, error message, timestamp…),
 * so the user never has to copy-paste a cryptic error themselves. The
 * support page shows exactly what will be sent; the user can edit it, add
 * their own words, or delete the prefilled block before sending.
 *
 * Query params (all optional, backward compatible with ?topic= and ?code=):
 *   topic   — prefilled report title
 *   code    — error code shown in the 錯誤代碼 field
 *   page    — human-readable page name, e.g. "英文閱讀器"
 *   from    — originating path, e.g. "/english-reader" (relative only)
 *   details — newline-joined detail lines for the prefilled message
 */

export type ReportLinkContext = {
  /** Prefilled report title (→ ?topic=). */
  title?: string;
  /** Error code shown in the 錯誤代碼 field (→ ?code=). */
  code?: string;
  /** Human-readable page name, e.g. "英文閱讀器". */
  page?: string;
  /** Originating path, e.g. "/english-reader". Must be a relative path. */
  from?: string;
  /** Detail lines shown in the prefilled message, e.g. "文件編號：…". */
  details?: string[];
};

/** Prefilled block cap — the description field allows 4000 chars. */
export const REPORT_PREFILL_MAX_CHARS = 3000;
const TITLE_MAX_CHARS = 100;
const DETAIL_LINE_MAX_CHARS = 600;

function clean(value: string | undefined | null): string {
  return (value ?? "").trim();
}

export function buildReportLink(ctx: ReportLinkContext): string {
  const params = new URLSearchParams();
  const title = clean(ctx.title).slice(0, TITLE_MAX_CHARS);
  if (title) params.set("topic", title);
  const code = clean(ctx.code).toUpperCase().slice(0, 40);
  if (code) params.set("code", code);
  const page = clean(ctx.page).slice(0, 80);
  if (page) params.set("page", page);
  const from = resolveReportPageUrl(ctx.from ?? null);
  if (from) params.set("from", from);
  const details = (ctx.details ?? [])
    .map((line) => clean(line).slice(0, DETAIL_LINE_MAX_CHARS))
    .filter(Boolean)
    .join("\n")
    .slice(0, REPORT_PREFILL_MAX_CHARS);
  if (details) params.set("details", details);
  const query = params.toString();
  return query ? `/support?${query}` : "/support";
}

/**
 * Only a plain relative path is accepted as an origin ("/english-reader").
 * Anything else (absolute URL, protocol-relative, javascript:, backslashes)
 * is ignored, so a crafted link cannot make a report claim a page it did
 * not come from.
 */
export function resolveReportPageUrl(from: string | null | undefined): string | null {
  if (!from) return null;
  const value = from.trim();
  if (!value.startsWith("/")) return null;
  if (value.startsWith("//")) return null;
  if (value.includes("://") || value.includes("\\")) return null;
  return value.slice(0, 200);
}

/**
 * Compose the description prefill from the /support query params.
 * Returns "" when there is no context, so the form stays exactly as it is
 * today. The block is clearly labelled as system-provided and stays under
 * the 4000-char description limit so the user always has room to type.
 */
export function formatReportPrefill(input: {
  page?: string | null;
  from?: string | null;
  details?: string | null;
}): string {
  const page = clean(input.page).slice(0, 80);
  const from = resolveReportPageUrl(input.from ?? null);
  const details = clean(input.details);
  if (!page && !from && !details) return "";
  const lines = ["【以下為系統自動帶入的問題資訊，可直接修改、補充或刪除】"];
  if (page || from) lines.push(`來源頁面：${page || "未提供"}${from ? `（${from}）` : ""}`);
  if (details) lines.push(details);
  const joined = lines.join("\n");
  if (joined.length <= REPORT_PREFILL_MAX_CHARS) return joined;
  return `${joined.slice(0, REPORT_PREFILL_MAX_CHARS)}\n…（內容過長，已截短）`;
}
