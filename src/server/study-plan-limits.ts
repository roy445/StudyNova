import { and, count, eq, gte, sql } from "drizzle-orm";
import { db } from "@/db";
import { platformSettings, storageObjects, studyMaterialPages, studyMaterials, studyPlans, studyRecords } from "@/db/schema";
import { badRequest, fail } from "./core";

export const NOVA_PLAN_SETTINGS_KEY = "study_plan_limits";

export const NOVA_PLAN_DEFAULTS = {
  freeActivePlans: 1,
  proActivePlans: 5,
  freeFilesPerPlan: 5,
  proFilesPerPlan: 50,
  freeStorageMb: 50,
  proStorageMb: 1024,
  freeMonthlyAnalysis: 3,
  proMonthlyAnalysis: 50,
  maxFileMb: 50,
  enabled: true,
};

export type NovaPlanLimits = {
  freeActivePlans: number;
  proActivePlans: number;
  freeFilesPerPlan: number;
  proFilesPerPlan: number;
  freeStorageMb: number;
  proStorageMb: number;
  freeMonthlyAnalysis: number;
  proMonthlyAnalysis: number;
  maxFileMb: number;
  enabled: boolean;
};

export async function getNovaPlanLimits(): Promise<NovaPlanLimits> {
  const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, NOVA_PLAN_SETTINGS_KEY)).limit(1))[0];
  const value = (row?.value ?? {}) as Partial<NovaPlanLimits>;
  return {
    freeActivePlans: Number.isInteger(value.freeActivePlans) ? Number(value.freeActivePlans) : NOVA_PLAN_DEFAULTS.freeActivePlans,
    proActivePlans: Number.isInteger(value.proActivePlans) ? Number(value.proActivePlans) : NOVA_PLAN_DEFAULTS.proActivePlans,
    freeFilesPerPlan: Number.isInteger(value.freeFilesPerPlan) ? Number(value.freeFilesPerPlan) : NOVA_PLAN_DEFAULTS.freeFilesPerPlan,
    proFilesPerPlan: Number.isInteger(value.proFilesPerPlan) ? Number(value.proFilesPerPlan) : NOVA_PLAN_DEFAULTS.proFilesPerPlan,
    freeStorageMb: Number.isInteger(value.freeStorageMb) ? Number(value.freeStorageMb) : NOVA_PLAN_DEFAULTS.freeStorageMb,
    proStorageMb: Number.isInteger(value.proStorageMb) ? Number(value.proStorageMb) : NOVA_PLAN_DEFAULTS.proStorageMb,
    freeMonthlyAnalysis: Number.isInteger(value.freeMonthlyAnalysis) ? Number(value.freeMonthlyAnalysis) : NOVA_PLAN_DEFAULTS.freeMonthlyAnalysis,
    proMonthlyAnalysis: Number.isInteger(value.proMonthlyAnalysis) ? Number(value.proMonthlyAnalysis) : NOVA_PLAN_DEFAULTS.proMonthlyAnalysis,
    maxFileMb: Number.isInteger(value.maxFileMb) ? Number(value.maxFileMb) : NOVA_PLAN_DEFAULTS.maxFileMb,
    enabled: value.enabled !== false,
  };
}

export async function getNovaPlanUsage(userId: string, now = new Date()) {
  const monthStart = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1));
  const [plans, materials, storage, analyses] = await Promise.all([
    db.select({ value: count() }).from(studyPlans).where(and(eq(studyPlans.userId, userId), sql`${studyPlans.planDate} >= to_char(current_date, 'YYYY-MM-DD')`)),
    db.select({ value: count() }).from(studyMaterials).where(eq(studyMaterials.userId, userId)),
    db.select({ bytes: sql<number>`coalesce(sum(${storageObjects.sizeBytes}), 0)::bigint` }).from(studyMaterialPages).innerJoin(studyMaterials, eq(studyMaterialPages.materialId, studyMaterials.id)).innerJoin(storageObjects, eq(studyMaterialPages.objectId, storageObjects.id)).where(eq(studyMaterials.userId, userId)),
    db.select({ value: count() }).from(studyRecords).where(and(eq(studyRecords.userId, userId), eq(studyRecords.kind, "material_analysis"), gte(studyRecords.createdAt, monthStart))),
  ]);
  return {
    activePlans: Number(plans[0]?.value ?? 0),
    files: Number(materials[0]?.value ?? 0),
    storageBytes: Number(storage[0]?.bytes ?? 0),
    monthlyAnalyses: Number(analyses[0]?.value ?? 0),
  };
}

export async function assertNovaPlanEnabled() {
  const limits = await getNovaPlanLimits();
  if (!limits.enabled) throw fail("SYS_CONFLICT", { message: "Nova Plan 目前暫停使用，請稍後再試。", details: { feature: "study_plan" } });
  return limits;
}

export async function assertCanCreateNovaPlan(userId: string, isPro: boolean) {
  const limits = await assertNovaPlanEnabled();
  const usage = await getNovaPlanUsage(userId);
  const allowed = isPro ? limits.proActivePlans : limits.freeActivePlans;
  if (usage.activePlans >= allowed) {
    throw badRequest(`目前已達${isPro ? "Pro" : "免費會員"}啟用中計畫上限（${allowed} 個）。`, { code: "NOVA_PLAN_LIMIT", limitType: "active_plans", allowed, used: usage.activePlans });
  }
  return { limits, usage };
}

export async function assertCanUploadNovaMaterial(userId: string, isPro: boolean, fileSizeBytes: number) {
  const limits = await assertNovaPlanEnabled();
  const usage = await getNovaPlanUsage(userId);
  const fileLimit = (isPro ? limits.proFilesPerPlan : limits.freeFilesPerPlan);
  const storageLimit = (isPro ? limits.proStorageMb : limits.freeStorageMb) * 1024 * 1024;
  const maxFileBytes = limits.maxFileMb * 1024 * 1024;
  if (fileSizeBytes > maxFileBytes) throw badRequest(`單一檔案不可超過 ${limits.maxFileMb} MB。`, { code: "NOVA_PLAN_FILE_TOO_LARGE", maxFileBytes, actualBytes: fileSizeBytes });
  if (usage.files >= fileLimit) throw badRequest(`目前已達${isPro ? "Pro" : "免費會員"}教材數量上限（${fileLimit} 個）。`, { code: "NOVA_PLAN_FILE_LIMIT", limitType: "files", allowed: fileLimit, used: usage.files });
  if (usage.storageBytes + fileSizeBytes > storageLimit) throw badRequest(`目前已達${isPro ? "Pro" : "免費會員"}教材容量上限（${isPro ? limits.proStorageMb : limits.freeStorageMb} MB）。`, { code: "NOVA_PLAN_STORAGE_LIMIT", limitBytes: storageLimit, usedBytes: usage.storageBytes, incomingBytes: fileSizeBytes });
  return { limits, usage };
}

export async function assertCanAnalyzeNovaMaterial(userId: string, isPro: boolean) {
  const limits = await assertNovaPlanEnabled();
  const usage = await getNovaPlanUsage(userId);
  const allowed = isPro ? limits.proMonthlyAnalysis : limits.freeMonthlyAnalysis;
  if (usage.monthlyAnalyses >= allowed) throw badRequest(`本月已達${isPro ? "Pro" : "免費會員"} AI 分析額度（${allowed} 次）。`, { code: "NOVA_PLAN_ANALYSIS_LIMIT", limitType: "monthly_analysis", allowed, used: usage.monthlyAnalyses });
  return { limits, usage };
}
