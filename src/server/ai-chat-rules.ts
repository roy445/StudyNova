/**
 * Novi AI 聊天回覆規則（純函式，可單元測試）。
 *
 * 背景：學生抱怨「叫 AI 翻整篇文章，她就要整片翻給我，不要在那裏扯東扯西」。
 * 2026-12-06 學生又說：產物裡的重點單字、片語和重點本來就該畫螢光筆，不用等他
 * 開口才畫；單字區要有標題；要加文法結構和易混淆提醒；例句一定要是文章裡的
 * 真實句子，絕對不可以寫「待補」；東西生完再一次給檔案，不要給半成品；
 * 要求明確時不要再跳確認框，直接做、顯示進度、給結果；要求不清楚時用文字
 * 問清楚，直到學生說直接生成或不耐煩才直接做。這些規則同時管兩件事：
 * 1) 翻譯請求的偵測與輸出上限（整篇翻譯需要比一般回覆更多的輸出 token）；
 * 2) 寫進系統提示詞的翻譯／產物規則文字。
 */

import { detectNoviOutputIntent } from "@/lib/novi-output-intent";
export { detectNoviOutputIntent, enforceNoviOutputIntent, isFollowUpReference, normalizeArtifactKind, resolveEffectiveUserText } from "@/lib/novi-output-intent";
export type { NoviOutputIntent, NoviOutputIntentKind } from "@/lib/novi-output-intent";

/**
 * 對話連續性規則（Wei 2026-12-16：Novi 必須讀對話上下文、接續話題）。
 * 舊版系統提示詞完全沒提對話紀錄，還寫「要求不清楚就先問清楚」，學生
 * 說「繼續／那個／剛剛的」時模型就反問指什麼、或重新打招呼。這條放
 * 在系統提示詞最前面，明講紀錄是同一場對話、指涉詞一律指最近話題。
 */
export const NOVI_CONTINUITY_RULE =
  "對話連續性規則（最優先）：下面「對話紀錄」是同一場對話由舊到新的完整紀錄，最後一則標「本次訊息」的學生訊息就是你要回覆的。回覆前先讀完整段紀錄，延續同一個主題、文章、單字、題目或產物，不要把每一句當成全新對話。" +
  "學生說「繼續」「接著」「那個」「這個」「剛剛的」「上面那個」「這篇」「那題」「好」「要」「就這樣」「換一個」「再加」「改成」這類接續或指涉的話，一律指紀錄裡最近的主題、內容、你上一則的提議或你上一則問的問題，直接接著做，不要反問「你指什麼」「請提供文章／題目」，也不要重新自我介紹或打招呼。" +
  "學生回「好／要／不要／第幾個」是在回答你上一則的問題或提議，照那個提議執行或調整，不要當成沒頭沒尾的新要求。" +
  "「繼續」是從你上一則停下的地方接著寫：上一則若被截斷就從截斷處續寫，不要重頭來過、不要重複已經講完的內容。" +
  "只有紀錄裡真的有兩個以上同等可能的指涉、選錯會做錯東西時，才用一句話確認是哪一個；學生明確換新主題時才換主題。「要求不清楚先問清楚」的規則不適用於能從對話紀錄判斷的接續句。";

/** 每次送給模型的對話紀錄上限：最近 20 則、總長約 10000 字（舊版 12 則再 slice(-3500)，長文章一貼主題就被切掉）。 */
export const NOVI_HISTORY_MAX_MESSAGES = 20;
export const NOVI_HISTORY_MAX_CHARS = 10000;

export type ConversationHistoryMessage = {
  role: string;
  content: string;
  action?: unknown;
  actionStatus?: string | null;
};

/** 過長訊息保留開頭（主題錨點）＋結尾（最新進度），中間明示省略，不切成無頭殘句。 */
function clipHistoryMiddle(text: string, max: number): string {
  if (text.length <= max) return text;
  const marker = "\n〔此則過長，中間省略〕\n";
  const keep = Math.max(0, max - marker.length);
  const head = Math.ceil(keep * 0.6);
  return `${text.slice(0, head)}${marker}${text.slice(text.length - (keep - head))}`;
}

