import { describe, expect, it, vi } from "vitest";
import { PDFArray, PDFDocument, PDFRawStream } from "pdf-lib";
import { inflateSync } from "node:zlib";
import sharp from "sharp";
import {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  extractHighlights,
  findIncompleteFinalLine,
  findNumberStandardsWithoutPopulation,
  findVocabItemsWithoutExample,
  parseNoteMarkdown,
  renderArtifactPdf,
  renderMindMapImageCanvas,
  renderNoteImageCanvas,
  stripEmoji,
  wrapLine,
} from "@/server/ai-artifact-render";
import { embedCjkFont } from "@/server/cjk-font";

// 內嵌中文字型（17MB 子集化）本來就慢，預設 5 秒在負載高時會誤殺這些測試。
vi.setConfig({ testTimeout: 30_000 });

describe("parseNoteMarkdown", () => {
  it("strips heading and bold markers instead of printing them", () => {
    const lines = parseNoteMarkdown("### 英文文章重點\n**specific**（形容詞）具體的\n- 第一點\n1. 第二點");
    expect(lines.map((l) => l.text).join("|")).not.toContain("###");
    expect(lines.map((l) => l.text).join("|")).not.toContain("**");
    expect(lines[0]).toEqual({ kind: "h", text: "英文文章重點", level: 3, highlights: [] });
    expect(lines[2].kind).toBe("li");
  });

  it("turns ==...== into highlight spans and drops the markers", () => {
    const lines = parseNoteMarkdown("- ==muscular endurance==：肌肉耐力（例句：Good muscular endurance helps you run longer.）");
    expect(lines[0].text).toBe("muscular endurance：肌肉耐力（例句：Good muscular endurance helps you run longer.）");
    expect(lines[0].text).not.toContain("==");
    expect(lines[0].highlights).toEqual([{ start: 0, end: 18 }]);
  });

  it("leaves a lone == in a formula alone instead of treating it as a marker", () => {
    const { text, highlights } = extractHighlights("x == 2 時成立");
    expect(text).toBe("x == 2 時成立");
    expect(highlights).toEqual([]);
  });
});

describe("collapseSplitDigits", () => {
  it("merges split single digits but leaves thousand groups and dates alone", () => {
    expect(collapseSplitDigits("Front Plank：6 0 秒")).toBe("Front Plank：60 秒");
    expect(collapseSplitDigits("Side Plank：4 5 秒")).toBe("Side Plank：45 秒");
    expect(collapseSplitDigits("共 1 000 人")).toBe("共 1 000 人");
    expect(collapseSplitDigits("2026 12 05")).toBe("2026 12 05");
  });
});

describe("stripEmoji", () => {
  it("removes emoji instead of letting the PDF show ?", () => {
    expect(stripEmoji("📝 英文文章重點")).toBe("英文文章重點");
  });
});

describe("findIncompleteFinalLine", () => {
  it("flags the two truncated sentences from the 2026-12-05 note", () => {
    expect(
      findIncompleteFinalLine(
        "探討英國年輕人（Neet 族群，即不在就業、教育或訓練中的年輕人）認為工",
      ),
    ).not.toBeNull();
    expect(
      findIncompleteFinalLine("引用專家 Galpin 的說法，透過具體的肌耐力標準來自我檢"),
    ).not.toBeNull();
  });
  it("does not flag complete sentences, vocab lines or standard lines", () => {
    expect(findIncompleteFinalLine("這是一句完整的摘要。")).toBeNull();
    expect(findIncompleteFinalLine("- specific（形容詞）具體的、明確的")).toBeNull();
    expect(findIncompleteFinalLine("Front Plank：60 秒")).toBeNull();
  });
  it("assertArtifactBodyComplete throws on a truncated body", () => {
    expect(() =>
      assertArtifactBodyComplete("引用專家 Galpin 的說法，透過具體的肌耐力標準來自我檢"),
    ).toThrow(/尚未寫完/);
  });
});

