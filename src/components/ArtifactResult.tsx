"use client";

import { useState } from "react";
import { shouldShowArtifactPreview } from "@/lib/novi-output-intent";

/**
 * AI 產物（手寫筆記／心智圖／PDF）的結果顯示。
 * Wei 2026-12-13：生成完成直接顯示圖片，不要再有「開啟／下載」按鈕；
 * 點圖片本身分享或下載；生成的內容才是重點，螢光筆只上在生成內容上；
 * 圖片風格要跟最新網站一致（白底、墨色、薄荷綠、標準螢光黃 #fff3a6）。
 */

const IMAGE_KINDS = ["image", "handwritten_note", "mind_map"];

/** 產物結果 payload（create_artifact 執行後回傳的 result，原樣放進訊息 action.payload）。 */
export type ArtifactResultPayload = Record<string, unknown> | null | undefined;

export function getArtifactView(payload: ArtifactResultPayload) {
  const p = payload ?? {};
  const artifact = (p.artifact ?? null) as {
    kind?: unknown;
    title?: unknown;
    metadata?: { mimeType?: unknown; filename?: unknown };
  } | null;
  const metadata = (artifact?.metadata ?? {}) as { mimeType?: unknown; filename?: unknown };
  const artifactKind =
    typeof artifact?.kind === "string" ? artifact.kind : typeof p.kind === "string" ? p.kind : "";
  const mimeType = typeof metadata.mimeType === "string" ? metadata.mimeType : "";
  const isImage = mimeType.startsWith("image/") || IMAGE_KINDS.includes(artifactKind);
  const openUrl = typeof p.openUrl === "string" && p.openUrl ? p.openUrl : null;
  const cardTitle =
    typeof artifact?.title === "string" && artifact.title
      ? artifact.title
      : typeof p.title === "string" && p.title
        ? p.title
        : "單字圖片卡";
  const filename =
    typeof metadata.filename === "string" && metadata.filename
      ? metadata.filename
      : "studynova-單字圖片卡.png";
  const images = Array.isArray(p.images)
    ? p.images.flatMap((item) => {
        const image = item as { openUrl?: unknown; filename?: unknown; title?: unknown };
        return typeof image.openUrl === "string" && image.openUrl
          ? [{ openUrl: image.openUrl, filename: typeof image.filename === "string" ? image.filename : filename, title: typeof image.title === "string" ? image.title : cardTitle }]
          : [];
      })
    : openUrl && isImage
      ? [{ openUrl, filename, title: cardTitle }]
      : [];
  return {
    /** 是不是圖片產物（PNG 手寫筆記／心智圖）；PDF 不是。 */
    isImage,
    /** 分頁圖片清單（內容多時多張，依序顯示）。 */
    images,
    /** 圖片結果不顯示內文預覽，避免圖片下面再倒一份文字。 */
    showPreview: shouldShowArtifactPreview({
      isImage,
      intent: typeof p.outputIntent === "string" ? p.outputIntent : null,
      preview: typeof p.preview === "string" ? p.preview : null,
    }),
    /**
     * 自己的產物就能預覽／下載（Wei 2026-12-15：沒鎖權限卻被擋）。
     * 舊 payload 的 downloadable 是用「是不是 Pro」算的，會把免費學生
     * 自己的 PDF 藏起來；/api/files 現在只認擁有者，有連結就能開。
     */
    downloadable: Boolean(openUrl),
    openUrl,
    studyCenterUrl:
      typeof p.studyCenterUrl === "string" && p.studyCenterUrl
        ? p.studyCenterUrl
        : "/study?tab=visual-notes",
    cardTitle,
    filename,
  };
}

function renderInline(content: string) {
  const parts = content.split(/(==[^=]+==|\*\*[^*]+\*\*)/g).filter(Boolean);
  return parts.map((part, index) => {
    if (part.startsWith("==") && part.endsWith("==") && part.length > 4) {
      return (
        <mark key={index} className="rounded bg-[#fff3a6] px-0.5 text-[#1e293b]">
          {part.slice(2, -2)}
        </mark>
      );
    }
    if (part.startsWith("**") && part.endsWith("**") && part.length > 4) {
      return (
        <strong key={index} className="text-[#1e293b]">
          {part.slice(2, -2)}
        </strong>
      );
    }
    return <span key={index}>{part}</span>;
  });
}

/**
 * 產物預覽文字：把 ==...== 還原成真正的螢光筆（標準螢光黃 #fff3a6），
 * ## 標題還原成粗體小標；單獨的 ==（例如算式）原樣保留，不當成標記。
 * 螢光筆只上在生成的內容上，不上在其他介面文字上。
 */
export function ArtifactPreviewText({ text }: { text: string }) {
  const lines = text
    .split("\n")
    .map((line) => line.trim())
    .filter(Boolean);
  return (
    <div className="basis-full space-y-1 text-xs leading-5 text-muted">
      {lines.map((line, lineIndex) => {
        const heading = line.match(/^#{1,6}\s*(.*)$/);
        const content = heading ? heading[1] : line;
        return (
          <p key={lineIndex} className={heading ? "font-bold text-[#0B7A6B]" : undefined}>
            {renderInline(content)}
          </p>
        );
      })}
    </div>
  );
}

/**
 * 生成的圖片卡：生成完成直接顯示圖片本身，不再有任何按鈕。
 * 點圖片就分享或下載（onShare 由父層接手：系統分享表優先，不支援時下載）。
 * 圖片外觀跟網站卡片一致：白底、2px 墨色邊框、硬陰影、圓角。
 */
export function ArtifactImageCard({
  imageUrl,
  filename,
  title,
  onShare,
}: {
  imageUrl: string;
  filename: string;
  title: string;
  onShare: (imageUrl: string, filename: string) => void;
}) {
  const [failed, setFailed] = useState(false);
  return (
    <button
      type="button"
      onClick={() => onShare(imageUrl, filename)}
      aria-label="點一下圖片可以分享或下載"
      title="點一下圖片可以分享或下載"
      className="focus-ring block w-full cursor-pointer rounded-2xl border-0 bg-transparent p-0 text-left"
    >
      {failed ? (
        <span className="block w-full rounded-2xl border-2 border-[#e2e8f0] bg-white px-4 py-6 text-center text-xs text-muted">
          圖片載入失敗，點一下再試一次
        </span>
      ) : (
        <img
          src={imageUrl}
          alt={title}
          onError={() => setFailed(true)}
          className="w-full rounded-2xl border-2 border-[#1e293b] bg-white object-contain shadow-[0_3px_0_#1e293b]"
        />
      )}
      <span className="mt-1.5 block text-center text-[11px] text-muted">
        點一下圖片可以分享或下載
      </span>
    </button>
  );
}


/** 分頁圖片依序顯示，每張點一下分享或下載，沒有額外按鈕。 */
export function ArtifactImageGallery({
  images,
  onShare,
}: {
  images: Array<{ openUrl: string; filename: string; title: string }>;
  onShare: (imageUrl: string, filename: string) => void;
}) {
  return (
    <div className="space-y-3">
      {images.map((image) => (
        <ArtifactImageCard
          key={image.openUrl}
          imageUrl={image.openUrl}
          filename={image.filename}
          title={image.title}
          onShare={onShare}
        />
      ))}
    </div>
  );
}
