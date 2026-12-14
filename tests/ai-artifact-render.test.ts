import { describe, expect, it, vi } from "vitest";
import { PDFArray, PDFDocument, PDFRawStream } from "pdf-lib";
import { inflateSync } from "node:zlib";
import sharp from "sharp";
import {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  extractHighlights,
  findIncompleteFinalLine,
  findMissingConfusedSection,
  findMissingGrammarSection,
  findMissingHighlights,
  findNumberStandardsWithoutPopulation,
  findVocabItemsWithInvalidExample,
  findVocabItemsWithPlaceholderExample,
  findVocabItemsWithoutExample,
  findWordbankWithoutHeading,
  findWordsNotInSource,
  parseWordbankItems,
  parseNoteMarkdown,
  renderArtifactPdf,
  renderMindMapImageCanvas,
  renderNoteImageCanvas,
  sanitizeNumberStandardsWithoutPopulation,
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

  async function pixelColors(png: Buffer): Promise<Map<string, number>> {
    const { data, info } = await sharp(png).ensureAlpha().raw().toBuffer({ resolveWithObject: true });
    const colors = new Map<string, number>();
    for (let i = 0; i < data.length; i += info.channels) {
      const key = `${data[i]},${data[i + 1]},${data[i + 2]}`;
      colors.set(key, (colors.get(key) ?? 0) + 1);
    }
    return colors;
  }

  it("note image uses the site palette, not the old warm paper style (Wei 2026-12-13)", async () => {
    const png = renderNoteImageCanvas("英文文章重點筆記", [
      "specific（形容詞）具體的、明確的",
      "Front Plank（前棒式）：60 秒",
    ]);
    const colors = await pixelColors(png);
    expect(colors.has("255,255,255")).toBe(true); // 白底
    expect(colors.has("30,41,59")).toBe(true); // 墨色文字 #1e293b
    expect(colors.has("14,159,138")).toBe(true); // 薄荷綠徽章 #0e9f8a
    expect(colors.has("234,247,245")).toBe(true); // 分區淡薄荷底 #eaf7f5（Wei 2026-12-14 分大區）
    // 標準螢光黃 #fff3a6 畫在重點詞上（分區版面）
    const hasYellowBand = [...colors.keys()].some((c) => {
      const [r, g, b] = c.split(",").map(Number);
      return r >= 250 && g >= 238 && g <= 248 && b >= 160 && b <= 185;
    });
    expect(hasYellowBand).toBe(true);
    // 舊暖紙底 #fffef7 (255,254,247) 不再是大面積底色；螢光帶圓角抗鋸齒可能殘留極少量
    expect(colors.get("255,254,247") ?? 0).toBeLessThan(1000);
    expect(colors.has("38,59,102")).toBe(false); // 不再是舊深藍字 #263b66
    expect(colors.has("255,214,231")).toBe(false); // 不再是舊粉紅徽章 #ffd6e7
    expect(colors.has("184,213,230")).toBe(false); // 不再是舊藍橫線 #b8d5e6
  });

  it("mind map uses the site palette, not the old brown style (Wei 2026-12-13)", async () => {
    const png = renderMindMapImageCanvas("體能標準", ["前棒式 60 秒", "側棒式 45 秒", "伏地挺身 25 下"]);
    const colors = await pixelColors(png);
    expect(colors.has("255,255,255")).toBe(true); // 白底
    expect(colors.has("30,41,59")).toBe(true); // 墨色文字 #1e293b
    expect(colors.has("255,243,166")).toBe(true); // 中央標準螢光黃 #fff3a6
    expect(colors.has("11,122,107")).toBe(true); // 節點深綠邊框 #0b7a6b
    expect(colors.has("227,243,251")).toBe(true); // 節點天空藍淡 #e3f3fb
    expect(colors.has("255,253,245")).toBe(false); // 不再是舊暖紙底 #fffdf5
    expect(colors.has("139,111,71")).toBe(false); // 不再是舊棕色 #8b6f47
    expect(colors.has("255,231,154")).toBe(false); // 不再是舊中央黃 #ffe79a
    expect(colors.has("217,243,255")).toBe(false); // 不再是舊節點藍 #d9f3ff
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

  it("flags number standards with no population, passes with 男性, and 待補 no longer counts", () => {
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
    expect(findNumberStandardsWithoutPopulation(pending).length).toBeGreaterThan(0);
  });

  it("recovers from a 運動科學標準 section instead of failing the whole artifact (2026-12-14 SN-AI-6020)", () => {
    const body = [
      "這篇文章介紹肌耐力檢測，專家建議用具體數字追蹤進步。",
      "",
      "### 運動科學標準",
      "- 前棒式：目標 60 秒",
      "- 伏地挺身：目標 25 下",
      "",
      "## 單字與片語 Wordbank",
      "- specific：具體的、明確的（例句：The report gives a specific example.）",
    ].join("\n");
    // 標題本身不是數字主張，被抓的是底下沒註明適用對象的數字行。
    expect(findNumberStandardsWithoutPopulation(body)).toEqual(["前棒式：目標 60 秒", "伏地挺身：目標 25 下"]);
    const { body: cleaned, removed } = sanitizeNumberStandardsWithoutPopulation(body);
    expect(removed).toHaveLength(2);
    expect(cleaned).not.toContain("60 秒");
    expect(cleaned).not.toContain("運動科學標準");
    expect(cleaned).not.toContain("待補");
    expect(cleaned).toContain("specific");
    // 修復後整份產物可以建立，不再整批失敗。
    expect(() => assertArtifactBodyComplete(cleaned)).not.toThrow();
  });

  it("keeps a standard that states its population and drops only the unsupported line", () => {
    const body = [
      "### 檢測標準（青少年）",
      "- 前棒式：目標 60 秒",
      "",
      "### 其他標準",
      "- 深蹲：目標 40 下",
      "- 文章提到受試者平均撐了 45 秒。",
    ].join("\n");
    const { body: cleaned, removed } = sanitizeNumberStandardsWithoutPopulation(body);
    expect(removed).toEqual(["深蹲：目標 40 下"]);
    expect(cleaned).toContain("前棒式：目標 60 秒");
    expect(cleaned).toContain("45 秒");
    expect(cleaned).not.toContain("待補");
  });

  it("a bare 標準 heading with no numeric claim is not a violation", () => {
    const body = ["### 運動科學標準", "專家用肌耐力檢測追蹤進步，重點是姿勢正確。"].join("\n");
    expect(findNumberStandardsWithoutPopulation(body)).toEqual([]);
    expect(sanitizeNumberStandardsWithoutPopulation(body).removed).toEqual([]);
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

describe("artifact quality validators (2026-12-06 demands B–H)", () => {
  // 2026-12-06 上傳的 PDF 的單字表原文：funeral 等 7 個單字全寫「（例句：待補，青少年）」。
  const placeholderVocab = [
    "## 單字與片語 Wordbank",
    "- specific：具體的、明確的（例句：The report gives a specific example.）",
    "- funeral：葬禮（例句：待補，青少年）",
    "- ankle：腳踝（例句：待補，青少年）",
  ].join("\n");

  it("rejects 待補 as an example sentence — the 待補 rule was only ever for number standards", () => {
    const bad = findVocabItemsWithPlaceholderExample(placeholderVocab);
    expect(bad.length).toBe(2);
    expect(bad[0]).toContain("funeral");
    expect(bad[1]).toContain("ankle");
    expect(() => assertArtifactBodyComplete(placeholderVocab)).toThrow(/不可以寫「待補」/);
  });

  it("rejects an example that is not a real English sentence containing the word", () => {
    const bad = [
      "## 單字與片語 Wordbank",
      "- funeral：葬禮（例句：這是中文句子，沒有英文。）",
      "- nasty：討厭的（例句：short）",
    ].join("\n");
    expect(findVocabItemsWithInvalidExample(bad).length).toBe(2);
    expect(() => assertArtifactBodyComplete(bad)).toThrow(/不是文章裡的真實句子/);
  });

  it("passes a vocab item whose example is a real source sentence containing the word", () => {
    const good = [
      "## 單字與片語 Wordbank",
      "- specific：具體的、明確的（例句：The report gives a specific example.）",
      "- jobless：失業的（例句：Many young people are jobless after graduation.）",
    ].join("\n");
    expect(findVocabItemsWithPlaceholderExample(good)).toEqual([]);
    expect(findVocabItemsWithInvalidExample(good)).toEqual([]);
    expect(() => assertArtifactBodyComplete(good)).not.toThrow();
  });

  it("requires a Wordbank heading above the vocab list", () => {
    const noHeading = [
      "- specific：具體的、明確的（例句：The report gives a specific example.）",
      "- jobless：失業的（例句：Many young people are jobless after graduation.）",
    ].join("\n");
    expect(findWordbankWithoutHeading(noHeading)).toBe(true);
    expect(() => assertArtifactBodyComplete(noHeading)).toThrow(/單字區標題/);
    const withHeading = `## 單字與片語 Wordbank\n${noHeading}`;
    expect(findWordbankWithoutHeading(withHeading)).toBe(false);
  });

  it("parses the wordbank into structured items usable as a handwritten note", () => {
    const body = [
      "## 單字與片語 Wordbank",
      "- specific：具體的、明確的（例句：The report gives a specific example.）（易混淆：special 是「特別的」，specific 是「具體的」）",
      "- jobless：失業的（例句：Many young people are jobless after graduation.）",
    ].join("\n");
    const items = parseWordbankItems(body);
    expect(items).toHaveLength(2);
    expect(items[0].word).toBe("specific");
    expect(items[0].meaning).toBe("具體的、明確的");
    expect(items[0].example).toBe("The report gives a specific example.");
    expect(items[0].confused).toContain("special");
    expect(items[1].word).toBe("jobless");
    expect(items[1].example).toBe("Many young people are jobless after graduation.");
  });

  const translationBody = (extra: string[]) =>
    [
      "英國有許多年輕人既不工作、也不上學，政府正在研擬更強硬的福利改革。",
      "批評者認為，單靠削減福利無法解決問題，還需要提供真正的就業機會。",
      "",
      "## 單字與片語 Wordbank",
      "- ==specific==：具體的、明確的（例句：The report gives a specific example.）",
      "- ==jobless==：失業的（例句：Many young people are jobless after graduation.）",
      "",
      ...extra,
    ].join("\n");

  it("translation artifacts must carry == highlights, a grammar section and confused notes", () => {
    const noHighlights = translationBody([]).replaceAll("==", "");
    expect(findMissingHighlights(noHighlights)).toBe(true);
    expect(() => assertArtifactBodyComplete(noHighlights, { isTranslationArtifact: true })).toThrow(/螢光筆標記/);

    const noGrammar = translationBody(["## 易混淆", "- affect vs effect：affect 是動詞「影響」，effect 是名詞「效果」。"]);
    expect(findMissingGrammarSection(noGrammar)).toBe(true);
    expect(() => assertArtifactBodyComplete(noGrammar, { isTranslationArtifact: true })).toThrow(/文法結構/);

    const noConfused = translationBody(["## 文法結構", "- 現在完成式：表示到目前為止的經驗（例句：The government has introduced tougher reforms.）"]);
    expect(findMissingConfusedSection(noConfused)).toBe(true);
    expect(() => assertArtifactBodyComplete(noConfused, { isTranslationArtifact: true })).toThrow(/易混淆/);

    const complete = translationBody([
      "## 文法結構",
      "- 現在完成式：表示到目前為止的經驗（例句：The government has introduced tougher reforms.）",
      "",
      "## 易混淆",
      "- affect vs effect：affect 是動詞「影響」，effect 是名詞「效果」。",
    ]);
    expect(findMissingHighlights(complete)).toBe(false);
    expect(findMissingGrammarSection(complete)).toBe(false);
    expect(findMissingConfusedSection(complete)).toBe(false);
    expect(() => assertArtifactBodyComplete(complete, { isTranslationArtifact: true })).not.toThrow();
  });

  it("flags words that are not in the article and lets supplement words pass with a label", () => {
    const sourceText = "The report gives a specific example. Many young people are jobless after graduation.";
    // 注意：assert 會先檢查螢光標記、文法、易混淆，所以這裡的單字表要先滿足那些檢查，
    // 否則還沒走到「單字不在文章裡」就先拋別的錯誤。
    const tail = [
      "",
      "## 文法結構",
      "- 現在完成式：表示到目前為止的經驗（例句：The government has introduced tougher reforms.）",
      "",
      "## 易混淆",
      "- affect vs effect：affect 是動詞「影響」，effect 是名詞「效果」。",
    ];
    const mixed = [
      "## 單字與片語 Wordbank",
      "- ==specific==：具體的、明確的（例句：The report gives a specific example.）",
      "- ==funeral==：葬禮（例句：The funeral was held on Monday.）",
      ...tail,
    ].join("\n");
    expect(findWordsNotInSource(mixed, sourceText)).toEqual(["funeral"]);
    expect(() =>
      assertArtifactBodyComplete(mixed, { isTranslationArtifact: true, sourceText }),
    ).toThrow(/沒有出現在文章裡/);

    const labelled = [
      "## 單字與片語 Wordbank",
      "- ==specific==：具體的、明確的（例句：The report gives a specific example.）",
      "",
      "### 補充單字（課外補充，非本文）",
      "- ==funeral==：葬禮（例句：The funeral was held on Monday.）",
      ...tail,
    ].join("\n");
    expect(findWordsNotInSource(labelled, sourceText)).toEqual([]);
    expect(() =>
      assertArtifactBodyComplete(labelled, { isTranslationArtifact: true, sourceText }),
    ).not.toThrow();
  });
});

describe("renderArtifactPdf: spacing, watermark, no stickers (2026-12-14 quality first)", () => {
  /** 從內容串流讀出所有 drawText 的 y 座標（按繪製順序）。 */
  function tmYValues(content: string): number[] {
    const out: number[] = [];
    for (const match of content.matchAll(/1 0 0 1 (-?[\d.]+) (-?[\d.]+) Tm/g)) {
      out.push(Number(match[2]));
    }
    return out;
  }

  it("leaves a real paragraph gap: body lines are 28pt apart (20 line height + 8 gap), not a dense wall", async () => {
    const body = [
      "第一段：英國有許多年輕人既不工作、也不上學。",
      "第二段：政府正在研擬更強硬的福利改革。",
      "第三段：批評者認為還需要提供真正的就業機會。",
    ].join("\n");
    const bytes = await renderArtifactPdf("間距測試", body);
    const doc = await PDFDocument.load(bytes);
    const ys = tmYValues(extractPageContent(doc, 0));
    // 標題 1 行 + 內文 3 行；內文行與行之間是 20 行高 + 8 段落間距 = 28。
    expect(ys.length).toBeGreaterThanOrEqual(4);
    const gaps: number[] = [];
    for (let i = 0; i + 1 < ys.length; i++) gaps.push(ys[i] - ys[i + 1]);
    const paragraphGaps = gaps.filter((gap) => Math.abs(gap - 28) < 0.01);
    expect(paragraphGaps.length).toBeGreaterThanOrEqual(2);
  });

  it("draws the faint StudyNova logo watermark for non-Pro and leaves Pro clean", async () => {
    const body = "英國有許多年輕人既不工作、也不上學，政府正在研擬更強硬的福利改革。";
    const watermarked = await renderArtifactPdf("浮水印測試", body, { watermark: true });
    const watermarkedDoc = await PDFDocument.load(watermarked);
    const watermarkedContent = extractPageContent(watermarkedDoc, 0);
    // 浮水印是畫進檔案的圖片（Do 運算子）；沒有貼圖時，出現 Do 就代表浮水印畫了。
    expect(watermarkedContent).toMatch(/\/[\w-]+ Do/);

    const clean = await renderArtifactPdf("浮水印測試", body, { watermark: false });
    const cleanDoc = await PDFDocument.load(clean);
    expect(extractPageContent(cleanDoc, 0)).not.toMatch(/\/[\w-]+ Do/);
  });

  it("draws no stickers even when the payload asks for them (stickers removed 2026-12-14)", async () => {
    const body = [
      "英國有許多年輕人既不工作、也不上學，政府正在研擬更強硬的福利改革。",
      "",
      "## 單字與片語 Wordbank",
      "- ==specific==：具體的、明確的（例句：The report gives a specific example.）",
    ].join("\n");
    const bytes = await renderArtifactPdf("貼圖測試", body, { stickers: ["hello", "great"] });
    const doc = await PDFDocument.load(bytes);
    expect(doc.getPageCount()).toBe(1);
    const content = extractPageContent(doc, 0);
    // 貼圖先砍掉：就算 payload 帶 stickers，PDF 也不畫任何貼圖圖片。
    expect(content).not.toMatch(/\/[\w-]+ Do/);

    const noStickers = await renderArtifactPdf("貼圖測試", body);
    const noStickerDoc = await PDFDocument.load(noStickers);
    expect(extractPageContent(noStickerDoc, 0)).not.toMatch(/\/[\w-]+ Do/);
  });
});
