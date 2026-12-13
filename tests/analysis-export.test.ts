import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import ExcelJS from "exceljs";
import JSZip from "jszip";
import {
  ANALYSIS_COLUMNS,
  analysisExportFilename,
  analysisToTable,
  gradeLabel,
  parseAnalysisFormat,
  renderAnalysisCsv,
  renderAnalysisDocx,
  renderAnalysisJson,
  renderAnalysisPdf,
  renderAnalysisText,
  renderAnalysisXlsx,
  type AnalysisExportData,
} from "@/server/analysis-export";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const USER_A = "11111111-2222-4333-8444-555555555555";
const USER_B = "22222222-3333-4444-8555-666666666666";
const USER_C = "33333333-4444-4555-8666-777777777777";

function fixture(): AnalysisExportData {
  return {
    hub: { id: "hub-1", name: "高一 英文 練習題1", examNumber: "期末考", educationLevel: "senior", grade: 1, targetScore: 88 },
    exportedAt: new Date("2026-12-12T02:00:00.000Z"),
    scopeNote: "作答紀錄（最多 500 筆，依開始時間倒序）",
    summary: { totalSessions: 3, completedSessions: 2, uniqueUsers: 3, averageDurationSeconds: 2250, averageScore: 83 },
    rows: [
      { id: "row-1", userId: USER_A, displayName: "王小明", novaId: "nova123", grade: 1, schoolLevel: "senior", action: "completed", startedAt: new Date("2026-12-12T02:00:00.000Z"), completedAt: new Date("2026-12-12T02:45:00.000Z"), durationSeconds: 2700, score: 80, total: 88 },
      { id: "row-2", userId: USER_B, displayName: "李小華", novaId: "nova456", grade: null, schoolLevel: null, action: "completed", startedAt: new Date("2026-12-11T10:00:00.000Z"), completedAt: new Date("2026-12-11T10:30:00.000Z"), durationSeconds: 1800, score: 60, total: 80 },
      { id: "row-3", userId: USER_C, displayName: "陳小美", novaId: "nova789", grade: 2, schoolLevel: "junior", action: "started", startedAt: new Date("2026-12-12T05:00:00.000Z"), completedAt: null, durationSeconds: 0, score: null, total: null },
    ],
  };
}

describe("analysis export: shared data model", () => {
  it("gradeLabel renders senior/junior grades and 未填寫 for missing profiles", () => {
    expect(gradeLabel("senior", 1)).toBe("高一");
    expect(gradeLabel("senior", 3)).toBe("高三");
    expect(gradeLabel("junior", 2)).toBe("國二");
    expect(gradeLabel(null, null)).toBe("未填寫");
    expect(gradeLabel("senior", null)).toBe("未填寫");
  });

  it("parseAnalysisFormat accepts the seven formats (case-insensitive) and rejects the rest", () => {
    expect(parseAnalysisFormat("csv")).toBe("csv");
    expect(parseAnalysisFormat("XLSX")).toBe("xlsx");
    expect(parseAnalysisFormat("pdf")).toBe("pdf");
    expect(parseAnalysisFormat("json")).toBe("json");
    expect(parseAnalysisFormat("docx")).toBe("docx");
    expect(parseAnalysisFormat("txt")).toBe("txt");
    expect(parseAnalysisFormat("md")).toBe("md");
    expect(parseAnalysisFormat(null)).toBe("csv");
    expect(() => parseAnalysisFormat("zip")).toThrow(/匯出格式無效/);
    expect(() => parseAnalysisFormat("exe")).toThrow(/匯出格式無效/);
  });

  it("the table carries the five required per-attempt fields in every row", () => {
    const { headers, rows } = analysisToTable(fixture());
    expect(headers).toEqual(ANALYSIS_COLUMNS);
    for (const column of ["使用者ID", "姓名", "年級", "作答日期", "開始時間", "完成時間"]) expect(headers).toContain(column);
    expect(rows).toHaveLength(3);
    // Completed row: full user id, name, grade, Taipei date + times, percentage.
    expect(rows[0]).toContain(USER_A);
    expect(rows[0]).toContain("王小明");
    expect(rows[0]).toContain("高一");
    expect(rows[0]).toContain("2026/12/12");
    expect(rows[0]).toContain("2026/12/12 10:00:00");
    expect(rows[0]).toContain("2026/12/12 10:45:00");
    expect(rows[0]).toContain("91%");
    // Missing profile renders 未填寫 instead of inventing a grade.
    expect(rows[1]).toContain("未填寫");
    expect(rows[1]).toContain("2026/12/11");
    // Incomplete attempt never shows a fake score.
    expect(rows[2]).toContain("國二");
    expect(rows[2]).toContain("尚未完成");
    expect(rows[2]).not.toContain("0/0");
  });

  it("filenames identify the paper and the Taipei date", () => {
    expect(analysisExportFilename("高一 英文 練習題1", new Date("2026-12-12T02:00:00.000Z"), "csv")).toBe("StudyNova_作答分析_高一_英文_練習題1_2026-12-12.csv");
    expect(analysisExportFilename("高一 英文 練習題1", new Date("2026-12-12T02:00:00.000Z"), "xlsx")).toBe("StudyNova_作答分析_高一_英文_練習題1_2026-12-12.xlsx");
  });
});

