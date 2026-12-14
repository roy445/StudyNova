/**
 * 沒有上傳頭像時的預設機器人（Wei 2026-12-14）。
 * 不提供選擇：依使用者身分字串固定分配 3 種簡單機器人，
 * 同一個人在導覽列、排行榜、個人頁、PK、公開名片看到同一隻。
 */
export const DEFAULT_ROBOT_VARIANTS = ["mint-star", "blue-headphones", "cream-leaf"] as const;
export type DefaultRobotVariant = (typeof DEFAULT_ROBOT_VARIANTS)[number];

export function defaultRobotVariant(seed: string | null | undefined): DefaultRobotVariant {
  const text = (seed ?? "").trim() || "studynova";
  let hash = 0x811c9dc5;
  for (let i = 0; i < text.length; i += 1) {
    hash ^= text.charCodeAt(i);
    hash = Math.imul(hash, 0x01000193);
  }
  return DEFAULT_ROBOT_VARIANTS[Math.abs(hash) % DEFAULT_ROBOT_VARIANTS.length];
}
