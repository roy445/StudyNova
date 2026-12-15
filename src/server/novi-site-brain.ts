/**
* Novi 全站大腦（Wei 2026-12-15：「讓 Novi 像整個網站大腦，我如果要叫他
* 讀取某個專區的內容要可以，不能讀取後台」）。
*
* 設計：白名單專區註冊表。學生在聊天裡提到某個專區（例如「單字總匯」、
* 「題庫大雜燴」「公告」），伺服器就即時去讀那個專區「學生本來就看得到」
* 的內容，整理成一段文字放進這一次回覆的提示詞。只讀、即時、不存檔。
*
* 安全邊界（硬規則，不靠模型自律）：
* 1. 只能讀下面註冊表列的專區；後台（/admin）、管理員資料、寄件專區、
* 使用者名單／Email、優惠碼、錯誤紀錄、設定值一律不在表內，問了也
* 只會得到「不能讀後台」的指示，永遠不會去查。
* 2. 每個專區只查學生可見的列：已發布（published）、啟用中、在開放
* 時間窗內；公告只給 audience=all（PRO 學生多給 audience=pro），
* 指定對象的公告不給。
* 3. 考試公平：試卷只給目錄（名稱／年級／學年度／主辦單位），不給題目
* 與答案；聽力只給目錄，不給逐字稿與音檔網址。
* 4. 個人資料不在這裡：自己的成績／錯題／計畫仍走既有的授權 context，
* 這裡只讀全站公開給學生的內容，所以不需要額外同意。
*/

import { and, asc, count, desc, eq, gt, ilike, inArray, isNull, lte, or} from "drizzle-orm";
import { db} from "@/db";
import {
announcements,
examHubs,
examVocabularyItems,
examVocabularySets,
examVocabularyUnits,
faqEntries,
} from "@/db/schema";
import { listeningSets} from "./listening";
import { SHOP_BUNDLES, bundleItem} from "@/lib/shop-bundles";
import { NAME_STYLE_COSMETICS, TITLE_COSMETICS } from "@/lib/cosmetics";
import { detectNoviZones, extractVocabSearch, unitTitleNumber, NOVI_ZONES, type NoviZoneId } from "@/lib/novi-zones";
export { detectNoviZones, extractVocabSearch, isAdminDataRequest, NOVI_ADMIN_REFUSAL_RULE, NOVI_SITE_BRAIN_RULE, NOVI_ZONES, type NoviZoneId } from "@/lib/novi-zones";

const MAX_PART_CHARS = 24000;
const VOCAB_PAGE_SIZE = 80;

function clip(text: string, max: number): string {
const clean = (text?? "").replace(/\s+/g, " ").trim();
return clean.length <= max? clean: `${clean.slice(0, max)}…`;
}

function overviewPart(): string {
const lines = NOVI_ZONES.map((zone) => `- ${zone.label}（${zone.path}）：${zone.description}`);
return `「網站專區總覽」StudyNova 是高中英文題庫，專區如下：\n${lines.join("\n")}`;
}

async function vocabPart(content: string): Promise<string> {
const sets = await db
.select()
.from(examVocabularySets)
.where(and(eq(examVocabularySets.enabled, true), eq(examVocabularySets.published, true)))
.orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularySets.createdAt))
.limit(30);
if (!sets.length) return "「單字總匯」（/exam-vocabulary）目前沒有已發布的單字集。";
const setIds = sets.map((s) => s.id);
const [units, itemCounts] = await Promise.all([
db
.select()
.from(examVocabularyUnits)
.where(and(inArray(examVocabularyUnits.setId, setIds), eq(examVocabularyUnits.enabled, true)))
.orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt)),
db
.select({ setId: examVocabularyItems.setId, unitId: examVocabularyItems.unitId, n: count()})
.from(examVocabularyItems)
.where(inArray(examVocabularyItems.setId, setIds))
.groupBy(examVocabularyItems.setId, examVocabularyItems.unitId),
]);
const countBySet = new Map<string, number>();
const countByUnit = new Map<string, number>();
for (const r of itemCounts) {
countBySet.set(r.setId, (countBySet.get(r.setId) ?? 0) + Number(r.n));
countByUnit.set(r.unitId, Number(r.n));
}
// 整區目錄：每個單字集、每個單元與字數都列（不截斷單元清單）。
const lines = sets.map((set) => {
const setUnits = units.filter((u) => u.setId === set.id);
const unitText = setUnits.length
? `單元（共 ${setUnits.length} 個）：${setUnits.map((u) => `${u.title}（${countByUnit.get(u.id) ?? 0} 字）`).join("、")}`
: "尚無單元";
return `- 「${set.title}」${set.examLabel? `（${set.examLabel}）`: ""}：共 ${countBySet.get(set.id)?? 0} 字。${unitText}`;
});
let part = `「單字總匯」（/exam-vocabulary）已發布單字集：\n${lines.join("\n")}`;

