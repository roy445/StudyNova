"use client";

import Image from "next/image";
import { useState } from "react";
import { AvatarFrame } from "./AvatarFrame";
import { DefaultRobotAvatar } from "./DefaultRobotAvatar";
import { uploadedAvatarUrl } from "@/lib/avatar-upload";

type UserAvatarProps = {
  userId?: string | null;
  avatarSeed?: string | null;
  displayName?: string | null;
  /** 舊 API 相容欄位；Wei 2026-12-14 起不再提供可選內建頭像，顯示時忽略。 */
  avatarChoice?: string | null;
  frameCode?: string | null;
  /** 伺服器直接給的上傳頭像 URL（排行榜用，不暴露 userId）。 */
  avatarUrl?: string | null;
  /** 寶箱專屬 Novi 頭像（已擁有才可裝備；裝備時優先於上傳頭像顯示）。 */
  chestAvatarCode?: string | null;
  /** 上傳頭像載入失敗（重試後仍失敗）時通知父層顯示錯誤，不再默默變機器人。 */
  onImageError?: () => void;
  size?: number;
  className?: string;
};

const CHEST_AVATAR_STYLE: Record<string, { bg: string; badge: string; label: string }> = {
  "chest-silver-novi": { bg: "linear-gradient(135deg,#e2e8f0,#94a3b8)", badge: "🌙", label: "銀月 Novi" },
  "chest-aurora-novi": { bg: "linear-gradient(135deg,#6ee7b7,#a78bfa)", badge: "🌌", label: "極光 Novi" },
  "chest-legend-novi": { bg: "linear-gradient(135deg,#fde68a,#f59e0b)", badge: "👑", label: "傳說 Novi" },
};

/**
 * 使用者頭像：自己上傳的圖片優先；沒有上傳時顯示依使用者固定分配的
 * 簡單機器人（3 種，不可選）。舊的內建 emoji／名字首字選擇不再顯示。
 */
export function UserAvatar({ userId, avatarSeed, displayName, frameCode, avatarUrl, chestAvatarCode, onImageError, size = 40, className = "" }: UserAvatarProps) {
  const baseImageUrl = avatarUrl ?? uploadedAvatarUrl(userId, avatarSeed);
  const [retryCount, setRetryCount] = useState(0);
  const [failedBaseUrl, setFailedBaseUrl] = useState<string | null>(null);
  const imageUrl = baseImageUrl ? (retryCount > 0 ? `${baseImageUrl}${baseImageUrl.includes("?") ? "&" : "?"}retry=${retryCount}` : baseImageUrl) : null;
  const imageFailed = Boolean(baseImageUrl && failedBaseUrl === baseImageUrl);
  const showImage = Boolean(imageUrl && !imageFailed);
  const robotSeed = userId || avatarSeed || displayName || "studynova";

  const inner = (
    <span
      role="img"
      aria-label={`${displayName?.trim() || "使用者"}的個人頭像`}
      className={`relative inline-grid shrink-0 place-items-center overflow-hidden rounded-full bg-[#d9f2ee] shadow-sm ${className}`}
      style={{ width: size, height: size, position: "relative", display: "inline-grid", placeItems: "center", flexShrink: 0, overflow: "hidden", borderRadius: 9999, background: "#d9f2ee" }}
    >
      {chestAvatarCode && CHEST_AVATAR_STYLE[chestAvatarCode] ? (
        <span className="relative grid h-full w-full place-items-center" style={{ background: CHEST_AVATAR_STYLE[chestAvatarCode].bg }} title={CHEST_AVATAR_STYLE[chestAvatarCode].label}>
          <DefaultRobotAvatar seed={robotSeed} size={size} />
          <span aria-hidden="true" className="absolute bottom-0 right-0 text-[0.85em] leading-none" style={{ fontSize: Math.max(10, size * 0.34) }}>{CHEST_AVATAR_STYLE[chestAvatarCode].badge}</span>
        </span>
      ) : showImage && imageUrl ? (
        <Image
          src={imageUrl}
          alt=""
          aria-hidden="true"
          width={size}
          height={size}
          sizes={`${size}px`}
          unoptimized
          className="h-full w-full rounded-full object-cover"
          onError={() => {
            if (retryCount < 1) {
              setRetryCount(1);
            } else if (baseImageUrl) {
              setFailedBaseUrl(baseImageUrl);
              onImageError?.();
            }
          }}
        />
      ) : (
        <DefaultRobotAvatar seed={robotSeed} size={size} />
      )}
      {imageFailed && (
        <span aria-label="上傳頭像載入失敗" title="上傳頭像載入失敗，請重新整理或重新上傳" className="absolute bottom-0 right-0 grid h-4 w-4 place-items-center rounded-full bg-[#e5484d] text-[10px] font-black text-white">!</span>
      )}
    </span>
  );

  if (!frameCode) return inner;
  return (
    <AvatarFrame frameCode={frameCode} size={size}>
      {inner}
    </AvatarFrame>
  );
}
