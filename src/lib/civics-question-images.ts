/**
 * Civics exam question images (公民段考題目圖片) — Q31 figures.
 *
 * Single source of truth for the two figures of 明倫高中 113-1 期末考
 * 公民與社會 Q31 (圖1、圖2：權利平等與公平正義，見 drizzle/0162).
 * The stem says 「課堂中老師以右圖解釋」 and asks which option best fits
 * 「圖2」所呈現的精神與意涵 — the question cannot be answered without
 * both figures, so they are mapped here and rendered with the question.
 *
 * Storage: the files are NOT in the repo. Wei uploads them to public/ as
 *   /civics-q31-fig1.png  (圖1：四位身高不同的人站在相同高度的墊箱上觀看表演）
 *   /civics-q31-fig2.png  (圖2：四位身高不同的人站在不同高度的墊箱上，輪椅使用者經由斜坡道觀看表演）
 * (zip: ~/workspace/proactivity/minglun-113-1-civics/civics-q31-images.zip).
 * The SQL/code reference only these public paths.
 *
 * Preview rule (same as TOEIC Part 1 photos): if a file is missing the
 * <img> hides itself silently (onError -> hide) and a muted placeholder
 * line is shown instead — never a broken-image icon.
 *
 * Map key: the passage title (stable — the exam title never changes) +
 * q_index 30 (paper Q31, 0-based). No admin overrides: two fixed files
 * for one fixed paper.
 */

export const CIVICS_EXAM_TITLE = "明倫高中 113-1 期末考 公民與社會";

/** Paper Q31 = q_index 30 (0-based, continuous per passage). */
export const CIVICS_Q31_Q_INDEX = 30;

export type CivicsQuestionImage = {
  src: string;
  /** 圖1 / 圖2 + 一句場景描述，供無障礙（螢幕閱讀器）使用。 */
  alt: string;
};

/** Q31 figures, in paper order (圖1 then 圖2). */
export const CIVICS_Q31_IMAGES: CivicsQuestionImage[] = [
  {
    src: "/civics-q31-fig1.png",
    alt: "第 31 題 圖 1：四位身高不同的人站在相同高度的墊箱上觀看海豚表演，坐在輪椅上的人在地面觀看",
  },
  {
    src: "/civics-q31-fig2.png",
    alt: "第 31 題 圖 2：四位身高不同的人站在不同高度的墊箱上觀看海豚表演，坐在輪椅上的人經由斜坡道到較高處觀看",
  },
];

/**
 * Figures for one reading question, or [] for anything that is not the
 * Civics exam Q31. `passageTitle` is the reading_passages title, `qIndex`
 * the DB q_index (0-based).
 */
export function getCivicsQuestionImages(passageTitle: string, qIndex: number): CivicsQuestionImage[] {
  if (passageTitle !== CIVICS_EXAM_TITLE || qIndex !== CIVICS_Q31_Q_INDEX) return [];
  return CIVICS_Q31_IMAGES;
}
