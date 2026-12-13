import { and, desc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import { gradePromotions, users, userSettings } from "@/db/schema";
import { localNow } from "./core";

/* ------------------------------------------------- 年級升學（每年 9/1） */
/* 台灣學年度 9 月 1 日開始：每年 9/1 起，全體使用者升一級（1→2、2→3）。
   高三沒有「高四」：升學時年級不變，只在升學紀錄記一筆 graduated。
   冪等性靠 grade_promotions 表：(school_year, user_id) 唯一，一個學年度
   每人最多升一次；重跑、晚跑都不會重複升學。升學只改 user_settings.grade，
   不動任何作答、成績、紀錄。
   外部排程（cron-job.org）需加一項：每年 9 月 1 日 03:00（台北時間），
   GET /system/cron?task=grade_promotion，帶 x-cron-secret 標頭。管理員也可
   在後台「系統 → Cron / Queue」按「立即執行」手動跑；手動跑一樣受學年
   度冪等保護。 */

export interface TaipeiParts {
  year: number;
  month: number; // 1-12
  day: number;
}

/** 台北時間的年月日（沿用 core.ts 的 +8 固定偏移，與 todayStr() 一致）。 */
export function taipeiParts(now = new Date()): TaipeiParts {
  const t = localNow(now);
  return { year: t.getUTCFullYear(), month: t.getUTCMonth() + 1, day: t.getUTCDate() };
}

/** 這個時間點所屬的學年度：9 月起是當年，1–8 月是前一年。 */
export function schoolYearFor(now = new Date()): number {
  const { year, month } = taipeiParts(now);
  return month >= 9 ? year : year - 1;
}

/** 是否已到升學日（台北時間 9 月 1 日之後；8/31 跑不會升學）。 */
export function isPromotionDay(now = new Date()): boolean {
  return taipeiParts(now).month >= 9;
}

/** 升學後的年級：1→2、2→3；高三回傳 null（畢業，年級不變）。 */
export function nextGrade(grade: number): number | null {
  if (grade === 1) return 2;
  if (grade === 2) return 3;
  return null;
}

export interface PromotionCandidate {
  userId: string;
  status: string;
  grade: number | null; // null = 沒有 user_settings 列（未設定年級）
  alreadyPromoted: boolean;
}

export type PromotionAction =
  | { kind: "promote"; userId: string; fromGrade: number; toGrade: number }
  | { kind: "graduated"; userId: string; fromGrade: number }
  | { kind: "skipped"; userId: string; reason: "no-grade" | "already-promoted" | "inactive" | "unknown-grade" };

export interface PromotionPlan {
  schoolYear: number;
  actions: PromotionAction[];
}

/** 純函數：依候選人名單決定每個人升學、畢業或略過。不碰資料庫。 */
export function planGradePromotion(candidates: PromotionCandidate[], schoolYear: number): PromotionPlan {
  const actions: PromotionAction[] = [];
  for (const c of candidates) {
    if (c.status !== "active") {
      actions.push({ kind: "skipped", userId: c.userId, reason: "inactive" });
      continue;
    }
    if (c.alreadyPromoted) {
      actions.push({ kind: "skipped", userId: c.userId, reason: "already-promoted" });
      continue;
    }
    if (c.grade === null || c.grade === undefined) {
      actions.push({ kind: "skipped", userId: c.userId, reason: "no-grade" });
      continue;
    }
    const to = nextGrade(c.grade);
    if (to !== null) {
      actions.push({ kind: "promote", userId: c.userId, fromGrade: c.grade, toGrade: to });
    } else if (c.grade === 3) {
      actions.push({ kind: "graduated", userId: c.userId, fromGrade: c.grade });
    } else {
      actions.push({ kind: "skipped", userId: c.userId, reason: "unknown-grade" });
    }
  }
  return { schoolYear, actions };
}

export interface GradePromotionStore {
  listCandidates(schoolYear: number): Promise<PromotionCandidate[]>;
  applyPromotion(input: { userId: string; fromGrade: number; toGrade: number; schoolYear: number }): Promise<boolean>;
  markGraduated(input: { userId: string; fromGrade: number; schoolYear: number }): Promise<boolean>;
}

export const dbGradePromotionStore: GradePromotionStore = {
  async listCandidates(schoolYear) {
    const rows = await db
      .select({ userId: users.userId, status: users.status, grade: userSettings.grade, logId: gradePromotions.id })
      .from(users)
      .leftJoin(userSettings, eq(userSettings.userId, users.userId))
      .leftJoin(gradePromotions, and(eq(gradePromotions.userId, users.userId), eq(gradePromotions.schoolYear, schoolYear)));
    return rows.map((r) => ({ userId: r.userId, status: r.status, grade: r.grade ?? null, alreadyPromoted: r.logId !== null }));
  },

  async applyPromotion({ userId, fromGrade, toGrade, schoolYear }) {
    // 先有條件更新（grade 必須還是 fromGrade，兩個同時跑也只會有一個成功），
    // 再寫升學紀錄；同一個 transaction，升學紀錄唯一鍵是第二道防線。
    return db.transaction(async (tx) => {
      const updated = await tx
        .update(userSettings)
        .set({ grade: toGrade, updatedAt: new Date() })
        .where(and(eq(userSettings.userId, userId), eq(userSettings.grade, fromGrade)))
        .returning({ userId: userSettings.userId });
      if (!updated[0]) return false;
      await tx.insert(gradePromotions).values({ schoolYear, userId, fromGrade, toGrade, status: "promoted" }).onConflictDoNothing();
      return true;
    });
  },

  async markGraduated({ userId, fromGrade, schoolYear }) {
    const rows = await db
      .insert(gradePromotions)
      .values({ schoolYear, userId, fromGrade, toGrade: null, status: "graduated" })
      .onConflictDoNothing()
      .returning({ id: gradePromotions.id });
    return rows.length > 0;
  },
};

function isMissingTableError(err: unknown): boolean {
  if (!err || typeof err !== "object") return false;
  if ((err as { code?: unknown }).code === "42P01") return true;
  const message = err instanceof Error ? err.message : String(err);
  return message.includes("grade_promotions") && message.includes("does not exist");
}

export type GradePromotionResult =
  | { ran: true; schoolYear: number; promoted: number; graduated: number; skipped: number; detail: string }
  | { ran: false; schoolYear: number; reason: "not-september" | "migration-missing"; detail: string };

export async function runGradePromotion(opts: { now?: Date; store?: GradePromotionStore } = {}): Promise<GradePromotionResult> {
  const now = opts.now ?? new Date();
  const schoolYear = schoolYearFor(now);
  if (!isPromotionDay(now)) {
    return { ran: false, schoolYear, reason: "not-september", detail: `尚未到 9 月 1 日（台北時間），${schoolYear} 學年度升學未執行` };
  }
  const store = opts.store ?? dbGradePromotionStore;
  let candidates: PromotionCandidate[];
  try {
    candidates = await store.listCandidates(schoolYear);
  } catch (err) {
    // 0187 遷移還沒跑：表不存在時不升學、不當機，只回報。
    if (isMissingTableError(err)) {
      return { ran: false, schoolYear, reason: "migration-missing", detail: "年級升學未執行：尚未執行 0187 遷移（grade_promotions 表不存在），請先在 Neon 執行 drizzle/0187_grade_promotions.sql" };
    }
    throw err;
  }
  const plan = planGradePromotion(candidates, schoolYear);
  let promoted = 0;
  let graduated = 0;
  let skipped = 0;
  for (const action of plan.actions) {
    if (action.kind === "promote") {
      if (await store.applyPromotion({ ...action, schoolYear })) promoted += 1;
      else skipped += 1;
    } else if (action.kind === "graduated") {
      if (await store.markGraduated({ ...action, schoolYear })) graduated += 1;
      else skipped += 1;
    } else {
      skipped += 1;
    }
  }
  return {
    ran: true,
    schoolYear,
    promoted,
    graduated,
    skipped,
    detail: `年級升學完成（${schoolYear} 學年度）：升級 ${promoted} 位、畢業 ${graduated} 位、略過 ${skipped} 位`,
  };
}

export interface GradeRolloverSummary {
  schoolYear: number;
  promoted: number;
  graduated: number;
  lastRunAt: string | null;
}

/** 最近一次升學的摘要（給 /admin/cron 看）；沒跑過或表不存在回傳 null。 */
export async function getGradeRolloverSummary(): Promise<GradeRolloverSummary | null> {
  try {
    const latest = await db.select({ schoolYear: gradePromotions.schoolYear }).from(gradePromotions).orderBy(desc(gradePromotions.schoolYear)).limit(1);
    const year = latest[0]?.schoolYear;
    if (year === undefined) return null;
    const counts = await db
      .select({ status: gradePromotions.status, c: sql<number>`count(*)::int` })
      .from(gradePromotions)
      .where(eq(gradePromotions.schoolYear, year))
      .groupBy(gradePromotions.status);
    const last = await db
      .select({ promotedAt: gradePromotions.promotedAt })
      .from(gradePromotions)
      .where(eq(gradePromotions.schoolYear, year))
      .orderBy(desc(gradePromotions.promotedAt))
      .limit(1);
    const byStatus = new Map(counts.map((r) => [r.status, r.c]));
    return {
      schoolYear: year,
      promoted: byStatus.get("promoted") ?? 0,
      graduated: byStatus.get("graduated") ?? 0,
      lastRunAt: last[0]?.promotedAt?.toISOString() ?? null,
    };
  } catch (err) {
    if (isMissingTableError(err)) return null;
    throw err;
  }
}