const { terms, unitNo, page} = extractVocabSearch(content);
if (unitNo !== null) {
// 指定單元：用標題編號精確對（Unit 10／第10單元），標題沒編號才用
// 該單字集裡的順序位置。舊版 ilike "%10%" 會誤中 Unit 100、
// sortOrder 又不一定等於單元編號，所以 Novi 才說讀不到 unit10。
const matched = units.filter((u) => {
if (unitTitleNumber(u.title) === unitNo) return true;
if (unitTitleNumber(u.title) !== null) return false;
const siblings = units.filter((x) => x.setId === u.setId);
return siblings.indexOf(u) + 1 === unitNo;
});
if (!matched.length) {
part += `\n單字總匯裡找不到第 ${unitNo} 單元（上面是全部已發布單元清單，請照清單回答，不要說讀不到單字總匯）。`;
return part;
}
const rows = await db
.select({
word: examVocabularyItems.word,
meaning: examVocabularyItems.meaning,
partOfSpeech: examVocabularyItems.partOfSpeech,
phrase: examVocabularyItems.phrase,
example: examVocabularyItems.example,
setTitle: examVocabularySets.title,
unitTitle: examVocabularyUnits.title,
})
.from(examVocabularyItems)
.innerJoin(examVocabularySets, eq(examVocabularyItems.setId, examVocabularySets.id))
.innerJoin(examVocabularyUnits, eq(examVocabularyItems.unitId, examVocabularyUnits.id))
.where(and(
eq(examVocabularySets.enabled, true),
eq(examVocabularySets.published, true),
eq(examVocabularyUnits.enabled, true),
inArray(examVocabularyUnits.id, matched.map((u) => u.id)),
terms.length ? or(...terms.flatMap((term) => [ilike(examVocabularyItems.word, `%${term}%`), ilike(examVocabularyItems.meaning, `%${term}%`)])) : undefined,
))
.orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularyUnits.sortOrder), asc(examVocabularyItems.sortOrder), asc(examVocabularyItems.word));
// 完整讀取該單元全部單字；真的太多才分頁，並明示總數／頁碼／下一頁說法。
const totalPages = Math.max(1, Math.ceil(rows.length / VOCAB_PAGE_SIZE));
const safePage = Math.min(page, totalPages);
const pageRows = rows.slice((safePage - 1) * VOCAB_PAGE_SIZE, safePage * VOCAB_PAGE_SIZE);
part += `\n第 ${unitNo} 單元完整內容（${matched.map((u) => `${sets.find((x) => x.id === u.setId)?.title ?? ""}／${u.title}`).join("、")}）：共 ${rows.length} 個單字${totalPages > 1 ? `，分 ${totalPages} 頁，目前第 ${safePage} 頁，學生回「第 ${Math.min(safePage + 1, totalPages)} 頁」可繼續看` : "，以下全部列出"}：\n${pageRows
.map((r) => `- ${r.word}${r.partOfSpeech? ` (${r.partOfSpeech})`: ""}：${clip(r.meaning, 100)}${r.phrase? `；片語 ${clip(r.phrase, 80)}`: ""}${r.example? `；例句 ${clip(r.example, 140)}`: ""}（${r.setTitle}／${r.unitTitle}）`)
.join("\n")}`;
return part;
}
if (terms.length) {
const conditions = terms.flatMap((term) => [
ilike(examVocabularyItems.word, `%${term}%`),
ilike(examVocabularyItems.meaning, `%${term}%`),
]);
const rows = await db
.select({
word: examVocabularyItems.word,
meaning: examVocabularyItems.meaning,
partOfSpeech: examVocabularyItems.partOfSpeech,
phrase: examVocabularyItems.phrase,
example: examVocabularyItems.example,
setTitle: examVocabularySets.title,
unitTitle: examVocabularyUnits.title,
})
.from(examVocabularyItems)
.innerJoin(examVocabularySets, eq(examVocabularyItems.setId, examVocabularySets.id))
.innerJoin(examVocabularyUnits, eq(examVocabularyItems.unitId, examVocabularyUnits.id))
.where(and(
eq(examVocabularySets.enabled, true),
eq(examVocabularySets.published, true),
eq(examVocabularyUnits.enabled, true),
or(...conditions),
))
.orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyItems.sortOrder))
.limit(80);
part += rows.length
? `\n查到的單字（${rows.length} 個${rows.length === 80 ? "，只列前 80 個，請學生縮小範圍或指名單元" : ""}）：\n${rows
.map((r) => `- ${r.word}${r.partOfSpeech? ` (${r.partOfSpeech})`: ""}：${clip(r.meaning, 80)}${r.phrase? `；片語 ${clip(r.phrase, 60)}`: ""}${r.example? `；例句 ${clip(r.example, 120)}`: ""}（${r.setTitle}／${r.unitTitle}）`)
.join("\n")}`
: "\n查不到符合的單字（只查已發布單字集）。";
}
return part;
}

