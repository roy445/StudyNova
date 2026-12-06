import { MaintenanceScreen } from "@/components/MaintenanceScreen";
import { getMaintenanceState } from "@/server/maintenance";

export const dynamic = "force-dynamic";

/**
 * 維護畫面預覽（管理員專用）：MaintenanceScreen 平常只有在維護模式開啟時
 * 才會出現，無法直接用 iframe 看 live 頁面。這裡直接用目前存好的維護設定
 *（沒有設定就用元件預設值）把它畫出來。路由在 /admin 底下，後台 layout
 * 已經擋掉非管理員，所以訪客打不開。
 */
export default async function AdminMaintenancePreviewPage() {
  const state = await getMaintenanceState();
  return (
    <div className="relative">
      <MaintenanceScreen state={state} />
      <p className="fixed bottom-4 right-4 z-[100] rounded-full border border-amber-300/40 bg-black/75 px-3 py-1.5 text-xs font-bold text-amber-100 shadow-lg backdrop-blur">
        預覽：維護畫面（僅管理員可見）
      </p>
    </div>
  );
}
