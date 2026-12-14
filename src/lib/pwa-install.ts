export type PwaInstallState = "standalone" | "installed" | "not-installed" | "unsupported" | "unknown";

type RelatedApplication = { platform?: string; url?: string; id?: string };
type NavigatorWithRelatedApps = Navigator & {
  standalone?: boolean;
  getInstalledRelatedApps?: () => Promise<RelatedApplication[]>;
};

export function resolvePwaInstallState(input: {
  standalone: boolean;
  relatedAppsSupported: boolean;
  relatedApps?: RelatedApplication[] | null;
}): PwaInstallState {
  if (input.standalone) return "standalone";
  if (!input.relatedAppsSupported) return "unsupported";
  if (!input.relatedApps) return "unknown";
  return input.relatedApps.some((app) => app.platform === "webapp") ? "installed" : "not-installed";
}

export function isStandaloneDisplay(win: Window = window): boolean {
  const nav = win.navigator as NavigatorWithRelatedApps;
  return win.matchMedia("(display-mode: standalone)").matches
    || win.matchMedia("(display-mode: fullscreen)").matches
    || win.matchMedia("(display-mode: minimal-ui)").matches
    || nav.standalone === true;
}

/**
 * Chromium-only installed-PWA detection. Safari/iOS and Firefox do not expose
 * getInstalledRelatedApps(), so callers must treat "unsupported" as unknown,
 * never as proof that StudyNova is not on the home screen.
 */
export async function detectPwaInstallState(win: Window = window): Promise<PwaInstallState> {
  const standalone = isStandaloneDisplay(win);
  const nav = win.navigator as NavigatorWithRelatedApps;
  if (standalone) return "standalone";
  if (typeof nav.getInstalledRelatedApps !== "function") {
    return resolvePwaInstallState({ standalone, relatedAppsSupported: false });
  }
  try {
    const relatedApps = await nav.getInstalledRelatedApps();
    return resolvePwaInstallState({ standalone, relatedAppsSupported: true, relatedApps });
  } catch {
    return "unknown";
  }
}

export function isAppleMobile(userAgent: string): boolean {
  return /iPhone|iPad|iPod/i.test(userAgent)
    || (/Macintosh/i.test(userAgent) && typeof navigator !== "undefined" && navigator.maxTouchPoints > 1);
}
