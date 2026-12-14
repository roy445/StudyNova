import { inArray } from "drizzle-orm";
import { db } from "@/db";
import { userAvatarSettings } from "@/db/schema";
import { isMissingColumnError, isMissingRelationError } from "./db-diagnostics";

/**
 * 讀取使用者的頭像／裝飾顯示設定（裝備框、稱號、名稱樣式），
 * 供排行榜、導覽列、個人頁、公開名片、PK 等顯示頭像與名字的地方共用。
 *
 * 0191／0205 遷移還沒跑時（表或欄位不存在，含 Drizzle 包裝錯誤）：
 * 回傳預設值（預設機器人、不裝框、無稱號／名稱樣式），不會當機。
 * avatarChoice 為舊欄位相容保留，顯示層已忽略。
 */

export type AvatarDisplay = {
  avatarChoice: string;
  equippedFrameCode: string | null;
  equippedTitleCode: string | null;
  equippedNameStyleCode: string | null;
  equippedChestAvatarCode: string | null;
};

export const DEFAULT_AVATAR_DISPLAY: AvatarDisplay = {
  avatarChoice: "initial",
  equippedFrameCode: null,
  equippedTitleCode: null,
  equippedNameStyleCode: null,
  equippedChestAvatarCode: null,
};

function isMissingSchemaError(err: unknown): boolean {
  return (
    isMissingRelationError(err, ["user_avatar_settings"]) ||
    isMissingColumnError(err, "equipped_title_code", "user_avatar_settings") ||
    isMissingColumnError(err, "equipped_name_style_code", "user_avatar_settings") ||
    isMissingColumnError(err, "equipped_chest_avatar_code", "user_avatar_settings")
  );
}

/** 讀取一批使用者的顯示設定。遷移未跑時回傳空 map（不當機）。 */
export async function fetchAvatarDisplays(userIds: string[]): Promise<Map<string, AvatarDisplay>> {
  const map = new Map<string, AvatarDisplay>();
  if (userIds.length === 0) return map;
  try {
    const rows = await db
      .select({
        userId: userAvatarSettings.userId,
        avatarChoice: userAvatarSettings.avatarChoice,
        equippedFrameCode: userAvatarSettings.equippedFrameCode,
        equippedTitleCode: userAvatarSettings.equippedTitleCode,
        equippedNameStyleCode: userAvatarSettings.equippedNameStyleCode,
        equippedChestAvatarCode: userAvatarSettings.equippedChestAvatarCode,
      })
      .from(userAvatarSettings)
      .where(inArray(userAvatarSettings.userId, userIds))
      .limit(500);
    for (const r of rows) {
      map.set(r.userId, {
        avatarChoice: r.avatarChoice,
        equippedFrameCode: r.equippedFrameCode,
        equippedTitleCode: r.equippedTitleCode,
        equippedNameStyleCode: r.equippedNameStyleCode,
        equippedChestAvatarCode: r.equippedChestAvatarCode,
      });
    }
    return map;
  } catch (err) {
    if (!isMissingSchemaError(err)) throw err;
    // 0205 還沒跑（稱號欄位不存在）或 0191 還沒跑（整表不存在）：
    // 退回只讀舊欄位，框照常顯示；連舊表都沒有就全部用預設值。
  }
  try {
    const rows = await db
      .select({ userId: userAvatarSettings.userId, avatarChoice: userAvatarSettings.avatarChoice, equippedFrameCode: userAvatarSettings.equippedFrameCode })
      .from(userAvatarSettings)
      .where(inArray(userAvatarSettings.userId, userIds))
      .limit(500);
    for (const r of rows) {
      map.set(r.userId, { avatarChoice: r.avatarChoice, equippedFrameCode: r.equippedFrameCode, equippedTitleCode: null, equippedNameStyleCode: null, equippedChestAvatarCode: null });
    }
  } catch (err) {
    if (!isMissingRelationError(err, ["user_avatar_settings"])) throw err;
  }
  return map;
}

/** 讀取單一使用者的顯示設定（沒有設定或表不存在時回傳預設值）。 */
export async function fetchAvatarDisplay(userId: string): Promise<AvatarDisplay> {
  const map = await fetchAvatarDisplays([userId]);
  return map.get(userId) ?? { ...DEFAULT_AVATAR_DISPLAY };
}
