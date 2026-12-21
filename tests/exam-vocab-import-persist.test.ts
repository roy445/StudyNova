import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * 2026-12-22 Wei：後台單字總匯匯入上傳圖片後刷新，圖片不見、也沒在分析。
 * 根因：登記只靠 onUploadCompleted 回呼，回呼第一件事是沒帶 token、沒
 * 重試的 head()，剛直傳完的 Blob 查不到就整筆登記失敗（DB 沒 job、沒
 * 佇列），前端卻已顯示已排隊並清掉待上傳清單。
 */
describe("單字總匯匯入：登記持久化、刷新不消失、分析續跑", () => {
  it("直傳回呼走共用登記，不再裸 head()", () => {
    const route = read("src/app/api/blob/exam-vocabulary-upload/route.ts");
    expect(route).toContain("registerExamVocabularyUpload");
    expect(route).not.toContain("await head(");
  });

  it("登記用帶 token 退避重試查詢，查不到回 7008 不刪 Blob", () => {
    const register = read("src/server/exam-vocabulary-register.ts");
    expect(register).toContain("headBlobWithRetry(pathname)");
    expect(register).toContain('fail("FILE_UPLOAD_INCOMPLETE"');
    expect(register).toContain("isBlobTypeMismatch(error)");
    // 同 pathname 序列化 + 既有 job 直接回，不重複建 job
    expect(register).toContain("pg_advisory_xact_lock");
    expect(register).toContain("duplicate: true");
  });

  it("有前端補登記端點，拿到 jobId 才算上傳成功", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    expect(routes).toContain('path: "/admin/exam-vocabulary/:id/import-jobs/complete"');
    const page = read("src/app/admin/exam-vocabulary/page.tsx");
    expect(page).toContain("/import-jobs/complete");
    expect(page).toContain("confirmRegistered(blob.pathname, file)");
    // 7008/7006 退避重打，失敗檔案保留在待上傳清單
    expect(page).toContain('code !== "SN-FILE-7008"');
    expect(page).toContain("setPendingFiles(failedFiles)");
  });

  it("後台載入先對帳補排卡住的 job 再 drain，刷新分析續跑", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    const reconcileAt = routes.indexOf("reconcileExamVocabularyJobs()");
    const drainAt = routes.indexOf("queue().drain(20)");
    expect(reconcileAt).toBeGreaterThan(-1);
    expect(drainAt).toBeGreaterThan(reconcileAt);
    const register = read("src/server/exam-vocabulary-register.ts");
    expect(register).toContain("ensureExamVocabularyJobQueued");
    expect(register).toContain('status: "queued", errorMessage: "分析中斷，已自動重新排隊。"');
  });

  it("有排隊／分析中的圖片時前端自動輪詢狀態", () => {
    const page = read("src/app/admin/exam-vocabulary/page.tsx");
    expect(page).toContain("hasActiveImport");
    expect(page).toContain("window.setInterval");
    expect(page).toContain("document.hidden");
  });

  it("佇列重試耗盡把 import job 標 failed，不停在 queued", () => {
    const queue = read("src/server/queue.ts");
    expect(queue).toContain('job.name === "exam_vocabulary_import"');
    expect(queue).toContain("OCR 分析多次重試仍失敗");
  });

  it("同檔名重傳來源狀態以最新 job 為準，重試鈕給 failed/queued", () => {
    const routes = read("src/server/routes/exam-vocabulary-routes.ts");
    expect(routes).toContain("if (!current.jobId)");
    const page = read("src/app/admin/exam-vocabulary/page.tsx");
    expect(page).toContain('source.status === "failed" || source.status === "queued"');
  });

  it("同類直傳回呼都不再裸 head()（英文閱讀器/Weekly/題庫/段考匯入）", () => {
    for (const rel of [
      "src/app/api/blob/english-reader/route.ts",
      "src/app/api/blob/weekly-upload/route.ts",
      "src/app/api/blob/question-bank-upload/route.ts",
      "src/server/routes/exam-prep-import-routes.ts",
    ]) {
      const source = read(rel);
      expect(source, rel).not.toContain("await head(");
      expect(source, rel).toContain("headBlobWithRetry");
    }
  });
});
