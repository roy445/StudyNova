import { describe, expect, it } from "vitest";
import {
  findOverlappingSchedules,
  parseFestivalMode,
  parseFestivalSchedules,
  resolveActiveFestival,
  taipeiDateString,
  type FestivalSchedule,
} from "@/server/festival";

const christmasSchedule: FestivalSchedule = {
  id: "sched-christmas",
  festival: "christmas",
  start: "2026-12-20",
  end: "2026-12-26",
  enabled: true,
};

describe("taipeiDateString", () => {
  it("converts UTC instants to Asia/Taipei calendar dates", () => {
    // 2026-12-05 16:00 UTC == 2026-12-06 00:00 Taipei
    expect(taipeiDateString(new Date("2026-12-05T16:00:00Z"))).toBe("2026-12-06");
    expect(taipeiDateString(new Date("2026-12-05T15:59:00Z"))).toBe("2026-12-05");
  });
});

describe("resolveActiveFestival", () => {
  it("manual mode wins over a matching schedule", () => {
    const resolved = resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
      mode: { mode: "manual", manualFestival: "halloween" },
      schedules: [christmasSchedule],
    });
    expect(resolved).toEqual({ festival: "halloween", source: "manual" });
  });

  it("manual mode with the default festival resolves to default", () => {
    const resolved = resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
      mode: { mode: "manual", manualFestival: "default" },
      schedules: [christmasSchedule],
    });
    expect(resolved).toEqual({ festival: "default", source: "default" });
  });

  it("matches a schedule inside its window, inclusive of both boundary days", () => {
    // Start boundary: 2026-12-19 16:00 UTC == 2026-12-20 00:00 Taipei
    expect(
      resolveActiveFestival(new Date("2026-12-19T16:00:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [christmasSchedule],
      }),
    ).toEqual({ festival: "christmas", source: "schedule", scheduleId: "sched-christmas", schedule: christmasSchedule });
    // End boundary: 2026-12-26 15:59 UTC == 2026-12-26 23:59 Taipei
    expect(
      resolveActiveFestival(new Date("2026-12-26T15:59:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [christmasSchedule],
      }).source,
    ).toBe("schedule");
  });

  it("does not match the day before the start or the day after the end", () => {
    expect(
      resolveActiveFestival(new Date("2026-12-19T15:59:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [christmasSchedule],
      }),
    ).toEqual({ festival: "default", source: "default" });
    // 2026-12-26 16:00 UTC == 2026-12-27 00:00 Taipei
    expect(
      resolveActiveFestival(new Date("2026-12-26T16:00:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [christmasSchedule],
      }),
    ).toEqual({ festival: "default", source: "default" });
  });

  it("on overlap the earliest start wins", () => {
    const later: FestivalSchedule = { id: "sched-lny", festival: "lunar-new-year", start: "2026-12-24", end: "2026-12-31", enabled: true };
    const earlier: FestivalSchedule = { id: "sched-halloween", festival: "halloween", start: "2026-12-22", end: "2026-12-25", enabled: true };
    // Input order is deliberately reversed; the resolver must still pick the earliest start.
    const resolved = resolveActiveFestival(new Date("2026-12-24T04:00:00Z"), {
      mode: { mode: "auto", manualFestival: "christmas" },
      schedules: [later, earlier],
    });
    expect(resolved.festival).toBe("halloween");
    expect(resolved.scheduleId).toBe("sched-halloween");
  });

  it("ignores disabled schedules", () => {
    const disabled: FestivalSchedule = { ...christmasSchedule, enabled: false };
    expect(
      resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [disabled],
      }),
    ).toEqual({ festival: "default", source: "default" });
  });

  it("falls back to default with auto mode and no schedules", () => {
    expect(
      resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
        mode: { mode: "auto", manualFestival: "christmas" },
        schedules: [],
      }),
    ).toEqual({ festival: "default", source: "default" });
  });

  it("falls back to the legacy active_festival when festival_mode was never saved", () => {
    expect(
      resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
        mode: null,
        schedules: [],
        legacy: { festival: "halloween", enabled: true },
      }),
    ).toEqual({ festival: "halloween", source: "manual" });
    expect(
      resolveActiveFestival(new Date("2026-12-22T04:00:00Z"), {
        mode: null,
        schedules: [],
        legacy: { festival: "christmas", enabled: false },
      }),
    ).toEqual({ festival: "default", source: "default" });
  });
});

describe("parseFestivalMode", () => {
  it("returns null for missing or invalid values", () => {
    expect(parseFestivalMode(null)).toBeNull();
    expect(parseFestivalMode("auto")).toBeNull();
    expect(parseFestivalMode({ mode: "sometimes", manualFestival: "christmas" })).toBeNull();
  });

  it("parses valid modes and coerces an unknown manual festival", () => {
    expect(parseFestivalMode({ mode: "auto", manualFestival: "halloween" })).toEqual({
      mode: "auto",
      manualFestival: "halloween",
    });
    expect(parseFestivalMode({ mode: "manual", manualFestival: "not-a-festival" })).toEqual({
      mode: "manual",
      manualFestival: "christmas",
    });
  });
});

describe("parseFestivalSchedules", () => {
  it("drops invalid rows and sorts by start date", () => {
    const parsed = parseFestivalSchedules({
      schedules: [
        { id: "b", festival: "halloween", start: "2026-10-25", end: "2026-10-31", enabled: true },
        { id: "", festival: "christmas", start: "2026-12-20", end: "2026-12-26", enabled: true },
        { id: "c", festival: "easter", start: "2026-04-01", end: "2026-04-05", enabled: true },
        { id: "d", festival: "christmas", start: "2026-02-30", end: "2026-03-01", enabled: true },
        { id: "e", festival: "christmas", start: "2026-12-26", end: "2026-12-20", enabled: true },
        { id: "a", festival: "christmas", start: "2026-12-20", end: "2026-12-26", enabled: true },
      ],
    });
    expect(parsed.map((row) => row.id)).toEqual(["b", "a"]);
  });

  it("returns an empty list for missing or malformed values", () => {
    expect(parseFestivalSchedules(null)).toEqual([]);
    expect(parseFestivalSchedules({ schedules: "nope" })).toEqual([]);
  });
});

describe("findOverlappingSchedules", () => {
  it("finds overlaps and skips the row being edited", () => {
    const rows = [christmasSchedule];
    expect(findOverlappingSchedules(rows, { start: "2026-12-26", end: "2026-12-28" })).toHaveLength(1);
    expect(findOverlappingSchedules(rows, { start: "2026-12-27", end: "2026-12-28" })).toHaveLength(0);
    expect(
      findOverlappingSchedules(rows, { start: "2026-12-26", end: "2026-12-28" }, "sched-christmas"),
    ).toHaveLength(0);
  });
});
