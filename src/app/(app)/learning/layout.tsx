import { redirect } from "next/navigation";

/**
 * 線上學習專區已隱藏（Wei 2026-12-15：根本沒隱藏、點進去又跑到舊專區）。
 * 課程頁面與資料都保留不刪，只是學生進不去：/learning 與其下所有
 * 科目／章節／課次一律回首頁。要重新開放時拿掉這個 layout 即可。
 */
export default function HiddenLearningLayout() {
  redirect("/dashboard");
}
