"use client";

import Link from "next/link";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import { ZONE_CATEGORIES, type ZoneNavCategory } from "@/lib/zone-categories";

export type { ZoneNavCategory } from "@/lib/zone-categories";

/**
 * 專區手機底下導覽列（只在手機顯示，桌機維持原版面）。
 * 用途是在各個「選擇畫面」之間移動：點一下就回到選擇畫面並切換類別；
 * 正式測驗區裡不顯示這列導覽（測驗時不被打擾）。
 * 9 個項目：聽力／單字／閱讀／VOA／口說／PK／分享／助手／返回儀表板。
 * 和桌機分類切換列共用同一份分類定義（src/lib/zone-categories.ts），
 * 所以兩邊的 active 分類永遠一致。
 */

type ZoneBottomNavProps = {
  zone: "ielts" | "toeic";
  /** 目前選擇畫面的類別（正式測驗區不顯示此列，所以不需要測驗狀態）。 */
  active: ZoneNavCategory;
  onSelect: (category: ZoneNavCategory) => void;
  onOpenAssistant: () => void;
};

const ITEMS: Array<{ key: ZoneNavCategory; label: string; icon: SymbolName }> = ZONE_CATEGORIES.map(
  (category) => ({ key: category.key, label: category.shortLabel, icon: category.icon }),
);

export default function ZoneBottomNav({ zone, active, onSelect, onOpenAssistant }: ZoneBottomNavProps) {
  const accent = zone === "ielts" ? "cyan" : "violet";
  const activeClass =
    accent === "cyan"
      ? "rounded-full bg-[var(--mint-sky-soft)] text-[#0b6fa4]"
      : "rounded-full bg-[#ede9fe] text-[#6d28d9]";
  const coachIcon: SymbolName = zone === "ielts" ? "ielts-coach" : "toeic-coach";
  const assistantName = zone === "ielts" ? "Ivy" : "Victor";

  return (
    <nav aria-label="專區導覽" className="zone-bottom-nav">
      {ITEMS.map((item) => {
        const selected = active === item.key;
        return (
          <button
            key={item.key}
            type="button"
            aria-current={selected ? "page" : undefined}
            onClick={() => onSelect(item.key)}
            className={`zone-bottom-nav-item ${selected ? activeClass : "text-[var(--mint-muted)]"}`}
          >
            <SymbolIcon name={item.icon} size={22} active={selected} />
            <span>{item.label}</span>
          </button>
        );
      })}
      <button
        type="button"
        onClick={onOpenAssistant}
        aria-label={`開啟${assistantName}助理`}
        className="zone-bottom-nav-item text-[var(--mint-muted)]"
      >
        <SymbolIcon name={coachIcon} size={22} />
        <span>助手</span>
      </button>
      <Link href="/dashboard" aria-label="返回儀表板" className="zone-bottom-nav-item text-[var(--mint-muted)]">
        <SymbolIcon name="home" size={22} />
        <span>返回</span>
      </Link>
    </nav>
  );
}
