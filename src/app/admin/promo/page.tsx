import { AdminOpsPage } from "@/app/admin/ops/page";

// 促銷總覽：從側邊欄「常用」直接進來，只顯示促銷總覽，不顯示上面三組分類卡片。
export default function AdminPromoPage() {
  return <AdminOpsPage initialTab="promo" standalone />;
}
