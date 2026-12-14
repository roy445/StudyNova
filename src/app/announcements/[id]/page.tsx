import type { Metadata } from "next";
import AnnouncementDetail from "@/components/AnnouncementDetail";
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
  description: "StudyNova 公告詳情",
};

/**
 * 公告詳細頁（/announcements/:id）。
 *
 * 以前在 (app) 群組裡，訪客點首頁公告會被 layout 直接踢去登入，
 * 即使那則公告是 showHome=true、本來就給訪客看的。現在搬到群組外：
 * 登入者照常用 AppShell（導覽列/Novi 不變），訪客用公開外殼，
 * 能不能看由 API 依 showHome/audience 把關。
 */
export default async function AnnouncementDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const session = await getSession();

  if (!session) {
    return (
      <PublicLayout>
        <AnnouncementDetail id={id} guest />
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
      <AnnouncementDetail id={id} />
    </AppShell>
  );
}
