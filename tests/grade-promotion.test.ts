import { describe, expect, it } from "vitest";
import { CRON_TASKS } from "@/server/queue";
import {
  isPromotionDay,
  nextGrade,
  planGradePromotion,
  runGradePromotion,
  schoolYearFor,
  taipeiParts,
  type GradePromotionStore,
  type PromotionCandidate,
} from "@/server/grade-promotion";

/* 台北時間邊界：2027-08-31T16:00:00Z 就是台北 2027-09-01 00:00。 */

describe("taipeiParts / schoolYearFor / isPromotionDay", () => {
  it("converts UTC to Taipei date parts", () => {
    expect(taipeiParts(new Date("2027-08-31T15:59:59Z"))).toEqual({ year: 2027, month: 8, day: 31 });
    expect(taipeiParts(new Date("2027-08-31T16:00:00Z"))).toEqual({ year: 2027, month: 9, day: 1 });
    expect(taipeiParts(new Date("2027-09-01T10:00:00Z"))).toEqual({ year: 2027, month: 9, day: 1 });
  });

  it("school year starts on September 1", () => {
    expect(schoolYearFor(new Date("2027-08-31T15:59:59Z"))).toBe(2026);
    expect(schoolYearFor(new Date("2027-08-31T16:00:00Z"))).toBe(2027);
    expect(schoolYearFor(new Date("2027-01-15T00:00:00Z"))).toBe(2026);
    expect(schoolYearFor(new Date("2026-12-01T00:00:00Z"))).toBe(2026);
  });

  it("8/31 does not promote, 9/1 does", () => {
    expect(isPromotionDay(new Date("2027-08-31T15:59:59Z"))).toBe(false);
    expect(isPromotionDay(new Date("2027-08-31T16:00:00Z"))).toBe(true);
    expect(isPromotionDay(new Date("2027-10-05T00:00:00Z"))).toBe(true);
    expect(isPromotionDay(new Date("2027-01-15T00:00:00Z"))).toBe(false);
  });
});

describe("nextGrade", () => {
  it("advances 1->2 and 2->3, graduates at 3", () => {
    expect(nextGrade(1)).toBe(2);
    expect(nextGrade(2)).toBe(3);
    expect(nextGrade(3)).toBe(null);
    expect(nextGrade(0)).toBe(null);
    expect(nextGrade(4)).toBe(null);
  });
});

describe("planGradePromotion", () => {
  it("plans promotes, graduations, and skips", () => {
    const candidates: PromotionCandidate[] = [
      { userId: "u1", status: "active", grade: 1, alreadyPromoted: false },
      { userId: "u2", status: "active", grade: 2, alreadyPromoted: false },
      { userId: "u3", status: "active", grade: 3, alreadyPromoted: false },
      { userId: "u4", status: "active", grade: null, alreadyPromoted: false },
      { userId: "u5", status: "active", grade: 1, alreadyPromoted: true },
      { userId: "u6", status: "blocked", grade: 1, alreadyPromoted: false },
      { userId: "u7", status: "active", grade: 9, alreadyPromoted: false },
    ];
    const plan = planGradePromotion(candidates, 2027);
    expect(plan.schoolYear).toBe(2027);
    expect(plan.actions).toEqual([
      { kind: "promote", userId: "u1", fromGrade: 1, toGrade: 2 },
      { kind: "promote", userId: "u2", fromGrade: 2, toGrade: 3 },
      { kind: "graduated", userId: "u3", fromGrade: 3 },
      { kind: "skipped", userId: "u4", reason: "no-grade" },
      { kind: "skipped", userId: "u5", reason: "already-promoted" },
      { kind: "skipped", userId: "u6", reason: "inactive" },
      { kind: "skipped", userId: "u7", reason: "unknown-grade" },
    ]);
  });
});

/* 記憶體 store：行為與 db store 相同（有條件更新 + 升學紀錄），但不用資料庫。
   ops 只記錄兩種寫入，證明升學除了改年級、寫升學紀錄之外不動任何東西。 */

type MemUser = { status: string; grade: number | null };

function makeStore(initial: Record<string, MemUser>) {
  const users = new Map(Object.entries(initial));
  const logs = new Map<string, { fromGrade: number; toGrade: number | null; status: string }>();
  const ops: string[] = [];
  const store: GradePromotionStore = {
    async listCandidates(schoolYear) {
      return [...users.entries()].map(([userId, u]) => ({
        userId,
        status: u.status,
        grade: u.grade,
        alreadyPromoted: logs.has(`${schoolYear}:${userId}`),
      }));
    },
    async applyPromotion({ userId, fromGrade, toGrade, schoolYear }) {
      const u = users.get(userId);
      if (!u || u.grade !== fromGrade) return false;
      u.grade = toGrade;
      logs.set(`${schoolYear}:${userId}`, { fromGrade, toGrade, status: "promoted" });
      ops.push("update:user_settings.grade");
      ops.push("insert:grade_promotions");
      return true;
    },
    async markGraduated({ userId, fromGrade, schoolYear }) {
      const key = `${schoolYear}:${userId}`;
      if (logs.has(key)) return false;
      logs.set(key, { fromGrade, toGrade: null, status: "graduated" });
      ops.push("insert:grade_promotions");
      return true;
    },
  };
  return { store, users, logs, ops };
}