type HubScope = { kind?: string; subject?: string; year?: number; organizer?: string; semester?: string};

async function hubsPart(kind: "paper" | "gsat" | "mock"): Promise<string> {
const now = new Date();
const rows = await db
.select()
.from(examHubs)
.where(
and(
eq(examHubs.status, "published"),
or(isNull(examHubs.openAt), lte(examHubs.openAt, now)),
or(isNull(examHubs.closeAt), gt(examHubs.closeAt, now)),
),
)
.orderBy(asc(examHubs.grade), asc(examHubs.createdAt))
.limit(200);
const scoped = rows.map((row) => ({ row, scope: (row.formalScope?? {}) as HubScope}));
if (kind === "gsat") {
const gsat = scoped.filter(({ scope}) => scope.kind === "gsat");
return gsat.length
? `「學測歷屆」（/gsat，在題庫大雜燴裡）已發布 ${gsat.length} 份：\n${gsat.map(({ row}) => `- ${row.name}`).join("\n")}\n（學測沒有級距，不要編造。）`
: "「學測歷屆」（/gsat）目前沒有已發布的學測歷屆試卷。";
}
if (kind === "mock") {
const mock = scoped.filter(({ scope}) => scope.kind === "mock");
return mock.length
? `「模擬考」（/question-bank 模擬考區）已發布 ${mock.length} 份：\n${mock
.map(({ row, scope}) => `- ${row.name}${scope.year? `（${scope.year} 學年度`: "（"}${scope.organizer? `・${scope.organizer}`: ""}）`)
.join("\n")}`
: "「模擬考」（/question-bank）目前沒有已發布的模擬考。";
}
const papers = scoped.filter(({ scope}) => scope.kind!== "gsat" && scope.kind!== "mock" && (scope.subject?? "").trim() === "英文");
return papers.length
? `「題庫大雜燴」（/question-bank）已發布段考英文試卷 ${papers.length} 份（只給目錄，不給題目與答案）：\n${papers
.map(({ row}) => `- ${row.name}（高${["一", "二", "三"][row.grade - 1]?? row.grade}・${row.examNumber}）`)
.join("\n")}`
: "「題庫大雜燴」（/question-bank）目前沒有已發布的段考英文試卷。";
}

async function listeningPart(): Promise<string> {
const rows = await db
.select({ title: listeningSets.title, sortOrder: listeningSets.sortOrder, difficulty: listeningSets.difficulty})
.from(listeningSets)
.where(eq(listeningSets.zone, "gsat"))
.orderBy(asc(listeningSets.sortOrder))
.limit(30);
return rows.length
? `「聽力測驗」（/gsat 聽力區）學測聽力例題 ${rows.length} 回：\n${rows.map((r) => `- ${r.title}`).join("\n")}\n（考試模式自動播放、不能暫停快轉、固定 50 分鐘；不提供逐字稿與音檔。）`
: "「聽力測驗」目前沒有學測聽力例題。";
}

