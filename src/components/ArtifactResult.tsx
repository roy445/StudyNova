"use client";

import { useState } from "react";
import { shouldShowArtifactPreview } from "@/lib/novi-output-intent";

/**
 * AI 產物（手寫筆記／心智圖／PDF）的結果顯示。
 * Wei 2026-12-15：生成完成直接顯示圖片；點圖片先開預覽，
 * 不要直接跳分享；預覽裡「下載」真的下載、「分享」才開分享表，兩個分開。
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
    // Wei 2026-12-15: no "前往學習中心預覽" card/link — the result is
    // previewed inline in the chat; old payloads' studyCenterUrl is ignored.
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
 * 生成的圖片卡：點圖片開全屏預覽（Wei 2026-12-15），不直接分享。
 * 預覽上方工具列就有下載／分享（手機不用滑到底、不用被底部導覽擋）；
 * 下載真的存檔、不跳分享表；分享才開系統分享。Esc 或點背景關閉。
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
  const [previewOpen, setPreviewOpen] = useState(false);
  const [downloading, setDownloading] = useState(false);
  /** 真下載：抓檔案存下來，絕不呼叫 navigator.share（Wei 2026-12-15 23:29）。 */
  async function downloadImage() {
    if (downloading) return;
    setDownloading(true);
    try {
      const response = await fetch(imageUrl, { credentials: "same-origin" });
      if (!response.ok) throw new Error("download failed");
      const blob = await response.blob();
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = filename;
      document.body.appendChild(link);
      link.click();
      link.remove();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch {
      // 抓不到檔案時退回直接開圖，讓學生長按存圖，不跳分享表。
      window.open(imageUrl, "_blank", "noreferrer");
    } finally {
      setDownloading(false);
    }
  }
  return (
    <>
      <button
        type="button"
        onClick={() => setPreviewOpen(true)}
        aria-label="點一下圖片預覽"
        title="點一下圖片預覽"
        className="focus-ring block w-full cursor-pointer rounded-2xl border-0 bg-transparent p-0 text-left"
      >
        {failed ? (
          <span className="block w-full rounded-2xl border-2 border-[#e2e8f0] bg-white px-4 py-6 text-center text-xs text-muted">
            圖片載入失敗，點一下預覽再試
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
          點一下圖片預覽
        </span>
      </button>
      {previewOpen && (
        <div
          role="dialog"
          aria-modal="true"
          aria-label={`${title} 預覽`}
          className="fixed inset-0 z-[90] flex flex-col bg-black/80 p-3"
          onClick={() => setPreviewOpen(false)}
          onKeyDown={(e) => { if (e.key === "Escape") setPreviewOpen(false); }}
        >
          <div className="mx-auto w-full max-w-3xl pb-2 text-white" onClick={(e) => e.stopPropagation()}>
            <div className="flex items-center justify-between gap-2">
              <p className="min-w-0 truncate text-sm font-bold">{title}</p>
              <button type="button" autoFocus onClick={() => setPreviewOpen(false)} aria-label="關閉預覽" className="min-h-10 min-w-10 shrink-0 rounded-full bg-white/15 text-xl leading-none">×</button>
            </div>
            {/* 工具列在預覽上方：一進來就看得到，不用滑到底、不被底部導覽擋。 */}
            <div className="mt-2 flex flex-wrap gap-2">
              <button type="button" disabled={downloading} onClick={() => void downloadImage()} className="min-h-11 flex-1 rounded-full bg-[#0E9F8A] px-5 text-sm font-bold text-white disabled:opacity-60">{downloading ? "下載中…" : "⬇ 下載"}</button>
              <button type="button" onClick={() => onShare(imageUrl, filename)} className="min-h-11 flex-1 rounded-full bg-white px-5 text-sm font-bold text-[#0B7A6B]">分享</button>
              <a href={imageUrl} target="_blank" rel="noreferrer" className="flex min-h-11 items-center rounded-full bg-white/15 px-4 text-sm font-bold text-white">開新分頁</a>
            </div>
          </div>
          <div className="min-h-0 flex-1 overflow-auto pb-[env(safe-area-inset-bottom)]" onClick={(e) => e.stopPropagation()}>
            <img src={imageUrl} alt={title} className="mx-auto max-w-full rounded-2xl bg-white object-contain" />
          </div>
        </div>
      )}
    </>
  );
}

/** 分頁圖片依序顯示，每張點一下先預覽。 */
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

/** 同意卡上的風格快選（可選）：不選就用提示詞風格或預設，不另外問。 */
export const ARTIFACT_STYLE_CHIPS = ["預設", "手寫", "塗鴉", "極簡", "粉彩", "可愛", "深色", "霓虹", "復古", "森系", "海洋", "星空", "漫畫", "水彩", "黑板", "雜誌", "高級", "運動"] as const;
export function ArtifactStyleChips({ value, onChange }: { value: string | null; onChange: (style: string | null) => void }) {
  return (
    <span className="mt-2 flex flex-wrap items-center gap-1.5">
      <span className="text-[11px] font-bold text-[#0B7A6B]">風格（可自調）</span>
      {ARTIFACT_STYLE_CHIPS.map((chip) => {
        const selected = chip === "預設" ? value === null : value === chip;
        return (
          <button key={chip} type="button" aria-pressed={selected} onClick={() => onChange(chip === "預設" ? null : chip)}
            className={`min-h-8 rounded-full border px-3 text-xs font-bold ${selected ? "border-[#0E9F8A] bg-[#0E9F8A] text-white" : "border-[#0E9F8A]/40 bg-white text-[#0B7A6B]"}`}>
            {chip}
          </button>
        );
      })}
    </span>
  );
}