/**
 * Novi 上一則提出的 action 也要進紀錄：產物的標題／內文只存在 action
 * payload，訊息本身只有「好，我先列出來給你確認」一句。舊版只送
 * role＋content，學生說「那個再加易混淆／換塗鴉風」時模型根本不知道
 * 那個產物裡有什麼。最近一筆 action 給較長內文摘要，舊的只給標題。
 */
function historyActionSummary(message: ConversationHistoryMessage, isLatestAction: boolean): string {
  const action = message.action as { type?: unknown; payload?: Record<string, unknown>; preview?: unknown } | null | undefined;
  if (!action || typeof action.type !== "string" || !action.type) return "";
  const payload = (action.payload ?? {}) as Record<string, unknown>;
  if (action.type === "user_attachments") {
    const count = Array.isArray(payload.contextIds) ? payload.contextIds.length : 0;
    return count ? `〔學生這則訊息附上 ${count} 個檔案，Novi 已在當次查看〕` : "";
  }
  const status =
    message.actionStatus === "applied" ? "已執行" :
    message.actionStatus === "pending" ? "等待學生同意" :
    message.actionStatus === "rejected" ? "學生已拒絕" : "";
  const title = typeof payload.title === "string" ? payload.title : typeof payload.name === "string" ? payload.name : "";
  const kind = typeof payload.kind === "string" ? `（${payload.kind}）` : "";
  const preview = typeof action.preview === "string" && action.preview.trim() ? `預覽：${action.preview.trim().slice(0, 200)}` : "";
  const body = typeof payload.body === "string" ? payload.body : typeof payload.content === "string" ? payload.content : "";
  const bodyExcerpt = body ? `內容：${clipHistoryMiddle(body, isLatestAction ? 1500 : 250)}` : "";
  return [`〔Novi 提出的動作：${action.type}${title ? `「${title}」` : ""}${kind}${status ? `，${status}` : ""}〕`, preview, bodyExcerpt].filter(Boolean).join("\n");
}

/**
 * 組送給模型的對話紀錄區塊。每則用 〔學生〕／〔Novi〕 明確分隔（舊版
 * 只用換行接起來，多行內容分不清誰說的），最後一則標「本次訊息」。
 * 新對話的自我介紹在已有後續對話時不送（占預算又害模型重新打招呼）。
 * 超過總長預算時先縮最舊的訊息、再整則省略最舊的並明示，永遠保留
 * 最近兩則（上一則回覆＋本次訊息），接續句才有東西可接。
 */
export function buildConversationHistoryPart(
  messages: ConversationHistoryMessage[],
  options?: { maxChars?: number; selfIntro?: string },
): string {
  const maxChars = options?.maxChars ?? NOVI_HISTORY_MAX_CHARS;
  let rows = messages.slice(-NOVI_HISTORY_MAX_MESSAGES);
  if (options?.selfIntro && rows.length > 2 && rows[0].role !== "user" && rows[0].content === options.selfIntro) {
    rows = rows.slice(1);
  }
  const latestActionIndex = rows.reduce((found, row, index) => (historyActionSummary(row, false) ? index : found), -1);
  type Entry = { header: string; content: string; summary: string };
  const entries: Entry[] = rows.map((row, index) => {
    const fromEnd = rows.length - 1 - index;
    const contentCap = fromEnd === 0 ? 4000 : fromEnd === 1 ? 4000 : fromEnd <= 3 ? 2000 : 1200;
    const isCurrent = fromEnd === 0;
    return {
      header: row.role === "user" ? (isCurrent ? "〔學生・本次訊息〕" : "〔學生〕") : "〔Novi〕",
      content: clipHistoryMiddle(row.content ?? "", contentCap),
      summary: historyActionSummary(row, index === latestActionIndex),
    };
  });
  const header = "【對話紀錄（同一場對話，由舊到新；最後一則是本次要回覆的學生訊息）】";
  let omittedOlder = false;
  const render = () =>
    [header, ...(omittedOlder ? ["〔更早的對話已省略，以下是最近的紀錄〕"] : []), ...entries.map((e) => [e.header, e.content, e.summary].filter(Boolean).join("\n"))].join("\n");
  while (render().length > maxChars && entries.length > 2) {
    if (entries[0].content.length > 200) {
      entries[0] = { ...entries[0], content: clipHistoryMiddle(entries[0].content, 200), summary: "" };
    } else {
      entries.shift();
      omittedOlder = true;
    }
  }
  if (render().length > maxChars && entries.length === 2) {
    // 本次訊息永遠完整保留；上一則回覆縮到預算內（保留開頭與結尾）。
    const overflow = render().length - maxChars;
    const previous = entries[0];
    const target = Math.max(500, previous.content.length - overflow);
    entries[0] = { ...previous, content: clipHistoryMiddle(previous.content, target) };
  }
  return render();
}

