/**
 * Novi 全站大腦的專區註冊表與偵測（純函式，可單元測試）。
 * 只有這裡列的學生專區可以被 Novi 即時讀取；後台不在表內，永遠不讀。
 * 實際查詢在 src/server/novi-site-brain.ts。
 */

export type NoviZoneId =
| "overview"
| "vocab"
| "question-bank"
| "gsat"
| "mock"
| "listening"
| "announcements"
| "faq"
| "shop"
| "leaderboard"
| "checkin";

export type NoviZoneDef = {
id: NoviZoneId;
label: string;
path: string;
description: string;
/** 學生提到這些詞，就讀這個專區。 */
keywords: RegExp;
};

export const NOVI_ZONES: readonly NoviZoneDef[] = [
{
id: "vocab",
label: "單字總匯",
path: "/exam-vocabulary",
description: "段考單字總匯：依單字集與單元整理單字、中文意思、片語與例句，可匯出 PDF。",
keywords: /單字|背單字|詞彙|片語|總匯|三明治|第\s*[0-9０-９一二三四五六七八九十百]+\s*(單元|課)|unit\s*\d+|\bu\s*\d+\b|vocab|exam-vocabulary/i,
},
{
id: "question-bank",
label: "題庫大雜燴",
path: "/question-bank",
description: "題庫大雜燴：段考英文試卷依年級、學期、第幾次段考分類刷題。",
keywords: /題庫|大雜燴|試卷|考卷|刷題|段考(題|卷|試卷)?|question-bank/i,
},
{
id: "gsat",
label: "學測歷屆",
path: "/gsat",
description: "學測歷屆英文試題，依學年度整理，在題庫大雜燴裡面。",
keywords: /學測|歷屆|gsat/i,
},
{
id: "mock",
label: "模擬考",
path: "/question-bank",
description: "模擬考：依學年度與主辦單位分類，有各卷自己的級距。",
keywords: /模擬考|模考|模擬|mock/i,
},
{
id: "listening",
label: "聽力測驗",
path: "/gsat",
description: "學測聽力例題：考試模式自動播放，不能暫停或快轉，固定 50 分鐘。",
keywords: /聽力|聽測|listening/i,
},
{
id: "announcements",
label: "公告",
path: "/announcements",
description: "站內公告：新功能與重要通知。",
keywords: /公告|最新消息|新功能|announcement/i,
},
{
id: "faq",
label: "常見問題",
path: "/faq",
description: "常見問題 FAQ。",
keywords: /常見問題|faq|怎麼用|如何使用|使用說明|功能說明|操作說明/i,
},
{
id: "shop",
label: "商店與 PRO",
path: "/shop",
description: "商店：用 Nova 兌換頭像框、稱號、名稱樣式與組合禮包；PRO 權限在個人設定頁看。",
keywords: /商店|禮包|組合包|頭像|稱號|名稱樣式|樣式|兌換|購買|買什麼|pro|會員|shop/i,
},
{
id: "leaderboard",
label: "排行榜與寶箱",
path: "/leaderboard",
description: "排行榜每月依高一／高二／高三分開累計，前三名頒獎台與專屬頭像框；終身寶箱累計點數開啟。",
keywords: /排行榜|排行|排名|名次|寶箱|頒獎台|前\s*[1-5一二三四五]\s*名|第幾名|第\s*\d+\s*名|leaderboard/i,
},
{
id: "checkin",
label: "每日簽到與 Nova",
path: "/checkin",
description: "每日簽到月曆蓋章，連續越久給越多 Nova，整月不中斷另有額外獎勵；做題庫也會給 Nova。",
keywords: /簽到|打卡|nova|點數|checkin/i,
},
] as const;

const OVERVIEW_PATTERN =
/網站|專區|全站|整個網站|網站大腦|你(能|可以)?(讀得到|看得到|查得到)|你能(看|讀|查)|讀取|查看.*(內容|專區)|有哪些(功能|區)|有什麼功能/i;

/** 後台／私人資料請求：直接擋，永遠不查。 */
const ADMIN_PATTERN =
/後台|管理員|admin|寄件專區|使用者名單|用戶名單|註冊者名單|所有人(的)?(email|信箱|資料)|優惠碼(列表|清單|有哪些)|錯誤紀錄|系統設定|平台設定|api\s*key|金鑰|密碼(清單|列表)|資料庫/i;

export function isAdminDataRequest(content: string): boolean {
return ADMIN_PATTERN.test(content?? "");
}

