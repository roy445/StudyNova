import { describe, expect, it } from "vitest";
import {
  ENGLISH_READER_STUCK_MESSAGE,
  ENGLISH_READER_STUCK_TIMEOUT_MS,
  isEnglishReaderStuck,
} from "@/server/english-reader-worker";

describe("isEnglishReaderStuck", () => {
  const now = new Date("2026-12-05T22:00:00+08:00");
  it("no queue job at all means stuck", () => {
    expect(isEnglishReaderStuck([], now)).toBe(true);
  });
  it("pending job whose runAt already passed means stuck (drain never ran)", () => {
    expect(isEnglishReaderStuck([{ status: "pending", runAt: new Date("2026-12-05T15:58:00+08:00") }], now)).toBe(true);
  });
  it("pending job scheduled in the future (retry backoff) is still alive", () => {
    expect(isEnglishReaderStuck([{ status: "pending", runAt: new Date("2026-12-05T22:10:00+08:00") }], now)).toBe(false);
  });
  it("a running job that never updated the document is stuck, not alive", () => {
    expect(isEnglishReaderStuck([{ status: "running", runAt: new Date("2026-12-05T15:58:00+08:00") }], now)).toBe(true);
  });
  it("a permanently failed job means stuck", () => {
    expect(isEnglishReaderStuck([{ status: "failed", runAt: new Date("2026-12-05T15:58:00+08:00") }], now)).toBe(true);
  });
  it("timeout is 30 minutes and the message tells the user to retry", () => {
    expect(ENGLISH_READER_STUCK_TIMEOUT_MS).toBe(30 * 60_000);
    expect(ENGLISH_READER_STUCK_MESSAGE).toContain("30 分鐘");
    expect(ENGLISH_READER_STUCK_MESSAGE).toContain("重試");
  });
});
