import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { highlightEmptyMessage, isHighlightOnImageRequest, latestAttachmentIds, normalizeHighlightBoxes, parseHighlightColor } from "@/lib/novi-highlight";
import sharp from "sharp";
import { highlightOverlaySvg, orientImageForHighlight, renderHighlightedImage } from "@/server/novi-highlight-render";

describe("Novi 原圖螢光筆", () => {
  it("附圖說畫重點就成立；沒附圖要明說在圖片上", () => {
    expect(isHighlightOnImageRequest("幫我畫重點", true)).toBe(true);
    expect(isHighlightOnImageRequest("用螢光筆劃記單字", true)).toBe(true);
    expect(isHighlightOnImageRequest("那張直接畫螢光筆", false)).toBe(true);
    expect(isHighlightOnImageRequest("幫我畫重點", false)).toBe(false);
    expect(isHighlightOnImageRequest("不要畫螢光筆", true)).toBe(false);
    expect(isHighlightOnImageRequest("整理重點給我", true)).toBe(false);
  });
  it("指定顏色優先，沒指定依類別配色", () => {
    expect(parseHighlightColor("用粉紅色螢光筆")).toBe("pink");
    const boxes = normalizeHighlightBoxes([
      { x: 100, y: 200, w: 300, h: 40, text: "however", category: "grammar" },
      { x: 100, y: 300, w: 200, h: 40, text: "essential", category: "vocab" },
    ]);
    expect(boxes.map((b) => b.color)).toEqual(["pink", "mint"]);
    expect(normalizeHighlightBoxes([{ x: 0, y: 0, w: 100, h: 40 }], "blue")[0].color).toBe("blue");
  });
  it("座標驗證：0–1 尺度、x1x2 格式、整頁框與太小框丟棄", () => {
    const boxes = normalizeHighlightBoxes([
      { x: 0.1, y: 0.2, w: 0.3, h: 0.04, text: "a" },
      { x1: 100, y1: 400, x2: 500, y2: 440, text: "b" },
      { x: 0, y: 0, w: 1000, h: 900, text: "整頁" },
      { x: 10, y: 10, w: 2, h: 2, text: "點" },
      { x: "bad", y: 0, w: 10, h: 10 },
    ]);
    expect(boxes).toHaveLength(2);
    expect(boxes[0]).toMatchObject({ x: 100, y: 200, w: 300 });
    expect(boxes[1]).toMatchObject({ x: 100, y: 400, w: 400, h: 40 });
  });
  it("同行重疊框合併，不疊兩層變太深", () => {
    const boxes = normalizeHighlightBoxes([
      { x: 100, y: 200, w: 200, h: 40, text: "in spite" },
      { x: 280, y: 205, w: 120, h: 38, text: "of" },
    ]);
    expect(boxes).toHaveLength(1);
    expect(boxes[0].w).toBe(300);
  });
  it("疊層是半透明筆觸，尺寸跟原圖一致", () => {
    const svg = highlightOverlaySvg(1080, 1440, normalizeHighlightBoxes([{ x: 100, y: 200, w: 300, h: 40, text: "x" }]));
    expect(svg).toContain('width="1080" height="1440"');
    expect(svg).toContain('fill-opacity="0.88"');
  });
  it("有圖沒找到重點就明講第幾張，不把沒劃的原圖當完成品", () => {
    expect(highlightEmptyMessage([3, 5])).toBeNull();
    expect(highlightEmptyMessage([0])).toContain("第 1 張");
    expect(highlightEmptyMessage([2, 0, 0])).toContain("第 2、3 張");
  });
  it("事後說那張只接最近一次上傳的那批，不撈舊附件", () => {
    const att = (ids: string[]) => ({ action: { type: "user_attachments", payload: { contextIds: ids } } });
    // 先傳 A、後傳 B，再說「那張畫螢光筆」只能劃 B，不能 A+B 一起劃
    expect(latestAttachmentIds([att(["a1", "a2"]), { action: null }, att(["b1"])])).toEqual(["b1"]);
    // 拒絕同意卡後再問一次，還是最近那批
    expect(latestAttachmentIds([att(["a1", "a2"]), { action: { type: "create_artifact" } }])).toEqual(["a1", "a2"]);
    expect(latestAttachmentIds([{ action: null }, {}])).toEqual([]);
    expect(latestAttachmentIds([att(["x", "x", "y"])])).toEqual(["x", "y"]);
  });
  it("沒上傳就明講請先上傳；同意後執行不另外扣額度、失敗清半套只回白話", () => {
    const routes = readFileSync(new URL("../src/server/routes/ai-routes.ts", import.meta.url), "utf8");
    expect(routes).toContain("我還沒有收到要劃重點的圖片。請先上傳圖片");
    expect(routes).toContain("latestAttachmentIds(beforeCurrent)");
    const exec = routes.slice(routes.indexOf("async function executeHighlightOriginal"), routes.indexOf("async function handleAiMessageAction"));
    // 跟其他產物一樣：額度只在送出訊息時扣，確認生成不再扣，失敗重按不多扣
    expect(exec).not.toContain("consumeFeature");
    expect(exec).toContain("Promise.allSettled");
    expect(exec).toContain("deleteObject(objectId, userId, false)");
    expect(exec).toContain("這次畫螢光筆沒有成功，圖片沒有被改動");
  });
  it("手機直拍 EXIF 方向先轉正，找座標與疊圖同一張；方向正常不重編碼", async () => {
    const sideways = await sharp({ create: { width: 40, height: 20, channels: 3, background: "#ffffff" } })
      .jpeg().withMetadata({ orientation: 6 }).toBuffer();
    const oriented = await orientImageForHighlight(sideways);
    expect(oriented.mimeType).toBe("image/jpeg");
    const meta = await sharp(oriented.data).metadata();
    expect([meta.width, meta.height]).toEqual([20, 40]);
    const rendered = await renderHighlightedImage(oriented.data, normalizeHighlightBoxes([{ x: 100, y: 100, w: 300, h: 40, text: "x" }]));
    expect([rendered.width, rendered.height]).toEqual([20, 40]);
    const upright = await sharp({ create: { width: 40, height: 20, channels: 3, background: "#ffffff" } }).png().toBuffer();
    const untouched = await orientImageForHighlight(upright);
    expect(untouched.mimeType).toBeNull();
    expect(untouched.data).toBe(upright);
  });
});
