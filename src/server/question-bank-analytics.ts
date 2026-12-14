import { and, asc, desc, eq, inArray } from "drizzle-orm";
import { db } from "@/db";
import { examHubs, examHubUsageLogs, questionBankMemberships, questions, users, userSettings } from "@/db/schema";
import ExcelJS from "exceljs";
import { Document, Packer, Paragraph, TextRun } from "docx";
import { PDFDocument, rgb } from "pdf-lib";
import { embedCjkFont, sanitizeTextForCjkPdf } from "./cjk-font";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { ANALYSIS_MIME, parseAnalysisFormat, type AnalysisFormat } from "./analysis-export";
import { hubSectionValue, hubSemesterValue, isGsatHub, isWeisPaperHub, sectionLabel, semesterLabel } from "@/lib/question-bank";
import { listeningAttempts, listeningQuestions, listeningSets } from "./listening";
import { loadLearningReport } from "./learning-report";
import { notFound } from "./core";
import { EXPORT_BRAND, styleExportHeaderRow } from "./export-brand";
import { wrapLine } from "./note-text";

/**
 * 題庫分析 (Wei 2026-12-14): per-paper analysis + attempt records for
 * 題庫大雜燴. Real data only:
 * - Semester/GSAT papers: examHubUsageLogs (started/completed rows,
 *   metadata.perQuestion at submit). examHubAttempts is never written
 *   and is NOT used.
 * - GSAT listening sets: listeningAttempts (score/total/answers/mode).
 * Admin-only routes wrap this module; student names never leave admin.
 */

export type PaperKind = "hub" | "listening";
export type PaperSummary = {
  kind: PaperKind;
  id: string;
  title: string;
  category: "semester" | "gsat" | "listening";
  categoryLabel: string;
  grade: number | null;
  semester: number | null;
  section: number | null;
  status: string;
  attempts: number;
  completions: number;
  uniqueStudents: number;
  averagePercent: number | null;
  lastAttemptAt: string | null;
};

export type AttemptRow = {
  attemptId: string;
  userId: string;
  grade: number | null;
  sessionId: string;
  studentName: string;
  novaId: string;
  status: "completed" | "started";
  startedAt: string | null;
  completedAt: string | null;
  durationSeconds: number | null;
  score: number | null;
  total: number | null;
  percent: number | null;
};

export type PerQuestionStat = {
  number: number;
  type: string;
  topic: string;
  answered: number;
  correct: number;
  correctRate: number | null;
  /** 鑑別度 D = 高分組(前27%)答對率 − 低分組(後27%)答對率；完成作答 <10 筆時 null（資料不足）。 */
  discrimination: number | null;
  /** 選項分布 A/B/C/D… 選擇人次（CEEC 式）；無選項資料時空陣列。 */
  optionDistribution: Array<{ letter: string; count: number; isCorrect: boolean }>;
};

export function summarizeAttempts(rows: Array<{ userId: string; action: string; score: number | null; total: number | null; durationSeconds: number | null; completedAt: Date | string | null; startedAt: Date | string | null }>) {
  const completed = rows.filter((r) => r.action === "completed");
  const percents = completed.filter((r) => r.total).map((r) => ((r.score ?? 0) / (r.total as number)) * 100);
  const durations = completed.map((r) => r.durationSeconds ?? 0).filter((d) => d > 0);
  const sortedPercents = [...percents].sort((a, b) => a - b);
  const mean = percents.length ? percents.reduce((a, b) => a + b, 0) / percents.length : null;
  const median = sortedPercents.length ? (sortedPercents.length % 2 ? sortedPercents[(sortedPercents.length - 1) / 2] : (sortedPercents[sortedPercents.length / 2 - 1] + sortedPercents[sortedPercents.length / 2]) / 2) : null;
  const sd = mean !== null && percents.length > 1 ? Math.sqrt(percents.reduce((a, b) => a + (b - mean) ** 2, 0) / (percents.length - 1)) : null;
  const round1 = (n: number | null) => (n === null ? null : Math.round(n * 10) / 10);
  const times = rows.map((r) => r.completedAt ?? r.startedAt).filter(Boolean).map((d) => new Date(d as string).getTime());
  return {
    attempts: rows.length,
    completions: completed.length,
    uniqueStudents: new Set(rows.map((r) => r.userId)).size,
    completionRate: rows.length ? Math.round((completed.length / rows.length) * 1000) / 10 : null,
    averagePercent: percents.length ? Math.round((percents.reduce((a, b) => a + b, 0) / percents.length) * 10) / 10 : null,
    highestPercent: percents.length ? Math.round(Math.max(...percents) * 10) / 10 : null,
    lowestPercent: percents.length ? Math.round(Math.min(...percents) * 10) / 10 : null,
    averageDurationSeconds: durations.length ? Math.round(durations.reduce((a, b) => a + b, 0) / durations.length) : null,
    medianPercent: round1(median),
    stdDevPercent: round1(sd),
    passRate: percents.length ? round1((percents.filter((x) => x >= 60).length / percents.length) * 100) : null,
    highScoreRate: percents.length ? round1((percents.filter((x) => x >= 80).length / percents.length) * 100) : null,
    abandoned: rows.length - completed.length,
    fastestSeconds: durations.length ? Math.min(...durations) : null,
    slowestSeconds: durations.length ? Math.max(...durations) : null,
    timeDistribution: [
      { label: "10 分鐘內", count: durations.filter((d) => d <= 600).length },
      { label: "10–30 分鐘", count: durations.filter((d) => d > 600 && d <= 1800).length },
      { label: "30–60 分鐘", count: durations.filter((d) => d > 1800 && d <= 3600).length },
      { label: "60 分鐘以上", count: durations.filter((d) => d > 3600).length },
    ],
    lastAttemptAt: times.length ? new Date(Math.max(...times)).toISOString() : null,
    distribution: [0, 1, 2, 3, 4].map((bucket) => ({
      label: bucket === 4 ? "80–100" : `${bucket * 20}–${bucket * 20 + 19}`,
      count: percents.filter((p) => (bucket === 4 ? p >= 80 : p >= bucket * 20 && p < bucket * 20 + 20)).length,
    })),
  };
}

