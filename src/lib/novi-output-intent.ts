/**
 * Novi 輸出意圖判斷（Wei 2026-12-14）。
 *
 * 學生只說「生成圖片」時，Novi 卻同時丟出一整張文字重點卡；圖片裡又是
 * 塞滿小字的編號清單。意圖不能只靠提示詞拜託模型自律，伺服器要在存訊息
 * 前強制收斂：只要圖片就只給圖片＋一句話，只要文字就不要偷做產物，
 * 沒指定格式的文章分析先給精簡重點並詢問要不要圖片，不要兩份都倒出來。
 */

import { parseArtifactStyle, artifactStyleLine, type ArtifactStyle } from "./novi-artifact-style";
export { parseArtifactStyle, artifactStyleLine, type ArtifactStyle } from "./novi-artifact-style";

export type NoviOutputIntentKind =
  | "image_only"
  | "text_only"
  | "image_and_text"
  | "pdf"
  | "note"
  | "mind_map"
  | "unspecified";

export type NoviOutputIntent = {
  kind: NoviOutputIntentKind;
  wantsImage: boolean;
  wantsText: boolean;
  wantsPdf: boolean;
  wantsSummary: boolean;
  wantsTranslation: boolean;
  wantsStandards: boolean;
  articleAnalysis: boolean;
  /** 學生有沒有明確要求生成產物（圖片／PDF／心智圖／手寫重點）；沒說就不能偷做。 */
  wantsArtifact: boolean;
  /** 學生明說不要產物／不要了。 */
  declinedArtifact: boolean;
  requestedWordCount: number | null;
  requestedImageCount: number | null;
  /** 學生指定的產物風格；沒指定用預設，不另外問。 */
  style: ArtifactStyle;
};

const IMAGE_PATTERN = /生成圖片|做成圖片|做成.{0,6}圖片|一張圖片|圖片就好|只要圖片|給我圖片|圖片卡|做成圖|生圖|生成圖|畫一張|手寫.*圖|手繪|插圖|圖像|\bimage\b/i;
const NO_IMAGE_PATTERN = /不要圖片|不用圖片|別做圖片|不要做圖|不用做圖|不要圖|no image/i;
const TEXT_ONLY_PATTERN = /只要文字|文字就好|文字版|用文字(?:就好|回答|整理)?|直接打字|打字就好|不要檔案|不用檔案/i;
const BOTH_PATTERN = /(圖片|圖).{0,8}(和|跟|加|以及|也要|都要).{0,8}(文字|說明|重點)|文字.{0,8}(和|跟|加|以及|也要|都要).{0,8}(圖片|圖)|兩個都要|圖片和文字|文字和圖片/i;
const PDF_PATTERN = /PDF|ＰＤＦ|做成檔案|匯出檔案|下載檔案/i;
const MIND_MAP_PATTERN = /心智圖|思維導圖|mind\s*map/i;
const NOTE_PATTERN = /整理成筆記|做成筆記|存成筆記|加入筆記|筆記就好/i;
const SUMMARY_PATTERN = /摘要|總結|重點整理|翻譯摘要|大意/i;
const TRANSLATION_PATTERN = /翻譯|譯文|翻成中文|英翻中|translate/i;
const STANDARDS_PATTERN = /數字標準|體能標準|檢測標準|運動科學標準|標準數字/i;
const ARTIFACT_REQUEST_PATTERN = /生成圖片|做成圖片|圖片就好|只要圖片|給我圖片|圖片卡|做成圖|生圖|生成圖|畫一張|手寫重點|手寫筆記|手繪重點|心智圖|思維導圖|mind\s*map|PDF|ＰＤＦ|做成檔案|匯出檔案|下載檔案|生成檔案|做成筆記圖|重點圖|做成.{0,6}圖片|一張圖片|圖文筆記|圖文|做一張|生成一張/i;
const DECLINED_ARTIFACT_PATTERN = /不要了|不用了|不要生成|不用生成|別生成|不要做圖|不用做圖|不要圖片|不用圖片|不要檔案|不用檔案|取消生成|先不要/i;
const CN_NUM: Record<string, number> = { 一:1, 二:2, 兩:2, 三:3, 四:4, 五:5, 六:6, 七:7, 八:8, 九:9, 十:10 };
function parseCount(text: string, unitPattern: string): number | null {
  const m = text.match(new RegExp(`(\\d{1,3}|[一二兩三四五六七八九十])\\s*(?:${unitPattern})`));
  if (!m) return null;
  const n = /^\d+$/.test(m[1]) ? Number(m[1]) : CN_NUM[m[1]];
  return n && n > 0 ? Math.min(n, 100) : null;
}
const ARTICLE_PATTERN = /文章|這篇|整篇|全文|passage|article/i;
const ANALYSIS_PATTERN = /分析|重點|單字|片語|文法|整理|講解|說明/i;

