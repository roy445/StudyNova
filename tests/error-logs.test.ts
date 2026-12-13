import { describe, expect, it, vi, beforeAll, afterAll } from "vitest";

// Scratch-DB verification for the admin error log (list + PDF export).
// Run with: ERROR_LOGS_SCRATCH_DATABASE_URL=postgresql://postgres:postgres@localhost:5433/studynova_scratch
// Skipped when the env var is absent so the normal suite never depends on a live database.
// The tables are created here (CREATE TABLE IF NOT EXISTS) with the same
// columns the Drizzle schema defines, so the test works on a fresh scratch DB.
import { sql } from "drizzle-orm";

const scratchUrl = process.env.ERROR_LOGS_SCRATCH_DATABASE_URL ?? "";
const describeOrSkip = scratchUrl ? describe : describe.skip;

const { pool, scratchDb } = vi.hoisted(() => {
  const { Pool } = require("pg") as typeof import("pg");
  const { drizzle } = require("drizzle-orm/node-postgres") as typeof import("drizzle-orm/node-postgres");
  const url = process.env.ERROR_LOGS_SCRATCH_DATABASE_URL ?? "postgresql://postgres:postgres@127.0.0.1:5432/app_db";
  const pool = new Pool({ connectionString: url });
  return { pool, scratchDb: drizzle(pool) };
});

vi.mock("@/db", () => ({ db: scratchDb, pool }));

import { routes } from "@/server/routes/error-log-routes";
import type { Ctx } from "@/server/router";
import type { AuthUser } from "@/server/auth";

const USER_ID = "11111111-1111-1111-1111-111111111111";
const LOG_WITH_USER = "22222222-2222-2222-2222-222222222222";
const LOG_SYSTEM = "33333333-3333-3333-3333-333333333333";

function find(method: string, path: string) {
  const found = routes.find((r) => r.method === method && r.path === path);
  if (!found) throw new Error(`route not found: ${method} ${path}`);
  return found;
}

const adminUser = { userId: "00000000-0000-0000-0000-000000000001", role: "admin" } as AuthUser;

function ctx(query: Record<string, string> = {}): Ctx {
  return {
    req: new Request("http://localhost/"),
    params: {},
    query: new URLSearchParams(query),
    user: adminUser,
    ip: "127.0.0.1",
    json: async <T,>() => ({}) as T,
    formData: async () => new FormData(),
    requireUser: () => adminUser,
  };
}

type ErrorLogRow = {
  id: string;
  userId: string | null;
  userName: string | null;
  userNovaId: string | null;
  userGrade: number | null;
  userSchoolLevel: string | null;
  level: string;
  scope: string;
  message: string;
  meta: Record<string, unknown>;
  fingerprint?: string;
  occurrenceCount?: number;
  firstSeenAt?: string;
  lastSeenAt?: string;
  createdAt: string;
};