describe("renderArtifactPdf", () => {
  it("renders the fixed note small, with real wrapping, and rejects the truncated body", async () => {
    const body = [
      "### 英文文章重點",
      "探討英國年輕人對福利改革與強硬政策的看法。",
      "",
      "### 重點單字",
      "- specific：具體的、明確的（例句：The report gives a specific example.）",
      "- jobless：失業的（例句：Many young people are jobless after graduation.）",
      "",
      "### 檢測標準（男性）",
      "- Front Plank（前棒式）：60 秒",
      "- Side Plank（側棒式）：45 秒",
      "- Push-ups（伏地挺身）：25 下或更多連續的全幅度動作",
    ].join("\n");
    const bytes = await renderArtifactPdf("英文文章重點與體能標準解析筆記", body);
    expect(bytes.length).toBeGreaterThan(10_000);
    expect(bytes.length).toBeLessThan(500_000);
    const doc = await PDFDocument.load(bytes);
    expect(doc.getPageCount()).toBe(1);
    await expect(
      renderArtifactPdf("壞掉的筆記", "引用專家 Galpin 的說法，透過具體的肌耐力標準來自我檢"),
    ).rejects.toThrow(/尚未寫完/);
  });

  it("wraps by measured width so no line overflows the page", async () => {
    const pdf = await PDFDocument.create();
    const font = await embedCjkFont(pdf);
    const long = "探討英國年輕人（Neet 族群，即不在就業、教育或訓練中的年輕人）對福利改革與強硬政策的看法。";
    const wrapped = wrapLine(long, font, 11, 300);
    expect(wrapped.length).toBeGreaterThan(1);
    for (const line of wrapped) {
      expect(font.widthOfTextAtSize(line, 11)).toBeLessThanOrEqual(300);
    }
  });
});

describe("canvas note images", () => {
  it("renders Chinese text as real pixels, not a blank or uniform image", async () => {
    const png = renderNoteImageCanvas("英文文章重點筆記", [
      "探討英國年輕人對福利改革的看法。",
      "specific（形容詞）具體的、明確的",
      "Front Plank（前棒式）：60 秒",
    ]);
    expect(png.length).toBeGreaterThan(10_000);
    const raw = await sharp(png).greyscale().raw().toBuffer();
    const distinct = new Set(raw.subarray(0, 200_000)).size;
    expect(distinct).toBeGreaterThan(10);
  });

  it("renders the mind map without throwing", () => {
    const png = renderMindMapImageCanvas("體能標準", ["前棒式 60 秒", "側棒式 45 秒", "伏地挺身 25 下"]);
    expect(png.length).toBeGreaterThan(10_000);
  });
});

describe("wrapLine word and punctuation rules", () => {
  // 假字型：中文一個字 = size，英數半個字寬，方便精確控制換行點。
  const mockFont = {
    widthOfTextAtSize: (text: string, size: number) =>
      Array.from(text).reduce((sum, ch) => sum + (/[一-鿿]/.test(ch) ? size : size * 0.5), 0),
  } as unknown as import("pdf-lib").PDFFont;

  it("does not split an English word in the middle", () => {
    const wrapped = wrapLine("這是一個測試 specific 單字", mockFont, 10, 100);
    expect(wrapped.some((line) => line.includes("specif") && !line.includes("specific"))).toBe(false);
    expect(wrapped[1].startsWith("specific")).toBe(true);
  });

  it("does not leave a closing punctuation mark alone at the start of a line", () => {
    const wrapped = wrapLine("引發政府研擬更強硬的福利改革與支援政策。", mockFont, 10, 225);
    expect(wrapped.length).toBe(1);
    expect(wrapped[0].endsWith("。")).toBe(true);
  });

  it("does not split a Chinese word such as 肌肉 across lines", async () => {
    // 2026-12-06 上傳的 PDF 裡「肌肉」被切成「肌／肉」兩行：這個句子就是當時的
    // Galpin 句子，行寬用 PDF 內文寬度（A4 595 - 42*2）。
    const pdf = await PDFDocument.create();
    const font = await embedCjkFont(pdf);
    const galpin =
      "伏地挺身（push-ups）：連續 25 下以上的全幅度動作，中間不可在頂端停留休息；低於 10 下代表肌肉耐力與力量有待加強。";
    const wrapped = wrapLine(galpin, font, 11, 595 - 42 * 2);
    expect(wrapped.join("")).toBe(galpin);
    expect(wrapped.join("\n")).toContain("肌肉");
    expect(wrapped.join("\n")).not.toMatch(/肌\s*\n\s*肉/);
  });

  it("wraps the real long title from the 2026-12-05 PDF within the page width", async () => {
    const pdf = await PDFDocument.create();
    const font = await embedCjkFont(pdf);
    const title = "StudyNova · 英文文章重點整理：英國年輕人就業趨勢與 Andy Galpin 體能標準解析";
    const wrapped = wrapLine(title, font, 16, 511);
    expect(wrapped.length).toBeGreaterThan(1);
    for (const line of wrapped) {
      expect(font.widthOfTextAtSize(line, 16)).toBeLessThanOrEqual(511 + 16);
    }
    expect(wrapped.join("")).toBe(title);
  });
});

describe("resolveArtifactKind", () => {
  it("corrects the kind to what the student actually asked for", async () => {
    const { resolveArtifactKind } = await import("@/server/ai-artifact-render");
    expect(resolveArtifactKind("pdf", "幫我生成圖片")).toBe("handwritten_note");
    expect(resolveArtifactKind("pdf", "做成心智圖")).toBe("mind_map");
    expect(resolveArtifactKind("handwritten_note", "給我 PDF")).toBe("pdf");
    expect(resolveArtifactKind("image", "隨便")).toBe("handwritten_note");
    expect(resolveArtifactKind("pdf", "把這份筆記做成 PDF")).toBe("pdf");
    expect(resolveArtifactKind("mind_map", "幫我生成圖片")).toBe("handwritten_note");
    expect(resolveArtifactKind("pdf", "幫我把圖片做成PDF")).toBe("pdf");
  });
});

