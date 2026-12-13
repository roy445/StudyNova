"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";

export type MarqueeAnnouncement = { id: string; title: string; body?: string; importance?: string; pinned?: boolean };

/** 公告內文的第一段摘要（單行顯示用）：空白壓成一個空格，最多約 120 字。 */
export function marqueeExcerpt(body: string | undefined): string {
  if (!body) return "";
  const flat = body.replace(/\s+/g, " ").trim();
  if (flat.length <= 120) return flat;
  return `${flat.slice(0, 120).replace(/\s+\S*$/, "")}…`;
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
          className={`mx-2 inline-flex shrink-0 items-center gap-2 whitespace-nowrap rounded-full px-3 py-1 text-sm font-semibold hover:underline ${important ? "bg-[#FDECEC] text-[#991B1B]" : "text-[#1e293b]"}`}
        >
          <span className={`shrink-0 rounded-full px-2 py-0.5 text-[11px] font-extrabold text-white ${important ? "bg-[#DC2626]" : "bg-[#0E9F8A]"}`}>{important ? "重要" : "公告"}</span>
          <span className="whitespace-nowrap">{announcement.title}</span>
          {marqueeExcerpt(announcement.body) ? <span className={`max-w-[52vw] truncate whitespace-nowrap text-xs font-normal ${important ? "text-[#DC2626]" : "text-muted"}`}>{marqueeExcerpt(announcement.body)}</span> : null}
        </Link>
        );
      })}
    </span>
  );
  if (!canLoop) {
    return (
      <div ref={shellRef} className="overflow-hidden whitespace-nowrap" role="marquee" aria-label="最新公告">
        <div className="flex w-max items-center py-3">{renderHalf(false)}</div>
      </div>
    );
  }
  return (
    <div ref={shellRef} className="marquee-shell overflow-hidden whitespace-nowrap" role="marquee" aria-label="最新公告">
      <div className="marquee-track flex w-max items-center py-3" style={{ animationDuration: `${duration}s` }}>
        {renderHalf(false)}
        {renderHalf(true)}
      </div>
    </div>
  );
}
