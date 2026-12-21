import { del, get } from "@vercel/blob";
import { handleUpload, type HandleUploadBody } from "@vercel/blob/client";
import { NextResponse } from "next/server";
import { eq, sql } from "drizzle-orm";
import { questionImportJobs, storageObjects } from "@/db/schema";
import { questionDedupeKey } from "@/server/question-import";
import { headBlobWithRetry, verifyBlobFileType, isBlobTypeMismatch, blobToken } from "@/server/storage";

export const runtime = "nodejs";
export const maxDuration = 300;
const ALLOWED = ["application/pdf", "text/plain", "text/csv", "application/json", "application/vnd.ms-excel", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "image/png", "image/jpeg", "image/webp", "image/heic", "audio/mpeg", "audio/mp3", "audio/wav", "audio/x-wav", "audio/mp4", "audio/ogg", "audio/webm"];
const MAX_AI_BYTES = 18 * 1024 * 1024;

type DraftItem = Record<string, unknown> & {
  stem: string;
  subject: string;
  type: string;
  answer: string[];
  options: string[];
  fingerprint: string;
  status: "READY" | "NEEDS_REVIEW" | "DUPLICATE";
};

function safeText(value: unknown, max: number) {
  return String(value ?? "").trim().slice(0, max);
}

function classifySubject(value: unknown, stem = "") {
  const text = `${String(value ?? "")} ${stem}`.toLowerCase();
  if (/英文|英語|english|vocabulary|grammar|reading/.test(text)) return "英文";
  if (/數學|数学|math|algebra|geometry|calculus|equation/.test(text)) return "數學";
  if (/物理|physics/.test(text)) return "物理";
  if (/化學|化学|chemistry/.test(text)) return "化學";
  if (/生物|biology/.test(text)) return "生物";
  if (/自然|science|experiment|biology|physics|chemistry/.test(text)) return "自然";
  if (/國文|国文|中文|語文|語文|chinese|literature/.test(text)) return "國文";
  if (/歷史|历史|history/.test(text)) return "歷史";
  if (/地理|geography/.test(text)) return "地理";
  if (/公民|政治|公民與社會|civics|social studies/.test(text)) return "公民";
  return safeText(value || "其他", 30) || "其他";
}

function classifyLevel(value: unknown) {
  const text = String(value ?? "").toLowerCase();
  if (/senior|高中|高職|高一|高二|高三|高中職|大學|大專|university|college/.test(text)) return "senior";
  return "junior";
}

function classifyDifficulty(value: unknown, stem = "") {
  const text = `${String(value ?? "")} ${stem}`.toLowerCase();
  if (/exam|advanced|hard|困難|進階|極難|挑戰/.test(text)) return "hard";
  if (/easy|簡單|基礎|容易/.test(text)) return "easy";
  return "normal";
}

function classifyType(value: unknown, options: string[]) {
  const text = String(value ?? "").toLowerCase();
  if (/multiple|複選|多選/.test(text)) return "multiple";
  if (/true.?false|判斷|是非/.test(text)) return "truefalse";
  if (/fill|填空|cloze|克漏字/.test(text)) return "fill";
  if (/matching|配合|連連看/.test(text)) return "matching";
  if (/essay|作文|申論/.test(text)) return "essay";
  if (/calculation|計算/.test(text)) return "calculation";
  if (/single|choice|選擇|單選/.test(text) || options.length >= 2) return "single";
  return safeText(value || "short", 40).toLowerCase() || "short";
}

function parseCsv(text: string): Record<string, unknown>[] {
  const rows = text.split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
  if (rows.length < 2) return [];
  const parseLine = (line: string) => line.match(/("(?:[^"]|"")*"|[^,]*)(?:,|$)/g)?.map((part) => part.replace(/,$/, "").trim().replace(/^"|"$/g, "").replace(/""/g, '"')) ?? [];
  const headers = parseLine(rows[0]);
  return rows.slice(1).map((line) => Object.fromEntries(parseLine(line).map((value, index) => [headers[index] || `column_${index + 1}`, value])));
}

