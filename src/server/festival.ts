/**
 * Festival themes: shared resolver for the whole-site festival theme.
 *
 * The active festival is derived from the current date on every load
 * (date-driven, Asia/Taipei) — there is no background worker. Settings live
 * in the platformSettings KV table under three keys:
 *   - festival_mode:      { mode: "auto" | "manual", manualFestival }
 *   - festival_schedules: { schedules: FestivalSchedule[] }
 *   - active_festival:    legacy manual choice { festival, enabled } —
 *                         used only when festival_mode has never been saved.
 * Per-festival look & copy live in `{festival}_theme` (unchanged keys).
 */

export type FestivalKey =
  | "default"
  | "christmas"
  | "lunar-new-year"
  | "double-11"
  | "black-friday"
  | "halloween";

export type SchedulableFestivalKey = Exclude<FestivalKey, "default">;

export type FestivalSchedule = {
  id: string;
  festival: SchedulableFestivalKey;
  /** Inclusive start date, YYYY-MM-DD, Asia/Taipei. */
  start: string;
  /** Inclusive end date, YYYY-MM-DD, Asia/Taipei. */
  end: string;
  enabled: boolean;
};

export type FestivalMode = {
  mode: "auto" | "manual";
  manualFestival: FestivalKey;
};

export type FestivalSource = "manual" | "schedule" | "default" | "preview";
// preview：預覽中心一次性的主題預覽（?previewFestival=），只影響那一次回應，
// 不讀、不改後台存好的節慶設定，也不會影響其他訪客。

export type ResolvedFestival = {
  festival: FestivalKey;
  source: FestivalSource;
  scheduleId?: string;
  schedule?: FestivalSchedule;
};

export type FestivalThemeSettings = {
  enabled: boolean;
  intensity: "soft" | "balanced" | "festive";
  title: string;
  subtitle: string;
  primary: string;
  accent: string;
  red: string;
  /** Christmas only. */
  snow?: boolean;
  particles?: boolean;
  decorations?: boolean;
  sound?: boolean;
  reindeer?: boolean;
  reindeerNova?: number;
  reindeerXp?: number;
};

export const FESTIVAL_KEYS: FestivalKey[] = [
  "default",
  "christmas",
  "lunar-new-year",
  "double-11",
  "black-friday",
  "halloween",
];

export const SCHEDULABLE_FESTIVAL_KEYS: SchedulableFestivalKey[] = [
  "christmas",
  "lunar-new-year",
  "double-11",
  "black-friday",
  "halloween",
];

export const FESTIVAL_LABELS: Record<FestivalKey, string> = {
  default: "預設主題",
  christmas: "聖誕節",
  "lunar-new-year": "過年／農曆新年",
  "double-11": "雙 11",
  "black-friday": "黑色星期五",
  halloween: "萬聖節",
};

export const FESTIVAL_META: Record<FestivalKey, { primary: string; accent: string; red: string; title: string; subtitle: string }> = {
  default: { primary: "#1cb0f6", accent: "#ffc800", red: "#e0526e", title: "", subtitle: "" },
  christmas: {
    primary: "#0e9f8a",
    accent: "#ff7a6b",
    red: "#e0393e",
    title: "StudyNova Winter Festival",
    subtitle: "今年冬天，一起把知識裝進聖誕禮物裡。",
  },
  "lunar-new-year": {
    primary: "#ff6b5e",
    accent: "#ffc800",
    red: "#d42b2b",
    title: "StudyNova 新春祭",
    subtitle: "新的一年，一起把知識裝進紅包裡。",
  },
  "double-11": {
    primary: "#ff7a1f",
    accent: "#ffc800",
    red: "#d42b2b",
    title: "StudyNova 雙 11 學習祭",
    subtitle: "把握雙 11，一起把進度追回來。",
  },
  "black-friday": {
    primary: "#d4af37",
    accent: "#0b6fa4",
    red: "#c83b4b",
    title: "StudyNova 黑色星期五",
    subtitle: "把握這一週，一起把進度追回來。",
  },
  halloween: {
    primary: "#ff8c1a",
    accent: "#8b5cf6",
    red: "#c83b4b",
    title: "StudyNova 萬聖節",
    subtitle: "一起把知識裝進南瓜裡。",
  },
};

export const DEFAULT_FESTIVAL_THEMES: Record<SchedulableFestivalKey, FestivalThemeSettings> = {
  christmas: {
    enabled: true,
    intensity: "balanced",
    title: FESTIVAL_META.christmas.title,
    subtitle: FESTIVAL_META.christmas.subtitle,
    primary: FESTIVAL_META.christmas.primary,
    accent: FESTIVAL_META.christmas.accent,
    red: FESTIVAL_META.christmas.red,
    snow: true,
    particles: true,
    decorations: true,
    sound: false,
    reindeer: true,
    reindeerNova: 8,
    reindeerXp: 12,
  },
  "lunar-new-year": {
    enabled: true,
    intensity: "balanced",
    title: FESTIVAL_META["lunar-new-year"].title,
    subtitle: FESTIVAL_META["lunar-new-year"].subtitle,
    primary: FESTIVAL_META["lunar-new-year"].primary,
    accent: FESTIVAL_META["lunar-new-year"].accent,
    red: FESTIVAL_META["lunar-new-year"].red,
  },
  "double-11": {
    enabled: true,
    intensity: "balanced",
    title: FESTIVAL_META["double-11"].title,
    subtitle: FESTIVAL_META["double-11"].subtitle,
    primary: FESTIVAL_META["double-11"].primary,
    accent: FESTIVAL_META["double-11"].accent,
    red: FESTIVAL_META["double-11"].red,
  },
  "black-friday": {
    enabled: true,
    intensity: "balanced",
    title: FESTIVAL_META["black-friday"].title,
    subtitle: FESTIVAL_META["black-friday"].subtitle,
    primary: FESTIVAL_META["black-friday"].primary,
    accent: FESTIVAL_META["black-friday"].accent,
    red: FESTIVAL_META["black-friday"].red,
  },
  halloween: {
    enabled: true,
    intensity: "balanced",
    title: FESTIVAL_META.halloween.title,
    subtitle: FESTIVAL_META.halloween.subtitle,
    primary: FESTIVAL_META.halloween.primary,
    accent: FESTIVAL_META.halloween.accent,
    red: FESTIVAL_META.halloween.red,
  },
};

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

