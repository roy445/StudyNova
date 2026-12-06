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
const ARTIFACT_PATTERN = /PDF|pdf|ＰＤＦ|檔案|文件|匯出|輸出|產物|下載|做成|生成檔案/i;
const HIGHLIGHTER_PATTERN = /螢光筆|螢光|畫記|highlight|重點標示|標示重點|畫線|劃線/i;

/** 使用者是不是在要求翻譯（不論長短）。 */
export function isTranslationRequest(content: string): boolean {
  return TRANSLATION_PATTERN.test(content ?? "");
}

/** 使用者是不是明確要求把翻譯做成檔案（PDF／檔案）：翻譯要求＋做成檔案，兩者都要有。 */
export function isTranslationArtifactRequest(content: string): boolean {
  const text = content ?? "";
  return isTranslationRequest(text) && ARTIFACT_PATTERN.test(text);
}

/** 使用者是不是明確要求用螢光筆畫記重點（不是 AI 自己決定要不要標）。 */
export function isHighlighterRequest(content: string): boolean {
  return HIGHLIGHTER_PATTERN.test(content ?? "");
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

/**
 * 產物內文規則（依學生最新一句話動態產生，取代寫死的同一套規則）。
 *
 * 背景：舊規則只有一種模式——body 永遠是「本次對話已確認的重點」。學生明確說
 * 「把整篇翻譯用 PDF 檔案」時，模型照舊把譯文縮成重點整理放進 body，PDF 裡從來
 * 沒有譯文；學生明確說「用螢光筆畫記」時，內文也沒有任何螢光標記，因為規則只說
 * 「必要時才要」，而且 PDF 渲染根本畫不出螢光底。這個函式按學生的要求切換模式：
 * 翻譯做成檔案時 body 就是完整譯文（不是摘要），明確要求畫記時 body 一定帶
 * ==...== 螢光標記；沒明確要求時不加標記。單字出處例句、數字標準適用對象、
 * 一次只做一篇文章的規則在兩種模式都適用。
 */
const ARTIFACT_KIND_RULES =
  "kind 必須跟學生說的格式一致：學生說「圖片」「手寫」「手繪」「做成圖片」時 kind 只能是 handwritten_note，絕對不可以用 pdf；說「心智圖」時 kind 是 mind_map；只有學生明確說「PDF」「檔案」時才用 pdf。確認後系統會直接在對話顯示可開啟的產物；只有 Nova Pro 可以下載檔案，免費使用者只能預覽並被引導到學習中心產物專區。";

const ARTIFACT_TRANSLATION_MODE_RULE =
  "翻譯做成檔案模式（學生明確要求把整篇翻譯做成 PDF／檔案）：body 必須是該篇文章的完整譯文，一段對一段，一句都不能漏；不要寫摘要、不要寫重點整理、不要寫文章主題、不要加前言。譯文只放在 body 裡，reply 只寫一句話說明（例如：已把〈文章名稱〉的完整翻譯做成 PDF，請確認），不要在 reply 裡重複譯文。標題用文章名稱加「翻譯」，不要寫「重點整理」。譯文後面可以加一個單字區（見單字格式）。";

const ARTIFACT_NOTE_MODE_RULE =
  "筆記模式：body 只放本次對話已確認的重點，不可杜撰；每句話都要寫完整，不可中途截斷。";

const ARTIFACT_ONE_TOPIC_RULE =
  "一次只做一篇文章或一個主題，不要把兩個不同主題併成一篇：只做學生最新一句話指明的那一篇文章或主題；如果對話裡有兩篇不同文章而學生沒有指明是哪一篇，先在 reply 問清楚是哪一篇，不要直接做成檔案。";

const ARTIFACT_VOCAB_RULE =
  "單字格式：單字一律寫成「· word：中文意思（例句：出處原文句子）」，每個單字都要有出處例句；找不到出處例句的單字就不要列，不要只寫單字加中文意思。";

const ARTIFACT_NUMBER_RULE =
  "數字標準要註明適用對象（例如男性、女性、青少年），不知道就寫「待補」，不要編造。";

const ARTIFACT_HIGHLIGHTER_RULE =
  "學生明確要求螢光筆畫記：把重點單字、片語和重點用 ==...== 包起來（每處只包一個詞或短語），這些標記在 PDF 會真的畫成螢光底。不要用粗體 ** 來標示（粗體在 PDF 不會變色）。「重點標示規則（粗體最多 2 個、必要時才用）」只管聊天回覆，不管產物內文；學生明確要求畫記時，該標的都要標，不要只標 2 個。";

const ARTIFACT_NO_HIGHLIGHTER_RULE =
  "學生沒有明確要求螢光筆時，產物內文不要加 ==...== 螢光標記。";

/** 依學生最新一句話，產生本次產物內文的規則文字（取代寫死的產物規則段落）。 */
export function artifactBodyRules(userText: string): string {
  const text = userText ?? "";
  const parts = [
    "產物規則：當學生要求把本次內容做成 PDF、手寫風格圖片、手繪重點或心智圖時，先在 reply 說明你要做的內容，再提出 create_artifact action 等待確認。payload 必須是 {kind:'pdf'|'handwritten_note'|'mind_map',title,body}。",
    ARTIFACT_KIND_RULES,
    isTranslationArtifactRequest(text) ? ARTIFACT_TRANSLATION_MODE_RULE : ARTIFACT_NOTE_MODE_RULE,
    ARTIFACT_ONE_TOPIC_RULE,
    ARTIFACT_VOCAB_RULE,
    ARTIFACT_NUMBER_RULE,
    isHighlighterRequest(text) ? ARTIFACT_HIGHLIGHTER_RULE : ARTIFACT_NO_HIGHLIGHTER_RULE,
  ];
  return parts.join("");
}
