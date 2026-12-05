/**
 * Novi AI 聊天回覆規則（純函式，可單元測試）。
 *
 * 背景：學生抱怨「叫 AI 翻整篇文章，她就要整片翻給我，不要在那裏扯東扯西」，
 * 以及「螢光筆畫記重點是必要時才要」。這裡的規則同時管兩件事：
 * 1) 翻譯請求的偵測與輸出上限（整篇翻譯需要比一般回覆更多的輸出 token）；
 * 2) 寫進系統提示詞的翻譯／重點標示規則文字。
 */

/** 翻譯規則：整篇翻完，不加前言、摘要、解說或分段「未完待續」。 */
export const CHAT_TRANSLATION_RULE =
  "翻譯規則：當學生要求翻譯文章或段落時，直接輸出完整譯文，不要加任何前言、摘要、解說或問候，也不要在譯文前後加「以下是翻譯」「翻譯如下」這類句子；" +
  "譯文必須翻完整篇文章，一句都不能漏，也不要只翻開頭或只翻重點；保持原文的段落與順序，一段對一段；" +
  "不要在譯文中夾雜原文、註解或拼音；不要把譯文拆成「上半部／下半部」或寫「未完待續」；若原文很長，也要一次翻完。";

/** 重點標示規則：粗體只給真正關鍵的短詞，最多 2 個，沒必要就完全不用。 */
export const CHAT_HIGHLIGHT_RULE =
  "重點標示規則：粗體只能用在真正關鍵的短詞上，每次回覆最多 2 個，而且只能是詞或短語，不能是整句或整段；" +
  "沒有需要特別標示的內容時就完全不要用粗體，不要為了標示而標示，也不要每段都標。";

const TRANSLATION_PATTERN = /翻譯|translate|translation|譯文|譯成|翻成|中翻英|英翻中/i;
const FULL_ARTICLE_PATTERN = /整篇|整段|全文|文章|這篇|整篇文章|整份|整頁|whole article|entire|full text|full article/i;

/** 使用者是不是在要求翻譯（不論長短）。 */
export function isTranslationRequest(content: string): boolean {
  return TRANSLATION_PATTERN.test(content ?? "");
}

/**
 * 是不是需要長輸出空間的整篇翻譯：明確說要翻整篇／全文／文章，
 * 或是訊息本身很長（通常是貼上整段原文）。
 */
export function needsLongTranslationOutput(content: string): boolean {
  const text = content ?? "";
  if (!isTranslationRequest(text)) return false;
  return FULL_ARTICLE_PATTERN.test(text) || text.length > 800;
}

/** 一般聊天回覆預設 2400 token；整篇翻譯放寬到 4096，避免翻到一半被截斷。 */
export const CHAT_DEFAULT_MAX_OUTPUT_TOKENS = 2400;
export const CHAT_TRANSLATION_MAX_OUTPUT_TOKENS = 4096;

export function chatReplyMaxOutputTokens(content: string): number {
  return needsLongTranslationOutput(content) ? CHAT_TRANSLATION_MAX_OUTPUT_TOKENS : CHAT_DEFAULT_MAX_OUTPUT_TOKENS;
}

/** 是否需要放寬輸出上限（供 ai.ts 的 provider 層使用）。 */
export function isLongFormChatRequest(content: string): boolean {
  return needsLongTranslationOutput(content);
}
