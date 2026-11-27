import { count, desc, eq, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { platformSettings, studyMaterials, studyPlans, users } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { getNovaPlanLimits, getNovaPlanUsage, NOVA_PLAN_DEFAULTS, NOVA_PLAN_SETTINGS_KEY } from "../study-plan-limits";
import { isProUser } from "../economy";

const KEY = NOVA_PLAN_SETTINGS_KEY;
const DEFAULTS = NOVA_PLAN_DEFAULTS;
const schema = z.object({ freeActivePlans: z.number().int().min(0).max(100), proActivePlans: z.number().int().min(0).max(100), freeFilesPerPlan: z.number().int().min(0).max(500), proFilesPerPlan: z.number().int().min(0).max(1000), freeStorageMb: z.number().int().min(1).max(102400), proStorageMb: z.number().int().min(1).max(1024000), freeMonthlyAnalysis: z.number().int().min(0).max(10000), proMonthlyAnalysis: z.number().int().min(0).max(10000), maxFileMb: z.number().int().min(1).max(1024), enabled: z.boolean() });

async function getSettings() {
  return getNovaPlanLimits();
}

export const routes: RouteDef[] = [
  route({ method: "GET", path: "/study-plan/usage", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const [settings, usage] = await Promise.all([getSettings(), getNovaPlanUsage(user.userId)]);
    const isPro = user.isPro;
    return { settings, usage, limits: { activePlans: isPro ? settings.proActivePlans : settings.freeActivePlans, files: isPro ? settings.proFilesPerPlan : settings.freeFilesPerPlan, storageBytes: (isPro ? settings.proStorageMb : settings.freeStorageMb) * 1024 * 1024, monthlyAnalyses: isPro ? settings.proMonthlyAnalysis : settings.freeMonthlyAnalysis }, isPro };
  } }),
  route({ method: "GET", path: "/admin/study-plans/overview", auth: "admin", handler: async () => {
    const [plans, users, materials, ready, failed, minutes] = await Promise.all([
      db.select({ value: count() }).from(studyPlans),
      db.select({ value: sql<number>`count(distinct ${studyPlans.userId})::int` }).from(studyPlans),
      db.select({ value: count() }).from(studyMaterials),
      db.select({ value: count() }).from(studyMaterials).where(eq(studyMaterials.status, "ready")),
      db.select({ value: count() }).from(studyMaterials).where(eq(studyMaterials.status, "failed")),
      db.select({ value: sql<number>`coalesce(avg(${studyPlans.totalMinutes}), 0)::int` }).from(studyPlans),
    ]);
    return { metrics: { plans: Number(plans[0]?.value ?? 0), users: Number(users[0]?.value ?? 0), materials: Number(materials[0]?.value ?? 0), readyMaterials: Number(ready[0]?.value ?? 0), failedMaterials: Number(failed[0]?.value ?? 0), averageMinutes: Number(minutes[0]?.value ?? 0) }, settings: await getSettings() };
  } }),
  route({ method: "GET", path: "/admin/study-plans/users", auth: "admin", handler: async () => {
    const rows = await db.select({ userId: users.userId, displayName: users.displayName, email: users.email, status: users.status, createdAt: users.createdAt }).from(users).orderBy(desc(users.createdAt)).limit(200);
    const settings = await getSettings();
    const result = await Promise.all(rows.map(async (row) => {
      const isPro = await isProUser(row.userId);
      const usage = await getNovaPlanUsage(row.userId);
      return { ...row, isPro, usage, limits: { activePlans: isPro ? settings.proActivePlans : settings.freeActivePlans, files: isPro ? settings.proFilesPerPlan : settings.freeFilesPerPlan, storageBytes: (isPro ? settings.proStorageMb : settings.freeStorageMb) * 1024 * 1024, monthlyAnalyses: isPro ? settings.proMonthlyAnalysis : settings.freeMonthlyAnalysis } };
    }));
    return { users: result };
  } }),
  route({ method: "GET", path: "/admin/study-plans/settings", auth: "admin", handler: async () => ({ settings: await getSettings() }) }),
  route({ method: "PATCH", path: "/admin/study-plans/settings", auth: "admin", handler: async (ctx) => {
    const settings = await ctx.json(schema);
    await db.insert(platformSettings).values({ key: KEY, value: settings, updatedAt: new Date() }).onConflictDoUpdate({ target: platformSettings.key, set: { value: settings, updatedAt: new Date() } });
    return { settings };
  } }),
];
