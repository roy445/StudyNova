/**
 * 商店稱號 + 名稱流動樣式目錄（Wei 2026-12-14）。
 * 稱號顯示為排行榜徽章；名稱樣式以 CSS class 做流動漸層文字。
 * 純資料，前後端共用；購買／裝備狀態存 user_cosmetic_items 與
 * user_avatar_settings.equipped_title_code / equipped_name_style_code。
 */

export type CosmeticKind = "title" | "name_style";

export type TitleCosmetic = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  icon: string;
  badgeClass: string;
};

export type NameStyleCosmetic = {
  code: string;
  name: string;
  description: string;
  priceNova: number;
  className: string;
};

export const TITLE_COSMETICS: TitleCosmetic[] = [
  { code: "word-hunter", name: "單字獵人", description: "看到生字就想收服的人。", priceNova: 80, icon: "🎯", badgeClass: "title-badge-mint" },
  { code: "exam-warrior", name: "段考戰神", description: "段考前夕依然穩穩刷題。", priceNova: 150, icon: "⚔️", badgeClass: "title-badge-coral" },
  { code: "english-genius", name: "英文小天才", description: "英文題目一眼看穿。", priceNova: 180, icon: "💡", badgeClass: "title-badge-gold" },
  { code: "night-owl", name: "夜貓刷題王", description: "夜深了還在完成最後一題。", priceNova: 120, icon: "🦉", badgeClass: "title-badge-violet" },
  { code: "star-scholar", name: "星星學霸", description: "像星星一樣在排行榜發光。", priceNova: 220, icon: "⭐", badgeClass: "title-badge-gold" },
  { code: "rainbow-guardian", name: "彩虹守護者", description: "守護每一次努力的彩虹。", priceNova: 200, icon: "🌈", badgeClass: "title-badge-rainbow" },
  { code: "moon-poet", name: "月亮詩人", description: "在月光下背單字的人。", priceNova: 140, icon: "🌙", badgeClass: "title-badge-blue" },
  { code: "lightning-hand", name: "閃電快手", description: "答題快、準、狠。", priceNova: 200, icon: "⚡", badgeClass: "title-badge-gold" },
  { code: "mint-nova", name: "薄荷新星", description: "StudyNova 的薄荷色新星。", priceNova: 100, icon: "🌿", badgeClass: "title-badge-mint" },
  { code: "novi-friend", name: "Novi 好朋友", description: "和 Novi 一起讀書的好夥伴。", priceNova: 90, icon: "🤖", badgeClass: "title-badge-teal" },
  { code: "sakura-collector", name: "櫻花收藏家", description: "收藏每一次進步的花瓣。", priceNova: 160, icon: "🌸", badgeClass: "title-badge-pink" },
  { code: "champion-challenger", name: "冠軍挑戰者", description: "目標只有排行榜最上面。", priceNova: 280, icon: "🏆", badgeClass: "title-badge-champion" },
];

export const NAME_STYLE_COSMETICS: NameStyleCosmetic[] = [
  { code: "mint-flow", name: "薄荷流光", description: "薄荷綠到青色的流動名字。", priceNova: 100, className: "name-style-mint-flow" },
  { code: "sakura-pink", name: "櫻花粉流", description: "櫻花粉與桃色的柔和流動。", priceNova: 120, className: "name-style-sakura-pink" },
  { code: "ocean-wave", name: "海洋波浪", description: "深藍到天藍的海浪流動。", priceNova: 140, className: "name-style-ocean-wave" },
  { code: "violet-stardust", name: "紫色星塵", description: "紫羅蘭與星塵粉的閃爍流動。", priceNova: 180, className: "name-style-violet-stardust" },
  { code: "gold-glory", name: "金色榮耀", description: "冠軍金色的流動光澤。", priceNova: 240, className: "name-style-gold-glory" },
  { code: "rainbow-flow-name", name: "彩虹流動", description: "整道彩虹在名字裡流動。", priceNova: 300, className: "name-style-rainbow-flow" },
  { code: "sunset-glow", name: "夕陽餘暉", description: "橘紅到粉紫的夕陽流動。", priceNova: 160, className: "name-style-sunset-glow" },
  { code: "ice-blue", name: "冰藍晶光", description: "冰藍與白色的清透流動。", priceNova: 160, className: "name-style-ice-blue" },
];

/** 寶箱專屬稱號／名稱樣式：priceNova 0 = 不可購買，只能開箱取得。 */
export const CHEST_TITLES: TitleCosmetic[] = [
  { code: "chest-rising-star", name: "初露鋒芒", description: "薄荷寶箱專屬稱號。", priceNova: 0, icon: "🌱", badgeClass: "title-badge-mint" },
  { code: "chest-sakura-scholar", name: "櫻花學霸", description: "櫻花寶箱專屬稱號。", priceNova: 0, icon: "🌸", badgeClass: "title-badge-pink" },
  { code: "chest-aurora-conqueror", name: "極光征服者", description: "極光寶箱專屬稱號。", priceNova: 0, icon: "🌌", badgeClass: "title-badge-violet" },
  { code: "chest-galaxy-legend", name: "星河傳奇", description: "星河寶箱專屬稱號。", priceNova: 0, icon: "✨", badgeClass: "title-badge-blue" },
  { code: "chest-studynova-legend", name: "StudyNova 傳說", description: "傳說寶箱專屬稱號。", priceNova: 0, icon: "👑", badgeClass: "title-badge-champion" },
];
export const CHEST_NAME_STYLES: NameStyleCosmetic[] = [
  { code: "chest-silver-glow", name: "銀月微光", description: "銀月寶箱專屬名稱樣式。", priceNova: 0, className: "name-style-chest-silver" },
  { code: "chest-sakura-meteor", name: "櫻花流星", description: "櫻花寶箱專屬名稱樣式。", priceNova: 0, className: "name-style-chest-sakura" },
  { code: "chest-galaxy-shine", name: "星河閃耀", description: "星河寶箱專屬名稱樣式。", priceNova: 0, className: "name-style-chest-galaxy" },
  { code: "chest-legend-flow", name: "傳說流光", description: "傳說寶箱專屬名稱樣式。", priceNova: 0, className: "name-style-chest-legend" },
];
export const ALL_TITLES: TitleCosmetic[] = [...TITLE_COSMETICS, ...CHEST_TITLES];
export const ALL_NAME_STYLES: NameStyleCosmetic[] = [...NAME_STYLE_COSMETICS, ...CHEST_NAME_STYLES];

export function getTitleCosmetic(code: string | null | undefined): TitleCosmetic | null {
  if (!code) return null;
  return ALL_TITLES.find((t) => t.code === code) ?? null;
}

export function getNameStyleCosmetic(code: string | null | undefined): NameStyleCosmetic | null {
  if (!code) return null;
  return ALL_NAME_STYLES.find((s) => s.code === code) ?? null;
}

export function getCosmetic(kind: CosmeticKind, code: string | null | undefined): TitleCosmetic | NameStyleCosmetic | null {
  return kind === "title" ? getTitleCosmetic(code) : getNameStyleCosmetic(code);
}