export type ScoredAttemptQuestions = {
  percent: number | null;
  questions: Array<{ number: number; questionId?: string; type?: string; topic?: string; answered?: boolean; correct?: boolean | null; studentAnswer?: unknown; correctAnswer?: string[] }>;
};

export function perQuestionStats(
  attempts: ScoredAttemptQuestions[],
  optionsByQuestionId: Map<string, string[]> = new Map(),
): PerQuestionStat[] {
  const scored = attempts.filter((a) => a.percent !== null).sort((a, b) => (b.percent ?? 0) - (a.percent ?? 0));
  const groupSize = scored.length >= 10 ? Math.max(1, Math.floor(scored.length * 0.27)) : 0;
  const high = groupSize ? scored.slice(0, groupSize) : [];
  const low = groupSize ? scored.slice(-groupSize) : [];
  const rateIn = (group: ScoredAttemptQuestions[], number: number) => {
    let answered = 0; let correct = 0;
    for (const a of group) for (const q of a.questions) {
      if (q.number !== number || q.correct === null || q.correct === undefined) continue;
      if (q.answered !== false) answered += 1;
      if (q.correct) correct += 1;
    }
    return answered ? correct / answered : null;
  };
  const map = new Map<number, PerQuestionStat & { optionCounts: Map<string, number>; correctLetters: Set<string> }>();
  for (const attempt of attempts) {
    for (const row of attempt.questions) {
      if (row.correct === null || row.correct === undefined) continue;
      const stat = map.get(row.number) ?? { number: row.number, type: row.type ?? "", topic: row.topic ?? "", answered: 0, correct: 0, correctRate: null, discrimination: null, optionDistribution: [], optionCounts: new Map(), correctLetters: new Set<string>() };
      if (row.answered !== false) stat.answered += 1;
      if (row.correct) stat.correct += 1;
      const options = row.questionId ? optionsByQuestionId.get(row.questionId) ?? [] : [];
      const answers = Array.isArray(row.studentAnswer) ? row.studentAnswer.map(String) : [String(row.studentAnswer ?? "")];
      for (const answer of answers) {
        const trimmed = answer.trim();
        if (!trimmed) continue;
        let idx = options.findIndex((o) => o.trim() === trimmed);
        if (idx < 0 && /^[A-H]$/i.test(trimmed)) idx = trimmed.toUpperCase().charCodeAt(0) - 65;
        if (idx >= 0 && idx < 8) {
          const letter = "ABCDEFGH"[idx];
          stat.optionCounts.set(letter, (stat.optionCounts.get(letter) ?? 0) + 1);
        }
      }
      for (const correct of row.correctAnswer ?? []) {
        const idx = options.findIndex((o) => o.trim() === String(correct).trim());
        if (idx >= 0) stat.correctLetters.add("ABCDEFGH"[idx]);
        else if (/^[A-H]$/i.test(String(correct).trim())) stat.correctLetters.add(String(correct).trim().toUpperCase());
      }
      map.set(row.number, stat);
    }
  }
  return [...map.values()].sort((a, b) => a.number - b.number).map(({ optionCounts, correctLetters, ...stat }) => {
    const highRate = groupSize ? rateIn(high, stat.number) : null;
    const lowRate = groupSize ? rateIn(low, stat.number) : null;
    const letters = new Set([...optionCounts.keys(), ...correctLetters]);
    return {
      ...stat,
      correctRate: stat.answered ? Math.round((stat.correct / stat.answered) * 1000) / 10 : null,
      discrimination: highRate !== null && lowRate !== null ? Math.round((highRate - lowRate) * 100) / 100 : null,
      optionDistribution: [...letters].sort().map((letter) => ({ letter, count: optionCounts.get(letter) ?? 0, isCorrect: correctLetters.has(letter) })),
    };
  });
}