async function announcementsPart(isPro: boolean): Promise<string> {
const now = new Date();
const rows = await db
.select()
.from(announcements)
.where(
and(
eq(announcements.status, "published"),
lte(announcements.startsAt, now),
or(isNull(announcements.endsAt), gt(announcements.endsAt, now)),
inArray(announcements.audience, isPro? ["all", "pro"]: ["all"]),
),
)
.orderBy(desc(announcements.pinned), desc(announcements.startsAt))
.limit(30);
return rows.length
? `「公告」（/announcements）進行中公告 ${rows.length} 則${rows.length === 30 ? "（只列最新 30 則）" : ""}：\n${rows
.map((r) => `- ${r.pinned? "": ""}${r.title}：${clip(r.body, 220)}`)
.join("\n")}`
: "「公告」（/announcements）目前沒有進行中的公告。";
}

async function faqPart(content: string): Promise<string> {
const keyword = (content.match(/[\u4e00-\u9fff]{2,8}/g)?? []).find((w) =>!/常見問題|怎麼用|如何使用|請問|可以/.test(w));
const rows = await db
.select()
.from(faqEntries)
.where(
and(
eq(faqEntries.published, true),
keyword? or(ilike(faqEntries.question, `%${keyword}%`), ilike(faqEntries.answer, `%${keyword}%`)): undefined,
),
)
.orderBy(asc(faqEntries.sortOrder))
.limit(40);
const fallback = rows.length
? rows
: await db.select().from(faqEntries).where(eq(faqEntries.published, true)).orderBy(asc(faqEntries.sortOrder)).limit(40);
return fallback.length
? `「常見問題」（/faq）\n${fallback.map((r) => `- Q：${r.question}\n A：${clip(r.answer, 240)}`).join("\n")}`
: "「常見問題」（/faq）目前沒有已發布的 FAQ。";
}

function shopPart(): string {
const bundles = SHOP_BUNDLES.map((bundle) => {
const items = bundle.items.map((ref) => bundleItem(ref)?.name?? ref.code).join("＋");
return `- ${bundle.name}：${bundle.description}（含 ${items}）`;
});
const titles = TITLE_COSMETICS.map((t) => `${t.name} ${t.priceNova} Nova`).join("、");
const styles = NAME_STYLE_COSMETICS.map((t) => `${t.name} ${t.priceNova} Nova`).join("、");
return `「商店與 PRO」（/shop）組合禮包：\n${bundles.join("\n")}\n稱號：${titles}\n名稱樣式：${styles}\nPRO 權限清單在個人設定「PRO 權限」頁（/profile），取得 PRO 時會顯示得到的權利。`;
}

function staticZonePart(id: NoviZoneId): string {
const zone = NOVI_ZONES.find((z) => z.id === id);
return zone? `「${zone.label}」（${zone.path}）${zone.description}`: "";
}

async function loadZone(id: NoviZoneId, content: string, isPro: boolean): Promise<string> {
switch (id) {
case "overview":
return overviewPart();
case "vocab":
return vocabPart(content);
case "question-bank":
return hubsPart("paper");
case "gsat":
return hubsPart("gsat");
case "mock":
return hubsPart("mock");
case "listening":
return listeningPart();
case "announcements":
return announcementsPart(isPro);
case "faq":
return faqPart(content);
case "shop":
return shopPart();
default:
return staticZonePart(id);
}
}

