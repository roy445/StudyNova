import { handleUpload, type HandleUploadBody } from "@vercel/blob/client";
import { NextResponse } from "next/server";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { examVocabularySets } from "@/db/schema";
import { requireAdmin } from "@/server/auth";
import {
  EXAM_VOCABULARY_ALLOWED_TYPES,
  EXAM_VOCABULARY_MAX_FILE_BYTES,
  registerExamVocabularyUpload,
} from "@/server/exam-vocabulary-register";
import { queue } from "@/server/queue";

export const runtime = "nodejs";

type Payload = { setId: string; unitTitle?: string; filename: string };

function parsePayload(value: string | null | undefined) {
  if (!value) throw new Error("缺少英文段考上傳授權資料");
  const parsed = JSON.parse(value) as Partial<Payload>;
  if (!parsed.setId || !parsed.filename) throw new Error("英文段考上傳授權資料不完整");
  return parsed as Payload;
}

export async function POST(request: Request) {
  try {
    const admin = await requireAdmin();
    if (!process.env.BLOB_READ_WRITE_TOKEN) throw new Error("BLOB_READ_WRITE_TOKEN 未設定，請在 Vercel Production 環境變數加入 Blob token 並重新部署");
    const body = (await request.json()) as HandleUploadBody;
    const response = await handleUpload({
      body,
      request,
      token: process.env.BLOB_READ_WRITE_TOKEN,
      onBeforeGenerateToken: async (pathname, clientPayload) => {
        const payload = parsePayload(clientPayload);
        if (!pathname.startsWith(`exam-vocabulary/${payload.setId}/`)) throw new Error("英文段考上傳路徑驗證失敗");
        const set = (await db.select({ id: examVocabularySets.id }).from(examVocabularySets).where(eq(examVocabularySets.id, payload.setId)).limit(1))[0];
        if (!set) throw new Error("找不到英文段考總範圍");
        return {
          allowedContentTypes: EXAM_VOCABULARY_ALLOWED_TYPES,
          maximumSizeInBytes: EXAM_VOCABULARY_MAX_FILE_BYTES,
          addRandomSuffix: true,
          tokenPayload: JSON.stringify(payload),
        };
      },
      onUploadCompleted: async ({ blob, tokenPayload }) => {
        const payload = parsePayload(tokenPayload);
        // 登記（storage_objects＋import job＋佇列）走共用函式：帶 token
        // 退避重試等 Blob 出現、驗真實類型、同 pathname 只建一筆 job。
        // 以前這裡第一件事是沒帶 token、沒重試的 head()，剛直傳完常查
        // 不到就整筆登記失敗，圖片刷新後消失、OCR 也沒跑（2026-12-22）。
        // 就算這個回呼還是失敗，前端上傳完會打補登記端點補上。
        await registerExamVocabularyUpload({
          adminId: admin.userId,
          setId: payload.setId,
          unitTitle: payload.unitTitle,
          filename: payload.filename,
          pathname: blob.pathname,
        });
        await queue().drain(1);
      },
    });
    return NextResponse.json(response);
  } catch (error) {
    console.error("[exam-vocabulary-blob-upload]", error);
    return NextResponse.json({ error: error instanceof Error ? error.message : "英文段考直傳失敗" }, { status: 400 });
  }
}
