import { describe, expect, it, vi, beforeAll, afterAll } from "vitest";

// Scratch-DB verification for the TOEIC/IELTS vocab empty state.
// Run with: VOCAB_SCRATCH_DATABASE_URL=postgresql://hatch:scratch@localhost:5432/studynova_vocab_scratch npx vitest run tests/vocab-publish-scratch.test.ts
// The scratch DB must have the exam_vocabulary_* tables plus migrations
// 0150/0151 applied. Skipped when the env var is absent so the normal
// suite never depends on a live database.
import { sql } from "drizzle-orm";

const scratchUrl = process.env.VOCAB_SCRATCH_DATABASE_URL ?? "";
const describeOrSkip = scratchUrl ? describe : describe.skip;

const { pool, scratchDb } = vi.hoisted(() => {
  const { Pool } = require("pg") as typeof import("pg");
  const { drizzle } = require("drizzle-orm/node-postgres") as typeof import("drizzle-orm/node-postgres");
  const url = process.env.VOCAB_SCRATCH_DATABASE_URL ?? "postgresql://invalid:invalid@localhost:5432/invalid";
  const pool = new Pool({ connectionString: url });
  return { pool, scratchDb: drizzle(pool) };
});

vi.mock("@/db", () => ({ db: scratchDb, pool }));

import { routes } from "@/server/routes/exam-vocabulary-routes";
import { AppError } from "@/server/errors";
import type { Ctx } from "@/server/router";
import type { AuthUser } from "@/server/auth";

const TOEIC_ID = "35df5ceb-47cb-4364-ac7b-36820904a490";
const IELTS_ID = "84d68574-ed2e-4042-b832-df9c3f2da4e0";

function find(method: string, path: string) {
  const found = routes.find((r) => r.method === method && r.path === path);
  if (!found) throw new Error(`route not found: ${method} ${path}`);
  return found;
}

const fakeUser = { userId: "00000000-0000-0000-0000-000000000001" } as AuthUser;

function ctx(params: Record<string, string> = {}): Ctx {
  return {
    req: new Request("http://localhost/"),
    params,
    query: new URLSearchParams(),
    user: fakeUser,
    ip: "127.0.0.1",
    json: async <T,>() => ({}) as T,
    formData: async () => new FormData(),
    requireUser: () => fakeUser,
  };
}

describeOrSkip("exam vocabulary publish gating (scratch DB)", () => {
  beforeAll(async () => {
    await scratchDb.execute(sql`UPDATE exam_vocabulary_sets SET published = false`);
  });
  afterAll(async () => {
    await pool.end();
  });

  it("catalog is empty while both sets are unpublished (the reported empty state)", async () => {
    const out = (await find("GET", "/exam-vocabulary/catalog").handler(ctx())) as {
      enabled: boolean; sets: unknown[]; totalItems: number;
    };
    expect(out.enabled).toBe(false);
    expect(out.sets).toHaveLength(0);
    expect(out.totalItems).toBe(0);
  });

  it("detail and progress 404 for an unpublished set", async () => {
    await expect(find("GET", "/exam-vocabulary/:id").handler(ctx({ id: TOEIC_ID }))).rejects.toBeInstanceOf(AppError);
    await expect(find("GET", "/exam-vocabulary/:id/progress").handler(ctx({ id: TOEIC_ID }))).rejects.toBeInstanceOf(AppError);
  });

  it("flipping published=true makes the TOEIC set appear with all 4,062 words", async () => {
    await scratchDb.execute(sql`UPDATE exam_vocabulary_sets SET published = true WHERE id = ${TOEIC_ID}`);
    try {
      const catalog = (await find("GET", "/exam-vocabulary/catalog").handler(ctx())) as {
        enabled: boolean; sets: Array<{ id: string; title: string; itemCount: number; unitCount: number }>; totalItems: number;
      };
      expect(catalog.enabled).toBe(true);
      expect(catalog.sets).toHaveLength(1);
      expect(catalog.sets[0].id).toBe(TOEIC_ID);
      expect(catalog.sets[0].itemCount).toBe(4062);
      expect(catalog.sets[0].unitCount).toBe(15);
      expect(catalog.totalItems).toBe(4062);

      const detail = (await find("GET", "/exam-vocabulary/:id").handler(ctx({ id: TOEIC_ID }))) as {
        set: { id: string }; units: Array<{ id: string }>; items: Array<{ word: string; meaning: string }>;
      };
      expect(detail.set.id).toBe(TOEIC_ID);
      expect(detail.units).toHaveLength(15);
      // 5 of 4,062 meanings match the isDisplayableMeaning blocklist
      // ("unknown"/"unclear"); the rest must render.
      expect(detail.items.length).toBe(4057);
      expect(detail.items.every((item) => item.word.length > 0 && item.meaning.length > 0)).toBe(true);

      const progress = (await find("GET", "/exam-vocabulary/:id/progress").handler(ctx({ id: TOEIC_ID }))) as {
        progress: Record<string, unknown>; dueCount: number;
      };
      expect(progress.dueCount).toBe(4062);
      expect(progress.progress).toEqual({});
    } finally {
      await scratchDb.execute(sql`UPDATE exam_vocabulary_sets SET published = false WHERE id = ${TOEIC_ID}`);
    }
  });

  it("the admin publish toggle path (PATCH /admin/exam-vocabulary/:id) flips the flag the catalog reads", async () => {
    const patch = find("PATCH", "/admin/exam-vocabulary/:id");
    const patchCtx = (published: boolean): Ctx => ({
      ...ctx({ id: TOEIC_ID }),
      json: async <T,>() => ({ published }) as T,
    });
    const turnedOn = (await patch.handler(patchCtx(true))) as { set: { id: string; published: boolean } };
    expect(turnedOn.set.id).toBe(TOEIC_ID);
    expect(turnedOn.set.published).toBe(true);
    try {
      const catalog = (await find("GET", "/exam-vocabulary/catalog").handler(ctx())) as {
        enabled: boolean; sets: Array<{ id: string }>;
      };
      expect(catalog.enabled).toBe(true);
      expect(catalog.sets.map((s) => s.id)).toContain(TOEIC_ID);
    } finally {
      const turnedOff = (await patch.handler(patchCtx(false))) as { set: { published: boolean } };
      expect(turnedOff.set.published).toBe(false);
    }
  });

  it("flipping published=true for IELTS renders all 7,298 words (minus 5 blocklisted meanings)", async () => {
    await scratchDb.execute(sql`UPDATE exam_vocabulary_sets SET published = true WHERE id = ${IELTS_ID}`);
    try {
      const detail = (await find("GET", "/exam-vocabulary/:id").handler(ctx({ id: IELTS_ID }))) as {
        units: Array<{ id: string }>; items: Array<{ word: string }>;
      };
      expect(detail.units).toHaveLength(6);
      expect(detail.items.length).toBe(7293);
    } finally {
      await scratchDb.execute(sql`UPDATE exam_vocabulary_sets SET published = false WHERE id = ${IELTS_ID}`);
    }
  });
});
