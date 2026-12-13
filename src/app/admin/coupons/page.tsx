import { AdminOpsPage } from "@/app/admin/ops/page";

// 優惠碼：從側邊欄「常用」直接進來，只顯示優惠碼管理，不顯示上面三組分類卡片。
export default function AdminCouponsPage() {
  return <AdminOpsPage initialTab="coupon" standalone />;
}