/** 翻譯規則：整篇翻完，不加前言、摘要、解說或分段「未完待續」。 */
export const CHAT_TRANSLATION_RULE =
  "翻譯規則：當學生要求翻譯文章或段落時，直接輸出完整譯文，不要加任何前言、摘要、解說或問候，也不要在譯文前後加「以下是翻譯」「翻譯如下」這類句子；" +
  "譯文必須翻完整篇文章，一句都不能漏，也不要只翻開頭或只翻重點；保持原文的段落與順序，一段對一段；" +
  "不要在譯文中夾雜原文、註解或拼音；不要把譯文拆成「上半部／下半部」或寫「未完待續」；若原文很長，也要一次翻完。";

/** 重點標示規則：粗體只給真正關鍵的短詞，最多 2 個，沒必要就完全不用。只管聊天回覆，不管產物內文（產物內文的重點一律用螢光標記）。 */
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

const DIRECT_GENERATE_PATTERN = /直接生成|直接做|就這樣做|就這樣生|照這樣做|直接幫我|做吧|生成吧|開始做|馬上做/i;
/** 使用者是不是在說「不用再問，直接生成」（通常是 AI 問了澄清問題之後的回答）。 */
export function isDirectGenerateRequest(content: string): boolean {
  return DIRECT_GENERATE_PATTERN.test(content ?? "");
}

