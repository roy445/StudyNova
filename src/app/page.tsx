import { redirect } from "next/navigation";
import { getSession } from "@/server/auth";
import { getMaintenanceState } from "@/server/maintenance";
import LandingPageClient from "./LandingPageClient";

export const dynamic = "force-dynamic";

export default async function HomePage() {
  const session = await getSession();
  if (session) {
    redirect(session.user.onboarded ? "/dashboard" : "/onboarding");
  }
  // 訪客頁也要知道維護狀態：維護期間訪客看到的是大大的維護公告，
  // 而不是看起來正常的登入／註冊入口。
  const maintenance = await getMaintenanceState();
  return <LandingPageClient maintenance={maintenance} />;
}
