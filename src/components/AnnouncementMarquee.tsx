"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { announcementExcerpt } from "@/lib/announcement-display";
import { NoviAvatar } from "@/components/brand";

export type MarqueeAnnouncement = { id: string; title: string; body?: string; importance?: string; pinned?: boolean };

/** 公告內文的第一段摘要（單行顯示用）：空白壓成一個空格，最多約 120 字。 */
export function marqueeExcerpt(body: string | undefined): string {
  return announcementExcerpt(body, 120);
}

/**
 * Dashboard announcement marquee (Wei 2026-12-11): the dashboard used to
 * expand announcements one by one down the hero; now they scroll as ONE
 * single line. Reuses the existing .marquee-shell / .marquee-track CSS
 * (globals.css: nova-marquee keyframes, 120s default, pause on hover /
 * focus / touch) — the track is two identical halves so the -50% loop is
 * seamless, and the second half is aria-hidden + unfocusable so screen
 * readers hear each announcement once.
 *
 * Wei 2026-12-11 22:00: each announcement appears ONCE per half-track
 * (no copies to fill the track), plus its real detail text (body excerpt,
 * never invented copy). If the single half is narrower than the viewport
 * the seamless loop cannot be made, so it renders as a static single line
 * with no repeats at all. Duration scales with the text so short lists
 * don't crawl: at least 20s. Reduced motion is handled by the global
 * kill-switch in globals.css (animation collapses to a static line
 * showing the first announcements).
 */
export default function AnnouncementMarquee({ announcements }: { announcements: MarqueeAnnouncement[] }) {
  const shellRef = useRef<HTMLDivElement>(null);
  const halfRef = useRef<HTMLSpanElement>(null);
  const [canLoop, setCanLoop] = useState(true);
  useEffect(() => {
    const measure = () => {
      const shell = shellRef.current;
      const half = halfRef.current;
      if (!shell || !half) return;
      setCanLoop(half.scrollWidth > shell.clientWidth);
    };
    measure();
    window.addEventListener("resize", measure);
    return () => window.removeEventListener("resize", measure);
  }, [announcements]);
  if (!announcements.length) return null;
  const half = announcements;
  const chars = half.reduce((sum, item) => sum + item.title.length + marqueeExcerpt(item.body).length, 0);
  const duration = Math.max(20, Math.min(90, Math.round(chars * 0.35)));
  const renderHalf = (hidden: boolean) => (
    <span ref={hidden ? undefined : halfRef} aria-hidden={hidden || undefined} className="flex shrink-0 items-center">
      {half.map((announcement) => {
        // Wei 2026-12-13: important announcements (pinned, or high/critical
        // importance) turn the whole item red — same red as the old static
        // rows (#FDECEC / #DC2626 / #991B1B), now inside the marquee.
        const important = announcement.pinned || announcement.importance === "high" || announcement.importance === "critical";
        return (
        <Link
          key={announcement.id}
          href={`/announcements/${announcement.id}`}
          tabIndex={hidden ? -1 : undefined}
          className={`focus-ring mx-2 inline-flex min-h-10 shrink-0 -rotate-1 items-center gap-2 whitespace-nowrap rounded-2xl px-3 py-1.5 text-sm font-extrabold shadow-[0_4px_14px_rgba(7,59,51,.16)] transition hover:rotate-0 hover:underline ${important ? "bg-[#FDECEC] text-[#991B1B] ring-2 ring-[#ff5d8f]" : "bg-white text-[#1e293b]"}`}
        >
          <span className={`shrink-0 rounded-full px-2 py-0.5 text-[11px] font-extrabold text-white ${important ? "bg-[#DC2626]" : "bg-[#0E9F8A]"}`}>{important ? "重要" : "公告"}</span>
          <span className="whitespace-nowrap">{announcement.title}</span>
          {marqueeExcerpt(announcement.body) ? <span className={`max-w-[52vw] truncate whitespace-nowrap text-xs font-normal ${important ? "text-[#DC2626]" : "text-muted"}`}>{marqueeExcerpt(announcement.body)}</span> : null}
        </Link>
        );
      })}
    </span>
  );
  const banner = (children: React.ReactNode) => (
    <div className="relative flex items-center gap-1 overflow-hidden rounded-[24px] bg-gradient-to-br from-[#b8f1dd] via-[#e6fff5] to-[#fff3b0] px-2 py-1 shadow-[0_8px_24px_rgba(7,59,51,.12)]">
      <span className="pointer-events-none absolute -right-3 -top-5 size-16 rounded-full bg-white/40" aria-hidden="true" />
      <span className="relative z-10 shrink-0 -rotate-3" aria-hidden="true"><NoviAvatar size={46} state="happy" /></span>
      <span className="relative z-10 hidden shrink-0 rounded-full bg-[#ff5d8f] px-2.5 py-1 text-[11px] font-black text-white shadow sm:inline-block">Novi 報報</span>
      {children}
    </div>
  );
  if (!canLoop) {
    return banner(
      <div ref={shellRef} className="min-w-0 flex-1 overflow-hidden whitespace-nowrap" role="marquee" aria-label="最新公告">
        <div className="flex w-max items-center py-2.5">{renderHalf(false)}</div>
      </div>,
    );
  }
  return banner(
    <div ref={shellRef} className="marquee-shell min-w-0 flex-1 overflow-hidden whitespace-nowrap" role="marquee" aria-label="最新公告">
      <div className="marquee-track flex w-max items-center py-2.5" style={{ animationDuration: `${duration}s` }}>
        {renderHalf(false)}
        {renderHalf(true)}
      </div>
    </div>,
  );
}
