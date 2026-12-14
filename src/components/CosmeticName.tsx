"use client";

import { getNameStyleCosmetic, getTitleCosmetic } from "@/lib/cosmetics";

/** 購買的名稱流動樣式；沒有樣式時原樣顯示。樣式優先於 pro/tester 名稱色。 */
export function CosmeticName({ name, nameStyleCode, className = "" }: { name: string; nameStyleCode?: string | null; className?: string }) {
  const style = getNameStyleCosmetic(nameStyleCode);
  return <span className={`${style ? `cosmetic-name ${style.className}` : ""} ${className}`}>{name}</span>;
}

/** 購買的稱號徽章（排行榜／商店預覽／個人頁）。 */
export function TitleBadge({ titleCode, className = "" }: { titleCode?: string | null; className?: string }) {
  const title = getTitleCosmetic(titleCode);
  if (!title) return null;
  return (
    <span className={`title-badge ${title.badgeClass} ${className}`} title={title.description}>
      <span aria-hidden="true">{title.icon}</span>
      <span className="truncate">{title.name}</span>
    </span>
  );
}
