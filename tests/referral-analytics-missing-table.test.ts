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

/* ------------------------------------------------- missing column (42703) */

// Same wrapping as 42P01: code/message live on .cause. This is the exact
// live failure: referral_events has occurred_at (0064/0145) but the schema
// used to query created_at, so the whole analytics page failed.
function wrappedMissingColumn(table: string, column: string) {
  const cause = Object.assign(new Error(`column ${table}.${column} does not exist`), { code: "42703" });
  return Object.assign(new Error("Failed query: select ..."), { cause });
}

describe("referral analytics missing-column tolerance", () => {
  it("falls back and records table.column instead of failing the page", async () => {
    const missingTables: string[] = [];
    const missingColumns: string[] = [];
    const rows = await optionalRows(
      "referral_events",
      missingTables,
      async () => {
        throw wrappedMissingColumn("referral_events", "created_at");
      },
      [] as Array<{ id: string }>,
      missingColumns,
    );
    expect(rows).toEqual([]);
    expect(missingTables).toEqual([]);
    expect(missingColumns).toEqual(["referral_events.created_at"]);
  });

  it("does not record duplicate columns", async () => {
    const missingColumns: string[] = ["referrals.reward_nova"];
    await optionalRows(
      "referrals",
      [],
      async () => {
        throw wrappedMissingColumn("referrals", "reward_nova");
      },
      [],
      missingColumns,
    );
    expect(missingColumns).toEqual(["referrals.reward_nova"]);
  });

  it("names the joined table Postgres reports, not the section table", async () => {
    const missingColumns: string[] = [];
    await optionalRows(
      "referrals",
      [],
      async () => {
        const cause = Object.assign(new Error('column "display_name" does not exist'), {
          code: "42703",
          table: "users",
          column: "display_name",
        });
        throw Object.assign(new Error("Failed query: select ..."), { cause });
      },
      [],
      missingColumns,
    );
    expect(missingColumns).toEqual(["users.display_name"]);
  });

  it("still rethrows non-schema errors and records nothing", async () => {
    const missingColumns: string[] = [];
    await expect(
      optionalRows(
        "share_analytics",
        [],
        async () => {
          throw Object.assign(new Error("permission denied"), { code: "42501" });
        },
        [],
        missingColumns,
      ),
    ).rejects.toThrow("permission denied");
    expect(missingColumns).toEqual([]);
  });
});

/* ------------------------------------------- referral_events schema drift */

describe("referral_events occurred_at mapping", () => {
  it("maps occurredAt to occurred_at, matching migrations 0064/0145", async () => {
    const { getTableConfig } = await import("drizzle-orm/pg-core");
    const { referralEvents } = await import("@/db/schema");
    const columns = getTableConfig(referralEvents).columns.map((column) => column.name);
    expect(columns).toEqual(["id", "referral_id", "event_type", "occurred_at", "metadata"]);
    expect(columns).not.toContain("created_at");
    expect(referralEvents.occurredAt.name).toBe("occurred_at");
    expect(referralEvents.occurredAt.notNull).toBe(true);
  });

  it("migration 0208 is re-run-safe and never references a users user_id column", async () => {
    const { existsSync, readFileSync } = await import("node:fs");
    const { join } = await import("node:path");
    const path = join(__dirname, "..", "drizzle/0208_referral_events_occurred_at.sql");
    expect(existsSync(path)).toBe(true);
    const sql = readFileSync(path, "utf-8");
    expect(sql).toContain('ADD COLUMN IF NOT EXISTS "occurred_at"');
    expect(sql).toContain('SET "occurred_at" = "created_at"');
    expect(sql).toContain('CREATE UNIQUE INDEX IF NOT EXISTS "referral_event_uq"');
    expect(sql).not.toMatch(/REFERENCES\s+"?users"?\s*\(\s*"?user_id"?\s*\)/i);
  });
});