/** 讀出 PDF 頁面的內容串流文字（畫了什麼字、什麼矩形都在這裡；字型二進位不在這裡）。內容串流是 Flate 壓縮的，要先解開。 */
function extractPageContent(doc: PDFDocument, pageIndex: number): string {
  const page = doc.getPage(pageIndex);
  const contents = page.node.Contents();
  if (!contents) return "";
  const refs = contents instanceof PDFArray ? contents.asArray() : [contents];
  let out = "";
  for (const ref of refs) {
    const stream = doc.context.lookup(ref);
    if (stream instanceof PDFRawStream) {
      const raw = stream.getContents();
      let decoded: Uint8Array = raw;
      try {
        decoded = inflateSync(raw);
      } catch {
        // 不是壓縮串流就直接用原文。
      }
      out += new TextDecoder("latin1").decode(decoded);
    }
  }
  return out;
}

describe("artifact body validators (2026-12-06 uploaded PDF)", () => {
  // 這就是當天上傳的 PDF 的單字表原文：5 項全都沒有出處例句。
  const uploadedVocab = [
    "### 重點單字與片語：",
    "- specific（形容詞）具體的、明確的",
    "- jobless（形容詞）失業的",
    "- Neet（名詞）尼特族",
    "- tough-love（形容詞）嚴厲的愛",
    "- muscular endurance（名詞）肌肉耐力",
  ].join("\n");

  it("flags vocab items that have no source example sentence", () => {
    // 檢查只回傳前 3 條（findVocabItemsWithoutExample 的上限），所以這裡驗前 3 項。
    const bad = findVocabItemsWithoutExample(uploadedVocab);
    expect(bad.length).toBe(3);
    expect(bad[0]).toContain("specific");
    expect(bad[1]).toContain("jobless");
    expect(bad[2]).toContain("Neet");
  });

  it("passes vocab items that carry a source example sentence", () => {
    const good = [
      "### 重點單字",
      "- specific：具體的、明確的（例句：The report gives a specific example.）",
      "- jobless：失業的（例句：Many young people are jobless after graduation.）",
    ].join("\n");
    expect(findVocabItemsWithoutExample(good)).toEqual([]);
  });

  it("flags number standards with no population and passes with 男性 or 待補", () => {
    const noPopulation = [
      "### 檢測標準",
      "- 前棒式（front plank）：目標 60 秒",
      "- 側棒式（side plank）：目標 45 秒",
      "- 伏地挺身（push-ups）：目標 25 下",
    ].join("\n");
    expect(findNumberStandardsWithoutPopulation(noPopulation).length).toBeGreaterThan(0);

    const withPopulation = noPopulation.replace("### 檢測標準", "### 檢測標準（男性）");
    expect(findNumberStandardsWithoutPopulation(withPopulation)).toEqual([]);

    const pending = noPopulation.replace("### 檢測標準", "### 檢測標準（待補）");
    expect(findNumberStandardsWithoutPopulation(pending)).toEqual([]);
  });

  it("rejects the uploaded PDF's body instead of exporting it", () => {
    expect(() => assertArtifactBodyComplete(uploadedVocab)).toThrow(/出處例句/);
  });

  it("renders ==highlights== as a visible yellow rectangle, not literal markers", async () => {
    const body = [
      "第一段：英國有許多年輕人既不工作、也不上學，政府正在研擬更強硬的福利改革。",
      "第二段：批評者認為，單靠削減福利無法解決問題，還需要提供真正的就業機會。",
      "",
      "### 重點單字",
      "- ==specific==：具體的、明確的（例句：The report gives a specific example.）",
      "- ==jobless==：失業的（例句：Many young people are jobless after graduation.）",
    ].join("\n");
    const bytes = await renderArtifactPdf("英國年輕人無學無職現象翻譯", body);
    const doc = await PDFDocument.load(bytes);
    expect(doc.getPageCount()).toBe(1);
    const content = extractPageContent(doc, 0);
    expect(content).not.toContain("==");
    // 螢光黃底 #fff3a6 = rgb(1, 0.953, 0.651)；pdf-lib 不用 re 運算子，而是用
    // m/l/h/f 畫填滿路徑：顏色之後就是一個封閉填滿路徑。
    expect(content).toMatch(/1 0\.95\d* 0\.65\d* rg[\s\S]{0,300}?\nh\nf/);
  });
});
