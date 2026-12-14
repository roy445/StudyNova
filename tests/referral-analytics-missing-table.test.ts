import { describe, expect, it } from "vitest";
import { optionalRows } from "@/server/routes/referral-routes";

// Drizzle wraps the pg driver error: the 42P01 code/message live on .cause,
// not on the outer "Failed query" error (the avatar-display bug class).
function wrappedMissingTable(table: string) {
  const cause = Object.assign(new Error(`relation "${table}" does not exist`), { code: "42P01", table });
  return Object.assign(new Error("Failed query: select ..."), { cause });
}

describe("referral analytics missing-table tolerance", () => {
  it("falls back to empty and records the missing table", async () => {
    const missing: string[] = [];
    const rows = await optionalRows("user_quota_bonuses", missing, async () => {
      throw wrappedMissingTable("user_quota_bonuses");
    }, [] as Array<{ c: number }>);
    expect(rows).toEqual([]);
    expect(missing).toEqual(["user_quota_bonuses"]);
  });

  it("does not record duplicates", async () => {
    const missing: string[] = ["referrals"];
    await optionalRows("referrals", missing, async () => {
      throw wrappedMissingTable("referrals");
    }, []);
    expect(missing).toEqual(["referrals"]);
  });

  it("rethrows unrelated errors", async () => {
    const missing: string[] = [];
    await expect(
      optionalRows("membership_history", missing, async () => {
        throw Object.assign(new Error("connection refused"), { code: "ECONNREFUSED" });
      }, []),
    ).rejects.toThrow("connection refused");
    expect(missing).toEqual([]);
  });

  it("passes through successful results", async () => {
    const missing: string[] = [];
    await expect(optionalRows("referral_codes", missing, async () => [{ c: 3 }], [])).resolves.toEqual([{ c: 3 }]);
    expect(missing).toEqual([]);
  });
});
