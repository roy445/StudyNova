import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Guards the wiring behind the TOEIC/IELTS vocab empty state: the zone pages
// hardcode a vocab set id and a word count, and the seed migrations must
// contain exactly that set (enabled) with exactly that many words. If any
// of these drift, the zone shows an empty vocab section even after the set
// is published. No database needed: this parses the migration SQL and the
// zone pages.
const ZONES = [
  {
    zone: "ielts",
    migration: "drizzle/0150_ielts_vocab.sql",
    page: "src/app/(zones)/ielts/page.tsx",
    expectedTitle: "IELTS 核心單字",
  },
  {
    zone: "toeic",
    migration: "drizzle/0151_toeic_vocab.sql",
    page: "src/app/(zones)/toeic/page.tsx",
    expectedTitle: "TOEIC 核心單字",
  },
] as const;

describe("zone vocab wiring (migrations 0150/0151 vs zone pages)", () => {
  for (const { zone, migration, page, expectedTitle } of ZONES) {
    it(`${zone}: zone page VOCAB_SET_ID matches the seeded set, which is enabled with the same word count`, () => {
      const sql = read(migration);
      const pageSrc = read(page);

      const setRow = sql.match(
        /INSERT INTO "?exam_vocabulary_sets"? \([^)]*\)\s*VALUES \('([0-9a-f-]{36})', '([^']+)', '[^']*', '[^']*', (true|false), (true|false), (\d+)\)/,
      );
      expect(setRow, `${migration} must insert one vocab set`).not.toBeNull();
      const [, setId, title, enabled, published] = setRow!;
      expect(title).toBe(expectedTitle);
      // The set must be enabled: the public catalog/detail/progress endpoints
      // require enabled=true AND published=true, and publishing is the
      // admin toggle's job — an enabled=false seed could never be fixed
      // from the admin console.
      expect(enabled).toBe("true");
      // Seeds ship unpublished by design; the admin publish toggle flips this.
      expect(published).toBe("false");

      const pageSetId = pageSrc.match(/const VOCAB_SET_ID = "([0-9a-f-]{36})";/)?.[1];
      expect(pageSetId, `${page} must hardcode a VOCAB_SET_ID`).toBeDefined();
      expect(pageSetId).toBe(setId);

      // Count the item rows that reference this set id. 0150 rows are
      // ('<item-id>', '<set-id>', ...) while 0151 rows are
      // ('<set-id>', '<unit-id>', '<word>', ...); both start a line with
      // "('" once leading whitespace is trimmed. Unit/set inserts start
      // their line with VALUES/INSERT, so they are not counted.
      const total = sql
        .split("\n")
        .filter((line) => line.trimStart().startsWith("('") && line.includes(`'${setId}'`)).length;
      expect(total).toBeGreaterThan(1000);

      const displayed = pageSrc.match(/counts=\{\{[^}]*vocab: (\d+)/)?.[1];
      expect(displayed, `${page} must display a vocab count`).toBeDefined();
      expect(Number(displayed)).toBe(total);
    });
  }

  it("both seed sets are distinct and their units are enabled", () => {
    const ids = new Set<string>();
    for (const { migration } of ZONES) {
      const sql = read(migration);
      const setId = sql.match(/VALUES \('([0-9a-f-]{36})',/)?.[1];
      expect(setId).toBeDefined();
      expect(ids.has(setId!)).toBe(false);
      ids.add(setId!);
      // Every unit insert in the seed must carry enabled=true, otherwise
      // the public detail endpoint (which filters enabled units) would
      // return a set with zero units.
      const unitInserts = [...sql.matchAll(/INSERT INTO "?exam_vocabulary_units"?[\s\S]*?VALUES \([^)]*?, (true|false)\)/g)];
      expect(unitInserts.length).toBeGreaterThan(0);
      for (const match of unitInserts) expect(match[1]).toBe("true");
    }
    expect(ids.size).toBe(2);
  });
});
