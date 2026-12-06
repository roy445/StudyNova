/**
 * Database error helpers.
 *
 * Drizzle wraps a failed query in DrizzleQueryError whose `.message` is only
 * the SQL text ("Failed query: ... params: ...") — the real Postgres error
 * (code + message) hides in `.cause`. These helpers unwrap it so a stored
 * failure reason names the real cause, and classify transient connection
 * errors (Neon free-tier compute waking from suspend, stale pooled
 * connections, brief pool pressure) so the queue retries them instead of
 * failing the document at once.
 */

type ErrorLike = {
  message?: unknown;
  code?: unknown;
  cause?: unknown;
};

/** Postgres codes that are safe to retry: connection loss, shutdown, too many connections, timeout, serialization/deadlock. */
const TRANSIENT_PG_CODES = new Set([
  "08000", // connection_exception
  "08001", // sqlclient_unable_to_establish_sqlconnection
  "08003", // connection_does_not_exist
  "08004", // sqlserver_rejected_establishment_of_sqlconnection
  "08006", // connection_failure
  "08007", // transaction_resolution_unknown
  "57P01", // admin_shutdown
  "57P02", // crash_shutdown
  "57P03", // cannot_connect_now
  "53300", // too_many_connections
  "57014", // query_canceled (statement timeout)
  "40001", // serialization_failure
  "40P01", // deadlock_detected
]);

/** Message patterns for connection failures that arrive without a pg code (e.g. pool checkout timeout). */
const TRANSIENT_MESSAGE =
  /connection (terminated|closed|reset|refused|timed out)|timeout acquiring|timed? ?out waiting for.*client|ETIMEDOUT|ECONNRESET|ECONNREFUSED|ENOTFOUND|EAI_AGAIN|terminated unexpectedly|server closed the connection/i;

/** Unwrap `.cause` (DrizzleQueryError -> pg DatabaseError) and return the real code + message. */
export function getDbErrorInfo(error: unknown): { code?: string; message: string } {
  let current: unknown = error;
  for (let depth = 0; depth < 5 && current && typeof current === "object"; depth += 1) {
    const record = current as ErrorLike;
    if (typeof record.code === "string" && record.code.length > 0) {
      return {
        code: record.code,
        message: typeof record.message === "string" ? record.message : "資料庫錯誤",
      };
    }
    current = record.cause;
  }
  const message =
    error instanceof Error ? error.message : typeof error === "string" ? error : "資料庫錯誤";
  return { message };
}

export function isTransientDbError(error: unknown): boolean {
  const info = getDbErrorInfo(error);
  if (info.code && TRANSIENT_PG_CODES.has(info.code)) return true;
  return TRANSIENT_MESSAGE.test(info.message);
}

function plainLineFor(code: string | undefined, message: string): string {
  if (!code) {
    if (TRANSIENT_MESSAGE.test(message)) return "資料庫連線暫時中斷，系統會自動重試";
    return "資料庫發生錯誤";
  }
  if (code === "53300") return "資料庫連線數已滿，系統會自動重試";
  if (code === "57014") return "資料庫查詢逾時，系統會自動重試";
  if (code === "40001" || code === "40P01") return "資料庫發生衝突，系統會自動重試";
  if (code.startsWith("08") || code.startsWith("57P")) return "資料庫連線暫時中斷，系統會自動重試";
  return "資料庫發生錯誤";
}

/**
 * Failure reason to store on a document: a plain Traditional Chinese line
 * the user can understand, plus the real Postgres code + message for the
 * admin. Never just "Failed query: <sql>".
 */
export function formatDbFailureReason(error: unknown, options?: { exhausted?: boolean }): string {
  const info = getDbErrorInfo(error);
  const plain = plainLineFor(info.code, info.message);
  const technical = info.code
    ? `Postgres ${info.code}：${info.message.slice(0, 300)}`
    : info.message && info.message !== "資料庫錯誤"
      ? info.message.slice(0, 300)
      : "";
  const prefix = options?.exhausted ? "重試多次後仍失敗，" : "";
  return technical ? `${prefix}${plain}（${technical}）` : `${prefix}${plain}`;
}
