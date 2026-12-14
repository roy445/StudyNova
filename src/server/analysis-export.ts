// Question-bank answer analysis export (Wei 2026-12-13): the per-attempt
// 作答分析 (admin hub usage analysis) exportable in many formats.
//
// One shared data model feeds every format, so CSV / XLSX / PDF / JSON /
// DOCX / TXT / Markdown all carry the SAME analysis: the hub, the summary
// (same formulas as GET /admin/exam-hubs/:id/usage), and one row per
// attempt with user ID, name, grade, answer date and time (Wei 2026-12-13
// 10:15 refinement). Nothing is invented: the loader reads exactly the
// rows the usage analysis shows (latest 500 by startedAt, desc).
//
// Privacy: the loader takes an optional userId filter. The admin route
// passes none (all students); the student route passes the requester's own
// id, so a student can only ever export their own attempts.
import { and, desc, eq } from "drizzle-orm";
import ExcelJS from "exceljs";
import { Document, Header, ImageRun, Packer, Paragraph, TextRun } from "docx";
import { PDFDocument, rgb, type PDFFont, type PDFPage } from "pdf-lib";
import { db } from "@/db";
import { examHubs, examHubUsageLogs, users, userSettings } from "@/db/schema";
import { formatTaipeiDate, formatTaipeiDateTime } from "@/lib/date-time";
import { assertCjkGlyphCoverage, embedCjkFont, sanitizeTextForCjkPdf } from "./cjk-font";
import { fail, notFound } from "./core";
import { isLogoWatermarkEnabled, logoBuffer, type WatermarkScope } from "./logo-watermark";
import { wrapLine } from "./note-text";
import { EXPORT_BRAND, styleExportHeaderRow } from "./export-brand";

/** Cosmetic logo only: if the watermark config cannot be read (e.g. the
 *  database is briefly unavailable), the export still works — it just
 *  ships without the logo instead of failing the whole download. */
async function watermarkLogo(userId: string, scope: WatermarkScope): Promise<Buffer | null> {
  try {
    if (!(await isLogoWatermarkEnabled(userId, scope))) return null;
    return await logoBuffer();
  } catch {
    return null;
  }
}

export const EXPORT_ROW_LIMIT = 500;

export type AnalysisAttemptRow = {
  id: string;
  userId: string;
  displayName: string;
  novaId: string;
  grade: number | null;
  schoolLevel: string | null;
  action: string;
  startedAt: Date;
  completedAt: Date | null;
  durationSeconds: number;
  score: number | null;
  total: number | null;
};

export type AnalysisSummary = {
  totalSessions: number;
  completedSessions: number;
  uniqueUsers: number;
  averageDurationSeconds: number;
  averageScore: number;
};

export type AnalysisExportData = {
  hub: { id: string; name: string; examNumber: string; educationLevel: string; grade: number; targetScore: number };
  exportedAt: Date;
  scopeNote: string;
  summary: AnalysisSummary;
  rows: AnalysisAttemptRow[];
};

export const ANALYSIS_FORMATS = ["csv", "xlsx", "pdf", "json", "docx", "txt", "md"] as const;
export type AnalysisFormat = (typeof ANALYSIS_FORMATS)[number];

export const ANALYSIS_FORMAT_LABELS: Record<AnalysisFormat, string> = {
  csv: "CSV",
  xlsx: "XLSX（Excel）",
  pdf: "PDF",
  json: "JSON",
  docx: "DOCX（Word）",
  txt: "TXT",
  md: "Markdown",
};

export const ANALYSIS_MIME: Record<AnalysisFormat, string> = {
  csv: "text/csv; charset=utf-8",
  xlsx: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  pdf: "application/pdf",
  json: "application/json; charset=utf-8",
  docx: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
  txt: "text/plain; charset=utf-8",
  md: "text/markdown; charset=utf-8",
};

export function parseAnalysisFormat(value: string | null): AnalysisFormat {
  const format = (value ?? "csv").toLowerCase();
  if ((ANALYSIS_FORMATS as readonly string[]).includes(format)) return format as AnalysisFormat;
  throw fail("REQ_VALIDATION", { message: "匯出格式無效，請選擇 CSV、XLSX、PDF、JSON、DOCX、TXT 或 Markdown。" });
}

