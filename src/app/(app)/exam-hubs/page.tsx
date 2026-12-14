import { redirect } from "next/navigation";

// 段考專區列表頁已移除（Wei 2026-12-14）：試卷都在題庫大雜燴裡，
// 舊連結（書籤、舊通知）直接導向題庫大雜燴。單份試卷頁
// /exam-hubs/:id 與學習報表不動，題庫大雜燴的試卷卡連到那裡。
export default function ExamHubsRemovedPage() {
  redirect("/question-bank");
}