describeOrSkip("admin error log (scratch DB)", () => {
  beforeAll(async () => {
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS users (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      nova_id text NOT NULL,
      email text NOT NULL,
      password_hash text NOT NULL,
      display_name text NOT NULL,
      role text NOT NULL DEFAULT 'student',
      created_at timestamptz NOT NULL DEFAULT now(),
      updated_at timestamptz NOT NULL DEFAULT now()
    )`);
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS user_settings (
      user_id uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
      school_level text NOT NULL DEFAULT 'junior',
      school_name text NOT NULL DEFAULT '',
      grade integer NOT NULL DEFAULT 1
    )`);
    await scratchDb.execute(sql`CREATE TABLE IF NOT EXISTS system_logs (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      user_id uuid REFERENCES users(id) ON DELETE SET NULL,
      level text NOT NULL DEFAULT 'info',
      scope text NOT NULL DEFAULT 'app',
      message text NOT NULL,
      meta jsonb NOT NULL DEFAULT '{}'::jsonb,
      fingerprint text NOT NULL DEFAULT '',
      occurrence_count integer NOT NULL DEFAULT 1,
      first_seen_at timestamptz NOT NULL DEFAULT now(),
      last_seen_at timestamptz NOT NULL DEFAULT now(),
      resolved_at timestamptz,
      created_at timestamptz NOT NULL DEFAULT now()
    )`);
    await scratchDb.execute(sql`INSERT INTO users (id, nova_id, email, password_hash, display_name, role)
      VALUES (${USER_ID}, 'NOVA-TEST-001', 'errorlog-test@example.com', 'x', '測試學生', 'student')
      ON CONFLICT (id) DO NOTHING`);
    await scratchDb.execute(sql`INSERT INTO user_settings (user_id, school_level, grade)
      VALUES (${USER_ID}, 'senior', 2)
      ON CONFLICT (user_id) DO UPDATE SET school_level = 'senior', grade = 2`);
    await scratchDb.execute(sql`INSERT INTO system_logs (id, user_id, level, scope, message, meta, fingerprint, occurrence_count, first_seen_at, last_seen_at)
      VALUES (${LOG_WITH_USER}, ${USER_ID}, 'error', 'api:GET /admin/error-logs', '測試錯誤：資料庫連線失敗',
        '{"code":"SN-SYS-9906","requestId":"req_test_001","route":"/admin/error-logs","method":"GET","stage":"route_handler","stack":"Error: boom\\n    at handler (file.ts:10:5)"}'::jsonb,
        'aa11bb22cc33dd44ee55ff66aa11bb22cc33dd44ee55ff66', 3,
        '2026-12-13 10:00:00+08', '2026-12-13 12:00:00+08')
      ON CONFLICT (id) DO NOTHING`);
    await scratchDb.execute(sql`INSERT INTO system_logs (id, user_id, level, scope, message, meta, fingerprint, occurrence_count)
      VALUES (${LOG_SYSTEM}, NULL, 'warn', 'app', '系統排程提醒', '{}'::jsonb, '', 1)
      ON CONFLICT (id) DO NOTHING`);
  });

  afterAll(async () => {
    await scratchDb.execute(sql`DELETE FROM system_logs WHERE id IN (${LOG_WITH_USER}, ${LOG_SYSTEM})`);
    await scratchDb.execute(sql`DELETE FROM user_settings WHERE user_id = ${USER_ID}`);
    await scratchDb.execute(sql`DELETE FROM users WHERE id = ${USER_ID}`);
    await pool.end();
  });

  it("list returns the seeded error with user name / NOVA ID / grade + detail fields", async () => {
    const out = (await find("GET", "/admin/error-logs").handler(ctx())) as { logs: ErrorLogRow[] };
    const row = out.logs.find((l) => l.id === LOG_WITH_USER);
    expect(row).toBeDefined();
    expect(row!.userName).toBe("測試學生");
    expect(row!.userNovaId).toBe("NOVA-TEST-001");
    expect(row!.userGrade).toBe(2);
    expect(row!.userSchoolLevel).toBe("senior");
    expect(row!.level).toBe("error");
    expect(row!.scope).toBe("api:GET /admin/error-logs");
    expect(row!.message).toBe("測試錯誤：資料庫連線失敗");
    expect(row!.fingerprint).toBe("aa11bb22cc33dd44ee55ff66aa11bb22cc33dd44ee55ff66");
    expect(row!.occurrenceCount).toBe(3);
    expect(row!.firstSeenAt).toBeTruthy();
    expect(row!.lastSeenAt).toBeTruthy();
    expect(row!.meta.code).toBe("SN-SYS-9906");
    expect(row!.meta.requestId).toBe("req_test_001");
    expect(row!.meta.route).toBe("/admin/error-logs");
    expect(row!.meta.method).toBe("GET");
    expect(typeof row!.meta.stack).toBe("string");
  });

  it("a system log without a user shows null user fields (not a fake name)", async () => {
    // The API defaults level to "error", so the warn row needs level=all.
    const out = (await find("GET", "/admin/error-logs").handler(ctx({ level: "all" }))) as { logs: ErrorLogRow[] };
    const row = out.logs.find((l) => l.id === LOG_SYSTEM);
    expect(row).toBeDefined();
    expect(row!.userName).toBeNull();
    expect(row!.userNovaId).toBeNull();
    expect(row!.userGrade).toBeNull();
  });

  it("no level param defaults to errors only", async () => {
    const out = (await find("GET", "/admin/error-logs").handler(ctx())) as { logs: ErrorLogRow[] };
    expect(out.logs.some((l) => l.id === LOG_WITH_USER)).toBe(true);
    expect(out.logs.some((l) => l.id === LOG_SYSTEM)).toBe(false);
  });

  it("level filter narrows to errors only", async () => {
    const errors = (await find("GET", "/admin/error-logs").handler(ctx({ level: "error" }))) as { logs: ErrorLogRow[] };
    expect(errors.logs.some((l) => l.id === LOG_WITH_USER)).toBe(true);
    expect(errors.logs.some((l) => l.id === LOG_SYSTEM)).toBe(false);
    const warns = (await find("GET", "/admin/error-logs").handler(ctx({ level: "warn" }))) as { logs: ErrorLogRow[] };
    expect(warns.logs.some((l) => l.id === LOG_SYSTEM)).toBe(true);
    expect(warns.logs.some((l) => l.id === LOG_WITH_USER)).toBe(false);
  });

  it("search matches the message text", async () => {
    const out = (await find("GET", "/admin/error-logs").handler(ctx({ q: "資料庫連線失敗" }))) as { logs: ErrorLogRow[] };
    expect(out.logs.some((l) => l.id === LOG_WITH_USER)).toBe(true);
    const none = (await find("GET", "/admin/error-logs").handler(ctx({ q: "不存在的字串xyz" }))) as { logs: ErrorLogRow[] };
    expect(none.logs.some((l) => l.id === LOG_WITH_USER)).toBe(false);
  });

  it("the list route is admin-only", () => {
    expect(find("GET", "/admin/error-logs").auth).toBe("admin");
    expect(find("GET", "/admin/error-logs/pdf").auth).toBe("admin");
  });

  // CJK font embedding is slow on a loaded VM; allow 30s.
  it("PDF export returns a real PDF", async () => {
    const res = (await find("GET", "/admin/error-logs/pdf").handler(ctx())) as Response;
    expect(res).toBeInstanceOf(Response);
    expect(res.headers.get("content-type")).toContain("application/pdf");
    const bytes = new Uint8Array(await res.arrayBuffer());
    expect(bytes.length).toBeGreaterThan(0);
    expect(String.fromCharCode(...bytes.subarray(0, 5))).toBe("%PDF-");
  }, 30000);
});