describe("analysis export: formats carry the same data", () => {
  it("CSV has the header plus one real row per attempt", () => {
    const csv = renderAnalysisCsv(fixture());
    expect(csv.startsWith("\uFEFF")).toBe(true);
    const lines = csv.split("\n");
    expect(lines).toHaveLength(4);
    expect(lines[0]).toContain('"使用者ID"');
    expect(lines[0]).toContain('"年級"');
    expect(lines[0]).toContain('"作答日期"');
    expect(lines[1]).toContain(USER_A);
    expect(lines[1]).toContain("王小明");
    expect(lines[2]).toContain(USER_B);
    expect(lines[2]).toContain("未填寫");
    expect(lines[3]).toContain(USER_C);
    expect(lines[3]).toContain("尚未完成");
  });

  it("JSON parses with the same summary and rows, each carrying the five fields", () => {
    const parsed = JSON.parse(renderAnalysisJson(fixture())) as { summary: { totalSessions: number; averageScore: number }; rows: Array<Record<string, unknown>> };
    expect(parsed.summary).toEqual({ totalSessions: 3, completedSessions: 2, uniqueUsers: 3, averageDurationSeconds: 2250, averageScore: 83 });
    expect(parsed.rows).toHaveLength(3);
    expect(parsed.rows[0]).toMatchObject({ userId: USER_A, displayName: "王小明", grade: 1, gradeLabel: "高一", answerDate: "2026/12/12", startedAt: "2026-12-12T02:00:00.000Z", percentage: 91 });
    expect(parsed.rows[1]).toMatchObject({ grade: null, gradeLabel: "未填寫" });
    expect(parsed.rows[2]).toMatchObject({ completedAt: null, percentage: null, status: "開始" });
  });

  it("XLSX reads back with a summary sheet and the same attempt rows", async () => {
    const buffer = await renderAnalysisXlsx(fixture(), "admin-1");
    const workbook = new ExcelJS.Workbook();
    // ExcelJS's bundled Buffer type predates the generic Buffer in
    // @types/node 22; the bytes are identical, so cast at the boundary.
    await workbook.xlsx.load(buffer as unknown as Parameters<ExcelJS.Workbook["xlsx"]["load"]>[0]);
    expect(workbook.worksheets.map((sheet) => sheet.name)).toEqual(["摘要", "作答紀錄"]);
    const data = workbook.getWorksheet("作答紀錄")!;
    expect(data.rowCount).toBe(4);
    expect(data.getRow(1).values).toContain("使用者ID");
    expect(data.getRow(2).getCell(2).value).toBe(USER_A);
    expect(data.getRow(2).getCell(3).value).toBe("王小明");
    expect(data.getRow(2).getCell(5).value).toBe("高一");
    expect(data.getRow(3).getCell(5).value).toBe("未填寫");
    expect(data.getRow(4).getCell(2).value).toBe(USER_C);
    const summary = workbook.getWorksheet("摘要")!;
    const summaryText = summary.getColumn(1).values.join("|") + summary.getColumn(2).values.join("|");
    expect(summaryText).toContain("使用次數");
    expect(summaryText).toContain("3");
  });

  it("PDF is a real file whose text carries the paper, names, user ids and grades", async () => {
    const buffer = await renderAnalysisPdf(fixture(), "admin-1");
    expect(buffer.subarray(0, 4).toString("ascii")).toBe("%PDF");
    expect(buffer.length).toBeGreaterThan(2000);
    const { getDocument } = await import("pdfjs-dist/legacy/build/pdf.mjs");
    const pdf = await getDocument({ data: new Uint8Array(buffer), useWorkerFetch: false, isEvalSupported: false, disableFontFace: true }).promise;
    let text = "";
    for (let pageNumber = 1; pageNumber <= pdf.numPages; pageNumber += 1) {
      const content = await (await pdf.getPage(pageNumber)).getTextContent();
      text += content.items.map((item) => ("str" in item ? item.str : "")).join("");
    }
    expect(text).toContain("高一 英文 練習題1");
    expect(text).toContain("王小明");
    expect(text).toContain("李小華");
    expect(text).toContain("陳小美");
    expect(text).toContain(USER_A);
    expect(text).toContain("高一");
    expect(text).toContain("2026/12/12");
  });

  it("DOCX unzips to a document carrying the same rows", async () => {
    const buffer = await renderAnalysisDocx(fixture(), "admin-1");
    expect(buffer.subarray(0, 2).toString("ascii")).toBe("PK");
    const zip = await JSZip.loadAsync(new Uint8Array(buffer));
    const xml = await zip.file("word/document.xml")!.async("string");
    expect(xml).toContain("王小明");
    expect(xml).toContain("李小華");
    expect(xml).toContain(USER_A);
    expect(xml).toContain("高一");
    expect(xml).toContain("2026/12/12");
  });

  it("TXT and Markdown carry the same rows in plain text", () => {
    const txt = renderAnalysisText(fixture());
    expect(txt).toContain("作答分析：高一 英文 練習題1");
    expect(txt).toContain("王小明");
    expect(txt).toContain(USER_A);
    expect(txt).toContain("高一");
    expect(txt).toContain("2026/12/12");
    const md = renderAnalysisText(fixture(), true);
    expect(md.startsWith("# 作答分析：高一 英文 練習題1")).toBe(true);
    expect(md).toContain("## 1. 王小明");
    expect(md).toContain(`- 使用者ID：${USER_A}`);
  });

  it("every format exports the same attempts in the same order", async () => {
    const data = fixture();
    const csvIds = renderAnalysisCsv(data).split("\n").slice(1).map((line) => [USER_A, USER_B, USER_C].find((id) => line.includes(id)));
    const jsonIds = (JSON.parse(renderAnalysisJson(data)) as { rows: Array<{ userId: string }> }).rows.map((row) => row.userId);
    const workbook = new ExcelJS.Workbook();
    const xlsxBuffer = await renderAnalysisXlsx(data, "admin-1");
    await workbook.xlsx.load(xlsxBuffer as unknown as Parameters<ExcelJS.Workbook["xlsx"]["load"]>[0]);
    const sheet = workbook.getWorksheet("作答紀錄")!;
    const xlsxIds = [2, 3, 4].map((row) => String(sheet.getRow(row).getCell(2).value));
    expect(csvIds).toEqual([USER_A, USER_B, USER_C]);
    expect(jsonIds).toEqual([USER_A, USER_B, USER_C]);
    expect(xlsxIds).toEqual([USER_A, USER_B, USER_C]);
  });
});

