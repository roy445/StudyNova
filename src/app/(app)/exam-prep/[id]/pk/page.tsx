import { redirect } from "next/navigation";

// 段考衝刺已移除（Wei 2026-12-14）；舊連結直接導向題庫大雜燴。
export default function ExamPrepRemovedPage() {
  redirect("/question-bank");
}
