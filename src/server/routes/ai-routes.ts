import { del } from "@vercel/blob";
import { z } from "zod";
import { and, asc, desc, eq, inArray, isNull, ne, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  aiConversations,
  aiConversationFileContexts,
  aiMessages,
  aiMemory,
  studyMaterials,
  wrongQuestions,
  questions,
  studyPlans,
  tasks,
  notes,
  quizzes,
  gradeRecords,
  aiArtifacts,
  storageObjects,
  aiUsageLogs,
  vocabularyFolders,
} from "@/db/schema";
import { route, type Ctx, type RouteDef } from "../router";
import { badRequest, fail, forbidden, notFound, todayStr } from "../core";
import { consumeFeature, isProUser } from "../economy";
import { extractJson, getAiTokenBudget, runAiJson, aiConfigured } from "../ai";
import { subjectStats, buildPlan } from "./learning-routes";
import { assertArtifactBodyComplete, parseNoteMarkdown, renderArtifactPdf, renderMindMapImageCanvas, renderNoteImagesFromBody, resolveArtifactKind, sanitizeNumberStandardsWithoutPopulation } from "../ai-artifact-render";
import { applyLogoWatermark, isLogoWatermarkEnabled } from "../logo-watermark";
import { generateQuestions } from "./quiz-routes";
import { deleteObject, headBlobWithRetry, putObject, verifyBlobFileType, isBlobTypeMismatch, blobToken } from "../storage";
import { analysisScopes, fileContexts, solutionSessions } from "@/db/schema";
import { analyzeSolution, createFileContext } from "../unified-ai-engine";
import { AppError } from "../errors";
import { classifyUserContent, moderateUserContentLocal, recordModerationViolation } from "../content-moderation";
import { readObject } from "../storage";
import { AI_SOLUTION_UPLOAD_FEATURE } from "../quota-policy";
import { getAiPolicy, policyInstructions } from "../ai-policy";
import { ARTIFACT_STICKERS_ENABLED, parseStickerKinds, stripArtifactStickerMarkup } from "../novi-sticker-catalog";
import { formatProfileBlock, loadNoviMemory, loadUserSettings, NOVI_MEMORY_KEYS } from "../novi-memory";
import { buildUnitVocabArtifact, detectNoviZones, extractVocabSearch, isAdminDataRequest, noviSiteBrainPart, NOVI_ADMIN_REFUSAL_RULE, NOVI_SITE_BRAIN_RULE, NOVI_ZONES } from "../novi-site-brain";
import { noviStatus, type NoviStatus } from "@/lib/novi-status";
import { noviStatusStream } from "../novi-status-stream";
import { highlightEmptyMessage, isHighlightOnImageRequest, latestAttachmentIds } from "@/lib/novi-highlight";
import { detectHighlightBoxes, orientImageForHighlight, renderHighlightedImage } from "../novi-highlight-image";
import { artifactBodyRules, buildConversationHistoryPart, CHAT_HIGHLIGHT_RULE, CHAT_TRANSLATION_RULE, chatReplyMaxOutputTokens, detectNoviOutputIntent, enforceNoviOutputIntent, isLongFormChatRequest, isTranslationArtifactRequest, normalizeArtifactKind, NOVI_CONTINUITY_RULE, NOVI_HISTORY_MAX_MESSAGES, pageContextPart, PAGE_CONTEXT_OFF_HINT, PAGE_CONTEXT_RULE, resolveEffectiveUserText } from "../ai-chat-rules";
const MODES = {
  teacher: "學習教練模式：像一位有耐心的台灣國高中學習教練，先確認學生理解程度，再一步步教學。",
  solve: "解題模式：完整寫出解題步驟與最後答案，指出常見錯誤。",
  hint: "提示模式：絕對不要直接給答案，只給循序漸進的提示與引導問題。",
  exam: "考試模式：用考題口吻出題並在學生回答後給分與講評。",
  note: "筆記模式：把內容整理成結構化 markdown 筆記，重點條列。",
  wrong: "錯題模式：針對錯題找出錯誤原因、提供更簡單解法與類似題。",
  review: "複習模式：規劃複習順序，做間隔重複建議。",
  quick: "快速模式：用 3 句話內回答，直接給結論。",
} as const;
/** 每次新對話 Novi 的第一則訊息：自我介紹（Wei 2026-12-11：每一次新對話都要）。舊對話不重插。 */
export const NOVI_SELF_INTRO =
  "嗨，我是 Novi，你的專屬 AI 學習夥伴。把題目、文章或照片傳給我，我陪你一步一步弄懂；想規劃讀書、分析弱點或複習錯題，也可以直接說。今天需要我幫你什麼？";