export function gradeLabel(schoolLevel: string | null, grade: number | null): string {
  if (grade == null) return "未填寫";
  const numeral = ["一", "二", "三"][grade - 1] ?? String(grade);
  if (schoolLevel === "senior") return `高${numeral}`;
  if (schoolLevel === "junior") return `國${numeral}`;
  return `${grade} 年級`;
}

function rowStatus(row: AnalysisAttemptRow): string {
  if (row.action === "completed") return "完成";
  if (row.action === "started") return "開始";
  return row.action;
}

function rowPercentage(row: AnalysisAttemptRow): number | null {
  if (row.action !== "completed" || !row.total) return null;
  return Math.round(((row.score ?? 0) / row.total) * 100);
}

function rowAnswerDate(row: AnalysisAttemptRow): string {
  return formatTaipeiDate(row.completedAt ?? row.startedAt);
}

export const ANALYSIS_COLUMNS = ["序號", "使用者ID", "姓名", "Nova ID", "年級", "狀態", "作答日期", "開始時間", "完成時間", "用時（秒）", "得分", "滿分", "得分率"];

/** The one table every tabular format (CSV / XLSX) renders from. */
export function analysisToTable(data: AnalysisExportData): { headers: string[]; rows: string[][] } {
  const rows = data.rows.map((row, index) => {
    const percentage = rowPercentage(row);
    const completed = row.action === "completed";
    return [
      String(index + 1),
      row.userId,
      row.displayName,
      row.novaId,
      gradeLabel(row.schoolLevel, row.grade),
      rowStatus(row),
      rowAnswerDate(row),
      formatTaipeiDateTime(row.startedAt),
      row.completedAt ? formatTaipeiDateTime(row.completedAt) : "尚未完成",
      String(row.durationSeconds),
      completed ? String(row.score ?? 0) : "尚未完成",
      completed ? String(row.total ?? 0) : "尚未完成",
      percentage === null ? "—" : `${percentage}%`,
    ];
  });
  return { headers: ANALYSIS_COLUMNS, rows };
}

export function analysisSummaryLines(data: AnalysisExportData): string[] {
  const { hub, summary } = data;
  return [
    `試卷：${hub.name}`,
    `考試：${hub.examNumber}・${gradeLabel(hub.educationLevel, hub.grade)}・目標 ${hub.targetScore} 分`,
    `匯出時間：${formatTaipeiDateTime(data.exportedAt)}`,
    `匯出範圍：${data.scopeNote}`,
    `使用次數：${summary.totalSessions}`,
    `完成：${summary.completedSessions}`,
    `不重複使用者：${summary.uniqueUsers}`,
    `平均時間：${summary.averageDurationSeconds} 秒`,
    `平均得分：${summary.averageScore}%`,
  ];
}

/** The one line list every text format (PDF / DOCX / TXT / Markdown) renders from. */
export function analysisToLines(data: AnalysisExportData): string[] {
  const lines = [...analysisSummaryLines(data), ""];
  data.rows.forEach((row, index) => {
    const percentage = rowPercentage(row);
    lines.push(
      `${index + 1}. ${row.displayName}（${row.novaId}）`,
      `使用者ID：${row.userId}`,
      `年級：${gradeLabel(row.schoolLevel, row.grade)}`,
      `狀態：${rowStatus(row)}`,
      `作答日期：${rowAnswerDate(row)}`,
      `開始時間：${formatTaipeiDateTime(row.startedAt)}`,
      `完成時間：${row.completedAt ? formatTaipeiDateTime(row.completedAt) : "尚未完成"}`,
      `用時：${row.durationSeconds} 秒`,
      `得分：${row.action === "completed" ? `${row.score ?? 0}/${row.total ?? 0}${percentage === null ? "" : `・${percentage}%`}` : "尚未完成"}`,
      "",
    );
  });
  return lines;
}

export function renderAnalysisCsv(data: AnalysisExportData): string {
  const { headers, rows } = analysisToTable(data);
  const quote = (value: string) => `"${value.replaceAll('"', '""')}"`;
  return `\uFEFF${headers.map(quote).join(",")}\n${rows.map((row) => row.map(quote).join(",")).join("\n")}`;
}

