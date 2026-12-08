import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  DEFAULT_SPEAKING_TICKET_SETTINGS,
  IELTS_SPEAKING_STAGES,
  SPEAKING_REENTRY_GRACE_MINUTES,
  SPEAKING_SESSION_MINUTES,
  TOEIC_SPEAKING_STAGES,
  sanitizeSpeakingTicketSettings,
  speakingStageForElapsedMinutes,
  speakingStageNumber,
  speakingStagesForZone,
  speakingSubtitleForZone,
} from "../src/lib/speaking";
import {
  canReenterWithoutDeduction,
  isSessionExpired,
  sessionEndsAt,
  sessionRemainingMs,
  stageForElapsedMinutes,
  validateSpeakingHandout,
  validateSpeakingSummary,
} from "../src/server/speaking";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("speaking session timing", () => {
  it("defaults are one 60-minute session with a 10-minute re-entry grace", () => {
    expect(SPEAKING_SESSION_MINUTES).toBe(60);
    expect(SPEAKING_REENTRY_GRACE_MINUTES).toBe(10);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.sessionMinutes).toBe(60);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.graceMinutes).toBe(10);
  });

  it("IELTS stages follow Part 1 / Part 2 / Part 3 and sum to 60 minutes", () => {
    expect(IELTS_SPEAKING_STAGES.map((s) => s.id)).toEqual(["part1", "part2", "part3"]);
    expect(IELTS_SPEAKING_STAGES.reduce((n, s) => n + s.minutes, 0)).toBe(60);
    expect(stageForElapsedMinutes("ielts", 0)).toBe("part1");
    expect(stageForElapsedMinutes("ielts", 11)).toBe("part1");
    expect(stageForElapsedMinutes("ielts", 12)).toBe("part2");
    expect(stageForElapsedMinutes("ielts", 29)).toBe("part2");
    expect(stageForElapsedMinutes("ielts", 30)).toBe("part3");
    expect(stageForElapsedMinutes("ielts", 59)).toBe("part3");
  });

  it("TOEIC stages cover all five task types and sum to 60 minutes", () => {
    expect(TOEIC_SPEAKING_STAGES.map((s) => s.id)).toEqual(["read-aloud", "picture", "qa", "solution", "opinion"]);
    expect(TOEIC_SPEAKING_STAGES.reduce((n, s) => n + s.minutes, 0)).toBe(60);
    expect(stageForElapsedMinutes("toeic", 0)).toBe("read-aloud");
    expect(stageForElapsedMinutes("toeic", 8)).toBe("picture");
    expect(stageForElapsedMinutes("toeic", 46)).toBe("opinion");
    expect(speakingStagesForZone("toeic")).toBe(TOEIC_SPEAKING_STAGES);
  });

  it("has NO 4 x 15-minute segmentation: stages are per-zone and sum to 60", () => {
    // The old "分 4 段各 15 分鐘" wording was wrong for both zones and
    // was removed 2026-12-07. IELTS: 3 stages (12+18+30). TOEIC: 5
    // stages (8+12+12+14+14). There is no 4-segment concept left.
    expect(IELTS_SPEAKING_STAGES.length).toBe(3);
    expect(TOEIC_SPEAKING_STAGES.length).toBe(5);
    expect(speakingSubtitleForZone("ielts", "Ivy")).toContain("共 3 段");
    expect(speakingSubtitleForZone("toeic", "Victor")).toContain("共 5 段");
    expect(speakingSubtitleForZone("ielts", "Ivy")).not.toContain("4 段");
    expect(speakingSubtitleForZone("toeic", "Victor")).not.toContain("4 段");
    expect(speakingSubtitleForZone("ielts", "Ivy")).not.toContain("15 分鐘");
  });

  it("subtitle spells out the exact per-zone stage breakdown", () => {
    expect(speakingSubtitleForZone("ielts", "Ivy")).toBe(
      "與 Ivy 對話・分段語音對話（非即時通話），每場 60 分鐘，共 3 段：Part 1 訪談對話 12 分鐘 → Part 2 提示卡獨白 18 分鐘（1 分鐘準備＋2 分鐘獨白循環）→ Part 3 深入討論 30 分鐘。",
    );
    expect(speakingSubtitleForZone("toeic", "Victor")).toBe(
      "與 Victor 對話・分段語音對話（非即時通話），每場 60 分鐘，共 5 段：朗讀短文 8 分鐘 → 圖片描述 12 分鐘 → 問題回答 12 分鐘 → 提出解決方案 14 分鐘 → 表達意見 14 分鐘。",
    );
  });

  it("client stage lookup mirrors the server stage boundaries", () => {
    expect(speakingStageForElapsedMinutes("ielts", 0)).toBe("part1");
    expect(speakingStageForElapsedMinutes("ielts", 12)).toBe("part2");
    expect(speakingStageForElapsedMinutes("ielts", 30)).toBe("part3");
    expect(speakingStageForElapsedMinutes("toeic", 8)).toBe("picture");
    expect(speakingStageForElapsedMinutes("toeic", 46)).toBe("opinion");
    expect(speakingStageNumber("ielts", "part3")).toBe(3);
    expect(speakingStageNumber("toeic", "opinion")).toBe(5);
    expect(speakingStageNumber("toeic", "read-aloud")).toBe(1);
  });

  it("session ends exactly at 60 minutes", () => {
    const start = new Date("2026-12-07T10:00:00Z");
    const ends = sessionEndsAt(start, 60);
    expect(ends.toISOString()).toBe("2026-12-07T11:00:00.000Z");
    expect(sessionRemainingMs(ends, new Date("2026-12-07T10:30:00Z"))).toBe(30 * 60_000);
    expect(sessionRemainingMs(ends, new Date("2026-12-07T11:00:00Z"))).toBe(0);
    expect(isSessionExpired(ends, new Date("2026-12-07T10:59:59Z"))).toBe(false);
    expect(isSessionExpired(ends, new Date("2026-12-07T11:00:00Z"))).toBe(true);
  });
});

