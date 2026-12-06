/**
 * Tiny client-side store for the resolved festival theme.
 * ThemeLayer publishes (it already fetches /theme/active); FestivalBanner
 * subscribes — no second fetch, and no race if the banner mounts after the
 * first publish.
 */

import { isFestivalKey, type FestivalKey } from "@/server/festival";

/**
 * 從網址的 query 讀出預覽用的節慶主題（只影響這一次渲染）。
 * 只有在預覽中心 iframe 的網址上才會帶這個參數；一般訪客的網址沒有，
 * 所以不會影響其他人，也不會改到後台存好的設定。
 */
export function previewFestivalFromSearch(search: string): FestivalKey | null {
  try {
    const value = new URLSearchParams(search).get("previewFestival");
    return isFestivalKey(value) ? value : null;
  } catch {
    return null;
  }
}

/** ThemeLayer 抓主題的網址：有預覽參數時走預覽，否則走目前上線的主題。 */
export function themeActiveUrl(search: string): string {
  const festival = previewFestivalFromSearch(search);
  return festival ? `/theme/active?previewFestival=${encodeURIComponent(festival)}` : "/theme/active";
}

export type FestivalThemeEventDetail = {
  festival: string;
  title: string;
  subtitle: string;
  enabled: boolean;
  source: string;
};

let current: FestivalThemeEventDetail | null = null;
const listeners = new Set<(detail: FestivalThemeEventDetail) => void>();

export function publishFestivalTheme(detail: FestivalThemeEventDetail): void {
  current = detail;
  listeners.forEach((fn) => fn(detail));
}

export function getFestivalTheme(): FestivalThemeEventDetail | null {
  return current;
}

export function subscribeFestivalTheme(fn: (detail: FestivalThemeEventDetail) => void): () => void {
  listeners.add(fn);
  return () => {
    listeners.delete(fn);
  };
}