/**
* 依學生訊息即時讀專區內容。沒提到專區回 null（一般聊天不查 DB、不拖慢）。
* 單一專區查詢失敗（例如表還沒建）只略過那區，不讓整個聊天壞掉。
*/
export async function noviSiteBrainPart(
content: string,
options: { isPro?: boolean} = {},
): Promise<{ part: string; zones: NoviZoneId[]} | null> {
const zones = detectNoviZones(content);
if (!zones.length) return null;
const parts = await Promise.all(
zones.map(async (id) => {
try {
return await loadZone(id, content, options.isPro?? false);
} catch (error) {
console.error(`[novi-site-brain] zone ${id} load failed`, error);
return staticZonePart(id);
}
}),
);
let part = parts.filter(Boolean).join("\n\n");
if (part.length > MAX_PART_CHARS) {
part = `${part.slice(0, MAX_PART_CHARS)}\n（專區內容很長，以上是前段；請如實告訴學生還有更多，並請他指名單元／試卷／公告標題，或回「第 2 頁」分段看，不要假裝已全部列完，也不要說讀不到。）`;
}
return part? { part: `\n${part}`, zones}: null;
}

/** 學生要某單元「全部單字」做成圖片/PDF 時，伺服器直接抓全部單字組 body，
 * 不經模型列字（模型會截斷、叫學生說繼續、還可能漏字或編字）。 */
export async function buildUnitVocabArtifact(content: string): Promise<{ unitNo: number; title: string; body: string; count: number } | null> {
  const { unitNo } = extractVocabSearch(content);
  if (unitNo === null) return null;
  const sets = await db.select().from(examVocabularySets)
    .where(and(eq(examVocabularySets.enabled, true), eq(examVocabularySets.published, true)))
    .orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularySets.createdAt)).limit(30);
  if (!sets.length) return null;
  const units = await db.select().from(examVocabularyUnits)
    .where(and(inArray(examVocabularyUnits.setId, sets.map((s) => s.id)), eq(examVocabularyUnits.enabled, true)))
    .orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt));
  const matched = units.filter((u) => {
    if (unitTitleNumber(u.title) === unitNo) return true;
    if (unitTitleNumber(u.title) !== null) return false;
    const siblings = units.filter((x) => x.setId === u.setId);
    return siblings.indexOf(u) + 1 === unitNo;
  });
  if (!matched.length) return null;
  const rows = await db.select({
    word: examVocabularyItems.word, meaning: examVocabularyItems.meaning,
    partOfSpeech: examVocabularyItems.partOfSpeech, phonetic: examVocabularyItems.phonetic,
    phrase: examVocabularyItems.phrase, phraseMeaning: examVocabularyItems.phraseMeaning,
    example: examVocabularyItems.example, exampleZh: examVocabularyItems.exampleZh,
    metadata: examVocabularyItems.metadata,
    setTitle: examVocabularySets.title, unitTitle: examVocabularyUnits.title,
  }).from(examVocabularyItems)
    .innerJoin(examVocabularySets, eq(examVocabularyItems.setId, examVocabularySets.id))
    .innerJoin(examVocabularyUnits, eq(examVocabularyItems.unitId, examVocabularyUnits.id))
    .where(and(eq(examVocabularySets.enabled, true), eq(examVocabularySets.published, true),
      eq(examVocabularyUnits.enabled, true), inArray(examVocabularyUnits.id, matched.map((u) => u.id))))
    .orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularyUnits.sortOrder), asc(examVocabularyItems.sortOrder), asc(examVocabularyItems.word));
  if (!rows.length) return null;
  const wantsExample = /例句|example/i.test(content);
  const wantsSupplement = /補充|搭配|用法/.test(content);
  const lines = rows.map((r) => {
    const meta = (r.metadata ?? {}) as Record<string, unknown>;
    const supplement = typeof meta.importantInfo === "string" ? meta.importantInfo.trim() : "";
    let line = `· ${r.word}${r.phonetic ? ` ${r.phonetic}` : ""}${r.partOfSpeech ? ` (${r.partOfSpeech})` : ""}：${r.meaning}`;
    if (r.phrase) line += `（片語：${r.phrase}${r.phraseMeaning ? ` ${r.phraseMeaning}` : ""}）`;
    if (wantsSupplement && supplement) line += `（補充：${supplement}）`;
    if (wantsExample && r.example) line += `（例句：${r.example}${r.exampleZh ? ` ${r.exampleZh}` : ""}）`;
    return line;
  });
  return {
    unitNo, count: rows.length,
    title: `Unit ${unitNo} 全部單字（${rows.length} 個）`,
    body: `## WordBank 單字區\n${lines.join("\n")}`,
  };
}
