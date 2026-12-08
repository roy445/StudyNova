import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  LISTENING_ANSWER_GRACE_SEC,
  LISTENING_MODE_META,
  LISTENING_MODES,
  parseListeningMode,
  questionTimeLimitSec,
  segmentIndexForTime,
  splitScriptIntoSegments,
  splitScriptSentences,
  totalSegmentSeconds,
} from "../src/lib/listening-sync";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("splitScriptSentences", () => {
  it("does not split after title abbreviations or a.m./p.m.", () => {
    expect(splitScriptSentences("Mr. Park: Yes, Ms. Lin. How can I help you? Dr. Wu is here. Meet at 3 p.m. sharp.")).toEqual([
      "Mr. Park: Yes, Ms. Lin.",
      "How can I help you?",
      "Dr. Wu is here.",
      "Meet at 3 p.m. sharp.",
    ]);
    expect(splitScriptSentences("It is 10 a.m. now. See you at 5 p.m. tomorrow.")).toEqual([
      "It is 10 a.m. now.",
      "See you at 5 p.m. tomorrow.",
    ]);
  });
});

describe("splitScriptIntoSegments", () => {
  const script = "First sentence here. Second sentence here! Third sentence here? Fourth sentence here. Fifth sentence here. Sixth sentence here.";

  it("returns one segment per question with cumulative estimated times", () => {
    const segments = splitScriptIntoSegments(script, 3);
    expect(segments).toHaveLength(3);
    expect(segments.map((s) => s.qIndex)).toEqual([0, 1, 2]);
    expect(segments[0].startSec).toBe(0);
    expect(segments[1].startSec).toBe(segments[0].endSec);
    expect(segments[2].startSec).toBe(segments[1].endSec);
    expect(segments.every((s) => s.estimated)).toBe(true);
    expect(segments.every((s) => s.audioUrl === null)).toBe(true);
    expect(totalSegmentSeconds(segments)).toBe(segments[2].endSec);
  });

  it("still returns N segments when the script has fewer sentences than questions", () => {
    const segments = splitScriptIntoSegments("Only one sentence here.", 4);
    expect(segments).toHaveLength(4);
    expect(segments.every((s) => s.text.length > 0)).toBe(true);
  });

  it("returns no segments for zero questions", () => {
    expect(splitScriptIntoSegments(script, 0)).toEqual([]);
  });
});

describe("segmentIndexForTime", () => {
  const segments = splitScriptIntoSegments("One. Two. Three. Four. Five. Six.", 3);

  it("finds the segment playing at a given second", () => {
    expect(segmentIndexForTime(segments, 0)).toBe(0);
    expect(segmentIndexForTime(segments, segments[0].endSec - 1)).toBe(0);
    expect(segmentIndexForTime(segments, segments[0].endSec)).toBe(1);
    expect(segmentIndexForTime(segments, 9999)).toBe(2);
  });
});

describe("questionTimeLimitSec", () => {
  it("is the segment duration plus the answer grace, at least 20 seconds", () => {
    expect(questionTimeLimitSec({ qIndex: 0, text: "x", startSec: 0, endSec: 12, audioUrl: null, estimated: true })).toBe(12 + LISTENING_ANSWER_GRACE_SEC);
    expect(questionTimeLimitSec({ qIndex: 0, text: "x", startSec: 0, endSec: 2, audioUrl: null, estimated: true })).toBe(20);
  });
});

describe("listening modes", () => {
  it("has exactly three modes with distinct rules", () => {
    expect([...LISTENING_MODES].sort()).toEqual(["exam", "relaxed", "training"]);
    // Only exam counts as official record.
    expect(LISTENING_MODE_META.exam.countsToRecord).toBe(true);
    expect(LISTENING_MODE_META.training.countsToRecord).toBe(false);
    expect(LISTENING_MODE_META.relaxed.countsToRecord).toBe(false);
    // Relaxed is free and never enters the wrong-book.
    expect(LISTENING_MODE_META.relaxed.consumesQuota).toBe(false);
    expect(LISTENING_MODE_META.relaxed.countsToWrongBook).toBe(false);
    expect(LISTENING_MODE_META.relaxed.timer).toBe("none");
    // Exam is strict: no replay, no seeking, forced timer, no early transcript.
    expect(LISTENING_MODE_META.exam.replayable).toBe(false);
    expect(LISTENING_MODE_META.exam.seekable).toBe(false);
    expect(LISTENING_MODE_META.exam.timer).toBe("forced");
    expect(LISTENING_MODE_META.exam.transcriptBeforeSubmit).toBe(false);
    // Training suggests a pace but never locks; relaxed still counts to daily tasks.
    expect(LISTENING_MODE_META.training.timer).toBe("suggest");
    expect(LISTENING_MODE_META.training.immediateFeedback).toBe(true);
    expect(LISTENING_MODE_META.relaxed.countsToDailyTask).toBe(true);
  });

  it("parses stored mode values and rejects anything else", () => {
    expect(parseListeningMode("training")).toBe("training");
    expect(parseListeningMode("exam")).toBe("exam");
    expect(parseListeningMode("relaxed")).toBe("relaxed");
    expect(parseListeningMode("practice")).toBeNull();
    expect(parseListeningMode(null)).toBeNull();
  });

  it("migration 0156 adds the segments column", () => {
    const sql = read("drizzle/0156_listening_segments.sql");
    expect(sql).toContain('ADD COLUMN IF NOT EXISTS "segments"');
    expect(sql).toContain("listening_sets");
  });
});