export function isFestivalKey(value: unknown): value is FestivalKey {
  return typeof value === "string" && (FESTIVAL_KEYS as string[]).includes(value);
}

export function isSchedulableFestivalKey(value: unknown): value is SchedulableFestivalKey {
  return typeof value === "string" && (SCHEDULABLE_FESTIVAL_KEYS as string[]).includes(value);
}

/** Strict YYYY-MM-DD calendar-date check (rejects 2026-02-30 etc.). */
export function isDateString(value: unknown): value is string {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(value)) return false;
  const [y, m, d] = value.split("-").map(Number);
  const parsed = new Date(Date.UTC(y, m - 1, d));
  return parsed.getUTCFullYear() === y && parsed.getUTCMonth() === m - 1 && parsed.getUTCDate() === d;
}

/** Current date in Asia/Taipei as YYYY-MM-DD. */
export function taipeiDateString(now: Date): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Taipei",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
}

/** Parse a raw `festival_mode` KV value. Returns null when never saved / invalid. */
export function parseFestivalMode(value: unknown): FestivalMode | null {
  if (!isRecord(value)) return null;
  if (value.mode !== "auto" && value.mode !== "manual") return null;
  const manualFestival = isFestivalKey(value.manualFestival) ? value.manualFestival : "christmas";
  return { mode: value.mode, manualFestival };
}

/** Parse a raw `festival_schedules` KV value. Invalid rows are dropped. */
export function parseFestivalSchedules(value: unknown): FestivalSchedule[] {
  if (!isRecord(value) || !Array.isArray(value.schedules)) return [];
  const parsed: FestivalSchedule[] = [];
  for (const row of value.schedules) {
    if (!isRecord(row)) continue;
    if (typeof row.id !== "string" || !row.id) continue;
    if (!isSchedulableFestivalKey(row.festival)) continue;
    if (!isDateString(row.start) || !isDateString(row.end)) continue;
    if (row.end < row.start) continue;
    parsed.push({
      id: row.id,
      festival: row.festival,
      start: row.start,
      end: row.end,
      enabled: row.enabled !== false,
    });
  }
  parsed.sort((a, b) => (a.start < b.start ? -1 : a.start > b.start ? 1 : a.id < b.id ? -1 : a.id > b.id ? 1 : 0));
  return parsed;
}

/**
 * Resolve which festival is active right now.
 * Precedence: manual mode > matching enabled schedule (earliest start wins
 * on overlap) > legacy `active_festival` (only when festival_mode was never
 * saved) > default.
 */
export function resolveActiveFestival(
  now: Date,
  input: {
    mode: FestivalMode | null;
    schedules: FestivalSchedule[];
    legacy?: { festival?: string; enabled?: boolean };
  },
): ResolvedFestival {
  if (input.mode?.mode === "manual") {
    const festival = input.mode.manualFestival;
    return festival === "default"
      ? { festival: "default", source: "default" }
      : { festival, source: "manual" };
  }
  const today = taipeiDateString(now);
  // Earliest start wins on overlap, regardless of the order rows were stored in.
  const matches = input.schedules
    .filter((schedule) => schedule.enabled && schedule.start <= today && today <= schedule.end)
    .sort((a, b) => (a.start < b.start ? -1 : a.start > b.start ? 1 : a.id < b.id ? -1 : a.id > b.id ? 1 : 0));
  const match = matches[0];
  if (match) {
    return { festival: match.festival, source: "schedule", scheduleId: match.id, schedule: match };
  }
  if (!input.mode && input.legacy) {
    if (input.legacy.enabled === false) return { festival: "default", source: "default" };
    if (isSchedulableFestivalKey(input.legacy.festival)) {
      return { festival: input.legacy.festival, source: "manual" };
    }
    if (input.legacy.festival === undefined) {
      return { festival: "christmas", source: "manual" };
    }
  }
  return { festival: "default", source: "default" };
}

/** Find enabled schedules that overlap a given window (for the admin warning). */
export function findOverlappingSchedules(
  schedules: FestivalSchedule[],
  candidate: { start: string; end: string },
  ignoreId?: string,
): FestivalSchedule[] {
  return schedules.filter(
    (schedule) =>
      schedule.enabled &&
      schedule.id !== ignoreId &&
      schedule.start <= candidate.end &&
      candidate.start <= schedule.end,
  );
}
