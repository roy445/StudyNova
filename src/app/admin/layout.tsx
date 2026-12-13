import { redirect } from "next/navigation";
import { getSession, isAdminRole } from "@/server/auth";
import AdminShell from "./admin-shell";
import { NAV_GROUPS, PINNED_NAV } from "./nav-sections";

export const dynamic = "force-dynamic";

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const session = await getSession();
  if (!session) redirect("/login");
  if (!isAdminRole(session.user.role)) redirect("/dashboard");
  return <AdminShell groups={NAV_GROUPS} pinned={PINNED_NAV} role={session.user.role}>{children}</AdminShell>;
}
