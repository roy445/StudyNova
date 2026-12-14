"use client";

import Link from "next/link";
import { useState } from "react";
import { Badge, Card, ErrorState, Skeleton, useToast } from "@/components/ui";
import { Wordmark } from "@/components/brand";
import { useApi } from "@/lib/api";
import {
  announcementCategoryLabel,
  announcementImportanceLabel,
  announcementTypeLabel,
  formatAnnouncementDate,
  isImportantAnnouncement,
  linkifyAnnouncementBody,
  resolveAnnouncementCta,
  safeAnnouncementImage,
} from "@/lib/announcement-display";

export type AnnouncementDetailItem = {
  id: string;
  title: string;
  body: string;
  link?: string;
  ctaLabel?: string;
  ctaUrl?: string;
  importance?: string;
  category?: string;
  announcementType?: string;
  tags?: string[];
  image?: string;
  pinned?: boolean;
  startsAt: string;
  endsAt?: string | null;
};

function BodyParagraph({ text }: { text: string }) {
  const toast = useToast();
  return (
    <p className="whitespace-pre-wrap break-words text-[15px] leading-8 text-slate-700 [overflow-wrap:anywhere]">
      {linkifyAnnouncementBody(text).map((segment, index) =>
        segment.kind === "url" ? (
          <span key={index} className="inline-flex max-w-full flex-wrap items-center gap-1 align-baseline">
            <a
              href={segment.href}
              target="_blank"
              rel="noopener noreferrer"
              className="focus-ring break-all font-semibold text-[#0b6fa4] underline decoration-[#7cc7e8] underline-offset-2 hover:text-[#0b7a6b]"
            >
              {segment.text}
            </a>
            <button
              type="button"
              aria-label={`複製連結 ${segment.text}`}
              title="複製連結"
              className="focus-ring shrink-0 rounded-full border border-[#cbd5e1] bg-white px-2 py-0.5 text-[11px] font-bold text-[#64748b] hover:border-[#0e9f8a] hover:text-[#0b7a6b]"
              onClick={async () => {
                try {
                  await navigator.clipboard.writeText(segment.href);
                  toast.push("success", "連結已複製");
                } catch {
                  toast.push("error", "複製失敗，請長按連結複製");
                }
              }}
            >
              複製
            </button>
          </span>
        ) : (
          <span key={index}>{segment.text}</span>
        ),
      )}
    </p>
  );
}

/**
 * 公告詳細（登入與訪客共用）。
 * 訪客只看得到 showHome=true 的公告（API 已把關）；guest 只影響返回連結
 * 與底部署名，不影響內容本身。
 */