const IMPATIENT_PATTERN = /快點|趕快|快一點|隨便|你自己決定|不要再問|不要問了/i;
/** 使用者是不是表現出不耐煩（催促、隨便、叫 AI 自己決定）——這時也該直接生成，不要再追問。 */
export function isImpatientRequest(content: string): boolean {
  return IMPATIENT_PATTERN.test(content ?? "");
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
 *
 * 2026-12-06 改版：螢光筆改成標準配備（翻譯／單字產物一律標示重點，不用等學生
 * 開口）；單字區一定要有 Wordbank 標題；翻譯產物一定要加文法結構和易混淆；
 * 例句絕對不可以寫「待補」（產物任何地方都不准寫「待補」）；東西生完
 * 再一次給檔案；要求明確時直接做、不跳確認框；要求不清楚時用文字問清楚。
 */
const ARTIFACT_KIND_RULES =
  "kind 只能是 pdf／handwritten_note／mind_map／image 四個值之一，風格（塗鴉／手寫／漫畫等）不是 kind、不要塞進 kind；kind 必須跟學生說的格式一致：學生說「圖片」「手寫」「手繪」「做成圖片」時 kind 只能是 handwritten_note，絕對不可以用 pdf；說「心智圖」時 kind 是 mind_map；只有學生明確說「PDF」「檔案」時才用 pdf。系統會先顯示預覽，學生點「同意生成」才執行，點「不要」就不生成。";

const ARTIFACT_TRANSLATION_MODE_RULE =
  "翻譯做成檔案模式（學生明確要求把整篇翻譯做成 PDF／檔案）：body 必須是該篇文章的完整譯文，一段對一段，一句都不能漏；不要寫摘要、不要寫重點整理、不要寫文章主題、不要加前言。譯文只放在 body 裡，reply 只寫「好，我先列出來給你確認，你同意我再生成。」，不要在 reply 裡重複譯文，也不要寫「沒問題」「已經幫妳生成了」「請確認」「囉」這類話。標題用文章名稱加「翻譯」，不要寫「重點整理」。譯文後面一定要加單字區、文法結構和易混淆（見下面規則）。";

const ARTIFACT_NOTE_MODE_RULE =
  "筆記模式：body 只放本次對話已確認的重點，不可杜撰；每句話都要寫完整，不可中途截斷。reply 只寫「好，我先列出來給你確認，你同意我再生成。」，不要寫「沒問題」「已經幫妳生成了」「請確認」「囉」這類話。";

const ARTIFACT_ONE_TOPIC_RULE =
  "一次只做一篇文章或一個主題，不要把兩個不同主題併成一篇：只做學生最新一句話指明的那一篇文章或主題；如果對話裡有兩篇不同文章而學生沒有指明是哪一篇，先在 reply 問清楚是哪一篇，不要直接做成檔案。";

const ARTIFACT_WORDBANK_RULE =
  "單字區格式：單字區前面一定要有一個標題，寫成「## 單字與片語 Wordbank」。單字一律寫成「· word：中文意思（例句：出處原文句子）」，每個單字都要有出處例句；找不到出處例句的單字就不要列，不要只寫單字加中文意思。只列出現在文章裡的單字；如果要補充文章以外的單字，放在「### 補充單字」小節並註明來源，不要混進文章的單字區。";

const ARTIFACT_EXAMPLE_RULE =
  "例句規則：例句一定要是文章裡的真實句子，不可以自己編。絕對不可以用「待補」當例句，也不可以寫「待補，青少年」這類占位文字；例句裡一定要出現這個單字本身。先把翻譯、單字、真實例句、文法、螢光標記全部生完，再一次提出檔案；不要先給半成品，也不要在 reply 說「先給你一部分」。";

const ARTIFACT_GRAMMAR_RULE =
  "文法結構：翻譯做成檔案時，譯文後面一定要加「## 文法結構」：從文章裡挑 2 到 4 個重點文法，每個寫一句話說明，再加一個文章裡的例句。";

const ARTIFACT_CONFUSED_RULE =
  "易混淆：單字區後面一定要加「## 易混淆」：列出文章裡容易混淆的單字或片語，每組寫一句話說清楚差在哪裡（例如 affect 是動詞「影響」，effect 是名詞「效果」）。";

const ARTIFACT_NUMBER_RULE =
  "數字標準規則：原文有寫適用對象（例如男性、女性、青少年、年齡層）就一定要註明；原文沒寫適用對象時，不要把數字當成通用標準列出來，可以寫成「文章提到……」並帶原文脈絡，或直接不要列這個數字。絕對不可以寫「待補」，也不可以編造適用對象或數字標準。";

const ARTIFACT_HIGHLIGHTER_RULE =
  "螢光筆畫記是標準配備：產物裡的重點單字、片語和重點，一律用 ==...== 包起來（每處只包一個詞或短語），這些標記在 PDF 會真的畫成螢光底，不用等學生開口要求才標。不要用粗體 ** 來標示（粗體在 PDF 不會變色）。「重點標示規則（粗體最多 2 個、必要時才用）」只管聊天回覆，不管產物內文；產物內文該標的都要標，不要只標 2 個。";

const ARTIFACT_NO_CONFIRM_RULE =
  "先同意才生成（Wei 2026-12-15）：學生明確要求圖片／PDF／心智圖／手寫重點時才提出 create_artifact，系統先顯示預覽，學生點「同意生成」才做、點「不要」就不做；沒明確要求產物或說不要了，絕對不要提出 create_artifact。學生用接續句同意你上一則的產物提議（回「好／要」），或說「那個再加…／換…風／照剛剛的再做」時，視為明確要求產物，照對話紀錄裡那個產物的內容與格式提出新的 create_artifact 預覽，不要反問是哪個。學生說幾個單字就只放幾個、說幾張圖就只給幾張，沒說張數預設 1 張，不要自己加區拆成多張。內容太多、一張會太擠時也不要自己拆：系統會先徵求學生同意分成比較多張，或維持原本張數用長圖排版完整放完；body 要完整，不要為了塞進一張刪內容。reply 只寫「好，我先列出來給你確認，你同意我再生成。」";

const ARTIFACT_QUALITY_RULE =
  "品質規則：產物不要放貼圖，也不要寫任何貼圖標記；版面保持乾淨，段落分明、行距舒服，重點才用螢光標記，字體跟網站一致，不要花俏裝飾。";

const ARTIFACT_CLARIFY_RULE =
  "要求不清楚時先問清楚：當不知道要翻哪篇文章、要做成什麼格式、要哪些單字、要不要加什麼，而且對話紀錄裡也判斷不出來時，不要提出 action，先用文字問清楚（一次問最關鍵的一兩個問題就好，不要跳出確認框）。能從對話紀錄判斷的接續句（繼續／那個／剛剛的／好）不算不清楚，直接照紀錄接著做。可以繼續追問，直到學生說「直接生成」「就這樣做」「隨便」「快點」「你自己決定」這類明確要你直接做的話，或表現出不耐煩，才提出預覽等同意。不要為了問而問，也不要因為怕浪費次數而不敢問——問清楚再做，才不會浪費生成次數。建立筆記時如果需要確認，也只用文字問，不要跳出確認框。";


const ARTIFACT_IMAGE_ONLY_RULE =
  "圖片-only 規則（學生只說生成圖片）：reply 只寫「好，我先列出來給你確認，你同意我再生成。」一句話，絕對不要在 reply 裡重複重點、翻譯摘要、單字表或任何長文字；內容全部只放進 create_artifact 的 body，系統只會顯示圖片。";

const ARTIFACT_IMAGE_ZONE_RULE =
  "分大區圖片規則：body 必須分成大區，每區用標題分開，順序固定為「## WordBank 單字區」「## Phrase Vault 片語寶庫」「## Grammar Lab 文法區」「## 易混淆提醒」。單字區只放單一單字，多詞片語一律放 Phrase Vault，不要混在一起；文法區放文法結構與句型；每區標題底下才是詳細條目。文章做成圖片時只放重點單字、片語、文法和相關的易混淆，不要放全文翻譯、長摘要、翻譯摘要或數字標準，除非學生明確要求摘要、翻譯或標準。條目要精簡但完整，寧可少而清楚，不要塞滿小字。";

const ARTIFACT_TEXT_ONLY_RULE =
  "文字-only 規則（學生只要文字）：不要提出 create_artifact，不要做圖片或檔案，直接用文字回答。";

const ARTIFACT_BOTH_RULE =
  "圖片＋文字規則（學生兩個都要）：reply 只放精簡文字重點，不要把圖片 body 整份複製到 reply；圖片內容放 create_artifact body 並遵守分大區規則。";

const ARTIFACT_UNSPECIFIED_ARTICLE_RULE =
  "未指定格式的文章分析規則：先用精簡文字給重點單字、片語、文法，不要自動做圖片或檔案，也不要同時倒出完整文字版和圖片版；最後問一句「需要我把重點做成分區圖片嗎？」。";

/** 依學生最新一句話，產生本次產物內文的規則文字（取代寫死的產物規則段落）。 */
export function artifactBodyRules(userText: string): string {
  const text = userText ?? "";
  const intent = detectNoviOutputIntent(text);
  const parts = [
    "產物規則：當學生要求把本次內容做成 PDF、手寫風格圖片、手繪重點或心智圖時，先確認要求夠不夠清楚，再決定要直接做還是先問清楚。先判斷學生要的輸出格式並照做，不要自己加碼：只要圖片就只給圖片，只要文字就只給文字，兩個都要才兩個都給。",
    intent.kind === "image_only" ? ARTIFACT_IMAGE_ONLY_RULE : "",
    intent.wantsImage ? ARTIFACT_IMAGE_ZONE_RULE : "",
    intent.kind === "text_only" ? ARTIFACT_TEXT_ONLY_RULE : "",
    intent.kind === "image_and_text" ? ARTIFACT_BOTH_RULE : "",
    intent.kind === "unspecified" && intent.articleAnalysis ? ARTIFACT_UNSPECIFIED_ARTICLE_RULE : "",
    ARTIFACT_KIND_RULES,
    isTranslationArtifactRequest(text) ? ARTIFACT_TRANSLATION_MODE_RULE : ARTIFACT_NOTE_MODE_RULE,
    ARTIFACT_ONE_TOPIC_RULE,
    ARTIFACT_WORDBANK_RULE,
    ARTIFACT_EXAMPLE_RULE,
    ARTIFACT_GRAMMAR_RULE,
    ARTIFACT_CONFUSED_RULE,
    ARTIFACT_NUMBER_RULE,
    ARTIFACT_HIGHLIGHTER_RULE,
    ARTIFACT_NO_CONFIRM_RULE,
    ARTIFACT_CLARIFY_RULE,
    ARTIFACT_QUALITY_RULE,
  ];
  return parts.filter(Boolean).join("");
}

/**
 * 浮動 Novi 聊天室的「目前頁面」上下文（Wei 2026-12-13 13:14：點右下角
 * 直接開始對話，Novi 要看得到使用者正在看的頁面、幫他操作）。
 *
 * 頁面文字由客戶端在送出訊息時現抓現傳，只用在那一次回覆，不存進
 * 對話紀錄、不寫進記憶、不進資料庫。伺服器只在對話授權了 "page"
 * 時才使用它（pageContextPart 守門），沒授權時連傳來的文字也直接丟掉。
 */
export const PAGE_CONTEXT_MAX_CHARS = 5000;

/** Novi 可以在回覆裡建議的站內路徑（只列真實存在的頁面，絕對不要編網址）。 */
export const PAGE_NAV_LINKS = [
  { path: "/dashboard", label: "首頁" },
  { path: "/question-bank", label: "題庫大雜燴" },
  { path: "/exam-vocabulary", label: "單字總匯三明治" },
  { path: "/study-plan", label: "讀書計畫" },
  { path: "/grades", label: "成績" },
  { path: "/materials", label: "教材" },
  { path: "/profile", label: "個人設定" },
  { path: "/ai", label: "Novi AI 聊天室" },
  { path: "/gsat", label: "學測歷屆與聽力" },
  { path: "/announcements", label: "公告" },
  { path: "/leaderboard", label: "排行榜" },
  { path: "/checkin", label: "每日簽到" },
  { path: "/shop", label: "商店" },
  { path: "/faq", label: "常見問題" },
] as const;

export type PageContextInput = { url: string; title: string; text: string };

/** 只有在對話授權了 "page" 且客戶端真的傳來頁面文字時，才把本頁放進提示詞。 */
export function pageContextPart(allowContext: string[], page: PageContextInput | undefined): string | null {
  if (!allowContext.includes("page") || !page) return null;
  // 後台永遠不讀（Wei 2026-12-15）：就算客戶端傳來 /admin 的文字也直接丟掉。
  const pathname = (page.url ?? "").split(/[?#]/)[0];
  if (pathname === "/admin" || pathname.startsWith("/admin/") || pathname === "/admin-access" || pathname.startsWith("/admin-access/")) return null;
  const text = (page.text ?? "").trim();
  if (!text) return null;
  const title = (page.title ?? "").trim();
  const url = (page.url ?? "").trim();
  return `【目前頁面】${title ? `「${title}」` : ""}${url ? `（${url}）` : ""}
${text.slice(0, PAGE_CONTEXT_MAX_CHARS)}`;
}

/** 有本頁內容時的系統提示詞：只講頁面上有的東西，帶路用站內連結，不替學生操作。 */
export const PAGE_CONTEXT_RULE =
  "本頁內容規則：上面「目前頁面」是學生現在正在看的頁面的文字（已授權）。" +
  "回答和頁面有關的問題時，只根據這段文字回答，不要編造頁面上沒有的按鈕、題目或內容；" +
  "不知道就直接說不知道，不要猜。幫學生操作時，用白話告訴他要點哪裡、按什麼（例如：點右上角的「開始測驗」）；" +
  "需要帶他去另一個頁面時，用 [文字](/路徑) 的格式給可點的站內連結，只能用下面這些真實路徑，不要自己編網址：" +
  PAGE_NAV_LINKS.map((link) => `${link.label} ${link.path}`).join("、") +
  "。你不能代替學生點按鈕、送出表單或做任何操作，只能告訴他怎麼做、給他連結讓他自己點。";

/** 還沒授權本頁時的系統提示詞：請學生授權，不要猜頁面上有什麼。 */
export const PAGE_CONTEXT_OFF_HINT =
  "本頁內容未授權：學生還沒讓 Novi 看這個頁面，所以你看不到頁面上的文字。" +
  "如果學生問起這個頁面上的東西，先請他按聊天室裡的「讓 Novi 看本頁」授權，不要猜頁面上有什麼。";
