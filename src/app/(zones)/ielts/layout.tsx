import { getSession, isAdminRole } from "@/server/auth";
import ZoneNotReady from "@/components/ZoneNotReady";

export const dynamic = "force-dynamic";

/**
 * Temporary closure: the IELTS zone is admin-only.
 *
 * The parent (zones) layout already redirects logged-out visitors to
 * /login; this layout then lets admins through to the real zone and shows
 * every other logged-in user the honest "尚未完成" page instead. Because
 * the check runs here, in a server layout, no zone content — intro,
 * invite, listening sets, PK, assistant — ever renders for a non-admin,
 * whatever link they followed (dashboard, feature list, PK room, invite).
 */
export default async function IeltsZoneLayout({ children }: { children: React.ReactNode }) {
  const session = await getSession();
  if (session && isAdminRole(session.user.role)) return <>{children}</>;
  return <ZoneNotReady zone="ielts" />;
}