export function typeBreakdown(attempts: ScoredAttemptQuestions[]) {
  const map = new Map<string, { type: string; answered: number; correct: number }>();
  for (const a of attempts) for (const q of a.questions) {
    if (q.correct === null || q.correct === undefined || q.answered === false) continue;
    const row = map.get(q.type ?? "") ?? { type: q.type ?? "", answered: 0, correct: 0 };
    row.answered += 1; if (q.correct) row.correct += 1;
    map.set(q.type ?? "", row);
  }
  return [...map.values()].map((r) => ({ ...r, correctRate: r.answered ? Math.round((r.correct / r.answered) * 1000) / 10 : null }));
}

function hubCategory(hub: typeof examHubs.$inferSelect) {
  if (isGsatHub(hub as never)) return { category: "gsat" as const, label: "學測歷屆" };
  const grade = hub.grade >= 1 && hub.grade <= 3 ? hub.grade : null;
  const semester = hubSemesterValue(hub as never);
  const section = hubSectionValue(hub);
  const parts = [grade ? `高${["一", "二", "三"][grade - 1]}` : null, semester ? semesterLabel(semester) : null, section ? sectionLabel(section) : null].filter(Boolean);
  return { category: "semester" as const, label: parts.join(" ") || "段考專區" };
}

export async function listPapers(): Promise<PaperSummary[]> {
  const hubs = (await db.select().from(examHubs).orderBy(desc(examHubs.createdAt))).filter((h) => isWeisPaperHub(h as never) || isGsatHub(h as never));
  const hubIds = hubs.map((h) => h.id);
  const logs = hubIds.length
    ? await db.select({ hubId: examHubUsageLogs.hubId, userId: examHubUsageLogs.userId, action: examHubUsageLogs.action, score: examHubUsageLogs.score, total: examHubUsageLogs.total, durationSeconds: examHubUsageLogs.durationSeconds, startedAt: examHubUsageLogs.startedAt, completedAt: examHubUsageLogs.completedAt }).from(examHubUsageLogs).where(inArray(examHubUsageLogs.hubId, hubIds))
    : [];
  const papers: PaperSummary[] = hubs.map((hub) => {
    const rows = logs.filter((l) => l.hubId === hub.id);
    const s = summarizeAttempts(rows);
    const cat = hubCategory(hub);
    return {
      kind: "hub", id: hub.id, title: hub.name, category: cat.category, categoryLabel: cat.label,
      grade: hub.grade >= 1 && hub.grade <= 3 ? hub.grade : null,
      semester: hubSemesterValue(hub as never), section: hubSectionValue(hub), status: hub.status,
      attempts: s.attempts, completions: s.completions, uniqueStudents: s.uniqueStudents,
      averagePercent: s.averagePercent, lastAttemptAt: s.lastAttemptAt,
    };
  });
  // GSAT listening sets (zone=gsat only; IELTS/TOEIC sets stay out).
  try {
    const sets = await db.select({ id: listeningSets.id, title: listeningSets.title, sortOrder: listeningSets.sortOrder }).from(listeningSets).where(eq(listeningSets.zone, "gsat")).orderBy(asc(listeningSets.sortOrder));
    const setIds = sets.map((s) => s.id);
    const attempts = setIds.length
      ? await db.select({ setId: listeningAttempts.setId, userId: listeningAttempts.userId, score: listeningAttempts.score, total: listeningAttempts.total, createdAt: listeningAttempts.createdAt }).from(listeningAttempts).where(inArray(listeningAttempts.setId, setIds))
      : [];
    for (const set of sets) {
      const rows = attempts.filter((a) => a.setId === set.id).map((a) => ({ userId: a.userId, action: "completed", score: a.score, total: a.total, durationSeconds: null, startedAt: a.createdAt, completedAt: a.createdAt }));
      const s = summarizeAttempts(rows);
      papers.push({
        kind: "listening", id: set.id, title: set.title, category: "listening", categoryLabel: "學測聽力",
        grade: null, semester: null, section: null, status: "published",
        attempts: s.attempts, completions: s.completions, uniqueStudents: s.uniqueStudents,
        averagePercent: s.averagePercent, lastAttemptAt: s.lastAttemptAt,
      });
    }
  } catch {
    // Listening tables not migrated yet (0197–0201 unrun): papers list
    // still works for semester/GSAT hubs, listening simply absent.
  }
  return papers;
}

