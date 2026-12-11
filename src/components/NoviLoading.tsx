"use client";

import { NoviAvatar } from "@/components/brand";

/**
 * The single branded loading moment for the homepage entry: the robot
 * Novi (style A) with a teal pulse, no grey skeleton-bar grids.
 * Shown once while the first data arrives; sections below it render as
 * their own data lands instead of stacking more skeleton waves.
 */
export function NoviLoading({ label = "正在準備今天的學習空間…", compact = false }: { label?: string; compact?: boolean }) {
  return (
    <div className={`flex flex-col items-center justify-center gap-4 ${compact ? "py-8" : "min-h-[50dvh] py-16"}`} role="status" aria-label={label}>
      <span className="relative grid place-items-center">
        <span className="absolute h-24 w-24 animate-ping rounded-full bg-[#0E9F8A]/20" aria-hidden="true" />
        <span className="novi-loading-ring absolute h-28 w-28 animate-pulse rounded-full bg-[#D9F2EE]" aria-hidden="true" />
        <span className="absolute -left-3 -top-2 text-lg text-[#FFC53D]" aria-hidden="true">★</span>
        <span className="absolute -right-4 top-6 text-sm text-[#FF7A6B]" aria-hidden="true">★</span>
        <span className="relative">
          <NoviAvatar size={84} state="thinking" />
        </span>
      </span>
      <p className="text-sm font-bold text-[#0B7A6B]">{label}</p>
      <p className="text-xs text-muted">Novi 正在幫你把今天的練習準備好</p>
    </div>
  );
}
