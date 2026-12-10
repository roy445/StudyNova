/**
 * Listening question images (聽力題目圖片) — the audit map.
 *
 * Which listening questions genuinely need a picture (map / diagram / plan
 * labelling and similar image-dependent questions) is decided by auditing
 * all 48 listening sets; the audit result lives in
 * LISTENING_QUESTION_IMAGE_MAP below. The zone-page worker owns the audit
 * and adds entries here as it confirms each question; this module is the
 * single source of truth both sides read:
 * - the student zone UI renders the image for a mapped question (resolved
 *   paths from GET /listening/question-images, auth: admin while the zones are admin-only), and
 * - the admin console (GET/PUT /admin/ielts-toeic/question-images) lists
 *   every mapped question with preview + editable path.
 *
 * Map key: `${setId}:${qIndex}` — setId is the listening_sets row id,
 * qIndex is the DB q_index (1-based within the set, same `n` used in the
 * filename). The key is stable even if a set is re-sorted, because
 * sort_order is NOT part of it.
 *
 * Filename convention (exact): listening-qimg-{zone}-p{part}-{sort_order}-{n}.webp
 *   e.g. listening-qimg-ielts-p2-3-1.webp, listening-qimg-toeic-p3-4-2.webp
 * where n is the 1-based question number within the set (== qIndex).
 *
 * Storage: platformSettings key `listening_question_images`, value is a
 * partial record keyed by the same map key holding ONLY admin overrides.
 * Anything not overridden resolves to the default filename built from the
 * set's zone/part/sortOrder + qIndex, so the map alone is enough for the
 * images to resolve once the files exist.
 *
 * Preview rule (admin + student UI alike): if the file is missing the
 * <img> hides itself silently (onError -> hide) and a muted placeholder
 * line is shown instead — never a broken-image icon.
 *
 * NOTE (2026-12-09): the audit is still running, so this map starts EMPTY
 * on purpose. An empty map means "no question has been confirmed as
 * image-dependent yet" — it is NOT an error and must never be filled with
 * guesses. The admin console shows an honest empty state until the audit
 * adds entries.
 */

export const LISTENING_QUESTION_IMAGES_SETTING_KEY = "listening_question_images";

export type ListeningQuestionImageEntry = {
  /** listening_sets row id. */
  setId: string;
  /** DB q_index, 1-based within the set (== `n` in the filename). */
  qIndex: number;
  /** Short human label for the admin list, e.g. "地圖標示" / "平面圖". */
  label: string;
};

export type ListeningQuestionImageMap = Record<string, ListeningQuestionImageEntry>;

/** Build a map key from a set id + 1-based question index. */
export function listeningQuestionImageKey(setId: string, qIndex: number): string {
  return `${setId}:${qIndex}`;
}

/**
 * The audit map. The zone-page worker adds one entry per confirmed
 * image-dependent question. Empty until the audit lands entries.
 */
export const LISTENING_QUESTION_IMAGE_MAP: ListeningQuestionImageMap = {};

/**
 * Default public path for a question image, from the set's
 * zone/part/sortOrder and the 1-based question number.
 */
export function defaultListeningQuestionImagePath(
  zone: string,
  part: string,
  sortOrder: number,
  qIndex: number,
): string {
  return `/listening-qimg-${zone}-p${part}-${sortOrder}-${qIndex}.webp`;
}

/** Resolve one question's image: stored override wins, otherwise the default. */
export function resolveListeningQuestionImage(
  zone: string,
  part: string,
  sortOrder: number,
  qIndex: number,
  key: string,
  stored: Record<string, string> | null | undefined,
): string {
  const override = stored?.[key]?.trim();
  if (override) return override;
  return defaultListeningQuestionImagePath(zone, part, sortOrder, qIndex);
}

/**
 * Validate a stored/admin-submitted overrides map. Keeps only entries whose
 * value is a non-empty public path (must start with "/", max 500 chars).
 * Keys are kept as-is (they are `${setId}:${qIndex}`); anything with a bad
 * value is dropped so it falls back to the default filename.
 */
export function normalizeListeningQuestionImages(value: unknown): Record<string, string> {
  if (!value || typeof value !== "object" || Array.isArray(value)) return {};
  const out: Record<string, string> = {};
  for (const [key, raw] of Object.entries(value as Record<string, unknown>)) {
    if (!key.trim()) continue;
    if (typeof raw !== "string") continue;
    const path = raw.trim();
    if (!path.startsWith("/") || path.length > 500) continue;
    out[key] = path;
  }
  return out;
}