export type DetailFilters = { from?: string | null; to?: string | null; student?: string | null };

function inRange(date: Date | null, filters: DetailFilters) {
  if (!date) return !filters.from && !filters.to;
  const time = date.getTime();
  if (filters.from && time < Date.parse(filters.from)) return false;
  if (filters.to && time > Date.parse(filters.to) + 86_400_000 - 1) return false;
  return true;
}
function studentMatches(name: string, novaId: string, filters: DetailFilters) {
  const q = filters.student?.trim().toLowerCase();
  return !q || name.toLowerCase().includes(q) || novaId.toLowerCase().includes(q);
}
function studentSummaries(attempts: AttemptRow[]) {
  const map = new Map<string, { userId: string; studentName: string; novaId: string; grade: number | null; attempts: number; completions: number; percents: number[]; durations: number[]; lastAt: string | null }>();
  for (const a of attempts) {
    const row = map.get(a.userId) ?? { userId: a.userId, studentName: a.studentName, novaId: a.novaId, grade: a.grade, attempts: 0, completions: 0, percents: [], durations: [], lastAt: null };
    row.attempts += 1;
    if (a.status === "completed") { row.completions += 1; if (a.percent !== null) row.percents.push(a.percent); if (a.durationSeconds) row.durations.push(a.durationSeconds); }
    const at = a.completedAt ?? a.startedAt;
    if (at && (!row.lastAt || at > row.lastAt)) row.lastAt = at;
    map.set(a.userId, row);
  }
  return [...map.values()].map(({ percents, durations, ...row }) => ({
    ...row,
    averagePercent: percents.length ? Math.round((percents.reduce((x, y) => x + y, 0) / percents.length) * 10) / 10 : null,
    bestPercent: percents.length ? Math.max(...percents) : null,
    averageDurationSeconds: durations.length ? Math.round(durations.reduce((x, y) => x + y, 0) / durations.length) : null,
    trend: percents,
  })).sort((a, b) => b.attempts - a.attempts);
}
function gradeBreakdown(attempts: AttemptRow[]) {
  const map = new Map<string, { label: string; attempts: number; percents: number[] }>();
  for (const a of attempts) {
    if (a.status !== "completed") continue;
    const label = a.grade && a.grade >= 1 && a.grade <= 3 ? `高${["一", "二", "三"][a.grade - 1]}` : "未填年級";
    const row = map.get(label) ?? { label, attempts: 0, percents: [] };
    row.attempts += 1; if (a.percent !== null) row.percents.push(a.percent);
    map.set(label, row);
  }
  return [...map.values()].map(({ percents, ...row }) => ({ ...row, averagePercent: percents.length ? Math.round((percents.reduce((x, y) => x + y, 0) / percents.length) * 10) / 10 : null }));
}

