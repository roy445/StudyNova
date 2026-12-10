"use client";
import { useEffect, useState } from "react";
import {
  getFestivalTheme,
  subscribeFestivalTheme,
  type FestivalThemeEventDetail,
} from "@/lib/festival-client";

const DISMISSED_KEY = "sn-festival-banner-dismissed";

/**
 * Slim dismissible festival banner rendered under the AppShell header.
 * Shows only while a festival is active and its theme has a title.
 * Renders nothing when hidden, so it never pushes layout. No animation,
 * so reduced-motion preferences are respected by construction.
 */
export default function FestivalBanner() {
  const [detail, setDetail] = useState<FestivalThemeEventDetail | null>(() => getFestivalTheme());
  const [dismissed, setDismissed] = useState<string | null>(() => {
    try {
      return typeof window === "undefined" ? null : window.sessionStorage.getItem(DISMISSED_KEY);
    } catch {
      return null;
    }
  });

  useEffect(() => subscribeFestivalTheme(setDetail), []);

  if (!detail || !detail.enabled || detail.festival === "default" || !detail.title.trim()) return null;
  const dismissKey = `${detail.festival}::${detail.title}`;
  if (dismissed === dismissKey) return null;

  const dismiss = () => {
    try {
      window.sessionStorage.setItem(DISMISSED_KEY, dismissKey);
    } catch {
      /* storage unavailable: banner simply stays until next load */
    }
    setDismissed(dismissKey);
  };

  return (
    <div className="festival-banner print:hidden" role="status">
      <div className="mx-auto flex max-w-6xl items-center gap-2 px-3 py-2 sm:px-5">
        <span className="min-w-0 flex-1 truncate text-xs font-bold sm:text-sm">
          {detail.title}
          {detail.subtitle ? <span className="festival-banner-subtitle">　{detail.subtitle}</span> : null}
        </span>
        <button
          type="button"
          onClick={dismiss}
          aria-label="關閉節慶橫幅"
          className="focus-ring shrink-0 rounded-lg px-2 py-0.5 text-sm text-muted hover:bg-[#f1f5f9]"
        >
          ✕
        </button>
      </div>
    </div>
  );
}
