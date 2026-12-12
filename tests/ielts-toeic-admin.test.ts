import { beforeEach, describe, expect, it, vi } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

/**
 * Admin console tests for /admin/ielts-toeic (mocked DB — runs in the
 * normal suite, no live database needed).
 *
 * - Vocab publish toggle: PATCH /admin/exam-vocabulary/:id flips
 *   exam_vocabulary_sets.published, and the zone list
 *   (GET /exam-vocabulary/catalog) then includes / excludes the set.
 *   This is the browser-only fix for the empty zone vocab.
 * - TOEIC Part 1 photos: GET/PUT round-trip through platformSettings
 *   `toeic_part1_images` (overrides only; defaults survive).
 * - Question images: same round-trip for `listening_question_images`,
 *   against a mocked audit map (the real map is empty until the audit
 *   lands entries — see src/lib/listening-question-images.ts).
 * - Overview: real counts per zone + migration flags (0157/0158).
 *
 * The fake DB evaluates the drizzle where-clauses (eq / inArray / raw
 * sql templates) against an in-memory store, so a handler that forgot
 * its published filter would actually fail these tests.
 */

const { fakeDb, store, resetStore } = vi.hoisted(() => {
  const { getTableName } = require("drizzle-orm") as typeof import("drizzle-orm");

  type Row = Record<string, unknown>;
  type Constraint = { column: string; op: "=" | "in"; value?: unknown; values?: unknown[] };

  const TABLE_NAMES = [
    "exam_vocabulary_sets",
    "exam_vocabulary_units",
    "exam_vocabulary_items",
    "exam_vocabulary_import_jobs",
    "listening_sets",
    "listening_questions",
    "reading_passages",
    "reading_questions",
    "voa_stories",
    "voa_quiz_questions",
    "platform_settings",
  ] as const;

  const store: Record<string, Row[]> = Object.fromEntries(TABLE_NAMES.map((name) => [name, []]));

  function resetStore() {
    for (const name of TABLE_NAMES) store[name].length = 0;
  }

  const snakeToCamel = (s: string) => s.replace(/_([a-z])/g, (_, c: string) => c.toUpperCase());

  const isSql = (v: unknown): v is { queryChunks: unknown[] } =>
    !!v && typeof v === "object" && Array.isArray((v as { queryChunks?: unknown }).queryChunks);
  const isColumn = (v: unknown): v is { name: string } =>
    !!v && typeof v === "object" && typeof (v as { name?: unknown }).name === "string" && "dataType" in (v as object);
  const isParam = (v: unknown): v is { value: unknown } =>
    !!v && typeof v === "object" && "encoder" in (v as object) && "value" in (v as object);
  const isStringChunk = (v: unknown): v is { value: string[] } =>
    !!v && typeof v === "object" && Array.isArray((v as { value?: unknown }).value);

  type Token =
    | { text: string }
    | { column: string }
    | { param: unknown }
    | { inline: unknown }
    | { params: unknown[] };

  function flatten(node: unknown, tokens: Token[]): void {
    // sql`` templates inline primitive interpolations as bare strings/numbers.
    if (typeof node === "string" || typeof node === "number") {
      tokens.push({ inline: node });
      return;
    }
    if (Array.isArray(node)) {
      if (node.every((item) => isParam(item))) {
        tokens.push({ params: node.map((item) => (item as { value: unknown }).value) });
        return;
      }
      for (const item of node) flatten(item, tokens);
      return;
    }
    if (isSql(node)) {
      for (const chunk of node.queryChunks) flatten(chunk, tokens);
      return;
    }
    if (isStringChunk(node)) {
      tokens.push({ text: node.value.join("") });
      return;
    }
    if (isColumn(node)) {
      tokens.push({ column: node.name });
      return;
    }
    if (isParam(node)) {
      tokens.push({ param: node.value });
    }
  }

  function extractConstraints(clause: unknown): Constraint[] {
    const tokens: Token[] = [];
    flatten(clause, tokens);
    const out: Constraint[] = [];
    for (let i = 0; i < tokens.length; i += 1) {
      const token = tokens[i];
      if (!("column" in token)) continue;
      let text = "";
      let j = i + 1;
      while (j < tokens.length && "text" in tokens[j]) {
        text += (tokens[j] as { text: string }).text;
        j += 1;
      }
      if (text.includes(" in ") && j < tokens.length && "params" in tokens[j]) {
        out.push({ column: token.column, op: "in", values: (tokens[j] as { params: unknown[] }).params });
      } else if (text.includes("=") && j < tokens.length && ("param" in tokens[j] || "inline" in tokens[j])) {
        const next = tokens[j] as { param?: unknown; inline?: unknown };
        out.push({ column: token.column, op: "=", value: "param" in next ? next.param : next.inline });
      }
    }
    return out;
  }

  function matches(row: Row, constraints: Constraint[]): boolean {
    return constraints.every((c) => {
      const value = row[snakeToCamel(c.column)];
      return c.op === "=" ? value === c.value : (c.values ?? []).includes(value);
    });
  }

  function sqlText(node: unknown): string {
    const tokens: Token[] = [];
    flatten(node, tokens);
    return tokens.map((t) => ("text" in t ? t.text : "")).join("");
  }

  function isCountSql(v: unknown): boolean {
    return isSql(v) && /count\s*\(/i.test(sqlText(v));
  }

  class FakeSelect {
    private cols?: Record<string, unknown>;
    private table: unknown = null;
    private joinTable: unknown = null;
    private whereClause: unknown = null;
    private limitN?: number;

    constructor(cols?: Record<string, unknown>) {
      this.cols = cols;
    }
    from(table: unknown) {
      this.table = table;
      return this;
    }
    innerJoin(table: unknown) {
      this.joinTable = table;
      return this;
    }
    where(clause: unknown) {
      this.whereClause = clause;
      return this;
    }
    orderBy() {
      return this;
    }
    groupBy() {
      return this;
    }
    limit(n: number) {
      this.limitN = n;
      return this;
    }
    then(resolve: (rows: Row[]) => void, reject: (err: unknown) => void) {
      try {
        resolve(this.compute());
      } catch (err) {
        reject(err);
      }
    }
    private compute(): Row[] {
      const tableName = getTableName(this.table as never);
      let rows = [...(store[tableName] ?? [])];
      if (this.joinTable) {
        const joinRows = store[getTableName(this.joinTable as never)] ?? [];
        const byId = new Map(joinRows.map((r) => [r.id, r]));
        rows = rows.map((r) => {
          const joined = byId.get(r.setId as string);
          return joined ? { ...joined, ...r } : r;
        });
      }
      if (this.whereClause) {
        const constraints = extractConstraints(this.whereClause);
        rows = rows.filter((r) => matches(r, constraints));
      }
      const cols = this.cols;
      if (cols) {
        const entries = Object.entries(cols);
        const countKeys = entries.filter(([, v]) => isCountSql(v)).map(([k]) => k);
        if (countKeys.length > 0) {
          const groupCols = entries.filter(([, v]) => !isCountSql(v));
          const groups = new Map<string, Row>();
          for (const row of rows) {
            const key = JSON.stringify(groupCols.map(([, col]) => row[snakeToCamel((col as { name: string }).name)]));
            let group = groups.get(key);
            if (!group) {
              group = {};
              for (const [k, col] of groupCols) group[k] = row[snakeToCamel((col as { name: string }).name)];
              for (const k of countKeys) group[k] = 0;
              groups.set(key, group);
            }
            for (const k of countKeys) group[k] = (group[k] as number) + 1;
          }
          let out = [...groups.values()];
          if (this.limitN !== undefined) out = out.slice(0, this.limitN);
          return out;
        }
        rows = rows.map((row) => {
          const out: Row = {};
          for (const [k, col] of entries) {
            out[k] = isColumn(col) ? row[snakeToCamel(col.name)] : col;
          }
          return out;
        });
      }
      if (this.limitN !== undefined) rows = rows.slice(0, this.limitN);
      return rows;
    }
  }

  const fakeDb = {
    select: (cols?: Record<string, unknown>) => new FakeSelect(cols),
    insert: (table: unknown) => ({
      values: (vals: Row) => ({
        onConflictDoUpdate: ({ set }: { set: Row }) => {
          const rows = store[getTableName(table as never)] ?? [];
          if (getTableName(table as never) === "platform_settings") {
            const existing = rows.find((r) => r.key === vals.key);
            if (existing) Object.assign(existing, set);
            else rows.push({ ...vals });
          } else {
            rows.push({ ...vals });
          }
          return Promise.resolve([]);
        },
        returning: async () => [] as Row[],
      }),
    }),
    update: (table: unknown) => ({
      set: (values: Row) => ({
        where: (clause: unknown) => ({
          returning: async (): Promise<Row[]> => {
            const rows = store[getTableName(table as never)] ?? [];
            const matched = rows.filter((r) => matches(r, extractConstraints(clause)));
            for (const row of matched) Object.assign(row, values);
            return matched;
          },
        }),
      }),
    }),
  };

  return { fakeDb, store, resetStore };
});

vi.mock("@/db", () => ({ db: fakeDb }));
vi.mock("@/server/economy", () => ({
  bumpAchievement: async () => undefined,
  grantLearningReward: async () => undefined,
  progressActivities: async () => undefined,
  progressDailyTask: async () => undefined,
  ensureDailyTasks: async () => undefined,
}));
vi.mock("@/server/speaking", () => ({ grantStreakSpeakingBonus: async () => undefined }));
vi.mock("@/server/storage", () => ({
  deleteObject: async () => undefined,
  putObject: async () => undefined,
  readObject: async () => undefined,
  signObjectUrl: () => "",
  verifyObjectSignature: () => false,
}));
vi.mock("@/server/queue", () => ({ queue: () => ({ drain: async () => 0 }) }));
vi.mock("@/server/audit", () => ({ writeAudit: async () => undefined }));
vi.mock("@/server/cjk-font", () => ({
  embedCjkFont: async () => null,
  embedMathFont: async () => null,
  hasCjkGlyph: () => false,
  hasMathGlyph: () => false,
  sanitizeTextForCjkPdf: (text: string) => ({ text }),
}));

// The audit map is empty in the real module (audit still running). Mock one
// entry so the question-image handlers have something to resolve. The id
// must match QUESTION_SET_ID below (kept as a literal: mock factories are
// hoisted and cannot reference top-level variables).
vi.mock("@/lib/listening-question-images", async (importOriginal) => {
  const orig = await importOriginal<typeof import("@/lib/listening-question-images")>();
  return {
    ...orig,
    LISTENING_QUESTION_IMAGE_MAP: {
      "11111111-1111-4111-8111-111111111111:1": { setId: "11111111-1111-4111-8111-111111111111", qIndex: 1, label: "地圖標示" },
    },
  };
});

import { routes as vocabRoutes } from "@/server/routes/exam-vocabulary-routes";
import { routes as adminRoutes } from "@/server/routes/ielts-toeic-admin-routes";
import { AppError } from "@/server/errors";
import {
  DEFAULT_TOEIC_PART1_IMAGES,
  normalizeToeicPart1Images,
  resolveToeicPart1Image,
} from "@/lib/toeic-part1-images";
import {
  defaultListeningQuestionImagePath,
  normalizeListeningQuestionImages,
} from "@/lib/listening-question-images";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const IELTS_VOCAB_ID = "84d68574-ed2e-4042-b832-df9c3f2da4e0";
const TOEIC_VOCAB_ID = "35df5ceb-47cb-4364-ac7b-36820904a490";
const QUESTION_SET_ID = "11111111-1111-4111-8111-111111111111";

function findRoute(routes: Array<{ method: string; path: string; handler: (ctx: never) => Promise<unknown> }>, method: string, path: string) {
  const found = routes.find((r) => r.method === method && r.path === path);
  if (!found) throw new Error(`route not found: ${method} ${path}`);
  return found;
}

function makeCtx(params: Record<string, string> = {}, body: unknown = undefined) {
  return {
    req: new Request("http://localhost/"),
    params,
    query: new URLSearchParams(),
    user: { userId: "00000000-0000-0000-0000-000000000001", role: "owner" } as never,
    ip: "127.0.0.1",
    json: async (schema: { parse: (value: unknown) => unknown }) => schema.parse(body),
    formData: async () => new FormData(),
    requireUser: () => ({ userId: "00000000-0000-0000-0000-000000000001", role: "owner" }) as never,
  } as never;
}

function seedVocabSets() {
  store.exam_vocabulary_sets.push(
    { id: IELTS_VOCAB_ID, title: "IELTS 核心單字", description: "", examLabel: "雅思", enabled: true, published: false, sortOrder: 0, createdAt: new Date(), updatedAt: new Date() },
    { id: TOEIC_VOCAB_ID, title: "TOEIC 核心單字", description: "", examLabel: "多益", enabled: true, published: false, sortOrder: 0, createdAt: new Date(), updatedAt: new Date() },
  );
  for (let i = 0; i < 8; i += 1) {
    store.exam_vocabulary_units.push({ id: `ielts-unit-${i}`, setId: IELTS_VOCAB_ID, title: `U${i}`, sortOrder: i, enabled: true });
    store.exam_vocabulary_items.push({ id: `ielts-item-${i}`, setId: IELTS_VOCAB_ID, unitId: `ielts-unit-${i}`, word: `word${i}`, meaning: `意思${i}`, partOfSpeech: "n.", phonetic: "", phrase: "", phraseMeaning: "", example: "", exampleZh: "", sourceFile: "seed", metadata: {} });
  }
  for (let i = 0; i < 12; i += 1) {
    store.exam_vocabulary_units.push({ id: `toeic-unit-${i}`, setId: TOEIC_VOCAB_ID, title: `U${i}`, sortOrder: i, enabled: true });
    store.exam_vocabulary_items.push({ id: `toeic-item-${i}`, setId: TOEIC_VOCAB_ID, unitId: `toeic-unit-${i}`, word: `word${i}`, meaning: `意思${i}`, partOfSpeech: "n.", phonetic: "", phrase: "", phraseMeaning: "", example: "", exampleZh: "", sourceFile: "seed", metadata: {} });
  }
}

function seedListeningSets() {
  const titles = ["辦公室白板討論", "機場大廳", "倉庫盤點", "咖啡廳裡的工作", "會議簡報", "飯店櫃檯"];
  for (let i = 0; i < 6; i += 1) {
    store.listening_sets.push({
      id: `toeic-p1-${i + 1}`, zone: "toeic", part: "1", title: titles[i], script: "", audioUrl: "", difficulty: "easy", sortOrder: i + 1, segments: null, createdAt: new Date(), updatedAt: new Date(),
    });
    for (let q = 1; q <= 6; q += 1) {
      store.listening_questions.push({ id: `toeic-p1-${i + 1}-q${q}`, setId: `toeic-p1-${i + 1}`, qIndex: q, question: `Q${q}`, options: [], answer: "a", explanation: "" });
    }
  }
}

describe("TOEIC Part 1 image paths (lib)", () => {
  it("defaults follow the six 0149 sets in order", () => {
    expect(DEFAULT_TOEIC_PART1_IMAGES).toEqual({
      1: "/toeic-p1-office.webp",
      2: "/toeic-p1-airport.webp",
      3: "/toeic-p1-warehouse.webp",
      4: "/toeic-p1-cafe.webp",
      5: "/toeic-p1-meeting.webp",
      6: "/toeic-p1-hotel.webp",
    });
    expect(resolveToeicPart1Image(1, null)).toBe("/toeic-p1-office.webp");
    expect(resolveToeicPart1Image(6, {})).toBe("/toeic-p1-hotel.webp");
  });

  it("a stored override wins, anything else falls back to the default", () => {
    expect(resolveToeicPart1Image(2, { "2": "/custom-airport.webp" })).toBe("/custom-airport.webp");
    expect(resolveToeicPart1Image(2, { "2": "   " })).toBe("/toeic-p1-airport.webp");
  });

  it("normalize drops out-of-range keys and non-public paths", () => {
    expect(normalizeToeicPart1Images({ "1": "/ok.webp", "7": "/no.webp", "2": "relative.webp", "3": 42, "4": "/x".padEnd(600, "y") })).toEqual({ "1": "/ok.webp" });
    expect(normalizeToeicPart1Images(null)).toEqual({});
  });
});

describe("listening question image filenames (lib)", () => {
  it("follows listening-qimg-{zone}-p{part}-{sort_order}-{n}.webp", () => {
    expect(defaultListeningQuestionImagePath("ielts", "2", 3, 1)).toBe("/listening-qimg-ielts-p2-3-1.webp");
    expect(defaultListeningQuestionImagePath("toeic", "3", 4, 2)).toBe("/listening-qimg-toeic-p3-4-2.webp");
  });

  it("normalize drops non-public paths", () => {
    expect(normalizeListeningQuestionImages({ "a:1": "/q.webp", "b:2": "http://x/y.webp" })).toEqual({ "a:1": "/q.webp" });
  });
});

describe("vocab publish toggle API", () => {
  beforeEach(() => {
    resetStore();
    seedVocabSets();
  });

  const catalog = () => findRoute(vocabRoutes as never, "GET", "/exam-vocabulary/catalog").handler(makeCtx()) as Promise<{ enabled: boolean; sets: Array<{ id: string; itemCount: number }>; totalItems: number }>;
  const patch = (id: string, published: boolean) =>
    findRoute(vocabRoutes as never, "PATCH", "/admin/exam-vocabulary/:id").handler(makeCtx({ id }, { published })) as Promise<{ set: { id: string; published: boolean } }>;

  it("catalog is empty while both zone sets are unpublished", async () => {
    const out = await catalog();
    expect(out.enabled).toBe(false);
    expect(out.sets).toHaveLength(0);
    expect(out.totalItems).toBe(0);
  });

  it("publish flips the flag and the zone list then returns the set; unpublish reverses it", async () => {
    const flipped = await patch(TOEIC_VOCAB_ID, true);
    expect(flipped.set.id).toBe(TOEIC_VOCAB_ID);
    expect(flipped.set.published).toBe(true);
    expect(store.exam_vocabulary_sets.find((s) => s.id === TOEIC_VOCAB_ID)?.published).toBe(true);

    const listed = await catalog();
    expect(listed.enabled).toBe(true);
    expect(listed.sets).toHaveLength(1);
    expect(listed.sets[0].id).toBe(TOEIC_VOCAB_ID);
    expect(listed.sets[0].itemCount).toBe(12);
    expect(listed.totalItems).toBe(12);

    await patch(TOEIC_VOCAB_ID, false);
    expect(store.exam_vocabulary_sets.find((s) => s.id === TOEIC_VOCAB_ID)?.published).toBe(false);
    const unlisted = await catalog();
    expect(unlisted.enabled).toBe(false);
    expect(unlisted.sets).toHaveLength(0);
  });

  it("publishing IELTS lists only IELTS while TOEIC stays hidden", async () => {
    await patch(IELTS_VOCAB_ID, true);
    const out = await catalog();
    expect(out.sets.map((s) => s.id)).toEqual([IELTS_VOCAB_ID]);
    expect(out.sets[0].itemCount).toBe(8);
  });

  it("toggling an unknown set 404s", async () => {
    await expect(patch("00000000-0000-4000-8000-000000000000", true)).rejects.toBeInstanceOf(AppError);
  });
});

describe("TOEIC Part 1 photo admin API", () => {
  beforeEach(() => {
    resetStore();
    seedListeningSets();
  });

  const getRows = () =>
    findRoute(adminRoutes as never, "GET", "/admin/ielts-toeic/part1-images").handler(makeCtx()) as Promise<{ rows: Array<{ sortOrder: number; setId: string | null; title: string | null; imagePath: string; isDefault: boolean; missingSet: boolean }> }>;
  const putImages = (images: Record<string, string>) =>
    findRoute(adminRoutes as never, "PUT", "/admin/ielts-toeic/part1-images").handler(makeCtx({}, { images })) as Promise<{ images: Record<string, string> }>;
  const getPublic = () =>
    findRoute(adminRoutes as never, "GET", "/listening/part1-images").handler(makeCtx()) as Promise<{ images: Record<string, string> }>;

  it("lists all 6 sets with default paths before any override", async () => {
    const out = await getRows();
    expect(out.rows).toHaveLength(6);
    expect(out.rows.map((r) => r.imagePath)).toEqual([
      "/toeic-p1-office.webp",
      "/toeic-p1-airport.webp",
      "/toeic-p1-warehouse.webp",
      "/toeic-p1-cafe.webp",
      "/toeic-p1-meeting.webp",
      "/toeic-p1-hotel.webp",
    ]);
    expect(out.rows.map((r) => r.title)).toEqual(["辦公室白板討論", "機場大廳", "倉庫盤點", "咖啡廳裡的工作", "會議簡報", "飯店櫃檯"]);
    expect(out.rows.every((r) => r.isDefault && !r.missingSet)).toBe(true);
  });

  it("save/read round-trip: overrides stick, defaults survive, invalid values are dropped", async () => {
    const saved = await putImages({ "1": "/custom-office.webp", "3": "/custom-warehouse.webp" });
    expect(saved.images).toEqual({ "1": "/custom-office.webp", "3": "/custom-warehouse.webp" });

    const out = await getRows();
    expect(out.rows[0].imagePath).toBe("/custom-office.webp");
    expect(out.rows[0].isDefault).toBe(false);
    expect(out.rows[1].imagePath).toBe("/toeic-p1-airport.webp");
    expect(out.rows[1].isDefault).toBe(true);
    expect(out.rows[2].imagePath).toBe("/custom-warehouse.webp");

    const pub = await getPublic();
    expect(pub.images["1"]).toBe("/custom-office.webp");
    expect(pub.images["2"]).toBe("/toeic-p1-airport.webp");
    expect(pub.images["6"]).toBe("/toeic-p1-hotel.webp");

    // Invalid values never stick: the whole map normalizes back to defaults.
    await putImages({ "2": "relative.webp", "9": "/nope.webp" });
    const reset = await getRows();
    expect(reset.rows.every((r) => r.isDefault)).toBe(true);
    expect(reset.rows[1].imagePath).toBe("/toeic-p1-airport.webp");
  });

  it("flags a set row that is missing from the DB instead of inventing a title", async () => {
    store.listening_sets = store.listening_sets.filter((s) => s.sortOrder !== 6);
    const out = await getRows();
    const last = out.rows[5];
    expect(last.missingSet).toBe(true);
    expect(last.title).toBeNull();
    expect(last.imagePath).toBe("/toeic-p1-hotel.webp");
  });
});

describe("listening question image admin API", () => {
  beforeEach(() => {
    resetStore();
    store.listening_sets.push({
      id: QUESTION_SET_ID, zone: "ielts", part: "2", title: "地圖題組", script: "", audioUrl: "", difficulty: "easy", sortOrder: 3, segments: null, createdAt: new Date(), updatedAt: new Date(),
    });
    store.listening_questions.push({ id: "q1", setId: QUESTION_SET_ID, qIndex: 1, question: "Where is the library?", options: [], answer: "a", explanation: "" });
  });

  const getRows = () =>
    findRoute(adminRoutes as never, "GET", "/admin/ielts-toeic/question-images").handler(makeCtx()) as Promise<{ rows: Array<{ key: string; setId: string; qIndex: number; label: string; setTitle: string | null; question: string | null; imagePath: string; isDefault: boolean; missingInDb: boolean }> }>;
  const putImages = (images: Record<string, string>) =>
    findRoute(adminRoutes as never, "PUT", "/admin/ielts-toeic/question-images").handler(makeCtx({}, { images })) as Promise<{ images: Record<string, string> }>;
  const getPublic = () =>
    findRoute(adminRoutes as never, "GET", "/listening/question-images").handler(makeCtx()) as Promise<{ images: Record<string, string> }>;

  it("lists the mapped question with its default filename and DB context", async () => {
    const out = await getRows();
    expect(out.rows).toHaveLength(1);
    const row = out.rows[0];
    expect(row.key).toBe(`${QUESTION_SET_ID}:1`);
    expect(row.label).toBe("地圖標示");
    expect(row.setTitle).toBe("地圖題組");
    expect(row.question).toBe("Where is the library?");
    expect(row.imagePath).toBe("/listening-qimg-ielts-p2-3-1.webp");
    expect(row.isDefault).toBe(true);
    expect(row.missingInDb).toBe(false);
  });

  it("save/read round-trip: an override sticks and the public read sees it", async () => {
    const key = `${QUESTION_SET_ID}:1`;
    const saved = await putImages({ [key]: "/custom-map.webp" });
    expect(saved.images).toEqual({ [key]: "/custom-map.webp" });
    const out = await getRows();
    expect(out.rows[0].imagePath).toBe("/custom-map.webp");
    expect(out.rows[0].isDefault).toBe(false);
    const pub = await getPublic();
    expect(pub.images[key]).toBe("/custom-map.webp");
  });

  it("flags a mapped question whose set row is missing", async () => {
    store.listening_sets.length = 0;
    store.listening_questions.length = 0;
    const out = await getRows();
    expect(out.rows[0].missingInDb).toBe(true);
    expect(out.rows[0].imagePath).toBe("");
  });
});

describe("IELTS / TOEIC overview API", () => {
  beforeEach(() => {
    resetStore();
    seedVocabSets();
    // 16 listening sets (2 per zone x part) x 3 questions each.
    for (const zone of ["ielts", "toeic"]) {
      for (const part of ["1", "2", "3", "4"]) {
        for (let s = 1; s <= 2; s += 1) {
          const setId = `${zone}-p${part}-s${s}`;
          store.listening_sets.push({ id: setId, zone, part, title: `${zone} p${part} s${s}`, script: "", audioUrl: "", difficulty: "easy", sortOrder: s, segments: null, createdAt: new Date(), updatedAt: new Date() });
          for (let q = 1; q <= 3; q += 1) {
            store.listening_questions.push({ id: `${setId}-q${q}`, setId, qIndex: q, question: `Q${q}`, options: [], answer: "a", explanation: "" });
          }
        }
      }
    }
    store.voa_stories.push(
      { id: "voa-1", title: "Story One", audioUrl: "https://example.invalid/a.mp3", transcript: "t", level: "intermediate", sourceUrl: "", publishedDate: null, sortOrder: 1, createdAt: new Date() },
      { id: "voa-2", title: "Story Two", audioUrl: "https://example.invalid/b.mp3", transcript: "t", level: "intermediate", sourceUrl: "", publishedDate: null, sortOrder: 2, createdAt: new Date() },
    );
  });

  const getOverview = () =>
    findRoute(adminRoutes as never, "GET", "/admin/ielts-toeic/overview").handler(makeCtx()) as Promise<{
      listening: { byZonePart: Array<{ zone: string; part: string; sets: number | null; questions: number | null }>; error?: string };
      vocabulary: { sets: Array<{ id: string; wordCount: number | null; published: boolean; missing: boolean }> };
      reading: { byZone: Array<{ zone: string; passages: number | null; questions: number | null }>; migration0157Run: boolean | null };
      voa: { stories: number | null; quizQuestions: number | null; migration0158Run: boolean | null };
      speaking: { settings: { freeDailyGrant: number } | null };
      readingLists: { passages: Array<{ id: string }> };
      voaLists: { stories: Array<{ id: string; quizQuestionCount: number | null }> };
    }>;

  it("counts listening sets/questions per zone+part from real rows", async () => {
    const out = await getOverview();
    expect(out.listening.byZonePart).toHaveLength(8);
    for (const row of out.listening.byZonePart) {
      expect(row.sets).toBe(2);
      expect(row.questions).toBe(6);
    }
    expect(out.vocabulary.sets).toHaveLength(2);
    expect(out.vocabulary.sets.find((s) => s.id === TOEIC_VOCAB_ID)?.wordCount).toBe(12);
    expect(out.vocabulary.sets.find((s) => s.id === IELTS_VOCAB_ID)?.wordCount).toBe(8);
    expect(out.vocabulary.sets.every((s) => s.published === false && s.missing === false)).toBe(true);
  });

  it("flags migration 0157/0158 as not run when reading/VOA-quiz counts are 0", async () => {
    const out = await getOverview();
    expect(out.reading.byZone).toEqual([
      { zone: "ielts", passages: 0, questions: 0 },
      { zone: "toeic", passages: 0, questions: 0 },
    ]);
    expect(out.reading.migration0157Run).toBe(false);
    expect(out.readingLists.passages).toHaveLength(0);
    expect(out.voa.stories).toBe(2);
    expect(out.voa.quizQuestions).toBe(0);
    expect(out.voa.migration0158Run).toBe(false);
    expect(out.voaLists.stories.map((s) => s.quizQuestionCount)).toEqual([0, 0]);
    expect(out.speaking.settings?.freeDailyGrant).toBe(1);
  });

  it("flags the migrations as run once rows exist", async () => {
    store.reading_passages.push(
      { id: "r1", zone: "ielts", category: "academic", title: "P1", passage: "p", difficulty: "normal", sortOrder: 1, createdAt: new Date(), updatedAt: new Date() },
      { id: "r2", zone: "ielts", category: "academic", title: "P2", passage: "p", difficulty: "normal", sortOrder: 2, createdAt: new Date(), updatedAt: new Date() },
    );
    for (const pid of ["r1", "r2"]) {
      for (let q = 1; q <= 4; q += 1) {
        store.reading_questions.push({ id: `${pid}-q${q}`, passageId: pid, qIndex: q, question: `Q${q}`, options: [], answer: "a", explanation: "" });
      }
    }
    for (let q = 1; q <= 3; q += 1) {
      store.voa_quiz_questions.push({ id: `vq${q}`, storyId: "voa-1", qIndex: q, question: `Q${q}`, options: [], answer: "a", explanation: "" });
    }
    const out = await getOverview();
    expect(out.reading.migration0157Run).toBe(true);
    expect(out.reading.byZone).toEqual([
      { zone: "ielts", passages: 2, questions: 8 },
      { zone: "toeic", passages: 0, questions: 0 },
    ]);
    expect(out.readingLists.passages).toHaveLength(2);
    expect(out.voa.migration0158Run).toBe(true);
    expect(out.voa.quizQuestions).toBe(3);
  });
});

describe("admin console page wiring (static)", () => {
  it("page has every required section and the vocab toggle + migration flags", () => {
    const page = read("src/app/admin/ielts-toeic/page.tsx");
    for (const text of [
      "專區總覽",
      "單字集管理",
      "TOEIC 聽力 Part 1 照片",
      "聽力題目圖片",
      "閱讀文章",
      "VOA 測驗",
      "相關設定",
      "/admin/exam-vocabulary/${setId}",
      "/admin/ielts-toeic-assistant",
      "/admin/speaking-tickets",
      "migration 0157",
      "migration 0158",
    ]) {
      expect(page).toContain(text);
    }
    expect(page).not.toContain("listening-cover-");
  });

  it("nav no longer registers the console page (pivot 2026-12-12: IELTS/TOEIC admin hidden)", () => {
    const nav = read("src/app/admin/nav-sections.ts");
    expect(nav).not.toContain('href: "/admin/ielts-toeic"');
    expect(nav).not.toContain("IELTS／TOEIC 專區總覽");
    // The page file itself still exists (hidden, not deleted).
    expect(existsSync("src/app/admin/ielts-toeic/page.tsx")).toBe(true);
  });

  it("router registers the new admin routes", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain("./routes/ielts-toeic-admin-routes");
    const routes = read("src/server/routes/ielts-toeic-admin-routes.ts");
    for (const path of [
      "/admin/ielts-toeic/overview",
      "/admin/ielts-toeic/part1-images",
      "/listening/part1-images",
      "/admin/ielts-toeic/question-images",
      "/listening/question-images",
    ]) {
      expect(routes).toContain(path);
    }
  });

  it("platformSettings keys are the documented contract", () => {
    const lib = read("src/lib/toeic-part1-images.ts");
    expect(lib).toContain('TOEIC_PART1_IMAGES_SETTING_KEY = "toeic_part1_images"');
    const qlib = read("src/lib/listening-question-images.ts");
    expect(qlib).toContain('LISTENING_QUESTION_IMAGES_SETTING_KEY = "listening_question_images"');
    expect(qlib).toContain("LISTENING_QUESTION_IMAGE_MAP");
  });
});