export function renderAnalysisJson(data: AnalysisExportData): string {
  return JSON.stringify({
    version: 1,
    exportedAt: data.exportedAt.toISOString(),
    paper: { id: data.hub.id, name: data.hub.name, examNumber: data.hub.examNumber, grade: gradeLabel(data.hub.educationLevel, data.hub.grade), targetScore: data.hub.targetScore },
    scope: data.scopeNote,
    summary: data.summary,
    rows: data.rows.map((row, index) => ({
      index: index + 1,
      userId: row.userId,
      displayName: row.displayName,
      novaId: row.novaId,
      grade: row.grade,
      gradeLabel: gradeLabel(row.schoolLevel, row.grade),
      status: rowStatus(row),
      answerDate: rowAnswerDate(row),
      startedAt: row.startedAt.toISOString(),
      completedAt: row.completedAt ? row.completedAt.toISOString() : null,
      durationSeconds: row.durationSeconds,
      score: row.action === "completed" ? row.score : null,
      total: row.action === "completed" ? row.total : null,
      percentage: rowPercentage(row),
    })),
  }, null, 2);
}

export function renderAnalysisText(data: AnalysisExportData, markdown = false): string {
  const title = `作答分析：${data.hub.name}`;
  const lines = analysisToLines(data);
  if (!markdown) return [title, ...lines].join("\n");
  const md = [`# ${title}`];
  for (const line of lines) {
    if (/^\d+\. /.test(line)) md.push(`## ${line}`);
    else if (line === "") md.push("");
    else md.push(`- ${line}`);
  }
  return md.join("\n");
}

export async function renderAnalysisXlsx(data: AnalysisExportData, userId: string): Promise<Buffer> {
  const workbook = new ExcelJS.Workbook();
  const summarySheet = workbook.addWorksheet("摘要");
  summarySheet.addRow(["項目", "內容"]);
  for (const line of analysisSummaryLines(data)) {
    const [key, ...rest] = line.split("：");
    summarySheet.addRow([key, rest.join("：")]);
  }
  styleExportHeaderRow(summarySheet.getRow(1));
  summarySheet.columns = [{ width: 18 }, { width: 64 }];
  const { headers, rows } = analysisToTable(data);
  const sheet = workbook.addWorksheet("作答紀錄");
  sheet.addRow(headers);
  rows.forEach((row) => sheet.addRow(row));
  styleExportHeaderRow(sheet.getRow(1));
  sheet.autoFilter = { from: { row: 1, column: 1 }, to: { row: 1, column: headers.length } };
  sheet.views = [{ state: "frozen", ySplit: 1 }];
  const widths = [6, 38, 12, 12, 8, 8, 12, 20, 20, 10, 8, 8, 8];
  sheet.columns.forEach((column, index) => { column.width = widths[index] ?? 14; });
  const logoBytes = await watermarkLogo(userId, "xlsx-exports");
  if (logoBytes) {
    const imageId = workbook.addImage({ buffer: logoBytes as never, extension: "png" });
    sheet.addImage(imageId, { tl: { col: Math.max(0, headers.length - 2), row: 0 }, ext: { width: 52, height: 52 } });
  }
  return Buffer.from(await workbook.xlsx.writeBuffer());
}

export async function renderAnalysisDocx(data: AnalysisExportData, userId: string): Promise<Buffer> {
  const lines = analysisToLines(data);
  const children = [
    new Paragraph({ children: [new TextRun({ text: `${EXPORT_BRAND.name}・作答分析`, bold: true, size: 24, color: "0B7A6B" })] }),
    new Paragraph({ children: [new TextRun({ text: `試卷：${data.hub.name}`, bold: true, size: 30 })] }),
    ...lines.map((line) => new Paragraph({ children: [new TextRun({ text: line, bold: /^\d+\. /.test(line), size: 20 })] })),
  ];
  const logoBytes = await watermarkLogo(userId, "docx-exports");
  const headers = logoBytes
    ? { default: new Header({ children: [new Paragraph({ children: [new ImageRun({ data: logoBytes, transformation: { width: 42, height: 42 }, type: "png" })] })] }) }
    : undefined;
  return Packer.toBuffer(new Document({ sections: [{ headers, children }] }));
}