export function detectNoviOutputIntent(userText: string): NoviOutputIntent {
  const text = userText ?? "";
  const noImage = NO_IMAGE_PATTERN.test(text);
  const wantsImage = !noImage && (IMAGE_PATTERN.test(text) || BOTH_PATTERN.test(text));
  const wantsPdf = PDF_PATTERN.test(text);
  const wantsText = TEXT_ONLY_PATTERN.test(text) || noImage;
  const both = wantsImage && (BOTH_PATTERN.test(text) || (wantsText && /也要|都要|加上|另外/.test(text)));
  const articleAnalysis = ARTICLE_PATTERN.test(text) && ANALYSIS_PATTERN.test(text);

  let kind: NoviOutputIntentKind = "unspecified";
  if (MIND_MAP_PATTERN.test(text)) kind = "mind_map";
  else if (both) kind = "image_and_text";
  else if (wantsImage && wantsPdf) kind = "image_and_text";
  else if (wantsImage) kind = "image_only";
  else if (wantsPdf) kind = "pdf";
  else if (wantsText) kind = "text_only";
  else if (NOTE_PATTERN.test(text)) kind = "note";

  const declinedArtifact = DECLINED_ARTIFACT_PATTERN.test(text);
  return {
    kind,
    wantsImage,
    wantsText: both || wantsText,
    wantsPdf,
    wantsSummary: SUMMARY_PATTERN.test(text),
    wantsTranslation: TRANSLATION_PATTERN.test(text),
    wantsStandards: STANDARDS_PATTERN.test(text),
    articleAnalysis,
    wantsArtifact: !declinedArtifact && ARTIFACT_REQUEST_PATTERN.test(text),
    declinedArtifact,
    requestedWordCount:
      parseCount(text, "個單字|個字|words?") ??
      (() => { const m = text.match(/(?:挑|選|抽|給我|整理)\s*(\d{1,3}|[一二兩三四五六七八九十])\s*個/); return m ? Math.min(100, /^\d+$/.test(m[1]) ? Number(m[1]) : CN_NUM[m[1]] ?? 0) || null : null; })(),
    style: parseArtifactStyle(text),
    requestedImageCount: parseCount(text, "張圖片|張圖|張"),
  };
}

/**
 * 對話接續句（Wei 2026-12-16：Novi 要讀對話上下文、接續話題）。
 *
 * 學生常只回「繼續」「那個」「剛剛的」「好」「換塗鴉風」——這些話本身
 * 沒有主題、也沒有格式詞。舊版意圖判斷只看最新一句：Novi 問「需要我
 * 把重點做成分區圖片嗎？」學生回「好」，產物 action 會被
 * enforceNoviOutputIntent 當成「沒明確要求生成」直接砍掉；「那個再加
 * 易混淆」也一樣。這裡把接續句跟上一則學生要求／Novi 上一則提議接
 * 起來判斷意圖；學生明說不要／只要文字時，接續繼承不生效，新指示優先。
 */