describe("ticket re-entry grace window", () => {
  const base = {
    status: "active",
    token: "spk_abc",
    presentedToken: "spk_abc",
    endsAt: new Date("2026-12-07T11:00:00Z"),
    lastSeenAt: new Date("2026-12-07T10:30:00Z"),
    graceMinutes: 10,
  };

  it("re-entry within 10 minutes with the same token does not re-deduct", () => {
    expect(canReenterWithoutDeduction({ ...base, now: new Date("2026-12-07T10:35:00Z") })).toBe(true);
    expect(canReenterWithoutDeduction({ ...base, now: new Date("2026-12-07T10:40:00Z") })).toBe(true);
  });

  it("re-entry after the grace window requires a new ticket", () => {
    expect(canReenterWithoutDeduction({ ...base, now: new Date("2026-12-07T10:40:01Z") })).toBe(false);
  });

  it("a wrong token, an ended session, or a past end time never re-enters free", () => {
    expect(canReenterWithoutDeduction({ ...base, presentedToken: "spk_other", now: new Date("2026-12-07T10:35:00Z") })).toBe(false);
    expect(canReenterWithoutDeduction({ ...base, status: "ended", now: new Date("2026-12-07T10:35:00Z") })).toBe(false);
    expect(canReenterWithoutDeduction({ ...base, now: new Date("2026-12-07T11:00:00Z") })).toBe(false);
  });
});

describe("ticket settings defaults (confirmed scheme)", () => {
  it("free users earn daily, Pro earns more, tickets are never sold", () => {
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.freeDailyGrant).toBe(1);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.proDailyGrant).toBe(3);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.proDailyGrant).toBeGreaterThan(DEFAULT_SPEAKING_TICKET_SETTINGS.freeDailyGrant);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.streak7Bonus).toBe(2);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.inviteBonus).toBe(2);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.dailyTasksBonus).toBe(1);
    expect(DEFAULT_SPEAKING_TICKET_SETTINGS.maxTicketsHeld).toBe(10);
  });

  it("sanitize keeps admin values and clamps bad ones to defaults", () => {
    expect(sanitizeSpeakingTicketSettings({ freeDailyGrant: 2, sessionMinutes: 45 })).toMatchObject({ freeDailyGrant: 2, sessionMinutes: 45 });
    expect(sanitizeSpeakingTicketSettings({ freeDailyGrant: -5, graceMinutes: 999 })).toMatchObject({
      freeDailyGrant: DEFAULT_SPEAKING_TICKET_SETTINGS.freeDailyGrant,
      graceMinutes: 60,
    });
    expect(sanitizeSpeakingTicketSettings(null)).toEqual(DEFAULT_SPEAKING_TICKET_SETTINGS);
  });
});

