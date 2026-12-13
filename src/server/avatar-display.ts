import { inArray } from "drizzle-orm";
import { db } from "@/db";
import { userAvatarSettings } from "@/db/schema";
import { isMissingRelationError } from "./db-diagnostics";

/**
 * 讀取使用者的頭像顯示設定（內建頭像選擇 + 裝備中的頭像框），
 * 供排行榜、導覽列、個人頁、公開名片、PK 等所有顯示頭像的地方共用。
 *
 * 0191 遷移還沒跑時，user_avatar_settings 表不存在：回傳預設值
 * （名字首字、不裝框），不會當機。
 */

export type AvatarDisplay = {
  /** 內建頭像選擇（"initial" = 名字首字；無設定時為 "initial"）。 */
  avatarChoice: string;
  /** 裝備中的頭像框代碼（未裝框時為 null）。 */
  equippedFrameCode: string | null;
};

export const DEFAULT_AVATAR_DISPLAY: AvatarDisplay = { avatarChoice: "initial", equippedFrameCode: null };

function isMissingTableError(err: unknown): boolean {
  return isMissingRelationError(err, ["user_avatar_settings"]);
}

/** 讀取一批使用者的頭像設定。0191 遷移還沒跑時回傳空 map（不當機）。 */
export async function fetchAvatarDisplays(userIds: string[]): Promise<Map<string, AvatarDisplay>> {
  const map = new Map<string, AvatarDisplay>();
  if (userIds.length === 0) return map;
  try {
    const rows = await db
      .select({ userId: userAvatarSettings.userId, avatarChoice: userAvatarSettings.avatarChoice, equippedFrameCode: userAvatarSettings.equippedFrameCode })
      .from(userAvatarSettings)
      .where(inArray(userAvatarSettings.userId, userIds))
      .limit(500);
    for (const r of rows) map.set(r.userId, { avatarChoice: r.avatarChoice, equippedFrameCode: r.equippedFrameCode });
  } catch (err) {
    if (!isMissingTableError(err)) throw err;
    // 0191 還沒跑：沒有頭像設定表，全部用預設值。
  }
  return map;
}

/** 讀取單一使用者的頭像設定（沒有設定或表不存在時回傳預設值）。 */
export async function fetchAvatarDisplay(userId: string): Promise<AvatarDisplay> {
  const map = await fetchAvatarDisplays([userId]);
  return map.get(userId) ?? { ...DEFAULT_AVATAR_DISPLAY };
}
