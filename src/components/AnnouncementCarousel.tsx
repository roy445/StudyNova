"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { announcementExcerpt, formatAnnouncementDateOnly, isImportantAnnouncement } from "@/lib/announcement-display";
import { NoviAvatar } from "@/components/brand";
import {
  CAROUSEL_ROTATE_MS,
  clampCarouselIndex,
  nextCarouselIndex,
  prevCarouselIndex,
  shouldAutoRotateCarousel,
  swipeCarouselDirection,
} from "@/lib/carousel";

export type HomeAnnouncementItem = {
  id: string;
  title: string;
  body: string;
  startsAt: string;
  pinned: boolean;
  importance?: string;
};

/**
 * Compact one-at-a-time carousel for announcements — the public homepage
 * and the logged-in dashboard share this one component (公告 = 這個輪播).
 * One slide is visible, so the section takes far less vertical space than
 * the old four-item list. Auto-rotates every ~5s; arrows + dots navigate;
 * hovering, focusing or touching pauses rotation; swiping changes slides.
 * With one announcement it is a static card; with none the parent renders
 * nothing at all. Reduced motion disables auto-rotation (manual only).
 * Slides link straight to /announcements/:id: home announcements are
 * showHome=true, so guests can read the detail without logging in
 * (the API enforces showHome/audience). directLinks=false is kept only
 * for callers that explicitly want the login detour.
 */
