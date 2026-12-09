import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { DEFAULT_TOEIC_PART1_IMAGES, TOEIC_PART1_SORT_ORDER_BY_TITLE } from "@/lib/toeic-part1-images";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Listening image-dependence audit (2026-12-09).
 *
 * Method: every question stem, option, explanation and set script in
 * drizzle/0148 (IELTS, 144 questions) and drizzle/0149 (TOEIC, 174
 * questions), plus every audio segment text in the Kokoro manifest
 * (~/workspace/proactivity/ielts-toeic-phase1-check/kokoro-full/manifest.json,
 * 48 sets), was read and judged on one question: can a student answer
 * this from the audio + options alone, without seeing any image?
 *
 * Result: 0 image-dependent questions outside TOEIC Part 1.
 * - IELTS Part 2 "where is …?" questions look map-like, but every script
 *   narrates the location in words ("to the left of the entrance",
 *   "on the eastern side, facing the water", "on the site of the old
 *   factory, about a five-minute walk to the north") and the options are
 *   verbal descriptions, not map labels — answerable from audio.
 * - IELTS Part 4 waggle dance: the lecture states in words that the angle
 *   shows direction and a longer waggle means the food is further away.
 * - TOEIC Part 2: the audio IS the question; the options are the replies
 *   to choose from — response appropriateness, no image.
 * - "Photo identification", "pick up a map", "photo exhibition" and
 *   "a map of the building" are objects mentioned in dialogue, never
 *   visuals the question asks about.
 * - The only questions that refer to a visual are the 36 TOEIC Part 1
 *   "Which statement best describes the photo?" items, whose 6 photos
 *   are wired via src/lib/toeic-part1-images.ts.
 *
 * This test locks the audit in: if a future question is added that
 * mentions a visual anywhere in its stem, the test fails and forces a
 * decision (generate the real image, or rewrite the question) instead
 * of silently shipping an unanswerable question.
 */

const VISUAL_WORDS = /\b(photo|picture|image|map|diagram|label|figure|chart|graph|shown)\b/i;

function extractStems(sql: string, file: "0148" | "0149"): string[] {
  const stems: string[] = [];
  if (file === "0148") {
    // INSERT INTO "listening_questions" (...) VALUES ('id', 'set_id', q_index, 'STEM', ...
    const re = /INSERT INTO "listening_questions"[^;]*?VALUES \('[^']+', '[^']+', \d+, '((?:[^']|'')*)',/g;
    for (const m of sql.matchAll(re)) stems.push(m[1].replace(/''/g, "'"));
  } else {
    // SELECT 'id', id, q_index, 'STEM', '[...]'::jsonb, ... FROM listening_sets WHERE ...
    const re = /SELECT '[^']+', id, \d+, '((?:[^']|'')*)', '\[/g;
    for (const m of sql.matchAll(re)) stems.push(m[1].replace(/''/g, "'"));
  }
  return stems;
}

describe("listening image-dependence audit", () => {
  const ieltsSql = read("drizzle/0148_ielts_listening_sets.sql");
  const toeicSql = read("drizzle/0149_toeic_listening_sets.sql");
  const ieltsStems = extractStems(ieltsSql, "0148");
  const toeicStems = extractStems(toeicSql, "0149");

  it("covers all 318 questions (IELTS 144 + TOEIC 174)", () => {
    expect(ieltsStems).toHaveLength(144);
    expect(toeicStems).toHaveLength(174);
  });

  it("the only visual-referring stems are the TOEIC Part 1 photo questions", () => {
    const visualStems = [...ieltsStems, ...toeicStems].filter((stem) => VISUAL_WORDS.test(stem));
    expect(visualStems).toHaveLength(36);
    for (const stem of visualStems) {
      expect(stem).toBe("Which statement best describes the photo?");
    }
    expect(ieltsStems.filter((stem) => VISUAL_WORDS.test(stem))).toHaveLength(0);
  });

  it("every image-dependent set (TOEIC Part 1, 6 sets) has a photo mapped", () => {
    expect(Object.keys(DEFAULT_TOEIC_PART1_IMAGES).map(Number).sort()).toEqual([1, 2, 3, 4, 5, 6]);
    for (const [title, order] of Object.entries(TOEIC_PART1_SORT_ORDER_BY_TITLE)) {
      expect(DEFAULT_TOEIC_PART1_IMAGES[order]).toBeDefined();
      expect(toeicSql).toContain(`'${title}'`);
    }
    // The 6 Part 1 sets are exactly the ones whose questions are photo questions.
    const p1Titles = Object.keys(TOEIC_PART1_SORT_ORDER_BY_TITLE);
    expect(p1Titles).toHaveLength(6);
  });

  it("no question stem asks about a map, diagram, label or figure", () => {
    for (const stem of [...ieltsStems, ...toeicStems]) {
      expect(stem).not.toMatch(/\b(map|diagram|label|figure)\b/i);
    }
  });
});
