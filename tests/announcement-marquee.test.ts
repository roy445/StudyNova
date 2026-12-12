import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const marquee = read("src/components/AnnouncementMarquee.tsx");
const dashboard = read("src/app/(app)/dashboard/page.tsx");
const css = read("src/app/globals.css");
const landing = read("src/app/LandingPageClient.tsx");

describe("Dashboard announcements: one-line marquee, not one-by-one expansion (Wei 2026-12-11)", () => {
  it("dashboard renders the marquee with the same top announcements", () => {
    expect(dashboard).toContain("<AnnouncementMarquee announcements={topAnnouncements} />");
    expect(dashboard).toContain("AnnouncementMarquee");
    // The old expanding list is gone.
    expect(dashboard).not.toContain("divide-y divide-[#e2e8f0]");
    expect(dashboard).not.toContain("hover:bg-[#F4FAF9]");
  });

  it("marquee is a single line that scrolls and pauses on hover/focus", () => {
    expect(marquee).toContain("marquee-shell");
    expect(marquee).toContain("marquee-track");
    expect(marquee).toContain("overflow-hidden");
    expect(marquee).toContain("whitespace-nowrap");
    expect(marquee).toContain("w-max");
    expect(marquee).toContain('role="marquee"');
    expect(marquee).toContain("animationDuration");
  });

  it("marquee loops seamlessly with a hidden duplicate half (no double reading)", () => {
    expect(marquee).toContain("aria-hidden={hidden || undefined}");
    expect(marquee).toContain("tabIndex={hidden ? -1 : undefined}");
  });

  it("marquee CSS reuses the existing nova-marquee loop with pause + reduced-motion", () => {
    expect(css).toContain("@keyframes nova-marquee");
    expect(css).toContain("transform: translateX(-50%)");
    expect(css).toContain(".marquee-shell:hover .marquee-track");
    expect(css).toContain("animation-play-state: paused");
    // Global reduced-motion kill-switch covers the marquee too.
    expect(css).toContain("@media (prefers-reduced-motion: reduce)");
  });

  it("landing page carousel and announcements list page are untouched", () => {
    expect(landing).toContain("AnnouncementCarousel");
    expect(marquee).not.toContain("AnnouncementCarousel");
  });

  it("each announcement appears once per half-track, with its real detail text (Wei 2026-12-11 22:00)", () => {
    expect(marquee).not.toContain("copiesPerHalf");
    expect(marquee).toContain("body?: string");
    expect(marquee).toContain("marqueeExcerpt");
    // One copy per half: the half is the list itself, no repetition fill.
    expect(marquee).toContain("const half = announcements;");
    expect(marquee).toContain("key={announcement.id}");
  });

  it("falls back to a static single line when the track is narrower than the viewport", () => {
    expect(marquee).toContain("canLoop");
    expect(marquee).toContain("if (!canLoop)");
    expect(marquee).toContain('addEventListener("resize"');
  });

  it("dashboard shows up to 4 top announcements in the marquee", () => {
    expect(dashboard).toContain("slice(0, 4)");
  });
});
