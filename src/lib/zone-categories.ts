/**
 * 專區分類（Category navigation）。
 *
 * 專區首頁一次只顯示一個分類，分類狀態由桌機分類切換列
 * （ZoneCategoryTabs）與手機底下導覽列（ZoneBottomNav）共用：
 * 兩邊都從這裡拿同一份定義，所以 active 分類永遠一致。
 *
 * 分類：聽力／單字／閱讀／VOA／口說／PK／隊友與分享。
 * 每個分類都有圖示（Symbol 圖示集，見 src/components/Symbol.tsx），
 * 桌機切換列與手機導覽列用同一個圖示。
 */

import type { SymbolName } from "@/components/Symbol";

export type ZoneNavCategory = "listening" | "vocab" | "reading" | "voa" | "speaking" | "pk" | "sharing";

export type ZoneOverviewCounts = {
  listening: number;
  vocab: number;
  reading: number;
  voa: number;
};

export type ZoneCategoryDef = {
  key: ZoneNavCategory;
  /** 桌機切換列上的完整名稱。 */
  label: string;
  /** 手機底下導覽列上的短名稱（390px 時每項約 43px 寬，要放得下）。 */
  shortLabel: string;
  icon: SymbolName;
  /** 切換列上顯示的真實數量（教材目錄數量）；沒有數字可顯示時回傳 null。 */
  meta: (counts: ZoneOverviewCounts) => string | null;
};

export const ZONE_CATEGORIES: ZoneCategoryDef[] = [
  { key: "listening", label: "聽力", shortLabel: "聽力", icon: "audio", meta: (counts) => `${counts.listening} 份練習` },
  { key: "vocab", label: "單字", shortLabel: "單字", icon: "book", meta: (counts) => `${counts.vocab.toLocaleString("en-US")} 字` },
  { key: "reading", label: "閱讀", shortLabel: "閱讀", icon: "reader", meta: (counts) => `${counts.reading} 篇文章` },
  { key: "voa", label: "VOA", shortLabel: "VOA", icon: "play", meta: (counts) => `${counts.voa} 篇故事` },
  { key: "speaking", label: "口說", shortLabel: "口說", icon: "speaking", meta: () => "AI 對話練習" },
  { key: "pk", label: "PK", shortLabel: "PK", icon: "duel", meta: () => "好友挑戰" },
  { key: "sharing", label: "隊友與分享", shortLabel: "分享", icon: "users", meta: () => null },
];

export const ZONE_CATEGORY_LABEL: Record<ZoneNavCategory, string> = Object.fromEntries(
  ZONE_CATEGORIES.map((category) => [category.key, category.label]),
) as Record<ZoneNavCategory, string>;
