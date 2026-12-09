/**
 * 內容缺失的錯誤是否代表「東西根本還沒上架」。
 *
 * 例如閱讀文章的 migration 還沒執行時，資料表不存在，後端查詢會失敗；
 * 對學生來說那和「目前沒有文章」是一回事，不該看到資料庫錯誤訊息。
 * 只有這類缺表／缺關聯的錯誤才視為內容缺失，其他錯誤（網路、權限、
 * 額度……）仍走原本的錯誤顯示與重試。
 */
export function isMissingTableError(message: string): boolean {
  return /relation "?\w+"? does not exist|table "?\w+"? doesn't exist|no such table/i.test(message);
}
