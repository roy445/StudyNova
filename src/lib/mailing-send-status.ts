/**
 * 寄件專區：大量寄送任務的狀態顯示邏輯（純函式，給寄件專區頁面與測試共用）。
 *
 * 背景：寄信是先排入佇列、再由 queue_drain 背景執行，狀態會從 queued →
 * running → done／partial_capped／failed。頁面以前只顯示後端回傳的
 * 「已排入寄送佇列」就停住了，狀態又只放在 React state，刷新就消失。
 * 這裡的 helper 決定：狀態中文、是不是終態、終態時要顯示的結果文案、
 * 還有自動輪詢該不該繼續。
 */

/** 大量寄送任務狀態 → 中文（後端存英文代碼，畫面一律顯示中文）。 */
export const BULK_SEND_STATUS_LABEL: Record<string, string> = {
  queued: "排隊中",
  running: "寄送中",
  done: "已完成",
  partial_capped: "部分寄出（已達上限）",
  failed: "寄送失敗",
};

export function bulkSendStatusLabel(status: string): string {
  return BULK_SEND_STATUS_LABEL[status] ?? status;
}

/** 終態：不會再變的狀態。非終態（queued／running）才需要輪詢追蹤。 */
export function isBulkSendTerminal(status: string): boolean {
  return status === "done" || status === "partial_capped" || status === "failed";
}

export type BulkSendOutcome = { tone: "success" | "error"; text: string };

/**
 * 終態時顯示的結果文案。非終態回傳 null。
 * - done：全部寄出 →「寄信成功」；有失敗 → 如實列出已寄／失敗數。
 * - partial_capped：已達單輪 400 封上限，剩餘收件人要明天續寄。
 * - failed：寄送失敗，附上後端錯誤訊息（有的話）。
 */
export function bulkSendOutcome(
  status: string,
  sent: number,
  failed: number,
  cap: number,
  error?: string | null,
): BulkSendOutcome | null {
  if (status === "done") {
    if (failed > 0) return { tone: "success", text: `已寄出 ${sent} 封，失敗 ${failed} 封` };
    return { tone: "success", text: `寄信成功：已寄出 ${sent} 封` };
  }
  if (status === "partial_capped") {
    return {
      tone: "success",
      text: `已寄出 ${sent} 封（已達單輪上限 ${cap} 封），剩餘收件人請明天續寄`,
    };
  }
  if (status === "failed") {
    return { tone: "error", text: error ? `寄送失敗：${error}` : "寄送失敗，請稍後再查詢狀態或續寄" };
  }
  return null;
}

/** 自動輪詢：每 10 秒查一次，最多 12 次（約 2 分鐘，queue 每分鐘 drain 一次，5 秒查一次多半查到同一狀態）。 */
export const BULK_SEND_POLL_INTERVAL_MS = 10_000;
export const BULK_SEND_POLL_MAX_ROUNDS = 12;
/** 任務建立超過 10 分鐘還在排隊：很可能是排程寄送（未到時間）或卡住，不自動輪詢，改由使用者手動查詢。 */
export const BULK_SEND_POLL_FRESH_WINDOW_MS = 10 * 60_000;

/**
 * 判斷要不要繼續輪詢。
 * - 終態 → 停。
 * - 輪詢次數用完 → 停（避免排程寄送無限輪詢）。
 * - 任務建立超過 10 分鐘且還在排隊 → 不開始輪詢（排程寄送未到時間）。
 */
export function shouldPollBulkSend(
  status: string,
  pollsUsed: number,
  createdAtMs: number,
  nowMs: number,
): boolean {
  if (isBulkSendTerminal(status)) return false;
  if (pollsUsed >= BULK_SEND_POLL_MAX_ROUNDS) return false;
  if (status === "queued" && nowMs - createdAtMs > BULK_SEND_POLL_FRESH_WINDOW_MS) return false;
  return true;
}
