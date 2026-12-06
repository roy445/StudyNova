"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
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
};

/**
 * Compact one-at-a-time carousel for announcements — the public homepage
 * and the logged-in dashboard share this one component (公告 = 這個輪播).
 * One slide is visible, so the section takes far less vertical space than
 * the old four-item list. Auto-rotates every ~5s; arrows + dots navigate;
 * hovering, focusing or touching pauses rotation; swiping changes slides.
 * With one announcement it is a static card; with none the parent renders
 * nothing at all. Reduced motion disables auto-rotation (manual only).
 * Slides link through login on the visitor page (directLinks=false); on the
 * dashboard the user is already logged in, so directLinks=true links
 * straight to /announcements/:id.
 */
export default function AnnouncementCarousel({ items, directLinks = false }: { items: HomeAnnouncementItem[]; directLinks?: boolean }) {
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
      <div className="landing-carousel-viewport" aria-live="off">
        <Link
          key={active.id}
          href={directLinks ? `/announcements/${active.id}` : `/login?next=${encodeURIComponent(`/announcements/${active.id}`)}`}
          className="landing-carousel-slide focus-ring"
          role="group"
          aria-roledescription="slide"
          aria-label={`第 ${safeIndex + 1} 則公告，共 ${total} 則`}
        >
          <div className="flex flex-wrap items-center gap-2">
            {active.pinned && <span className="rounded-full bg-[#37d3ff]/15 px-2 py-0.5 text-[11px] font-bold text-[#7dd3fc]">置頂</span>}
            <span className="text-[11px] text-[#8197b1]">{new Date(active.startsAt).toLocaleDateString("zh-TW")}</span>
          </div>
          <h3 className="mt-2 text-base font-bold text-[#edf5ff]">{active.title}</h3>
          <p className="mt-1 line-clamp-2 text-sm leading-6 text-[#8197b1]">{active.body}</p>
          <p className="mt-2 text-xs font-bold text-[#7dd3fc]">查看完整詳情 →</p>
        </Link>
      </div>
      {showControls && (
        <div className="landing-carousel-controls">
          <button
            type="button"
            onClick={() => setIndex((current) => prevCarouselIndex(current, total))}
            className="landing-carousel-arrow focus-ring"
            aria-label="上一則公告"
          >
            ‹
          </button>
          <div className="landing-carousel-dots" aria-label="選擇公告">
            {items.map((item, i) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setIndex(i)}
                className={`landing-carousel-dot${i === safeIndex ? " landing-carousel-dot-active" : ""}`}
                aria-label={`第 ${i + 1} 則公告：${item.title}`}
                aria-current={i === safeIndex ? true : undefined}
              />
            ))}
          </div>
          <button
            type="button"
            onClick={() => setIndex((current) => nextCarouselIndex(current, total))}
            className="landing-carousel-arrow focus-ring"
            aria-label="下一則公告"
          >
            ›
          </button>
        </div>
      )}
    </div>
  );
}
