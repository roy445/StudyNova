"use client";

import Image from "next/image";
import { useState } from "react";
import { getBuiltinAvatar } from "@/lib/avatar-frames";
import { AvatarFrame } from "./AvatarFrame";

type UserAvatarProps = {
  userId?: string | null;
  avatarSeed?: string | null;
  displayName?: string | null;
  /** 內建頭像選擇（"initial" = 名字首字；fox、panda… = 內建 emoji 頭像）。 */
  avatarChoice?: string | null;
  /** 裝備中的頭像框代碼（null = 不裝框）。 */
  frameCode?: string | null;
  size?: number;
  className?: string;
};

/**
 * 使用者頭像。顯示優先順序：
 * 1. 上傳的自訂頭像（avatarSeed = upload:<uuid>，走 /api/v1/account/avatar）
 * 2. 內建頭像（avatarChoice = fox、panda…，emoji + 底色）
 * 3. 預設：名字首字（avatarChoice = "initial" 或未設定）
 * 有裝備頭像框時，框會包在頭像外面（AvatarFrame）。
 */
export function UserAvatar({ userId, avatarSeed, displayName, avatarChoice, frameCode, size = 40, className = "" }: UserAvatarProps) {
  const objectId = /^upload:([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(avatarSeed ?? "")?.[1];
  const imageUrl = userId && objectId ? `/api/v1/account/avatar/${encodeURIComponent(userId)}?v=${objectId}` : null;
  const [failedImageUrl, setFailedImageUrl] = useState<string | null>(null);
  const showImage = Boolean(imageUrl && failedImageUrl !== imageUrl);
  const builtin = !showImage ? getBuiltinAvatar(avatarChoice) : null;
  const initial = displayName?.trim().slice(0, 1).toLocaleUpperCase() || "N";

  const inner = (
    <span
      role="img"
      aria-label={`${displayName?.trim() || "使用者"}的個人頭像`}
      className={`relative inline-grid shrink-0 place-items-center overflow-hidden rounded-full font-bold text-white shadow-sm ${className}`}
      style={{
        width: size,
        height: size,
        background: builtin ? builtin.bg : "var(--mint-teal)",
      }}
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
      ) : builtin ? (
        <span aria-hidden="true" className="select-none leading-none" style={{ fontSize: Math.round(size * 0.55) }}>
          {builtin.emoji}
        </span>
      ) : (
        <span aria-hidden="true" className="select-none leading-none">{initial}</span>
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