const CONTEXT_KEYS = ["grades", "wrong", "materials", "plan", "tasks", "settings", "page"] as const;
const AI_SOLUTION_MAX_FILE_BYTES = 18 * 1024 * 1024;
const AI_SOLUTION_CONTENT_TYPES = new Set(["image/png", "image/jpeg", "image/webp", "image/avif", "image/heic", "application/pdf"]);
/** The database query is ordered newest-first; restore chronological order after limiting. */
export function latestConversationMessages<T>(newestFirstRows: T[], limit = NOVI_HISTORY_MAX_MESSAGES): T[] {
  return newestFirstRows.slice(0, limit).reverse();
}
function extractTruncatedJsonString(raw: string, fieldNames: string[]): string {
  const cleaned = raw.replace(/^\s*```(?:json|javascript|js)?\s*/i, "").trim();
  for (const field of fieldNames) {
    const marker = `"${field}"`;
    const markerIndex = cleaned.indexOf(marker);
    if (markerIndex < 0) continue;
    const openingQuote = cleaned.indexOf('"', cleaned.indexOf(":", markerIndex) + 1);
    if (openingQuote < 0) continue;
    let escaped = false;
    let value = "";
    for (let index = openingQuote + 1; index < cleaned.length; index += 1) {
      const character = cleaned[index];
      if (!escaped && character === '"') {
        try {
          return JSON.parse(`"${value}"`) as string;
        } catch {
          break;
        }
      }
      value += character;
      if (escaped) escaped = false;
      else escaped = character === "\\";
    }
    // The provider may stop exactly at maxOutputTokens, leaving the JSON
    // string without its closing quote. Decode the usable prefix instead of
    // discarding an otherwise helpful reply.
    try {
      return JSON.parse(`"${value.replace(/\\$/, "")}"`) as string;
    } catch {
      // Try a conservative fallback for a final incomplete escape sequence.
      return value.replace(/\\$/, "").replace(/\\n/g, "\n").replace(/\\r/g, "\r").replace(/\\t/g, "\t").replace(/\\"/g, '"');
    }
  }
  return "";
}
export function normalizeChatReply(data: Record<string, unknown>, rawText: string): string {
  const readFields = (value: Record<string, unknown>): string =>
    [value.reply, value.text, value.content, value.message, value.answer]
      .map((candidate) => (typeof candidate === "string" ? candidate.trim() : ""))
      .find(Boolean) ?? "";
  const direct = readFields(data);
  if (direct) return direct;
  const parsed = extractJson<Record<string, unknown>>(rawText, {});
  const extracted = readFields(parsed);
  if (extracted) return extracted;
  const truncated = extractTruncatedJsonString(rawText, ["reply", "text", "content", "message", "answer"]).trim();
  if (truncated) return truncated;
  const cleaned = rawText.trim().replace(/^```(?:json|markdown|md)?\s*/i, "").replace(/\s*```$/i, "").trim();
  if (!cleaned || cleaned.startsWith("{") || cleaned.startsWith("[")) return "";
  return cleaned;
}
/**
 * 組 Novi 對話用的使用者 context。
 *
 * 速度（Wei 2026-12-13：AI 回覆太慢）：舊版把 7 組查詢一個一個 await，
 * 在遠端 Neon 上每組都是一次來回，回覆前白白等掉幾百毫秒。現在各組
 * 查詢互相獨立，全部用 Promise.all 平行跑，只等最慢的那一組。
 *
 * 記憶（Wei 2026-12-13：Novi 記憶沒在運作、註冊問的問題要記住）：
 * 入門問卷的個人檔案（稱呼、年級、英文程度、學習方式、解釋偏好、
 * 每日目標）每一次對話都帶，不再被 "settings" 授權開關擋住——使用者
 * 在入門問卷時就被告知這些設定會直接影響 AI 建議，所以是入門時就
 * 同意給 Novi 用的。成績、錯題、教材、計畫、待辦、本頁內容仍維持
 * 逐對話授權。長期記憶（ai_memory）與最近聊過的主題也每次都帶，
 * Novi 才能跨對話記得使用者。
 */
export async function buildContext(userId: string, allow: string[], materialId: string | null, excludeConversationId?: string | null) {
  const profilePromise = loadUserSettings(userId).then((settings) => formatProfileBlock(settings));
  const memoryPromise = loadNoviMemory(userId);
  const topicsPromise = (async () => {
    const rows = await db
      .select({ title: aiConversations.title })
      .from(aiConversations)
      .where(and(eq(aiConversations.userId, userId), eq(aiConversations.archived, false), excludeConversationId ? ne(aiConversations.id, excludeConversationId) : sql`true`))
      .orderBy(desc(aiConversations.updatedAt))
      .limit(3);
    const titles = rows.map((r) => (r.title || "").trim()).filter((t) => t && t !== "新的對話");
    return titles.length ? `【最近聊過】${titles.join("；")}` : null;
  })();

  const gated: Array<Promise<string | null>> = [];
  if (allow.includes("grades")) {
    gated.push((async () => {
      const [stats, recent] = await Promise.all([
        subjectStats(userId),
        db.select().from(gradeRecords).where(eq(gradeRecords.userId, userId)).orderBy(desc(gradeRecords.examDate)).limit(5),
      ]);
      const blocks: string[] = [];
      if (stats.length) blocks.push(`【成績趨勢】${stats.map((s) => `${s.subject}: ${s.series.map((x) => Math.round(x.percentage)).join("→")}（平均 ${s.average}）`).join("；")}`);
      if (recent.length) blocks.push(`【最近成績】${recent.map((r) => `${r.examDate} ${r.subject} ${r.examName} ${r.score}/${r.fullScore}`).join("；")}`);
      return blocks.length ? blocks.join("\n\n") : null;
    })());
  }
  if (allow.includes("wrong")) {
    gated.push((async () => {
      const rows = await db
        .select({ stem: questions.stem, subject: wrongQuestions.subject, answer: questions.answer, count: wrongQuestions.wrongCount })
        .from(wrongQuestions)
        .innerJoin(questions, eq(questions.id, wrongQuestions.questionId))
        .where(and(eq(wrongQuestions.userId, userId), isNull(wrongQuestions.resolvedAt)))
        .orderBy(desc(wrongQuestions.wrongCount))
        .limit(8);
      return rows.length ? `【錯題】${rows.map((r) => `[${r.subject}] ${r.stem.slice(0, 60)}（錯 ${r.count} 次，正解 ${r.answer.join("/")}）`).join("；")}` : null;
    })());
  }
  if (allow.includes("plan")) {
    gated.push((async () => {
      const p = (await db.select().from(studyPlans).where(and(eq(studyPlans.userId, userId), eq(studyPlans.planDate, todayStr()))).limit(1))[0];
      return p ? `【今日計畫】共 ${p.totalMinutes} 分鐘：${p.blocks.map((b) => `${b.subject} ${b.minutes} 分（${b.focus}）${b.done ? "已完成" : ""}`).join("；")}` : null;
    })());
  }
  if (allow.includes("tasks")) {
    gated.push((async () => {
      const rows = await db.select().from(tasks).where(and(eq(tasks.userId, userId), eq(tasks.done, false))).limit(10);
      return rows.length ? `【待辦】${rows.map((t) => t.title).join("；")}` : null;
    })());
  }
  if (allow.includes("materials") && materialId) {
    gated.push((async () => {
      const m = (await db.select().from(studyMaterials).where(eq(studyMaterials.id, materialId)).limit(1))[0];
      return m && m.userId === userId ? `【教材：${m.title}】\n${m.content.slice(0, 8000)}` : null;
    })());
  }

  const [profile, memory, topics, ...gatedBlocks] = await Promise.all([profilePromise, memoryPromise, topicsPromise, ...gated]);
  const parts: string[] = [];
  if (profile) parts.push(profile);
  for (const block of gatedBlocks) if (block) parts.push(block);
  if (memory.length) parts.push(`【長期記憶】${memory.map((m) => `${m.key}: ${m.value}`).join("；")}`);
  if (topics) parts.push(topics);
  return parts.join("\n\n");
}
/** 收集產物要對照的原文：最近 3 則學生訊息＋對話附件的辨識文字（用來檢查單字是不是真的出現在文章裡）。 */
async function collectArtifactSourceText(conversationId: string, userId: string): Promise<string> {
  const parts: string[] = [];
  const userMessages = await db
    .select({ content: aiMessages.content })
    .from(aiMessages)
    .where(and(eq(aiMessages.conversationId, conversationId), eq(aiMessages.role, "user")))
    .orderBy(desc(aiMessages.createdAt))
    .limit(3);
  for (const message of userMessages) parts.push(message.content);
  const linked = await db
    .select({ detected: fileContexts.detected })
    .from(aiConversationFileContexts)
    .innerJoin(fileContexts, eq(fileContexts.id, aiConversationFileContexts.fileContextId))
    .where(and(eq(aiConversationFileContexts.conversationId, conversationId), eq(fileContexts.userId, userId)))
    .orderBy(asc(aiConversationFileContexts.createdAt))
    .limit(8);
  for (const item of linked) {
    const detected = item.detected as Array<{ kind?: unknown; text?: unknown }> | null;
    if (!Array.isArray(detected)) continue;
    for (const entry of detected) {
      if (entry && typeof entry.text === "string") parts.push(entry.text);
    }
  }
  return parts.join("\n").slice(0, 12000);
}

async function createAiArtifact(params: { userId: string; conversationId: string; messageId: string; kind: string; title: string; body: string; stickers?: string[]; isTranslationArtifact?: boolean; sourceText?: string; userText?: string; artifactChoice?: "split" | "original"; crowding?: { requestedCount?: number; suggestedCount?: number } }) {
  const title = params.title.slice(0, 120);
  const intent = detectNoviOutputIntent(params.userText ?? "");
  // 沒有註明適用對象的數字標準行自動拿掉，其餘照常建立；
  // 不要為了少數幾行讓整份產物失敗，也不要編造適用對象或寫「待補」。
  const sanitized = sanitizeNumberStandardsWithoutPopulation(stripArtifactStickerMarkup(params.body.slice(0, 20000)));
  const body = sanitized.body;
  if (sanitized.removed.length) {
    console.warn("[ai/artifact] removed number standards without population", { count: sanitized.removed.length, removed: sanitized.removed });
  }
  // 貼圖先砍掉：舊 payload 就算帶 stickers 也直接忽略，產物不放貼圖。
  const stickers = ARTIFACT_STICKERS_ENABLED ? parseStickerKinds(params.stickers) : [];
  // 匯出前擋下被截斷的殘句：寧可請 AI 繼續寫完，也不要存一份沒寫完的筆記。
  assertArtifactBodyComplete(body, { isTranslationArtifact: params.isTranslationArtifact, sourceText: params.sourceText });
  const safeFilename = title.replace(/[^a-zA-Z0-9\u4e00-\u9fff-]/g, "-").slice(0, 80);

  if (params.kind === "pdf") {
    // 浮水印：非 Pro 才打（Pro 一律乾淨），而且要管理員沒有關掉 PDF 浮水印。
    const watermarked = (await isLogoWatermarkEnabled(params.userId, "pdf-exports")) && !(await isProUser(params.userId));
    const data = await renderArtifactPdf(title, body, { isTranslationArtifact: params.isTranslationArtifact, sourceText: params.sourceText, watermark: watermarked, stickers, longPageFactor: params.artifactChoice === "original" && params.crowding?.suggestedCount ? Math.ceil(params.crowding.suggestedCount / Math.max(1, params.crowding.requestedCount ?? 1)) : undefined });
    const filename = `${safeFilename}.pdf`;
    const stored = await putObject({ userId: params.userId, filename, mimeType: "application/pdf", data, allow: ["pdf"] });
    const rows = await db.insert(aiArtifacts).values({ userId: params.userId, conversationId: params.conversationId, messageId: params.messageId, kind: params.kind, title: params.title, objectId: stored.id, preview: body.slice(0, 500), metadata: { mimeType: "application/pdf", filename, stickers, watermarked, outputIntent: intent.kind } }).returning();
    return { artifact: rows[0], artifacts: rows, pageCount: 1, omittedCount: 0, zones: [] as string[] };
  }

  // 圖片：分大區渲染。文章圖片預設只放單字／片語／文法／易混淆，
  // 摘要、翻譯、數字標準只有學生明確要求才進圖片。放不下就分頁成多張，
  // 每張都是一筆產物，聊天室依序顯示，不縮小字體硬塞。
  let imageBuffers: Buffer[];
  let zoneKinds: string[] = [];
  let omittedCount = 0;
  if (params.kind === "mind_map") {
    const items = parseNoteMarkdown(body).map((line) => line.text).filter(Boolean);
    if (params.artifactChoice === "split" && params.crowding?.suggestedCount) {
      const exact = Math.max(1, Math.min(10, params.crowding.suggestedCount));
      imageBuffers = Array.from({ length: exact }, (_, index) => {
        const start = Math.floor((items.length * index) / exact);
        const end = Math.floor((items.length * (index + 1)) / exact);
        return renderMindMapImageCanvas(title, items.slice(start, Math.max(start + 1, end)));
      });
    } else {
      // 維持原本張數：拉高畫布放完所有節點，不切掉。
      imageBuffers = [renderMindMapImageCanvas(title, items)];
    }
  } else {
    const rendered = renderNoteImagesFromBody(title, body, {
      includeSummary: intent.wantsSummary,
      includeTranslation: intent.wantsTranslation,
      includeStandards: intent.wantsStandards,
      // Wei 2026-12-15：挑 10 個單字就只放 10 個、預設只給 1 張圖，
      // 不自己加文法／片語／易混淆區把圖拆成 3 張。
      maxPages: params.artifactChoice === "split" && params.crowding?.suggestedCount ? params.crowding.suggestedCount : params.crowding?.requestedCount ?? intent.requestedImageCount ?? 1,
      exactPages: params.artifactChoice === "split" ? params.crowding?.suggestedCount : undefined,
      fitAll: params.artifactChoice === "original",
      wordLimit: intent.requestedWordCount,
      style: intent.style,
      wordOnly: Boolean(intent.requestedWordCount) && !/文法|片語|易混淆|grammar|phrase/i.test(params.userText ?? ""),
    });
    imageBuffers = rendered.images;
    zoneKinds = rendered.zones.map((zone) => zone.kind);
    omittedCount = rendered.omittedCount;
  }
  const watermarkEnabled = await isLogoWatermarkEnabled(params.userId, "ai-images");
  const artifacts = [];
  for (let index = 0; index < imageBuffers.length; index += 1) {
    const data = await applyLogoWatermark(imageBuffers[index], watermarkEnabled);
    const filename = imageBuffers.length > 1 ? `${safeFilename}-${index + 1}.png` : `${safeFilename}.png`;
    const stored = await putObject({ userId: params.userId, filename, mimeType: "image/png", data, allow: ["image"] });
    const rows = await db.insert(aiArtifacts).values({
      userId: params.userId,
      conversationId: params.conversationId,
      messageId: params.messageId,
      kind: params.kind,
      title: imageBuffers.length > 1 ? `${params.title}（${index + 1}/${imageBuffers.length}）` : params.title,
      objectId: stored.id,
      // 圖片產物的 preview 不放內文，避免聊天室在圖片下面再倒一份文字。
      preview: "",
      metadata: { mimeType: "image/png", filename, stickers, watermarked: watermarkEnabled, outputIntent: intent.kind, style: intent.style.label, zones: zoneKinds, page: index + 1, pageCount: imageBuffers.length, omittedCount },
    }).returning();
    artifacts.push(rows[0]);
  }
  return { artifact: artifacts[0], artifacts, pageCount: imageBuffers.length, omittedCount, zones: zoneKinds };
}


type NoviEmit = (status: NoviStatus) => void;
const NO_EMIT: NoviEmit = () => undefined;
function wantsNoviStream(ctx: Ctx): boolean { return (ctx.req.headers.get("accept") ?? "").includes("text/event-stream"); }

async function handleAiChatMessage(ctx: Ctx, emit: NoviEmit): Promise<unknown> {
const user = ctx.requireUser();
emit(noviStatus("reading_message"));
const body = await ctx.json(z.object({ content: z.string().min(1, "請輸入訊息").max(4000), contextId: z.string().uuid().optional(), contextIds: z.array(z.string().uuid()).max(8).default([]), featureKey: z.enum(["ai_context", "learning_ai_chat", "learning_ai_question_generation"]).default("ai_context"), pageContext: z.object({ url: z.string().max(500), title: z.string().max(200), text: z.string().max(8000) }).optional() }));
const conv = (await db.select().from(aiConversations).where(eq(aiConversations.id, ctx.params.id)).limit(1))[0];
if (!conv) throw notFound("找不到對話");
if (conv.userId !== user.userId) throw forbidden();
if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
// 速度：安全檢查分兩段。明確違規先由本機檢查擋下（同步、立即）；
// AI 分類器改成跟回覆生成平行跑，不再卡在回覆前面——以前每則訊息
// 都要先等一次完整模型呼叫（content_moderation）才開始回覆。
// 分類器若判定違規，下面會刪掉剛寫入的學生訊息、不存 AI 訊息、
// 照樣記警告；唯一差別是違規訊息也會耗一次 AI 額度（consumeFeature
// 已跑），這是換取每則正常訊息少等一次模型來回的代價。
const moderationParams = { userId: user.userId, content: body.content, channel: "ai_chat" as const, sourceId: conv.id, ip: ctx.ip, userAgent: ctx.req.headers.get("user-agent") ?? "" };
const localMatch = moderateUserContentLocal(moderationParams);
if (localMatch) await recordModerationViolation(moderationParams, localMatch, "local-multilingual-high-confidence");
const classifierPromise = classifyUserContent(moderationParams);
await consumeFeature(user.userId, body.featureKey);
const requestedContextIds = [...new Set([...(body.contextIds ?? []), ...(body.contextId ? [body.contextId] : [])])].slice(0, 8);
const [insertedUser] = await db.insert(aiMessages).values({ conversationId: conv.id, role: "user", content: body.content, action: requestedContextIds.length ? { type: "user_attachments", payload: { contextIds: requestedContextIds } } : null }).returning({ id: aiMessages.id });
// 對話上下文（Wei 2026-12-16：Novi 要讀紀錄接續話題）：先載最近 20 則
// （含剛寫入的本次訊息與 Novi 上次提出的 action），後面的意圖判斷、
// 專區偵測、產物規則都用「接續上一則」後的有效文字，學生只回
// 「繼續／那個／好／第 2 頁」也接得上。舊版只取 12 則再截尾 3500 字，
// 長文章一貼主題就被切掉，action 內容也完全沒送給模型。
const historyRows = await db
  .select({ id: aiMessages.id, role: aiMessages.role, content: aiMessages.content, action: aiMessages.action, actionStatus: aiMessages.actionStatus })
  .from(aiMessages)
  .where(eq(aiMessages.conversationId, conv.id))
  .orderBy(desc(aiMessages.createdAt))
  .limit(NOVI_HISTORY_MAX_MESSAGES);
const history = latestConversationMessages(historyRows, NOVI_HISTORY_MAX_MESSAGES);
const currentIndex = history.findIndex((m) => m.id === insertedUser?.id);
const beforeCurrent = currentIndex >= 0 ? history.slice(0, currentIndex) : history.slice(0, -1);
const previousUserText = [...beforeCurrent].reverse().find((m) => m.role === "user")?.content ?? null;
const previousAssistantText = [...beforeCurrent].reverse().find((m) => m.role !== "user")?.content ?? null;
const effectiveUserText = resolveEffectiveUserText({ current: body.content, previousUserText, previousAssistantText });
// 在上傳原圖上畫螢光筆（Wei 2026-12-20）：學生附圖說「畫重點」或
// 事後說「那張直接畫螢光筆」，都走這條——不經模型自由發揮產物，
// 伺服器直接列同意卡，同意後在原圖上疊筆觸、完整整張給回。
{
  // 只接最近一次上傳的那一批，不撈整段對話的舊附件（附件一次性）。
  const highlightIds = requestedContextIds.length ? requestedContextIds : latestAttachmentIds(beforeCurrent);
  if (isHighlightOnImageRequest(body.content, requestedContextIds.length > 0) && !highlightIds.length) {
    // 沒上傳過圖就明講請先上傳，不交給模型自由發揮（可能假裝劃好）。
    const classifiedNone = await classifierPromise;
    if (classifiedNone.match) {
      if (insertedUser?.id) await db.delete(aiMessages).where(eq(aiMessages.id, insertedUser.id));
      await recordModerationViolation(moderationParams, classifiedNone.match, classifiedNone.detector);
    }
    const [insertedNone] = await db.insert(aiMessages).values({
      conversationId: conv.id, role: "assistant",
      content: "我還沒有收到要劃重點的圖片。請先上傳圖片，再跟我說要劃什麼（例如「劃單字」或「劃答案」），我會直接在原圖上畫螢光筆給你。",
      importance: "normal", action: null, actionStatus: "none",
    }).returning();
    await db.update(aiConversations).set({ updatedAt: new Date() }).where(eq(aiConversations.id, conv.id));
    return { message: { id: insertedNone.id, conversationId: insertedNone.conversationId, role: insertedNone.role, content: insertedNone.content, importance: insertedNone.importance, action: insertedNone.action, actionStatus: insertedNone.actionStatus, createdAt: insertedNone.createdAt } };
  }
  if (isHighlightOnImageRequest(body.content, requestedContextIds.length > 0) && highlightIds.length) {
    const classifiedHl = await classifierPromise;
    if (classifiedHl.match) {
      if (insertedUser?.id) await db.delete(aiMessages).where(eq(aiMessages.id, insertedUser.id));
      await recordModerationViolation(moderationParams, classifiedHl.match, classifiedHl.detector);
    }
    const instruction = previousUserText && body.content.trim().length <= 30 && !requestedContextIds.length
      ? `${previousUserText}。${body.content}` : body.content;
    const [insertedHl] = await db.insert(aiMessages).values({
      conversationId: conv.id, role: "assistant",
      content: "好，我先列出來給你確認，你同意我再生成。",
      importance: "normal",
      action: { type: "create_artifact", payload: { kind: "image", mode: "highlight_original", title: "螢光筆重點", body: instruction, instruction, contextIds: highlightIds }, preview: `在你上傳的 ${highlightIds.length} 張圖片上直接畫螢光筆標重點，原圖完整保留不裁切，劃好整張給你` },
      actionStatus: "pending",
    }).returning();
    await db.update(aiConversations).set({ updatedAt: new Date() }).where(eq(aiConversations.id, conv.id));
    return { message: { id: insertedHl.id, conversationId: insertedHl.conversationId, role: insertedHl.role, content: insertedHl.content, importance: insertedHl.importance, action: insertedHl.action, actionStatus: insertedHl.actionStatus, createdAt: insertedHl.createdAt } };
  }
}
// 單元全部單字做圖/PDF：伺服器直接抓全部單字組產物，不經模型列字。
// 模型列字會截斷、叫學生說「繼續」、漏字；這裡直接給同意卡（風格照學生說的）。
// 用有效文字判斷：先聊 unit10 全部單字、再說「那個做成圖片」也走這條。
{
  const unitIntent = detectNoviOutputIntent(effectiveUserText);
  const wantsAllUnitWords = unitIntent.wantsArtifact && !unitIntent.requestedWordCount
    && extractVocabSearch(effectiveUserText).unitNo !== null
    && /全部|所有|全|單字|vocab|words?/i.test(effectiveUserText)
    // 只說「繼續」是接續上一則回覆，不要把上一則的產物要求再提議一次。
    && !/^(繼續|接著|往下)[。！!\s]*$/.test(body.content.trim());
  if (wantsAllUnitWords) {
    const classifiedUnit = await classifierPromise;
    if (classifiedUnit.match) {
      if (insertedUser?.id) await db.delete(aiMessages).where(eq(aiMessages.id, insertedUser.id));
      await recordModerationViolation(moderationParams, classifiedUnit.match, classifiedUnit.detector);
    }
    emit(noviStatus("viewing_zone", "單字總匯"));
    const unitArtifact = await buildUnitVocabArtifact(effectiveUserText).catch(() => null);
    if (unitArtifact) {
      const kind = unitIntent.wantsPdf && !unitIntent.wantsImage ? "pdf" : unitIntent.kind === "mind_map" ? "mind_map" : "handwritten_note";
      const enforcedUnit = enforceNoviOutputIntent({
        userText: effectiveUserText,
        reply: "好，我先列出來給你確認，你同意我再生成。",
        action: { type: "create_artifact", payload: { kind, title: unitArtifact.title, body: unitArtifact.body }, preview: `${unitArtifact.title}，共 ${unitArtifact.count} 個單字全部放進去` },
      });
      const [insertedUnit] = await db.insert(aiMessages).values({
        conversationId: conv.id, role: "assistant", content: enforcedUnit.reply,
        importance: "normal",
        action: enforcedUnit.action ? (enforcedUnit.action as Record<string, unknown>) : null,
        actionStatus: enforcedUnit.action ? "pending" : "none",
      }).returning();
      await db.update(aiConversations).set({ updatedAt: new Date() }).where(eq(aiConversations.id, conv.id));
      return { message: { id: insertedUnit.id, conversationId: insertedUnit.conversationId, role: insertedUnit.role, content: insertedUnit.content, importance: insertedUnit.importance, action: insertedUnit.action, actionStatus: insertedUnit.actionStatus, createdAt: insertedUnit.createdAt } };
    }
  }
}
if (body.pageContext && conv.allowContext.includes("page")) emit(noviStatus("viewing_page"));
// 專區偵測也用有效文字：「第 2 頁」本身沒有專區關鍵字，要接上一則的單元才讀得到下一頁。
const requestedZones = detectNoviZones(effectiveUserText);
if (requestedZones.length) {
  const labels = requestedZones.map((id) => id === "overview" ? "網站專區總覽" : NOVI_ZONES.find((z) => z.id === id)?.label ?? id);
  emit(noviStatus("viewing_zone", labels.join("、")));
}
if ((body.contextIds?.length ?? 0) > 0 || body.contextId) emit(noviStatus("viewing_attachment"));
// 回覆前要準備的工作互相獨立，平行跑（以前是一個一個 await）。
const [context, policy, attachmentBundle, siteBrain] = await Promise.all([
  buildContext(user.userId, conv.allowContext, conv.contextMaterialId, conv.id),
  getAiPolicy("ai_chat"),
  (async () => {
    // 一次性附件：只分析本次訊息附上的檔案，不把歷史附件每輪重送。
    if (!requestedContextIds.length) return { attachmentText: "", attachmentParts: [] };
    const rows = await db.select({
      id: fileContexts.id,
      objectId: fileContexts.objectId,
      originalName: fileContexts.originalName,
      detected: fileContexts.detected,
      status: fileContexts.status,
      uploadBatch: fileContexts.uploadBatch,
    }).from(fileContexts).where(and(inArray(fileContexts.id, requestedContextIds), eq(fileContexts.userId, user.userId)));
    const byId = new Map(rows.map((row) => [row.id, row]));
    const attachments = requestedContextIds.map((id) => byId.get(id)).filter((row): row is NonNullable<typeof row> => Boolean(row));
    if (attachments.length) await db.insert(aiConversationFileContexts).values(attachments.map((item) => ({ conversationId: conv.id, fileContextId: item.id }))).onConflictDoNothing();
    const attachmentText = attachments.flatMap((attachment) => Array.isArray(attachment.detected) ? attachment.detected.map((item) => `[${attachment.originalName} · ${item.kind ?? "內容"}] ${item.text ?? ""}`) : []).join("\n").slice(0, 12000);
    const imageAttachments = attachments.filter((attachment) => attachment.objectId);
    const attachmentParts = (await Promise.all(imageAttachments.map(async (attachment) => attachment.objectId ? readObject(attachment.objectId) : null))).filter((object): object is NonNullable<typeof object> => Boolean(object?.mimeType.startsWith("image/"))).map((object) => ({ kind: "image" as const, mimeType: object.mimeType, base64: object.data.toString("base64") }));
    return { attachmentText, attachmentParts };
  })(),
  // 全站大腦：提到專區才即時讀學生可見內容；後台請求在模組內直接擋下不查。
  (async () => requestedZones.length ? noviSiteBrainPart(effectiveUserText, { isPro: await isProUser(user.userId).catch(() => false) }) : null)(),
]);
const { attachmentText, attachmentParts } = attachmentBundle;
// 本頁內容：只有對話授權了 "page" 才用；只用在這一次回覆，不存進對話紀錄、不寫進記憶。
const pagePart = pageContextPart(conv.allowContext, body.pageContext);
emit(noviStatus("thinking"));
const { data, meta } = await runAiJson<{ reply?: string; importance?: string; action?: { type?: string; payload?: Record<string, unknown>; preview?: string } | null; memory?: Array<{ key: string; value: string }> }>(
  {
    feature: "ai_chat",
    userId: user.userId,
    system:
      `你是 StudyNova 的 AI 學習助理 Novi，服務台灣國高中學生。${MODES[conv.mode as keyof typeof MODES] ?? MODES.teacher}\n` +
      NOVI_CONTINUITY_RULE + "\n" +
      policyInstructions(policy, { examMode: conv.mode === "exam" || conv.mode === "hint" }) + "\n" +
      "你不能自行修改使用者資料。當學生的要求明確時，直接在 action 欄位提出要做的事。寫入或修改個人資料的 action（建立任務、筆記、教材、測驗、單字資料夾、修改計畫、儲存記憶），系統會先把預覽列出來，等學生點「執行」確認後才真正寫入；回覆要寫「好，我先列出來給你確認。」並說明會做什麼。生成檔案（create_artifact）也一樣先列預覽等學生點「同意生成」，回覆寫「好，我先列出來給你確認，你同意我再生成。」；學生沒明確說要圖片／PDF／心智圖／手寫重點時，絕對不要提出 create_artifact，只用文字回答；學生說不要了就不要提出。內容盡量放一張長圖；只有真的太多時系統才會問學生要不要拆，你不要自己拆、也不要為了塞進一張就刪內容，照常提出一份完整 body。學生指定風格（手寫／塗鴉／極簡／粉彩／可愛／深色／霓虹／復古／森系／海洋／星空／漫畫／水彩／黑板／雜誌／高級／運動或他自己的說法，可混合）時，系統會照該風格渲染，你在回覆裡提一句會用該風格；沒指定就用預設風格，不要反問風格。學生要「補充」時把補充寫進每個單字項目裡，不要自己新增易混淆／文法／片語等沒被要求的專區；挑幾個單字就只放那幾個。當要求不清楚、且對話紀錄裡也判斷不出來時，不要提出 action，先用文字問清楚（一次問最關鍵的一兩個問題就好）；能從紀錄判斷的接續句（繼續／那個／剛剛的／好）直接照紀錄接著做，不要反問。可以繼續追問，直到學生說「直接生成」「就這樣做」「隨便」「快點」「你自己決定」這類明確要你直接做的話，或表現出不耐煩，才提出產物預覽等同意。\n" +
      '回傳 JSON：{"reply":"回覆內容（markdown）","importance":"normal|important|critical","action":{"type":"create_task|create_note|create_material|create_quiz|create_vocabulary_folder|update_plan|create_artifact|save_memory","payload":{...},"preview":"一句話說明將要做什麼"}|null}\n' +
      "記憶規則：本次對話內容只能透過對話紀錄暫存，不能自行寫入全站記憶。若使用者明確表達、且未來其他對話也確實需要的長期資料（稱呼、年級、學校、英文程度、學習目標、弱點科目、考試目標、學習習慣、偏好、每日目標），才提出 save_memory action，系統會先列出預覽、等學生點「執行」確認後才儲存；key 只能是 " + NOVI_MEMORY_KEYS.join("、") + "，payload 為 {key,value}。不得保存身分證、地址、聯絡方式、健康、財務或其他不必要私人資訊。\n" +
      "importance 規則：normal 是一般說明；important 是考試重點、常見錯誤或需要特別注意的內容；critical 是安全、截止時間、明確答案或不可忽略的關鍵提醒。回答中可用 markdown 條列整理內容。\n" +
      CHAT_TRANSLATION_RULE + "\n" +
      CHAT_HIGHLIGHT_RULE + "\n" +
      (pagePart ? PAGE_CONTEXT_RULE : PAGE_CONTEXT_OFF_HINT) + "\n" +
      (siteBrain ? NOVI_SITE_BRAIN_RULE + "\n" : "") +
      (isAdminDataRequest(body.content) ? NOVI_ADMIN_REFUSAL_RULE + "\n" : "") +
      "語氣規則：用平實、專業的語氣回答，像一位認真的學習助理。不要用口語裝熟，不要說「哈哈」「懂你」「加油」「幫妳生成了」「請確認」「囉」這類話；不要加表情符號；不要用感嘆號堆疊。一般回覆補充一點有用的解釋或下一步，不要只回一句空泛鼓勵；但學生只要圖片／檔案時例外，reply 只寫一句「好，我先列出來給你確認，你同意我再生成。」，不要加任何重點或說明。遇到錯誤、考試重點或重要提醒仍要清楚、準確、尊重。不要輸出貼圖網址、圖片 Markdown 或虛構貼圖代碼。\n" +
      "化學與數學公式規則：優先直接輸出 Unicode 化學式，例如 H₂O、CO₂、HCl、O₃、SO₄²⁻，不要輸出美元符號、LaTeX 分隔符或程式碼標記；元素名稱與元素符號要同時清楚顯示，例如 氫（H）、氧（O）、氯（Cl）。\n" +
      artifactBodyRules(effectiveUserText) + "\n" +
      "create_task payload：{title, detail}；create_note payload：{title, subject, body}；create_material payload：{title, subject, content, summary}；create_quiz payload：{subject, topic, count, difficulty, sourceText}；create_vocabulary_folder payload：{name, vocabularyIds?:string[]}；create_artifact payload：{kind, title, body}，產物不要放貼圖、不要寫貼圖標記；update_plan payload：{blocks:[{subject,minutes,focus}]}。使用者說加入教材或保存教材重點時，提出 create_material；使用者說保存重點、整理筆記時，提出 create_note；使用者說把單字整理成資料夾時，提出 create_vocabulary_folder。\n" +
      "繁體中文回答。不得杜撰使用者資料。若本次訊息附有圖片，必須實際查看圖片；圖片是主要證據，OCR 文字只是輔助。不要回答使用者沒有傳圖片。",
    parts: [
      { kind: "text", text: context ? `使用者已授權的學習資料：\n${context}` : "使用者未授權任何個人資料，只能根據對話內容回答。" },
      ...(pagePart ? [{ kind: "text" as const, text: pagePart }] : []),
      ...(siteBrain ? [{ kind: "text" as const, text: siteBrain.part }] : []),
      { kind: "text", text: `${buildConversationHistoryPart(history, { selfIntro: NOVI_SELF_INTRO })}${attachmentText ? `\n\n本次訊息附圖辨識內容：\n${attachmentText}` : ""}` },
      ...attachmentParts,
    ],
    // 「繼續」接續整篇翻譯時也要有長輸出空間，不能只看最新一句短話。
    maxOutputTokens: chatReplyMaxOutputTokens(effectiveUserText),
    longForm: isLongFormChatRequest(effectiveUserText),
  },
  {},
);
emit(noviStatus("replying"));
// AI 分類器的結果在回覆生成後才等：它跟回覆是平行跑的，省掉一次
// 完整模型來回。違規就刪掉剛寫入的學生訊息、不存 AI 訊息、照樣
// 記警告並丟錯，使用者看到的錯誤跟以前完全一樣。
const classified = await classifierPromise;
if (classified.match) {
  if (insertedUser?.id) await db.delete(aiMessages).where(eq(aiMessages.id, insertedUser.id));
  await recordModerationViolation(moderationParams, classified.match, classified.detector);
}
const rawProviderText = meta.text.trim();
let reply = normalizeChatReply(data as Record<string, unknown>, rawProviderText);
if (!reply) {
  const diagnostic = { stage: "chat.reply", feature: "ai_chat", provider: meta.provider, model: meta.model, outputTokens: meta.outputTokens, responsePreview: rawProviderText.slice(0, 240) };
  console.error("[ai/chat] provider returned no usable reply", diagnostic);
  try {
    await db.insert(aiUsageLogs).values({ userId: user.userId, provider: meta.provider, model: meta.model, feature: "ai_chat", success: false, inputTokens: meta.inputTokens, outputTokens: meta.outputTokens, latencyMs: meta.latencyMs, fallbackFrom: meta.fallbackFrom, failureCategory: "empty_response" });
  } catch (telemetryError) {
    console.error("[ai/chat] empty-response telemetry failed", telemetryError);
  }
  throw fail("AI_EMPTY_RESULT", { message: "AI 這次沒有回傳可用答案，系統已記錄診斷資訊，請重新送出；若持續發生請提供錯誤代碼。", details: diagnostic });
}
const aiTruncated = meta.truncated === true;
if (aiTruncated) {
  reply += "\n\n（提醒：本次回覆因字數上限被截斷，內容可能沒寫完，請說「繼續」讓我寫完，寫完後再做成檔案。）";
}
const actionTypes = ["create_task", "create_note", "create_material", "create_quiz", "create_vocabulary_folder", "update_plan", "create_artifact", "save_memory"];
const actionAliases: Record<string, string> = { add_material: "create_material", add_to_materials: "create_material", save_note: "create_note", add_note: "create_note", save_highlight: "create_note" };
const rawAction = data.action;
const normalizedActionType = rawAction?.type ? (actionAliases[String(rawAction.type)] ?? String(rawAction.type)) : "";
const proposedAction = rawAction && actionTypes.includes(normalizedActionType) && !(aiTruncated && normalizedActionType === "create_artifact") ? { ...rawAction, type: normalizedActionType } : null;
// 意圖由伺服器強制，不靠模型自律：只要圖片就收成一句話，
// 只要文字就拿掉產物，沒指定格式的文章分析不自動做產物。
const enforced = enforceNoviOutputIntent({ userText: body.content, reply, action: proposedAction, previousUserText, previousAssistantText });
reply = enforced.reply;
const action = enforced.action;
const inserted = await db
  .insert(aiMessages)
  .values({
    conversationId: conv.id,
    role: "assistant",
    content: reply,
    importance: ["normal", "important", "critical"].includes(String(data.importance)) ? String(data.importance) : "normal",
    provider: meta.provider,
    model: meta.model,
    action: action ? (action as Record<string, unknown>) : null,
    actionStatus: action ? "pending" : "none",
  })
  .returning();
if (history.length <= 2) {
  await db.update(aiConversations).set({ title: body.content.slice(0, 30), updatedAt: new Date() }).where(eq(aiConversations.id, conv.id));
} else {
  await db.update(aiConversations).set({ updatedAt: new Date() }).where(eq(aiConversations.id, conv.id));
}
const message = inserted[0];
return {
  message: {
    id: message.id,
    conversationId: message.conversationId,
    role: message.role,
    content: message.content,
    importance: message.importance,
    action: message.action,
    actionStatus: message.actionStatus,
    createdAt: message.createdAt,
  },
};
}

/** AI action payload 驗證失敗只給白話，不把 zod 原始訊息丟給學生。 */
function parseActionPayload<T>(schema: z.ZodType<T>, payload: unknown): T {
  const r = schema.safeParse(payload);
  if (!r.success) throw fail("REQ_VALIDATION", { message: "Novi 這次提供的內容不完整，請再說一次。" });
  return r.data;
}

/**
 * 原圖螢光筆執行（同意卡確認後）：逐張找重點座標 → 疊回原圖 → 全部給回。
 * 不另外扣額度（跟其他產物一樣，額度在送出訊息時扣一次）；失敗時
 * 同意卡保持 pending，學生可直接再按一次，不必重送訊息、不多扣。
 * 未知錯誤只回白話，不把內部細節丟給學生（比照一般產物生成）。
 */
async function executeHighlightOriginal(params: {
  userId: string; conversationId: string; messageId: string;
  payload: Record<string, unknown>;
}): Promise<Record<string, unknown>> {
  const { userId, conversationId, messageId, payload } = params;
  try {
  // 原圖螢光筆：逐張找重點座標 → 疊回原圖 → 全部張數完整給回。
  // 學生自己的圖不打浮水印、不裁切、不重畫。
  const contextIds = Array.isArray(payload.contextIds) ? payload.contextIds.filter((id): id is string => typeof id === "string").slice(0, 8) : [];
  const instruction = typeof payload.instruction === "string" && payload.instruction.trim() ? payload.instruction.slice(0, 1000) : "把重點用螢光筆劃出來";
  const rows = contextIds.length ? await db.select({ id: fileContexts.id, objectId: fileContexts.objectId, originalName: fileContexts.originalName }).from(fileContexts).where(and(inArray(fileContexts.id, contextIds), eq(fileContexts.userId, userId))) : [];
  const byId = new Map(rows.map((row) => [row.id, row]));
  const sources = contextIds.map((id) => byId.get(id)).filter((row): row is NonNullable<typeof row> => Boolean(row?.objectId));
  if (!sources.length) throw fail("REQ_VALIDATION", { message: "找不到要劃重點的圖片，請重新上傳後再跟 Novi 說一次。" });
  // 說好幾張就完整給回幾張：有圖找不到就明講，不默默少給。
  if (sources.length !== contextIds.length) throw fail("REQ_VALIDATION", { message: "其中一張圖片找不到，無法完整劃記，請重新上傳後再跟 Novi 說一次。" });
  // 先逐張找座標、全部確認有重點，才開始疊圖存檔；
  // 中途失敗不會留半套產物，重試也不會重複。
  const prepared: Array<{ source: (typeof sources)[number]; index: number; imageData: Buffer; detected: Awaited<ReturnType<typeof detectHighlightBoxes>> }> = [];
  for (let start = 0; start < sources.length; start += 3) {
    const batch = sources.slice(start, start + 3);
    const done = await Promise.all(batch.map(async (source, offset) => {
      const object = await readObject(source.objectId!);
      if (!object?.mimeType.startsWith("image/")) throw fail("REQ_VALIDATION", { message: "其中一個檔案不是圖片，無法畫螢光筆，請改傳圖片。" });
      const index = start + offset;
      // EXIF 方向先轉正，找座標與疊圖看同一張圖，筆觸才不會偏。
      const oriented = await orientImageForHighlight(object.data);
      const detected = await detectHighlightBoxes({ userId, instruction, image: { mimeType: oriented.mimeType ?? object.mimeType, data: oriented.data }, imageIndex: index, imageCount: sources.length });
      return { source, index, imageData: oriented.data, detected };
    }));
    prepared.push(...done);
  }
  const emptyMessage = highlightEmptyMessage(prepared.map((item) => item.detected.boxes.length));
  if (emptyMessage) throw fail("REQ_VALIDATION", { message: emptyMessage });
  const artifacts = [];
  const summaries: string[] = [];
  const storedObjectIds: string[] = [];
  try {
  for (let start = 0; start < prepared.length; start += 3) {
    const batch = prepared.slice(start, start + 3);
    const settled = await Promise.allSettled(batch.map(async ({ source, index, imageData, detected }) => {
      const rendered = await renderHighlightedImage(imageData, detected.boxes);
      const filename = `螢光筆重點-${index + 1}.png`;
      const stored = await putObject({ userId, filename, mimeType: "image/png", data: rendered.data, allow: ["image"] });
      storedObjectIds.push(stored.id);
      const [row] = await db.insert(aiArtifacts).values({
        userId, conversationId, messageId, kind: "image",
        title: sources.length > 1 ? `螢光筆重點（${index + 1}/${sources.length}）` : "螢光筆重點",
        objectId: stored.id, preview: detected.summary,
        metadata: { mimeType: "image/png", filename, mode: "highlight_original", sourceContextId: source.id, highlightCount: detected.boxes.length, highlights: detected.boxes.map((b) => ({ text: b.text, category: b.category })), width: rendered.width, height: rendered.height, page: index + 1, pageCount: sources.length },
      }).returning();
      return { row, summary: detected.summary, count: detected.boxes.length };
    }));
    const failed = settled.find((item) => item.status === "rejected");
    for (const item of settled) if (item.status === "fulfilled") { artifacts.push(item.value.row); summaries.push(item.value.summary || `劃了 ${item.value.count} 處重點`); }
    if (failed && failed.status === "rejected") throw failed.reason;
  }
  } catch (error) {
    // 中途失敗清掉已存的半套產物，同意卡保持可重試、不重複、不多扣額度。
    for (const row of artifacts) await db.delete(aiArtifacts).where(eq(aiArtifacts.id, row.id)).catch(() => undefined);
    for (const objectId of storedObjectIds) await deleteObject(objectId, userId, false).catch(() => undefined);
    throw error;
  }
  return {
    artifact: artifacts[0], artifacts,
    images: artifacts.map((item) => { const meta = (item.metadata ?? {}) as { filename?: string }; return { artifactId: item.id, title: item.title, filename: meta.filename ?? "螢光筆重點.png", openUrl: item.objectId ? `/api/files/${item.objectId}` : null }; }),
    pageCount: artifacts.length, omittedCount: 0, zones: [], outputIntent: "image_only",
    preview: "", downloadable: true,
    openUrl: artifacts[0].objectId ? `/api/files/${artifacts[0].objectId}` : null,
    stickers: [], watermarked: false, highlightSummaries: summaries,
  };
  } catch (error) {
    if (error instanceof AppError) throw error;
    console.error("[ai/highlight] generation failed", { messageId, error });
    throw fail("AI_ARTIFACT_WRITE_FAILED", { message: "這次畫螢光筆沒有成功，圖片沒有被改動。請再按一次同意生成；若持續失敗，請重新上傳圖片再試。", details: { kind: "image" } });
  }
}

async function handleAiMessageAction(ctx: Ctx, emit: NoviEmit): Promise<unknown> {
const user = ctx.requireUser();
const body = await ctx.json(z.object({ confirm: z.boolean(), artifactChoice: z.enum(["split", "original"]).optional(), artifactStyle: z.string().max(40).optional() }));
const msg = (await db.select().from(aiMessages).where(eq(aiMessages.id, ctx.params.id)).limit(1))[0];
if (!msg) throw notFound("找不到訊息");
const conv = (await db.select().from(aiConversations).where(eq(aiConversations.id, msg.conversationId)).limit(1))[0];
if (!conv || conv.userId !== user.userId) throw forbidden();
if (msg.actionStatus !== "pending" || !msg.action) throw fail("AI_ACTION_INVALID");
if (!body.confirm) {
  await db.update(aiMessages).set({ actionStatus: "rejected" }).where(eq(aiMessages.id, msg.id));
  return { status: "rejected" };
}
const action = msg.action as { type: string; payload?: Record<string, unknown> };
const payload = action.payload ?? {};
if (action.type === "create_artifact") {
  const kind = String(payload.kind ?? "");
  emit(noviStatus(/image|png|jpg|圖片|圖/.test(kind) ? "generating_image" : "generating_file"));
} else {
  emit(noviStatus("executing"));
}
let result: Record<string, unknown> = {};
if (action.type === "save_memory") {
  const parsed = parseActionPayload(z.object({ key: z.enum(NOVI_MEMORY_KEYS), value: z.string().trim().min(1).max(400) }), payload);
  const rows = await db.insert(aiMemory).values({ userId: user.userId, key: parsed.key, value: parsed.value, scope: "profile", sourceType: "user", sourceId: conv.id, confidence: 90, consentStatus: "active", lastUsedAt: new Date() }).onConflictDoUpdate({ target: [aiMemory.userId, aiMemory.key], set: { value: parsed.value, scope: "profile", sourceType: "user", sourceId: conv.id, confidence: 90, consentStatus: "active", deletedAt: null, lastUsedAt: new Date(), updatedAt: new Date() } }).returning({ id: aiMemory.id, key: aiMemory.key, value: aiMemory.value });
  result = { memory: rows[0], preview: "已加入全站 Novi 記憶；之後的對話可使用這項偏好。" };
} else if (action.type === "create_task") {
  const parsed = parseActionPayload(z.object({ title: z.string().min(1).max(120), detail: z.string().max(1000).optional() }), payload);
  const rows = await db.insert(tasks).values({ userId: user.userId, title: parsed.title, detail: parsed.detail ?? "", source: "ai" }).returning();
  result = { task: rows[0] };
} else if (action.type === "create_note") {
  let notePolicy;
  try {
    notePolicy = await getAiPolicy("ai_note_creation");
  } catch (error) {
    console.error("[ai/action] note policy lookup failed; using safe Pro-only default", error);
    notePolicy = { proOnly: true, enabled: true } as { proOnly: boolean; enabled: boolean };
  }
  if (notePolicy?.enabled === false) throw fail("AI_ACTION_UNSUPPORTED", { message: "管理員目前停用 AI 建立筆記功能。" });
  if (notePolicy?.proOnly !== false && !(await isProUser(user.userId))) throw fail("QUOTA_PRO_REQUIRED", { message: "AI 建立筆記目前為 Nova Pro 專屬功能，請先升級或聯絡管理員調整後台權限。", details: { stage: "notes.entitlement", feature: "ai_note_creation", proOnly: true } });
  const parsedResult = z.object({ title: z.string().min(1).max(120).default("Novi 重點整理"), subject: z.string().max(20).default("其他"), body: z.string().max(20000).optional(), content: z.string().max(20000).optional() }).safeParse(payload);
  if (!parsedResult.success) throw fail("AI_NOTE_PAYLOAD_INVALID", { details: { stage: "notes.payload", actionType: action.type, payloadKeys: Object.keys(payload), issues: parsedResult.error.issues.map((issue) => ({ path: issue.path, message: issue.message })) } });
  const parsed = parsedResult.data;
  const noteBody = parsed.body?.trim() || parsed.content?.trim();
  if (!noteBody) throw fail("AI_NOTE_PAYLOAD_INVALID", { details: { stage: "notes.content", actionType: action.type, payloadKeys: Object.keys(payload), missing: "body|content" } });
  let rows;
  try {
    rows = await db.insert(notes).values({ userId: user.userId, title: parsed.title, subject: parsed.subject, body: noteBody, source: "ai" }).returning();
  } catch (error) {
    console.error("[ai/action] create_note database write failed", { actionType: action.type, payloadKeys: Object.keys(payload), error });
    throw fail("AI_NOTE_WRITE_FAILED", { details: { stage: "notes.insert", table: "notes", actionType: action.type, payloadKeys: Object.keys(payload), cause: error instanceof Error ? error.message.slice(0, 240) : "unknown" } });
  }
  result = { note: rows[0] };
} else if (action.type === "create_material") {
  const parsedResult = z.object({ title: z.string().min(1).max(160).default("Novi 教材重點"), subject: z.string().max(30).default("其他"), content: z.string().max(30000).optional(), body: z.string().max(30000).optional(), summary: z.string().max(2000).default("") }).safeParse(payload);
  if (!parsedResult.success) throw fail("AI_MATERIAL_PAYLOAD_INVALID", { details: { stage: "materials.payload", actionType: action.type, payloadKeys: Object.keys(payload), issues: parsedResult.error.issues.map((issue) => ({ path: issue.path, message: issue.message })) } });
  const parsed = parsedResult.data;
  const materialContent = parsed.content?.trim() || parsed.body?.trim();
  if (!materialContent || materialContent.length < 5) throw fail("AI_MATERIAL_PAYLOAD_INVALID", { details: { stage: "materials.content", actionType: action.type, payloadKeys: Object.keys(payload), missing: "content|body" } });
  let rows;
  try {
    rows = await db.insert(studyMaterials).values({ userId: user.userId, title: parsed.title, subject: parsed.subject, kind: "text", status: "ready", content: materialContent, summary: parsed.summary }).returning();
  } catch (error) {
    console.error("[ai/action] create_material database write failed", { actionType: action.type, payloadKeys: Object.keys(payload), error });
    throw fail("AI_MATERIAL_WRITE_FAILED", { details: { stage: "materials.insert", table: "study_materials", actionType: action.type, payloadKeys: Object.keys(payload), cause: error instanceof Error ? error.message.slice(0, 240) : "unknown" } });
  }
  result = { material: rows[0] };
} else if (action.type === "create_vocabulary_folder") {
  const folderPolicy = await getAiPolicy("ai_folder_creation");
  if (folderPolicy?.enabled === false) throw fail("AI_ACTION_UNSUPPORTED", { message: "管理員目前停用 AI 建立資料夾功能。" });
  if (folderPolicy?.proOnly && !(await isProUser(user.userId))) throw fail("QUOTA_PRO_REQUIRED", { message: "AI 建立資料夾目前為 Nova Pro 專屬功能。" });
  const parsed = parseActionPayload(z.object({ name: z.string().min(1).max(80), vocabularyIds: z.array(z.string().uuid()).max(500).default([]) }), payload);
  const name = parsed.name.trim();
  if (!name) throw fail("REQ_VALIDATION", { message: "資料夾名稱不可空白。" });
  const created = await db.insert(vocabularyFolders).values({ userId: user.userId, name }).onConflictDoNothing({ target: [vocabularyFolders.userId, vocabularyFolders.name] }).returning();
  const folder = created[0] ?? (await db.select().from(vocabularyFolders).where(and(eq(vocabularyFolders.userId, user.userId), eq(vocabularyFolders.name, name))).limit(1))[0];
  if (!folder) throw fail("SYS_DB_UNAVAILABLE", { message: "無法建立或讀取單字資料夾，請稍後重試。", details: { stage: "ai_action.vocabulary_folder_upsert", table: "vocabulary_folders" } });
  result = { folder, added: 0, alreadyExisted: !created[0], preview: created[0] ? `已建立「${folder.name}」資料夾，接著可從我的單字批次加入內容。` : `已存在「${folder.name}」資料夾，已為你開啟。` };
} else if (action.type === "create_quiz") {
  const parsed = parseActionPayload(z
    .object({
      subject: z.string().min(1).max(20),
      topic: z.string().max(80).default(""),
      count: z.number().int().min(1).max(10).default(5),
      difficulty: z.enum(["easy", "normal", "hard", "exam", "advanced"]).default("normal"),
      sourceText: z.string().max(12000).default(""),
    }), payload);
  if (parsed.sourceText.trim().length < 20) throw fail("REQ_CONTENT_TOO_SHORT", { message: "Novi 提供的教材內容不足，無法建立測驗" });
  await consumeFeature(user.userId, "ai_practice");
  const ids = await generateQuestions({
    userId: user.userId,
    subject: parsed.subject,
    topic: parsed.topic,
    sourceText: parsed.sourceText,
    count: parsed.count,
    difficulty: parsed.difficulty,
    type: "single",
    level: "junior",
  });
  const rows = await db
    .insert(quizzes)
    .values({ userId: user.userId, title: `${parsed.subject} Novi 測驗`, subject: parsed.subject, difficulty: parsed.difficulty, source: "ai", timeLimitSec: ids.length * 90, questionIds: ids })
    .returning();
  result = { quiz: rows[0] };
} else if (action.type === "update_plan") {
  if (!conv.allowContext.includes("plan")) throw fail("AI_ACTION_SCOPE_REQUIRED", { message: "修改讀書計畫前，請先在對話上方開啟「讀書計畫」授權，Novi 才能讀取並修改今天的計畫。" });
  const parsed = parseActionPayload(z
    .object({ blocks: z.array(z.object({ subject: z.string().min(1).max(20), minutes: z.number().int().min(5).max(240), focus: z.string().max(120).default("") })).min(1).max(6) }), payload);
  const date = todayStr();
  const blocks = parsed.blocks.map((b) => ({ ...b, done: false }));
  const total = blocks.reduce((a, b) => a + b.minutes, 0);
  const rows = await db
    .insert(studyPlans)
    .values({ userId: user.userId, planDate: date, totalMinutes: total, blocks, rationale: "由 Novi 建議並經你確認後套用", generatedBy: "ai" })
    .onConflictDoUpdate({ target: [studyPlans.userId, studyPlans.planDate], set: { blocks, totalMinutes: total, rationale: "由 Novi 建議並經你確認後套用", generatedBy: "ai" } })
    .returning();
  result = { plan: rows[0] };
} else if (action.type === "create_artifact" && payload.mode === "highlight_original") {
  result = await executeHighlightOriginal({ userId: user.userId, conversationId: conv.id, messageId: msg.id, payload });
} else if (action.type === "create_artifact") {
  const artifactParsed = z.object({ kind: z.enum(["pdf", "handwritten_note", "mind_map", "image"]), title: z.string().min(1).max(120), body: z.string().min(1).max(20000), stickers: z.array(z.string()).max(2).optional(), crowding: z.object({ requestedCount: z.number().int().min(1).max(8), suggestedCount: z.number().int().min(2).max(10) }).passthrough().optional() }).safeParse({ ...payload, kind: normalizeArtifactKind(payload.kind), title: typeof payload.title === "string" && payload.title.trim() ? payload.title.slice(0, 120) : "Novi 重點整理", body: typeof payload.body === "string" ? payload.body.slice(0, 20000) : payload.body });
  if (!artifactParsed.success) throw fail("REQ_VALIDATION", { message: "生成內容不完整，請再跟 Novi 說一次要做什麼。" });
  const parsed = artifactParsed.data;
  if (parsed.crowding && !body.artifactChoice) throw fail("AI_ARTIFACT_CHOICE_REQUIRED", { message: "內容比較多、放在原本張數會太擠，請先選：同意分成比較多張，或維持原本張數用長圖排版。" });
  // 產物種類以學生的話為準：AI 選錯（例如學生要圖片卻給 pdf）時，
  // 以學生最近一句話糾正，不直接照 AI 的 kind 生產。最近一句是接續句
  // （「好」「那個換塗鴉風」）時接上一則要求判斷格式／翻譯／風格，
  // 不然同意生成後種類與內文規則會跟學生原本要的脫節。
  const recentMessages = await db.select({ role: aiMessages.role, content: aiMessages.content }).from(aiMessages).where(eq(aiMessages.conversationId, conv.id)).orderBy(desc(aiMessages.createdAt)).limit(6);
  const userMessages = recentMessages.filter((m) => m.role === "user");
  const lastUser = userMessages[0];
  const effectiveArtifactText = resolveEffectiveUserText({
    current: lastUser?.content ?? "",
    previousUserText: userMessages[1]?.content ?? null,
    previousAssistantText: recentMessages.find((m) => m.role !== "user")?.content ?? null,
  });
  const kind = resolveArtifactKind(parsed.kind, effectiveArtifactText);
  const isTranslationArtifact = isTranslationArtifactRequest(effectiveArtifactText);
  const sourceText = await collectArtifactSourceText(conv.id, user.userId);
  let created;
  try {
    created = await createAiArtifact({ userId: user.userId, conversationId: conv.id, messageId: msg.id, kind, title: parsed.title, body: parsed.body, stickers: parsed.stickers, isTranslationArtifact, sourceText, userText: `${effectiveArtifactText}${body.artifactStyle ? ` 風格：${body.artifactStyle}` : ""}`, artifactChoice: body.artifactChoice, crowding: parsed.crowding });
  } catch (error) {
    console.error("[ai/artifact] generation failed", {
      actionType: action.type,
      kind,
      messageId: msg.id,
      error,
    });
    // Preserve actionable application errors (for example FILE_* or a
    // missing migration classified by the router). The previous code
    // converted every renderer, storage, and database failure into
    // SYS_DB_UNAVAILABLE, which hid the actual cause from the user and
    // made non-database failures look like a connection outage.
    if (error instanceof AppError) throw error;
    // 使用者只看白話訊息＋錯誤代碼＋追蹤編號；stage/table/cause
    // 這類內部細節只留在伺服器 log 和後台錯誤紀錄，不回給前端。
    throw fail("AI_ARTIFACT_WRITE_FAILED", { details: { kind } });
  }
  const artifact = created.artifact;
  const artifactMeta = (artifact.metadata ?? {}) as { stickers?: string[]; watermarked?: boolean; outputIntent?: string };
  const isImageArtifact = kind !== "pdf";
  result = {
    artifact,
    artifacts: created.artifacts,
    images: created.artifacts.map((item) => {
      const meta = (item.metadata ?? {}) as { filename?: string };
      return { artifactId: item.id, title: item.title, filename: meta.filename ?? "studynova.png", openUrl: item.objectId ? `/api/files/${item.objectId}` : null };
    }),
    pageCount: created.pageCount,
    omittedCount: created.omittedCount,
    zones: created.zones,
    outputIntent: artifactMeta.outputIntent ?? detectNoviOutputIntent(effectiveArtifactText).kind,
    // 圖片結果不帶內文預覽：聊天室只顯示圖片，不再倒一份文字。
    preview: isImageArtifact ? "" : artifact.preview,
    downloadable: true,
    openUrl: artifact.objectId ? `/api/files/${artifact.objectId}` : null,
    stickers: artifactMeta.stickers ?? [],
    watermarked: artifactMeta.watermarked ?? false,
  };
} else {
  throw fail("AI_ACTION_UNSUPPORTED");
}
try {
  await db.update(aiMessages).set({ actionStatus: "applied", action: { ...action, payload: { ...payload, ...(result as Record<string, unknown>) } } as Record<string, unknown> }).where(eq(aiMessages.id, msg.id));
} catch (error) {
  console.error("[ai/action] action status update failed", { actionType: action.type, messageId: msg.id, error });
  throw fail("AI_ACTION_DIAGNOSTIC", { details: { actionType: action.type } });
}
return { status: "applied", result };
}


export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/ai/conversations",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db
        .select()
        .from(aiConversations)
        .where(eq(aiConversations.userId, user.userId))
        .orderBy(desc(aiConversations.updatedAt))
        .limit(60);
      return { conversations: rows, aiEnabled: aiConfigured() };
    },
  }),
  route({
    method: "POST",
    path: "/ai/conversations",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          title: z.string().max(80).optional(),
          mode: z.enum(["teacher", "solve", "hint", "exam", "note", "wrong", "review", "quick"]).default("teacher"),
          allowContext: z.array(z.enum(CONTEXT_KEYS)).max(7).default([]),
          contextMaterialId: z.string().uuid().nullable().optional(),
        }),
      );
      const rows = await db
        .insert(aiConversations)
        .values({
          userId: user.userId,
          title: body.title || "新的對話",
          mode: body.mode,
          allowContext: body.allowContext,
          contextMaterialId: body.contextMaterialId ?? null,
        })
        .returning();
      await db.insert(aiMessages).values({ conversationId: rows[0].id, role: "assistant", content: NOVI_SELF_INTRO });
      return { conversation: rows[0] };
    },
  }),
  route({
    method: "GET",
    path: "/ai/conversations/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const conv = (await db.select().from(aiConversations).where(eq(aiConversations.id, ctx.params.id)).limit(1))[0];
      if (!conv) throw notFound("找不到對話");
      if (conv.userId !== user.userId) throw forbidden();
      const msgs = await db
        .select({
          id: aiMessages.id,
          conversationId: aiMessages.conversationId,
          role: aiMessages.role,
          content: aiMessages.content,
          importance: aiMessages.importance,
          action: aiMessages.action,
          actionStatus: aiMessages.actionStatus,
          createdAt: aiMessages.createdAt,
        })
        .from(aiMessages)
        .where(eq(aiMessages.conversationId, conv.id))
        .orderBy(asc(aiMessages.createdAt))
        .limit(200);
      const attachmentIds = [...new Set(msgs.flatMap((m) => {
        const action = m.action as { type?: string; payload?: { contextIds?: unknown } } | null;
        return action?.type === "user_attachments" && Array.isArray(action.payload?.contextIds) ? action.payload.contextIds.filter((id): id is string => typeof id === "string") : [];
      }))];
      const attachmentRows = attachmentIds.length ? await db.select({ id: fileContexts.id, objectId: fileContexts.objectId, originalName: fileContexts.originalName }).from(fileContexts).where(and(inArray(fileContexts.id, attachmentIds), eq(fileContexts.userId, user.userId))) : [];
      const attachmentById = new Map(attachmentRows.map((row) => [row.id, row]));
      const messagesWithAttachments = msgs.map((m) => {
        const action = m.action as { type?: string; payload?: { contextIds?: unknown } } | null;
        if (action?.type !== "user_attachments") return m;
        const ids = Array.isArray(action.payload?.contextIds) ? action.payload.contextIds.filter((id): id is string => typeof id === "string") : [];
        return { ...m, action: null, attachments: ids.map((id) => attachmentById.get(id)).filter(Boolean).map((row) => ({ name: row!.originalName, previewUrl: row!.objectId ? `/api/files/${row!.objectId}` : undefined })) };
      });
      // 舊版 applied 訊息的 action payload 沒有 images，重新載入只剩 1 張；
      // 從 aiArtifacts 依 messageId 補回全部張數。
      const appliedIds = messagesWithAttachments.filter((m) => m.actionStatus === "applied" && (m.action as { type?: string } | null)?.type === "create_artifact").map((m) => m.id);
      const artifactRows = appliedIds.length ? await db.select().from(aiArtifacts).where(and(inArray(aiArtifacts.messageId, appliedIds), eq(aiArtifacts.userId, user.userId))).orderBy(asc(aiArtifacts.createdAt)) : [];
      const artifactsByMessage = new Map<string, typeof artifactRows>();
      for (const row of artifactRows) { if (!row.messageId) continue; artifactsByMessage.set(row.messageId, [...(artifactsByMessage.get(row.messageId) ?? []), row]); }
      const enriched = messagesWithAttachments.map((m) => {
        const rows = artifactsByMessage.get(m.id);
        if (!rows?.length) return m;
        const action = m.action as { type: string; payload?: Record<string, unknown> };
        const payload = action.payload ?? {};
        if (Array.isArray(payload.images) && payload.images.length >= rows.length) return m;
        const images = rows.map((row) => { const meta = (row.metadata ?? {}) as { filename?: string }; return { artifactId: row.id, title: row.title, filename: meta.filename ?? "studynova.png", openUrl: row.objectId ? `/api/files/${row.objectId}` : null }; });
        return { ...m, action: { ...action, payload: { ...payload, artifact: rows[0], artifacts: rows, images, pageCount: rows.length, downloadable: true, openUrl: images[0]?.openUrl ?? null } } };
      });
      return { conversation: { ...conv, contextIds: [], attachments: [] }, messages: enriched };
    },
  }),
  route({
    method: "DELETE",
    path: "/ai/conversations/:id/attachments/:contextId",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const conversationId = z.string().uuid().parse(ctx.params.id);
      const contextId = z.string().uuid().parse(ctx.params.contextId);
      let objectId: string | null = null;
      let deleteContext = false;
      await db.transaction(async (tx) => {
        const conversation = (await tx
          .select({ id: aiConversations.id })
          .from(aiConversations)
          .where(and(eq(aiConversations.id, conversationId), eq(aiConversations.userId, user.userId)))
          .limit(1))[0];
        if (!conversation) throw notFound("找不到對話");
        const context = (await tx
          .select({ objectId: fileContexts.objectId })
          .from(fileContexts)
          .where(and(eq(fileContexts.id, contextId), eq(fileContexts.userId, user.userId)))
          .limit(1))[0];
        if (!context) throw notFound("找不到這個檔案");
        objectId = context.objectId;
        const linked = (await tx
          .select({ id: aiConversationFileContexts.id })
          .from(aiConversationFileContexts)
          .innerJoin(fileContexts, eq(fileContexts.id, aiConversationFileContexts.fileContextId))
          .where(and(eq(aiConversationFileContexts.conversationId, conversationId), eq(aiConversationFileContexts.fileContextId, contextId), eq(fileContexts.userId, user.userId)))
          .limit(1))[0];
        if (linked) {
          await tx
            .delete(aiConversationFileContexts)
            .where(and(eq(aiConversationFileContexts.conversationId, conversationId), eq(aiConversationFileContexts.fileContextId, contextId)));
        }
        const stillLinked = await tx
          .select({ id: aiConversationFileContexts.id })
          .from(aiConversationFileContexts)
          .where(eq(aiConversationFileContexts.fileContextId, contextId))
          .limit(1);
        if (!linked && stillLinked[0]) throw notFound("這個檔案不屬於目前聊天室");
        if (!stillLinked[0]) {
          await tx.delete(fileContexts).where(and(eq(fileContexts.id, contextId), eq(fileContexts.userId, user.userId)));
          deleteContext = true;
        }
      });
      if (deleteContext && objectId) await deleteObject(objectId, user.userId, false);
      return { deleted: true, contextId };
    },
  }),
  route({
    method: "PATCH",
    path: "/ai/conversations/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          title: z.string().min(1).max(80).optional(),
          archived: z.boolean().optional(),
          mode: z.enum(["teacher", "solve", "hint", "exam", "note", "wrong", "review", "quick"]).optional(),
          allowContext: z.array(z.enum(CONTEXT_KEYS)).max(7).optional(),
          contextMaterialId: z.string().uuid().nullable().optional(),
        }),
      );
      const conv = (await db.select().from(aiConversations).where(eq(aiConversations.id, ctx.params.id)).limit(1))[0];
      if (!conv) throw notFound("找不到對話");
      if (conv.userId !== user.userId) throw forbidden();
      const rows = await db.update(aiConversations).set({ ...body, updatedAt: new Date() }).where(eq(aiConversations.id, conv.id)).returning();
      return { conversation: rows[0] };
    },
  }),
  route({
    method: "DELETE",
    path: "/ai/conversations/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const deleted = await db
        .delete(aiConversations)
        .where(and(eq(aiConversations.id, ctx.params.id), eq(aiConversations.userId, user.userId)))
        .returning({ id: aiConversations.id });
      if (!deleted[0]) throw notFound("找不到對話");
      return { deleted: true };
    },
  }),
  route({
    method: "POST",
    path: "/ai/conversations/:id/messages",
    auth: "user",
    rate: { limit: 25, windowSec: 60, key: "ai-chat-messages" },
    handler: async (ctx) => wantsNoviStream(ctx) ? noviStatusStream((emit) => handleAiChatMessage(ctx, emit)) : handleAiChatMessage(ctx, NO_EMIT),
  }),
  route({
    method: "POST",
    path: "/ai/messages/:id/action",
    auth: "user",
    handler: async (ctx) => wantsNoviStream(ctx) ? noviStatusStream((emit) => handleAiMessageAction(ctx, emit)) : handleAiMessageAction(ctx, NO_EMIT),
  }),
  route({
    method: "GET",
    path: "/ai/usage",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const budget = await getAiTokenBudget(user.userId);
      const since = new Date(Date.now() - 14 * 86_400_000);
      const daily = await db.select({ day: sql<string>`to_char(${aiUsageLogs.createdAt} at time zone 'Asia/Taipei', 'YYYY-MM-DD')`, tokens: sql<number>`coalesce(sum(${aiUsageLogs.inputTokens} + ${aiUsageLogs.outputTokens}), 0)::int`, calls: sql<number>`count(*)::int` }).from(aiUsageLogs).where(and(eq(aiUsageLogs.userId, user.userId), sql`${aiUsageLogs.createdAt} >= ${since}`)).groupBy(sql`to_char(${aiUsageLogs.createdAt} at time zone 'Asia/Taipei', 'YYYY-MM-DD')`).orderBy(desc(sql`to_char(${aiUsageLogs.createdAt} at time zone 'Asia/Taipei', 'YYYY-MM-DD')`));
      return { budget, daily };
    },
  }),
  route({
    method: "GET",
    path: "/ai/memory",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      try {
        const memory = await db.select().from(aiMemory).where(and(eq(aiMemory.userId, user.userId), ne(aiMemory.sourceType, "ai_conversation"), isNull(aiMemory.deletedAt))).orderBy(desc(aiMemory.updatedAt));
        return { memory, memoryEnabled: memory.some((item) => item.consentStatus === "active") };
      } catch (error) {
        console.error("[ai/memory] read failed; returning empty state", error);
        return { memory: [], memoryEnabled: false, degraded: true };
      }
    },
  }),
  route({
    method: "POST",
    path: "/ai/memory",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        key: z.string().min(1).max(60),
        value: z.string().min(1).max(400),
        scope: z.enum(["session", "task", "profile", "mastery", "episodic", "semantic"]).default("profile"),
        confidence: z.number().int().min(0).max(100).default(80),
        expiresAt: z.string().datetime().nullable().optional(),
      }));
      const rows = await db.insert(aiMemory).values({
        userId: user.userId,
        key: body.key,
        value: body.value,
        scope: body.scope,
        sourceType: "user",
        confidence: body.confidence,
        consentStatus: "active",
        expiresAt: body.expiresAt ? new Date(body.expiresAt) : null,
        lastUsedAt: new Date(),
      }).onConflictDoUpdate({ target: [aiMemory.userId, aiMemory.key], set: { value: body.value, scope: body.scope, confidence: body.confidence, consentStatus: "active", expiresAt: body.expiresAt ? new Date(body.expiresAt) : null, deletedAt: null, lastUsedAt: new Date(), updatedAt: new Date() } }).returning();
      return { memory: rows[0] };
    },
  }),
  route({
    method: "PATCH",
    path: "/ai/memory/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        value: z.string().min(1).max(400).optional(),
        consentStatus: z.enum(["active", "paused", "revoked"]).optional(),
        confidence: z.number().int().min(0).max(100).optional(),
        expiresAt: z.string().datetime().nullable().optional(),
      }));
      const rows = await db.update(aiMemory).set({ ...body, expiresAt: body.expiresAt === undefined ? undefined : body.expiresAt ? new Date(body.expiresAt) : null, updatedAt: new Date() }).where(and(eq(aiMemory.id, ctx.params.id), eq(aiMemory.userId, user.userId), isNull(aiMemory.deletedAt))).returning();
      if (!rows[0]) throw notFound("找不到這筆 Novi 記憶");
      return { memory: rows[0] };
    },
  }),
  route({
    method: "GET",
    path: "/ai/memory/export",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const memory = await db.select().from(aiMemory).where(and(eq(aiMemory.userId, user.userId), ne(aiMemory.sourceType, "ai_conversation"), isNull(aiMemory.deletedAt))).orderBy(desc(aiMemory.updatedAt));
      return { exportedAt: new Date().toISOString(), memory };
    },
  }),
  route({
    method: "POST",
    path: "/ai/memory/settings",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ enabled: z.boolean() }));
      await db.update(aiMemory).set({ consentStatus: body.enabled ? "active" : "paused", updatedAt: new Date() }).where(and(eq(aiMemory.userId, user.userId), isNull(aiMemory.deletedAt)));
      return { enabled: body.enabled };
    },
  }),
  route({
    method: "DELETE",
    path: "/ai/memory/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const deleted = await db.delete(aiMemory).where(and(eq(aiMemory.id, ctx.params.id), eq(aiMemory.userId, user.userId))).returning({ id: aiMemory.id });
      if (!deleted[0]) throw notFound("找不到這筆 Novi 記憶");
      return { deleted: true };
    },
  }),
  route({
    method: "POST",
    path: "/ai/quick",
    auth: "user",
    rate: { limit: 10, windowSec: 60, key: "ai-quick-advice" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ kind: z.enum(["today_advice", "weak_focus", "encourage"]) }));
      const stats = await subjectStats(user.userId);
      const plan = (await db.select().from(studyPlans).where(and(eq(studyPlans.userId, user.userId), eq(studyPlans.planDate, todayStr()))).limit(1))[0] ?? (await buildPlan(user.userId, todayStr()));
      const [dueWrong] = await db
        .select({ c: sql<number>`count(*)::int` })
        .from(wrongQuestions)
        .where(and(eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt)));
      if (!aiConfigured()) {
        const weakest = [...stats].sort((a, b) => a.average - b.average)[0];
        return {
          text:
            body.kind === "weak_focus" && weakest
              ? `目前 ${weakest.subject} 平均 ${weakest.average} 分最需要加強，先做 15 分鐘錯題複習。`
              : `今天的計畫是 ${plan.blocks.map((b) => `${b.subject} ${b.minutes} 分`).join("、")}，還有 ${dueWrong?.c ?? 0} 題錯題待處理。`,
          aiUsed: false,
        };
      }
      await consumeFeature(user.userId, "ai_context");
      const { data } = await runAiJson<{ text?: string }>(
        {
          feature: "novi_quick",
          userId: user.userId,
            system: '你是 Novi 學習助理。根據提供的真實數據，用 1-2 句繁體中文提供具體資訊或可執行建議。禁止名言、格言、勵志語、打氣、空泛問候或與數據無關的稱讚；不可捏造資料。回傳 JSON：{"text":""}。',
          parts: [{ kind: "text", text: `類型：${body.kind}\n成績：${JSON.stringify(stats)}\n今日計畫：${JSON.stringify(plan.blocks)}\n未解決錯題：${dueWrong?.c ?? 0}` }],
          maxOutputTokens: 400,
        },
        {},
      );
      return { text: data.text ?? "目前無法整理建議，請稍後重試。", aiUsed: true };
    },
  }),
  route({
    method: "POST",
    path: "/ai/solution/upload",
    auth: "user",
    rate: { limit: 12, windowSec: 3600, key: "ai-solution-upload" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const form = await ctx.formData();
      const files = form.getAll("files").filter((value): value is File => typeof File !== "undefined" && value instanceof File);
      if (!files.length) throw badRequest("請選擇至少一個圖片或 PDF 檔案");
      // 科目可省略：由 AI 從圖片內容自動判斷，無法判斷時為「其他」，不再擋下上傳。
      const subject = String(form.get("subject") ?? "").trim();
      if (files.length > 8) throw badRequest("一次最多上傳 8 個檔案");
      const scope = {
        includeQuestion: form.get("includeQuestion") !== "false",
        includeHandwriting: form.get("includeHandwriting") !== "false",
        includeNote: form.get("includeNote") !== "false",
        highlightPriority: form.get("highlightPriority") === "true",
        questionColor: String(form.get("questionColor") ?? ""),
        sentenceColor: String(form.get("sentenceColor") ?? ""),
        keywordColor: String(form.get("keywordColor") ?? ""),
      };
      const previous = await db.select({ batch: fileContexts.uploadBatch }).from(fileContexts).where(eq(fileContexts.userId, user.userId)).orderBy(desc(fileContexts.uploadBatch)).limit(1);
      const batch = (previous[0]?.batch ?? 0) + 1;
      const processFile = async (file: File) => {
        try {
          const mime = file.type || (file.name.toLowerCase().endsWith(".pdf") ? "application/pdf" : "image/jpeg");
          const stored = await putObject({ userId: user.userId, filename: file.name, mimeType: mime, data: Buffer.from(await file.arrayBuffer()), allow: ["image", "pdf"] });
          try {
            await consumeFeature(user.userId, AI_SOLUTION_UPLOAD_FEATURE, 1);
          } catch (error) {
            await deleteObject(stored.id, user.userId, false).catch(() => undefined);
            throw error;
          }
          return await createFileContext({ userId: user.userId, objectId: stored.id, originalName: file.name, batch, scope, subject });
        } catch (error) {
          const code = error instanceof AppError ? error.code : "SN-SYS-9901";
          console.error("[ai-solution-upload] file analysis failed", { filename: file.name, code, error: error instanceof Error ? error.message : String(error) });
          return { context: null, duplicate: false, errorCode: code, error: error instanceof Error ? error.message.slice(0, 240) : "圖片分析失敗" };
        }
      };
      const results: Array<Awaited<ReturnType<typeof processFile>>> = [];
      for (let i = 0; i < files.length; i += 3) results.push(...await Promise.all(files.slice(i, i + 3).map(processFile)));
      return { batch, results, newCount: results.filter((r) => !r.duplicate).length, duplicateCount: results.filter((r) => r.duplicate).length };
    },
  }),
  route({
    method: "POST",
    path: "/ai/solution/upload/complete",
    auth: "user",
    rate: { limit: 60, windowSec: 3600, key: "ai-solution-upload" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        pathnames: z.array(z.string().trim().min(1).max(1024)).min(1).max(30),
        batch: z.number().int().min(1).max(2_147_483_647).optional(),
        subject: z.string().trim().max(30).optional(),
        scope: z.object({
          includeQuestion: z.boolean().optional(),
          includeHandwriting: z.boolean().optional(),
          includeNote: z.boolean().optional(),
          highlightPriority: z.boolean().optional(),
          questionColor: z.string().max(30).optional(),
          sentenceColor: z.string().max(30).optional(),
          keywordColor: z.string().max(30).optional(),
        }).optional(),
      }));
      const pathnames = [...new Set(body.pathnames)];
      const scope = {
        includeQuestion: body.scope?.includeQuestion ?? true,
        includeHandwriting: body.scope?.includeHandwriting ?? true,
        includeNote: body.scope?.includeNote ?? true,
        highlightPriority: body.scope?.highlightPriority ?? false,
        questionColor: body.scope?.questionColor ?? "",
        sentenceColor: body.scope?.sentenceColor ?? "",
        keywordColor: body.scope?.keywordColor ?? "",
      };
      const previous = body.batch === undefined
        ? await db.select({ batch: fileContexts.uploadBatch }).from(fileContexts).where(eq(fileContexts.userId, user.userId)).orderBy(desc(fileContexts.uploadBatch)).limit(1)
        : [];
      const batch = body.batch ?? (previous[0]?.batch ?? 0) + 1;
      const processPath = async (pathname: string) => {
        try {
          if (!pathname.startsWith("ai-solution/")) throw fail("PERM_FILE_DENIED");
          let object = (await db.select().from(storageObjects).where(and(
            eq(storageObjects.userId, user.userId),
            eq(storageObjects.driver, "blob"),
            eq(storageObjects.storageKey, pathname),
          )).limit(1))[0];
          if (!object) {
            // Vercel Blob invokes onUploadCompleted asynchronously. The browser
            // can reach this endpoint before that callback inserts storage_objects.
            // Reconcile the already-uploaded Blob here so users do not get stuck
            // retrying an upload that has actually succeeded.
            // 直傳回呼可能還沒跑完，或 Blob 剛上傳還沒被 head() 看到
            // （2026-12-13 實測會 404）。等它出現再補登記，不要立刻回 7008。
            const metadata = await headBlobWithRetry(pathname);
            const mimeType = String(metadata?.contentType ?? "").split(";")[0].trim().toLowerCase();
            const sizeBytes = Number(metadata?.size ?? 0);
            if (!metadata || !sizeBytes || sizeBytes > AI_SOLUTION_MAX_FILE_BYTES || !AI_SOLUTION_CONTENT_TYPES.has(mimeType)) {
              throw fail("FILE_UPLOAD_INCOMPLETE", { message: "雲端檔案尚未完成登記，請稍候重試。" });
            }
            // 直傳補登記也要驗真實類型：瀏覽器可能在 onUploadCompleted 完成前就走到這裡，
            // 驗不過就刪除該 Blob 再拒絕，不要登記假檔案。
            try {
              await verifyBlobFileType(pathname, mimeType);
            } catch (error) {
              if (isBlobTypeMismatch(error)) await del(pathname, { token: blobToken() }).catch(() => undefined);
              throw error;
            }
            const filename = pathname.split("/").pop()?.slice(-180) || "ai-solution-upload";
            const inserted = await db.insert(storageObjects).values({
              userId: user.userId,
              driver: "blob",
              storageKey: pathname,
              bucket: "vercel-blob",
              mimeType,
              sizeBytes,
              filename,
              visibility: "private",
              data: null,
            }).onConflictDoNothing({ target: storageObjects.storageKey }).returning();
            object = inserted[0] ?? (await db.select().from(storageObjects).where(and(
              eq(storageObjects.userId, user.userId),
              eq(storageObjects.driver, "blob"),
              eq(storageObjects.storageKey, pathname),
            )).limit(1))[0];
            if (!object) throw fail("FILE_UPLOAD_INCOMPLETE", { message: "雲端檔案尚未完成登記，請稍候重試。" });
            // The normal callback and this reconciliation use the same idempotency
            // key, so only one quota charge is recorded for the uploaded Blob.
            await consumeFeature(user.userId, AI_SOLUTION_UPLOAD_FEATURE, 1, `ai-solution-upload:${pathname}`);
          }
          const existing = (await db.select().from(fileContexts).where(and(
            eq(fileContexts.userId, user.userId),
            eq(fileContexts.objectId, object.id),
          )).orderBy(desc(fileContexts.createdAt)).limit(1))[0];
          if (existing) {
            if (existing.status === "failed") return { pathname, context: null, duplicate: false, errorCode: "SN-SYS-9901", error: existing.error || "圖片辨識失敗，請重新上傳。" };
            return { pathname, context: existing, duplicate: true };
          }
          const result = await createFileContext({ userId: user.userId, objectId: object.id, originalName: object.filename, batch, scope, subject: body.subject });
          return { pathname, ...result };
        } catch (error) {
          const code = error instanceof AppError ? error.code : "SN-SYS-9901";
          console.error("[ai-solution-upload-complete] file analysis failed", { pathname: pathname.slice(0, 180), code, error: error instanceof Error ? error.message.slice(0, 180) : "unknown" });
          return { pathname, context: null, duplicate: false, errorCode: code, error: error instanceof Error ? error.message.slice(0, 240) : "圖片分析失敗" };
        }
      };
      const results: Array<Awaited<ReturnType<typeof processPath>>> = [];
      for (let i = 0; i < pathnames.length; i += 2) results.push(...await Promise.all(pathnames.slice(i, i + 2).map(processPath)));
      return { batch, results, newCount: results.filter((r) => r.context && !r.duplicate).length, duplicateCount: results.filter((r) => r.duplicate).length };
    },
  }),
  route({
    method: "GET",
    path: "/ai/solution/contexts",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db.select().from(fileContexts).where(eq(fileContexts.userId, user.userId)).orderBy(desc(fileContexts.createdAt)).limit(60);
      return { contexts: rows };
    },
  }),
  route({
    method: "POST",
    path: "/ai/solution/analyze",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ contextIds: z.array(z.string().uuid()).max(8).default([]), question: z.string().trim().max(30000).optional(), subject: z.string().trim().max(30).optional(), mode: z.enum(["tutor", "solution", "note"]).optional(), idempotencyKey: z.string().trim().min(1).max(160).optional(), scope: z.object({ includeQuestion: z.boolean().optional(), includeHandwriting: z.boolean().optional(), includeNote: z.boolean().optional(), highlightPriority: z.boolean().optional() }).optional() }).refine((value) => value.contextIds.length > 0 || Boolean(value.question?.trim()), { message: "請輸入題目或上傳圖片／檔案" }));
      return analyzeSolution({ userId: user.userId, contextIds: body.contextIds, question: body.question, subject: body.subject, requestedMode: body.mode, idempotencyKey: body.idempotencyKey, scope: body.scope });
    },
  }),
  route({
    method: "PATCH",
    path: "/ai/solution/contexts/:id/scope",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ includeQuestion: z.boolean(), includeHandwriting: z.boolean(), includeNote: z.boolean(), highlightPriority: z.boolean(), questionColor: z.string().max(30).optional(), sentenceColor: z.string().max(30).optional(), keywordColor: z.string().max(30).optional() }));
      const context = (await db.select().from(fileContexts).where(and(eq(fileContexts.id, ctx.params.id), eq(fileContexts.userId, user.userId))).limit(1))[0];
      if (!context) throw notFound("找不到檔案分析內容");
      const rows = await db.insert(analysisScopes).values({ fileContextId: context.id, ...body }).onConflictDoUpdate({ target: analysisScopes.fileContextId, set: { ...body, updatedAt: new Date() } }).returning();
      return { scope: rows[0] };
    },
  }),
];