export default function AnnouncementCarousel({ items, directLinks = true }: { items: HomeAnnouncementItem[]; directLinks?: boolean }) {
  const [index, setIndex] = useState(0);
  const [paused, setPaused] = useState(false);
  const [reducedMotion, setReducedMotion] = useState(false);
  const touchStart = useRef<{ x: number; y: number } | null>(null);

  const total = items.length;
  // The list loads async and can shrink; safeIndex clamps for rendering,
  // and next/prev wrap with modulo, so a stale index is harmless.
  const safeIndex = clampCarouselIndex(index, total);
  const active = total > 0 ? items[safeIndex] : null;

  useEffect(() => {
    const query = window.matchMedia("(prefers-reduced-motion: reduce)");
    const apply = () => setReducedMotion(query.matches);
    apply();
    query.addEventListener("change", apply);
    return () => query.removeEventListener("change", apply);
  }, []);

  const autoRotate = shouldAutoRotateCarousel({
    count: total,
    paused,
    prefersReducedMotion: reducedMotion,
  });

  // The timer restarts whenever the slide changes, so manual navigation
  // always leaves a full rotation interval on the new slide.
  useEffect(() => {
    if (!autoRotate) return;
    const timer = window.setInterval(() => {
      setIndex((current) => nextCarouselIndex(current, total));
    }, CAROUSEL_ROTATE_MS);
    return () => window.clearInterval(timer);
  }, [autoRotate, total, safeIndex]);

  if (!active) return null;
  const showControls = total > 1;

  const handleBlur = (event: React.FocusEvent) => {
    // Only resume when focus actually leaves the carousel, not when it
    // moves between the dots and the arrows inside it.
    if (!event.currentTarget.contains(event.relatedTarget as Node | null)) setPaused(false);
  };

  const handleTouchStart = (event: React.TouchEvent) => {
    const touch = event.touches[0];
    touchStart.current = { x: touch.clientX, y: touch.clientY };
    setPaused(true);
  };

  const handleTouchEnd = (event: React.TouchEvent) => {
    const start = touchStart.current;
    touchStart.current = null;
    setPaused(false);
    if (!start) return;
    const touch = event.changedTouches[0];
    const direction = swipeCarouselDirection(touch.clientX - start.x, touch.clientY - start.y);
    if (direction === "next") setIndex((current) => nextCarouselIndex(current, total));
    if (direction === "prev") setIndex((current) => prevCarouselIndex(current, total));
  };

  return (
    <div
      className="landing-carousel"
      role="region"
      aria-roledescription="carousel"
      aria-label="最新公告輪播"
      onMouseEnter={() => setPaused(true)}
      onMouseLeave={() => setPaused(false)}
      onFocus={() => setPaused(true)}
      onBlur={handleBlur}
      onTouchStart={handleTouchStart}
      onTouchEnd={handleTouchEnd}
    >
      <style>{`
        @keyframes announcement-slide-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: translateY(0); } }
        .announcement-slide { animation: announcement-slide-in 450ms cubic-bezier(0.23, 1, 0.32, 1); }
        @media (prefers-reduced-motion: reduce) { .announcement-slide { animation: none; } }
      `}</style>
      <div className="landing-carousel-viewport" aria-live="off">
        <Link
          key={active.id}
          href={directLinks ? `/announcements/${active.id}` : `/login?next=${encodeURIComponent(`/announcements/${active.id}`)}`}
          className="announcement-slide focus-ring relative block overflow-hidden rounded-[26px] bg-gradient-to-br from-[#b8f1dd] via-[#e6fff5] to-[#fff3b0] p-4 shadow-[0_10px_28px_rgba(7,59,51,.16)] transition hover:-translate-y-0.5 sm:p-5"
          role="group"
          aria-roledescription="slide"
          aria-label={`第 ${safeIndex + 1} 則公告，共 ${total} 則`}
        >
          <span className="pointer-events-none absolute -right-4 -top-6 size-24 rounded-full bg-white/40" aria-hidden="true" />
          <div className="relative flex items-start gap-3">
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-2">
                {active.pinned && <span className="rounded-full bg-[#ff5d8f] px-2.5 py-0.5 text-[11px] font-black text-white shadow">📌 置頂</span>}
                {safeIndex === 0 && <span className="rounded-full bg-white px-2.5 py-0.5 text-[11px] font-black text-[#0B7A6B] shadow">最新</span>}
                {isImportantAnnouncement(active) && <span className="rounded-full bg-[#DC2626] px-2.5 py-0.5 text-[11px] font-black text-white shadow">重要</span>}
                <span className="text-[11px] font-bold text-[#47635c]">{formatAnnouncementDateOnly(active.startsAt)}</span>
              </div>
              <p className="mt-2 text-xs font-black tracking-wide text-[#0B7A6B]">Novi 報報</p>
              <h3 className="mt-0.5 break-words text-xl font-black leading-snug text-[#12332c] [overflow-wrap:anywhere]">{active.title}</h3>
            </div>
            <span className="shrink-0 rotate-3" aria-hidden="true"><NoviAvatar size={72} state="happy" /></span>
          </div>
          {announcementExcerpt(active.body) && (
            <p className="relative mt-3 line-clamp-2 -rotate-1 break-words rounded-2xl bg-white px-4 py-2.5 text-sm font-bold leading-6 text-[#334155] shadow-[0_6px_16px_rgba(7,59,51,.14)]">{announcementExcerpt(active.body)} <span className="text-[#0B7A6B]">點我看看 →</span></p>
          )}
        </Link>
      </div>
      {showControls && (
        <div className="mt-3 flex items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => setIndex((current) => prevCarouselIndex(current, total))}
            className="focus-ring grid size-9 shrink-0 place-items-center rounded-full border border-[#e2e8f0] bg-white text-lg leading-none text-[#64748b] transition hover:border-[#0E9F8A] hover:text-[#0B7A6B]"
            aria-label="上一則公告"
          >
            ‹
          </button>
          <div className="flex items-center gap-2" aria-label="選擇公告">
            {items.map((item, i) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setIndex(i)}
                className={`h-2.5 rounded-full transition ${i === safeIndex ? "w-7 bg-[#ff5d8f]" : "w-2.5 bg-[#b8d8cf] hover:bg-[#0E9F8A]"}`}
                aria-label={`第 ${i + 1} 則公告：${item.title}`}
                aria-current={i === safeIndex ? true : undefined}
              />
            ))}
          </div>
          <button
            type="button"
            onClick={() => setIndex((current) => nextCarouselIndex(current, total))}
            className="focus-ring grid size-9 shrink-0 place-items-center rounded-full border border-[#e2e8f0] bg-white text-lg leading-none text-[#64748b] transition hover:border-[#0E9F8A] hover:text-[#0B7A6B]"
            aria-label="下一則公告"
          >
            ›
          </button>
        </div>
      )}
    </div>
  );
}
