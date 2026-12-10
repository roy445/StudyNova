"use client";

import { useState, type ReactNode } from "react";

/**
 * 選擇畫面上的分組區塊：標題清楚分組，內容多時可以收起。
 * 預設展開；隊友與分享這類次要區塊可以預設收起。
 *
 * 注意：以前的六格總覽（ZoneOverview）已經由桌機分類切換列
 * （ZoneCategoryTabs）與手機底下導覽列（ZoneBottomNav）取代，
 * 分類定義見 src/lib/zone-categories.ts；這個檔案只剩 ZoneSection。
 */
export function ZoneSection({
  title,
  subtitle,
  defaultOpen = true,
  children,
}: {
  title: string;
  subtitle?: string;
  defaultOpen?: boolean;
  children: ReactNode;
}) {
  const [open, setOpen] = useState(defaultOpen);
  return (
    <section className="zone-section space-y-4" aria-label={title}>
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 className="text-lg font-black text-[#1e293b]">{title}</h2>
          {subtitle && <p className="mt-1 text-sm leading-6 text-muted">{subtitle}</p>}
        </div>
        <button
          type="button"
          aria-expanded={open}
          onClick={() => setOpen((value) => !value)}
          className="min-h-11 shrink-0 rounded-xl border border-[var(--mint-line)] bg-white px-3 text-sm font-bold text-[#334155]"
        >
          {open ? "收起 ▾" : "展開 ▸"}
        </button>
      </div>
      {open && <div className="space-y-5">{children}</div>}
    </section>
  );
}
