"use client";

import { SymbolIcon } from "@/components/Symbol";
import {
  ZONE_CATEGORIES,
  type ZoneNavCategory,
  type ZoneOverviewCounts,
} from "@/lib/zone-categories";

/**
 * 專區桌機分類切換列：只在 ≥768px 顯示（手機用底下導覽列切換同一份狀態）。
 *
 * sticky 貼頂（.zone-category-tabs 的 margin: 0 是為了避開 space-y-5 的
 * margin 陷阱，見 src/app/globals.css 的註解；首頁根元素不能有
 * overflow-hidden，否則 sticky 貼不住）。
 * 切換分類只顯示該分類的內容，不再是整頁長捲動。
 */

type ZoneCategoryTabsProps = {
  zone: "ielts" | "toeic";
  counts: ZoneOverviewCounts;
  active: ZoneNavCategory;
  onSelect: (category: ZoneNavCategory) => void;
};

export default function ZoneCategoryTabs({ zone, counts, active, onSelect }: ZoneCategoryTabsProps) {
  const accent = zone === "ielts" ? "cyan" : "violet";
  const activeClass =
    accent === "cyan"
      ? "border-cyan-300/70 bg-cyan-300/15 text-cyan-100"
      : "border-violet-300/70 bg-violet-300/15 text-violet-100";
  const barBg =
    accent === "cyan" ? "bg-[rgba(4,18,31,0.96)]" : "bg-[rgba(21,10,46,0.96)]";

  return (
    <nav aria-label="專區分類" className="zone-category-tabs sticky top-0 z-30 hidden pt-3 md:block">
      <div
        role="group"
        aria-label="選擇練習類別"
        className={`flex gap-1 overflow-x-auto rounded-2xl border border-white/10 p-1.5 backdrop-blur-md ${barBg}`}
      >
        {ZONE_CATEGORIES.map((category) => {
          const selected = active === category.key;
          const meta = category.meta(counts);
          return (
            <button
              key={category.key}
              type="button"
              aria-pressed={selected}
              onClick={() => onSelect(category.key)}
              className={`flex min-h-11 shrink-0 items-center gap-2 whitespace-nowrap rounded-xl border px-3 py-2 text-sm font-bold transition ${
                selected ? activeClass : "border-transparent text-slate-200 hover:border-white/15 hover:text-white"
              }`}
            >
              <SymbolIcon name={category.icon} size={18} active={selected} />
              <span>{category.label}</span>
              {meta && <span className="text-xs font-semibold text-muted">{meta}</span>}
            </button>
          );
        })}
      </div>
    </nav>
  );
}