describe("segment-synced ListeningPlayer", () => {
  const player = read("src/components/ListeningPlayer.tsx");

  it("takes segments + mode and derives the current segment from elapsed time", () => {
    expect(player).toContain("segments: ListeningSegment[]");
    expect(player).toContain("onSegmentChange");
    expect(player).toContain("segmentIndexForTime");
    expect(player).toContain("同步為預估");
  });

  it("plays real audio with one <audio> element and never exposes a download", () => {
    expect(player).toContain('controlsList="nodownload"');
    expect(player).toContain("onContextMenu");
    // No native controls attribute and no download link/button anywhere.
    expect(player).not.toMatch(/ controls[=\s/>]/);
    expect(player).not.toContain("<a ");
    expect(player).not.toContain("download=");
    expect(player).not.toContain("下載音檔");
  });

  it("keeps the big play button, speed buttons and warm voice", () => {
    expect(player).toContain("min-h-14");
    expect(player).toContain("min-h-11 min-w-11");
    expect(player).toContain("speakWarmly");
    expect(player).toContain("pickWarmVoice");
    expect(player).toContain("0.75");
    expect(player).toContain("1.25");
  });

  it("shows per-segment progress", () => {
    expect(player).toContain("第 ${currentIdx + 1} 段");
    expect(player).toContain("播放中");
  });
});

describe("zone pages: modes, timers, feedback, transcript gating", () => {
  for (const zone of ["ielts", "toeic"] as const) {
    const page = read(`src/app/(zones)/${zone}/page.tsx`);
    it(`${zone}: mode picker with first-visit note and remembered choice`, () => {
      expect(page).toContain("LISTENING_MODES.map");
      expect(page).toContain("第一次請選一個模式，之後會記住你的選擇");
      expect(page).toContain("localStorage.setItem(listeningModeStorageKey(ZONE), next)");
    });
    it(`${zone}: segments passed to the player with the zone lang`, () => {
      expect(page).toContain("segments={segments}");
      expect(page).toContain(`lang="${zone === "ielts" ? "en-GB" : "en-US"}"`);
      expect(page).toContain("onSegmentChange={handleSegmentChange}");
    });
    it(`${zone}: per-question timer locks in exam, only suggests in training, none in relaxed`, () => {
      expect(page).toContain("questionTimeLimitSec(currentSegment)");
      expect(page).toContain("時間到，已鎖定");
      expect(page).toContain("建議前往下一題");
      expect(page).toContain('mode !== "relaxed"');
      expect(page).toContain("scrollIntoView");
    });
    it(`${zone}: training immediate feedback via the check endpoint`, () => {
      expect(page).toContain("/listening/sets/${set.id}/check");
      expect(page).toContain("✓ 答對了");
      expect(page).toContain("✗ 答錯了，正確答案：");
    });
    it(`${zone}: transcript toggle before submit in training/relaxed, result-only in exam`, () => {
      expect(page).toContain("顯示逐字稿");
      expect(page).toContain("transcriptBeforeSubmit");
    });
    it(`${zone}: relaxed submit + completion message, mode badges in history`, () => {
      expect(page).toContain("完成聽力");
      expect(page).toContain("完成了這份聽力，輕鬆聽就是進步");
      expect(page).toContain("MODE_BADGE_LABEL[attempt.mode]");
      expect(page).toContain("無壓力模式的作答不會進入錯題本");
    });
    it(`${zone}: mobile padding on root divs and date inputs`, () => {
      expect(page).toContain("px-4 pb-8");
      expect(page).toContain("max-w-full min-h-11");
    });
  }
});

describe("zone mobile fixes", () => {
  it("ZoneInvite entry buttons are full-width on mobile, friend rows >=56px", () => {
    const c = read("src/components/ZoneInvite.tsx");
    expect(c).toContain("w-full sm:w-auto");
    expect(c).toContain("min-h-14");
  });

  it("ZoneAssistant input/send/close meet 44px", () => {
    const c = read("src/components/ZoneAssistant.tsx");
    expect(c).toContain("h-11");
    expect(c).toContain("min-h-11");
    expect(c).toContain("min-w-11");
  });

  it("ZonePk create/join buttons are 48px and full-width on mobile; scores stack under 480px", () => {
    const c = read("src/components/ZonePk.tsx");
    expect(c).toContain("minHeight: 48");
    expect(c).toContain("zone-pk-create");
    expect(c).toContain("zone-pk-scores");
    expect(c).toContain("minHeight: 44");
    const css = read("src/app/globals.css");
    expect(css).toContain(".zone-pk-scores");
    expect(css).toContain("@media (max-width: 480px)");
  });

  it("VoaDaily audio is 44px tall, complete button full-width on mobile, VOA credit kept", () => {
    const c = read("src/components/VoaDaily.tsx");
    expect(c).toContain("min-h-11 w-full");
    expect(c).toContain("w-full sm:w-auto");
    expect(c).toContain("來源：VOA Learning English");
  });

  it("ZoneQuota header row wraps", () => {
    expect(read("src/components/ZoneQuota.tsx")).toContain("flex flex-wrap items-center justify-between gap-2");
  });

  it("globals.css has the mobile zone block (44px back/skip, 1.5rem intro name)", () => {
    const css = read("src/app/globals.css");
    expect(css).toContain("@media (max-width: 640px)");
    expect(css).toContain(".zone-back");
    expect(css).toContain("min-height: 44px");
    expect(css).toContain(".zone-intro-skip");
    expect(css).toContain("font-size: 1.5rem");
  });
});
