/**
 * 個人頭像上傳前處理（2026-12-11 fix batch 9：個人中心與帳號選單共用）。
 * 在裝置上先把圖片縮到最長邊 512px 並轉 WebP，伺服器只接受 ≤1.5 MB；
 * 先縮小，大照片才傳得上去。型別／大小不合就丟出中文錯誤。
 */
export async function prepareAvatarImage(file: File): Promise<{ blob: Blob; filename: string }> {
  if (!["image/jpeg", "image/png", "image/webp"].includes(file.type.toLowerCase())) throw new Error("請選擇 JPEG、PNG 或 WebP 圖片。");
  if (file.size > 20 * 1024 * 1024) throw new Error("原始圖片超過 20 MB，請先選擇較小的圖片。");
  const bitmap = await createImageBitmap(file);
  const scale = Math.min(1, 512 / Math.max(bitmap.width, bitmap.height));
  const canvas = document.createElement("canvas");
  canvas.width = Math.max(1, Math.round(bitmap.width * scale));
  canvas.height = Math.max(1, Math.round(bitmap.height * scale));
  const context = canvas.getContext("2d");
  if (!context) { bitmap.close(); throw new Error("此瀏覽器無法處理頭像圖片。"); }
  context.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
  bitmap.close();
  const blob = await new Promise<Blob | null>((resolve) => canvas.toBlob(resolve, "image/webp", 0.84));
  if (!blob) throw new Error("圖片縮小失敗，請換一張圖片或改用其他瀏覽器。");
  if (blob.size > 1_500_000) throw new Error("縮小後圖片仍超過 1.5 MB，請選擇較簡單的圖片。");
  const ext = blob.type === "image/png" ? "png" : blob.type === "image/jpeg" ? "jpg" : "webp";
  return { blob, filename: `avatar.${ext}` };
}

/** avatarSeed = upload:<objectId> 時取出 object id；不是上傳頭像回傳 null。 */
export function uploadedAvatarObjectId(seed: string | null | undefined): string | null {
  return /^upload:([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(seed ?? "")?.[1] ?? null;
}

/**
 * 上傳頭像圖片 URL。排行榜等不應暴露 userId 的清單由伺服器直接回傳
 * 這個 URL，前端不用自己拼 userId（Wei 2026-12-14：排行榜漏傳
 * userId 導致上傳頭像永遠顯示預設機器人）。
 */
export function uploadedAvatarUrl(userId: string | null | undefined, seed: string | null | undefined): string | null {
  const objectId = uploadedAvatarObjectId(seed);
  if (!userId || !objectId) return null;
  return `/api/v1/account/avatar/${encodeURIComponent(userId)}?v=${objectId}`;
}

/** 上傳後確認圖片真的載得出來，才跟使用者說成功；失敗丟中文錯誤。 */
export async function verifyAvatarImageLoads(url: string): Promise<void> {
  await new Promise<void>((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve();
    img.onerror = () => reject(new Error("頭像已上傳，但圖片暫時載入失敗，請重新整理後再看；若還是預設機器人，請重新上傳一次。"));
    img.src = url;
  });
}
