import { redirect } from "next/navigation";
import { getSession } from "@/server/auth";
import { MaintenanceScreen } from "@/components/MaintenanceScreen";
import { canAccessDuringMaintenance, getMaintenanceState } from "@/server/maintenance";

export const dynamic = "force-dynamic";

/**
 * Immersive zone shell (IELTS / TOEIC).
 *
 * This layout intentionally does NOT render AppShell: no top nav, no
 * bottom nav, no GiftRain, no GiftEventPopup, no notification bell, no
 * share banner, no FestivalBanner, no announcements. The root layout
 * (src/app/layout.tsx) does not apply AppShell — only
 * src/app/(app)/layout.tsx does — so a separate route group is enough
 * to exclude it; nothing in this tree imports AppShell.
 *
 * Auth + maintenance behave exactly like the (app) layout: logged-out
 * users are sent to /login, and a maintenance window shows the same
 * MaintenanceScreen to non-admins (admins pass through during maintenance,
 * Wei 2026-12-10). The only way out of a zone is its own
 * "← 返回" button (to /dashboard).
 */
export default async function ZonesLayout({ children }: { children: React.ReactNode }) {
  const session = await getSession();
  if (!session) redirect("/login");
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(session.user.role)) return <MaintenanceScreen state={maintenance} />;
  return <main className="zone-shell min-h-dvh bg-white">{children}</main>;
}
