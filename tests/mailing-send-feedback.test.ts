import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import {
  BULK_SEND_POLL_FRESH_WINDOW_MS,
  BULK_SEND_POLL_INTERVAL_MS,
  BULK_SEND_POLL_MAX_ROUNDS,
  bulkSendOutcome,
  bulkSendStatusLabel,
  isBulkSendTerminal,
  shouldPollBulkSend,
} from "@/lib/mailing-send-status";

/* ------------------------------------------------------- 狀態中文標籤 */

describe("bulkSendStatusLabel", () => {
  it("maps every server status to Chinese", () => {
    expect(bulkSendStatusLabel("queued")).toBe("排隊中");
    expect(bulkSendStatusLabel("running")).toBe("寄送中");
    expect(bulkSendStatusLabel("done")).toBe("已完成");
    expect(bulkSendStatusLabel("partial_capped")).toBe("部分寄出（已達上限）");
    expect(bulkSendStatusLabel("failed")).toBe("寄送失敗");
  });

  it("unknown status falls back to the raw value (never blank)", () => {
    expect(bulkSendStatusLabel("weird")).toBe("weird");
  });
});

/* ------------------------------------------------------------- 終態判斷 */

describe("isBulkSendTerminal", () => {
  it("done / partial_capped / failed are terminal", () => {
    expect(isBulkSendTerminal("done")).toBe(true);
    expect(isBulkSendTerminal("partial_capped")).toBe(true);
    expect(isBulkSendTerminal("failed")).toBe(true);
  });

  it("queued / running are not terminal", () => {
    expect(isBulkSendTerminal("queued")).toBe(false);
    expect(isBulkSendTerminal("running")).toBe(false);
  });
});

/* --------------------------------------------------------- 終態結果文案 */

describe("bulkSendOutcome", () => {
  it("done with no failures reports success with the sent count", () => {
    expect(bulkSendOutcome("done", 42, 0, 400)).toEqual({ tone: "success", text: "寄信成功：已寄出 42 封" });
  });

  it("done with failures reports sent and failed counts honestly", () => {
    expect(bulkSendOutcome("done", 40, 2, 400)).toEqual({ tone: "success", text: "已寄出 40 封，失敗 2 封" });
  });

  it("partial_capped explains the cap and the resume path", () => {
    expect(bulkSendOutcome("partial_capped", 400, 0, 400)).toEqual({
      tone: "success",
      text: "已寄出 400 封（已達單輪上限 400 封），剩餘收件人請明天續寄",
    });
  });

  it("failed reports the backend error when present", () => {
    expect(bulkSendOutcome("failed", 3, 5, 400, "SMTP 連線失敗")).toEqual({
      tone: "error",
      text: "寄送失敗：SMTP 連線失敗",
    });
  });

  it("failed without an error still says it failed", () => {
    expect(bulkSendOutcome("failed", 0, 0, 400, "")).toEqual({
      tone: "error",
      text: "寄送失敗，請稍後再查詢狀態或續寄",
    });
  });

  it("non-terminal statuses have no outcome", () => {
    expect(bulkSendOutcome("queued", 0, 0, 400)).toBeNull();
    expect(bulkSendOutcome("running", 1, 0, 400)).toBeNull();
  });
});

/* --------------------------------------------------------- 輪詢繼續／停止 */

describe("shouldPollBulkSend", () => {
  const now = Date.now();
  const fresh = now - 60_000; // 1 分鐘前建立
  const stale = now - 30 * 60_000; // 30 分鐘前建立

  it("polls a fresh queued send", () => {
    expect(shouldPollBulkSend("queued", 0, fresh, now)).toBe(true);
  });

  it("polls a running send", () => {
    expect(shouldPollBulkSend("running", 5, fresh, now)).toBe(true);
  });

  it("stops at a terminal status", () => {
    expect(shouldPollBulkSend("done", 0, fresh, now)).toBe(false);
    expect(shouldPollBulkSend("failed", 0, fresh, now)).toBe(false);
  });

  it("stops when the round cap is reached (about 2 minutes)", () => {
    expect(BULK_SEND_POLL_INTERVAL_MS * BULK_SEND_POLL_MAX_ROUNDS).toBe(120_000);
    expect(shouldPollBulkSend("running", BULK_SEND_POLL_MAX_ROUNDS, fresh, now)).toBe(false);
  });

  it("does not start polling a stale queued send (likely a scheduled send)", () => {
    expect(shouldPollBulkSend("queued", 0, stale, now)).toBe(false);
    expect(BULK_SEND_POLL_FRESH_WINDOW_MS).toBe(10 * 60_000);
  });

  it("still polls a stale running send (it is actively sending)", () => {
    expect(shouldPollBulkSend("running", 0, stale, now)).toBe(true);
  });
});

/* ------------------------------------------- 頁面接線（source assertions） */

describe("mailing page send-feedback wiring", () => {
  const page = readFileSync("src/app/admin/mailing/page.tsx", "utf8");

  it("auto-polls the bulk-send status after sending (not just 'queued' + manual query)", () => {
    expect(page).toContain("startBulkStatusPolling");
    expect(page).toContain("setInterval");
    expect(page).toContain("BULK_SEND_POLL_INTERVAL_MS");
    // The polling effect runs when a send result appears.
    expect(page).toContain("if (!sendResult || sendResult.scheduledAt || sendResult.track === false) return;");
  });

  it("reports the real terminal outcome (sent/failed counts), then refreshes the overview", () => {
    expect(page).toContain("bulkSendOutcome(status.status, status.sent, status.failed, status.cap, status.error)");
    expect(page).toContain("toast.push(outcome.tone, outcome.text)");
  });

  it("restores the latest bulk send from the server on mount (survives refresh)", () => {
    expect(page).toContain("overview.data?.recentBulkSends?.[0]");
    expect(page).toContain("restoredLatestRef");
    expect(page).toContain("setSendResult({ bulkSendId: latest.id, total: latest.total, track })");
  });

  it("a restored terminal/stale send shows its panel but is never re-polled or re-announced", () => {
    expect(page).toContain("const track =");
    expect(page).toContain("!isBulkSendTerminal(status.status)");
    expect(page).toContain("sendResult.track === false");
  });

  it("scheduled sends show the scheduled time and do not poll", () => {
    expect(page).toContain("scheduledAt");
    expect(page).toContain("已排程，將於");
  });

  it("the status panel shows Chinese labels and the outcome, not raw status codes", () => {
    expect(page).toContain("bulkSendStatusLabel(bulkStatus.status)");
    expect(page).toContain("bulkSendStatusLabel(send.status)");
    expect(page).not.toContain("{bulkStatus.status}・共");
    expect(page).not.toContain("{send.status}・共");
  });

  it("the send log is reachable from the status panel after refresh (not only from in-memory sendResult)", () => {
    expect(page).toContain("showLogsForBulk");
    expect(page).toContain("onClick={() => showLogsForBulk(bulkStatus.id)}");
    expect(page).toContain("setLogQuery({ kind: \"mailing_bulk\", origin: \"\", bulkId: id, recipient: \"\" })");
  });

  it("resume restarts tracking for the resumed task", () => {
    expect(page).toContain("startBulkStatusPolling(id, Date.now())");
  });

  it("keeps the 400-recipient cap and the manual-only inactive rule untouched", () => {
    expect(page).toContain("已達 Gmail 單輪上限 400 封");
    expect(page).not.toContain("inactive_reminder");
  });
});
