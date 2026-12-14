/**
 * 頭像框目錄（client-safe 純資料，前後端共用）。
 *
 * Wei 2026-12-14：頭像不提供可選內建圖案，使用者自己上傳；
 * 沒有上傳時由 DefaultRobotAvatar 依使用者固定分配簡單機器人。
 * 商店頭像框走精緻高級感（Wei 2026-12-14：貼圖風太廉價）：
 * 低價／中價是靜態金屬琺瑯環，貴的才有動態。排行榜專屬框只由
 * 每週結算頒發。舊 shop code 全部保留，已購買的人不會失去框。
 */

export type AvatarFrameKind = "static" | "animated";
export type AvatarFrameSource = "shop" | "weekly_top3" | "chest";
/** 動畫強度：0 靜態、2 豪華動態、3 旗艦動態。只有高價框才動。 */
export type AvatarAnimationTier = 0 | 2 | 3;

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
  /** 寶箱框的終身累計開箱門檻（只有寶箱框有）。 */
  chestThreshold?: number;
};

/** 商店頭像框 14 個：260 Nova 以下精緻靜態，260 起豪華動態。舊 code 全保留。 */
export const SHOP_FRAMES: AvatarFrame[] = [
  { code: "mint-ring", name: "薄荷琺瑯環", description: "薄荷琺瑯金屬環，兩片小葉與一顆祖母綠。", priceNova: 50, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "gold-ring", name: "星芒金環", description: "霧金圓環配一顆星芒與兩顆小金珠。", priceNova: 100, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "sakura-ring", name: "櫻花琺瑯環", description: "櫻粉琺瑯環，兩朵小櫻花與一顆珍珠。", priceNova: 120, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "strawberry-sticker", name: "莓果琺瑯環", description: "深紅琺瑯環，一顆莓果與一顆紅寶石。", priceNova: 140, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "ocean-ring", name: "深海藍寶環", description: "深海藍金屬環，漸層泡泡與藍寶石。", priceNova: 160, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "violet-ring", name: "月光紫晶環", description: "紫晶金屬環，彎月與一顆紫水晶。", priceNova: 180, kind: "static", animationTier: 0, animationLabel: "精緻靜態", motion: "static", source: "shop" },
  { code: "cat-ears-sticker", name: "貓耳珍珠環", description: "香檳金貓耳環，珍珠肉球點綴。", priceNova: 200, kind: "static", animationTier: 0, animationLabel: "高級靜態", motion: "static", source: "shop" },
  { code: "bow-ribbon", name: "緞帶珍珠環", description: "玫瑰金緞帶蝴蝶結，珍珠結心。", priceNova: 220, kind: "static", animationTier: 0, animationLabel: "高級靜態", motion: "static", source: "shop" },
  { code: "shimmer", name: "彩虹稜鏡環", description: "彩虹稜鏡流光掃過圓環，雲朵漂移。", priceNova: 260, kind: "animated", animationTier: 2, animationLabel: "豪華動態", motion: "rainbow-shine", source: "shop" },
  { code: "lightning-sticker", name: "閃電學霸環", description: "金色閃電閃爍，火花四射。", priceNova: 300, kind: "animated", animationTier: 2, animationLabel: "豪華動態", motion: "lightning-flash", source: "shop" },
  { code: "glow-pulse", name: "雲端光暈環", description: "雲朵繞圈漂移，光暈一呼一吸。", priceNova: 340, kind: "animated", animationTier: 2, animationLabel: "豪華動態", motion: "cloud-orbit", source: "shop" },
  { code: "rainbow-flow", name: "彩虹琉璃環", description: "琉璃糖果旋轉彈跳，派對閃光不停。", priceNova: 380, kind: "animated", animationTier: 2, animationLabel: "豪華動態", motion: "candy-party", source: "shop" },
  { code: "aurora-crown-sticker", name: "極光星冠環", description: "極光流動掃過圓環，星冠與寶石閃爍。", priceNova: 460, kind: "animated", animationTier: 3, animationLabel: "旗艦動態", motion: "aurora-sweep", source: "shop" },
  { code: "galaxy-party-sticker", name: "銀河派對環", description: "星星與寶石繞著頭像公轉，最華麗的一款。", priceNova: 560, kind: "animated", animationTier: 3, animationLabel: "旗艦動態", motion: "galaxy-orbit", source: "shop" },
];

