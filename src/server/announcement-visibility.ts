/**
 * 公告可見性（純函式，可單元測試）。
 *
 * 公開 GET /announcements 的 SQL 條件必須與這裡的判斷一致：
 * 已發布 + 開始時間已到 + 未過期；首頁（?home=true）再多一個 showHome。
 * showHome 為 undefined 時視為顯示：fallback 查詢不一定帶此欄位，舊資料不應因此消失。
 */
export type AnnouncementVisibilityRow = {
  status: string;
  showHome?: boolean | null;
  startsAt: Date | string;
  endsAt?: Date | string | null;
};

export function isAnnouncementLive(row: AnnouncementVisibilityRow, now = new Date()): boolean {
  if (row.status !== "published") return false;
  const startsAt = new Date(row.startsAt).getTime();
  if (Number.isNaN(startsAt) || startsAt > now.getTime()) return false;
  if (row.endsAt) {
    const endsAt = new Date(row.endsAt).getTime();
    if (!Number.isNaN(endsAt) && endsAt < now.getTime()) return false;
  }
  return true;
}

export function isHomeAnnouncement(row: AnnouncementVisibilityRow, now = new Date()): boolean {
  if (row.showHome === false) return false;
  return isAnnouncementLive(row, now);
}