const AFFIRMATION_PATTERN = /^(好|好啊|好的|要|要啊|可以|嗯|嗯嗯|對|對啊|就這樣|就這個|做吧|生成吧|開始吧|ok|okay|yes|yep)[。！!~～\s]*$/i;
const CONTINUATION_PATTERN = /繼續|接著|往下|下一頁|第\s*\d+\s*頁/;
const REFERENCE_PATTERN = /那個|這個|剛剛|剛才|上面那|上一則|前面那|這篇|那篇|這題|那題|這張|那張|這份|那份/;
const EDIT_PATTERN = /再加|再做|再生成|再來一|換成|換.{0,4}風|改成|改一下|重做|重新做|跟剛剛一樣|照剛剛|一樣的|同樣的/;
const REFERENCE_ACTION_PATTERN = /做|生成|換|改|加|整理|給我|翻譯|講解|解釋|說明|列出來/;

/** 最新一句是不是在接續上一則話題（繼續／那個／剛剛的／好／換風格…）。 */
export function isFollowUpReference(content: string): boolean {
  const text = (content ?? "").trim();
  if (!text || text.length > 60) return false;
  return (
    AFFIRMATION_PATTERN.test(text) ||
    CONTINUATION_PATTERN.test(text) ||
    REFERENCE_PATTERN.test(text) ||
    EDIT_PATTERN.test(text) ||
    /^第[一二三四五六七八九十\d]+個/.test(text)
  );
}

/**
 * 接續句的有效意圖文字：把上一則學生要求接在後面一起判斷格式／風格／
 * 數量。學生這句寫在最前面，所以他新指定的風格、單字數、張數會先被
 * 解析到（parseArtifactStyle／parseCount 都取最先出現的），上一則只
 * 補上他沒重說的主題與格式。Novi 上一則主動提議做產物、學生回「好」
 * 時，提議的格式也算學生已同意的要求。
 * 純指涉提問（「那個單字什麼意思」）不繼承產物意圖，只靠對話紀錄回答。
 */
export function resolveEffectiveUserText(params: {
  current: string;
  previousUserText?: string | null;
  previousAssistantText?: string | null;
}): string {
  const current = (params.current ?? "").trim();
  if (!current || !isFollowUpReference(current)) return params.current ?? "";
  const currentIntent = detectNoviOutputIntent(current);
  // 學生明說不要產物／只要文字：新指示優先，不繼承上一則的產物要求。
  if (currentIntent.declinedArtifact || currentIntent.wantsText) return params.current;
  const affirmation = AFFIRMATION_PATTERN.test(current);
  const shouldInherit =
    affirmation ||
    CONTINUATION_PATTERN.test(current) ||
    EDIT_PATTERN.test(current) ||
    (REFERENCE_PATTERN.test(current) && REFERENCE_ACTION_PATTERN.test(current));
  if (!shouldInherit) return params.current;
  const parts = [current];
  const previousAssistant = params.previousAssistantText ?? "";
  if (affirmation && /需要我|要我|要不要我/.test(previousAssistant) && /圖片|PDF|檔案|心智圖|手寫/.test(previousAssistant)) {
    parts.push(
      /PDF|檔案/.test(previousAssistant)
        ? "把剛剛的內容做成 PDF 檔案"
        : /心智圖/.test(previousAssistant)
          ? "把剛剛的重點做成心智圖"
          : "把剛剛的重點做成一張圖片",
    );
  }
  const previousUser = (params.previousUserText ?? "").trim();
  if (previousUser && previousUser !== current) parts.push(`（接續上一則學生要求：${previousUser}）`);
  return parts.join("。");
}

export type NoviActionLike = { type?: string; payload?: Record<string, unknown>; preview?: string } | null;

export type ArtifactCrowding = {
  crowded: true;
  kind: string;
  itemCount: number;
  charCount: number;
  requestedCount: number;
  suggestedCount: number;
  unit: "張" | "頁";
  options: Array<{ id: "split" | "original"; label: string; count: number }>;
};