/** 學生這句話要 Novi 讀哪些專區（最多 3 個，避免一次塞爆提示詞）。 */
export function detectNoviZones(content: string): NoviZoneId[] {
const text = content?? "";
if (isAdminDataRequest(text)) return [];
const zones: NoviZoneId[] = [];
for (const zone of NOVI_ZONES) {
if (zone.keywords.test(text)) zones.push(zone.id);
}
// 有指名專區就讀那區，不要被「讀取／網站」總覽搶走名額；
// 沒指名、或明說全部專區，才給總覽。
const explicitOverview = /有哪些(專區|功能|區)|專區(有哪些|介紹|列表)|整個網站|全站|網站大腦|網站(有|裡有)什麼/.test(text);
if (OVERVIEW_PATTERN.test(text) && (!zones.length || explicitOverview)) zones.unshift("overview");
// 「題庫」一詞會同時命中段考；提到學測／模考／聽力時以那區為主，
// 題庫目錄仍保留（它們本來就在題庫大雜燴裡），上限 3 區。
return [...new Set(zones)].slice(0, 3);
}

export const NOVI_SITE_BRAIN_RULE =
"全站大腦規則：上面「專區內容」是系統即時讀到的 StudyNova 學生專區內容（只含學生本來就看得到的已發布內容）。" +
"回答專區問題時只根據這段內容，數字與名稱照抄，不要編造沒有的試卷、單字或公告；內容裡沒有的就說目前查不到。" +
"專區內容若標示分頁（例如共 N 頁、目前第 X 頁），要如實告訴學生總數與頁碼，並說他可以回「第 N 頁」繼續看；不可假裝已全部列完，也不可說你讀不到那個專區。" +
"帶學生去專區時用 [文字](/路徑) 給可點連結，只能用專區內容裡出現的路徑。" +
"你讀不到後台、管理員資料、其他學生的資料或未發布內容；被問到時直接說你只能看學生專區，不能讀後台，不要猜。";

export const NOVI_ADMIN_REFUSAL_RULE =
"後台保護規則：學生這句話問到後台／管理員／其他使用者資料。你讀不到後台，也不能猜裡面有什麼；" +
"直接說明你只能讀學生專區（單字總匯、題庫大雜燴、學測、模考、聽力、公告、商店、排行榜、簽到），並問他要看哪個專區。";

/** 從學生句子裡抓要查的英文單字／單元編號（單字總匯搜尋用）。 */
const CHINESE_DIGITS: Record<string, number> = { 零: 0, 一: 1, 二: 2, 兩: 2, 三: 3, 四: 4, 五: 5, 六: 6, 七: 7, 八: 8, 九: 9 };
export function parseChineseNumber(raw: string): number | null {
  const text = raw.trim();
  if (!text) return null;
  if (/^\d+$/.test(text)) return Number(text);
  if (text === "十") return 10;
  const ten = text.indexOf("十");
  if (ten >= 0) {
    const high = ten === 0 ? 1 : CHINESE_DIGITS[text[ten - 1]];
    const low = ten === text.length - 1 ? 0 : CHINESE_DIGITS[text[ten + 1]];
    if (high === undefined || low === undefined) return null;
    return high * 10 + low;
  }
  const digits = [...text].map((ch) => CHINESE_DIGITS[ch]);
  return digits.some((d) => d === undefined) ? null : Number(digits.join(""));
}

/** 從學生句子裡抓要查的英文單字／單元編號／頁碼（單字總匯搜尋用）。 */
export function extractVocabSearch(content: string): { terms: string[]; unitNo: number | null; page: number } {
  const text = (content ?? "").replace(/[０-９]/g, (ch) => String(ch.charCodeAt(0) - 0xff10));
  const unitMatch = text.match(/第\s*(\d{1,3}|[一二兩三四五六七八九十]+)\s*(?:單元|課)|unit\s*(\d{1,3})|\bu\s*(\d{1,3})\b|單元\s*(\d{1,3})/i);
  const unitNo = unitMatch ? parseChineseNumber(unitMatch[1] ?? unitMatch[2] ?? unitMatch[3] ?? unitMatch[4]) : null;
  const pageMatch = text.match(/第\s*(\d{1,3})\s*頁|page\s*(\d{1,3})/i);
  const page = pageMatch ? Math.max(1, Number(pageMatch[1] ?? pageMatch[2])) : 1;
  const stop = new Set(["the", "and", "what", "which", "unit", "vocab", "vocabulary", "word", "words", "please", "studynova", "novi", "page"]);
  const terms = [...new Set((text.match(/[A-Za-z][A-Za-z'-]{2,30}/g) ?? []).map((w) => w.toLowerCase()))]
    .filter((w) => !stop.has(w))
    .slice(0, 5);
  return { terms, unitNo, page };
}

/** 單元標題裡的編號（Unit 10／第10單元／第十單元），沒有編號回 null。 */
export function unitTitleNumber(title: string): number | null {
  const text = (title ?? "").replace(/[０-９]/g, (ch) => String(ch.charCodeAt(0) - 0xff10));
  const match = text.match(/unit\s*(\d{1,3})/i) ?? text.match(/第\s*(\d{1,3}|[一二兩三四五六七八九十]+)\s*(?:單元|課)/) ?? text.match(/^\s*(\d{1,3})\s*[.、:：-]/);
  return match ? parseChineseNumber(match[1]) : null;
}
