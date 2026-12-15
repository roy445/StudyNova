import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { detectNoviZones, extractVocabSearch, unitTitleNumber } from "@/lib/novi-zones";
import { isNoviStatus, noviStatus, parseSseChunk } from "@/lib/novi-status";

/* Wei 2026-12-15：Novi 狀態如實顯示；unit10 讀不到；所有專區自然說法都要觸發。 */

describe("broad natural zone triggers", () => {
  it("vocab unit in many phrasings (the unit10 bug)", () => {
    for (const text of ["unit10有什麼單字", "看一下 Unit 10", "第10單元", "第十單元有哪些字", "單字第十課", "U10 的單字", "讀取單字 unit10", "那第１０單元呢"]) {
      expect(detectNoviZones(text), text).toContain("vocab");
      expect(extractVocabSearch(text).unitNo, text).toBe(10);
    }
    expect(detectNoviZones("讀取單字 unit10")).not.toContain("overview");
  });

  it("every student zone triggers on natural phrasing", () => {
    expect(detectNoviZones("有什麼考卷可以刷")).toContain("question-bank");
    expect(detectNoviZones("學測題目在哪")).toContain("gsat");
    expect(detectNoviZones("模擬的卷子有哪些")).toContain("mock");
    expect(detectNoviZones("想練聽力")).toContain("listening");
    expect(detectNoviZones("最近有什麼新功能")).toContain("announcements");
    expect(detectNoviZones("這個網站怎麼用")).toContain("faq");
    expect(detectNoviZones("頭像框要多少點數換")).toContain("shop");
    expect(detectNoviZones("我現在第幾名")).toContain("leaderboard");
    expect(detectNoviZones("打卡給什麼")).toContain("checkin");
    expect(detectNoviZones("你讀得到什麼")).toContain("overview");
  });

  it("unit title numbers are exact, not substring", () => {
    expect(unitTitleNumber("Unit 10")).toBe(10);
    expect(unitTitleNumber("Unit 100")).toBe(100);
    expect(unitTitleNumber("第十單元")).toBe(10);
    expect(unitTitleNumber("複習")).toBeNull();
  });

  it("page number for pagination", () => {
    expect(extractVocabSearch("unit10 第2頁").page).toBe(2);
    expect(extractVocabSearch("unit10").page).toBe(1);
  });
});

describe("full unit reading, honest pagination", () => {
  const brain = readFileSync(join(process.cwd(), "src/server/novi-site-brain.ts"), "utf8");
  it("no 40-word cap or ilike substring unit match anymore", () => {
    expect(brain.slice(brain.indexOf("async function vocabPart"), brain.indexOf("type HubScope"))).not.toContain(".limit(40)");
    expect(brain).not.toContain("ilike(examVocabularyUnits.title");
    expect(brain).toContain("完整內容");
    expect(brain).toContain("VOCAB_PAGE_SIZE");
    expect(brain).toContain("不要假裝已全部列完");
  });
});

describe("real status events", () => {
  it("labels cover thinking/replying/image/viewing", () => {
    expect(noviStatus("thinking").label).toContain("思考");
    expect(noviStatus("replying").label).toContain("回覆");
    expect(noviStatus("generating_image").label).toContain("生成圖片");
    expect(noviStatus("viewing_page").label).toContain("查看這個頁面");
    expect(noviStatus("viewing_zone", "單字總匯").label).toBe("正在查看專區：單字總匯");
    expect(isNoviStatus({ kind: "thinking", label: "正在思考" })).toBe(true);
    expect(isNoviStatus({ kind: "fake", label: "x" })).toBe(false);
  });

  it("SSE parser handles split chunks", () => {
    const wire = `event: status\ndata: ${JSON.stringify(noviStatus("thinking"))}\n\nevent: done\ndata: {"message":{"id":"1"}}\n\n`;
    const first = parseSseChunk(wire.slice(0, 20));
    expect(first.events).toEqual([]);
    const rest = parseSseChunk(first.rest + wire.slice(20));
    expect(rest.events.map((e) => e.event)).toEqual(["status", "done"]);
  });

  it("server emits status at real steps; frontend no longer hardcodes 回覆中", () => {
    const routes = readFileSync(join(process.cwd(), "src/server/routes/ai-routes.ts"), "utf8");
    for (const kind of ["reading_message", "viewing_page", "viewing_zone", "viewing_attachment", "thinking", "replying", "generating_image"]) {
      expect(routes).toContain(`"${kind}"`);
    }
    const floating = readFileSync(join(process.cwd(), "src/components/NoviFloatingChat.tsx"), "utf8");
    expect(floating).not.toContain("Novi 回覆中");
    expect(floating).toContain("apiPostStream");
    const aiPage = readFileSync(join(process.cwd(), "src/app/(app)/ai/page.tsx"), "utf8");
    expect(aiPage).toContain("apiPostStream");
    expect(aiPage).not.toContain('"正在回覆"');
  });
});
