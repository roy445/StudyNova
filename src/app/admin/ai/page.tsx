import { AdminOpsPage } from "@/app/admin/ops/page";

// AI 服務：從側邊欄「常用」直接進來，只顯示 AI 服務，不顯示上面三組分類卡片。
export default function AdminAiConsolePage() {
  return <AdminOpsPage initialTab="ai" standalone />;
}
