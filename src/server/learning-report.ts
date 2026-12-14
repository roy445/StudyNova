// Per-attempt learning report (Wei 2026-12-13 23:27): after a student finishes
// a timed exam, they get a detailed learning report — per-question 詳解,
// weakness analysis, highlights/key points — exportable as images (PNG
// cards), PDF, Markdown or TXT.
//
// Honesty rules (standing):
// - Everything comes from the student's REAL attempt data. Nothing is
//   invented: no fake scores, no fabricated explanations.
// - 詳解 sourcing: `questions.explanation` is the only stored explanation.
//   The 23 semester papers + 5 GSAT papers store only a minimal answer
//   fact there ("正確答案：(X)…"), NOT a detailed explanation. The review
//   shows that fact under 「正確答案」 and honestly says 「尚無詳細解析」
//   when there is no detailed text. Detailed 詳解 live in the source
//   PDFs (GSAT 參考答案暨詳解 / mock-exam 詳解) but were never imported
//   into the DB — importing them is a separate data job, not done here.
//   Since Wei 2026-12-14, a missing detailed 詳解 can be AI-generated on
//   the student's explicit tap, cached on the question and labelled
//   「AI生成」 in every surface (page, cards, PDF, MD/TXT) — see
//   post-exam-analysis.ts. Per-attempt 評語 live in
//   metadata.postExamAnalysis.
// - Weakness analysis needs enough data (>= 3 answered questions in a
//   group); otherwise the report says the sample is too small.
// - Charts are drawn from the real attempt numbers; a chart with too
//   little data says so instead of faking a shape.
//
// Persistence: per-question results are stored in
// `examHubUsageLogs.metadata.perQuestion` at submit time (no migration —
// the metadata column is jsonb). Attempts completed before this change
// have no per-question data; the report then shows aggregate scores plus
// the questions with correct answers as a reference, labelled honestly.

import { and, asc, eq } from "drizzle-orm";
import { PDFDocument, rgb, type PDFFont, type PDFPage } from "pdf-lib";
import JSZip from "jszip";
import sharp from "sharp";
import { readFile } from "node:fs/promises";
import { join } from "node:path";
import { db } from "@/db";
import { examHubs, examHubUsageLogs, questions, userSettings, users } from "@/db/schema";
import { formatTaipeiDate, formatTaipeiDateTime } from "@/lib/date-time";
import { assertCjkGlyphCoverage, embedCjkFont, sanitizeTextForCjkPdf, validateCjkFont, withCjkSvgFont } from "./cjk-font";
import { fail, notFound } from "./core";
import { logoBuffer } from "./logo-watermark";
import { wrapLine } from "./note-text";
import { essayMaxPoints, translationMaxPoints, translationReferenceAnswer } from "./exam-scoring";
import type { TranslationJudgment } from "./translation-judging";
import { gradeLabel } from "./analysis-export";
import {
  hasDetailedExplanation as hasDetailedExplanationText,
  isMinimalExplanation as isMinimalExplanationText,
  resolveExplanation,
  type ExplanationSource,
} from "@/lib/explanation-source";
import { parseStoredPostExamAnalysis } from "./post-exam-analysis";

export const REPORT_MIN_GROUP_SIZE = 3;
export const REPORT_WEAKNESS_THRESHOLD = 60;

export const QUESTION_TYPE_LABELS: Record<string, string> = {
  single: "單選題",
  multiple: "多選題",
  fill: "填空題",
  truefalse: "是非題",
  short: "簡答題",
  reading: "閱讀題",
  translation: "翻譯題",
  essay: "作文",
};

export function questionTypeLabel(type: string): string {
  return QUESTION_TYPE_LABELS[type] ?? type;
}

export type StoredPerQuestion = {
  questionId: string;
  number: number;
  type: string;
  topic: string;
  answered: boolean;
  correct: boolean | null;
  earnedPoints: number;
  points: number;
  studentAnswer: string | string[];
  correctAnswer: string[];
  blankAnswers?: string[][];
  isFreePoint?: boolean;
};

export type ReportQuestion = StoredPerQuestion & {
  stem: string;
  options: string[];
  images: Array<{ src: string; alt: string }>;
  explanation: string;
  hasDetailedExplanation: boolean;
  // Where the detailed text came from: official 詳解, cached AI生成, or
  // none (only the minimal answer fact). Always labelled for students.
  explanationSource: ExplanationSource;
  // Per-student 評語 for this attempt (AI-generated, stored on the
  // attempt); null until generated.
  comment: string | null;
  // Set when AI 解析 cannot be generated reliably (image-only question).
  analysisUnavailable: string | null;
  section: string;
  // Translation questions: official reference answer from the key.
  referenceAnswer?: string;
  // Translation questions: max points (4 by default, metadata override).
  translationMaxPoints?: number;
  // Essay questions: rubric text from metadata, or the detailed
  // explanation when it carries the rubric. Empty when unknown.
  rubric?: string;
  // Essay questions: paper scale from metadata (GSAT 20), while stored
  // question.points is 0 because essays never enter the auto total.
  essayMaxPoints?: number;
};

export type TypeBreakdown = {
  type: string;
  label: string;
  count: number;
  answered: number;
  correct: number;
  accuracy: number | null;
  earnedPoints: number;
  points: number;
};

export type WeaknessItem = {
  kind: "type" | "unit";
  label: string;
  count: number;
  correct: number;
  accuracy: number;
};

export type ReportTranslation = {
  questionId: string;
  number: number;
  studentAnswer: string;
  referenceAnswer: string;
  maxPoints: number;
  score: number | null;
  reason: string | null;
  comment: string | null;
  status: string;
};

export type ReportEssay = {
  questionId: string;
  number: number;
  studentAnswer: string;
  rubric: string;
  maxPoints: number;
};

export type LearningReport = {
  hub: { id: string; name: string; examNumber: string; grade: number; educationLevel: string; targetScore: number };
  student: { displayName: string; novaId: string; gradeLabel: string };
  attempt: {
    sessionId: string;
    startedAt: string | null;
    completedAt: string | null;
    durationSeconds: number;
    score: number | null;
    total: number | null;
    percentage: number | null;
    translationScore: number | null;
    translationTotal: number;
    combinedScore: number | null;
    combinedTotal: number | null;
    hasPerQuestion: boolean;
  };
  totals: { questionCount: number; autoCount: number; answeredCount: number; correctCount: number; wrongCount: number; unansweredCount: number; accuracy: number | null };
  breakdown: TypeBreakdown[];
  charts: {
    perTypeAccuracy: Array<{ label: string; value: number }>;
    outcomeSplit: Array<{ label: string; value: number }>;
    weaknessBars: Array<{ label: string; value: number }>;
  };
  weakness: WeaknessItem[];
  weaknessNote: string | null;
  highlights: string[];
  questions: ReportQuestion[];
  wrongQuestions: ReportQuestion[];
  translations: ReportTranslation[];
  essays: ReportEssay[];
  generatedAt: string;
};

export const isMinimalExplanation = isMinimalExplanationText;
export const hasDetailedExplanation = hasDetailedExplanationText;

/** Image-only questions cannot be AI-explained reliably (the AI cannot
 *  see the figure), so generation is refused with this honest note. */
export const ANALYSIS_IMAGE_ONLY_NOTE =
  "這題需要看原卷圖片才能解析，AI 無法可靠產生解析；請對照正確答案與原卷檢討。";

export function analysisUnavailableNote(question: {
  stem: string;
  images: Array<{ src: string; alt: string }>;
}): string | null {
  if (!question.stem.trim()) return ANALYSIS_IMAGE_ONLY_NOTE;
  if (question.images.length > 0 && question.stem.trim().length < 40) return ANALYSIS_IMAGE_ONLY_NOTE;
  return null;
}

/** Export label: AI text is always marked AI生成， official as 官方詳解. */
export function labelledExplanation(q: Pick<ReportQuestion, "explanation" | "explanationSource" | "hasDetailedExplanation" | "analysisUnavailable">): string {
  if (q.explanationSource === "ai") return `解析（AI生成）：${q.explanation}`;
  if (q.explanationSource === "official") return `解析（官方詳解）：${q.explanation}`;
  if (q.analysisUnavailable) return q.analysisUnavailable;
  return q.explanation.trim() ? `尚無詳細解析（${q.explanation.trim()}）` : "尚無詳細解析";
}

