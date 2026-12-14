import { redirect } from "next/navigation";
import { getSession } from "@/server/auth";
import { AppShell } from "@/components/AppShell";
import { MaintenanceScreen } from "@/components/MaintenanceScreen";
import { canAccessDuringMaintenance, getMaintenanceState } from "@/server/maintenance";
import { isTesterUser } from "@/server/tester";
import { fetchAvatarDisplay } from "@/server/avatar-display";

export const dynamic = "force-dynamic";

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const session = await getSession();
  if (!session) redirect("/login");
  const { user } = session;
  const isTester = await isTesterUser(user.userId);
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(user.role)) return <MaintenanceScreen state={maintenance} />;
  // 導覽列頭像顯示（上傳圖／預設機器人 + 裝備框／稱號／名稱樣式）。
  const avatar = await fetchAvatarDisplay(user.userId);
  return (
    <AppShell maintenance={maintenance} user={{ userId: user.userId, novaId: user.novaId, displayName: user.displayName, avatarSeed: user.avatarSeed, role: user.role, isPro: user.isPro, isTester, avatarChoice: avatar.avatarChoice, equippedFrameCode: avatar.equippedFrameCode, equippedTitleCode: avatar.equippedTitleCode, equippedNameStyleCode: avatar.equippedNameStyleCode }}>
      {children}
    </AppShell>
  );
}