function directTextRows(content: string, mimeType: string) {
  if (mimeType === "application/json" || mimeType.endsWith("+json")) {
    try { return JSON.parse(content) as unknown; } catch { throw new Error("JSON 檔案格式錯誤，請確認括號與逗號完整"); }
  }
  if (mimeType === "text/csv" || mimeType === "application/vnd.ms-excel") return parseCsv(content);
  return null;
}

function normalizeItem(item: Record<string, unknown>, sourceObjectId: string, sourcePage?: number): DraftItem | null {
  const stem = safeText(item.stem ?? item.question ?? item.text, 10000);
  if (!stem) return null;
  const answer = Array.isArray(item.answer) ? item.answer.map((value) => safeText(value, 1000)).filter(Boolean).slice(0, 12) : [];
  const options = Array.isArray(item.options) ? item.options.map((value) => safeText(value, 2000)).filter(Boolean).slice(0, 12) : [];
  const type = classifyType(item.type, options);
  const confidence = Number(item.confidence ?? 0);
  const reasons = Array.isArray(item.reviewReasons) ? item.reviewReasons.map((value) => safeText(value, 200)).filter(Boolean) : [];
  if (!answer.length) reasons.push("答案無法確認");
  if (confidence > 0 && confidence < 0.75) reasons.push("AI 信心低於 75%");
  if (["single", "multiple"].includes(type) && options.length < 2) reasons.push("選項缺失");
  if (Boolean(item.handwritingUncertain)) reasons.push("此區域可能存在手寫辨識錯誤");
  if (Boolean(item.formulaUncertain)) reasons.push("公式無法完全確認");
  const metadata: Record<string, unknown> = {
    questionNumber: item.questionNumber ?? item.number ?? null,
    confidence: Number.isFinite(confidence) ? confidence : 0,
    answerSource: safeText(item.answerSource || "", 200),
    sourcePage: sourcePage ?? (Number(item.sourcePage ?? 0) || null),
    reviewReasons: reasons,
    imageAsset: Boolean(item.hasImage || item.questionImage || item.imageAsset),
    questionImage: item.questionImage || null,
    formula: item.latex || item.mathml || null,
    audioSegment: item.audioSegment || null,
    sourceObjectId,
  };
  return {
    subject: classifySubject(item.subject, stem),
    topic: safeText(item.topic || item.knowledgePoint || item.chapter || item.unit || "未分類", 160),
    level: classifyLevel(item.level || item.grade || item.educationLevel),
    difficulty: classifyDifficulty(item.difficulty, stem),
    type,
    stem,
    options,
    answer,
    explanation: safeText(item.explanation || "", 6000),
    fingerprint: questionDedupeKey(classifySubject(item.subject, stem), stem, answer),
    confidence,
    status: reasons.length ? "NEEDS_REVIEW" : "READY",
    reviewReasons: reasons,
    metadata,
  };
}

