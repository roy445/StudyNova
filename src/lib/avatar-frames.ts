/**
 * 頭像框目錄（client-safe 純資料，前後端共用）。
 *
 * Wei 2026-12-14：頭像不提供可選內建圖案，使用者自己上傳；
 * 沒有上傳時由 DefaultRobotAvatar 依使用者固定分配簡單機器人。
 * 商店只賣可愛貼圖風頭像框；排行榜專屬框只由每週結算頒發。
 * 舊 shop code 全部保留，已購買的人不會失去框，只是換成貼圖設計。
 */

export type AvatarFrameKind = "animated";
export type AvatarFrameSource = "shop" | "weekly_top3";
/** 動畫強度：1 輕柔、2 閃閃、3 豪華。價格越高，強度越高。 */
export type AvatarAnimationTier = 1 | 2 | 3;

export type AvatarFrame = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  kind: AvatarFrameKind;
  animationTier: AvatarAnimationTier;
  animationLabel: string;
  motion: string;
  source: AvatarFrameSource;
  rank?: 1 | 2 | 3;
};

/** 商店貼圖框 14 個：全部會動，越貴動得越明顯。舊 code 全保留。 */
export const SHOP_FRAMES: AvatarFrame[] = [
  { code: "mint-ring", name: "薄荷葉貼圖框", description: "薄荷葉輕輕上下漂，附柔和閃光。", priceNova: 50, kind: "animated", animationTier: 1, animationLabel: "輕柔動態", motion: "gentle-float", source: "shop" },
  { code: "gold-ring", name: "星星閃閃框", description: "金色星星輪流眨眼閃爍。", priceNova: 100, kind: "animated", animationTier: 1, animationLabel: "輕柔動態", motion: "soft-twinkle", source: "shop" },
  { code: "sakura-ring", name: "櫻花貼圖框", description: "櫻花與花瓣慢慢飄落旋轉。", priceNova: 120, kind: "animated", animationTier: 1, animationLabel: "輕柔動態", motion: "petal-drift", source: "shop" },
  { code: "strawberry-sticker", name: "草莓貼圖框", description: "草莓一顆顆輕輕彈跳。", priceNova: 140, kind: "animated", animationTier: 1, animationLabel: "輕柔動態", motion: "berry-bounce", source: "shop" },
  { code: "ocean-ring", name: "海洋泡泡框", description: "泡泡往上漂，大小一起呼吸。", priceNova: 160, kind: "animated", animationTier: 2, animationLabel: "閃閃動態", motion: "bubble-rise", source: "shop" },
  { code: "violet-ring", name: "月亮雲朵框", description: "彎月搖晃，星星與雲朵閃爍漂移。", priceNova: 180, kind: "animated", animationTier: 2, animationLabel: "閃閃動態", motion: "moon-sway", source: "shop" },
  { code: "cat-ears-sticker", name: "貓耳肉球框", description: "貓耳抖動，肉球輪流拍拍。", priceNova: 200, kind: "animated", animationTier: 2, animationLabel: "閃閃動態", motion: "cat-wiggle", source: "shop" },
  { code: "bow-ribbon", name: "蝴蝶結緞帶框", description: "大蝴蝶結與緞帶左右搖擺。", priceNova: 220, kind: "animated", animationTier: 2, animationLabel: "閃閃動態", motion: "ribbon-sway", source: "shop" },
  { code: "shimmer", name: "彩虹雲朵框", description: "彩虹流光掃過，雲朵上下漂。", priceNova: 260, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "rainbow-shine", source: "shop" },
  { code: "lightning-sticker", name: "閃電學霸框", description: "閃電快速閃爍，火花四射。", priceNova: 300, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "lightning-flash", source: "shop" },
  { code: "glow-pulse", name: "雲朵漂漂框", description: "雲朵繞圈漂移，光暈一呼一吸。", priceNova: 340, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "cloud-orbit", source: "shop" },
  { code: "rainbow-flow", name: "糖果派對框", description: "糖果旋轉彈跳，派對閃光不停。", priceNova: 380, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "candy-party", source: "shop" },
  { code: "aurora-crown-sticker", name: "極光星冠框", description: "極光流動掃過圓環，星冠與寶石閃爍。", priceNova: 460, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "aurora-sweep", source: "shop" },
  { code: "galaxy-party-sticker", name: "銀河派對框", description: "星星與糖果繞著頭像公轉，最華麗的一款。", priceNova: 560, kind: "animated", animationTier: 3, animationLabel: "豪華動態", motion: "galaxy-orbit", source: "shop" },
];

/** 每週排行榜前 3 名專屬框：三款輪廓、主題、動作完全不同。 */
export const EXCLUSIVE_FRAMES: AvatarFrame[] = [
  { code: "champion-gold", name: "冠軍金冠框", description: "第 1 名專屬：金皇冠彈跳、月桂掃光、獎盃寶石閃爍。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "冠軍專屬動態", motion: "crown-bounce-shine", source: "weekly_top3", rank: 1 },
  { code: "champion-silver", name: "亞軍銀月框", description: "第 2 名專屬：雙彎月對望、星星繞圈公轉、冷銀微光。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "亞軍專屬動態", motion: "moon-star-orbit", source: "weekly_top3", rank: 2 },
  { code: "champion-bronze", name: "季軍銅書框", description: "第 3 名專屬：銅書翻頁、獎牌搖擺、暖銅光暈。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "季軍專屬動態", motion: "book-flip-medal-swing", source: "weekly_top3", rank: 3 },
];

export const ALL_FRAMES: AvatarFrame[] = [...SHOP_FRAMES, ...EXCLUSIVE_FRAMES];

export function getAvatarFrame(code: string | null | undefined): AvatarFrame | null {
  if (!code) return null;
  return ALL_FRAMES.find((f) => f.code === code) ?? null;
}

export function isPurchasableFrame(frame: AvatarFrame | null | undefined): boolean {
  return Boolean(frame && frame.source === "shop" && frame.priceNova > 0);
}

export function frameRankBadge(code: string | null | undefined): string | null {
  const frame = getAvatarFrame(code);
  return frame?.rank ? String(frame.rank) : null;
}