export async function renderAnalysisPdf(data: AnalysisExportData, userId: string): Promise<Buffer> {
  const safeLines = analysisToLines(data).map((line) => sanitizeTextForCjkPdf(line).text);
  const safeTitle = sanitizeTextForCjkPdf(`作答分析：${data.hub.name}`).text;
  assertCjkGlyphCoverage([safeTitle, "StudyNova 題庫作答分析", ...safeLines].join("\n"), "作答分析 PDF 匯出");
  const pdf = await PDFDocument.create();
  const font = await embedCjkFont(pdf);
  const logoBytes = await watermarkLogo(userId, "pdf-exports");
  const logo = logoBytes ? await pdf.embedPng(logoBytes) : null;
  let page = pdf.addPage([595, 842]);
  let y = 795;
  const margin = 42;
  const width = 511;
  const drawLine = (text: string, lineY: number, size: number, color = rgb(0.13, 0.16, 0.22)) => {
    for (const line of wrapLine(text, font, size, width - 16)) {
      page.drawText(line, { x: margin, y: lineY, size, font, color });
      lineY -= size + 4;
    }
    return lineY;
  };
  const newPage = () => {
    page = pdf.addPage([595, 842]);
    y = 795;
    page.drawText("StudyNova 題庫作答分析", { x: margin, y, size: 9, font, color: rgb(0.043, 0.478, 0.42) });
    if (logo) page.drawImage(logo, { x: 485, y: 34, width: 72, height: 72, opacity: 0.2 });
    y -= 28;
  };
  y = drawLine(safeTitle, y, 18, rgb(0.043, 0.478, 0.42));
  page.drawRectangle({ x: margin, y: y - 8, width: 64, height: 3, color: rgb(0.055, 0.624, 0.541) });
  y -= 22;
  page.drawText(`共 ${data.rows.length} 筆・${data.scopeNote}・產生日期 ${formatTaipeiDate(data.exportedAt)}`, { x: margin, y, size: 9, font, color: rgb(0.35, 0.4, 0.46) });
  if (logo) page.drawImage(logo, { x: 485, y: 34, width: 72, height: 72, opacity: 0.2 });
  y -= 26;
  for (const line of analysisSummaryLines(data).map((item) => sanitizeTextForCjkPdf(item).text)) {
    if (y < 80) newPage();
    y = drawLine(line, y, 10);
  }
  y -= 8;
  data.rows.forEach((row, index) => {
    const percentage = rowPercentage(row);
    const block = [
      `${index + 1}. ${row.displayName}（${row.novaId}）`,
      `使用者ID：${row.userId}`,
      `年級：${gradeLabel(row.schoolLevel, row.grade)}`,
      `狀態：${rowStatus(row)}`,
      `作答日期：${rowAnswerDate(row)}`,
      `開始時間：${formatTaipeiDateTime(row.startedAt)}`,
      `完成時間：${row.completedAt ? formatTaipeiDateTime(row.completedAt) : "尚未完成"}`,
      `用時：${row.durationSeconds} 秒`,
      `得分：${row.action === "completed" ? `${row.score ?? 0}/${row.total ?? 0}${percentage === null ? "" : `・${percentage}%`}` : "尚未完成"}`,
    ].map((line) => sanitizeTextForCjkPdf(line).text);
    const needed = block.length * 16 + 20;
    if (y < 60 + needed) newPage();
    page.drawRectangle({ x: margin - 8, y: y - needed + 8, width, height: needed, color: rgb(index % 2 ? 0.97 : 0.93, index % 2 ? 0.99 : 0.97, index % 2 ? 0.98 : 0.96), borderColor: rgb(0.79, 0.88, 0.86), borderWidth: 0.6 });
    let lineY = y - 2;
    block.forEach((line, lineIndex) => { lineY = drawLine(line, lineY, lineIndex === 0 ? 12 : 9.5, lineIndex === 0 ? rgb(0.118, 0.161, 0.231) : rgb(0.18, 0.22, 0.28)); });
    y -= needed + 8;
  });
  return Buffer.from(await pdf.save());
}

