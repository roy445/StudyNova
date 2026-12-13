"use client";

import type { ReactNode } from "react";
import { frameRankBadge, getAvatarFrame } from "@/lib/avatar-frames";

type AvatarFrameProps = {
  /** 裝備中的頭像框代碼（null = 不裝框）。 */
  frameCode?: string | null;
  /** 頭像直徑（px），用來算框的粗細與徽章大小。 */
  size?: number;
  children: ReactNode;
  className?: string;
};

/**
 * 頭像框外框：把框的 CSS class（.avatar-frame-<code>，見 globals.css）
 * 套在頭像外面。沒有框時直接回傳 children，不多包一層。
 * 專屬框（冠軍／亞軍／季軍）右下角會多一個名次徽章（1／2／3）。
 */
export function AvatarFrame({ frameCode, size = 40, children, className = "" }: AvatarFrameProps) {
  const frame = getAvatarFrame(frameCode);
  if (!frame) return <>{children}</>;
  const badge = frameRankBadge(frame.code);
  const badgeSize = Math.max(16, Math.round(size * 0.42));
  return (
    <span
      className={`avatar-frame avatar-frame-${frame.code} relative inline-grid shrink-0 place-items-center rounded-full ${className}`}
      style={{ padding: Math.max(2, Math.round(size * 0.075)) }}
      title={frame.name}
      aria-label={`頭像框：${frame.name}`}
    >
      {children}
      {badge && (
        <span
          aria-hidden="true"
          className="avatar-frame-badge absolute -bottom-0.5 -right-0.5 grid place-items-center rounded-full font-bold text-white shadow"
          style={{
            width: badgeSize,
            height: badgeSize,
            fontSize: Math.round(badgeSize * 0.62),
            background:
              frame.code === "champion-gold"
                ? "#d97706"
                : frame.code === "champion-silver"
                  ? "#6b7280"
                  : "#b45309",
          }}
        >
          {badge}
        </span>
      )}
    </span>
  );
}
