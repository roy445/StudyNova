import { describe, expect, it } from "vitest";
import { checkinFullBonus, checkinMonthMaxTotal, checkinReward, checkinStreak, daysInMonth, nextMilestone } from "@/lib/checkin-rewards";

describe("daily check-in rewards", () => {
  it("uninterrupted full month gives EXTRA +1000 on top", () => {
    expect(checkinFullBonus()).toBe(1000);
    expect(checkinMonthMaxTotal(28)).toBe(1740);
    expect(checkinMonthMaxTotal(29)).toBe(1770);
    expect(checkinMonthMaxTotal(30)).toBe(1800);
    expect(checkinMonthMaxTotal(31)).toBe(1830);
    for (const days of [28, 29, 30, 31]) {
      let total = 0;
      for (let n = 1; n <= days; n++) total += checkinReward(n, days, true).total;
      expect(total).toBe(checkinMonthMaxTotal(days));
    }
  });
  it("rewards escalate and milestones land on 7/14/21", () => {
    expect(checkinReward(1, 30, false).total).toBe(10);
    expect(checkinReward(7, 30, false).total).toBe(60);
    expect(checkinReward(14, 30, false).total).toBe(95);
    expect(checkinReward(21, 30, false).total).toBe(140);
    expect(checkinReward(30, 30, false).total).toBe(30);
    expect(checkinReward(30, 30, true).total).toBe(1030);
  });
  it("missed day: no full bonus, streak resets", () => {
    const signed = new Set(["2026-12-01", "2026-12-02", "2026-12-04"]);
    expect(checkinStreak(signed, "2026-12-04")).toBe(1);
    expect(checkinStreak(signed, "2026-12-05")).toBe(1);
    expect(checkinStreak(signed, "2026-12-06")).toBe(0);
  });
  it("month lengths incl leap February", () => {
    expect(daysInMonth(2026, 2)).toBe(28);
    expect(daysInMonth(2028, 2)).toBe(29);
    expect(daysInMonth(2026, 12)).toBe(31);
    expect(nextMilestone(6)).toEqual({ at: 7, bonus: 50 });
    expect(nextMilestone(21)).toBeNull();
  });
});
