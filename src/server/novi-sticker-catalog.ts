/**
 * Novi 貼圖目錄（預先做好的貼圖，AI 只能從這裡挑，不能自己發明新的）。
 *
 * 背景：貼圖是先另外做好的資產（中央是小機器人 PNG，配件是固定的
 * SVG 造型，見 src/components/NoviStickers.tsx 的 6 種），AI 生成檔案時
 * 從這 6 種裡挑最多 2 張適合檔案氣氛的，放進 PDF 的標題區。
 * 目錄是伺服器端唯一的真相來源：提示詞用的文字與 PDF 渲染用的繪製
 * 方式都對照這個目錄，兩邊不會各說各話。
 */

/**
 * AI 產物貼圖總開關。Wei 2026-12-14：「先不要用貼圖，之後再說，現在先砍掉，
 * 要求品質」——產物（PDF／圖片／心智圖）先完全不放貼圖，空間留給乾淨排版。
 * 之後要恢復，把這裡改回 true 即可（目錄與繪製程式都保留）。
 * 注意：這只管 AI 產物，Novi 聊天貼圖與商店頭像框不受影響。
 */
export const ARTIFACT_STICKERS_ENABLED = false;

/** 剝掉內文裡的貼圖標記（例如 [貼圖:hello]），不要讓標記印進產物，也不要因此失敗。 */
export function stripArtifactStickerMarkup(body: string): string {
  return (body ?? "")
    .replace(/[[【]\s*(?:貼圖|sticker)\s*[:：]?[^\]】]*[\]】]/gi, "")
    .replace(/\n{3,}/g, "\n\n");
}

export const NOVI_STICKER_KINDS = ["hello", "thinking", "great", "cheer", "confused", "night"] as const;

export type NoviStickerKind = (typeof NOVI_STICKER_KINDS)[number];

export type NoviStickerInfo = {
  kind: NoviStickerKind;
  /** 顯示名稱（給使用者看的純文字，不用表情符號）。 */
  label: string;
  /** 什麼時候適合用（寫進提示詞，讓 AI 依檔案氣氛挑）。 */
  when: string;
  /** PDF 裡配件的畫法（渲染端對照這個欄位畫，見 ai-artifact-render.ts）。 */
  accessory: "hello-bubble" | "thinking-bubble" | "sparkles" | "confetti" | "confused-bubble" | "moon";
};

export const NOVI_STICKER_CATALOG: Record<NoviStickerKind, NoviStickerInfo> = {
  hello: { kind: "hello", label: "打招呼", when: "檔案開頭、問候、新的開始", accessory: "hello-bubble" },
  thinking: { kind: "thinking", label: "思考中", when: "需要動腦的內容、解題、文法思考", accessory: "thinking-bubble" },
  great: { kind: "great", label: "稱讚", when: "做得很好、重點完成、值得肯定的內容", accessory: "sparkles" },
  cheer: { kind: "cheer", label: "加油打氣", when: "鼓勵、挑戰、考試衝刺", accessory: "confetti" },
  confused: { kind: "confused", label: "困惑", when: "容易混淆、容易搞錯的地方", accessory: "confused-bubble" },
  night: { kind: "night", label: "深夜", when: "深夜讀書、睡前複習", accessory: "moon" },
};

/** 是不是目錄裡的貼圖種類。 */
export function isNoviStickerKind(value: string): value is NoviStickerKind {
  return (NOVI_STICKER_KINDS as readonly string[]).includes(value);
}

/**
 * 驗證 AI 挑的貼圖：只接受目錄裡的種類，最多 2 張，重複的去掉，
 * 不合規的直接丟掉（不會為了貼圖擋下整個檔案）。
 */
export function parseStickerKinds(input: unknown): NoviStickerKind[] {
  if (!Array.isArray(input)) return [];
  const picked: NoviStickerKind[] = [];
  for (const item of input) {
    if (typeof item !== "string") continue;
    if (!isNoviStickerKind(item)) continue;
    if (picked.includes(item)) continue;
    picked.push(item);
    if (picked.length >= 2) break;
  }
  return picked;
}

/** 寫進產物規則的貼圖挑選說明（AI 依檔案氣氛從目錄挑最多 2 張）。 */
export const STICKER_PICK_RULE =
  "貼圖規則：檔案可以放最多 2 張 Novi 貼圖，貼圖只能從下面這份預先做好的目錄挑，不可以自己發明新的貼圖或貼圖網址；" +
  "挑好後把種類寫進 create_artifact payload 的 stickers 欄位（例如 [\"hello\", \"great\"]），系統會把貼圖放在 PDF 標題區；" +
  "沒有適合的貼圖時就不要放，不要硬湊。目錄：打招呼 hello（檔案開頭、問候）、思考中 thinking（需要動腦的內容、解題、文法思考）、" +
  "稱讚 great（做得很好、重點完成）、加油打氣 cheer（鼓勵、挑戰、考試衝刺）、困惑 confused（容易混淆、容易搞錯的地方）、深夜 night（深夜讀書、睡前複習）。";
