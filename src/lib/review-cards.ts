import type { ReviewRating } from "@/server/review-scheduler";

/** One row of the FSRS due queue, as served by GET /review/due. */
export type ReviewDueItem = {
  id: string;
  contentType: string;
  contentId: string;
  conceptId: string | null;
  state: string;
  dueAt: string;
  lastReviewedAt: string | null;
  stability: number;
  difficulty: number;
  retrievability: number;
  reps: number;
  lapses: number;
  lastRating: string;
  metadata: Record<string, unknown>;
};

/** A resolved flashcard: what the student sees before and after flipping. */
export type ReviewCardContent = {
  /** zh-TW label for the content type, e.g. "單字". */
  kindLabel: string;
  /** Small context line, e.g. the exam set title or subject. */
  context: string;
  /** Prompt side of the card. */
  front: string;
  /** Secondary prompt line (phonetic, part of speech, ...). */
  frontSub: string;
  /** Answer side of the card. */
  back: string;
  /** Extra detail lines shown with the answer. */
  backLines: string[];
};

export type VocabLookup = {
  word: string;
  meaning: string;
  partOfSpeech?: string;
  phonetic?: string;
  example?: string;
  exampleZh?: string;
  phrase?: string;
  phraseMeaning?: string;
};

export type WrongQuestionLookup = {
  stem: string;
  options: string[];
  answer: string[];
  explanation: string;
  subject: string;
  mastery: number;
};

export type KnowledgeNodeLookup = {
  title: string;
  description: string;
  subject: string;
};

export type ExamVocabLookup = VocabLookup & { setTitle?: string };

/** Content resolved from the existing read endpoints, keyed by contentId. */
export type ReviewLookups = {
  vocabById: ReadonlyMap<string, VocabLookup>;
  examVocabById: ReadonlyMap<string, ExamVocabLookup>;
  wrongById: ReadonlyMap<string, WrongQuestionLookup>;
  nodeById: ReadonlyMap<string, KnowledgeNodeLookup>;
};

export const EMPTY_LOOKUPS: ReviewLookups = {
  vocabById: new Map(),
  examVocabById: new Map(),
  wrongById: new Map(),
  nodeById: new Map(),
};

export const REVIEW_CONTENT_LABELS: Record<string, string> = {
  vocabulary: "單字",
  exam_vocabulary: "段考單字",
  wrong_question: "錯題",
  material_highlight: "教材畫線",
  knowledge_point: "知識點",
  sentence: "句子",
};

export type RatingOption = {
  rating: ReviewRating;
  label: string;
  hint: string;
  /** Tailwind classes for the rating button. */
  tone: string;
};

/**
 * The four FSRS ratings, in the order the student chooses them. Until this
 * page existed only "good" / "again" ever reached the rating endpoint
 * (binary correct/wrong flows); "hard" and "easy" now flow through the same
 * POST /review/items/:id/review endpoint, which already accepts all four.
 */
export const REVIEW_RATINGS: RatingOption[] = [
  { rating: "again", label: "忘記了", hint: "完全想不起來", tone: "border-rose-300/50 bg-rose-400/10 text-[#d33131] hover:bg-rose-400/20" },
  { rating: "hard", label: "困難", hint: "想起來了，但很吃力", tone: "border-amber-300/50 bg-amber-400/10 text-[#92400e] hover:bg-amber-400/20" },
  { rating: "good", label: "記住了", hint: "順利想起來", tone: "border-emerald-300/50 bg-emerald-400/10 text-[var(--mint-teal-dark)] hover:bg-emerald-400/20" },
  { rating: "easy", label: "太簡單", hint: "立刻就想起來", tone: "border-cyan-300/50 bg-cyan-400/10 text-[#0b6fa4] hover:bg-cyan-400/20" },
];

export const REVIEW_RATING_KEYS: Record<string, ReviewRating> = {
  "1": "again",
  "2": "hard",
  "3": "good",
  "4": "easy",
};

function metadataText(metadata: Record<string, unknown>, keys: string[]): string {
  for (const key of keys) {
    const value = metadata[key];
    if (typeof value === "string" && value.trim().length > 0) return value.trim();
  }
  return "";
}

function nonEmpty(...values: Array<string | undefined>): string[] {
  return values.filter((value): value is string => typeof value === "string" && value.trim().length > 0);
}

function vocabCard(item: ReviewDueItem, found: VocabLookup | undefined, kindLabel: string, context: string): ReviewCardContent {
  const word = found?.word || metadataText(item.metadata, ["word", "title", "text"]) || "單字";
  const meaning = found?.meaning || metadataText(item.metadata, ["meaning", "answer"]);
  return {
    kindLabel,
    context,
    front: word,
    frontSub: nonEmpty(found?.phonetic, found?.partOfSpeech).join(" ・ "),
    back: meaning || "這個單字沒有附上中文解釋，請依自己的記憶自評。",
    backLines: nonEmpty(
      found?.phrase ? `片語：${found.phrase}${found.phraseMeaning ? `｜${found.phraseMeaning}` : ""}` : undefined,
      found?.example ? `${found.example}${found.exampleZh ? `（${found.exampleZh}）` : ""}` : undefined,
    ),
  };
}

