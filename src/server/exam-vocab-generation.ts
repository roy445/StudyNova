import {
  checkSourceSupport,
  parseExamQuestionDraft,
  qualityCheckDraft,
  type ExamGenerationRequirements,
  type ExamQuestionDraft,
} from "./exam-question-generation";

/**
 * 單字自動出題（Job B）：從英文段考單字範圍產生選擇題草稿。
 *
 * 與通用 AI 出題不同，這裡的題目是「決定性」產生的：題幹、選項與答案
 * 全部取自管理員已匯入的單字資料（word / meaning / example），不呼叫 AI
 * 寫題幹，因此不可能憑空發明單字或意思。AI 管線的角色是既有的驗證與
 * 審核流程：每題仍要通過同一套 Zod 結構驗證、品質檢查與來源出處檢查，
 * 通過後才進草稿匣等管理員逐題審核；未審核、未發布的題目不會進 questions
 * 表，學生端也看不到。
 *
 * 題型（皆為四選一 single）：
 * - word_to_meaning：看英文單字選中文意思。
 * - meaning_to_word：看中文意思選英文單字。
 * - sentence_cloze：用該單字已存的例句挖空選字；只有例句確實含有該單字
 *   的單字才能出此題型，沒有例句的單字不會被指派克漏字。
 *
 * 發布目的地：管理員選定的段考專區（exam hub）。發布沿用既有的
 * POST /admin/exam-question-generation/:id/confirm，把審核通過的題目寫入
 * 該專區的專屬題庫（scope `exam:<hubId>`）；學生只能在該專區的限時段考
 *（GET /exam-hubs/:id/questions，只回傳 status=published 的題目）看到它們。
 */

export const VOCAB_GENERATION_JOB_KIND = "exam_vocab_question_generation";

export type VocabQuestionType = "word_to_meaning" | "meaning_to_word" | "sentence_cloze";

export const VOCAB_QUESTION_TYPES: Array<{ key: VocabQuestionType; label: string }> = [
  { key: "word_to_meaning", label: "看單字選意思" },
  { key: "meaning_to_word", label: "看意思選單字" },
  { key: "sentence_cloze", label: "例句克漏字" },
];

export type VocabWordInput = {
  id: string;
  word: string;
  meaning: string;
  partOfSpeech: string;
  example: string;
  exampleZh: string;
};

export type VocabGenerationPlanItem = {
  itemIndex: number;
  type: VocabQuestionType;
  targetWordId: string;
  distractorWordIds: string[];
};

export type VocabGenerationContext = {
  setId: string;
  setTitle: string;
  unitIds: string[];
  unitTitles: string[];
  examHubId: string;
};

