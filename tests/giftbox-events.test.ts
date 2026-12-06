import { readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";
import {
  giftEventWindow,
  isGiftEventActive,
  parseDailyOpenTime,
  parseGiftPrizes,
  prizeRewardText,
  taipeiParts,
  type GiftPrize,
} from "@/server/giftbox";

/** A Date from a Taipei wall time: date + "HH:MM" in Asia/Taipei. */
function taipeiAt(date: string, hm: string): Date {
  return new Date(Date.parse(`${date}T${hm}:00+08:00`));
}

const EVENT = { startDate: "2026-12-20", endDate: "2026-12-26", dailyOpenTime: "20:00" };

describe("gift event window (Asia/Taipei)", () => {
  it("is upcoming before the start date, counting down to day one at 20:00", () => {
    const window = giftEventWindow(EVENT, taipeiAt("2026-12-19", "12:00"));
    expect(window.state).toBe("upcoming");
    expect(window.nextOpenAt).toBe(taipeiAt("2026-12-20", "20:00").toISOString());
  });

  it("waits before 20:00 on an event day and opens at exactly 20:00", () => {
    const waiting = giftEventWindow(EVENT, taipeiAt("2026-12-22", "19:59"));
    expect(waiting.state).toBe("waiting");
    expect(waiting.nextOpenAt).toBe(taipeiAt("2026-12-22", "20:00").toISOString());
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-22", "20:00")).state).toBe("open");
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-22", "23:59")).state).toBe("open");
  });

  it("closes after 23:59 and waits again the next morning", () => {
    // 2026-12-23 00:30 Taipei is still the 23rd — after the 22nd's window.
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-23", "00:30")).state).toBe("waiting");
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-23", "20:00")).state).toBe("open");
  });

  it("is ended after the end date, and open on the last day", () => {
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-26", "21:00")).state).toBe("open");
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-27", "20:00")).state).toBe("ended");
    expect(giftEventWindow(EVENT, taipeiAt("2026-12-27", "20:00")).nextOpenAt).toBeNull();
  });

  it("honours a custom daily open time", () => {
    const custom = { ...EVENT, dailyOpenTime: "18:30" };
    expect(giftEventWindow(custom, taipeiAt("2026-12-22", "18:29")).state).toBe("waiting");
    expect(giftEventWindow(custom, taipeiAt("2026-12-22", "18:30")).state).toBe("open");
    expect(giftEventWindow(custom, taipeiAt("2026-12-22", "18:30")).opensAt).toBe("18:30");
  });

  it("uses Taipei wall time, not the server timezone", () => {
    // 2026-12-22 19:00 UTC = 2026-12-23 03:00 Taipei (still waiting that day).
    const window = giftEventWindow(EVENT, new Date("2026-12-22T19:00:00Z"));
    expect(taipeiParts(new Date("2026-12-22T19:00:00Z")).date).toBe("2026-12-23");
    expect(window.state).toBe("waiting");
  });
});

describe("gift event activation (no worker)", () => {
  it("a scheduled event opens on its own once its dates arrive", () => {
    expect(isGiftEventActive({ status: "scheduled", startDate: "2026-12-20", endDate: "2026-12-26" }, taipeiAt("2026-12-22", "12:00"))).toBe(true);
    expect(isGiftEventActive({ status: "scheduled", startDate: "2026-12-20", endDate: "2026-12-26" }, taipeiAt("2026-12-19", "12:00"))).toBe(false);
    expect(isGiftEventActive({ status: "scheduled", startDate: "2026-12-20", endDate: "2026-12-26" }, taipeiAt("2026-12-27", "12:00"))).toBe(false);
  });

  it("draft and ended events never open", () => {
    const inRange = taipeiAt("2026-12-22", "21:00");
    expect(isGiftEventActive({ status: "draft", startDate: "2026-12-20", endDate: "2026-12-26" }, inRange)).toBe(false);
    expect(isGiftEventActive({ status: "ended", startDate: "2026-12-20", endDate: "2026-12-26" }, inRange)).toBe(false);
    expect(isGiftEventActive({ status: "live", startDate: "2026-12-20", endDate: "2026-12-26" }, inRange)).toBe(true);
  });
});

describe("permanent Pro prize", () => {
  it("parses a membership_permanent tier with no amounts and describes it as 永久", () => {
    const prizes = parseGiftPrizes([
      { id: "grand", label: "Nova Pro 永久", kind: "membership_permanent", probability: 1 },
      { id: "small", label: "Nova +10", kind: "nova", nova: 10, probability: 99 },
    ]);
    expect(prizes).toHaveLength(2);
    expect(prizes?.[0]).toMatchObject({ kind: "membership_permanent" });
    expect(prizeRewardText(prizes![0])).toBe("Nova Pro 永久");
  });

  it("still rejects a permanent tier in a table that does not sum to 100", () => {
    expect(
      parseGiftPrizes([{ id: "grand", label: "Nova Pro 永久", kind: "membership_permanent", probability: 2 }]),
    ).toBeNull();
  });
});

describe("daily open time parsing", () => {
  it("accepts HH:MM and rejects the rest", () => {
    expect(parseDailyOpenTime("20:00")).toBe(1200);
    expect(parseDailyOpenTime("08:30")).toBe(510);
    expect(parseDailyOpenTime("24:00")).toBeNull();
    expect(parseDailyOpenTime("8:00")).toBeNull();
    expect(parseDailyOpenTime("")).toBeNull();
    expect(parseDailyOpenTime(undefined)).toBeNull();
  });
});

describe("gift events release migration", () => {
  it("creates gift_events and the per-event claim constraint", async () => {
    const sql = await readFile("drizzle/0143_gift_events.sql", "utf8");
    expect(sql).toMatch(/CREATE TABLE IF NOT EXISTS "gift_events"/i);
    expect(sql).toMatch(/"status" text NOT NULL DEFAULT 'draft'/i);
    expect(sql).toMatch(/ADD COLUMN IF NOT EXISTS "event_id"/i);
    expect(sql).toMatch(/UNIQUE INDEX IF NOT EXISTS "giftbox_claim_user_event_draw_uq"/i);
    expect(sql).toMatch(/DROP INDEX IF EXISTS "giftbox_claim_user_date_uq"/i);
    expect(sql).not.toMatch(/DROP TABLE/i);
  });

  it("is included in the release migration runner after 0142", async () => {
    const runner = await readFile("scripts/apply-release-migrations.mjs", "utf8");
    expect(runner).toContain('"0143_gift_events.sql"');
    expect(runner.indexOf('"0143_gift_events.sql"')).toBeGreaterThan(runner.indexOf('"0142_giftbox_claims.sql"'));
  });
});
