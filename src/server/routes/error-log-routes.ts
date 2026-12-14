import { and, desc, eq, gte, ilike, lte, or } from "drizzle-orm";
import { z } from "zod";
import { PDFDocument, StandardFonts, rgb } from "pdf-lib";
import { db } from "@/db";
import { errorDebugRuns, systemLogs, users, userSettings } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { assertCjkGlyphCoverage, embedCjkFont } from "../cjk-font";
import { wrapLine } from "../note-text";
import { formatTaipeiDate, formatTaipeiDateTime } from "@/lib/date-time";
import { runAiJson } from "../ai";
import { notFound } from "../core";

function buildConditions(ctx: Parameters<NonNullable<RouteDef["handler"]>>[0]) {
  const level = ctx.query.get("level") ?? "error";
  const scope = ctx.query.get("scope")?.trim();
  const q = ctx.query.get("q")?.trim();
  const from = ctx.query.get("from");
  const to = ctx.query.get("to");
  return {
    level,
    from,
    to,
    conditions: [
      level !== "all" ? eq(systemLogs.level, level) : undefined,
      scope ? ilike(systemLogs.scope, `%${scope}%`) : undefined,
      q ? or(ilike(systemLogs.message, `%${q}%`), ilike(systemLogs.scope, `%${q}%`)) : undefined,
      from ? gte(systemLogs.createdAt, new Date(from)) : undefined,
      to ? lte(systemLogs.createdAt, new Date(to)) : undefined,
    ].filter(Boolean),
  };
}

// 錯誤列表要顯示使用者（名字／NOVA ID／年級）：systemLogs 只有 userId，
// 所以 LEFT JOIN users + userSettings。PDF 匯出共用同一份欄位。
const errorLogSelect = {
  id: systemLogs.id,
  userId: systemLogs.userId,
  userName: users.displayName,
  userNovaId: users.novaId,
  userGrade: userSettings.grade,
  userSchoolLevel: userSettings.schoolLevel,
  level: systemLogs.level,
  scope: systemLogs.scope,
  message: systemLogs.message,
  meta: systemLogs.meta,
  fingerprint: systemLogs.fingerprint,
  occurrenceCount: systemLogs.occurrenceCount,
  firstSeenAt: systemLogs.firstSeenAt,
  lastSeenAt: systemLogs.lastSeenAt,
  resolvedAt: systemLogs.resolvedAt,
  createdAt: systemLogs.createdAt,
};

