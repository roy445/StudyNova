import { describe, expect, it } from "vitest";
import sharp from "sharp";
import { renderVisualNoteCanvas } from "@/server/visual-note-canvas";
import type { VisualNote } from "@/server/visual-note";

const note: VisualNote = {
  title: "英國青年就業與體能標準",
  central: "英國年輕人就業趨勢與 Andy Galpin 體能標準解析",
  icon: "📚",
  style: "cute",
  generatedAt: new Date().toISOString(),
  illustrationId: null,
  illustrationUrl: "",
  nodes: [
    { title: "英國青年就業與福利政策", summary: "Neet 現象與政府研擬的改革方向", children: [{ title: "16 至 24 歲 Neet 比例偏高" }, { title: "福利改革與支援政策" }] },
    { title: "前棒式 Front Plank 標準", summary: "目標維持 60 秒", children: [{ title: "核心穩定度指標" }] },
    { title: "側棒式 Side Plank 標準", summary: "目標維持 45 秒", children: [{ title: "左右兩側都要測" }] },
    { title: "伏地挺身 Push-ups 標準", summary: "連續 25 下全幅度動作", children: [{ title: "中途不可在頂端休息" }] },
    { title: "重點單字與片語", summary: "jobless、neither earning nor learning", children: [{ title: "worthwhile 值得的" }] },
    { title: "自我檢視的意義", summary: "具體數字比模糊的 it depends 更有用", children: [{ title: "定期檢視、逐步進步" }] },
  ],
};

describe("renderVisualNoteCanvas", () => {
  it("renders Chinese text as real pixels on a 1400x900 canvas", async () => {
    const png = renderVisualNoteCanvas(note);
    expect(png.subarray(0, 8)).toEqual(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]));
    expect(png.length).toBeGreaterThan(10_000);
    const meta = await sharp(png).metadata();
    expect(meta.width).toBe(1400);
    expect(meta.height).toBe(900);
    const raw = await sharp(png).greyscale().raw().toBuffer();
    expect(new Set(raw.subarray(0, 200_000)).size).toBeGreaterThan(10);
  });

  it("renders the handwritten style without throwing", () => {
    const png = renderVisualNoteCanvas({ ...note, style: "handwritten" });
    expect(png.length).toBeGreaterThan(10_000);
  });
});
