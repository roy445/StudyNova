import { describe, expect, it } from "vitest";
import { formatReaderFailureReason, shouldFailReaderImmediately } from "@/server/english-reader-worker";

function drizzleError(code: string, pgMessage: string): Error {
  const pgError = new Error(pgMessage) as Error & { code: string };
  pgError.code = code;
  const err = new Error(
    "Failed query: select \"id\" from \"english_reading_documents\" where \"id\" = $1\nparams: 4149cfec,1",
  ) as Error & { cause: unknown };
  err.cause = pgError;
  return err;
}

describe("shouldFailReaderImmediately", () => {
  it("a transient DB error is NOT failed immediately (queue retries it first)", () => {
    expect(shouldFailReaderImmediately(drizzleError("08006", "Connection terminated unexpectedly"))).toBe(false);
    expect(shouldFailReaderImmediately(new Error("Timeout acquiring a client"))).toBe(false);
  });
  it("a real business error IS failed immediately", () => {
    expect(shouldFailReaderImmediately(new Error("找不到英文閱讀文件"))).toBe(true);
    expect(shouldFailReaderImmediately(new Error("沒有取得足夠英文文字；請確認圖片清楚或 PDF 有文字層"))).toBe(true);
    expect(shouldFailReaderImmediately(new Error("英文閱讀文件缺少雲端檔案"))).toBe(true);
  });
  it("a non-transient DB error IS failed immediately", () => {
    expect(shouldFailReaderImmediately(drizzleError("42P01", "relation does not exist"))).toBe(true);
  });
});

describe("formatReaderFailureReason", () => {
  it("business errors keep their original message unchanged", () => {
    expect(formatReaderFailureReason(new Error("找不到英文閱讀文件"))).toBe("找不到英文閱讀文件");
  });
  it("a transient DB error names the pg code with a plain-language line", () => {
    const reason = formatReaderFailureReason(drizzleError("08006", "Connection terminated unexpectedly"));
    expect(reason).toContain("資料庫連線暫時中斷");
    expect(reason).toContain("08006");
    expect(reason).not.toContain("Failed query");
  });
  it("exhausted retries say so up front, for DB and business errors alike", () => {
    expect(
      formatReaderFailureReason(drizzleError("08006", "Connection terminated unexpectedly"), { exhausted: true }),
    ).toMatch(/^重試多次後仍失敗，資料庫連線暫時中斷/);
    expect(
      formatReaderFailureReason(new Error("沒有取得足夠英文文字"), { exhausted: true }),
    ).toBe("重試多次後仍失敗，沒有取得足夠英文文字");
  });
});