function errorLogQuery() {
  return db.select(errorLogSelect).from(systemLogs)
    .leftJoin(users, eq(users.userId, systemLogs.userId))
    .leftJoin(userSettings, eq(userSettings.userId, systemLogs.userId));
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/admin/error-logs",
    auth: "admin",
    handler: async (ctx) => {
      const page = Math.max(1, Number(ctx.query.get("page") ?? 1) || 1);
      const pageSize = Math.min(100, Math.max(10, Number(ctx.query.get("pageSize") ?? 50) || 50));
      const { conditions } = buildConditions(ctx);
      const rows = await errorLogQuery().where(conditions.length ? and(...conditions) : undefined).orderBy(desc(systemLogs.createdAt)).limit(pageSize).offset((page - 1) * pageSize);
      return { logs: rows, page, pageSize, total: rows.length };
    },
  }),
  route({
    method: "GET",
    path: "/admin/error-logs/pdf",
    auth: "admin",
    handler: async (ctx) => {
      const { conditions, level, from, to } = buildConditions(ctx);
      const rows = await errorLogQuery().where(conditions.length ? and(...conditions) : undefined).orderBy(desc(systemLogs.createdAt)).limit(5000);
      const pdf = await PDFDocument.create();
      const font = await embedCjkFont(pdf);
      let page = pdf.addPage([595, 842]);
      let y = 808;
      const add = (text: string, size = 9, color = rgb(0.12, 0.12, 0.16)) => {
        // 舊版用 text.slice(0, 125) 直接截斷：長訊息被靜默切掉、長行又會超出頁面。
        // 現在用實測寬度換行，完整印出，不截斷。
        for (const line of wrapLine(text, font, size, 527)) {
          if (y < 45) { page = pdf.addPage([595, 842]); y = 808; }
          assertCjkGlyphCoverage(line, "錯誤報告 PDF");
          page.drawText(line, { x: 34, y, size, font, color });
          y -= size >= 14 ? 24 : 14;
        }
      };
      add("StudyNova 高中英文題庫・錯誤日誌報告", 16, rgb(0.043, 0.478, 0.42));
      add(`匯出範圍：${from || "全部"} 至 ${to || "全部"}・等級：${level === "all" ? "全部" : level}・共 ${rows.length} 筆・匯出時間：${formatTaipeiDateTime(new Date())}（台灣時間）`);
      y -= 8;
      for (const row of rows) {
        const meta = (row.meta ?? {}) as Record<string, unknown>;
        const grade = typeof row.userGrade === "number" ? (row.userSchoolLevel === "senior" ? `高${["一", "二", "三"][row.userGrade - 1] ?? row.userGrade}` : row.userSchoolLevel === "junior" ? `國${["一", "二", "三"][row.userGrade - 1] ?? row.userGrade}` : `${row.userGrade} 年級`) : "";
        add(`發生時間：${formatTaipeiDateTime(row.createdAt)}・等級：${row.level}・範圍：${row.scope}`, 9, rgb(0.043, 0.478, 0.42));
        add(`錯誤訊息：${row.message}`);
        add(`使用者：${row.userName ?? "系統／排程"}${row.userNovaId ? `（${row.userNovaId}${grade ? `・${grade}` : ""}）` : ""}・錯誤代碼：${String(meta.code ?? "未提供")}・追蹤編號：${String(meta.requestId ?? "未提供")}`);
        add(`API：${String(meta.method ?? "—")} ${String(meta.route ?? "—")}・出現 ${row.occurrenceCount ?? 1} 次・指紋：${row.fingerprint || "無"}`);
        add(`詳細資料：${JSON.stringify(meta)}`);
        y -= 5;
      }
      const data = await pdf.save();
      return new Response(new Uint8Array(data) as unknown as BodyInit, { headers: { "content-type": "application/pdf", "content-disposition": `attachment; filename="StudyNova_錯誤日誌_${formatTaipeiDate(new Date()).replaceAll("/", "-")}.pdf"` } });
    },
  }),
  route({
    method: "POST",
    path: "/admin/error-logs/:id/auto-debug",
    auth: "admin",
    rate: { limit: 12, windowSec: 3600, key: "admin-auto-debug" },
    handler: async (ctx) => {
      const admin = ctx.requireUser();
      const log = (await db.select().from(systemLogs).where(eq(systemLogs.id, ctx.params.id)).limit(1))[0];
      if (!log) throw notFound("找不到指定錯誤日誌");
      const meta = (log.meta ?? {}) as Record<string, unknown>;
      const errorCode = typeof meta.code === "string" ? meta.code : "SN-SYS-9901";
      const requestId = typeof meta.requestId === "string" ? meta.requestId : "未提供";
      const source = JSON.stringify({ id: log.id, scope: log.scope, level: log.level, message: log.message, meta: { ...meta, ip: undefined } }).slice(0, 12000);
      const { data, meta: aiMeta } = await runAiJson<{
        summary: string;
        severity: "低" | "中" | "高" | "阻斷";
        probableCause: string;
        userSteps: string[];
        adminChecks: string[];
        repairPrompt: string;
        safeToRetry: boolean;
      }>({
        feature: "admin_auto_debug",
        userId: admin.userId,
        system: "你是 StudyNova 的資深 SRE 與 TypeScript/Next.js 維運工程師。請分析提供的已脫敏錯誤日誌。不可猜測秘密、API key、密碼或直接執行任何修改；只輸出 JSON。repairPrompt 必須是一段可以直接交給修復 AI 的繁體中文指令，明確包含錯誤代碼、requestId、可能根因、建議檢查檔案與驗證方式。",
        parts: [{ kind: "text", text: `請診斷這筆錯誤：\n${source}` }],
        temperature: 0.1,
        maxOutputTokens: 1800,
      }, {
        summary: "AI 無法完成自動診斷，請依錯誤代碼與 requestId 查詢。",
        severity: "中",
        probableCause: "需要人工查看完整錯誤上下文。",
        userSteps: ["重新整理後重試一次", "保留錯誤代碼與 requestId"],
        adminChecks: ["依錯誤代碼查閱 /faq", "依 requestId 查詢 System Log"],
        repairPrompt: `請分析 ${errorCode}（requestId: ${requestId}）並提出最小修復方案。`,
        safeToRetry: true,
      });
      const result = { ...data, errorCode, requestId, sourceLogId: log.id, occurrenceCount: log.occurrenceCount, aiLatencyMs: aiMeta.latencyMs ?? null, generatedAt: new Date().toISOString() };
      await db.insert(errorDebugRuns).values({ systemLogId: log.id, adminId: admin.userId, runType: "diagnose", status: "completed", result });
      await db.insert(systemLogs).values({ userId: admin.userId, level: "error", scope: "auto-debug", message: `自動除錯完成：${errorCode}`, meta: { sourceLogId: log.id, errorCode, requestId, result } });
      return result;
    },
  }),
  route({
    method: "GET",
    path: "/admin/error-logs/:id/debug-history",
    auth: "admin",
    handler: async (ctx) => ({ runs: await db.select().from(errorDebugRuns).where(eq(errorDebugRuns.systemLogId, ctx.params.id)).orderBy(desc(errorDebugRuns.createdAt)).limit(50) }),
  }),
  route({
    method: "POST",
    path: "/admin/error-logs/:id/validate-fix",
    auth: "admin",
    rate: { limit: 30, windowSec: 3600, key: "admin-validate-fix" },
    handler: async (ctx) => {
      const admin = ctx.requireUser();
      const body = await ctx.json(z.object({ note: z.string().trim().max(1000).optional() }));
      const log = (await db.select().from(systemLogs).where(eq(systemLogs.id, ctx.params.id)).limit(1))[0];
      if (!log) throw notFound("找不到指定錯誤日誌");
      const previous = (await db.select().from(errorDebugRuns).where(and(eq(errorDebugRuns.systemLogId, log.id), eq(errorDebugRuns.runType, "validation"))).orderBy(desc(errorDebugRuns.createdAt)).limit(1))[0];
      const diagnosis = (await db.select().from(errorDebugRuns).where(and(eq(errorDebugRuns.systemLogId, log.id), eq(errorDebugRuns.runType, "diagnose"))).orderBy(desc(errorDebugRuns.createdAt)).limit(1))[0];
      const previousCount = Number((previous?.result as Record<string, unknown> | undefined)?.occurrenceCount ?? (diagnosis?.result as Record<string, unknown> | undefined)?.occurrenceCount ?? log.occurrenceCount);
      const currentCount = log.occurrenceCount;
      const passed = currentCount <= previousCount;
      const status = passed ? "passed" : "regressed";
      const result = { occurrenceCount: currentCount, previousValidatedCount: previousCount, status, checkedAt: new Date().toISOString(), errorCode: String((log.meta as Record<string, unknown>).code ?? "SN-SYS-9901"), requestId: String((log.meta as Record<string, unknown>).requestId ?? "未提供") };
      await db.insert(errorDebugRuns).values({ systemLogId: log.id, adminId: admin.userId, runType: "validation", status, result, note: body.note ?? "" });
      if (passed) await db.update(systemLogs).set({ resolvedAt: new Date() }).where(eq(systemLogs.id, log.id));
      return { ...result, sourceLogId: log.id, message: passed ? "驗證通過：目前沒有新增同類錯誤。" : "驗證未通過：同類錯誤發生次數仍在增加。" };
    },
  }),
];