export function escapeXml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

/** Truncate to a character budget, keeping whole words where possible. */
export function truncateText(value: string, maxChars: number): string {
  const text = (value ?? "").replace(/\s+/g, " ").trim();
  if (text.length <= maxChars) return text;
  return `${text.slice(0, Math.max(0, maxChars - 1)).trimEnd()}…`;
}

/**
 * Wrap text into lines by estimated display width (CJK char = 1 unit,
 * Latin char ≈ 0.55 units). Returns at most maxLines lines; the last line
 * gets an ellipsis when text is cut. Used for SVG text (no CSS wrapping).
 * Walks char by char so a long run of CJK with no spaces still wraps —
 * splitting on spaces alone leaves a spaceless sentence on one line.
 */
export function wrapSvgLines(text: string, maxUnitsPerLine: number, maxLines: number): string[] {
  const clean = (text ?? "").replace(/\s+/g, " ").trim();
  if (!clean) return [];
  const widthOf = (char: string) => (char.codePointAt(0)! > 0x2e7f ? 1 : 0.55);
  const lines: string[] = [];
  const chars = Array.from(clean);
  let current = "";
  let currentWidth = 0;
  let truncated = false;
  let i = 0;
  const flush = () => {
    if (lines.length < maxLines) lines.push(current);
    current = "";
    currentWidth = 0;
  };
  while (i < chars.length) {
    if (lines.length >= maxLines) {
      truncated = true;
      break;
    }
    const ch = chars[i];
    const w = widthOf(ch);
    if (currentWidth + w > maxUnitsPerLine) {
      // Prefer breaking at the last space inside this line; otherwise
      // break mid-word (a spaceless CJK run has no space to break at).
      const lastSpace = current.lastIndexOf(" ");
      if (lastSpace > 0) {
        lines.push(current.slice(0, lastSpace));
        current = current.slice(lastSpace + 1);
        currentWidth = Array.from(current).reduce((sum, c) => sum + widthOf(c), 0);
        if (lines.length >= maxLines) {
          truncated = true;
          break;
        }
        continue;
      }
      flush();
      if (lines.length >= maxLines) {
        truncated = true;
        break;
      }
      continue;
    }
    current += ch;
    currentWidth += w;
    i += 1;
  }
  if (!truncated && current && lines.length < maxLines) lines.push(current);
  if (truncated && lines.length > 0) {
    const last = lines[lines.length - 1];
    lines[lines.length - 1] = last.length > 1 ? `${last.slice(0, -1)}…` : "…";
  }
  return lines;
}

function formatAnswer(value: string | string[] | undefined): string {
  if (Array.isArray(value)) return value.filter(Boolean).join("、") || "未作答";
  return value && value.trim() ? value : "未作答";
}

