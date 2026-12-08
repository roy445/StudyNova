"use client";

import Link from "next/link";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";

/**
 * 專區手機底下導覽列（只在手機顯示，桌機維持原版面）。
 * 用途是在各個「選擇畫面」之間移動：點一下就回到選擇畫面並切換類別；
 * 正式測驗區裡不顯示這列導覽（測驗時不被打擾）。
 * 8 個項目：聽力／單字／閱讀／VOA／口說／PK／助手／返回儀表板。
 */

export type ZoneNavCategory = "listening" | "vocab" | "reading" | "voa" | "speaking" | "pk";

type ZoneBottomNavProps = {
  zone: "ielts" | "toeic";
  /** 目前選擇畫面的類別（正式測驗區不顯示此列，所以不需要測驗狀態）。 */
  active: ZoneNavCategory;
  onSelect: (category: ZoneNavCategory) => void;
  onOpenAssistant: () => void;
};

const ITEMS: Array<{ key: ZoneNavCategory; label: string; icon: SymbolName }> = [
  { key: "listening", label: "聽力", icon: "audio" },
  { key: "vocab", label: "單字", icon: "book" },
  { key: "reading", label: "閱讀", icon: "reader" },
  { key: "voa", label: "VOA", icon: "play" },
  { key: "speaking", label: "口說", icon: "speaking" },
  { key: "pk", label: "PK", icon: "duel" },
];

export default function ZoneBottomNav({ zone, active, onSelect, onOpenAssistant }: ZoneBottomNavProps) {
  const accent = zone === "ielts" ? "cyan" : "violet";
  const activeClass =
    accent === "cyan" ? "bg-cyan-300/15 text-cyan-100" : "bg-violet-300/15 text-violet-100";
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
            className={`zone-bottom-nav-item ${selected ? activeClass : "text-slate-300"}`}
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
        className="zone-bottom-nav-item text-slate-300"
      >
        <SymbolIcon name={coachIcon} size={22} />
        <span>助手</span>
      </button>
      <Link href="/dashboard" aria-label="返回儀表板" className="zone-bottom-nav-item text-slate-300">
        <SymbolIcon name="home" size={22} />
        <span>返回</span>
      </Link>
    </nav>
  );
}
