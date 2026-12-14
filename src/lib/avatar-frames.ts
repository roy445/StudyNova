/**
 * 頭像框目錄（client-safe 純資料，前後端共用）。
 *
 * Wei 2026-12-14：頭像不提供可選內建圖案，使用者自己上傳；
 * 沒有上傳時由 DefaultRobotAvatar 依使用者固定分配簡單機器人。
 * 商店只賣可愛貼圖風頭像框；排行榜專屬框只由每週結算頒發。
 * 舊 shop code 全部保留，已購買的人不會失去框，只是換成貼圖設計。
 */

export type AvatarFrameKind = "static" | "animated";
export type AvatarFrameSource = "shop" | "weekly_top3";

export type AvatarFrame = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  kind: AvatarFrameKind;
  source: AvatarFrameSource;
  rank?: 1 | 2 | 3;
};

/** 商店貼圖框 12 個（舊 8 code 保留 + 新增 4 個）。 */
export const SHOP_FRAMES: AvatarFrame[] = [
  { code: "mint-ring", name: "薄荷葉貼圖框", description: "薄荷葉圍成一圈，清新又可愛。", priceNova: 50, kind: "static", source: "shop" },
  { code: "gold-ring", name: "星星閃閃框", description: "金色星星貼紙圍繞，低調發光。", priceNova: 100, kind: "static", source: "shop" },
  { code: "sakura-ring", name: "櫻花貼圖框", description: "粉色櫻花與花瓣，溫柔貼紙風。", priceNova: 120, kind: "static", source: "shop" },
  { code: "strawberry-sticker", name: "草莓貼圖框", description: "紅草莓一圈，甜甜的學習日。", priceNova: 120, kind: "static", source: "shop" },
  { code: "ocean-ring", name: "海洋泡泡框", description: "藍色泡泡漂浮，像在海裡讀書。", priceNova: 150, kind: "static", source: "shop" },
  { code: "violet-ring", name: "月亮雲朵框", description: "彎月、星星與小雲朵的夜晚貼紙。", priceNova: 150, kind: "static", source: "shop" },
  { code: "cat-ears-sticker", name: "貓耳肉球框", description: "貓耳朵加粉色肉球，軟萌滿分。", priceNova: 180, kind: "static", source: "shop" },
  { code: "bow-ribbon", name: "蝴蝶結緞帶框", description: "粉色蝴蝶結與緞帶，輕輕晃動。", priceNova: 180, kind: "animated", source: "shop" },
  { code: "shimmer", name: "彩虹雲朵框", description: "彩虹跨過頭頂，兩邊有小雲朵。", priceNova: 200, kind: "animated", source: "shop" },
  { code: "lightning-sticker", name: "閃電學霸框", description: "黃色閃電貼紙，答題速度感拉滿。", priceNova: 220, kind: "animated", source: "shop" },
  { code: "glow-pulse", name: "雲朵漂漂框", description: "藍色雲朵慢慢漂，像在天空刷題。", priceNova: 250, kind: "animated", source: "shop" },
  { code: "rainbow-flow", name: "糖果派對框", description: "棒棒糖與糖果圍一圈，最熱鬧的一款。", priceNova: 300, kind: "animated", source: "shop" },
];

/** 每週排行榜前 3 名專屬框（不販售，只由每週結算頒發）。 */
export const EXCLUSIVE_FRAMES: AvatarFrame[] = [
  { code: "champion-gold", name: "冠軍金冠框", description: "每週排行榜第 1 名專屬：金皇冠、月桂、寶石與緞帶。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 1 },
  { code: "champion-silver", name: "亞軍銀月框", description: "每週排行榜第 2 名專屬：銀月亮、星星與緞帶。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 2 },
  { code: "champion-bronze", name: "季軍銅書框", description: "每週排行榜第 3 名專屬：銅色書本、獎牌與月桂。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 3 },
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