function accuracyOf(correct: number, total: number): number | null {
  if (total <= 0) return null;
  return Math.round((correct / total) * 100);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function parseStoredPerQuestion(metadata: Record<string, unknown>): StoredPerQuestion[] {
  const raw = metadata.perQuestion;
  if (!Array.isArray(raw)) return [];
  return raw
    .filter((item): item is Record<string, unknown> => isRecord(item) && typeof item.questionId === "string")
    .map((item, index) => ({
      questionId: item.questionId as string,
      number: typeof item.number === "number" ? item.number : index + 1,
      type: typeof item.type === "string" ? item.type : "single",
      topic: typeof item.topic === "string" ? item.topic : "",
      answered: item.answered === true,
      correct: typeof item.correct === "boolean" ? item.correct : null,
      earnedPoints: typeof item.earnedPoints === "number" ? item.earnedPoints : 0,
      points: typeof item.points === "number" ? item.points : 0,
      studentAnswer: Array.isArray(item.studentAnswer) ? (item.studentAnswer as unknown[]).map(String) : String(item.studentAnswer ?? ""),
      correctAnswer: Array.isArray(item.correctAnswer) ? (item.correctAnswer as unknown[]).map(String) : [],
      blankAnswers: Array.isArray(item.blankAnswers) ? (item.blankAnswers as unknown[]).map((row) => (Array.isArray(row) ? row.map(String) : [])) : undefined,
      isFreePoint: item.isFreePoint === true,
    }));
}

export type ReportQuestionInput = {
  id: string;
  type: string;
  topic: string;
  stem: string;
  options: string[];
  answer: string[];
  explanation: string;
  points: number;
  metadata: Record<string, unknown>;
  images: Array<{ src: string; alt: string }>;
};

export type BuildReportInput = {
  hub: { id: string; name: string; examNumber: string; grade: number; educationLevel: string; targetScore: number };
  student: { displayName: string; novaId: string; gradeLabel: string };
  attempt: {
    sessionId: string;
    startedAt: Date | null;
    completedAt: Date | null;
    durationSeconds: number;
    score: number | null;
    total: number | null;
    metadata: Record<string, unknown>;
  };
  questions: ReportQuestionInput[];
};

/**
 * Pure builder: turns one completed attempt + its questions into the full
 * report model. No DB, no AI — every number comes from the attempt.
 */
export function buildLearningReport(input: BuildReportInput): LearningReport {
  const { hub, student, attempt } = input;
  const stored = parseStoredPerQuestion(attempt.metadata);
  const storedById = new Map(stored.map((row) => [row.questionId, row]));
  const judgments = (Array.isArray(attempt.metadata.translationJudgments) ? attempt.metadata.translationJudgments : []) as TranslationJudgment[];
  const judgmentById = new Map(judgments.map((row) => [row.questionId, row]));
  const postExamComments = parseStoredPostExamAnalysis(attempt.metadata).items;
  const storedEssays = (Array.isArray(attempt.metadata.essays) ? attempt.metadata.essays : []) as Array<{ questionId: string; studentAnswer: string }>;
  const essayAnswerById = new Map(storedEssays.map((row) => [row.questionId, String(row.studentAnswer ?? "")]));

  const questions: ReportQuestion[] = input.questions.map((question, index) => {
    const row = storedById.get(question.id);
    const section = typeof question.metadata.section === "string" ? (question.metadata.section as string) : "";
    const scoringInput = { type: question.type, points: question.points, answer: question.answer, options: question.options, metadata: question.metadata };
    const rubricRaw = question.metadata.rubric;
    const resolved = resolveExplanation(question);
    return {
      questionId: question.id,
      number: row?.number ?? index + 1,
      type: question.type,
      topic: question.topic,
      answered: row?.answered ?? false,
      correct: row?.correct ?? null,
      earnedPoints: row?.earnedPoints ?? 0,
      points: row?.points ?? question.points,
      studentAnswer: row?.studentAnswer ?? "",
      correctAnswer: row?.correctAnswer ?? question.answer,
      blankAnswers: row?.blankAnswers,
      isFreePoint: row?.isFreePoint ?? (question.metadata as Record<string, unknown>).freePoint === true,
      stem: question.stem,
      options: question.options,
      images: question.images,
      explanation: resolved.text,
      hasDetailedExplanation: resolved.hasDetailed,
      explanationSource: resolved.source,
      comment: postExamComments[question.id]?.comment ?? null,
      analysisUnavailable:
        question.type === "translation" || question.type === "essay"
          ? null
          : analysisUnavailableNote(question),
      section,
      referenceAnswer: question.type === "translation" ? translationReferenceAnswer(scoringInput, question.explanation) : undefined,
      translationMaxPoints: question.type === "translation" ? translationMaxPoints(scoringInput) : undefined,
      essayMaxPoints: question.type === "essay" ? essayMaxPoints(scoringInput) : undefined,
      rubric:
        question.type === "essay"
          ? typeof rubricRaw === "string" && rubricRaw.trim()
            ? rubricRaw.trim()
            : hasDetailedExplanation(question.explanation)
              ? question.explanation.trim()
              : ""
          : undefined,
    };
  });

  // Auto-scored questions only (translation/essay are judged separately).
  const auto = questions.filter((q) => q.type !== "translation" && q.type !== "essay");
  const answeredAuto = auto.filter((q) => q.answered);
  const correctAuto = auto.filter((q) => q.correct === true);
  const wrongAuto = auto.filter((q) => q.answered && q.correct === false);
  const unansweredAuto = auto.filter((q) => !q.answered);

  // Per-type breakdown (auto-scored types only; translation/essay get their
  // own sections below and must not be folded into an accuracy %).
  const byType = new Map<string, { count: number; answered: number; correct: number; earnedPoints: number; points: number }>();
  for (const q of auto) {
    const entry = byType.get(q.type) ?? { count: 0, answered: 0, correct: 0, earnedPoints: 0, points: 0 };
    entry.count += 1;
    if (q.answered) entry.answered += 1;
    if (q.correct === true) entry.correct += 1;
    entry.earnedPoints += q.earnedPoints;
    entry.points += q.points;
    byType.set(q.type, entry);
  }
  const breakdown: TypeBreakdown[] = [...byType.entries()].map(([type, entry]) => ({
    type,
    label: questionTypeLabel(type),
    count: entry.count,
    answered: entry.answered,
    correct: entry.correct,
    accuracy: accuracyOf(entry.correct, entry.answered),
    earnedPoints: entry.earnedPoints,
    points: entry.points,
  }));

  // Weakness: groups with enough answered questions and low accuracy.
  // Group by unit (GSAT section, e.g. 詞彙題 / 克漏字) when it varies,
  // otherwise by question type. A group only counts with >= 3 answered.
  const unitOf = (q: ReportQuestion) => q.section || q.topic || questionTypeLabel(q.type);
  const units = new Map<string, { count: number; answered: number; correct: number }>();
  for (const q of auto) {
    const key = unitOf(q);
    const entry = units.get(key) ?? { count: 0, answered: 0, correct: 0 };
    entry.count += 1;
    if (q.answered) entry.answered += 1;
    if (q.correct === true) entry.correct += 1;
    units.set(key, entry);
  }
  const unitGroups = [...units.entries()]
    .filter(([, entry]) => entry.answered >= REPORT_MIN_GROUP_SIZE)
    .map(([label, entry]) => ({ kind: "unit" as const, label, count: entry.count, correct: entry.correct, accuracy: accuracyOf(entry.correct, entry.answered) ?? 0 }));
  const typeGroups = breakdown
    .filter((entry) => entry.answered >= REPORT_MIN_GROUP_SIZE)
    .map((entry) => ({ kind: "type" as const, label: entry.label, count: entry.count, correct: entry.correct, accuracy: entry.accuracy ?? 0 }));
  const weakUnits = unitGroups.filter((g) => g.accuracy < REPORT_WEAKNESS_THRESHOLD).sort((a, b) => a.accuracy - b.accuracy);
  const weakTypes = typeGroups.filter((g) => g.accuracy < REPORT_WEAKNESS_THRESHOLD).sort((a, b) => a.accuracy - b.accuracy);
  // Prefer unit-level weakness when units actually vary; otherwise type-level.
  const hasVariedUnits = units.size > 1;
  const weakness = (hasVariedUnits ? weakUnits : weakTypes).slice(0, 5);
  let weaknessNote: string | null = null;
  if (!stored.length) {
    weaknessNote = "這次作答未記錄逐題結果，無法分析弱點；下次作答後會自動產生弱點分析。";
  } else if (auto.length === 0) {
    weaknessNote = "這份試卷沒有自動計分的題目，無法分析弱點。";
  } else if (breakdown.every((entry) => entry.answered < REPORT_MIN_GROUP_SIZE)) {
    weaknessNote = "每種題型的作答題數都不到 3 題，樣本太少，無法判斷弱點。";
  } else if (weakness.length === 0) {
    weaknessNote = "這次沒有明顯弱點，各題型正確率都在六成以上。";
  }

  // Highlights / key takeaways — all derived from this attempt's numbers.
  const highlights: string[] = [];
  const strongTypes = typeGroups.filter((g) => g.accuracy >= 80).sort((a, b) => b.accuracy - a.accuracy);
  if (strongTypes.length) {
    const best = strongTypes[0];
    highlights.push(`最拿手：${best.label}正確率 ${best.accuracy}%（${best.correct}/${best.count} 題）`);
  }
  if (weakness.length) {
    const worst = weakness[0];
    highlights.push(`最需要加強：${worst.label}正確率只有 ${worst.accuracy}%（${worst.correct}/${worst.count} 題），建議優先複習這個部分。`);
  }
  const wrongTopics = new Map<string, number>();
  for (const q of wrongAuto) wrongTopics.set(unitOf(q), (wrongTopics.get(unitOf(q)) ?? 0) + 1);
  const topWrong = [...wrongTopics.entries()].sort((a, b) => b[1] - a[1])[0];
  if (topWrong && topWrong[1] >= 2) highlights.push(`錯最多的是「${topWrong[0]}」，共錯 ${topWrong[1]} 題。`);
  if (wrongAuto.length === 0 && auto.length > 0 && stored.length > 0) highlights.push("自動計分題全部答對，表現非常好。");
  if (attempt.durationSeconds > 0 && auto.length > 0) {
    const perQuestion = Math.round(attempt.durationSeconds / Math.max(1, answeredAuto.length));
    highlights.push(`本次用時 ${Math.floor(attempt.durationSeconds / 60)} 分 ${attempt.durationSeconds % 60} 秒，平均每題約 ${perQuestion} 秒。`);
  }

  // Translations (judged separately, 0.5 steps, never folded into the auto total).
  const translationQuestions = questions.filter((q) => q.type === "translation");
  const translations: ReportTranslation[] = translationQuestions.map((q) => {
    const judgment = judgmentById.get(q.questionId);
    return {
      questionId: q.questionId,
      number: q.number,
      studentAnswer: formatAnswer(q.studentAnswer),
      referenceAnswer: q.referenceAnswer ?? "",
      maxPoints: q.translationMaxPoints ?? 4,
      score: judgment?.status === "judged" ? (judgment.score ?? null) : null,
      reason: judgment?.reason ?? null,
      comment: judgment?.comment ?? null,
      status: judgment?.status ?? "unjudged",
    };
  });
  const judgedTranslations = translations.filter((t) => t.status === "judged");
  const translationScore = judgedTranslations.length ? judgedTranslations.reduce((sum, t) => sum + (t.score ?? 0), 0) : null;
  const translationTotal = translationQuestions.length * 4;
  const combinedScore =
    attempt.score !== null && judgedTranslations.length === translationQuestions.length && translationQuestions.length > 0
      ? attempt.score + (translationScore ?? 0)
      : null;
  const combinedTotal =
    attempt.total !== null && translationQuestions.length > 0 ? attempt.total + translationTotal : null;

  const essays: ReportEssay[] = questions
    .filter((q) => q.type === "essay")
    .map((q) => ({
      questionId: q.questionId,
      number: q.number,
      studentAnswer: essayAnswerById.get(q.questionId) ?? formatAnswer(q.studentAnswer),
      rubric: q.rubric ?? "",
      maxPoints: q.essayMaxPoints ?? q.points,
    }));

  const wrongQuestions = wrongAuto.sort((a, b) => a.number - b.number);

  return {
    hub,
    student,
    attempt: {
      sessionId: attempt.sessionId,
      startedAt: attempt.startedAt ? attempt.startedAt.toISOString() : null,
      completedAt: attempt.completedAt ? attempt.completedAt.toISOString() : null,
      durationSeconds: attempt.durationSeconds,
      score: attempt.score,
      total: attempt.total,
      percentage: attempt.score !== null && attempt.total ? Math.round((attempt.score / attempt.total) * 100) : null,
      translationScore,
      translationTotal,
      combinedScore,
      combinedTotal,
      hasPerQuestion: stored.length > 0,
    },
    totals: {
      questionCount: questions.length,
      autoCount: auto.length,
      answeredCount: answeredAuto.length,
      correctCount: correctAuto.length,
      wrongCount: wrongAuto.length,
      unansweredCount: unansweredAuto.length,
      accuracy: accuracyOf(correctAuto.length, answeredAuto.length),
    },
    breakdown,
    charts: {
      perTypeAccuracy: breakdown.filter((b) => b.accuracy !== null).map((b) => ({ label: b.label, value: b.accuracy ?? 0 })),
      outcomeSplit: [
        { label: "答對", value: correctAuto.length },
        { label: "答錯", value: wrongAuto.length },
        { label: "未作答", value: unansweredAuto.length },
      ],
      weaknessBars: weakness.map((w) => ({ label: w.label, value: w.accuracy })),
    },
    weakness,
    weaknessNote,
    highlights: highlights.slice(0, 5),
    questions,
    wrongQuestions,
    translations,
    essays,
    generatedAt: new Date().toISOString(),
  };
}

// ---------------------------------------------------------------------------
// SVG charts (server-rendered, real data only)
// ---------------------------------------------------------------------------

const CHART_COLORS = ["#0e9f8a", "#f2a541", "#7cc7e8", "#ff7a6b", "#9b8cf0", "#5bbf8a"];

/** Vertical bar chart: per-type accuracy. Honest scale: 0–100%. */
export function barChartSvg(data: Array<{ label: string; value: number }>, width = 960, height = 360): string {
  const padL = 20;
  const padR = 20;
  const padT = 44;
  const padB = 56;
  const plotW = width - padL - padR;
  const plotH = height - padT - padB;
  const n = Math.max(1, data.length);
  const slot = plotW / n;
  const barW = Math.min(84, slot * 0.55);
  const bars = data
    .map((d, i) => {
      const x = padL + slot * i + (slot - barW) / 2;
      const h = Math.max(2, (Math.min(100, Math.max(0, d.value)) / 100) * plotH);
      const y = padT + plotH - h;
      const color = CHART_COLORS[i % CHART_COLORS.length];
      const labelLines = wrapSvgLines(d.label, 6, 2);
      const labelY = padT + plotH + 30;
      return [
        `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${barW.toFixed(1)}" height="${h.toFixed(1)}" rx="10" fill="${color}"/>`,
        `<text x="${(x + barW / 2).toFixed(1)}" y="${(y - 12).toFixed(1)}" font-size="30" font-weight="700" fill="#1e293b" text-anchor="middle">${d.value}%</text>`,
        labelLines
          .map((line, li) => `<text x="${(x + barW / 2).toFixed(1)}" y="${(labelY + li * 28).toFixed(1)}" font-size="22" fill="#64748b" text-anchor="middle">${escapeXml(line)}</text>`)
          .join(""),
      ].join("");
    })
    .join("");
  const grid = [0, 25, 50, 75, 100]
    .map((v) => {
      const y = padT + plotH - (v / 100) * plotH;
      return `<line x1="${padL}" y1="${y}" x2="${width - padR}" y2="${y}" stroke="#e2e8f0" stroke-width="1.5" stroke-dasharray="4 6"/><text x="${padL}" y="${y - 8}" font-size="20" fill="#94a3b8">${v}%</text>`;
    })
    .join("");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">${grid}${bars}</svg>`;
}

/** Donut chart: outcome split (correct / wrong / unanswered). */
export function donutChartSvg(data: Array<{ label: string; value: number }>, size = 360): string {
  const total = data.reduce((sum, d) => sum + d.value, 0);
  const cx = size / 2;
  const cy = size / 2;
  const r = size / 2 - 34;
  const stroke = 52;
  const circ = 2 * Math.PI * r;
  if (total <= 0) {
    return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 ${size} ${size}"><circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="#e2e8f0" stroke-width="${stroke}"/><text x="${cx}" y="${cy - 6}" font-size="34" font-weight="700" fill="#64748b" text-anchor="middle">無資料</text><text x="${cx}" y="${cy + 34}" font-size="24" fill="#94a3b8" text-anchor="middle">尚無作答</text></svg>`;
  }
  let offset = 0;
  const arcs = data
    .filter((d) => d.value > 0)
    .map((d, i) => {
      const frac = d.value / total;
      const dash = frac * circ;
      const color = i === 0 ? "#0e9f8a" : i === 1 ? "#ff7a6b" : "#cbd5e1";
      const el = `<circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="${color}" stroke-width="${stroke}" stroke-dasharray="${dash.toFixed(1)} ${(circ - dash).toFixed(1)}" stroke-dashoffset="${(-offset).toFixed(1)}" transform="rotate(-90 ${cx} ${cy})"/>`;
      offset += dash;
      return el;
    })
    .join("");
  const pct = Math.round((data[0]?.value ?? 0) / total * 100);
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">${arcs}<text x="${cx}" y="${cy - 4}" font-size="52" font-weight="800" fill="#1e293b" text-anchor="middle">${pct}%</text><text x="${cx}" y="${cy + 40}" font-size="26" fill="#64748b" text-anchor="middle">答對率</text></svg>`;
}

/** Horizontal bar chart: weakness ranking (lowest accuracy first). */
export function hBarChartSvg(data: Array<{ label: string; value: number }>, width = 960, rowHeight = 84): string {
  const padL = 20;
  const padR = 92;
  const padT = 16;
  const labelW = 250;
  const height = padT + data.length * rowHeight + 16;
  const barMax = width - padL - labelW - padR;
  const rows = data
    .map((d, i) => {
      const y = padT + i * rowHeight;
      const w = Math.max(4, (Math.min(100, Math.max(0, d.value)) / 100) * barMax);
      const color = d.value < 40 ? "#ff7a6b" : d.value < 60 ? "#f2a541" : "#0e9f8a";
      const labelLines = wrapSvgLines(d.label, 9, 2);
      return [
        labelLines
          .map((line, li) => `<text x="${padL}" y="${y + 30 + li * 28}" font-size="26" font-weight="600" fill="#1e293b">${escapeXml(line)}</text>`)
          .join(""),
        `<rect x="${padL + labelW}" y="${y + 8}" width="${barMax}" height="30" rx="15" fill="#eef2f7"/>`,
        `<rect x="${padL + labelW}" y="${y + 8}" width="${w.toFixed(1)}" height="30" rx="15" fill="${color}"/>`,
        `<text x="${padL + labelW + barMax + 14}" y="${y + 34}" font-size="28" font-weight="700" fill="#1e293b">${d.value}%</text>`,
      ].join("");
    })
    .join("");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">${rows}</svg>`;
}

// ---------------------------------------------------------------------------
// Image cards (1080 x 1350 portrait, cute, SN logo, split — never crammed)
// ---------------------------------------------------------------------------

export const REPORT_CARD_WIDTH = 1080;
export const REPORT_CARD_HEIGHT = 1350;

export type ReportCard = { key: string; title: string; svg: string };

let cachedLogoB64: string | null = null;

async function snLogoDataUrl(): Promise<string> {
  if (cachedLogoB64) return cachedLogoB64;
  try {
    const buffer = await readFile(join(process.cwd(), "public/brand/studynova-logo-sn-horizontal.png"));
    cachedLogoB64 = `data:image/png;base64,${buffer.toString("base64")}`;
    return cachedLogoB64;
  } catch {
    return "";
  }
}

function cardShell(opts: { title: string; subtitle: string; body: string; footer: string; logo: string }): string {
  const { title, subtitle, body, footer, logo } = opts;
  const logoEl = logo
    ? `<image href="${logo}" x="56" y="44" width="330" height="95" preserveAspectRatio="xMidYMid meet"/>`
    : `<text x="56" y="110" font-size="52" font-weight="800" fill="#0e9f8a">StudyNova</text>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${REPORT_CARD_WIDTH}" height="${REPORT_CARD_HEIGHT}" viewBox="0 0 ${REPORT_CARD_WIDTH} ${REPORT_CARD_HEIGHT}">
<rect width="1080" height="1350" fill="#fff9f0"/>
<circle cx="980" cy="120" r="150" fill="#0e9f8a" opacity="0.07"/>
<circle cx="90" cy="1240" r="130" fill="#f2a541" opacity="0.10"/>
<circle cx="1020" cy="700" r="90" fill="#7cc7e8" opacity="0.10"/>
${logoEl}
<text x="1024" y="86" font-size="30" font-weight="700" fill="#0e9f8a" text-anchor="end">學習報表</text>
<text x="1024" y="126" font-size="24" fill="#94a3b8" text-anchor="end">${escapeXml(subtitle)}</text>
<text x="56" y="230" font-size="52" font-weight="800" fill="#1e293b">${escapeXml(title)}</text>
<rect x="56" y="252" width="90" height="8" rx="4" fill="#f2a541"/>
${body}
<line x1="56" y1="1272" x2="1024" y2="1272" stroke="#e2e8f0" stroke-width="2"/>
<text x="56" y="1312" font-size="24" fill="#94a3b8">${escapeXml(footer)}</text>
</svg>`;
}

function statChip(x: number, y: number, value: string, label: string, color: string): string {
  return `<g>
<rect x="${x}" y="${y}" width="222" height="132" rx="22" fill="#ffffff" stroke="#e2e8f0" stroke-width="2"/>
<text x="${x + 111}" y="${y + 56}" font-size="44" font-weight="800" fill="${color}" text-anchor="middle">${escapeXml(value)}</text>
<text x="${x + 111}" y="${y + 100}" font-size="24" fill="#64748b" text-anchor="middle">${escapeXml(label)}</text>
</g>`;
}

/** Build the multi-card image set for one report. Content that does not
 *  fit a card spills to the next card — never shrunk to fit. */
export async function learningReportCards(report: LearningReport): Promise<ReportCard[]> {
  const logo = await snLogoDataUrl();
  const subtitle = formatTaipeiDate(report.generatedAt);
  const footer = `StudyNova 高中英文題庫 · ${report.hub.name}`;
  const cards: ReportCard[] = [];
  const t = report.totals;
  const a = report.attempt;

  // Card 1 — 總覽： big score ring + 4 stat chips + per-type mini list.
  const pct = a.percentage;
  const ringCirc = 2 * Math.PI * 150;
  const ringFrac = pct !== null ? pct / 100 : 0;
  const ringColor = pct === null ? "#cbd5e1" : pct >= 80 ? "#0e9f8a" : pct >= 60 ? "#f2a541" : "#ff7a6b";
  const scoreText = a.score !== null && a.total !== null ? `${a.score} / ${a.total}` : "未計分";
  const typeLines = report.breakdown.slice(0, 6).map((b, i) => {
    const y = 900 + i * 62;
    const barW = Math.max(4, ((b.accuracy ?? 0) / 100) * 560);
    return `<text x="56" y="${y + 30}" font-size="28" fill="#1e293b">${escapeXml(b.label)}</text>
<rect x="280" y="${y + 8}" width="560" height="22" rx="11" fill="#eef2f7"/>
<rect x="280" y="${y + 8}" width="${barW.toFixed(0)}" height="22" rx="11" fill="#0e9f8a"/>
<text x="872" y="${y + 30}" font-size="28" font-weight="700" fill="#1e293b">${b.accuracy === null ? "—" : `${b.accuracy}%`}</text>
<text x="960" y="${y + 30}" font-size="24" fill="#94a3b8">${b.correct}/${b.count}</text>`;
  });
  const overviewBody = `<g>
<circle cx="540" cy="470" r="150" fill="none" stroke="#eef2f7" stroke-width="34"/>
<circle cx="540" cy="470" r="150" fill="none" stroke="${ringColor}" stroke-width="34" stroke-linecap="round" stroke-dasharray="${(ringFrac * ringCirc).toFixed(1)} ${ringCirc.toFixed(1)}" transform="rotate(-90 540 470)"/>
<text x="540" y="462" font-size="72" font-weight="800" fill="#1e293b" text-anchor="middle">${pct === null ? "—" : `${pct}%`}</text>
<text x="540" y="512" font-size="28" fill="#64748b" text-anchor="middle">${escapeXml(scoreText)}</text>
<text x="540" y="668" font-size="30" font-weight="700" fill="#1e293b" text-anchor="middle">${escapeXml(report.student.displayName)} · ${escapeXml(report.student.gradeLabel)}</text>
<text x="540" y="708" font-size="26" fill="#64748b" text-anchor="middle">${escapeXml(report.hub.name)}</text>
</g>
${statChip(56, 752 - 8, String(t.correctCount), "答對題數", "#0e9f8a")}
${statChip(302, 744, String(t.wrongCount), "答錯題數", "#ff7a6b")}
${statChip(548, 744, String(t.unansweredCount), "未作答", "#94a3b8")}
${statChip(794, 744, `${Math.floor(a.durationSeconds / 60)}:${String(a.durationSeconds % 60).padStart(2, "0")}`, "用時（分:秒）", "#0e9f8a")}
${typeLines.join("")}`;
  cards.push({ key: "overview", title: "成績總覽", svg: cardShell({ title: "成績總覽", subtitle, body: overviewBody, footer, logo }) });

  // Card 2 — 圖表分析： bar (per-type accuracy) + donut (outcome split) + captions.
  const barSvg = report.charts.perTypeAccuracy.length
    ? barChartSvg(report.charts.perTypeAccuracy, 960, 380)
    : `<svg xmlns="http://www.w3.org/2000/svg" width="960" height="120" viewBox="0 0 960 120"><text x="20" y="60" font-size="30" fill="#64748b">資料不足，無法畫出各題型正確率圖表。</text></svg>`;
  const donutSvg = donutChartSvg(report.charts.outcomeSplit, 300);
  const chartCaption =
    report.charts.perTypeAccuracy.length > 0
      ? `柱狀圖是各題型的正確率，越高代表該題型越拿手；圓餅圖是整份試卷的作答結果分布。`
      : `本次作答的題數太少，圖表沒有足夠的資料可以畫。`;
  const captionLines = wrapSvgLines(chartCaption, 34, 3).map((line, i) => `<text x="56" y="${1150 + i * 40}" font-size="28" fill="#475569">${escapeXml(line)}</text>`).join("");
  const chartsBody = `<text x="56" y="330" font-size="30" font-weight="700" fill="#1e293b">各題型正確率</text>
<g transform="translate(56, 348)">${barSvg.replace(/<svg[^>]*>/, "").replace(/<\/svg>/, "")}</g>
<text x="56" y="780" font-size="30" font-weight="700" fill="#1e293b">作答結果分布</text>
<g transform="translate(56, 800)">${donutSvg.replace(/<svg[^>]*>/, "").replace(/<\/svg>/, "")}</g>
<text x="440" y="900" font-size="30" fill="#1e293b">答對 ${t.correctCount} 題</text>
<text x="440" y="950" font-size="30" fill="#1e293b">答錯 ${t.wrongCount} 題</text>
<text x="440" y="1000" font-size="30" fill="#1e293b">未作答 ${t.unansweredCount} 題</text>
${captionLines}`;
  cards.push({ key: "charts", title: "圖表分析", svg: cardShell({ title: "圖表分析", subtitle, body: chartsBody, footer, logo }) });

  // Card 3 — 弱點分析： horizontal bars + analysis text.
  const weaknessBody = report.weakness.length
    ? `<g transform="translate(56, 320)">${hBarChartSvg(report.charts.weaknessBars, 960).replace(/<svg[^>]*>/, "").replace(/<\/svg>/, "")}</g>
${wrapSvgLines(`橫條越短，代表該部分的正確率越低、越需要加強。${report.weakness.map((w) => `「${w.label}」正確率 ${w.accuracy}%（${w.correct}/${w.count} 題）。`).join("")}`, 34, 6)
        .map((line, i) => `<text x="56" y="${320 + report.charts.weaknessBars.length * 84 + 60 + i * 42}" font-size="28" fill="#475569">${escapeXml(line)}</text>`)
        .join("")}`
    : `<text x="56" y="360" font-size="32" fill="#475569">${escapeXml(report.weaknessNote ?? "無法分析弱點。")}</text>`;
  cards.push({ key: "weakness", title: "弱點分析", svg: cardShell({ title: "弱點分析", subtitle, body: weaknessBody, footer, logo }) });

  // Cards 4+ — 錯題檢討： max 3 wrong questions per card.
  const wrongChunks: ReportQuestion[][] = [];
  for (let i = 0; i < report.wrongQuestions.length; i += 3) wrongChunks.push(report.wrongQuestions.slice(i, i + 3));
  wrongChunks.forEach((chunk, chunkIndex) => {
    const blocks = chunk.map((q, i) => {
      const y = 300 + i * 320;
      const stemLines = wrapSvgLines(`第 ${q.number} 題 · ${q.stem}`, 32, 2);
      const yourAnswer = `你的答案：${formatAnswer(q.studentAnswer)}`;
      const correctAnswer = q.isFreePoint ? `正確答案：${formatAnswer(q.correctAnswer)}（此題送分）` : `正確答案：${formatAnswer(q.correctAnswer)}`;
      const explanationLines = wrapSvgLines(
        q.comment ? `${labelledExplanation(q)} 評語（AI生成）：${q.comment}` : labelledExplanation(q),
        37,
        3,
      );
      return `<g>
<rect x="56" y="${y}" width="968" height="296" rx="24" fill="#ffffff" stroke="#e2e8f0" stroke-width="2"/>
${stemLines.map((line, li) => `<text x="84" y="${y + 48 + li * 38}" font-size="28" font-weight="700" fill="#1e293b">${escapeXml(line)}</text>`).join("")}
<text x="84" y="${y + 140}" font-size="26" fill="#ff7a6b">${escapeXml(truncateText(yourAnswer, 40))}</text>
<text x="84" y="${y + 178}" font-size="26" fill="#0e9f8a">${escapeXml(truncateText(correctAnswer, 40))}</text>
${explanationLines.map((line, li) => `<text x="84" y="${y + 220 + li * 34}" font-size="24" fill="#64748b">${escapeXml(line)}</text>`).join("")}
</g>`;
    });
    cards.push({
      key: `wrong-${chunkIndex + 1}`,
      title: report.wrongQuestions.length > 3 ? `錯題檢討（${chunkIndex + 1}/${wrongChunks.length}）` : "錯題檢討",
      svg: cardShell({
        title: report.wrongQuestions.length > 3 ? `錯題檢討（${chunkIndex + 1}/${wrongChunks.length}）` : "錯題檢討",
        subtitle,
        body: chunk.length ? blocks.join("") : `<text x="56" y="360" font-size="32" fill="#475569">這次沒有答錯的題目，表現非常好。</text>`,
        footer,
        logo,
      }),
    });
  });
  if (wrongChunks.length === 0) {
    cards.push({
      key: "wrong-1",
      title: "錯題檢討",
      svg: cardShell({ title: "錯題檢討", subtitle, body: `<text x="56" y="360" font-size="32" fill="#475569">這次沒有答錯的題目，表現非常好。</text>`, footer, logo }),
    });
  }

  // Last card — 精華重點： takeaways list.
  const highlightLines = report.highlights.length
    ? report.highlights
    : ["這次作答的資料較少，暫時沒有重點可以整理；多做幾份試卷後，這裡會出現你的強項與弱點。"];
  const highlightBody = highlightLines
    .slice(0, 5)
    .map((line, i) => {
      const y = 330 + i * 150;
      const lines = wrapSvgLines(line, 27, 3);
      return `<g>
<circle cx="92" cy="${y + 12}" r="30" fill="#0e9f8a"/>
<text x="92" y="${y + 24}" font-size="30" font-weight="800" fill="#ffffff" text-anchor="middle">${i + 1}</text>
${lines.map((text, li) => `<text x="148" y="${y + 20 + li * 40}" font-size="30" fill="#1e293b">${escapeXml(text)}</text>`).join("")}
</g>`;
    })
    .join("");
  cards.push({ key: "highlights", title: "精華重點", svg: cardShell({ title: "精華重點", subtitle, body: highlightBody, footer, logo }) });

  return cards;
}

/** Render one card SVG to a PNG buffer (1080 x 1350). */
export async function renderReportCardPng(svg: string): Promise<Buffer> {
  validateCjkFont();
  const checked = withCjkSvgFont(svg);
  return sharp(Buffer.from(checked)).png().toBuffer();
}

/** Render all cards into a ZIP (one PNG per card, share-friendly). */
export async function renderReportCardsZip(cards: ReportCard[], report: LearningReport): Promise<Buffer> {
  const zip = new JSZip();
  for (let i = 0; i < cards.length; i += 1) {
    const png = await renderReportCardPng(cards[i].svg);
    // Card titles can contain "/" (e.g. 錯題檢討（1/2）) — a slash in a
    // zip entry name creates phantom folder entries, so use "-" instead.
    const safeTitle = cards[i].title.replaceAll("/", "-");
    zip.file(`${String(i + 1).padStart(2, "0")}-${safeTitle}.png`, png);
  }
  return zip.generateAsync({ type: "nodebuffer" });
}

export function reportExportFilename(report: LearningReport, ext: string): string {
  const date = formatTaipeiDate(report.generatedAt).replaceAll("/", "-");
  const safeName = report.hub.name.replace(/[\\/:*?"<>|]/g, "").slice(0, 40) || "學習報表";
  return `StudyNova_學習報表_${safeName}_${date}.${ext}`;
}

// ---------------------------------------------------------------------------
// PDF + text exports (reuse the analysis-export PDF path: pdf-lib + CJK
// font + sanitized text + faint logo watermark)
// ---------------------------------------------------------------------------

export type ReportExportFormat = "png" | "pdf" | "md" | "txt";

export function parseReportFormat(value: string | null | undefined): ReportExportFormat {
  const normalized = (value ?? "pdf").trim().toLowerCase();
  if (normalized === "png" || normalized === "pdf" || normalized === "md" || normalized === "txt") return normalized;
  throw fail("REQ_VALIDATION", { message: "匯出格式無效，請選擇 PNG、PDF、Markdown 或 TXT。" });
}

const PDF_MARGIN = 44;
const PDF_WIDTH = 595.28;
const PDF_HEIGHT = 841.89;

type PdfCtx = {
  doc: PDFDocument;
  font: PDFFont;
  page: PDFPage;
  y: number;
};

function pdfNewPage(ctx: PdfCtx): void {
  ctx.page = ctx.doc.addPage([PDF_WIDTH, PDF_HEIGHT]);
  ctx.y = PDF_HEIGHT - PDF_MARGIN;
}

function pdfText(ctx: PdfCtx, text: string, size: number, color = rgb(0.12, 0.16, 0.23)): number {
  // sanitizeTextForCjkPdf returns { text, replaced } — the sanitized
  // string is .text (same usage as renderAnalysisPdf).
  const safe = sanitizeTextForCjkPdf(text).text;
  assertCjkGlyphCoverage(safe);
  const lines = wrapLine(safe, ctx.font, size, PDF_WIDTH - PDF_MARGIN * 2);
  for (const line of lines) {
    if (ctx.y < PDF_MARGIN + size) pdfNewPage(ctx);
    ctx.page.drawText(line, { x: PDF_MARGIN, y: ctx.y - size, size, font: ctx.font, color });
    ctx.y -= size + 6;
  }
  return ctx.y;
}

function pdfHeading(ctx: PdfCtx, text: string): void {
  if (ctx.y < PDF_MARGIN + 60) pdfNewPage(ctx);
  ctx.y -= 8;
  pdfText(ctx, text, 17, rgb(0.05, 0.62, 0.54));
  ctx.y -= 6;
}

function pdfSection(ctx: PdfCtx, title: string, body: (ctx: PdfCtx) => void | Promise<void>): Promise<void> | void {
  pdfHeading(ctx, title);
  return body(ctx);
}

/** Render the learning report as a real A4 PDF (charts embedded as PNGs). */
export async function renderLearningReportPdf(report: LearningReport): Promise<Buffer> {
  validateCjkFont();
  const doc = await PDFDocument.create();
  const font = await embedCjkFont(doc);
  const watermark = await logoBuffer();
  const ctx: PdfCtx = { doc, font, page: doc.addPage([PDF_WIDTH, PDF_HEIGHT]), y: PDF_HEIGHT - PDF_MARGIN };
  const contentW = PDF_WIDTH - PDF_MARGIN * 2;

  // Faint logo watermark on the first page (same helper as analysis export).
  if (watermark) {
    try {
      const logo = await doc.embedPng(watermark);
      const scale = 220 / logo.width;
      ctx.page.drawImage(logo, { x: PDF_WIDTH - PDF_MARGIN - 220, y: PDF_HEIGHT - PDF_MARGIN - 70 * scale - 10, width: 220, height: 70 * scale, opacity: 0.16 });
    } catch {
      // Watermark is decorative; a failure must not break the export.
    }
  }

  const a = report.attempt;
  const t = report.totals;
  pdfText(ctx, "StudyNova 學習報表", 22, rgb(0.05, 0.62, 0.54));
  pdfText(ctx, report.hub.name, 15);
  pdfText(ctx, `${report.student.displayName} · ${report.student.gradeLabel} · ${formatTaipeiDateTime(report.generatedAt)}`, 11, rgb(0.4, 0.46, 0.55));
  ctx.y -= 6;
  const scoreLine =
    a.score !== null && a.total !== null
      ? `成績：${a.score} / ${a.total} 分（${a.percentage ?? 0}%）`
      : "成績：未計分";
  pdfText(ctx, scoreLine, 13);
  pdfText(ctx, `作答 ${t.answeredCount} 題（答對 ${t.correctCount}、答錯 ${t.wrongCount}、未作答 ${t.unansweredCount}），共 ${t.questionCount} 題`, 11);
  pdfText(ctx, `用時 ${Math.floor(a.durationSeconds / 60)} 分 ${a.durationSeconds % 60} 秒`, 11);
  if (a.combinedScore !== null && a.combinedTotal !== null) {
    pdfText(ctx, `含翻譯合計：${a.combinedScore} / ${a.combinedTotal} 分`, 11);
  }
  if (!a.hasPerQuestion) {
    pdfText(ctx, "提醒：這次作答沒有記錄逐題結果，弱點分析與錯題列表以下不包含個人作答對照。", 11, rgb(0.6, 0.35, 0.05));
  }

  await pdfSection(ctx, "各題型正確率", async (c) => {
    for (const b of report.breakdown) {
      pdfText(c, `${b.label}：${b.correct}/${b.count} 題，正確率 ${b.accuracy === null ? "—" : `${b.accuracy}%`}（得分 ${b.earnedPoints}/${b.points}）`, 11);
    }
    if (report.charts.perTypeAccuracy.length) {
      const chartSvg = barChartSvg(report.charts.perTypeAccuracy, 960, 380);
      const png = await sharp(Buffer.from(withCjkSvgFont(chartSvg))).png().toBuffer();
      const image = await doc.embedPng(png);
      const imgW = contentW;
      const imgH = (image.height / image.width) * imgW;
      if (c.y < PDF_MARGIN + imgH + 20) pdfNewPage(c);
      c.page.drawImage(image, { x: PDF_MARGIN, y: c.y - imgH, width: imgW, height: imgH });
      c.y -= imgH + 10;
      pdfText(c, "柱狀圖是各題型的正確率，越高代表該題型越拿手。", 10, rgb(0.4, 0.46, 0.55));
    }
  });

  await pdfSection(ctx, "作答結果分布", async (c) => {
    pdfText(c, `答對 ${t.correctCount} 題、答錯 ${t.wrongCount} 題、未作答 ${t.unansweredCount} 題。`, 11);
    const donutSvg = donutChartSvg(report.charts.outcomeSplit, 340);
    const png = await sharp(Buffer.from(withCjkSvgFont(donutSvg))).png().toBuffer();
    const image = await doc.embedPng(png);
    const imgW = 220;
    const imgH = (image.height / image.width) * imgW;
    if (c.y < PDF_MARGIN + imgH + 20) pdfNewPage(c);
    c.page.drawImage(image, { x: PDF_MARGIN, y: c.y - imgH, width: imgW, height: imgH });
    c.y -= imgH + 10;
    pdfText(c, "圓餅圖是整份試卷的作答結果分布，中間的數字是答對率。", 10, rgb(0.4, 0.46, 0.55));
  });

  pdfSection(ctx, "弱點分析", (c) => {
    if (report.weakness.length) {
      for (const w of report.weakness) {
        pdfText(c, `「${w.label}」正確率 ${w.accuracy}%（${w.correct}/${w.count} 題），建議優先複習這個部分。`, 11);
      }
    } else {
      pdfText(c, report.weaknessNote ?? "無法分析弱點。", 11);
    }
  });

  pdfSection(ctx, "精華重點", (c) => {
    if (report.highlights.length) {
      for (const h of report.highlights) pdfText(c, `・${h}`, 11);
    } else {
      pdfText(c, "這次作答的資料較少，暫時沒有重點可以整理。", 11);
    }
  });

  pdfSection(ctx, "錯題檢討", (c) => {
    if (!report.wrongQuestions.length) {
      pdfText(c, "這次沒有答錯的題目，表現非常好。", 11);
      return;
    }
    for (const q of report.wrongQuestions) {
      if (c.y < PDF_MARGIN + 120) pdfNewPage(c);
      pdfText(c, `第 ${q.number} 題（${questionTypeLabel(q.type)}）`, 12, rgb(0.05, 0.62, 0.54));
      pdfText(c, q.stem, 11);
      pdfText(c, `你的答案：${formatAnswer(q.studentAnswer)}`, 11, rgb(0.9, 0.35, 0.3));
      pdfText(c, q.isFreePoint ? `正確答案：${formatAnswer(q.correctAnswer)}（此題送分）` : `正確答案：${formatAnswer(q.correctAnswer)}`, 11, rgb(0.05, 0.62, 0.54));
      if (q.hasDetailedExplanation) pdfText(c, labelledExplanation(q), 11);
      else pdfText(c, labelledExplanation(q), 11, rgb(0.4, 0.46, 0.55));
      if (q.comment) pdfText(c, `評語（AI生成）：${q.comment}`, 11);
      c.y -= 6;
    }
  });

  if (report.translations.length) {
    pdfSection(ctx, "翻譯題", (c) => {
      for (const tr of report.translations) {
        if (c.y < PDF_MARGIN + 100) pdfNewPage(c);
        pdfText(c, `第 ${tr.number} 題（${tr.maxPoints} 分）`, 12, rgb(0.05, 0.62, 0.54));
        pdfText(c, `你的翻譯：${tr.studentAnswer}`, 11);
        pdfText(c, `官方答案：${tr.referenceAnswer || "（無）"}`, 11);
        if (tr.status === "judged" && tr.score !== null) {
          pdfText(c, `評分：${tr.score} / ${tr.maxPoints} 分`, 11);
          if (tr.reason) pdfText(c, `評語：${tr.reason}`, 11);
        } else {
          pdfText(c, "未評分：請自行對照官方答案。", 11, rgb(0.4, 0.46, 0.55));
        }
        c.y -= 6;
      }
    });
  }

  if (report.essays.length) {
    pdfSection(ctx, "作文", (c) => {
      for (const essay of report.essays) {
        if (c.y < PDF_MARGIN + 100) pdfNewPage(c);
        pdfText(c, `第 ${essay.number} 題（${essay.maxPoints} 分）`, 12, rgb(0.05, 0.62, 0.54));
        pdfText(c, `你的作答：${essay.studentAnswer || "（未作答）"}`, 11);
        if (essay.rubric) pdfText(c, `評分標準：${essay.rubric}`, 11);
        c.y -= 6;
      }
    });
  }

  const bytes = await doc.save();
  return Buffer.from(bytes);
}

/** Markdown / plain-text version of the same report. */
export function renderLearningReportText(report: LearningReport, markdown: boolean): string {
  const a = report.attempt;
  const t = report.totals;
  const h = markdown ? (text: string, level: number) => `${"#".repeat(level)} ${text}` : (text: string) => text;
  const lines: string[] = [];
  lines.push(h("StudyNova 學習報表", 1));
  lines.push(`${report.hub.name} · ${report.student.displayName} · ${report.student.gradeLabel} · ${formatTaipeiDateTime(report.generatedAt)}`);
  lines.push("");
  lines.push(h("成績總覽", 2));
  lines.push(a.score !== null && a.total !== null ? `成績：${a.score} / ${a.total} 分（${a.percentage ?? 0}%）` : "成績：未計分");
  lines.push(`作答 ${t.answeredCount} 題（答對 ${t.correctCount}、答錯 ${t.wrongCount}、未作答 ${t.unansweredCount}），共 ${t.questionCount} 題`);
  lines.push(`用時 ${Math.floor(a.durationSeconds / 60)} 分 ${a.durationSeconds % 60} 秒`);
  if (a.combinedScore !== null && a.combinedTotal !== null) lines.push(`含翻譯合計：${a.combinedScore} / ${a.combinedTotal} 分`);
  lines.push("");
  lines.push(h("各題型正確率", 2));
  for (const b of report.breakdown) {
    lines.push(`- ${b.label}：${b.correct}/${b.count} 題，正確率 ${b.accuracy === null ? "—" : `${b.accuracy}%`}（得分 ${b.earnedPoints}/${b.points}）`);
  }
  lines.push(`作答結果分布：答對 ${t.correctCount} 題、答錯 ${t.wrongCount} 題、未作答 ${t.unansweredCount} 題。`);
  lines.push("");
  lines.push(h("弱點分析", 2));
  if (report.weakness.length) {
    for (const w of report.weakness) lines.push(`- 「${w.label}」正確率 ${w.accuracy}%（${w.correct}/${w.count} 題），建議優先複習這個部分。`);
  } else {
    lines.push(report.weaknessNote ?? "無法分析弱點。");
  }
  lines.push("");
  lines.push(h("精華重點", 2));
  if (report.highlights.length) {
    for (const highlight of report.highlights) lines.push(`- ${highlight}`);
  } else {
    lines.push("這次作答的資料較少，暫時沒有重點可以整理。");
  }
  lines.push("");
  lines.push(h("錯題檢討", 2));
  if (!report.wrongQuestions.length) {
    lines.push("這次沒有答錯的題目，表現非常好。");
  } else {
    for (const q of report.wrongQuestions) {
      lines.push(`第 ${q.number} 題（${questionTypeLabel(q.type)}）：${q.stem}`);
      lines.push(`你的答案：${formatAnswer(q.studentAnswer)}`);
      lines.push(q.isFreePoint ? `正確答案：${formatAnswer(q.correctAnswer)}（此題送分）` : `正確答案：${formatAnswer(q.correctAnswer)}`);
      lines.push(labelledExplanation(q));
      if (q.comment) lines.push(`評語（AI生成）：${q.comment}`);
      lines.push("");
    }
  }
  if (report.translations.length) {
    lines.push(h("翻譯題", 2));
    for (const tr of report.translations) {
      lines.push(`第 ${tr.number} 題（${tr.maxPoints} 分）：你的翻譯：${tr.studentAnswer}；官方答案：${tr.referenceAnswer || "（無）"}；${tr.status === "judged" && tr.score !== null ? `評分 ${tr.score} / ${tr.maxPoints} 分${tr.reason ? `，${tr.reason}` : ""}` : "未評分，請自行對照官方答案。"}`);
    }
    lines.push("");
  }
  if (report.essays.length) {
    lines.push(h("作文", 2));
    for (const essay of report.essays) {
      lines.push(`第 ${essay.number} 題（${essay.maxPoints} 分）：你的作答：${essay.studentAnswer || "（未作答）"}${essay.rubric ? `；評分標準：${essay.rubric}` : ""}`);
    }
    lines.push("");
  }
  return lines.join("\n");
}

// ---------------------------------------------------------------------------
// Loading (DB) + export responses
// ---------------------------------------------------------------------------

export type LoadedReport = { report: LearningReport; allowScoreAnalysis: boolean };

async function loadHubQuestions(hubId: string) {
  // The hub points at its bank directly (examHubs.questionBankId); the
  // membership table links banks to questions, not hubs to banks.
  const [hub] = await db.select({ questionBankId: examHubs.questionBankId }).from(examHubs).where(eq(examHubs.id, hubId)).limit(1);
  if (!hub?.questionBankId) return [];
  const rows = await db
    .select({
      id: questions.id,
      type: questions.type,
      topic: questions.topic,
      stem: questions.stem,
      options: questions.options,
      answer: questions.answer,
      explanation: questions.explanation,
      points: questions.points,
      metadata: questions.metadata,
      createdAt: questions.createdAt,
    })
    .from(questions)
    .where(and(eq(questions.bankId, hub.questionBankId), eq(questions.status, "published")))
    .orderBy(asc(questions.createdAt));
  return rows.map((row) => ({
    id: row.id,
    type: row.type,
    topic: row.topic ?? "",
    stem: row.stem ?? "",
    options: (row.options ?? []) as string[],
    answer: (row.answer ?? []) as string[],
    explanation: row.explanation ?? "",
    points: row.points ?? 0,
    metadata: (row.metadata ?? {}) as Record<string, unknown>,
    images: (((row.metadata ?? {}) as Record<string, unknown>).images as Array<{ src: string; alt: string }> | undefined) ?? [],
  }));
}

/**
 * Load one student's completed attempt as a report. Owner-checked unless
 * `admin` is true (admin read-only view). Throws 404 for a missing hub /
 * attempt, 403 when the report is not allowed for this hub.
 */
export async function loadLearningReport(args: { hubId: string; sessionId: string; userId: string; admin?: boolean }): Promise<LoadedReport> {
  const { hubId, sessionId, userId, admin = false } = args;
  const [hub] = await db.select().from(examHubs).where(eq(examHubs.id, hubId)).limit(1);
  if (!hub) throw notFound("找不到這個測驗");
  const [log] = await db
    .select()
    .from(examHubUsageLogs)
    .where(and(eq(examHubUsageLogs.hubId, hubId), eq(examHubUsageLogs.sessionId, sessionId), eq(examHubUsageLogs.action, "completed")))
    .limit(1);
  if (!log) throw notFound("找不到這次作答紀錄");
  if (!admin && log.userId !== userId) throw fail("PERM_NOT_OWNER", { message: "這不是你的作答紀錄" });
  if (!hub.allowScoreAnalysis) throw fail("QUOTA_FEATURE_DISABLED", { message: "這份測驗不開放成績分析" });

  const [student] = await db.select().from(users).where(eq(users.userId, log.userId)).limit(1);
  const [settings] = await db.select().from(userSettings).where(eq(userSettings.userId, log.userId)).limit(1);
  const questionRows = await loadHubQuestions(hubId);
  const metadata = (log.metadata ?? {}) as Record<string, unknown>;
  const report = buildLearningReport({
    hub: { id: hub.id, name: hub.name, examNumber: hub.examNumber ?? "", grade: hub.grade, educationLevel: hub.educationLevel ?? "senior", targetScore: hub.targetScore ?? 0 },
    student: {
      displayName: student?.displayName ?? "學生",
      novaId: (student as { novaId?: string } | undefined)?.novaId ?? "",
      gradeLabel: gradeLabel(settings?.schoolLevel ?? null, settings?.grade ?? null),
    },
    attempt: {
      sessionId: log.sessionId,
      startedAt: log.startedAt,
      completedAt: log.completedAt,
      durationSeconds: log.durationSeconds ?? 0,
      score: log.score ?? null,
      total: log.total ?? null,
      metadata,
    },
    questions: questionRows,
  });
  return { report, allowScoreAnalysis: hub.allowScoreAnalysis };
}

/** Build the file Response for a report export. `card` picks one PNG card. */
export async function learningReportExportResponse(report: LearningReport, format: ReportExportFormat, card?: string | null): Promise<Response> {
  if (format === "png") {
    const cards = await learningReportCards(report);
    if (card) {
      const found = cards.find((item) => item.key === card);
      if (!found) throw notFound("找不到這張報表圖片");
      const png = await renderReportCardPng(found.svg);
      return new Response(png as unknown as BodyInit, {
        status: 200,
        headers: {
          "content-type": "image/png",
          "content-disposition": `attachment; filename="${encodeURIComponent(reportExportFilename(report, "png"))}"`,
          "cache-control": "private, no-store",
        },
      });
    }
    const zip = await renderReportCardsZip(cards, report);
    return new Response(zip as unknown as BodyInit, {
      status: 200,
      headers: {
        "content-type": "application/zip",
        "content-disposition": `attachment; filename="${encodeURIComponent(reportExportFilename(report, "zip"))}"`,
        "cache-control": "private, no-store",
      },
    });
  }
  if (format === "pdf") {
    const pdf = await renderLearningReportPdf(report);
    return new Response(pdf as unknown as BodyInit, {
      status: 200,
      headers: {
        "content-type": "application/pdf",
        "content-disposition": `attachment; filename="${encodeURIComponent(reportExportFilename(report, "pdf"))}"`,
        "cache-control": "private, no-store",
      },
    });
  }
  const text = renderLearningReportText(report, format === "md");
  return new Response(text, {
    status: 200,
    headers: {
      "content-type": format === "md" ? "text/markdown; charset=utf-8" : "text/plain; charset=utf-8",
      "content-disposition": `attachment; filename="${encodeURIComponent(reportExportFilename(report, format))}"`,
      "cache-control": "private, no-store",
    },
  });
}
