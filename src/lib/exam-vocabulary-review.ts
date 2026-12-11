import type { VocabReviewProgress } from "./vocab-review";

/**
 * 段考單字總複習：學生端入口與記憶卡共用的純函式。
 * 全部數字都來自伺服器回傳的真實資料，不編造任何單字集或進度。
 */

export type ExamVocabCatalogSet = {
  id: string;
  title: string;
  description: string;
  examLabel: string;
  itemCount: number;
  unitCount: number;
  /**
   * Per-set FSRS progress, served together with the catalog so the
   * dashboard renders every row in one round-trip (no N+1
   * /exam-vocabulary/:id/progress fan-out). Populated by the catalog
   * endpoint; absent only when a caller builds a catalog by hand.
   */
  progress?: SetProgressSummary;
};

export type ExamVocabCatalog = {
  enabled: boolean;
  totalItems: number;
  sets: ExamVocabCatalogSet[];
};

export type ExamVocabProgress = {
  progress: Record<string, VocabReviewProgress>;
  dueCount: number;
};

/** 記憶卡四種模式：單字卡、記憶卡、中翻英、英翻中。 */
export type FlashcardMode = "cards" | "memory" | "zh2en" | "en2zh";

/**
 * 深連結解析：只有當 ?set= 指向目錄裡真實存在的單字集才採用，
 * 否則回傳 null，讓頁面維持「請選擇一個段考範圍」的誠實空狀態。
 */
export function resolveReviewSetId(
  param: string | null | undefined,
  sets: readonly ExamVocabCatalogSet[],
): string | null {
  if (!param) return null;
  return sets.some((set) => set.id === param) ? param : null;
}

/** 目錄是否真的有可複習的內容：開放、至少一個單字集、至少一個單字。 */
export function isCatalogReady(catalog: ExamVocabCatalog | null | undefined): catalog is ExamVocabCatalog {
  return Boolean(catalog?.enabled && catalog.sets.length > 0 && catalog.totalItems > 0);
}

export type SetProgressSummary = {
  /** 已複習過的單字數（progress map 裡的筆數）。 */
  reviewed: number;
  /** 單字集總字數。 */
  total: number;
  /** 待複習字數：伺服器 dueCount（未複習過的也算到期）。 */
  due: number;
  /** 錯題數：最後一次自評 again，或曾經遺忘過（lapses > 0）。 */
  mistakes: number;
  /** 已複習百分比（0–100，四捨五入）。 */
  percent: number;
};

export function summarizeSetProgress(
  progress: ExamVocabProgress | null | undefined,
  totalItems: number,
): SetProgressSummary {
  const total = Math.max(0, totalItems);
  const entries = Object.values(progress?.progress ?? {});
  const reviewed = entries.length;
  const mistakes = entries.filter((entry) => entry.lastRating === "again" || entry.lapses > 0).length;
  return {
    reviewed,
    total,
    // 尚未載入進度時，未複習過的單字全部算到期（與伺服器 dueCount 的語意一致）。
    due: progress ? progress.dueCount : total,
    mistakes,
    percent: total > 0 ? Math.round((reviewed / total) * 100) : 0,
  };
}

export type FlashcardFaces = {
  /** 卡片正面（提示面）顯示的文字。 */
  front: string;
  /** 卡片背面（答案面）顯示的文字。 */
  back: string;
  frontLabel: string;
  backLabel: string;
};

/**
 * 記憶卡兩面顯示的文字：單字卡／記憶卡／英翻中是「英文在前、中文在後」，
 * 中翻英反過來（中文提示在前、英文答案在後），與頁面現有的作答方向一致。
 */
export function flashcardFaces(
  item: { word: string; meaning: string },
  mode: FlashcardMode,
): FlashcardFaces {
  if (mode === "zh2en") {
    return { front: item.meaning, back: item.word, frontLabel: "中文提示", backLabel: "英文單字" };
  }
  return { front: item.word, back: item.meaning, frontLabel: "ENGLISH WORD", backLabel: "中文意思" };
}