export async function paperDetail(kind: PaperKind, id: string, filters: DetailFilters = {}) {
  if (kind === "listening") {
    const set = (await db.select({ id: listeningSets.id, title: listeningSets.title }).from(listeningSets).where(and(eq(listeningSets.id, id), eq(listeningSets.zone, "gsat"))).limit(1))[0];
    if (!set) throw notFound("找不到這份聽力練習");
    const allRows = await db.select({ id: listeningAttempts.id, userId: listeningAttempts.userId, displayName: users.displayName, novaId: users.novaId, grade: userSettings.grade, score: listeningAttempts.score, total: listeningAttempts.total, answers: listeningAttempts.answers, mode: listeningAttempts.mode, createdAt: listeningAttempts.createdAt })
      .from(listeningAttempts).innerJoin(users, eq(listeningAttempts.userId, users.userId))
      .leftJoin(userSettings, eq(userSettings.userId, listeningAttempts.userId))
      .where(eq(listeningAttempts.setId, id)).orderBy(desc(listeningAttempts.createdAt)).limit(500);
    const rows = allRows.filter((r) => inRange(r.createdAt, filters) && studentMatches(r.displayName, r.novaId, filters));
    const questions = await db.select().from(listeningQuestions).where(eq(listeningQuestions.setId, id)).orderBy(asc(listeningQuestions.qIndex));
    const summary = summarizeAttempts(rows.map((r) => ({ userId: r.userId, action: "completed", score: r.score, total: r.total, durationSeconds: null, startedAt: r.createdAt, completedAt: r.createdAt })));
    const scoredAttempts: ScoredAttemptQuestions[] = rows.map((r) => ({
      percent: r.total ? (r.score / r.total) * 100 : null,
      questions: questions.map((q, i) => ({
        number: i + 1, questionId: q.id, type: "listening", topic: "",
        answered: Boolean((r.answers as string[])[i]?.trim()),
        correct: ((r.answers as string[])[i] ?? "").trim() === q.answer.trim(),
        studentAnswer: (r.answers as string[])[i] ?? "", correctAnswer: [q.answer],
      })),
    }));
    const perQuestion = perQuestionStats(scoredAttempts, new Map(questions.map((q) => [q.id, (q.options as string[]) ?? []])));
    const attempts: AttemptRow[] = rows.map((r) => ({
      attemptId: r.id, userId: r.userId, grade: r.grade ?? null, sessionId: r.id, studentName: r.displayName, novaId: r.novaId, status: "completed",
      startedAt: r.createdAt.toISOString(), completedAt: r.createdAt.toISOString(), durationSeconds: null,
      score: r.score, total: r.total, percent: r.total ? Math.round((r.score / r.total) * 1000) / 10 : null,
    }));
    return { paper: { kind, id: set.id, title: set.title, categoryLabel: "學測聽力" }, summary, perQuestion, attempts, students: studentSummaries(attempts), gradeBreakdown: gradeBreakdown(attempts), typeBreakdown: typeBreakdown(scoredAttempts), hasPerQuestionData: rows.length > 0 };
  }
  const hub = (await db.select().from(examHubs).where(eq(examHubs.id, id)).limit(1))[0];
  if (!hub) throw notFound("找不到這份試卷");
  const allRows = await db.select({ id: examHubUsageLogs.id, userId: examHubUsageLogs.userId, displayName: users.displayName, novaId: users.novaId, grade: userSettings.grade, action: examHubUsageLogs.action, sessionId: examHubUsageLogs.sessionId, startedAt: examHubUsageLogs.startedAt, completedAt: examHubUsageLogs.completedAt, durationSeconds: examHubUsageLogs.durationSeconds, score: examHubUsageLogs.score, total: examHubUsageLogs.total, metadata: examHubUsageLogs.metadata })
    .from(examHubUsageLogs).innerJoin(users, eq(examHubUsageLogs.userId, users.userId))
    .leftJoin(userSettings, eq(userSettings.userId, examHubUsageLogs.userId))
    .where(eq(examHubUsageLogs.hubId, id)).orderBy(desc(examHubUsageLogs.startedAt)).limit(500);
  const rows = allRows.filter((r) => inRange(r.completedAt ?? r.startedAt, filters) && studentMatches(r.displayName, r.novaId, filters));
  const summary = summarizeAttempts(rows);
  const scoredAttempts: ScoredAttemptQuestions[] = rows.filter((r) => r.action === "completed").map((r) => {
    const meta = (r.metadata ?? {}) as { perQuestion?: ScoredAttemptQuestions["questions"] };
    return { percent: r.total ? ((r.score ?? 0) / r.total) * 100 : null, questions: meta.perQuestion ?? [] };
  });
  const perQuestionRows = scoredAttempts.map((a) => a.questions);
  const optionRows = hub.questionBankId
    ? await db.select({ id: questions.id, options: questions.options }).from(questionBankMemberships)
        .innerJoin(questions, eq(questionBankMemberships.questionId, questions.id))
        .where(eq(questionBankMemberships.bankId, hub.questionBankId))
    : [];
  const optionsByQuestionId = new Map(optionRows.map((q) => [q.id, (q.options as string[]) ?? []]));
  const attempts: AttemptRow[] = rows.map((r) => ({
    attemptId: r.id, userId: r.userId, grade: r.grade ?? null, sessionId: r.sessionId, studentName: r.displayName, novaId: r.novaId,
    status: r.action === "completed" ? "completed" : "started",
    startedAt: r.startedAt?.toISOString() ?? null, completedAt: r.completedAt?.toISOString() ?? null,
    durationSeconds: r.durationSeconds || null, score: r.score, total: r.total,
    percent: r.total ? Math.round(((r.score ?? 0) / r.total) * 1000) / 10 : null,
  }));
  return {
    paper: { kind, id: hub.id, title: hub.name, categoryLabel: hubCategory(hub).label },
    summary, perQuestion: perQuestionStats(scoredAttempts, optionsByQuestionId), attempts,
    students: studentSummaries(attempts), gradeBreakdown: gradeBreakdown(attempts), typeBreakdown: typeBreakdown(scoredAttempts),
    hasPerQuestionData: perQuestionRows.some((r) => r.length > 0),
  };
}

