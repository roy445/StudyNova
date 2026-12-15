import { getAvatarFrame } from "./avatar-frames";
import { getCosmetic } from "./cosmetics";

export type BundleItemRef =
  | { kind: "frame"; code: string }
  | { kind: "title"; code: string }
  | { kind: "name_style"; code: string };

export type ShopBundleDef = {
  code: string;
  name: string;
  description: string;
  /** null = 純裝飾禮包，不含 PRO（Wei 2026-12-15：不一定每個都要 PRO）。 */
  planRank: "shortest" | "middle" | "longest" | null;
  items: BundleItemRef[];
};

/** 禮包只組合既有商店商品與既有 PRO 方案；價格永遠由既有定價加總，不另訂價格。 */
export const SHOP_BUNDLES: ShopBundleDef[] = [
  {
    code: "mint-starter",
    name: "薄荷入門禮包",
    description: "薄荷頭像框、稱號與名稱樣式，配最短天數的 PRO 方案。",
    planRank: "shortest",
    items: [
      { kind: "frame", code: "mint-ring" },
      { kind: "title", code: "mint-nova" },
      { kind: "name_style", code: "mint-flow" },
    ],
  },
  {
    code: "exam-boost",
    name: "段考衝刺禮包",
    description: "閃電學霸框、段考戰神稱號與金色榮耀名稱，配中間天數的 PRO 方案。",
    planRank: "middle",
    items: [
      { kind: "frame", code: "lightning-sticker" },
      { kind: "title", code: "exam-warrior" },
      { kind: "name_style", code: "gold-glory" },
    ],
  },
  {
    code: "sakura-decor",
    name: "櫻花裝飾包",
    description: "櫻花琺瑯環、櫻花收藏家稱號與櫻花粉流名稱，純裝飾組合，不含 PRO。",
    planRank: null,
    items: [
      { kind: "frame", code: "sakura-ring" },
      { kind: "title", code: "sakura-collector" },
      { kind: "name_style", code: "sakura-pink" },
    ],
  },
  {
    code: "ocean-decor",
    name: "海洋裝飾包",
    description: "深海藍寶環、月亮詩人稱號與海洋波浪名稱，純裝飾組合，不含 PRO。",
    planRank: null,
    items: [
      { kind: "frame", code: "ocean-ring" },
      { kind: "title", code: "moon-poet" },
      { kind: "name_style", code: "ocean-wave" },
    ],
  },
  {
    code: "galaxy-flagship",
    name: "銀河旗艦禮包",
    description: "銀河派對框、冠軍挑戰者稱號與彩虹流動名稱，配最長天數的 PRO 方案。",
    planRank: "longest",
    items: [
      { kind: "frame", code: "galaxy-party-sticker" },
      { kind: "title", code: "champion-challenger" },
      { kind: "name_style", code: "rainbow-flow-name" },
    ],
  },
];

export function bundleItem(ref: BundleItemRef) {
  if (ref.kind === "frame") {
    const f = getAvatarFrame(ref.code);
    return f ? { ...ref, name: f.name, priceNova: f.priceNova } : null;
  }
  const c = getCosmetic(ref.kind, ref.code);
  return c ? { ...ref, name: c.name, priceNova: c.priceNova } : null;
}

export function pickBundlePlan<T extends { days: number; priceNova: number }>(plans: T[], rank: ShopBundleDef["planRank"]): T | null {
  if (!rank || !plans.length) return null;
  const sorted = [...plans].sort((a, b) => a.days - b.days || a.priceNova - b.priceNova);
  if (rank === "shortest") return sorted[0];
  if (rank === "longest") return sorted[sorted.length - 1];
  return sorted[Math.floor((sorted.length - 1) / 2)];
}

export function bundlePrice(planPriceNova: number, items: Array<{ priceNova: number; owned: boolean }>) {
  return planPriceNova + items.filter((i) => !i.owned).reduce((sum, i) => sum + i.priceNova, 0);
}

/** 純裝飾禮包（不含 PRO）：排行榜前 5 名專屬券可兌換的組合包範圍。 */
export const DECOR_BUNDLES = SHOP_BUNDLES.filter((b) => b.planRank === null);

/**
 * 每月每年級排行榜前 5 名專屬兌換券（Wei 2026-12-15）。
 * 每人一張，只能二選一：領 Nova 點數，或兌換任一純裝飾禮包。
 * 點數額度依名次（Wei 2026-12-15 確認）：1 名 500、2 名 400、3 名 300、4 名 200、5 名 100。
 * 券是獎勵不是商品：不能用 Nova 購買；領到的 Nova 來源 leaderboard_coupon
 * 不在排行榜計分白名單，不會洗榜。
 */
export const LEADERBOARD_COUPON_NOVA_BY_RANK = [500, 400, 300, 200, 100] as const;
export function leaderboardCouponNova(rank: number): number | null {
  return rank >= 1 && rank <= 5 ? LEADERBOARD_COUPON_NOVA_BY_RANK[rank - 1] : null;
}
/** 專屬券有效期：發放後 60 天。 */
export const LEADERBOARD_COUPON_VALID_DAYS = 60;
