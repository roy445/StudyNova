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