export async function attemptDetail(kind: PaperKind, paperId: string, attemptId: string, adminUserId: string) {
  if (kind === "listening") {
    const row = (await db.select({ id: listeningAttempts.id, displayName: users.displayName, novaId: users.novaId, score: listeningAttempts.score, total: listeningAttempts.total, answers: listeningAttempts.answers, createdAt: listeningAttempts.createdAt })
      .from(listeningAttempts).innerJoin(users, eq(listeningAttempts.userId, users.userId))
      .where(and(eq(listeningAttempts.id, attemptId), eq(listeningAttempts.setId, paperId))).limit(1))[0];
    if (!row) throw notFound("找不到這筆作答記錄");
    const questions = await db.select().from(listeningQuestions).where(eq(listeningQuestions.setId, paperId)).orderBy(asc(listeningQuestions.qIndex));
    return {
      studentName: row.displayName, novaId: row.novaId, score: row.score, total: row.total,
      completedAt: row.createdAt.toISOString(),
      questions: questions.map((q, i) => ({
        number: i + 1, stem: q.question, studentAnswer: (row.answers as string[])[i] ?? "",
        correctAnswer: q.answer, correct: ((row.answers as string[])[i] ?? "").trim() === q.answer.trim(),
        explanation: q.explanation,
      })),
    };
  }
  // Hub attempt: reuse the learning report (per-question right/wrong,
  // student vs correct, translation/essay) in admin mode.
  const log = (await db.select({ sessionId: examHubUsageLogs.sessionId, displayName: users.displayName, novaId: users.novaId, score: examHubUsageLogs.score, total: examHubUsageLogs.total, completedAt: examHubUsageLogs.completedAt })
    .from(examHubUsageLogs).innerJoin(users, eq(examHubUsageLogs.userId, users.userId))
    .where(and(eq(examHubUsageLogs.id, attemptId), eq(examHubUsageLogs.hubId, paperId), eq(examHubUsageLogs.action, "completed"))).limit(1))[0];
  if (!log) throw notFound("找不到這筆作答記錄");
  const { report } = await loadLearningReport({ hubId: paperId, sessionId: log.sessionId, userId: adminUserId, admin: true });
  return { studentName: log.displayName, novaId: log.novaId, score: log.score, total: log.total, completedAt: log.completedAt?.toISOString() ?? null, report };
}

/** One student's attempts across all 題庫大雜燴 papers (admin only). */
export async function studentOverview(userId: string) {
  const student = (await db.select({ displayName: users.displayName, novaId: users.novaId, grade: userSettings.grade })
    .from(users).leftJoin(userSettings, eq(userSettings.userId, users.userId))
    .where(eq(users.userId, userId)).limit(1))[0];
  if (!student) throw notFound("找不到這位學生");
  const logs = await db.select({ id: examHubUsageLogs.id, hubId: examHubUsageLogs.hubId, hubName: examHubs.name, action: examHubUsageLogs.action, startedAt: examHubUsageLogs.startedAt, completedAt: examHubUsageLogs.completedAt, durationSeconds: examHubUsageLogs.durationSeconds, score: examHubUsageLogs.score, total: examHubUsageLogs.total })
    .from(examHubUsageLogs).innerJoin(examHubs, eq(examHubUsageLogs.hubId, examHubs.id))
    .where(eq(examHubUsageLogs.userId, userId)).orderBy(desc(examHubUsageLogs.startedAt)).limit(200);
  let listening: Array<{ id: string; title: string; score: number; total: number; createdAt: Date }> = [];
  try {
    listening = await db.select({ id: listeningAttempts.id, title: listeningSets.title, score: listeningAttempts.score, total: listeningAttempts.total, createdAt: listeningAttempts.createdAt })
      .from(listeningAttempts).innerJoin(listeningSets, eq(listeningAttempts.setId, listeningSets.id))
      .where(and(eq(listeningAttempts.userId, userId), eq(listeningSets.zone, "gsat"))).orderBy(desc(listeningAttempts.createdAt)).limit(100);
  } catch { /* listening tables not migrated yet */ }
  const attempts = [
    ...logs.map((l) => ({ attemptId: l.id, kind: "hub" as const, paperId: l.hubId, paperTitle: l.hubName, status: l.action, at: (l.completedAt ?? l.startedAt).toISOString(), durationSeconds: l.durationSeconds || null, score: l.score, total: l.total, percent: l.total ? Math.round(((l.score ?? 0) / l.total) * 1000) / 10 : null })),
    ...listening.map((l) => ({ attemptId: l.id, kind: "listening" as const, paperId: "", paperTitle: l.title, status: "completed", at: l.createdAt.toISOString(), durationSeconds: null, score: l.score, total: l.total, percent: l.total ? Math.round((l.score / l.total) * 1000) / 10 : null })),
  ].sort((a, b) => b.at.localeCompare(a.at));
  const completed = attempts.filter((a) => a.status === "completed" && a.percent !== null);
  return {
    student,
    summary: {
      attempts: attempts.length,
      completions: completed.length,
      averagePercent: completed.length ? Math.round((completed.reduce((s, a) => s + (a.percent ?? 0), 0) / completed.length) * 10) / 10 : null,
      averageDurationSeconds: (() => { const d = completed.map((a) => a.durationSeconds ?? 0).filter(Boolean); return d.length ? Math.round(d.reduce((x, y) => x + y, 0) / d.length) : null; })(),
      trend: [...completed].reverse().map((a) => ({ at: a.at, paperTitle: a.paperTitle, percent: a.percent })),
    },
    attempts,
  };
}

