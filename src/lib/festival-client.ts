/**
 * Tiny client-side store for the resolved festival theme.
 * ThemeLayer publishes (it already fetches /theme/active); FestivalBanner
 * subscribes — no second fetch, and no race if the banner mounts after the
 * first publish.
 */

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
