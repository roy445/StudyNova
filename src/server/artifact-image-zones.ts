/**
 * AI 圖片分大區（Wei 2026-12-14）。
 *
 * 舊版圖片把產物前 14 行編號塞進同一張圖，字小到手機上看不清，也分不出
 * 單字／片語／文法。現在先把 body 解析成結構化大區：WordBank 單字區、
 * Phrase Vault 片語寶庫、Grammar Lab 文法區、易混淆提醒，每區自己的
 * 顏色與標題帶，底下才是詳細條目。文章圖片預設只放重點單字、片語、
 * 文法（和相關的易混淆），不放全文翻譯、長摘要或數字標準，除非學生
 * 明確要求。
 */
import { parseNoteMarkdown, parseWordbankItems, stripEmoji, collapseSplitDigits } from "./note-text";

export type ArtifactImageZoneKind =
  | "wordbank"
  | "phrase"
  | "grammar"
  | "confused"
  | "summary"
  | "translation"
  | "keypoints";

export type ArtifactImageZoneItem = {
  term: string;
  detail: string;
  example?: string;
};

export type ArtifactImageZone = {
  kind: ArtifactImageZoneKind;
  title: string;
  subtitle: string;
  color: string;
  softColor: string;
  items: ArtifactImageZoneItem[];
};

export const ARTIFACT_IMAGE_ZONE_STYLE: Record<
  ArtifactImageZoneKind,
  { title: string; subtitle: string; color: string; softColor: string }
> = {
  wordbank: { title: "WordBank", subtitle: "單字區", color: "#0E9F8A", softColor: "#EAF7F5" },
  phrase: { title: "Phrase Vault", subtitle: "片語寶庫", color: "#0B6FA4", softColor: "#E3F3FB" },
  grammar: { title: "Grammar Lab", subtitle: "文法區", color: "#7C3AED", softColor: "#F1EAFE" },
  confused: { title: "易混淆提醒", subtitle: "不要搞混", color: "#B45309", softColor: "#FEF3C7" },
  summary: { title: "重點摘要", subtitle: "文章大意", color: "#E11D48", softColor: "#FFF1F2" },
  translation: { title: "翻譯內容", subtitle: "譯文", color: "#0B7A6B", softColor: "#EAF7F5" },
  keypoints: { title: "重點整理", subtitle: "Key Points", color: "#0E9F8A", softColor: "#EAF7F5" },
};

const ZONE_ORDER: ArtifactImageZoneKind[] = [
  "summary",
  "translation",
  "wordbank",
  "phrase",
  "grammar",
  "confused",
  "keypoints",
];

export type ParseArtifactImageZonesOptions = {
  includeSummary?: boolean;
  includeTranslation?: boolean;
  includeStandards?: boolean;
};

function clean(text: string): string {
  return collapseSplitDigits(stripEmoji(text)).replace(/^\s*[·•\-*]\s*/, "").replace(/\s+/g, " ").trim();
}

function sectionKind(heading: string): ArtifactImageZoneKind | "standards" | "other" {
  const text = heading.toLowerCase();
  if (/標準|檢測|standards?/.test(text)) return "standards";
  if (/易混淆|易混|混淆|confus/.test(text)) return "confused";
  if (/文法|句型|語法|時態|grammar/.test(text)) return "grammar";
  if (/片語|phrase/.test(text) && !/單字/.test(text)) return "phrase";
  if (/單字|詞彙|wordbank|vocabulary/.test(text)) return "wordbank";
  if (/摘要|總結|大意|summary/.test(text)) return "summary";
  if (/翻譯|譯文|translation/.test(text)) return "translation";
  return "other";
}

function splitTermDetail(text: string): ArtifactImageZoneItem {
  const cleaned = clean(text);
  const exampleMatch = cleaned.match(/[（(]\s*(?:例句|出處)[：:]\s*([^）)]*)[）)]/);
  const example = exampleMatch?.[1]?.trim() || undefined;
  const withoutExample = cleaned.replace(/[（(]\s*(?:例句|出處|易混淆)[：:][^）)]*[）)]/g, "").trim();
  const colon = withoutExample.match(/^(.{1,48}?)\s*[：:]\s*(.+)$/);
  if (colon) return { term: clean(colon[1]), detail: clean(colon[2]), ...(example ? { example } : {}) };
  const dash = withoutExample.match(/^(.{1,48}?)\s*[—–-]\s+(.+)$/);
  if (dash && /[A-Za-z]/.test(dash[1])) return { term: clean(dash[1]), detail: clean(dash[2]), ...(example ? { example } : {}) };
  return { term: "", detail: withoutExample, ...(example ? { example } : {}) };
}