function normalizeMeaning(value: string): string {
  return value.trim().toLocaleLowerCase().replace(/[\s，。、；：！？,.!?;:()（）\[\]「」『』"']/g, "");
}

/** Deterministic shuffle so the same plan always yields the same option order. */
function seededShuffle<T>(items: T[], seed: number): T[] {
  const result = [...items];
  let state = seed >>> 0 || 1;
  const next = () => {
    state = (state * 1664525 + 1013904223) >>> 0;
    return state / 4294967296;
  };
  for (let index = result.length - 1; index > 0; index -= 1) {
    const swap = Math.floor(next() * (index + 1));
    [result[index], result[swap]] = [result[swap], result[index]];
  }
  return result;
}

function hasUsableExample(word: VocabWordInput): boolean {
  const example = word.example.trim();
  if (!example) return false;
  return new RegExp(`\\b${word.word.trim().replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}\\b`, "i").test(example);
}

function blankExample(example: string, word: string): string | null {
  const pattern = new RegExp(`\\b${word.trim().replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}\\b`, "i");
  if (!pattern.test(example)) return null;
  return example.replace(pattern, "____");
}

function usableWords(words: VocabWordInput[]): VocabWordInput[] {
  const seen = new Set<string>();
  return words
    .filter((word) => word.word.trim() && word.meaning.trim())
    .filter((word) => {
      const key = word.word.trim().toLocaleLowerCase();
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    })
    .sort((a, b) => a.word.trim().toLocaleLowerCase().localeCompare(b.word.trim().toLocaleLowerCase()));
}

/**
 * 為一次出題工作排定每題的目標單字、題型與干擾選項。
 * 干擾選項只從同一範圍內、意思不重複的其他單字取用；題目數上限是
 *「單字數 × 題型數」，避免同一（單字、題型）重複出題。
 */
export function planVocabGeneration(
  words: VocabWordInput[],
  options: { count: number; types: VocabQuestionType[] },
): VocabGenerationPlanItem[] {
  const pool = usableWords(words);
  const types = [...new Set(options.types)];
  if (!types.length) throw new Error("請至少選擇一種題型。");
  if (pool.length < 4) throw new Error(`這個範圍只有 ${pool.length} 個有中文意思的單字，至少需要 4 個才能出四選一題目。`);
  const distinctMeanings = new Set(pool.map((word) => normalizeMeaning(word.meaning)));
  if (distinctMeanings.size < 4) throw new Error("這個範圍內意思不重複的單字少於 4 個，無法組成四選一題目。");
  const clozeWords = pool.filter(hasUsableExample);
  if (types.includes("sentence_cloze") && types.length === 1 && clozeWords.length === 0) {
    throw new Error("這個範圍內沒有任何單字帶有含該單字的例句，無法出例句克漏字。請先補例句，或改選其他題型。");
  }
  const maxQuestions = pool.length * types.length;
  if (options.count < 1 || options.count > Math.min(20, maxQuestions)) {
    throw new Error(`題數必須在 1 到 ${Math.min(20, maxQuestions)} 題之間（範圍內 ${pool.length} 字 × ${types.length} 種題型）。`);
  }
  const plan: VocabGenerationPlanItem[] = [];
  // 輪流取目標單字與題型；克漏字只派給有可用例句的單字，否則改派同輪的下一個題型。
  for (let itemIndex = 0; itemIndex < options.count; itemIndex += 1) {
    const target = pool[itemIndex % pool.length];
    let type = types[itemIndex % types.length];
    if (type === "sentence_cloze" && !hasUsableExample(target)) {
      const fallback = types.find((candidate) => candidate !== "sentence_cloze");
      if (!fallback) throw new Error(`「${target.word}」沒有含該單字的例句，無法出例句克漏字。`);
      type = fallback;
    }
    // 干擾項：從目標單字之後輪流取，意思必須與目標及彼此不同。
    const distractors: VocabWordInput[] = [];
    const usedMeanings = new Set([normalizeMeaning(target.meaning)]);
    for (let offset = 1; distractors.length < 3 && offset <= pool.length; offset += 1) {
      const candidate = pool[(pool.indexOf(target) + offset) % pool.length];
      const meaning = normalizeMeaning(candidate.meaning);
      if (candidate.id === target.id || usedMeanings.has(meaning)) continue;
      usedMeanings.add(meaning);
      distractors.push(candidate);
    }
    if (distractors.length < 3) throw new Error(`「${target.word}」找不到 3 個意思不重複的干擾選項。`);
    plan.push({ itemIndex, type, targetWordId: target.id, distractorWordIds: distractors.map((word) => word.id) });
  }
  return plan;
}

/** 來源出處檢查用的材料文字：只含本次出題用到的單字，不含範圍外的字。 */
export function buildVocabMaterialText(words: VocabWordInput[]): string {
  return words
    .map((word) => {
      const line = `${word.word} — ${word.meaning}`;
      return word.example.trim() ? `${line}\n例句：${word.example.trim()}` : line;
    })
    .join("\n");
}

export function buildVocabDraft(
  planItem: VocabGenerationPlanItem,
  wordsById: Map<string, VocabWordInput>,
  requirements: ExamGenerationRequirements,
  context: VocabGenerationContext,
): ExamQuestionDraft {
  const target = wordsById.get(planItem.targetWordId);
  if (!target) throw new Error(`找不到目標單字：${planItem.targetWordId}`);
  const distractors = planItem.distractorWordIds.map((id) => {
    const word = wordsById.get(id);
    if (!word) throw new Error(`找不到干擾選項單字：${id}`);
    return word;
  });
  const shuffled = seededShuffle([target, ...distractors], planItem.itemIndex + 7);
  const wordLabel = target.partOfSpeech.trim() ? `（${target.partOfSpeech.trim()}）` : "";
  let stem = "";
  let options: string[] = [];
  let answer: string[] = [];
  if (planItem.type === "word_to_meaning") {
    stem = `「${target.word}」${wordLabel}的中文意思是什麼？`;
    options = shuffled.map((word) => word.meaning);
    answer = [target.meaning];
  } else if (planItem.type === "meaning_to_word") {
    stem = `哪一個英文單字的中文意思是「${target.meaning}」？`;
    options = shuffled.map((word) => word.word);
    answer = [target.word];
  } else {
    const blanked = blankExample(target.example, target.word);
    if (!blanked) throw new Error(`「${target.word}」的例句不含該單字，無法出例句克漏字。`);
    stem = `請選出最適當的單字填入空格：\n${blanked}${target.exampleZh.trim() ? `\n（${target.exampleZh.trim()}）` : ""}`;
    options = shuffled.map((word) => word.word);
    answer = [target.word];
  }
  const explanationParts = [`「${target.word}」的意思是「${target.meaning}」。`];
  if (target.example.trim()) {
    explanationParts.push(`例句：${target.example.trim()}${target.exampleZh.trim() ? `（${target.exampleZh.trim()}）` : ""}`);
  }
  return {
    subject: "英文",
    type: "single",
    stem,
    options,
    answer,
    acceptedAnswers: [...answer],
    synonyms: [],
    variants: [],
    acceptableTranslations: [],
    explanation: explanationParts.join(" "),
    difficulty: requirements.difficulty || "normal",
    topic: "英文段考單字",
    chapter: "",
    unit: context.unitTitles.join("、"),
    learningPoint: `段考單字：${target.word}${wordLabel}`,
    aiConfidence: 0,
    sourceType: "vocab_generated",
    sourceMetadata: {
      vocabGeneration: true,
      vocabSetId: context.setId,
      vocabSetTitle: context.setTitle,
      vocabUnitIds: context.unitIds,
      vocabUnitTitles: context.unitTitles,
      vocabWordId: target.id,
      vocabWord: target.word,
      examHubId: context.examHubId,
      questionType: planItem.type,
    },
    analysis: {
      targetWord: target.word,
      targetMeaning: target.meaning,
      partOfSpeech: target.partOfSpeech,
      questionType: planItem.type,
      distractorWords: distractors.map((word) => word.word),
    },
  };
}

export function validateVocabDraft(
  draft: ExamQuestionDraft,
  materialWords: VocabWordInput[],
  requirements: ExamGenerationRequirements,
) {
  const parsed = parseExamQuestionDraft(draft);
  if (!parsed.ok) return { ok: false as const, errors: parsed.errors };
  const quality = qualityCheckDraft(parsed.draft, requirements);
  const sourceSupport = checkSourceSupport(parsed.draft, buildVocabMaterialText(materialWords));
  const ok = quality.passed && sourceSupport.status !== "unsupported";
  return { ok, draft: parsed.draft, quality: { ...quality, sourceSupport }, sourceSupport };
}