const SEP_1_2027 = new Date("2027-09-01T10:00:00Z"); // 台北 2027-09-01 18:00
const AUG_31_2027 = new Date("2027-08-31T15:59:59Z"); // 台北 2027-08-31 23:59:59

describe("runGradePromotion (in-memory store)", () => {
  it("promotes 1->2 and 2->3, graduates grade 3, skips no-grade and inactive", async () => {
    const { store, users, logs, ops } = makeStore({
      u1: { status: "active", grade: 1 },
      u2: { status: "active", grade: 2 },
      u3: { status: "active", grade: 3 },
      u4: { status: "active", grade: null },
      u5: { status: "blocked", grade: 1 },
    });
    const result = await runGradePromotion({ now: SEP_1_2027, store });
    expect(result.ran).toBe(true);
    if (!result.ran) return;
    expect(result.schoolYear).toBe(2027);
    expect(result.promoted).toBe(2);
    expect(result.graduated).toBe(1);
    expect(result.skipped).toBe(2);
    expect(users.get("u1")?.grade).toBe(2);
    expect(users.get("u2")?.grade).toBe(3);
    expect(users.get("u3")?.grade).toBe(3); // 高三不變
    expect(users.get("u4")?.grade).toBe(null);
    expect(logs.get("2027:u1")).toEqual({ fromGrade: 1, toGrade: 2, status: "promoted" });
    expect(logs.get("2027:u2")).toEqual({ fromGrade: 2, toGrade: 3, status: "promoted" });
    expect(logs.get("2027:u3")).toEqual({ fromGrade: 3, toGrade: null, status: "graduated" });
    expect(logs.has("2027:u4")).toBe(false);
    expect(logs.has("2027:u5")).toBe(false);
    // 升學只寫這兩種東西：改年級、寫升學紀錄。沒有作答、成績、歷程。
    expect(ops.every((op) => op === "update:user_settings.grade" || op === "insert:grade_promotions")).toBe(true);
  });

  it("is idempotent within a school year", async () => {
    const { store, users } = makeStore({
      u1: { status: "active", grade: 1 },
      u2: { status: "active", grade: 3 },
    });
    const first = await runGradePromotion({ now: SEP_1_2027, store });
    expect(first.ran).toBe(true);
    const second = await runGradePromotion({ now: SEP_1_2027, store });
    expect(second.ran).toBe(true);
    if (!second.ran) return;
    expect(second.promoted).toBe(0);
    expect(second.graduated).toBe(0);
    expect(users.get("u1")?.grade).toBe(2); // 沒有變成 3
    expect(users.get("u2")?.grade).toBe(3);
  });

  it("promotes again next school year", async () => {
    const { store, users } = makeStore({ u1: { status: "active", grade: 1 } });
    await runGradePromotion({ now: SEP_1_2027, store });
    const next = await runGradePromotion({ now: new Date("2028-09-01T10:00:00Z"), store });
    expect(next.ran).toBe(true);
    if (!next.ran) return;
    expect(next.promoted).toBe(1);
    expect(users.get("u1")?.grade).toBe(3);
  });

  it("does nothing on 8/31", async () => {
    const { store, users, ops } = makeStore({ u1: { status: "active", grade: 1 } });
    const result = await runGradePromotion({ now: AUG_31_2027, store });
    expect(result.ran).toBe(false);
    if (result.ran) return;
    expect(result.reason).toBe("not-september");
    expect(users.get("u1")?.grade).toBe(1);
    expect(ops).toEqual([]);
  });

  it("promotes a user whose grade was set after the first run of the year", async () => {
    const { store, users } = makeStore({ u1: { status: "active", grade: null } });
    const first = await runGradePromotion({ now: SEP_1_2027, store });
    expect(first.ran).toBe(true);
    if (!first.ran) return;
    expect(first.promoted).toBe(0);
    users.get("u1")!.grade = 1; // 後來才填年級
    const second = await runGradePromotion({ now: SEP_1_2027, store });
    expect(second.ran).toBe(true);
    if (!second.ran) return;
    expect(second.promoted).toBe(1);
    expect(users.get("u1")?.grade).toBe(2);
  });

  it("reports migration-missing instead of crashing when the table is absent", async () => {
    const missingTableStore: GradePromotionStore = {
      async listCandidates() {
        const err = new Error('relation "grade_promotions" does not exist') as Error & { code?: string };
        err.code = "42P01";
        throw err;
      },
      async applyPromotion() {
        throw new Error("should not be called");
      },
      async markGraduated() {
        throw new Error("should not be called");
      },
    };
    const result = await runGradePromotion({ now: SEP_1_2027, store: missingTableStore });
    expect(result.ran).toBe(false);
    if (result.ran) return;
    expect(result.reason).toBe("migration-missing");
    expect(result.detail).toContain("0187");
  });
});

describe("cron registration", () => {
  it("grade_promotion is a registered cron task for September 1", () => {
    const task = CRON_TASKS.find((t) => t.task === "grade_promotion");
    expect(task).toBeDefined();
    expect(task?.schedule).toContain("9 月 1 日");
  });
});
