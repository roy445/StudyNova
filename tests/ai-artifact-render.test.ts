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