export async function POST(request: Request) {
  const [{ db }, { requireAdmin }, { extractJson, runAi }, { normalizeQuestionRows }, { extractPdfQuestionChunks, parseNumberedChoiceQuestionText, renderPdfImagePages }] = await Promise.all([import("@/db"), import("@/server/auth"), import("@/server/ai"), import("@/server/question-import"), import("@/server/pdf-question-extract")]);
  const body = (await request.json()) as HandleUploadBody;
  try {
    const response = await handleUpload({
      body,
      request,
      token: process.env.BLOB_READ_WRITE_TOKEN,
      onBeforeGenerateToken: async (_pathname, clientPayload) => {
        if (!process.env.BLOB_READ_WRITE_TOKEN) throw new Error("BLOB_READ_WRITE_TOKEN 未設定，請先在 Vercel Blob 連接儲存庫");
        const admin = await requireAdmin();
        let payload: { jobId?: string; bankCategory?: string; sourceLabel?: string; subjectHint?: string; questionBankId?: string | null } = {};
        try { payload = JSON.parse(clientPayload || "{}"); } catch { throw new Error("題庫上傳參數格式不正確"); }
        if (!payload.jobId) throw new Error("缺少匯入工作 ID，請重新開始上傳");
        const job = (await db.select({ id: questionImportJobs.id }).from(questionImportJobs).where(eq(questionImportJobs.id, payload.jobId)).limit(1))[0];
        if (!job) throw new Error("找不到匯入工作");
        return { allowedContentTypes: ALLOWED, maximumSizeInBytes: 50 * 1024 * 1024, addRandomSuffix: true, tokenPayload: JSON.stringify({ userId: admin.userId, jobId: payload.jobId, bankCategory: payload.bankCategory || "匯入題庫", sourceLabel: payload.sourceLabel || "線上上傳檔案", subjectHint: payload.subjectHint || "auto", questionBankId: payload.questionBankId || null }) };
      },
      onUploadCompleted: async ({ blob, tokenPayload }) => {
        const payload = JSON.parse(tokenPayload || "{}") as { userId: string; jobId: string; bankCategory: string; sourceLabel: string; subjectHint?: string; questionBankId?: string | null };
        const metadata = await headBlobWithRetry(blob.pathname);
        if (!metadata) throw new Error("雲端檔案尚未完成登記，請稍候重試。");
        // 直傳路徑也要驗真實類型（Office／CSV 類型已在 file-type-check 處理容器對應），
        // 驗不過就刪除該 Blob 再拒絕，不要登記假檔案。
        try {
          await verifyBlobFileType(blob.pathname, blob.contentType);
        } catch (error) {
          if (isBlobTypeMismatch(error)) await del(blob.pathname, { token: blobToken() }).catch(() => undefined);
          throw error;
        }
        const object = (await db.insert(storageObjects).values({ userId: payload.userId, driver: "blob", storageKey: blob.pathname, bucket: "vercel-blob", mimeType: blob.contentType, sizeBytes: metadata.size, filename: blob.pathname.split("/").pop()?.slice(0, 180) || blob.pathname, visibility: "private", data: null }).returning({ id: storageObjects.id }))[0];
        try {
          if (metadata.size > MAX_AI_BYTES) throw new Error("檔案超過 AI 單次解析上限 18MB，請拆成較小檔案再上傳");
          const privateBlob = await get(blob.pathname, { access: "private", token: blobToken() });
          if (!privateBlob?.stream) throw new Error("無法讀取 Blob 私有檔案內容");
          const rawBuffer = Buffer.from(await new Response(privateBlob.stream).arrayBuffer());
          const base64 = rawBuffer.toString("base64");
          const isAudio = blob.contentType.startsWith("audio/");
          const isPdf = blob.contentType === "application/pdf" || blob.pathname.toLowerCase().endsWith(".pdf");
          const directRows = directTextRows(rawBuffer.toString("utf8"), blob.contentType);
          let parsed: unknown;
          if (directRows !== null) {
            await db.update(questionImportJobs).set({ analysisStartedAt: new Date(), status: "analyzing", updatedAt: new Date() }).where(eq(questionImportJobs.id, payload.jobId));
            parsed = directRows;
          } else if (isPdf) {
            const chunks = await extractPdfQuestionChunks(rawBuffer);
            const textChunks = chunks.filter((chunk) => chunk.text.replace(/\[第 \d+ 頁\]/g, "").trim().length > 40);
            if (textChunks.length > 0) {
              const deterministicQuestions = parseNumberedChoiceQuestionText(textChunks.map((chunk) => chunk.text).join("\n"));
              if (deterministicQuestions.length >= 5) {
                parsed = { questions: deterministicQuestions, answerKeys: [], answerRegions: [] };
                const completedAt = new Date();
                await db.update(questionImportJobs).set({ analysisStartedAt: completedAt, analysisLastChunkAt: completedAt, analysisTotalChunks: 1, analysisProcessedChunks: 1, totalQuestions: deterministicQuestions.length, status: "analyzing", updatedAt: completedAt }).where(eq(questionImportJobs.id, payload.jobId));
              } else {
              const analysisStartedAt = new Date();
              await db.update(questionImportJobs).set({ analysisTotalChunks: textChunks.length, analysisProcessedChunks: 0, analysisStartedAt, analysisLastChunkAt: null, status: "analyzing", updatedAt: analysisStartedAt }).where(eq(questionImportJobs.id, payload.jobId));
              const merged: { questions: Array<Record<string, unknown>>; answerKeys: Array<Record<string, unknown>>; answerRegions: Array<Record<string, unknown>> } = { questions: [], answerKeys: [], answerRegions: [] };
              const analyzeChunk = async (chunk: typeof textChunks[number]) => {
                let lastError: unknown = null;
                for (let attempt = 0; attempt < 3; attempt += 1) {
                  try {
                    const ai = await runAi({
                      userId: payload.userId,
                      feature: "admin_question_pdf_chunk_import",
                      json: true,
                      temperature: 0.05,
                      maxOutputTokens: 12000,
                      timeoutMs: 55_000,
                      system: `你是 StudyNova 題庫數位化分析器。這是 PDF 的第 ${chunk.pageStart}-${chunk.pageEnd} 頁文字區段。必須逐題完整擷取，不能摘要、不能挑題、不能因答案缺漏而省略。保留所有題目、選項、答案、解析、題號與頁碼；題幹可能跨頁，請把下一頁的延續文字接回上一題，不要另造空題。不要把 answer key 建成題目。只回傳 JSON：{questions:[{questionNumber,subject,topic,level,difficulty,type,stem,options,answer,explanation,confidence,answerSource,sourcePage,reviewReasons}],answerKeys:[{questionNumber,answer,sourcePage}],answerRegions:[{text,sourcePage}]}.答案找不到時仍保留題目並回傳 answer:[]。完成前請逐一核對本段所有題號、選項標記與題幹開頭；題號不連續時不得自行跳過，沒有清楚題號也要建立 temporaryQuestionId 題目。`,
                      parts: [{ kind: "text", text: `來源：${payload.sourceLabel}
題庫分類：${payload.bankCategory}
${chunk.text}` }],
                    });
                    return extractJson<{ questions?: Array<Record<string, unknown>>; answerKeys?: Array<Record<string, unknown>>; answerRegions?: Array<Record<string, unknown>> }>(ai.text ?? "", {});
                  } catch (error) {
                    lastError = error;
                    await new Promise((resolve) => setTimeout(resolve, 800 * (attempt + 1)));
                  }
                }
                console.error("[question-bank-upload] pdf chunk failed", { pageStart: chunk.pageStart, pageEnd: chunk.pageEnd, error: lastError });
                return {};
              };
              // Process every extracted chunk. Small batches reduce wall-clock time while
              // keeping provider/database pressure bounded for large 5,000-question PDFs.
              for (let offset = 0; offset < textChunks.length; offset += 3) {
                const batch = await Promise.all(textChunks.slice(offset, offset + 3).map(analyzeChunk));
                for (const result of batch) {
                  merged.questions.push(...(result.questions ?? []));
                  merged.answerKeys.push(...(result.answerKeys ?? []));
                  merged.answerRegions.push(...(result.answerRegions ?? []));
                }
                const analysisLastChunkAt = new Date();
                await db.update(questionImportJobs).set({ analysisProcessedChunks: Math.min(offset + batch.length, textChunks.length), analysisLastChunkAt, totalQuestions: merged.questions.length, updatedAt: analysisLastChunkAt }).where(eq(questionImportJobs.id, payload.jobId));
              }
              parsed = merged;
              }
            } else {
              const imagePages = await renderPdfImagePages(rawBuffer);
              if (imagePages.length > 0) {
                await db.update(questionImportJobs).set({ analysisTotalChunks: imagePages.length, analysisProcessedChunks: 0, analysisStartedAt: new Date(), status: "analyzing", updatedAt: new Date() }).where(eq(questionImportJobs.id, payload.jobId));
                const merged: { questions: Array<Record<string, unknown>>; answerKeys: Array<Record<string, unknown>>; answerRegions: Array<Record<string, unknown>> } = { questions: [], answerKeys: [], answerRegions: [] };
                for (let offset = 0; offset < imagePages.length; offset += 2) {
                  const batch = await Promise.all(imagePages.slice(offset, offset + 2).map(async (imagePage) => {
                    for (let attempt = 0; attempt < 3; attempt += 1) {
                      try {
                        const ai = await runAi({ userId: payload.userId, feature: "admin_question_pdf_scan_import", json: true, temperature: 0.05, maxOutputTokens: 12000, timeoutMs: 55_000, system: `你是 StudyNova 掃描 PDF 題庫 OCR 分析器。這是第 ${imagePage.page} 頁。請辨識並完整建立本頁每一道題目，不可摘要、不可漏掉題號、選項、表格、公式或圖片題。若題幹在本頁不完整，仍保留已辨識文字並標記 NEEDS_REVIEW。不要把答案 key 建成題目。只回傳 JSON：{questions:[{questionNumber,temporaryQuestionId,subject,topic,level,difficulty,type,stem,options,answer,explanation,confidence,answerSource,sourcePage,reviewReasons}],answerKeys:[{questionNumber,answer,sourcePage}],answerRegions:[{text,sourcePage}]}`, parts: [{ kind: "text", text: `來源：${payload.sourceLabel}；題庫分類：${payload.bankCategory}` }, { kind: "image", mimeType: "image/png", base64: imagePage.base64 }] });
                        return extractJson<{ questions?: Array<Record<string, unknown>>; answerKeys?: Array<Record<string, unknown>>; answerRegions?: Array<Record<string, unknown>> }>(ai.text ?? "", {});
                      } catch (error) {
                        if (attempt === 2) console.error("[question-bank-upload] scanned pdf page failed", { page: imagePage.page, error });
                        await new Promise((resolve) => setTimeout(resolve, 800 * (attempt + 1)));
                      }
                    }
                    return {};
                  }));
                  for (const result of batch) { merged.questions.push(...(result.questions ?? [])); merged.answerKeys.push(...(result.answerKeys ?? [])); merged.answerRegions.push(...(result.answerRegions ?? [])); }
                  await db.update(questionImportJobs).set({ analysisProcessedChunks: Math.min(offset + batch.length, imagePages.length), totalQuestions: merged.questions.length, updatedAt: new Date() }).where(eq(questionImportJobs.id, payload.jobId));
                }
                parsed = merged;
              } else parsed = undefined;
            }
          }
          if (parsed === undefined) {
          const ai = await runAi({
            userId: payload.userId,
            feature: "admin_question_file_import",
            json: true,
            temperature: 0.1,
            maxOutputTokens: 12000,
            timeoutMs: 25_000,
            parallelProviders: true,
            system: `你是 StudyNova 題庫數位化分析器。必須掃描整個檔案，盡可能列出檔案中所有題目，不得因為答案缺漏、手寫、圖片、表格、公式、作文或聽力而丟棄題目。請區分 Question、Answer Key、Explanation、Reference、Notes。答案可能在文件最後幾頁、同一份檔案的最後一頁，或另一個上傳檔案中；在目前檔案中找不到答案時仍保留題目，answer 回傳 []、status 由後端標記 NEEDS_REVIEW。支援選擇、複選、填空、克漏字、配合、閱讀、聽力、文法、字彙、翻譯、計算、應用、圖表、實驗、手寫、作文、圖片、幾何、綜合、非選題。題號支援 1.、1、2024、（1）、(1)、1)、Q1、Question 1、一、二、（一），沒有題號時建立 temporaryQuestionId。科目要綜合題目文字、圖片、選項、公式、專有名詞與上下文判斷，不確定就降低 confidence。請只回傳 JSON：{questions:[{questionNumber,temporaryQuestionId,subject,topic,level,difficulty,type,stem,options,answer,explanation,confidence,answerSource,sourcePage,reviewReasons,hasImage,questionImage,latex,mathml,handwritingUncertain,formulaUncertain,audioSegment}],answerKeys:[{questionNumber,answer,sourcePage}],answerRegions:[{text,sourcePage}]}。不要把答案 key 建成題目。type 可使用 single,multiple,fill,cloze,matching,reading,listening,grammar,vocabulary,translation,calculation,application,chart,experiment,handwriting,essay,image,geometry,composite,short。${isAudio ? "音檔請辨識可聽見的題號、停頓與語音段落，推測 audioSegment 的 startSec/endSec，但標記為建議值供 Admin Preview 調整。" : "圖片題與公式題請保留 imageAsset/questionImage/latex 或 mathml 欄位。"}`,
            parts: [{ kind: "text", text: `請完整解析檔案 ${payload.sourceLabel}。題庫分類：${payload.bankCategory}。科目提示：${payload.subjectHint && payload.subjectHint !== "auto" ? payload.subjectHint : "請依題目內容自動判斷科目"}。不要摘要、不要只挑容易解析的題目。` }, { kind: isAudio ? "audio" : "image", mimeType: blob.contentType, base64 }],
          });
          parsed = extractJson<{ questions?: Array<Record<string, unknown>>; items?: Array<Record<string, unknown>>; answerKeys?: Array<Record<string, unknown>> }>(ai.text ?? "", {});
          }
          const rawItems = Array.isArray(parsed) ? parsed : Array.isArray((parsed as Record<string, unknown>).questions) ? (parsed as { questions: Array<Record<string, unknown>> }).questions : Array.isArray((parsed as Record<string, unknown>).items) ? (parsed as { items: Array<Record<string, unknown>> }).items : [];
              const normalized = directRows === null ? rawItems.map((item) => normalizeItem(item, object.id, Number(item.sourcePage ?? 0) || undefined)).filter((item): item is DraftItem => Boolean(item)) : normalizeQuestionRows(rawItems, { sourceLabel: payload.sourceLabel, bankCategory: payload.bankCategory }).previews.map((item) => ({ ...item, metadata: { ...item.metadata, sourceObjectId: object.id }, status: item.status === "ERROR" ? "NEEDS_REVIEW" : item.status === "WARNING" ? "NEEDS_REVIEW" : "READY" }));
          const preview = normalized as DraftItem[];
          const answerKeys = Array.isArray((parsed as Record<string, unknown>).answerKeys) ? ((parsed as { answerKeys: Array<Record<string, unknown>> }).answerKeys) : [];
          const job = (await db.select().from(questionImportJobs).where(eq(questionImportJobs.id, payload.jobId)).limit(1))[0];
          if (job) {
            const existingKeys = new Set(job.preview.map((item) => String(item.fingerprint || questionDedupeKey(String(item.subject || "其他"), String(item.stem || ""), Array.isArray(item.answer) ? item.answer.map(String) : []))));
            const merged = [...job.preview, ...preview.map((item) => {
              const key = item.fingerprint;
              if (existingKeys.has(key)) return { ...item, status: "DUPLICATE" as const, reviewReasons: [...(Array.isArray(item.reviewReasons) ? item.reviewReasons : []), "與本次匯入或先前檔案的題目重複，將自動略過"] };
              existingKeys.add(key);
              return item;
            })];
            const mergedPreview = merged.map((item) => ({ ...item, answerKeys }));
            // Large PDFs can produce thousands of questions. Sending the whole
            // preview as one JSONB parameter can exceed serverless/Neon limits.
            // Write bounded chunks while keeping every preview item.
            for (let start = 0; start < mergedPreview.length; start += 100) {
              const chunk = mergedPreview.slice(start, start + 100);
              await db.update(questionImportJobs).set({
                preview: start === 0 ? chunk : sql`${questionImportJobs.preview} || ${JSON.stringify(chunk)}::jsonb`,
                processedFiles: job.processedFiles + 1,
                totalQuestions: merged.length,
                acceptedQuestions: merged.filter((item) => item.status !== "DUPLICATE").length,
                duplicateQuestions: merged.filter((item) => item.status === "DUPLICATE").length,
                status: job.processedFiles + 1 >= job.totalFiles ? "ready" : "analyzing",
                analysisLastChunkAt: job.processedFiles + 1 >= job.totalFiles ? new Date() : undefined,
                updatedAt: new Date(),
              }).where(eq(questionImportJobs.id, job.id));
            }
          }
        } catch (error) {
          console.error("[question-bank-upload] parse failed", { objectId: object.id, error });
          const job = (await db.select().from(questionImportJobs).where(eq(questionImportJobs.id, payload.jobId)).limit(1))[0];
          if (job) await db.update(questionImportJobs).set({ processedFiles: job.processedFiles + 1, status: job.processedFiles + 1 >= job.totalFiles ? "ready" : "analyzing", errorMessage: String(error instanceof Error ? error.message : error).slice(0, 500), updatedAt: new Date() }).where(eq(questionImportJobs.id, job.id));
        }
      },
    });
    return NextResponse.json(response);
  } catch (error) {
    const message = error instanceof Error ? error.message : "題庫檔案上傳失敗";
    console.error("[question-bank-upload] upload failed", error);
    return NextResponse.json({ ok: false, code: "QUESTION_BANK_UPLOAD_FAILED", error: message }, { status: 400 });
  }
}