/** 內容太多、一張會太擠時先估算；不靠模型自律，伺服器算。 */
export function assessArtifactCrowding(params: { body: string; kind: string; requestedCount: number | null }): ArtifactCrowding | null {
  const body = params.body ?? "";
  const lines = body.split(/\n+/).map((l) => l.trim()).filter(Boolean);
  const bullet = lines.filter((l) => /^(?:[-*·•]|\d+[.、)])/.test(l)).length;
  const itemCount = bullet || lines.filter((l) => !/^#{1,6}\s/.test(l)).length;
  const charCount = body.replace(/\s/g, "").length;
  let suggestedCount: number;
  if (params.kind === "mind_map") suggestedCount = Math.ceil(itemCount / 18);
  else if (params.kind === "pdf") suggestedCount = Math.max(Math.ceil(itemCount / 52), Math.ceil(charCount / 4800));
  else {
    // Wei 2026-12-15 23:29：盡量一張長圖放完，不要因為可以拆就每張都問。
    // 依實際渲染估：10 個單字（意思＋例句＋補充）約 2100px，一張長圖放得下不問；
    // 只有估計超過長圖上限 5200px（真的太長、手機滑不完又難讀）才徵求同意。
    const itemLines = lines.filter((l) => !/^#{1,6}\s/.test(l));
    const estimatedHeight = 320 + itemLines.reduce((sum, l) => sum + 72 + Math.ceil(l.replace(/\s/g, "").length / 26) * 42, 0);
    suggestedCount = estimatedHeight <= 5200 ? 1 : Math.ceil(estimatedHeight / 2400);
  }
  suggestedCount = Math.min(10, Math.max(1, suggestedCount));
  const requestedCount = Math.max(1, params.requestedCount ?? 1);
  if (suggestedCount <= requestedCount) return null;
  const unit = params.kind === "pdf" ? "頁" : "張";
  return {
    crowded: true, kind: params.kind, itemCount, charCount, requestedCount, suggestedCount, unit,
    options: [
      { id: "split", label: `同意分成 ${suggestedCount} ${unit}（比較好讀）`, count: suggestedCount },
      { id: "original", label: `不要，維持 ${requestedCount} ${unit}（用長圖排版放完）`, count: requestedCount },
    ],
  };
}

/** 模型常把風格/同義詞塞進 kind（doodle、塗鴉、handwritten、mindmap…），
 * 執行前一律正規化，絕不讓學生看到 invalid_value 這種原始驗證錯誤。 */
export type NormalizedArtifactKind = "pdf" | "handwritten_note" | "mind_map" | "image";
export function normalizeArtifactKind(raw: unknown): NormalizedArtifactKind {
  const k = String(raw ?? "").trim().toLowerCase().replace(/[\s-]+/g, "_");
  if (["pdf","document","file","文件","檔案"].includes(k) || k.includes("pdf")) return "pdf";
  if (["mind_map","mindmap","mind_map_image","心智圖","思維導圖"].includes(k) || k.includes("mind")) return "mind_map";
  // image 與所有風格名（塗鴉/手寫/漫畫/黑板…）都是圖片產物
  return "handwritten_note";
}

const SHORT_DOING_REPLY = "好，我先列出來給你確認，你同意我再生成。";
const IMAGE_OFFER = "需要我把重點做成分區圖片嗎？";

/**
 * 伺服器端強制收斂模型回覆。模型把整份重點同時寫進 reply 和產物 body 時，
 * 這裡直接把 reply 收成一句話；文字-only 時拿掉偷做的產物 action；
 * 沒指定格式的文章分析不自動做產物，改成精簡文字＋詢問要不要圖片。
 */
export function enforceNoviOutputIntent<T extends NoviActionLike>(params: {
  userText: string;
  reply: string;
  action: T;
  /** 上一則學生訊息／Novi 上一則回覆：學生只回「好／繼續／那個」時接續判斷意圖。 */
  previousUserText?: string | null;
  previousAssistantText?: string | null;
}): { reply: string; action: T; intent: NoviOutputIntent } {
  const intent = detectNoviOutputIntent(
    resolveEffectiveUserText({
      current: params.userText,
      previousUserText: params.previousUserText,
      previousAssistantText: params.previousAssistantText,
    }),
  );
  let reply = params.reply;
  let action = params.action;
  const isArtifact = action?.type === "create_artifact";
  const attachCrowding = () => {
    if (!isArtifact || !action) return;
    const payload = (action.payload ?? {}) as Record<string, unknown>;
    const crowding = assessArtifactCrowding({ body: String(payload.body ?? ""), kind: String(payload.kind ?? "handwritten_note"), requestedCount: intent.requestedImageCount });
    if (!crowding) return;
    action = { ...action, payload: { ...payload, crowding }, preview: `內容有 ${crowding.itemCount} 項，放在 ${crowding.requestedCount} ${crowding.unit}會太擠。建議分成 ${crowding.suggestedCount} ${crowding.unit}；不同意也可以維持原本張數，我會用長圖排版把內容完整放完、不省略。請選一個：` } as T;
    reply = `內容比較多，放在 ${crowding.requestedCount} ${crowding.unit}會太擠。分成 ${crowding.suggestedCount} ${crowding.unit}會比較好讀，你同意嗎？不同意的話維持原本張數，我會想辦法用長圖排版放完。`;
  };

  const attachStyle = () => {
    if (!isArtifact || !action) return;
    const payload = (action.payload ?? {}) as Record<string, unknown>;
    const line = artifactStyleLine(intent.style);
    action = { ...action, payload: { ...payload, style: intent.style }, preview: action.preview?.includes("風格：") ? action.preview : `${action.preview ?? "生成產物"}\n${line}` } as T;
  };

  if (isArtifact && (intent.declinedArtifact || !intent.wantsArtifact)) {
    // Wei 2026-12-15：沒說要生成就不能強制做產物；說不要了就拿掉。
    action = null as T;
    if (/^好，我(現在就做|先列出來)/.test(reply.trim()) || reply.trim().length < 12) {
      reply = intent.declinedArtifact ? "好，不生成。" : "好，我直接用文字整理。";
    }
    if (!intent.declinedArtifact && intent.articleAnalysis && !reply.includes("圖片")) reply = `${reply.trim()}\n\n${IMAGE_OFFER}`;
  } else if ((intent.kind === "image_only" || intent.kind === "pdf" || intent.kind === "mind_map") && isArtifact) {
    reply = SHORT_DOING_REPLY;
    attachCrowding();
  } else if (intent.kind === "text_only" && isArtifact) {
    action = null as T;
    if (/^好，我現在就做/.test(reply.trim()) || reply.trim().length < 12) {
      reply = "好，我直接用文字整理。";
    }
  } else if (intent.kind === "unspecified" && intent.articleAnalysis && isArtifact) {
    action = null as T;
    if (!reply.includes("圖片")) reply = `${reply.trim()}\n\n${IMAGE_OFFER}`;
  }

  if (action?.type === "create_artifact" && action.payload) {
    action = { ...action, payload: { ...action.payload, kind: normalizeArtifactKind(action.payload.kind) } } as T;
  }
  if (action?.type === "create_artifact" && !(action.payload as Record<string, unknown> | undefined)?.crowding) attachCrowding();
  if (action?.type === "create_artifact") attachStyle();
  return { reply, action, intent };
}

/** 圖片產物在聊天室不顯示內文預覽，避免圖片下面再倒一份文字。 */
export function shouldShowArtifactPreview(params: {
  isImage: boolean;
  intent?: string | null;
  preview?: string | null;
}): boolean {
  if (!params.preview?.trim()) return false;
  if (params.isImage) return false;
  if (params.intent === "image_only" || params.intent === "image_and_text") return false;
  return true;
}
