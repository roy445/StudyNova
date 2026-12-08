import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  LISTENING_MODE_META,
  questionTimeLimitSec,
  segmentIndexForTime,
  splitScriptIntoSegments,
} from "../src/lib/listening-sync";
import { signListeningAudioUrl, verifyListeningAudioToken } from "../src/server/audio-proxy";

// The signer reads the secret at call time; pin a test secret so these
// tests never depend on the developer's real .env.
process.env.SESSION_SECRET = "listening-test-secret";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const SCRIPT =
  "The museum opens at nine in the morning. Visitors must buy a ticket at the entrance. " +
  "The new exhibition shows paintings from the nineteenth century. Guided tours start every hour.";

describe("splitScriptIntoSegments", () => {
  it("returns one segment per question, back-to-back, all estimated", () => {
    const segments = splitScriptIntoSegments(SCRIPT, 4);
    expect(segments).toHaveLength(4);
    expect(segments.map((s) => s.qIndex)).toEqual([0, 1, 2, 3]);
    expect(segments.every((s) => s.estimated)).toBe(true);
    expect(segments.every((s) => s.audioUrl === null)).toBe(true);
    // Cumulative timeline: each segment starts where the previous ends.
    expect(segments[0].startSec).toBe(0);
    for (let i = 1; i < segments.length; i++) {
      expect(segments[i].startSec).toBe(segments[i - 1].endSec);
      expect(segments[i].endSec).toBeGreaterThan(segments[i].startSec);
    }
  });

  it("returns an empty list when there are no questions", () => {
    expect(splitScriptIntoSegments(SCRIPT, 0)).toEqual([]);
  });

  it("repeats the script slice when there are fewer sentences than questions", () => {
    const segments = splitScriptIntoSegments("One short sentence.", 3);
    expect(segments).toHaveLength(3);
    expect(segments.every((s) => s.text === "One short sentence.")).toBe(true);
    expect(segments[2].startSec).toBe(segments[1].endSec);
  });
});

describe("segmentIndexForTime", () => {
  it("maps timeline seconds to segment boundaries", () => {
    const segments = splitScriptIntoSegments(SCRIPT, 4);
    expect(segmentIndexForTime(segments, 0)).toBe(0);
    expect(segmentIndexForTime(segments, segments[0].endSec - 1)).toBe(0);
    expect(segmentIndexForTime(segments, segments[0].endSec)).toBe(1);
    expect(segmentIndexForTime(segments, segments[2].startSec)).toBe(2);
    // Past the end stays on the last segment.
    expect(segmentIndexForTime(segments, segments[3].endSec + 999)).toBe(3);
  });

  it("returns 0 for an empty segment list", () => {
    expect(segmentIndexForTime([], 10)).toBe(0);
  });
});

describe("questionTimeLimitSec", () => {
  it("is the segment duration plus the 15s answer grace", () => {
    // 30 words at 150 wpm = 12s of speech, so the limit is 12 + 15 = 27.
    const segments = splitScriptIntoSegments("word ".repeat(30).trim(), 1);
    expect(segments[0].endSec - segments[0].startSec).toBe(12);
    expect(questionTimeLimitSec(segments[0])).toBe(27);
  });

  it("floors at 20 seconds for very short segments", () => {
    const segments = splitScriptIntoSegments("Hi.", 1);
    // 1 word -> max(4s, ~0s) = 4s duration, 4 + 15 = 19 -> floored to 20.
    expect(questionTimeLimitSec(segments[0])).toBe(20);
  });
});

describe("LISTENING_MODE_META", () => {
  it("only exam counts as official record", () => {
    expect(LISTENING_MODE_META.exam.countsToRecord).toBe(true);
    expect(LISTENING_MODE_META.training.countsToRecord).toBe(false);
    expect(LISTENING_MODE_META.relaxed.countsToRecord).toBe(false);
  });

  it("relaxed is free and never enters the wrong-book", () => {
    expect(LISTENING_MODE_META.relaxed.consumesQuota).toBe(false);
    expect(LISTENING_MODE_META.relaxed.countsToWrongBook).toBe(false);
    // Training and exam do consume quota and do feed the wrong-book.
    expect(LISTENING_MODE_META.training.consumesQuota).toBe(true);
    expect(LISTENING_MODE_META.exam.consumesQuota).toBe(true);
    expect(LISTENING_MODE_META.training.countsToWrongBook).toBe(true);
    expect(LISTENING_MODE_META.exam.countsToWrongBook).toBe(true);
  });

  it("all three modes count toward the daily task", () => {
    expect(LISTENING_MODE_META.training.countsToDailyTask).toBe(true);
    expect(LISTENING_MODE_META.exam.countsToDailyTask).toBe(true);
    expect(LISTENING_MODE_META.relaxed.countsToDailyTask).toBe(true);
  });

  it("training gives immediate feedback, exam and relaxed do not", () => {
    expect(LISTENING_MODE_META.training.immediateFeedback).toBe(true);
    expect(LISTENING_MODE_META.exam.immediateFeedback).toBe(false);
    expect(LISTENING_MODE_META.relaxed.immediateFeedback).toBe(false);
  });
});