/** Same rows the usage analysis shows: latest 500 by startedAt desc. */
export async function loadHubUsageExport(args: { hubId: string; userId?: string }): Promise<AnalysisExportData> {
  const hub = (await db.select({ id: examHubs.id, name: examHubs.name, examNumber: examHubs.examNumber, educationLevel: examHubs.educationLevel, grade: examHubs.grade, targetScore: examHubs.targetScore }).from(examHubs).where(eq(examHubs.id, args.hubId)).limit(1))[0];
  if (!hub) throw notFound("找不到段考專區");
  const conditions = [eq(examHubUsageLogs.hubId, args.hubId)];
  // Privacy: a student export passes their own id, so the query can only
  // ever return their own rows. The admin route passes no userId.
  if (args.userId) conditions.push(eq(examHubUsageLogs.userId, args.userId));
  const rows = await db.select({
    id: examHubUsageLogs.id,
    userId: examHubUsageLogs.userId,
    displayName: users.displayName,
    novaId: users.novaId,
    grade: userSettings.grade,
    schoolLevel: userSettings.schoolLevel,
    action: examHubUsageLogs.action,
    startedAt: examHubUsageLogs.startedAt,
    completedAt: examHubUsageLogs.completedAt,
    durationSeconds: examHubUsageLogs.durationSeconds,
    score: examHubUsageLogs.score,
    total: examHubUsageLogs.total,
  }).from(examHubUsageLogs)
    .innerJoin(users, eq(examHubUsageLogs.userId, users.userId))
    .leftJoin(userSettings, eq(userSettings.userId, examHubUsageLogs.userId))
    .where(and(...conditions))
    .orderBy(desc(examHubUsageLogs.startedAt))
    .limit(EXPORT_ROW_LIMIT);
  const completed = rows.filter((row) => row.action === "completed");
  // Summary formulas identical to GET /admin/exam-hubs/:id/usage.
  const summary: AnalysisSummary = {
    totalSessions: rows.length,
    completedSessions: completed.length,
    uniqueUsers: new Set(rows.map((row) => row.userId)).size,
    averageDurationSeconds: completed.length ? Math.round(completed.reduce((sum, row) => sum + row.durationSeconds, 0) / completed.length) : 0,
    averageScore: completed.length ? Math.round(completed.reduce((sum, row) => sum + (row.total ? (row.score ?? 0) / row.total * 100 : 0), 0) / completed.length) : 0,
  };
  return {
    hub,
    exportedAt: new Date(),
    scopeNote: `作答紀錄（最多 ${EXPORT_ROW_LIMIT} 筆，依開始時間倒序）`,
    summary,
    rows: rows.map((row) => ({ ...row, grade: row.grade ?? null, schoolLevel: row.schoolLevel ?? null })),
  };
}

export function analysisExportFilename(hubName: string, exportedAt: Date, format: AnalysisFormat): string {
  const date = formatTaipeiDate(exportedAt).replaceAll("/", "-");
  const safeName = hubName.replace(/[\\/:*?"<>|\r\n\t]/g, "_").replace(/\s+/g, "_").slice(0, 60) || "未命名試卷";
  return `StudyNova_作答分析_${safeName}_${date}.${format}`;
}

export async function analysisExportResponse(data: AnalysisExportData, format: AnalysisFormat, userId: string): Promise<Response> {
  const filename = analysisExportFilename(data.hub.name, data.exportedAt, format);
  const disposition = `attachment; filename="${filename}"; filename*=UTF-8''${encodeURIComponent(filename)}`;
  if (format === "json") return new Response(renderAnalysisJson(data), { headers: { "content-type": ANALYSIS_MIME.json, "content-disposition": disposition } });
  if (format === "csv") return new Response(renderAnalysisCsv(data), { headers: { "content-type": ANALYSIS_MIME.csv, "content-disposition": disposition } });
  if (format === "txt" || format === "md") return new Response(renderAnalysisText(data, format === "md"), { headers: { "content-type": ANALYSIS_MIME[format], "content-disposition": disposition } });
  const buffer = format === "pdf" ? await renderAnalysisPdf(data, userId) : format === "docx" ? await renderAnalysisDocx(data, userId) : await renderAnalysisXlsx(data, userId);
  return new Response(new Uint8Array(buffer) as unknown as BodyInit, { headers: { "content-type": ANALYSIS_MIME[format], "content-disposition": disposition } });
}