type DetailData = Awaited<ReturnType<typeof paperDetail>>;

function reportLines(detail: DetailData): string[] {
  const s = detail.summary;
  const lines = [
    `${EXPORT_BRAND.name}・題庫分析報告`,
    `試卷：${detail.paper.title}（${detail.paper.categoryLabel}）`,
    `匯出時間：${formatTaipeiDateTime(new Date())}（台灣時間）`,
    ``,
    `【總覽】`,
    `作答人次 ${s.attempts}・完成 ${s.completions}・不重複學生 ${s.uniqueStudents}・完成率 ${s.completionRate ?? "—"}%・中途未完成 ${s.abandoned}`,
    `平均 ${s.averagePercent ?? "—"}%・中位數 ${s.medianPercent ?? "—"}%・標準差 ${s.stdDevPercent ?? "—"}・最高 ${s.highestPercent ?? "—"}%・最低 ${s.lowestPercent ?? "—"}%`,
    `及格率（60% 以上）${s.passRate ?? "—"}%・高分率（80% 以上）${s.highScoreRate ?? "—"}%`,
    `平均作答時間 ${s.averageDurationSeconds ?? "—"} 秒・最快 ${s.fastestSeconds ?? "—"} 秒・最慢 ${s.slowestSeconds ?? "—"} 秒`,
    ``,
    `【成績分布】`,
    ...s.distribution.map((d) => `${d.label} 分：${d.count} 次`),
    ``,
    `【作答時間分布】`,
    ...s.timeDistribution.map((d) => `${d.label}：${d.count} 次`),
    ``,
    `【逐題分析】（鑑別度 D = 前 27% 高分組答對率 − 後 27% 低分組答對率；完成作答未滿 10 筆不計算）`,
    ...detail.perQuestion.map((q) => `第 ${q.number} 題${q.topic ? `（${q.topic}）` : ""}：答對率 ${q.correctRate ?? "—"}%（${q.correct}/${q.answered}）・鑑別度 ${q.discrimination ?? "資料不足"}${q.optionDistribution.length ? `・選項 ${q.optionDistribution.map((o) => `${o.letter}${o.isCorrect ? "*" : ""}:${o.count}`).join(" ")}` : ""}`),
    ``,
    `【題型別答對率】`,
    ...detail.typeBreakdown.map((t) => `${t.type || "未分類"}：${t.correctRate ?? "—"}%（${t.correct}/${t.answered}）`),
    ``,
    `【年級別】`,
    ...detail.gradeBreakdown.map((g) => `${g.label}：完成 ${g.attempts} 次・平均 ${g.averagePercent ?? "—"}%`),
    ``,
    `【學生彙總】`,
    ...detail.students.map((st) => `${st.studentName}（${st.novaId}）：作答 ${st.attempts} 次・完成 ${st.completions} 次・平均 ${st.averagePercent ?? "—"}%・最佳 ${st.bestPercent ?? "—"}%・平均用時 ${st.averageDurationSeconds ?? "—"} 秒`),
    ``,
    `【作答記錄】`,
    ...detail.attempts.map((a) => `${a.studentName}（${a.novaId}）・${a.status === "completed" ? "已完成" : "作答中"}・${a.completedAt ? formatTaipeiDateTime(a.completedAt) : a.startedAt ? formatTaipeiDateTime(a.startedAt) : "—"}・${a.score ?? "—"}/${a.total ?? "—"} 分${a.percent !== null ? `（${a.percent}%）` : ""}・用時 ${a.durationSeconds ?? "—"} 秒`),
  ];
  return lines;
}

