import { z } from "zod";
import { runAiJson } from "./ai";
import { subjectStrategy } from "./subject-strategies";

export type ExamGenerationRequirements = {
  educationLevel: string;
  schoolName: string;
  grade: number;
  subject: string;
  examNumber: string;
  chapters: string[];
  units: string[];
  vocabularyRange: string[];
  questionTypes: string[];
  difficulty: string;
};

export type ExamQuestionDraft = {
  subject: string;
  type: string;
  stem: string;
  options: string[];
  answer: string[];
  acceptedAnswers: string[];
  synonyms: string[];
  variants: string[];
  acceptableTranslations: string[];
  explanation: string;
  difficulty: string;
  topic: string;
  chapter: string;
  unit: string;
  learningPoint: string;
  aiConfidence: number;
  sourceType: string;
  sourceMetadata: Record<string, unknown>;
  analysis: Record<string, unknown>;
};

/**
 * Structured-output schema for an AI-generated exam question draft.
 *
 * Mirrors ExamQuestionDraft. Only subject/type/stem are strictly required:
 * every other field falls back to a safe default so a model that omits an
 * optional field (or returns the wrong JSON type for one) does not lose the
 * whole item. A reply that fails here reports the exact field instead of
 * the old generic AI_EMPTY_QUESTION_OUTPUT, and generateExamQuestion retries
 * it once with the field errors fed back to the model.
 */
export const examQuestionDraftSchema = z.looseObject({
  subject: z.string().trim().min(1),
  type: z.string().trim().min(1),
  stem: z.string().trim().min(1),
  options: z.array(z.string()).catch([]),
  answer: z.array(z.string()).catch([]),
  acceptedAnswers: z.array(z.string()).catch([]),
  synonyms: z.array(z.string()).catch([]),
  variants: z.array(z.string()).catch([]),
  acceptableTranslations: z.array(z.string()).catch([]),
  explanation: z.string().catch(""),
  difficulty: z.string().catch(""),
  topic: z.string().catch(""),
  chapter: z.string().catch(""),
  unit: z.string().catch(""),
  learningPoint: z.string().catch(""),
  aiConfidence: z.coerce.number().catch(0),
  sourceType: z.string().catch(""),
  sourceMetadata: z.record(z.string(), z.unknown()).catch({}),
  analysis: z.record(z.string(), z.unknown()).catch({}),
}).refine(
  (draft) => draft.type !== "single" || draft.options.filter((option) => option.trim()).length >= 4,
  { message: "single 選擇題至少需要 4 個選項", path: ["options"] },
);

export function parseExamQuestionDraft(raw: unknown): { ok: true; draft: ExamQuestionDraft } | { ok: false; errors: string } {
  const result = examQuestionDraftSchema.safeParse(raw);
  if (result.success) return { ok: true, draft: result.data };
  const errors = result.error.issues
    .map((issue) => `${issue.path.length ? issue.path.join(".") : "(root)"}: ${issue.message}`)
    .join("；");
  return { ok: false, errors };
}

export type SourceSupportStatus = "supported" | "unsupported" | "unchecked";

export type SourceSupport = {
  status: SourceSupportStatus;
  sources: Array<"material" | "bank">;
  checkedAnswers: number;
  supportedAnswers: number;
  unsupportedAnswers: string[];
  detail: string;
};

function normalizeForSourceCheck(value: string): string {
  return value.toLocaleLowerCase().replace(/[^\p{L}\p{N}]+/gu, "");
}

function isCheckableAnswer(value: string): boolean {
  return normalizeForSourceCheck(value).length >= 2;
}

/**
 * Deterministic source-citation check (no web search, no paid service).
 *
 * Verifies each checkable answer against the provided material text and the
 * cited bank questions: the normalized answer must appear verbatim in one
 * of the sources. Answers that are option letters (A/B/C/D) or shorter than
 * two normalized characters cannot be checked this way and yield
 * "unchecked". An unsupported answer never drops the draft — drafts await
 * admin review anyway — it only adds a per-question source-support signal
 * (see SourceSupport) so the reviewer can spot AI-invented facts.
 */