/**
 * Build the flashcard for one due item from whatever the existing read
 * endpoints could resolve. Items whose source row is gone (deleted word,
 * resolved wrong question, ...) still render from their stored metadata so
 * the student can always rate them and the FSRS schedule keeps moving.
 */
export function buildReviewCard(item: ReviewDueItem, lookups: ReviewLookups = EMPTY_LOOKUPS): ReviewCardContent {
  const kindLabel = REVIEW_CONTENT_LABELS[item.contentType] ?? "複習項目";
  switch (item.contentType) {
    case "vocabulary": {
      const found = lookups.vocabById.get(item.contentId);
      const context = item.metadata.packageId ? "我的單字" : "每日單字";
      return vocabCard(item, found, kindLabel, context);
    }
    case "exam_vocabulary": {
      const found = lookups.examVocabById.get(item.contentId);
      return vocabCard(item, found, kindLabel, found?.setTitle ?? metadataText(item.metadata, ["setTitle"]) ?? "單字總匯三明治");
    }
    case "wrong_question": {
      const found = lookups.wrongById.get(item.contentId);
      if (found) {
        return {
          kindLabel,
          context: nonEmpty(found.subject, found.mastery > 0 ? `掌握度 ${found.mastery}%` : undefined).join(" ・ "),
          front: found.stem,
          frontSub: found.options.length > 0 ? found.options.map((option, index) => `${String.fromCharCode(65 + index)}. ${option}`).join("\n") : "",
          back: found.answer.length > 0 ? `答案：${found.answer.join("、")}` : "請回想這題的正確答案。",
          backLines: nonEmpty(found.explanation ? `解析：${found.explanation}` : undefined),
        };
      }
      return {
        kindLabel,
        context: "錯題",
        front: metadataText(item.metadata, ["stem", "question", "title", "text"]) || "這題錯題的題目已無法顯示",
        frontSub: "",
        back: metadataText(item.metadata, ["answer", "explanation"]) || "請依自己的記憶自評；評完後可到錯題本查看完整題目。",
        backLines: [],
      };
    }
    case "knowledge_point": {
      const found = lookups.nodeById.get(item.contentId) ?? (item.conceptId ? lookups.nodeById.get(item.conceptId) : undefined);
      const title = found?.title || metadataText(item.metadata, ["title", "text", "concept"]) || "知識點";
      return {
        kindLabel,
        context: found?.subject || metadataText(item.metadata, ["subject"]) || "知識圖譜",
        front: title,
        frontSub: "",
        back: found?.description || metadataText(item.metadata, ["description", "answer", "note"]) || "請試著說出這個知識點的內容，再自評記得的程度。",
        backLines: [],
      };
    }
    case "material_highlight": {
      const text = metadataText(item.metadata, ["text", "highlight", "title"]);
      return {
        kindLabel,
        context: metadataText(item.metadata, ["materialTitle", "material", "subject"]) || "教材",
        front: text || "這段教材畫線的文字未隨排程保存",
        frontSub: "",
        back: metadataText(item.metadata, ["note", "answer", "summary"]) || "請回想這段畫線的重點內容，再自評記得的程度。",
        backLines: [],
      };
    }
    case "sentence": {
      const sentence = metadataText(item.metadata, ["sentence", "text", "content"]);
      return {
        kindLabel,
        context: metadataText(item.metadata, ["source", "subject"]) || "句子",
        front: sentence || "這個句子的內容未隨排程保存",
        frontSub: "",
        back: metadataText(item.metadata, ["sentenceZh", "meaning", "translation", "answer"]) || "請回想這個句子的中文意思，再自評記得的程度。",
        backLines: [],
      };
    }
    default: {
      return {
        kindLabel,
        context: "",
        front: metadataText(item.metadata, ["title", "text", "word", "question"]) || "複習項目",
        frontSub: "",
        back: metadataText(item.metadata, ["answer", "meaning", "description", "note"]) || "請依自己的記憶自評。",
        backLines: [],
      };
    }
  }
}

/** Short zh-TW label for when FSRS schedules the next review. */
export function nextReviewLabel(dueAt: string | null | undefined, now = new Date()): string {
  if (!dueAt) return "下次複習時間未定";
  const ms = new Date(dueAt).getTime() - now.getTime();
  if (!Number.isFinite(ms)) return "下次複習時間未定";
  if (ms <= 0) return "馬上再複習一次";
  const minutes = Math.round(ms / 60_000);
  if (minutes < 60) return `${minutes} 分鐘後再複習`;
  const hours = Math.round(ms / 3_600_000);
  if (hours < 24) return `${hours} 小時後再複習`;
  const days = Math.round(ms / 86_400_000);
  if (days === 1) return "明天再複習";
  if (days < 30) return `${days} 天後再複習`;
  const months = Math.round(days / 30);
  return `${months} 個月後再複習`;
}

/** Body sent to POST /review/items/:id/review for one rating. */
export function reviewRatingPayload(rating: ReviewRating, responseTimeMs: number): { rating: ReviewRating; responseTimeMs: number; source: string } {
  return { rating, responseTimeMs: Math.max(0, Math.round(responseTimeMs)), source: "review" };
}
