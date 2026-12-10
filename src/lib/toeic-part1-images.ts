/**
 * TOEIC Listening Part 1 photo paths (專區照片).
 *
 * Single source of truth for the six Part 1 set photos, shared by:
 * - the admin console (GET/PUT /admin/ielts-toeic/part1-images), which
 *   lets an admin override each path, and
 * - the student zone UI, which reads the resolved paths from
 *   GET /listening/part1-images (auth: admin while the zones are admin-only).
 *
 * Storage: platformSettings key `toeic_part1_images`, value is a partial
 * record keyed by the set's sort_order ("1".."6") holding ONLY overrides.
 * Anything not overridden falls back to the defaults below, so the map is
 * empty on a fresh install and the photos still resolve.
 *
 * Defaults (the six files named in drizzle/0149_toeic_listening_sets.sql
 * order — sort_order 1..6):
 *   1 辦公室白板討論 /toeic-p1-office.webp
 *   2 機場大廳       /toeic-p1-airport.webp
 *   3 倉庫盤點       /toeic-p1-warehouse.webp
 *   4 咖啡廳裡的工作 /toeic-p1-cafe.webp
 *   5 會議簡報       /toeic-p1-meeting.webp
 *   6 飯店櫃檯       /toeic-p1-hotel.webp
 *
 * Preview rule (admin + student UI alike): if the file is missing the
 * <img> hides itself silently (onError -> hide) and a muted placeholder
 * line is shown instead — never a broken-image icon.
 *
 * Also the student-side helpers moved here from the deleted
 * zone-worker module (2026-12-09 reconciliation): the scene alt
 * texts, the SQL-title -> sort_order fallback map, sortOrderWithinPart,
 * and getToeicPart1Image. This file is the only Part 1 image module.
 */

export const TOEIC_PART1_IMAGES_SETTING_KEY = "toeic_part1_images";

/** sort_order (1..6) -> default public path. */
export const DEFAULT_TOEIC_PART1_IMAGES: Record<number, string> = {
  1: "/toeic-p1-office.webp",
  2: "/toeic-p1-airport.webp",
  3: "/toeic-p1-warehouse.webp",
  4: "/toeic-p1-cafe.webp",
  5: "/toeic-p1-meeting.webp",
  6: "/toeic-p1-hotel.webp",
};

/** The six Part 1 sort_orders, in display order. */
export const TOEIC_PART1_SORT_ORDERS = [1, 2, 3, 4, 5, 6] as const;

export type ToeicPart1ImageOverrides = Record<string, string>;

/** Resolve one set's photo: stored override wins, otherwise the default. */
export function resolveToeicPart1Image(
  sortOrder: number,
  stored: ToeicPart1ImageOverrides | null | undefined,
): string {
  const override = stored?.[String(sortOrder)]?.trim();
  if (override) return override;
  return DEFAULT_TOEIC_PART1_IMAGES[sortOrder] ?? "";
}

/**
 * Validate a stored/admin-submitted overrides map. Keeps only keys "1".."6"
 * with a non-empty public path (must start with "/", max 500 chars).
 * Anything else is dropped, so a bad value can never break the photo —
 * it just falls back to the default.
 */
export function normalizeToeicPart1Images(value: unknown): ToeicPart1ImageOverrides {
  if (!value || typeof value !== "object" || Array.isArray(value)) return {};
  const out: ToeicPart1ImageOverrides = {};
  for (const [key, raw] of Object.entries(value as Record<string, unknown>)) {
    const sortOrder = Number(key);
    if (!Number.isInteger(sortOrder) || sortOrder < 1 || sortOrder > 6) continue;
    if (typeof raw !== "string") continue;
    const path = raw.trim();
    if (!path.startsWith("/") || path.length > 500) continue;
    out[String(sortOrder)] = path;
  }
  return out;
}

/* ------------------------------------------------- student-side helpers */

/** Scene description per sort_order, for the <img> alt text (accessibility). */
export const TOEIC_PART1_SCENE_ALT: Record<number, string> = {
  1: "辦公室裡，兩位同事站在白板前討論圖表",
  2: "機場大廳裡，旅客拉著行李箱走路",
  3: "倉庫裡，工人站在貨架前盤點貨物",
  4: "咖啡廳裡，客人坐在桌子旁，女子靠窗用筆記型電腦工作",
  5: "會議室裡，男士站在投影螢幕前向聽眾簡報",
  6: "飯店大廳櫃檯前，接待員把房卡遞給剛抵達的旅客",
};

/** 標題 → sort_order（後備對照：拿不到 Part 內順序時用標題查）。Titles verified against drizzle/0149_toeic_listening_sets.sql. */
export const TOEIC_PART1_SORT_ORDER_BY_TITLE: Record<string, number> = {
  "辦公室白板討論": 1,
  "機場大廳": 2,
  "倉庫盤點": 3,
  "咖啡廳裡的工作": 4,
  "會議簡報": 5,
  "飯店櫃檯": 6,
};

export type ToeicPart1Image = {
  src: string;
  /** 描述場景的純文字，供無障礙（螢幕閱讀器）使用。 */
  alt: string;
};

/**
 * Student-side resolver: the photo for a set, or null for anything that is
 * not TOEIC Part 1 / has no known sort_order. `overrides` is the resolved
 * map from GET /listening/part1-images when the caller has fetched it;
 * when omitted (fetch still loading or failed) the module defaults apply,
 * so the photo still shows — admin overrides only take effect once fetched.
 */
export function getToeicPart1Image(
  args: { zone: string; part: string; sortOrder?: number | null; title?: string | null },
  overrides?: ToeicPart1ImageOverrides | null,
): ToeicPart1Image | null {
  if (args.zone !== "toeic" || args.part !== "1") return null;
  const order =
    args.sortOrder ?? (args.title ? TOEIC_PART1_SORT_ORDER_BY_TITLE[args.title] : undefined) ?? null;
  if (order === null) return null;
  const src = resolveToeicPart1Image(order, overrides ?? undefined);
  if (!src) return null;
  return { src, alt: TOEIC_PART1_SCENE_ALT[order] ?? "" };
}

/**
 * 某份練習在「同一個 Part 內」的第幾份（1 起算）＝ sort_order。
 * 列表 API 依 sort_order 排序（見 src/server/listening.ts listListeningSets），
 * 所以先按 part 篩選再取 index 即可，不需要後端多給欄位。
 */
export function sortOrderWithinPart(
  sets: Array<{ id: string; part: string }>,
  setId: string,
  part: string,
): number | null {
  const partSets = sets.filter((entry) => entry.part === part);
  const index = partSets.findIndex((entry) => entry.id === setId);
  return index >= 0 ? index + 1 : null;
}
