"use client";

import { useState } from "react";
import { useApi } from "@/lib/api";
import { getToeicPart1Image } from "@/lib/toeic-part1-images";

/**
 * TOEIC Part 1 照片：題目問的就是照片內容，放在正式測驗區播放器上方。
 *
 * 圖片路徑來自單一來源 src/lib/toeic-part1-images.ts，經由
 * GET /listening/part1-images（auth: admin，專區暫只開放管理員）讀取管理員在
 * /admin/ielts-toeic 改過的覆寫值；讀取中或讀取失敗時先用模組預設
 * 路徑顯示，照片不會因此消失。
 *
 * 圖片還沒上傳到 public/ 時什麼都不顯示——沒有破圖、沒有錯誤文字、
 * 沒有留白，測驗流程和沒有照片時完全一樣。
 * 只對 TOEIC Part 1 的題組回傳圖片，其他 zone / Part 一律不顯示。
 */
export default function ToeicPart1Photo({
  zone,
  part,
  sortOrder,
  title,
}: {
  zone: string;
  part: string;
  sortOrder?: number | null;
  title?: string | null;
}) {
  // Failed src, not a boolean: switching to a different set (different
  // src) automatically clears the failure without an effect.
  const [failedSrc, setFailedSrc] = useState<string | null>(null);
  const isPart1 = zone === "toeic" && part === "1";
  const imagesQuery = useApi<{ images: Record<string, string> }>(
    isPart1 ? "/listening/part1-images" : null,
  );
  // Admin overrides once fetched; undefined while loading / on error, in
  // which case getToeicPart1Image falls back to the module defaults.
  const image = getToeicPart1Image({ zone, part, sortOrder, title }, imagesQuery.data?.images);
  const failed = image !== null && failedSrc === image.src;
  if (!image || failed) return null;
  return (
    <figure className="overflow-hidden rounded-2xl border border-[var(--mint-line)]">
      {/* eslint-disable-next-line @next/next/no-img-element -- 專區圖片是 Wei 上傳的靜態 webp，不需要 next/image 的最佳化管線 */}
      <img
        src={image.src}
        alt={image.alt}
        onError={() => setFailedSrc(image.src)}
        className="max-h-80 w-full object-cover"
      />
    </figure>
  );
}