/** Detailed per-paper report in 7 formats (same set as analysis-export). */
export async function paperReportExport(kind: PaperKind, id: string, formatValue: string | null, filters: DetailFilters = {}): Promise<Response> {
  const format: AnalysisFormat = parseAnalysisFormat(formatValue);
  const detail = await paperDetail(kind, id, filters);
  const lines = reportLines(detail);
  const filename = `StudyNova_題庫分析_${detail.paper.title}.${format}`;
  const headers = (body: BodyInit) => new Response(body, { headers: { "content-type": ANALYSIS_MIME[format], "content-disposition": `attachment; filename*=UTF-8''${encodeURIComponent(filename)}` } });
  if (format === "json") return headers(JSON.stringify(detail, null, 2));
  if (format === "txt") return headers(lines.join("\n"));
  if (format === "md") return headers(lines.map((l) => (l.startsWith("【") ? `## ${l}` : l)).join("\n\n"));
  if (format === "csv") {
    const rows = [["學生", "NOVA ID", "年級", "狀態", "開始時間", "完成時間", "用時秒數", "得分", "總分", "百分比"],
      ...detail.attempts.map((a) => [a.studentName, a.novaId, a.grade ? `高${["一", "二", "三"][a.grade - 1] ?? a.grade}` : "", a.status === "completed" ? "已完成" : "作答中",
        a.startedAt ? formatTaipeiDateTime(a.startedAt) : "", a.completedAt ? formatTaipeiDateTime(a.completedAt) : "",
        String(a.durationSeconds ?? ""), String(a.score ?? ""), String(a.total ?? ""), a.percent === null ? "" : `${a.percent}%`])];
    return headers("﻿" + rows.map((r) => r.map((c) => `"${String(c).replaceAll('"', '""')}"`).join(",")).join("\n"));
  }
  if (format === "xlsx") {
    const wb = new ExcelJS.Workbook();
    const summarySheet = wb.addWorksheet("分析報告");
    summarySheet.addRows(lines.map((l) => [l]));
    summarySheet.getColumn(1).width = 110;
    summarySheet.getRow(1).font = { bold: true, size: 14, color: { argb: EXPORT_BRAND.tealDark } };
    const attemptsSheet = wb.addWorksheet("作答記錄");
    attemptsSheet.addRow(["學生", "NOVA ID", "狀態", "完成時間", "用時秒數", "得分", "總分", "百分比"]);
    for (const a of detail.attempts) attemptsSheet.addRow([a.studentName, a.novaId, a.status === "completed" ? "已完成" : "作答中", a.completedAt ? formatTaipeiDateTime(a.completedAt) : "", a.durationSeconds ?? "", a.score ?? "", a.total ?? "", a.percent ?? ""]);
    styleExportHeaderRow(attemptsSheet.getRow(1));
    attemptsSheet.columns.forEach((c) => { c.width = 16; });
    attemptsSheet.views = [{ state: "frozen", ySplit: 1 }];
    const perQuestionSheet = wb.addWorksheet("逐題分析");
    perQuestionSheet.addRow(["題號", "題型", "主題", "作答人次", "答對人次", "答對率%", "鑑別度", "選項分布"]);
    for (const q of detail.perQuestion) perQuestionSheet.addRow([q.number, q.type, q.topic, q.answered, q.correct, q.correctRate ?? "", q.discrimination ?? "資料不足", q.optionDistribution.map((o) => `${o.letter}${o.isCorrect ? "*" : ""}:${o.count}`).join(" ")]);
    styleExportHeaderRow(perQuestionSheet.getRow(1));
    perQuestionSheet.columns.forEach((c) => { c.width = 16; });
    perQuestionSheet.views = [{ state: "frozen", ySplit: 1 }];
    return headers(new Uint8Array(await wb.xlsx.writeBuffer()));
  }
  if (format === "docx") {
    const doc = new Document({ sections: [{ children: lines.map((l) => new Paragraph({ children: [new TextRun({ text: l, bold: l.startsWith("【") || l.startsWith("StudyNova"), color: l.startsWith("【") || l.startsWith("StudyNova") ? "0B7A6B" : undefined, size: l.startsWith("StudyNova") ? 30 : 21 })] })) }] });
    return headers(new Uint8Array(await Packer.toBuffer(doc)));
  }
  // pdf — wrapped lines (never sliced), mint headings, footer + page numbers
  const pdf = await PDFDocument.create();
  const font = await embedCjkFont(pdf);
  let page = pdf.addPage([595, 842]);
  let pageNumber = 1;
  let y = 800;
  const footer = () => {
    page.drawText(sanitizeTextForCjkPdf(EXPORT_BRAND.name).text, { x: 40, y: 28, size: 8, font, color: rgb(0.4, 0.45, 0.55) });
    page.drawText(sanitizeTextForCjkPdf(`第 ${pageNumber} 頁`).text, { x: 510, y: 28, size: 8, font, color: rgb(0.4, 0.45, 0.55) });
  };
  footer();
  for (const line of lines) {
    const text = sanitizeTextForCjkPdf(line).text;
    const size = line.startsWith("StudyNova") ? 17 : line.startsWith("【") ? 12.5 : 10;
    const wrapped = text ? wrapLine(text, font, size, 515) : [""];
    for (const part of wrapped) {
      if (y < 52) { page = pdf.addPage([595, 842]); pageNumber += 1; y = 800; footer(); }
      if (part) page.drawText(part, { x: 40, y, size, font, color: line.startsWith("【") || line.startsWith("StudyNova") ? rgb(0.043, 0.478, 0.42) : rgb(0.1, 0.15, 0.2) });
      y -= size + 5;
    }
    if (line.startsWith("【")) y -= 4;
  }
  return headers(new Uint8Array(await pdf.save()));
}
