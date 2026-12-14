// 單字 PDF 重做（2026-12-15）：無斜向浮水印、項次每列必有、英文不切字、
// 補充欄沒資料就隱藏、匯出時間有空格、長內容不截斷不裁切。
import fs from "node:fs";
import path from "node:path";
import { describe, expect, it } from "vitest";
import {
  createExamVocabularyPdf,
  fitVocabPdfFontSize,
  formatVocabPdfExportTime,
  normalizeVocabPdfPhonetic,
  splitVocabPdfLigatures,
  vocabPdfColumns,
  vocabPdfSupplement,
  wrapVocabPdfText,
} from "@/server/routes/exam-vocabulary-routes";

const measure = (value: string) =>
  Array.from(value).reduce((sum, char) => sum + (/[\x00-\xff]/.test(char) ? 5 : 9), 0);

async function pdfText(buffer: Buffer) {
  const { getDocument } = await import("pdfjs-dist/legacy/build/pdf.mjs");
  const pdf = await getDocument({ data: new Uint8Array(buffer), useWorkerFetch: false, isEvalSupported: false, disableFontFace: true }).promise;
  const items: string[] = [];
  const positioned: Array<{ str: string; y: number }> = [];
  let text = "";
  for (let pageNumber = 1; pageNumber <= pdf.numPages; pageNumber += 1) {
    const content = await (await pdf.getPage(pageNumber)).getTextContent();
    for (const item of content.items) {
      if ("str" in item) { items.push(item.str); positioned.push({ str: item.str, y: item.transform[5] }); text += item.str; }
    }
  }
  return { items, positioned, text, pages: pdf.numPages };
}

function makeItems(count: number, withSupplement: boolean) {
  return Array.from({ length: count }, (_, index) => ({
    id: `i${index + 1}`,
    unitId: `u${(index % 3) + 1}`,
    word: index % 5 === 0 ? "take responsibility for something important" : `vocabulary${index + 1}`,
    meaning: "負起責任；承擔後果，這是比較長的中文意思說明，用來確認中文換行不會溢出欄位邊界。",
    partOfSpeech: "片語／動詞",
    phonetic: "/teɪk rɪˌspɑːnsəˈbɪləti/",
    phrase: "take responsibility for the final decision and its consequences",
    phraseMeaning: "為最後的決定以及其後果負起責任",
    example: "Students should take responsibility for checking the instructions carefully before the examination begins, even when the questions look familiar at first glance.",
    exampleZh: "學生在考試開始前應該負起責任仔細檢查說明，即使題目第一眼看起來很熟悉也一樣。",
    metadata: withSupplement && index % 7 === 0 ? { importantInfo: "易混淆：responsible 是形容詞，responsibility 是名詞，段考常考搭配介系詞 for。" } : {},
  })) as never;
}

const set = { id: "00000000-0000-0000-0000-000000000001", title: "高一上學期第三次段考英文總單字", examLabel: "高一上學期第三次段考" } as never;
const units = [
  { id: "u1", title: "Unit 1 校園生活與學習習慣" },
  { id: "u2", title: "Unit 2 環境與永續發展" },
  { id: "u3", title: "Unit 3 科技、媒體與日常生活" },
] as never;
// items 依 unitId 分組排序，模擬路由的 sortOrder 順序
const grouped = (items: never[]) =>
  [...(items as Array<{ unitId: string }> )].sort((a, b) => a.unitId.localeCompare(b.unitId)) as never;

