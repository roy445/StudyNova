import Link from "next/link";

export type MarqueeAnnouncement = { id: string; title: string };

/**
 * Dashboard announcement marquee (Wei 2026-12-11): the dashboard used to
 * expand announcements one by one down the hero; now they scroll as ONE
 * single line. Reuses the existing .marquee-shell / .marquee-track CSS
 * (globals.css: nova-marquee keyframes, 120s default, pause on hover /
 * focus / touch) — the track is two identical halves so the -50% loop is
 * seamless, and the second half is aria-hidden + unfocusable so screen
 * readers hear each announcement once. Duration scales with the text so
 * short lists don't crawl: at least 20s. Reduced motion is handled by the
 * global kill-switch in globals.css (animation collapses to a static line
 * showing the first announcements).
 */
export default function AnnouncementMarquee({ announcements }: { announcements: MarqueeAnnouncement[] }) {
  if (!announcements.length) return null;
  // Repeat each half enough times that one half is always wider than the
  // viewport — otherwise the -50% loop shows a gap on wide screens.
  const copiesPerHalf = announcements.length === 1 ? 4 : 3;
  const half: MarqueeAnnouncement[] = [];
  for (let i = 0; i < copiesPerHalf; i += 1) half.push(...announcements);
  const chars = half.reduce((sum, item) => sum + item.title.length, 0);
  const duration = Math.max(20, Math.min(90, Math.round(chars * 0.35)));
  const renderHalf = (hidden: boolean) => (
    <span aria-hidden={hidden || undefined} className="flex shrink-0 items-center">
      {half.map((announcement, index) => (
        <Link
          key={`${announcement.id}-${index}`}
          href={`/announcements/${announcement.id}`}
          tabIndex={hidden ? -1 : undefined}
          className="mx-4 inline-flex shrink-0 items-center gap-2 whitespace-nowrap text-sm font-semibold text-[#1e293b] hover:underline"
        >
          <span className="shrink-0 rounded-full bg-[#E3F3FB] px-2 py-0.5 text-[11px] font-extrabold text-[#0b6fa4]">公告</span>
          <span className="whitespace-nowrap">{announcement.title}</span>
        </Link>
      ))}
    </span>
  );
  return (
    <div className="marquee-shell overflow-hidden whitespace-nowrap border-t border-[#e2e8f0]" role="marquee" aria-label="最新公告">
      <div className="marquee-track flex w-max items-center py-3" style={{ animationDuration: `${duration}s` }}>
        {renderHalf(false)}
        {renderHalf(true)}
      </div>
    </div>
  );
}
