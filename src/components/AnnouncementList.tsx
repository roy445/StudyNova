"use client";

import Link from "next/link";
import { Badge, Card, EmptyState, ErrorState, Skeleton } from "@/components/ui";
import { Wordmark } from "@/components/brand";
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
  const result = useApi<{ announcements: Announcement[] }>("/announcements");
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
      <header className="glass-soft flex flex-col items-start gap-3 overflow-hidden p-4 sm:flex-row sm:items-center sm:gap-4">
        <div className="max-w-[220px] shrink-0 sm:max-w-[240px]"><Wordmark size={28} /></div>
        <div className="min-w-0">
          <p className="text-xs font-bold tracking-[.2em] text-[#0b6fa4]">ANNOUNCEMENTS</p>
          <h1 className="mt-1 text-2xl font-black sm:text-3xl">公告</h1>
          <p className="mt-2 text-sm text-muted">{guest ? "這裡是公開公告；登入後可以看到全部公告。" : "新功能、使用體驗改善與節慶活動，都會在這裡告訴你。"}</p>
        </div>
      </header>

      <div className="space-y-3">
        {announcements.map((item) => {
          const important = isImportantAnnouncement(item);
          const dateLabel = formatAnnouncementDateOnly(item.startsAt);
          const excerpt = announcementExcerpt(item.body);
          return (
            <Link key={item.id} href={`/announcements/${item.id}`} className="focus-ring block rounded-[24px]">
              <Card
                className={`transition hover:-translate-y-0.5 hover:border-teal-200/50 ${important ? "!border-[#fca5a5] !bg-[#fff7f7]" : ""}`}
              >
                <div className="flex flex-wrap items-center gap-2">
                  <Badge tone={important ? "rose" : "teal"}>{announcementImportanceLabel(item)}</Badge>
                  <Badge tone="cyan">{announcementCategoryLabel(item.category)}</Badge>
                  {item.pinned && <Badge tone="gold">置頂</Badge>}
                  {dateLabel && <span className="ml-auto text-xs text-muted">{dateLabel}</span>}
                </div>
                <h2 className="mt-2 break-words text-lg font-bold leading-snug text-[#1e293b] [overflow-wrap:anywhere]">{item.title}</h2>
                {excerpt && <p className="mt-1 line-clamp-2 break-words text-sm leading-6 text-muted">{excerpt}</p>}
                <p className="mt-3 text-xs font-bold text-[#0b6fa4]">查看完整詳情 →</p>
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