describe("vocab PDF redesign helpers", () => {
  it("wraps English phrases at spaces, never mid-word", () => {
    const lines = wrapVocabPdfText("take responsibility for the final decision", 90, measure);
    expect(lines.length).toBeGreaterThan(1);
    for (const line of lines) expect(measure(line)).toBeLessThanOrEqual(90);
    expect(lines.join(" ").split(/\s+/)).toEqual(["take", "responsibility", "for", "the", "final", "decision"]);
  });

  it("keeps a phonetic transcription on one line", () => {
    const lines = wrapVocabPdfText("音標：/sɪɡˈnɪfɪkənt/", 140, measure);
    expect(lines.some((line) => line.includes("/sɪɡˈnɪfɪkənt/"))).toBe(true);
  });

  it("wraps long Chinese without losing characters or leading punctuation", () => {
    const source = "學生在考試開始前應該仔細檢查說明，即使題目看起來很熟悉，也不要急著作答。";
    const lines = wrapVocabPdfText(source, 90, measure);
    expect(lines.join("")).toBe(source);
    for (const line of lines.slice(1)) expect("，。、；：！？").not.toContain(line[0]);
  });

  it("does not truncate long content", () => {
    const source = Array.from({ length: 40 }, (_, i) => `word${i}`).join(" ");
    const lines = wrapVocabPdfText(source, 80, measure);
    expect(lines.join(" ")).toBe(source);
    expect(lines.join("")).not.toContain("…");
  });

  it("shrinks a long single word instead of splitting it", () => {
    const size = fitVocabPdfFontSize("responsibility", 70, (value, s) => measure(value) * (s / 10), 11.5, 8);
    expect(size).toBeLessThan(11.5);
    expect(measure("responsibility") * (size / 10)).toBeLessThanOrEqual(70);
  });

  it("supplement reads existing metadata aliases only", () => {
    expect(vocabPdfSupplement({ importantInfo: " 重點 " })).toBe("重點");
    expect(vocabPdfSupplement({ supplement: "補充" })).toBe("補充");
    expect(vocabPdfSupplement({ tip: "提示" })).toBe("提示");
    expect(vocabPdfSupplement({ objectId: "abc", readable: true })).toBe("");
    expect(vocabPdfSupplement({ importantInfo: "   " })).toBe("");
    expect(vocabPdfSupplement(null)).toBe("");
  });

  it("columns always fill the landscape width; supplement column only with data", () => {
    for (const presence of [{}, { tips: false }, { phrase: false, tips: false }, { phrase: false, example: false, tips: false }]) {
      expect(vocabPdfColumns(presence).reduce((sum, column) => sum + column.width, 0)).toBe(794);
    }
    expect(vocabPdfColumns({ tips: false }).map((c) => c.key)).not.toContain("tips");
    expect(vocabPdfColumns({ phrase: false }).map((c) => c.key)).not.toContain("phrase");
    expect(vocabPdfColumns({}).map((c) => c.key)).toContain("tips");
    // 隱藏補充欄時，其他欄位比有補充欄時更寬
    const wide = Object.fromEntries(vocabPdfColumns({ tips: false }).map((c) => [c.key, c.width]));
    const narrow = Object.fromEntries(vocabPdfColumns({}).map((c) => [c.key, c.width]));
    for (const key of ["word", "meaning", "phrase", "example"]) expect(wide[key]).toBeGreaterThan(narrow[key]);
  });

  it("export time has a space between date and time", () => {
    expect(formatVocabPdfExportTime(new Date("2026-12-15T00:00:00Z"))).toBe("2026/12/15 08:00");
    expect(formatVocabPdfExportTime()).toMatch(/^\d{4}\/\d{2}\/\d{2} \d{2}:\d{2}$/);
  });

  it("phonetic brackets normalize to /.../", () => {
    expect(normalizeVocabPdfPhonetic("[teɪk]")).toBe("/teɪk/");
    expect(normalizeVocabPdfPhonetic("teɪk")).toBe("/teɪk/");
    expect(normalizeVocabPdfPhonetic("/teɪk/")).toBe("/teɪk/");
    expect(normalizeVocabPdfPhonetic("／teɪk／")).toBe("/teɪk/");
    expect(normalizeVocabPdfPhonetic("音標：[teɪk]")).toBe("/teɪk/");
    expect(normalizeVocabPdfPhonetic("")).toBe("");
  });

  it("ligature sequences are split so the subset font cannot form them", () => {
    for (const word of ["familiar", "different", "office", "flag", "final", "effort"]) {
      const segments = splitVocabPdfLigatures(word);
      expect(segments.join("")).toBe(word);
      for (const segment of segments) expect(segment).not.toMatch(/fi|ff|fl/);
    }
  });

  it("source has no diagonal watermark text", () => {
    const source = fs.readFileSync(path.join(process.cwd(), "src/server/routes/exam-vocabulary-routes.ts"), "utf8");
    expect(source).not.toContain('drawText("STUDYNOVA"');
    expect(source).not.toContain("rotate:");
    // 學生端與管理端兩個 PDF 路由共用同一個產生函式
    expect(source.match(/createPdf\(set/g)).toHaveLength(2);
  });
});

describe("vocab PDF output", () => {
  it("every row number 1..60 is present, supplement column hidden when all empty", async () => {
    const pdf = await createExamVocabularyPdf(set, units, grouped(makeItems(60, false)));
    expect(pdf.subarray(0, 4).toString()).toBe("%PDF");
    const { items, text, pages } = await pdfText(pdf);
    expect(pages).toBeGreaterThan(1);
    for (let n = 1; n <= 60; n += 1) expect(items).toContain(String(n));
    expect(text).not.toContain("補充／小提點");
    expect(text).toContain("responsibility");
    expect(text).toMatch(/匯出時間 \d{4}\/\d{2}\/\d{2} \d{2}:\d{2}/);
    expect(text).toContain("StudyNova 高中英文題庫");
  }, 60000);

  it("supplement column appears with real data and long text survives", async () => {
    const pdf = await createExamVocabularyPdf(set, units, grouped(makeItems(30, true)));
    const { items, text } = await pdfText(pdf);
    expect(text).toContain("補充／小提點");
    expect(text).toContain("易混淆");
    for (let n = 1; n <= 30; n += 1) expect(items).toContain(String(n));
    // 長例句的尾巴也在，沒有被行數上限截斷
    expect(text).toContain("familiar");
    expect(text).toContain("glance");
  }, 60000);

  it("interleaved units are grouped, no unit-bar spam or orphan header, ligature headwords intact", async () => {
    // 逐列交錯 u1/u2/u3（路由 sortOrder 排序的實際情況）
    const interleaved = makeItems(45, false) as unknown as Array<Record<string, unknown>>;
    interleaved.forEach((item, i) => {
      item.unitId = `u${(i % 3) + 1}`;
      item.word = ["familiar", "different", "office flag", "final effort"][i % 4];
      item.phrase = ""; item.phraseMeaning = "";
      item.phonetic = i % 3 === 0 ? "[teɪk]" : i % 3 === 1 ? "teɪk" : "/teɪk/";
    });
    const pdf = await createExamVocabularyPdf(set, units, interleaved as never);
    const { items, positioned, text, pages } = await pdfText(pdf);
    const unitBars = items.filter((str) => str.startsWith("單元："));
    // 3 個單元 + 每頁至多 1 個續排橫條，遠少於交錯時的 45 條
    expect(unitBars.length).toBeLessThanOrEqual(3 + pages);
    // 單元橫條不在頁面底部孤兒（baseline 遠高於頁尾）
    for (const entry of positioned.filter((e) => e.str.startsWith("單元："))) expect(entry.y).toBeGreaterThan(60);
    for (let n = 1; n <= 45; n += 1) expect(items).toContain(String(n));
    // 片語全空 -> 片語欄隱藏；補充全空 -> 補充欄隱藏
    expect(text).not.toContain("相關片語");
    expect(text).not.toContain("補充／小提點");
    // 連字字頭完整、音標括號統一
    for (const word of ["familiar", "different", "office", "flag", "final", "effort"]) expect(text).toContain(word);
    expect(text).toContain("/teɪk/");
    expect(text).not.toContain("[teɪk]");
    // 時間分隔是一般空格，沒有全形空格/中點
    expect(text).toMatch(/匯出時間 \d{4}\/\d{2}\/\d{2} \d{2}:\d{2}/);
    expect(text).not.toContain("　·　");
  }, 60000);
});
