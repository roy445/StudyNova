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
  planRank: "shortest" | "middle" | "longest";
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
  if (!plans.length) return null;
  const sorted = [...plans].sort((a, b) => a.days - b.days || a.priceNova - b.priceNova);
  if (rank === "shortest") return sorted[0];
  if (rank === "longest") return sorted[sorted.length - 1];
  return sorted[Math.floor((sorted.length - 1) / 2)];
}

export function bundlePrice(planPriceNova: number, items: Array<{ priceNova: number; owned: boolean }>) {
  return planPriceNova + items.filter((i) => !i.owned).reduce((sum, i) => sum + i.priceNova, 0);
}
