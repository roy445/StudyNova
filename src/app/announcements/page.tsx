import type { Metadata } from "next";
import AnnouncementList from "@/components/AnnouncementList";
import { AppShell } from "@/components/AppShell";
import { MaintenanceScreen } from "@/components/MaintenanceScreen";
import PublicLayout from "@/app/(public)/layout";
import { getSession } from "@/server/auth";
import { fetchAvatarDisplay } from "@/server/avatar-display";
import { canAccessDuringMaintenance, getMaintenanceState } from "@/server/maintenance";
import { isTesterUser } from "@/server/tester";

export const dynamic = "force-dynamic";

export const metadata: Metadata = {
  title: "公告",
  description: "StudyNova 最新公告",
};

/**
 * 公告列表（/announcements）。與詳細頁一樣搬出 (app) 群組：
 * 登入者用 AppShell 看全部符合 audience 的公告；訪客用公開外殼，
 * API 只回 showHome=true 的公開公告。
 */
export default async function AnnouncementsPage() {
  const session = await getSession();
  if (!session) {
    return (
      <PublicLayout>
        <AnnouncementList guest />
      </PublicLayout>
    );
  }
  const { user } = session;
  const maintenance = await getMaintenanceState();
  if (maintenance.enabled && !canAccessDuringMaintenance(user.role)) {
    return <MaintenanceScreen state={maintenance} />;
  }
  const [isTester, avatar] = await Promise.all([isTesterUser(user.userId), fetchAvatarDisplay(user.userId)]);
  return (
    <AppShell
      maintenance={maintenance}
      user={{
        userId: user.userId,
        novaId: user.novaId,
        displayName: user.displayName,
        avatarSeed: user.avatarSeed,
        role: user.role,
        isPro: user.isPro,
        isTester,
        avatarChoice: avatar.avatarChoice,
        equippedFrameCode: avatar.equippedFrameCode,
        equippedTitleCode: avatar.equippedTitleCode,
        equippedNameStyleCode: avatar.equippedNameStyleCode,
      }}
    >
      <AnnouncementList />
    </AppShell>
  );
}
