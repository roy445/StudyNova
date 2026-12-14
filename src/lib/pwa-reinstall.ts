export const PWA_REINSTALL_URL = "https://study-nova-psi.vercel.app";
export const PWA_ICON_VERSION = "sn-logo-2026-12-15";
export const PWA_ICON_CUTOFF = Date.parse("2026-12-13T00:00:00+08:00");
export const PWA_REINSTALL_SNOOZE_MS = 7 * 24 * 60 * 60 * 1000;
export const PWA_KEYS = {
  firstSeen: "sn-pwa-first-seen-at",
  iconVersion: "sn-pwa-icon-version",
  snoozeUntil: "sn-pwa-reinstall-snooze-until",
  dismissedVersion: "sn-pwa-reinstall-dismissed-version",
} as const;

/**
 * Browsers cannot read the home-screen icon, so this is a best-effort check:
 * standalone display + first-seen/icon-version markers. Unknown standalone
 * installs are asked once and can confirm they already have the new logo.
 */
export function shouldPromptPwaReinstall(input: {
  standalone: boolean;
  now: number;
  firstSeenAt: number | null;
  iconVersion: string | null;
  snoozeUntil: number | null;
  dismissedVersion: string | null;
}): boolean {
  if (!input.standalone) return false;
  if (input.dismissedVersion === PWA_ICON_VERSION) return false;
  if (input.iconVersion === PWA_ICON_VERSION) return false;
  if (input.snoozeUntil !== null && input.snoozeUntil > input.now) return false;
  if (input.firstSeenAt !== null && input.firstSeenAt >= PWA_ICON_CUTOFF && input.iconVersion !== null) return false;
  return true;
}