function isPhraseTerm(term: string): boolean {
  return /^[A-Za-z][A-Za-z'’-]*(?:\s+[A-Za-z][A-Za-z'’-]*)+$/.test(term.trim());
}

function isStandardLine(text: string): boolean {
  return /\d+\s*(秒|下|次|公斤|kg|公尺|分鐘|組)/.test(text) && /(目標|標準|至少|門檻|合格|及格|達標)/.test(text);
}

export function parseArtifactImageZones(
  body: string,
  options: ParseArtifactImageZonesOptions = {},
): ArtifactImageZone[] {
  const buckets = new Map<ArtifactImageZoneKind, ArtifactImageZoneItem[]>();
  const push = (kind: ArtifactImageZoneKind, item: ArtifactImageZoneItem) => {
    if (!item.term && !item.detail) return;
    const list = buckets.get(kind) ?? [];
    const key = `${item.term}|${item.detail}|${item.example ?? ""}`;
    if (!list.some((existing) => `${existing.term}|${existing.detail}|${existing.example ?? ""}` === key)) {
      list.push(item);
    }
    buckets.set(kind, list);
  };

  // 單字區先用既有結構化解析，單字／片語依詞形分開：一個詞進 WordBank，
  // 多詞片語進 Phrase Vault，不再混在同一區。
  const wordbankItems = parseWordbankItems(body);
  const wordbankTerms = new Set<string>();
  for (const item of wordbankItems) {
    const term = clean(item.word);
    wordbankTerms.add(term.toLowerCase());
    push(isPhraseTerm(term) ? "phrase" : "wordbank", {
      term,
      detail: clean(item.meaning),
      ...(item.example ? { example: clean(item.example) } : {}),
    });
    if (item.confused) push("confused", { term, detail: clean(item.confused) });
  }

  const lines = parseNoteMarkdown(body);
  let current: ArtifactImageZoneKind | "standards" | "other" | null = null;
  let sawHeading = false;

  for (const line of lines) {
    const text = clean(line.text);
    if (!text) continue;
    if (line.kind === "h") {
      sawHeading = true;
      current = sectionKind(text);
      continue;
    }
    if (current === "standards") {
      if (options.includeStandards) push("keypoints", splitTermDetail(text));
      continue;
    }
    if (!options.includeStandards && isStandardLine(text)) continue;

    if (current === "summary") {
      if (options.includeSummary) push("summary", { term: "", detail: text });
      continue;
    }
    if (current === "translation") {
      if (options.includeTranslation) push("translation", { term: "", detail: text });
      continue;
    }
    if (current === "grammar" || current === "confused" || current === "phrase") {
      push(current, splitTermDetail(text));
      continue;
    }
    if (current === "wordbank") {
      // 已由 parseWordbankItems 處理的條目不要重複；剩下的補充說明依詞形分區。
      const item = splitTermDetail(text);
      if (item.term && wordbankTerms.has(item.term.toLowerCase())) continue;
      push(isPhraseTerm(item.term) ? "phrase" : "wordbank", item);
      continue;
    }
    if (current === "other") {
      push("keypoints", splitTermDetail(text));
      continue;
    }
    // 沒有標題的 fallback：依內容分類，不把整段摘要倒進圖片。
    const item = splitTermDetail(text);
    if (item.term && wordbankTerms.has(item.term.toLowerCase())) continue;
    if (/易混淆|affect|effect/i.test(text) && /動詞|名詞|差/.test(text)) push("confused", item);
    else if (/文法|句型|現在分詞|過去分詞|形容詞片語|resulting in/i.test(text)) push("grammar", item);
    else if (isPhraseTerm(item.term)) push("phrase", item);
    else if (item.term && /^[A-Za-z]/.test(item.term)) push("wordbank", item);
    else if (!sawHeading && options.includeSummary) push("summary", { term: "", detail: text });
    else if (!sawHeading) push("keypoints", item);
  }

  // 文章圖片有單字／片語／文法時，泛用重點區多半是摘要殘留，直接拿掉，
  // 避免圖片又變成一堆廢話。純筆記圖片沒有這些區時才保留重點整理。
  const hasArticleZones = ["wordbank", "phrase", "grammar", "confused"].some(
    (kind) => (buckets.get(kind as ArtifactImageZoneKind)?.length ?? 0) > 0,
  );
  if (hasArticleZones && !options.includeSummary && !options.includeTranslation) {
    buckets.delete("keypoints");
    buckets.delete("summary");
    buckets.delete("translation");
  }

  return ZONE_ORDER.flatMap((kind) => {
    const items = buckets.get(kind) ?? [];
    if (!items.length) return [];
    const style = ARTIFACT_IMAGE_ZONE_STYLE[kind];
    return [{ kind, ...style, items }];
  });
}
