import { redirect } from "next/navigation";

// 舊題庫管理已刪除（Wei 2026-12-14），改用新的題庫分析。
export default function RemovedQuestionBanksPage() {
  redirect("/admin/question-bank-analytics");
}
