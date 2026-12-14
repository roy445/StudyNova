// Shared export branding (Wei 2026-12-14): every site export — vocab PDF,
// learning report, analysis, analytics, error log, admin CSV, personal data
// export — uses the current 清新薄荷 brand, Chinese field labels and Taipei
// dates instead of each module inventing its own old style.
import { formatTaipeiDateTime } from "@/lib/date-time";

export const EXPORT_BRAND = {
  name: "StudyNova 高中英文題庫",
  // 清新薄荷
  teal: "FF0E9F8A",
  tealDark: "FF0B7A6B",
  mintSoft: "FFD9F2EE",
  cream: "FFFFF8EC",
  ink: "FF1E293B",
} as const;

/** Chinese display names for raw export field keys. Unknown keys pass through. */
export const EXPORT_FIELD_LABELS: Record<string, string> = {
  id: "識別碼",
  userId: "使用者 ID",
  novaId: "Nova ID",
  displayName: "姓名",
  email: "電子郵件",
  role: "角色",
  status: "狀態",
  tier: "方案",
  nova: "Nova 餘額",
  amount: "變動點數",
  balanceAfter: "變動後餘額",
  reason: "原因",
  source: "來源",
  createdAt: "建立時間",
  updatedAt: "更新時間",
  subject: "科目",
  examName: "考試名稱",
  examDate: "考試日期",
  score: "得分",
  fullScore: "滿分",
  percentage: "得分率",
  provider: "AI 服務來源",
  model: "AI 模型",
  feature: "功能",
  success: "是否成功",
  inputTokens: "輸入 Token",
  outputTokens: "輸出 Token",
  latencyMs: "延遲（毫秒）",
  weekCode: "週次代碼",
  correct: "答對題數",
  total: "總題數",
  recite: "背誦完成",
  title: "標題",
  progress: "進度",
  completedAt: "完成時間",
  minutes: "學習分鐘數",
  word: "英文單字",
  meaning: "中文意思",
  partOfSpeech: "詞性",
  phonetic: "音標",
  phrase: "相關片語",
  phraseMeaning: "片語中文",
  example: "英文例句",
  exampleZh: "例句中文",
  importantInfo: "補充／小提點",
  supplement: "補充",
  tip: "小提點",
  familiarity: "熟悉度",
  reviewCount: "複習次數",
  wrongCount: "答錯次數",
  mastery: "掌握程度",
  nextReviewAt: "下次複習時間",
  dataset: "資料類型代碼",
  datasetLabel: "資料類型",
  content: "內容",
  summary: "摘要",
  description: "說明",
  category: "分類",
  grade: "年級",
  schoolLevel: "學制",
  durationSeconds: "用時（秒）",
  startedAt: "開始時間",
  answerDate: "作答日期",
};

export function exportFieldLabel(key: string): string {
  return EXPORT_FIELD_LABELS[key] ?? key;
}

/** Human-readable cell value: Taipei time for dates, 是/否 for booleans. */
export function exportCellValue(value: unknown): string {
  if (value === null || value === undefined) return "";
  if (value instanceof Date) return formatTaipeiDateTime(value);
  if (typeof value === "boolean") return value ? "是" : "否";
  if (typeof value === "object") return JSON.stringify(value);
  return String(value);
}

/** Rows with Chinese headers + readable values, for CSV/XLSX exports. */
export function labelledExportRows(rows: Array<Record<string, unknown>>): Array<Record<string, string>> {
  return rows.map((row) =>
    Object.fromEntries(Object.entries(row).map(([key, value]) => [exportFieldLabel(key), exportCellValue(value)])),
  );
}

type HeaderRow = {
  font: unknown;
  fill: unknown;
  alignment?: unknown;
  height?: number;
};

/** Mint header style shared by every XLSX export. */
export function styleExportHeaderRow(row: HeaderRow): void {
  row.font = { bold: true, color: { argb: "FFFFFFFF" }, size: 11 };
  row.fill = { type: "pattern", pattern: "solid", fgColor: { argb: EXPORT_BRAND.tealDark } };
  row.alignment = { vertical: "middle", wrapText: true };
  row.height = 22;
}

export function exportGeneratedLabel(now = new Date()): string {
  return `匯出時間：${formatTaipeiDateTime(now).replace(/[\u00a0\u202f]/g, " ")}（台灣時間）`;
}
