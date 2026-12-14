import { eq } from "drizzle-orm";
import { db } from "@/db";
import { platformSettings } from "@/db/schema";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { normalizeMaintenanceCategory, type MaintenanceCategory } from "@/lib/maintenance";
import { isAdminRole } from "@/lib/is-admin";

export type MaintenanceState = {
  enabled: boolean;
  category: MaintenanceCategory;
  title: string;
  reason: string;
  description: string;
  badgeText: string;
  estimatedRecoveryAt: string | null;
  notice: string;
  startedAt: string | null;
  updatedByName: string | null;
  updatedAt: string | null;
};

const DEFAULT_STATE: MaintenanceState = {
  enabled: false,
  category: "maintenance",
  title: "系統施工中",
  reason: "",
  description: "StudyNova 目前正在進行系統維護與更新，暫時無法使用。",
  badgeText: "系統維護中，請稍候",
  estimatedRecoveryAt: null,
  notice: "請稍後再回來看看！",
  startedAt: null,
  updatedByName: null,
  updatedAt: null,
};

export function isStoredMaintenanceEnabled(value: Record<string, unknown>, hasRow: boolean): boolean {
  return hasRow && value.enabled === false;
}

/**
 * Maintenance ON (Wei 2026-12-10): admins pass through and use the site
 * normally; everyone else (logged-in non-admins and logged-out visitors)
 * is blocked. Single place for the decision so the page layouts, the RPC
 * gate and the file routes all agree.
 */
export function canAccessDuringMaintenance(role: string | null | undefined): boolean {
  return isAdminRole(role);
}

export function maintenanceErrorDetails(state: { estimatedRecoveryAt: string | null; message: string }) {
  return { code: "SERVICE_MAINTENANCE", message: state.message, estimatedRecoveryAt: state.estimatedRecoveryAt };
}

export function normalizeMaintenanceState(value: Record<string, unknown>, hasRow: boolean, updatedAt: string | null = null): MaintenanceState {
  return {
    ...DEFAULT_STATE,
    enabled: isStoredMaintenanceEnabled(value, hasRow),
    category: normalizeMaintenanceCategory(value.category),
    title: typeof value.title === "string" ? value.title : DEFAULT_STATE.title,
    reason: typeof value.reason === "string" ? value.reason : "",
    description: typeof value.description === "string" ? value.description : DEFAULT_STATE.description,
    badgeText: typeof value.badgeText === "string" ? value.badgeText : DEFAULT_STATE.badgeText,
    notice: typeof value.message === "string" ? value.message : typeof value.notice === "string" ? value.notice : DEFAULT_STATE.notice,
    estimatedRecoveryAt: typeof value.estimatedRecoveryAt === "string" ? value.estimatedRecoveryAt : null,
    startedAt: typeof value.startedAt === "string" ? value.startedAt : null,
    updatedByName: typeof value.updatedByName === "string" ? value.updatedByName : null,
    updatedAt: updatedAt ?? (typeof value.updatedAt === "string" ? value.updatedAt : null),
  };
}

// Every page layout reads this; cache per warm instance for 10s so a page
// view is not always a DB query. Toggling maintenance therefore takes up
// to 10s to appear on already-warm instances (same order as the router's
// service-control cache). Failures are not cached.
let maintenanceCache: { state: MaintenanceState; expiresAt: number } | null = null;

export async function getMaintenanceState(): Promise<MaintenanceState> {
  if (maintenanceCache && maintenanceCache.expiresAt > Date.now()) return maintenanceCache.state;
  try {
    const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, "service_control")).limit(1))[0];
    const value = (row?.value ?? {}) as Record<string, unknown>;
    const state = normalizeMaintenanceState(value, Boolean(row), row?.updatedAt?.toISOString?.() ?? null);
    maintenanceCache = { state, expiresAt: Date.now() + 10_000 };
    return state;
  } catch {
    // A settings read failure must not lock the entire site for every user.
    return DEFAULT_STATE;
  }
}

export function maintenanceDateLabel(value: string | null): string | null {
  if (!value) return null;
  return formatTaipeiDateTime(value);
}
