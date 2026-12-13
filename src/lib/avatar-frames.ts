/**
 * 頭像框目錄 + 內建頭像（client-safe 純資料，前後端共用）。
 *
 * 頭像框分兩種來源：
 * - shop：商店販售，用 Nova 點數購買（priceNova > 0）。
 * - weekly_top3：每週排行榜結算專屬，只頒給該週前 3 名，不在商店販售。
 *
 * kind：static（靜態框）或 animated（動態框，純 CSS 動畫）。
 * cssClass：globals.css 裡的 class（.avatar-frame-<code>），負責實際渲染。
 */

export type AvatarFrameKind = "static" | "animated";
export type AvatarFrameSource = "shop" | "weekly_top3";

export type AvatarFrame = {
  code: string;
  name: string;
  description: string;
  /** 商店售價（Nova 點數）。專屬框為 0（不販售）。 */
  priceNova: number;
  kind: AvatarFrameKind;
  source: AvatarFrameSource;
  /** 專屬框的名次（1 = 冠軍、2 = 亞軍、3 = 季軍）。 */
  rank?: 1 | 2 | 3;
};

/** 商店販售的頭像框（8 個：5 靜態 + 3 動態）。 */
export const SHOP_FRAMES: AvatarFrame[] = [
  { code: "mint-ring", name: "薄荷圈", description: "清新的薄荷綠圓圈，簡單耐看。", priceNova: 50, kind: "static", source: "shop" },
  { code: "gold-ring", name: "金圈", description: "低調的金色圓圈，穩重有質感。", priceNova: 100, kind: "static", source: "shop" },
  { code: "sakura-ring", name: "櫻花圈", description: "溫柔的櫻花粉圓圈。", priceNova: 120, kind: "static", source: "shop" },
  { code: "ocean-ring", name: "海洋圈", description: "深藍色圓圈，像海一樣沉穩。", priceNova: 150, kind: "static", source: "shop" },
  { code: "violet-ring", name: "紫羅蘭圈", description: "紫羅蘭色圓圈，低調特別。", priceNova: 150, kind: "static", source: "shop" },
  { code: "shimmer", name: "流光", description: "青綠到藍紫的流光，緩緩流動。", priceNova: 200, kind: "animated", source: "shop" },
  { code: "glow-pulse", name: "脈動光暈", description: "薄荷綠光暈一呼一吸，像在呼吸。", priceNova: 250, kind: "animated", source: "shop" },
  { code: "rainbow-flow", name: "彩虹流光", description: "彩虹色不停流轉，最搶眼的一款。", priceNova: 300, kind: "animated", source: "shop" },
];

/** 每週排行榜前 3 名專屬框（不販售，只由每週結算頒發）。 */
export const EXCLUSIVE_FRAMES: AvatarFrame[] = [
  { code: "champion-gold", name: "冠軍金框", description: "每週排行榜第 1 名專屬，金色流光。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 1 },
  { code: "champion-silver", name: "亞軍銀框", description: "每週排行榜第 2 名專屬，銀色流光。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 2 },
  { code: "champion-bronze", name: "季軍銅框", description: "每週排行榜第 3 名專屬，銅色流光。", priceNova: 0, kind: "animated", source: "weekly_top3", rank: 3 },
];

export const ALL_FRAMES: AvatarFrame[] = [...SHOP_FRAMES, ...EXCLUSIVE_FRAMES];

export function getAvatarFrame(code: string | null | undefined): AvatarFrame | null {
  if (!code) return null;
  return ALL_FRAMES.find((f) => f.code === code) ?? null;
}

/** 這個框能不能在商店購買（專屬框不行）。 */
export function isPurchasableFrame(frame: AvatarFrame | null | undefined): boolean {
  return Boolean(frame && frame.source === "shop" && frame.priceNova > 0);
}

/** 專屬框的名次徽章（冠軍 1、亞軍 2、季軍 3），非專屬框回傳 null。 */
export function frameRankBadge(code: string | null | undefined): string | null {
  const frame = getAvatarFrame(code);
  return frame?.rank ? String(frame.rank) : null;
}

/* ------------------------------------------------------- 內建頭像 */

/**
 * 內建頭像選擇（emoji + 底色，純 CSS/文字渲染，不用圖片檔）。
 * avatarChoice = "initial" 是預設（顯示名字首字）；其他代碼顯示對應 emoji。
 */
export type BuiltinAvatar = {
  code: string;
  label: string;
  emoji: string;
  /** 圓形底色。 */
  bg: string;
};

export const BUILTIN_AVATARS: BuiltinAvatar[] = [
  { code: "fox", label: "狐狸", emoji: "🦊", bg: "#fdba74" },
  { code: "panda", label: "熊貓", emoji: "🐼", bg: "#d6d3d1" },
  { code: "rabbit", label: "兔子", emoji: "🐰", bg: "#fbcfe8" },
  { code: "lion", label: "獅子", emoji: "🦁", bg: "#fcd34d" },
  { code: "frog", label: "青蛙", emoji: "🐸", bg: "#86efac" },
  { code: "penguin", label: "企鵝", emoji: "🐧", bg: "#93c5fd" },
  { code: "owl", label: "貓頭鷹", emoji: "🦉", bg: "#c4b5fd" },
  { code: "cat", label: "貓咪", emoji: "🐱", bg: "#fde68a" },
];

export function getBuiltinAvatar(code: string | null | undefined): BuiltinAvatar | null {
  if (!code || code === "initial") return null;
  return BUILTIN_AVATARS.find((a) => a.code === code) ?? null;
}

/** 頭像選擇是否合法（"initial" 或任一內建代碼）。 */
export function isValidAvatarChoice(choice: string | null | undefined): boolean {
  return choice === "initial" || getBuiltinAvatar(choice) !== null;
}