export function checkSourceSupport(
  draft: Partial<ExamQuestionDraft>,
  materialText: string,
  candidates: Array<Record<string, unknown>> = [],
): SourceSupport {
  const answers = Array.from(new Set([
    ...(draft.answer ?? []),
    ...(draft.acceptedAnswers ?? []),
  ].map((item) => String(item).trim()).filter(Boolean)));
  const material = normalizeForSourceCheck(materialText.slice(0, 12000));
  const bank = normalizeForSourceCheck(
    candidates.map((item) => `${String(item.stem ?? "")}｜${JSON.stringify(item.answer ?? [])}`).join("\n"),
  );
  if (!material && !bank) {
    return { status: "unchecked", sources: [], checkedAnswers: 0, supportedAnswers: 0, unsupportedAnswers: [], detail: "未提供可查核的材料或題庫來源，無法驗證答案出處。" };
  }
  const checkable = answers.filter(isCheckableAnswer);
  if (checkable.length === 0) {
    return { status: "unchecked", sources: [], checkedAnswers: 0, supportedAnswers: 0, unsupportedAnswers: [], detail: "答案為選項代號或過短，無法以來源文字查核。" };
  }
  const sources = new Set<"material" | "bank">();
  const unsupported: string[] = [];
  let supported = 0;
  for (const answer of checkable) {
    const normalized = normalizeForSourceCheck(answer);
    const inMaterial = material.includes(normalized);
    const inBank = bank.includes(normalized);
    if (inMaterial) sources.add("material");
    if (inBank) sources.add("bank");
    if (inMaterial || inBank) supported += 1;
    else unsupported.push(answer.slice(0, 40));
  }
  if (unsupported.length === 0) {
    const sourceLabel = `${sources.has("material") ? "上傳材料" : ""}${sources.has("material") && sources.has("bank") ? "與" : ""}${sources.has("bank") ? "題庫題目" : ""}`;
    return { status: "supported", sources: [...sources], checkedAnswers: checkable.length, supportedAnswers: supported, unsupportedAnswers: [], detail: `答案皆可在${sourceLabel}中找到出處。` };
  }
  return {
    status: "unsupported",
    sources: [...sources],
    checkedAnswers: checkable.length,
    supportedAnswers: supported,
    unsupportedAnswers: unsupported.slice(0, 3),
    detail: `有 ${unsupported.length} 個答案在材料與題庫中找不到出處，請管理員審核是否為 AI 自行推論的內容。`,
  };
}

function optionLetters(count: number) {
  return Array.from({ length: count }, (_, index) => String.fromCharCode(65 + index));
}

export function qualityCheckDraft(draft: Partial<ExamQuestionDraft>, requirements: ExamGenerationRequirements, existingStems: string[] = []) {
  const options = Array.isArray(draft.options) ? draft.options.map(String).map((x) => x.trim()).filter(Boolean) : [];
  const normalizedOptions = options.map((x) => x.toLocaleLowerCase().replace(/\s+/g, " "));
  const duplicateOptions = new Set(normalizedOptions).size !== normalizedOptions.length;
  const answer = Array.isArray(draft.answer) ? draft.answer.map(String).filter(Boolean) : [];
  const answerExists = answer.length > 0 && answer.every((item) => options.includes(item) || optionLetters(options.length).includes(item) || Boolean(draft.acceptedAnswers?.includes(item)));
  const stem = String(draft.stem ?? "").trim();
  const normalizedStem = stem.toLocaleLowerCase().replace(/\s+/g, " ");
  const duplicateQuestion = existingStems.some((item) => item.toLocaleLowerCase().replace(/\s+/g, " ") === normalizedStem);
  const qualitySignals = [
    ["complete", Boolean(stem && draft.explanation?.trim() && draft.learningPoint?.trim())],
    ["answer_present", answer.length > 0 || (draft.acceptedAnswers?.length ?? 0) > 0],
    ["answer_exists", answer.length === 0 || answerExists],
    ["options_unique", !duplicateOptions],
    ["option_count", draft.type === "single" ? options.length >= 4 : true],
    ["scope_subject", draft.subject === requirements.subject],
    ["scope_difficulty", !draft.difficulty || draft.difficulty === requirements.difficulty],
    ["not_duplicate", !duplicateQuestion],
    ["not_template", !/這題考察|單字理解能力|根據題目可知/.test(`${draft.analysis?.summary ?? ""}${draft.explanation ?? ""}`)],
    ["deep_analysis", Boolean(draft.analysis && Object.keys(draft.analysis).length >= 3)],
  ] as const;
  const failed = qualitySignals.filter(([, passed]) => !passed).map(([name]) => name);
  const answerConflict = Boolean(draft.analysis && String(draft.analysis.answerConflict ?? "") === "ANSWER_CONFLICT");
  return { passed: failed.length === 0 && !answerConflict, failed, answerConflict, duplicateOptions, duplicateQuestion, score: Math.round((qualitySignals.filter(([, passed]) => passed).length / qualitySignals.length) * 100), checks: Object.fromEntries(qualitySignals) };
}

