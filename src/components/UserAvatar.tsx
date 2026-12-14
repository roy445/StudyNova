"use client";

import Image from "next/image";
import { useState } from "react";
import { AvatarFrame } from "./AvatarFrame";
import { DefaultRobotAvatar } from "./DefaultRobotAvatar";

type UserAvatarProps = {
  userId?: string | null;
  avatarSeed?: string | null;
  displayName?: string | null;
  /** 舊 API 相容欄位；Wei 2026-12-14 起不再提供可選內建頭像，顯示時忽略。 */
  avatarChoice?: string | null;
  frameCode?: string | null;
  size?: number;
  className?: string;
};

/**
 * 使用者頭像：自己上傳的圖片優先；沒有上傳時顯示依使用者固定分配的
 * 簡單機器人（3 種，不可選）。舊的內建 emoji／名字首字選擇不再顯示。
 */
export function UserAvatar({ userId, avatarSeed, displayName, frameCode, size = 40, className = "" }: UserAvatarProps) {
  const objectId = /^upload:([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(avatarSeed ?? "")?.[1];
  const imageUrl = userId && objectId ? `/api/v1/account/avatar/${encodeURIComponent(userId)}?v=${objectId}` : null;
  const [failedImageUrl, setFailedImageUrl] = useState<string | null>(null);
  const showImage = Boolean(imageUrl && failedImageUrl !== imageUrl);
  const robotSeed = userId || avatarSeed || displayName || "studynova";

  const inner = (
    <span
      role="img"
      aria-label={`${displayName?.trim() || "使用者"}的個人頭像`}
      className={`relative inline-grid shrink-0 place-items-center overflow-hidden rounded-full bg-[#d9f2ee] shadow-sm ${className}`}
      style={{ width: size, height: size, position: "relative", display: "inline-grid", placeItems: "center", flexShrink: 0, overflow: "hidden", borderRadius: 9999, background: "#d9f2ee" }}
    >
      {showImage && imageUrl ? (
        <Image
          src={imageUrl}
          alt=""
          aria-hidden="true"
          width={size}
          height={size}
          sizes={`${size}px`}
          unoptimized
          className="h-full w-full rounded-full object-cover"
          onError={() => setFailedImageUrl(imageUrl)}
        />
      ) : (
        <DefaultRobotAvatar seed={robotSeed} size={size} />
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
