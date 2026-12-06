import { describe, expect, it } from "vitest";
import { formatDbFailureReason, getDbErrorInfo, isTransientDbError } from "@/server/db-errors";

/** Mirror DrizzleQueryError: message is only the SQL, the pg error hides in .cause. */
function drizzleError(code: string, pgMessage: string): Error {
  const pgError = new Error(pgMessage) as Error & { code: string };
  pgError.code = code;
  const err = new Error(
    "Failed query: select \"id\" from \"english_reading_documents\" where \"id\" = $1\nparams: 4149cfec,1",
  ) as Error & { cause: unknown; query: string; params: string };
  err.cause = pgError;
  err.query = "select \"id\" from \"english_reading_documents\"";
  err.params = "4149cfec,1";
  return err;
}

describe("getDbErrorInfo", () => {
  it("unwraps DrizzleQueryError.cause to the real pg code + message", () => {
    const info = getDbErrorInfo(drizzleError("08006", "Connection terminated unexpectedly"));
    expect(info.code).toBe("08006");
    expect(info.message).toBe("Connection terminated unexpectedly");
  });
  it("returns the plain message when there is no pg error", () => {
    expect(getDbErrorInfo(new Error("nothing here")).message).toBe("nothing here");
  });
});

describe("isTransientDbError", () => {
  it.each(["08000", "08001", "08003", "08004", "08006", "08007", "57P01", "57P02", "57P03"])(
    "pg code %s is transient",
    (code) => {
      expect(isTransientDbError(drizzleError(code, "boom"))).toBe(true);
    },
  );
  it("too many connections, statement timeout, serialization and deadlock are transient", () => {
    expect(isTransientDbError(drizzleError("53300", "too many connections"))).toBe(true);
    expect(isTransientDbError(drizzleError("57014", "canceling statement due to statement timeout"))).toBe(true);
    expect(isTransientDbError(drizzleError("40001", "could not serialize access"))).toBe(true);
    expect(isTransientDbError(drizzleError("40P01", "deadlock detected"))).toBe(true);
  });
  it("a non-transient pg code is not transient", () => {
    expect(isTransientDbError(drizzleError("42P01", "relation does not exist"))).toBe(false);
    expect(isTransientDbError(drizzleError("23505", "duplicate key value"))).toBe(false);
  });
  it("connection failures without a pg code are transient by message", () => {
    expect(isTransientDbError(new Error("Timeout acquiring a client"))).toBe(true);
    expect(isTransientDbError(new Error("Connection terminated unexpectedly"))).toBe(true);
    expect(isTransientDbError(new Error("something unrelated"))).toBe(false);
  });
});

describe("formatDbFailureReason", () => {
  it("names the pg code and a plain-language line, never just the query", () => {
    const reason = formatDbFailureReason(drizzleError("08006", "Connection terminated unexpectedly"));
    expect(reason).toContain("資料庫連線暫時中斷");
    expect(reason).toContain("08006");
    expect(reason).toContain("Connection terminated unexpectedly");
    expect(reason).not.toContain("Failed query");
  });
  it("maps each transient class to its own plain line", () => {
    expect(formatDbFailureReason(drizzleError("53300", "too many connections"))).toContain("連線數已滿");
    expect(formatDbFailureReason(drizzleError("57014", "canceling statement"))).toContain("查詢逾時");
    expect(formatDbFailureReason(drizzleError("40001", "could not serialize"))).toContain("衝突");
  });
  it("exhausted retries say so up front", () => {
    const reason = formatDbFailureReason(drizzleError("08006", "Connection terminated unexpectedly"), { exhausted: true });
    expect(reason.startsWith("重試多次後仍失敗，")).toBe(true);
    expect(reason).toContain("08006");
  });
});
