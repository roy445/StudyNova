import { redirect } from "next/navigation";

// 後台重做（Wei 2026-12-14）：此舊功能已移除，舊連結導向管理總覽。
// 底層資料表保留不刪，只是不再提供管理介面。
export default function RemovedAdminPage() {
  redirect("/admin");
}