describe("analysis export: route privacy", () => {
  it("the admin export route is admin-only and the student route is user-only with an own-id filter", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toMatch(/path: "\/admin\/exam-hubs\/:id\/usage\/export", auth: "admin"/);
    expect(routes).toMatch(/path: "\/exam-hubs\/:id\/my-usage\/export", auth: "user"/);
    expect(routes).toContain("loadHubUsageExport({ hubId: hub.id, userId: user.userId })");
    expect(routes).toContain("if (!hub.allowScoreAnalysis)");
  });

  it("the loader only returns another student's rows when no userId filter is passed", () => {
    const mod = read("src/server/analysis-export.ts");
    expect(mod).toContain("if (args.userId) conditions.push(eq(examHubUsageLogs.userId, args.userId));");
    expect(mod).toContain("export async function loadHubUsageExport");
  });

  it("the admin panel and the student result card both offer the export control", () => {
    const admin = read("src/app/admin/exam-hubs/page.tsx");
    expect(admin).toContain("/usage/export?format=${exportFormat}");
    expect(admin).toContain("匯出作答分析");
    const student = read("src/app/(app)/exam-hubs/[id]/page.tsx");
    expect(student).toContain("/my-usage/export?format=${exportFormat}");
    expect(student).toContain("匯出我的作答分析");
  });
});
