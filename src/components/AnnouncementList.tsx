"use client";

import Link from "next/link";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { NoviAvatar, Wordmark } from "@/components/brand";
import { useApi } from "@/lib/api";
import {
  announcementCategoryLabel,
  announcementExcerpt,
  announcementImportanceLabel,
  formatAnnouncementDateOnly,
  isImportantAnnouncement,
} from "@/lib/announcement-display";

type Announcement = {
  id: string;
  title: string;
  body: string;
  importance?: string;
  category?: string;
  pinned?: boolean;
  startsAt: string;
  endsAt?: string | null;
};

export default function AnnouncementList({ guest = false }: { guest?: boolean }) {
  const result = useApi<{ announcements: Announcement[] }>("/announcements?summary=1");
  if (result.loading) {
    return (
      <main className="mx-auto w-full max-w-4xl py-2 sm:py-6" aria-busy="true">
        <Card>
          <Skeleton lines={6} />
        </Card>
      </main>
    );
  }
  if (result.error) return <ErrorState message={result.error} onRetry={result.reload} />;
  const announcements = result.data?.announcements ?? [];
  return (
    <main className="mx-auto w-full max-w-4xl space-y-4 pb-28 pt-2 sm:py-6 sm:pb-10">
      <header className="relative flex flex-col items-start gap-3 overflow-hidden rounded-[28px] bg-gradient-to-br from-[#b8f1dd] via-[#e6fff5] to-[#fff3b0] p-5 shadow-[0_10px_28px_rgba(7,59,51,.14)] sm:flex-row sm:items-center sm:gap-4">
        <div className="max-w-[220px] shrink-0 sm:max-w-[240px]"><Wordmark size={28} /></div>
        <div className="min-w-0">
          <p className="inline-block rounded-full bg-[#ff5d8f] px-3 py-1 text-xs font-black text-white shadow">Novi 報報</p>
          <h1 className="mt-2 text-3xl font-black text-[#12332c] sm:text-4xl">公告</h1>
          <p className="mt-2 text-sm text-muted">{guest ? "這裡是公開公告；登入後可以看到全部公告。" : "新功能、使用體驗改善與節慶活動，都會在這裡告訴你。"}</p>
        </div>
        <span className="ml-auto shrink-0 rotate-3" aria-hidden="true"><NoviAvatar size={84} state="happy" /></span>
      </header>

      <div className="space-y-3">
        {announcements.map((item) => {
          const important = isImportantAnnouncement(item);
          const dateLabel = formatAnnouncementDateOnly(item.startsAt);
          const excerpt = announcementExcerpt(item.body);
          return (
            <Link key={item.id} href={`/announcements/${item.id}`} prefetch={false} className="focus-ring block rounded-[24px]">
              <Card
                className={`!rounded-[26px] !border-0 shadow-[0_10px_24px_rgba(7,59,51,.12)] transition hover:-translate-y-1 hover:rotate-0 ${important ? "!bg-[#fff7f9] ring-2 ring-[#ff5d8f]/50" : ""}`}
              >
                <div className="flex flex-wrap items-center gap-2">
                  <Badge tone={important ? "rose" : "teal"}>{announcementImportanceLabel(item)}</Badge>
                  <Badge tone="cyan">{announcementCategoryLabel(item.category)}</Badge>
                  {item.pinned && <span className="rounded-full bg-[#ff5d8f] px-2.5 py-0.5 text-[11px] font-black text-white shadow">📌 置頂</span>}
                  {dateLabel && <span className="ml-auto text-xs text-muted">{dateLabel}</span>}
                </div>
                <h2 className="mt-3 break-words text-xl font-black leading-snug text-[#12332c] [overflow-wrap:anywhere]">{item.title}</h2>
                {excerpt && <p className="mt-3 line-clamp-2 break-words rounded-2xl bg-[#e6fff5] px-4 py-3 text-sm font-semibold leading-6 text-[#334155]">{excerpt}</p>}
                <p className="mt-3 text-sm font-black text-[#0B7A6B]">點我看看 →</p>
              </Card>
            </Link>
          );
        })}
        {result.data && announcements.length === 0 && (
          <EmptyState title="目前沒有公告" hint="新功能發布後會在這裡顯示。" />
        )}
      </div>
    </main>
  );
}
