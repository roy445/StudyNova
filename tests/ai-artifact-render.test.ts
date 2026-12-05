import { describe, expect, it } from "vitest";
import { PDFDocument } from "pdf-lib";
import sharp from "sharp";
import {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  findIncompleteFinalLine,
  parseNoteMarkdown,
  renderArtifactPdf,
  renderMindMapImageCanvas,
  renderNoteImageCanvas,
  stripEmoji,
  wrapLine,
} from "@/server/ai-artifact-render";
import { embedCjkFont } from "@/server/cjk-font";

describe("parseNoteMarkdown", () => {
  it("strips heading and bold markers instead of printing them", () => {
    const lines = parseNoteMarkdown("### 英文文章重點\n**specific**（形容詞）具體的\n- 第一點\n1. 第二點");
    expect(lines.map((l) => l.text).join("|")).not.toContain("###");
    expect(lines.map((l) => l.text).join("|")).not.toContain("**");
    expect(lines[0]).toEqual({ kind: "h", text: "英文文章重點", level: 3 });
    expect(lines[2].kind).toBe("li");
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
      "- specific（形容詞）具體的、明確的",
      "- jobless（形容詞）失業的",
      "",
      "### 檢測標準",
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