describe("listening routes: submit + check paths", () => {
  it("the routes file exposes submit and the new training-only check endpoint", () => {
    const routes = read("src/server/routes/listening-routes.ts");
    expect(routes).toContain('path: "/listening/sets/:id/submit"');
    expect(routes).toContain('path: "/listening/sets/:id/check"');
    expect(routes).toContain("checkSingleAnswer");
    expect(routes).toContain("listening-check");
    // Submit accepts the three modes (+ legacy "practice" -> "training").
    expect(routes).toContain('"training", "exam", "relaxed", "practice"');
    // Relaxed consumes no quota; the wrong-book excludes relaxed; the
    // teammate aggregates are exam-only.
    expect(routes).toContain("consumesQuota");
    expect(routes).toContain('ne(listeningAttempts.mode, "relaxed")');
    expect(routes).toContain('eq(listeningAttempts.mode, "exam")');
    // The set detail never leaks the raw audio URL.
    const listening = read("src/server/listening.ts");
    expect(listening).toContain("segmentsEstimated");
    expect(listening).not.toContain("audioUrl: set.audioUrl");
  });

  it("the audio proxy route exists with anti-download headers", () => {
    const proxy = read("src/app/api/audio/listening/route.ts");
    expect(proxy).toContain("verifyListeningAudioToken");
    expect(proxy).toContain('"content-disposition": "inline"');
    // No filename is ever attached to the disposition (the word only
    // appears in a prose comment explaining that rule).
    expect(proxy).not.toContain("filename=");
    expect(proxy).toContain('"cache-control": "private, no-store"');
    expect(proxy).toContain("audio/mpeg");
  });

  it("migration 0156 is registered after 0155", () => {
    const runner = read("scripts/apply-release-migrations.mjs");
    expect(runner.indexOf("0156_listening_segments.sql")).toBeGreaterThan(runner.indexOf("0155_speaking.sql"));
    const sql = read("drizzle/0156_listening_segments.sql");
    expect(sql).toContain('ADD COLUMN IF NOT EXISTS "segments" jsonb');
  });
});

describe("listening audio proxy signer", () => {
  const setId = "11111111-1111-1111-1111-111111111111";
  const viewerId = "22222222-2222-2222-2222-222222222222";

  function parseSigned(url: string) {
    const u = new URL(url, "http://localhost");
    return {
      path: u.pathname,
      set: u.searchParams.get("set"),
      q: Number(u.searchParams.get("q")),
      exp: Number(u.searchParams.get("exp")),
      sig: u.searchParams.get("sig") ?? "",
      v: u.searchParams.get("v"),
    };
  }

  it("signs a proxy URL that verifies for the same viewer", () => {
    const url = signListeningAudioUrl(setId, 2, viewerId);
    const parts = parseSigned(url);
    expect(parts.path).toBe("/api/audio/listening");
    expect(parts.set).toBe(setId);
    expect(parts.q).toBe(2);
    expect(parts.v).toBe(viewerId);
    // Default TTL is 30 minutes.
    expect(parts.exp - Math.floor(Date.now() / 1000)).toBeGreaterThan(1700);
    expect(parts.exp - Math.floor(Date.now() / 1000)).toBeLessThanOrEqual(1800);
    expect(verifyListeningAudioToken(setId, 2, viewerId, parts.exp, parts.sig)).toBe(true);
  });

  it("rejects a tampered signature", () => {
    const url = signListeningAudioUrl(setId, 0, viewerId);
    const parts = parseSigned(url);
    const tampered = `${parts.sig.slice(0, -1)}${parts.sig.endsWith("A") ? "B" : "A"}`;
    expect(tampered).not.toBe(parts.sig);
    expect(verifyListeningAudioToken(setId, 0, viewerId, parts.exp, tampered)).toBe(false);
  });

  it("rejects an expired token", () => {
    const url = signListeningAudioUrl(setId, 1, viewerId, -60);
    const parts = parseSigned(url);
    expect(verifyListeningAudioToken(setId, 1, viewerId, parts.exp, parts.sig)).toBe(false);
  });

  it("rejects the wrong viewer, set, or question index", () => {
    const url = signListeningAudioUrl(setId, 0, viewerId);
    const parts = parseSigned(url);
    expect(verifyListeningAudioToken(setId, 0, "33333333-3333-3333-3333-333333333333", parts.exp, parts.sig)).toBe(false);
    expect(verifyListeningAudioToken("99999999-9999-9999-9999-999999999999", 0, viewerId, parts.exp, parts.sig)).toBe(false);
    expect(verifyListeningAudioToken(setId, 1, viewerId, parts.exp, parts.sig)).toBe(false);
  });
});
