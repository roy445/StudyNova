import { runAiJson } from "./ai";
import { normalizeHighlightBoxes, parseHighlightColor, type HighlightBox } from "@/lib/novi-highlight";

export { highlightOverlaySvg, orientImageForHighlight, renderHighlightedImage } from "./novi-highlight-render";

/** 問視覺模型重點座標；疊圖在 novi-highlight-render。 */
export type HighlightResult = { boxes: HighlightBox[]; summary: string };

/** 問視覺模型：依學生需求，重點在圖的哪裡。只回座標，不生成圖片。 */
export async function detectHighlightBoxes(params: {
  userId: string;
  instruction: string;
  image: { mimeType: string; data: Buffer };
  imageIndex: number;
  imageCount: number;
}): Promise<HighlightResult> {
  const forcedColor = parseHighlightColor(params.instruction);
  const { data } = await runAiJson<{ boxes?: unknown; summary?: string }>(
    {
      feature: "novi_highlight",
      userId: params.userId,
      system:
        "你是 StudyNova 的重點標記器。學生上傳了一張圖片，要你直接在原圖上用螢光筆劃記他需要的重點。" +
        "你只負責指出重點的位置，系統會把螢光筆畫上去；不要重新生成圖片、不要改寫內容。" +
        "座標用 0–1000 正規化（左上原點，x 向右、y 向下），每個框緊貼要劃的文字或圖形範圍，一行文字一個框，不要把整段或整頁框起來。" +
        "只劃真正重要的：關鍵單字/片語（category=vocab）、文法結構（grammar）、答案或結論（answer）、其他重點（key）。寧可少劃也不要亂劃；學生有指定要劃什麼就照他的需求劃。" +
        "最多 24 個框。text 填框裡的原文（照抄，不要翻譯或改寫）。" +
        '只回傳 JSON：{"boxes":[{"x":0,"y":0,"w":0,"h":0,"text":"原文","category":"key|vocab|grammar|answer"}],"summary":"一句話說明劃了什麼"}',
      parts: [
        { kind: "text", text: `學生需求：${params.instruction}\n這是第 ${params.imageIndex + 1} 張，共 ${params.imageCount} 張。請只標記這一張圖裡的重點。` },
        { kind: "image", mimeType: params.image.mimeType, base64: params.image.data.toString("base64") },
      ],
      maxOutputTokens: 2400,
      temperature: 0.1,
      timeoutMs: 45_000,
    },
    { boxes: [], summary: "" },
  );
  return {
    boxes: normalizeHighlightBoxes(data.boxes, forcedColor),
    summary: typeof data.summary === "string" ? data.summary.slice(0, 200) : "",
  };
}