export async function generateExamQuestion(params: { requirements: ExamGenerationRequirements; itemIndex: number; candidates: Array<Record<string, unknown>>; materialText: string; userId: string; sourcePolicy: Record<string, unknown> }) {
  const { requirements, itemIndex, candidates, materialText, userId, sourcePolicy } = params;
  const candidateText = candidates.length ? candidates.map((item, index) => `${index + 1}. ${String(item.stem ?? "")}｜答案：${JSON.stringify(item.answer ?? [])}`).join("\n") : "（沒有可引用的既有題目）";
  const basePrompt = `你是 StudyNova 段考命題與品質審查專家。這是第 ${itemIndex + 1} 題，必須依正式範圍命題，不得把干擾選項當正式範圍。\n正式範圍：${JSON.stringify(requirements)}\n來源策略：${JSON.stringify(sourcePolicy)}\n可引用總題庫題目（只能引用、改寫或避開重複，不可假造來源）：\n${candidateText.slice(0, 12000)}\n上傳材料（只可使用提供內容）：\n${materialText.slice(0, 12000)}\n${subjectStrategy(requirements.subject)}\n請生成一題真正對應範圍的題目。選擇題至少四個自然且合理的選項，不能只是同義詞替換，不能重複，不能有明顯答案提示。英文題必須填 acceptedAnswers、synonyms、variants、acceptableTranslations；中文翻譯不能只接受單一固定答案。請為本題個別深度分析，不得使用通用模板：數學必須分析公式、步驟、計算、驗算與常見錯誤；英文分析文法、語境、詞性、搭配、干擾選項；自然分析概念、原理、因果、實驗或圖表；社會分析歷史／地理／公民資料；國文分析字詞、文意、修辭或閱讀理解。若題庫答案與獨立推導答案衝突，analysis.answerConflict 必須為 ANSWER_CONFLICT，絕對不要覆蓋既有答案。只輸出 JSON。`;
  // A malformed reply used to throw AI_EMPTY_QUESTION_OUTPUT and lose the
  // whole item (the background runner only retries transient errors). Now
  // the reply is validated with zod first: on a schema failure the exact
  // field errors are fed back to the model and the generation is retried
  // once before giving up with a precise AI_QUESTION_SCHEMA_INVALID error.
  const maxAttempts = 2;
  let draft: ExamQuestionDraft | null = null;
  let provider = "";
  let model = "";
  let lastSchemaErrors = "";
  for (let attempt = 0; attempt < maxAttempts; attempt += 1) {
    const prompt = attempt === 0
      ? basePrompt
      : `${basePrompt}\n\n上一次回傳的 JSON 未通過結構驗證（${lastSchemaErrors}），請修正以下欄位後只輸出符合結構的 JSON，不要輸出其他文字。`;
    const response = await runAiJson<Partial<ExamQuestionDraft>>({
      feature: "exam_question_generation",
      userId,
      system: "你負責產生待管理員審核的段考題目，絕不發布。輸出必須是合法 JSON。",
      parts: [{ kind: "text", text: prompt }],
      maxOutputTokens: 4200,
      temperature: 0.25,
    }, {});
    const parsed = parseExamQuestionDraft(response.data);
    if (parsed.ok) {
      draft = parsed.draft;
      provider = response.meta.provider;
      model = response.meta.model;
      break;
    }
    lastSchemaErrors = parsed.errors;
  }
  if (!draft) {
    throw new Error(`AI_QUESTION_SCHEMA_INVALID: AI 回傳的題目結構不完整（${lastSchemaErrors}），請稍後重試或改用上傳原卷分析。`);
  }
  const generatedStem = draft.stem.trim();
  const generatedOptions = draft.options.filter((value) => String(value).trim());
  if (!generatedStem || (draft.type === "single" && generatedOptions.length < 4)) {
    throw new Error("AI_EMPTY_QUESTION_OUTPUT: AI 沒有回傳完整題幹與選項，請稍後重試或改用上傳原卷分析。");
  }
  const baseDraft = { ...draft, sourceType: draft.sourceType || "ai_generated", sourceMetadata: { ...(draft.sourceMetadata ?? {}), provider, model, itemIndex } };
  const quality = qualityCheckDraft(baseDraft, requirements, candidates.map((item) => String(item.stem ?? "")));
  const sourceSupport = checkSourceSupport(baseDraft, materialText, candidates);
  const finalDraft = { ...baseDraft, sourceMetadata: { ...baseDraft.sourceMetadata, sourceSupport } };
  return { draft: finalDraft, quality: { ...quality, sourceSupport }, sourceSupport, provider, model };
}