/** 每週排行榜前 3 名專屬框：三款輪廓、主題、動作完全不同。 */
export const EXCLUSIVE_FRAMES: AvatarFrame[] = [
  { code: "champion-gold", name: "冠軍金冠框", description: "第 1 名專屬：金皇冠彈跳、月桂掃光、獎盃寶石閃爍。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "冠軍專屬動態", motion: "crown-bounce-shine", source: "weekly_top3", rank: 1 },
  { code: "champion-silver", name: "亞軍銀月框", description: "第 2 名專屬：雙彎月對望、星星繞圈公轉、冷銀微光。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "亞軍專屬動態", motion: "moon-star-orbit", source: "weekly_top3", rank: 2 },
  { code: "champion-bronze", name: "季軍銅書框", description: "第 3 名專屬：銅書翻頁、獎牌搖擺、暖銅光暈。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "季軍專屬動態", motion: "book-flip-medal-swing", source: "weekly_top3", rank: 3 },
];


/** 寶箱專屬框：終身累計里程碑開箱取得，不可購買（Wei 2026-12-14）。
 * 六款造型／動畫各自獨立，不與商店框、排行榜框共用（Wei 21:25「頭像框沒做啊」）：
 * 葉環星芽 → 彎月書籤 → 櫻花冠冕 → 極光緞帶水晶冠 → 星河軌道王座 → 傳說羽翼王座，
 * 階級越高輪廓越大、動畫越強。 */
export const CHEST_FRAMES: AvatarFrame[] = [
  { code: "chest-mint-sprout", name: "薄荷星芽框", description: "終身累計 500 分開箱取得：整圈薄荷葉環，頂端星芽輕輕搖曳。", priceNova: 0, kind: "animated", animationTier: 2, animationLabel: "寶箱專屬動態", motion: "leaf-wreath-sway", source: "chest", chestThreshold: 500 },
  { code: "chest-silver-bookmark", name: "銀月書籤框", description: "終身累計 1,000 分開箱取得：銀色彎月配垂落的書籤緞帶，緩緩擺動。", priceNova: 0, kind: "animated", animationTier: 2, animationLabel: "寶箱專屬動態", motion: "crescent-bookmark-swing", source: "chest", chestThreshold: 1000 },
  { code: "chest-sakura-crown", name: "櫻花冠冕框", description: "終身累計 2,500 分開箱取得：五朵櫻花排成冠冕，花瓣在兩側飄落。", priceNova: 0, kind: "animated", animationTier: 2, animationLabel: "寶箱專屬動態", motion: "sakura-petal-crown", source: "chest", chestThreshold: 2500 },
  { code: "chest-aurora-crown", name: "極光皇冠框", description: "終身累計 5,000 分開箱取得：三道極光緞帶流動，水晶皇冠閃耀脈動。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "寶箱專屬旗艦", motion: "aurora-ribbon-wave", source: "chest", chestThreshold: 5000 },
  { code: "chest-galaxy-throne", name: "星河王座框", description: "終身累計 10,000 分開箱取得：行星沿傾斜星軌繞行，王座拱門鎮守頂端。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "寶箱專屬旗艦", motion: "galaxy-orbit-throne", source: "chest", chestThreshold: 10000 },
  { code: "chest-legend-throne", name: "傳說王座框", description: "終身累計 20,000 分開箱取得：金白羽翼展開，傳說王座與紅寶石放射光芒。", priceNova: 0, kind: "animated", animationTier: 3, animationLabel: "寶箱專屬旗艦", motion: "legend-wing-throne", source: "chest", chestThreshold: 20000 },
];

export const ALL_FRAMES: AvatarFrame[] = [...SHOP_FRAMES, ...EXCLUSIVE_FRAMES, ...CHEST_FRAMES];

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