describe("handout and summary generation contracts", () => {
  const validHandout = {
    topic: "Describe a skill you would like to learn",
    vocabulary: [
      { word: "acquire", meaning: "獲得", example: "I want to acquire a new skill." },
      { word: "practice", meaning: "練習", example: "I practice every day." },
      { word: "patient", meaning: "有耐心的", example: "Be patient with yourself." },
      { word: "progress", meaning: "進步", example: "I can see my progress." },
    ],
    patterns: ["I would like to learn ... because ...", "One reason is that ...", "In the long run, ..."],
    structure: ["Opening: name the skill", "Main points: why and how", "Closing: what it brings you"],
    commonErrors: ["Do not memorise a fixed template", "Watch your past / present tense"],
  };

  it("accepts a genuinely filled handout for the session topic", () => {
    expect(validateSpeakingHandout(validHandout, "Describe a skill you would like to learn")).toBe(true);
  });

  it("rejects a fixed-template handout with missing fields", () => {
    expect(validateSpeakingHandout({ ...validHandout, vocabulary: [] }, "Describe a skill you would like to learn")).toBe(false);
    expect(validateSpeakingHandout({ ...validHandout, patterns: ["only one"] }, "Describe a skill you would like to learn")).toBe(false);
    expect(validateSpeakingHandout({ ...validHandout, topic: "" }, "Describe a skill you would like to learn")).toBe(false);
    expect(validateSpeakingHandout(null, "topic")).toBe(false);
  });

  const validSummary = {
    feedback: { pronunciation: "Clear overall.", fluency: "Some pauses.", grammar: "Mostly accurate.", vocabulary: "Good range." },
    corrections: [{ original: "I go to school yesterday.", corrected: "I went to school yesterday.", note: "Past tense." }],
    goldenSentences: ["I have always wanted to learn the piano."],
    overall: "A solid session with clear progress.",
  };

  it("accepts a complete four-item summary", () => {
    expect(validateSpeakingSummary(validSummary)).toBe(true);
  });

  it("rejects a summary missing a feedback item or with empty corrections", () => {
    expect(validateSpeakingSummary({ ...validSummary, feedback: { ...validSummary.feedback, grammar: "" } })).toBe(false);
    expect(validateSpeakingSummary({ ...validSummary, corrections: [{ original: "", corrected: "", note: "" }] })).toBe(false);
    expect(validateSpeakingSummary({ ...validSummary, overall: "" })).toBe(false);
  });
});

describe("speaking files and scope honesty", () => {
  it("migration creates all four tables idempotently plus the two feature rows", () => {
    const sql = read("drizzle/0155_speaking.sql");
    for (const table of ["speaking_tickets", "speaking_ticket_ledger", "speaking_sessions", "speaking_reviews"]) {
      expect(sql).toContain(`CREATE TABLE IF NOT EXISTS "${table}"`);
    }
    expect(sql).toContain("'ielts_speaking'");
    expect(sql).toContain("'toeic_speaking'");
    expect(sql).toContain("speaking_ticket_settings");
  });

  it("routes expose ticket, session, handout, summary, history and admin settings endpoints", () => {
    const routes = read("src/server/routes/speaking-routes.ts");
    for (const path of ["/speaking/tickets", "/speaking/tickets/claim-daily", "/speaking/sessions", "/speaking/sessions/:id/turn", "/speaking/sessions/:id/handout", "/speaking/sessions/:id/end", "/speaking/sessions/:id/summary", "/speaking/history", "/speaking/reviews", "/speaking/admin/settings"]) {
      expect(routes).toContain(`path: "${path}"`);
    }
  });

  it("component never claims a live call and states the unsupported-device case honestly", () => {
    const ui = read("src/components/SpeakingPractice.tsx");
    // The subtitle text itself lives in speakingSubtitleForZone (lib) —
    // the component must use it, and the lib text must carry the honesty
    // labels. (Checked here so a future edit cannot silently drop them.)
    expect(speakingSubtitleForZone("ielts", "Ivy")).toContain("分段語音對話");
    expect(speakingSubtitleForZone("ielts", "Ivy")).toContain("非即時通話");
    expect(ui).toContain("此裝置不支援語音");
    expect(ui).toContain("60 分鐘到自動結束");
    expect(ui).toContain("speakingSubtitleForZone");
    expect(ui).toContain("本場流程");
    expect(ui).not.toContain("分 4 段");
    expect(ui).not.toContain("4 段各");
    expect(ui).not.toMatch(/即時通話中|正在通話|live call/i);
  });

  it("server code states Kokoro is not feasible and uses browser speech instead", () => {
    const server = read("src/server/speaking.ts");
    expect(server).toContain("NOT feasible on Vercel serverless");
    expect(server).toContain("SpeechRecognition");
    expect(server).toContain("speechSynthesis");
    expect(server).not.toMatch(/kokoro.*speak|synthesizeWithKokoro/i);
  });

  it("all owned files exist", () => {
    for (const f of [
      "src/server/speaking.ts",
      "src/server/routes/speaking-routes.ts",
      "src/components/SpeakingPractice.tsx",
      "src/app/admin/speaking-tickets/page.tsx",
      "src/lib/speaking.ts",
      "drizzle/0155_speaking.sql",
      "tests/speaking.test.ts",
    ]) {
      expect(existsSync(resolve(root, f))).toBe(true);
    }
  });
});
