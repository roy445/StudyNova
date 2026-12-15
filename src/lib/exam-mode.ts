/**
 * Exam-mode timing rules (Wei 2026-12-14).
 *
 * - GSAT （學測） English writing paper: 100 minutes. This is not invented
 *   here — the imported GSAT hubs already carry
 *   formalScope.timeLimitSeconds = 6000 (drizzle/0192–0196) and the GSAT
 *   list page already says 「限時 100 分鐘」. The constant below is only the
 *   fallback if a GSAT hub somehow has no explicit limit stored.
 * - School term exams （段考）: 60 minutes (Wei's rule). Previously the
 *   server silently defaulted to 30 minutes when no limit was stored.
 * - Listening: the audio itself is the clock. Students get a short grace
 *   window after the audio ends to finish the last question, then the
 *   attempt auto-submits. The grace is stated on the 注意事項 screen so it
 *   is never a surprise.
 */
export const GSAT_ENGLISH_TIME_LIMIT_SECONDS = 100 * 60;
export const SCHOOL_EXAM_TIME_LIMIT_SECONDS = 60 * 60;
export const LISTENING_FINISH_GRACE_SECONDS = 60;
/** Wei 2026-12-14: every listening exam is fixed 50 minutes. */
export const LISTENING_EXAM_SECONDS = 50 * 60;

export type ExamKind = "gsat" | "school" | "listening";

type FormalScopeLike = {
  kind?: unknown;
  timeLimitSeconds?: unknown;
} | null | undefined;

/**
 * Where "leave exam" lands (Wei 2026-12-15: leaving listening jumped to
 * 404). Listening sets live on the 學測歷屆 page (/gsat) — there is no
 * /gsat/listening index route, only /gsat/listening/[id]. GSAT papers
 * also return to /gsat, mocks to the mock classification, 段考 to the
 * question bank. Every target is a real page; tests pin that.
 */
export const LISTENING_EXIT_PATH = "/gsat";

export function examExitPathForHub(formalScope: FormalScopeLike, examNumber?: string | null): string {
  if (formalScope?.kind === "mock") return "/question-bank?mock=1";
  if (examKindForHub(formalScope, examNumber) === "gsat") return "/gsat";
  return "/question-bank";
}

/** A hub is a GSAT paper when its formal scope says so (or, defensively,
 *  when its exam number is 學測）. Everything else is a school 段考. */
export function examKindForHub(formalScope: FormalScopeLike, examNumber?: string | null): Exclude<ExamKind, "listening"> {
  if (formalScope?.kind === "gsat" || examNumber === "學測") return "gsat";
  return "school";
}

/**
 * Resolve the time limit for an exam hub: an explicitly stored limit wins
 * (GSAT papers store 6000), otherwise GSAT falls back to the official
 * 100 minutes and 段考 to Wei's 60 minutes.
 */
export function resolveExamDurationSeconds(formalScope: FormalScopeLike, examNumber?: string | null): number {
  const stored = Number(formalScope?.timeLimitSeconds);
  if (Number.isFinite(stored) && stored >= 300) return Math.floor(stored);
  return examKindForHub(formalScope, examNumber) === "gsat"
    ? GSAT_ENGLISH_TIME_LIMIT_SECONDS
    : SCHOOL_EXAM_TIME_LIMIT_SECONDS;
}

/** 1:40:00 for an hour or more, 59:59 under an hour. Never negative. */
export function formatExamClock(totalSeconds: number): string {
  const seconds = Math.max(0, Math.floor(totalSeconds));
  const h = Math.floor(seconds / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  const mm = h > 0 ? String(m).padStart(2, "0") : String(m).padStart(2, "0");
  const ss = String(s).padStart(2, "0");
  return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

/** Option strings that are actually image files (listening A–D pictures,
 *  and any hub paper whose options were imported as images). */
export function isImageOption(option: string): boolean {
  return /\.(?:png|jpe?g|webp|gif)(?:[?#].*)?$/i.test(option.trim());
}