export default function AnnouncementDetail({ id, guest = false }: { id: string; guest?: boolean }) {
  const toast = useToast();
  const [imageBroken, setImageBroken] = useState(false);
  const result = useApi<{ announcement: AnnouncementDetailItem }>(id ? `/announcements/${encodeURIComponent(id)}` : null, [id]);

  const backHref = guest ? "/" : "/announcements";
  const backLabel = guest ? "← 回首頁" : "← 回公告列表";

  if (result.loading) {
    return (
      <main className="mx-auto w-full max-w-3xl py-2 sm:py-6" aria-busy="true">
        <Card>
          <Skeleton lines={6} />
        </Card>
      </main>
    );
  }
  if (result.error || !result.data) {
    const notFound = result.errorCode === "SN-SYS-9903" || /找不到/.test(result.error ?? "");
    return (
      <main className="mx-auto w-full max-w-3xl space-y-4 py-2 sm:py-6">
        <Link href={backHref} className="focus-ring inline-flex min-h-11 items-center rounded-lg text-sm font-bold text-[#0b6fa4] hover:underline">
          {backLabel}
        </Link>
        <ErrorState
          message={notFound ? "找不到這則公告，可能已結束，或需要登入後才能查看。" : result.error ?? "公告載入失敗"}
          onRetry={notFound ? undefined : result.reload}
        />
        {guest && notFound && (
          <p className="text-center text-sm text-muted">
            已經有帳號了？{" "}
            <Link href={`/login?next=${encodeURIComponent(`/announcements/${id}`)}`} className="focus-ring rounded font-bold text-[#0b6fa4] underline">
              登入後查看
            </Link>
          </p>
        )}
      </main>
    );
  }

  const item = result.data.announcement;
  const important = isImportantAnnouncement(item);
  const cta = resolveAnnouncementCta(item);
  const image = safeAnnouncementImage(item.image);
  const tags = [...new Set((item.tags ?? []).map((tag) => tag.trim()).filter(Boolean))];
  const paragraphs = (item.body ?? "").split(/\n{2,}/).map((part) => part.trim()).filter(Boolean);
  const startsLabel = formatAnnouncementDate(item.startsAt);
  const endsLabel = formatAnnouncementDate(item.endsAt);

  async function shareAnnouncement() {
    const url = window.location.href;
    try {
      if (navigator.share) {
        await navigator.share({ title: item.title, url });
        return;
      }
      await navigator.clipboard.writeText(url);
      toast.push("success", "公告連結已複製");
    } catch (error) {
      if ((error as { name?: string })?.name === "AbortError") return;
      toast.push("error", "分享失敗，請複製網址列連結");
    }
  }

  return (
    <main className="mx-auto w-full max-w-3xl space-y-4 pb-28 pt-2 sm:py-6 sm:pb-10">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <Link href={backHref} className="focus-ring inline-flex min-h-11 items-center rounded-lg text-sm font-bold text-[#0b6fa4] hover:underline">
          {backLabel}
        </Link>
        <button
          type="button"
          onClick={() => void shareAnnouncement()}
          className="focus-ring inline-flex min-h-11 items-center rounded-full border border-[#cbd5e1] bg-white px-4 text-sm font-bold text-[#475569] hover:border-[#0e9f8a] hover:text-[#0b7a6b]"
        >
          分享這則公告
        </button>
      </div>

      <Card className="overflow-hidden !p-0">
        {image && !imageBroken && (
          // eslint-disable-next-line @next/next/no-img-element -- 公告圖片是後台填的任意網址，無法用 next/image 最佳化
          <img
            src={image}
            alt={item.title}
            className="max-h-80 w-full bg-[#f4faf9] object-contain"
            loading="lazy"
            onError={() => setImageBroken(true)}
          />
        )}
        <div className="p-5 sm:p-8">
          <div className="mb-5 flex flex-wrap items-center gap-3">
            <div className="max-w-[200px] shrink"><Wordmark size={26} /></div>
            <span className="text-xs font-bold tracking-[.18em] text-[#0b6fa4]">{announcementTypeLabel(item.announcementType)}</span>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <Badge tone={important ? "rose" : "teal"}>{announcementImportanceLabel(item)}</Badge>
            <Badge tone="cyan">{announcementCategoryLabel(item.category)}</Badge>
            {item.pinned && <Badge tone="gold">置頂</Badge>}
          </div>

          <h1 className="mt-3 break-words text-[26px] font-black leading-snug text-[#1e293b] [overflow-wrap:anywhere] sm:text-4xl sm:leading-tight">
            {item.title}
          </h1>

          {(startsLabel || endsLabel) && (
            <p className="mt-2 text-xs leading-5 text-muted">
              {startsLabel && <>發布時間：{startsLabel}</>}
              {endsLabel && <span className="ml-2">顯示至：{endsLabel}</span>}
            </p>
          )}

          <div className="mt-6 space-y-4">
            {paragraphs.length > 0 ? (
              paragraphs.map((paragraph, index) => <BodyParagraph key={index} text={paragraph} />)
            ) : (
              <p className="text-[15px] leading-8 text-slate-700">這則公告沒有內文。</p>
            )}
          </div>

          {tags.length > 0 && (
            <div className="mt-6 flex flex-wrap gap-2">
              {tags.map((tag) => (
                <span key={tag} className="rounded-full bg-[#d9f2ee] px-3 py-1 text-xs font-semibold text-[#0b6fa4]">
                  #{tag}
                </span>
              ))}
            </div>
          )}

          {cta &&
            (cta.external ? (
              <a
                href={cta.href}
                target="_blank"
                rel="noopener noreferrer"
                className="focus-ring mt-8 inline-flex min-h-12 items-center justify-center rounded-full bg-[#0e9f8a] px-6 text-[15px] font-extrabold text-white shadow-[0_3px_0_#0b3d36] transition hover:bg-[#0b7a6b]"
              >
                {cta.label} ↗
              </a>
            ) : (
              <Link
                href={guest && cta.href.startsWith("/") && cta.href !== "/" && !cta.href.startsWith("/faq") ? `/login?next=${encodeURIComponent(cta.href)}` : cta.href}
                className="focus-ring mt-8 inline-flex min-h-12 items-center justify-center rounded-full bg-[#0e9f8a] px-6 text-[15px] font-extrabold text-white shadow-[0_3px_0_#0b3d36] transition hover:bg-[#0b7a6b]"
              >
                {cta.label}
              </Link>
            ))}
        </div>
      </Card>

      {!guest && (
        <p className="text-center">
          <Link href="/announcements" className="focus-ring inline-flex min-h-11 items-center rounded-lg text-sm font-bold text-[#0b6fa4] hover:underline">
            查看全部公告 →
          </Link>
        </p>
      )}
    </main>
  );
}
