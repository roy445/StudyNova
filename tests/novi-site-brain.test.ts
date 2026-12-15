import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { detectNoviZones, extractVocabSearch, isAdminDataRequest, NOVI_ZONES } from "@/lib/novi-zones";
import { isAdminPath } from "@/lib/novi-page-context";
import { pageContextPart } from "@/server/ai-chat-rules";

/* Novi 全站大腦（Wei 2026-12-15）：讀學生專區、永遠不讀後台。 */

describe("detectNoviZones", () => {
  it("reads the vocab zone when asked, including a word search", () => {
    expect(detectNoviZones("幫我看單字總匯裡有沒有 creature")).toContain("vocab");
    expect(detectNoviZones("單字專區第 9 單元有哪些字")).toContain("vocab");
  });

  it("reads question bank, gsat, mock, listening, announcements, shop zones", () => {
    expect(detectNoviZones("題庫大雜燴現在有哪些試卷")).toContain("question-bank");
    expect(detectNoviZones("學測歷屆有幾年")).toContain("gsat");
    expect(detectNoviZones("模擬考有哪些")).toContain("mock");
    expect(detectNoviZones("聽力測驗怎麼進行")).toContain("listening");
    expect(detectNoviZones("最近有什麼公告")).toContain("announcements");
    expect(detectNoviZones("商店禮包有什麼")).toContain("shop");
    expect(detectNoviZones("排行榜怎麼算")).toContain("leaderboard");
    expect(detectNoviZones("簽到給多少 Nova 點數")).toContain("checkin");
  });

  it("gives a site overview when asked what zones exist", () => {
    expect(detectNoviZones("這個網站有哪些專區")).toContain("overview");
    expect(detectNoviZones("幫我讀取整個網站的內容")).toContain("overview");
  });

  it("does not trigger on ordinary English questions", () => {
    expect(detectNoviZones("creature 是什麼意思")).toEqual([]);
    expect(detectNoviZones("幫我翻譯這篇文章")).toEqual([]);
  });

  it("never reads admin or private data, even mixed with a zone name", () => {
    expect(isAdminDataRequest("幫我看後台有哪些使用者")).toBe(true);
    expect(detectNoviZones("讀取後台的公告管理")).toEqual([]);
    expect(detectNoviZones("給我所有註冊者的 email")).toEqual([]);
    expect(detectNoviZones("寄件專區裡有什麼")).toEqual([]);
  });

  it("caps at three zones per message", () => {
    expect(detectNoviZones("單字總匯 題庫 學測 模考 聽力 公告 商店 排行榜").length).toBeLessThanOrEqual(3);
  });
});

describe("zone registry safety", () => {
  it("contains only student zones, no admin paths", () => {
    for (const zone of NOVI_ZONES) {
      expect(zone.path.startsWith("/admin")).toBe(false);
    }
    expect(NOVI_ZONES.map((z) => z.id)).toContain("vocab");
  });

  it("server loaders only query published student-visible rows", () => {
    const source = readFileSync(join(process.cwd(), "src/server/novi-site-brain.ts"), "utf8");
    expect(source).toContain("examVocabularySets.published");
    expect(source).toContain('eq(examHubs.status, "published")');
    expect(source).toContain('eq(announcements.status, "published")');
    expect(source).toContain("faqEntries.published");
    // 不查後台／私人表：寄件、使用者、優惠碼、錯誤紀錄都不在查詢裡。
    for (const banned of ["emailMessageLogs", "mailingTemplates", "coupons", "errorLogs", "platformSettings", "pushSubscriptions"]) {
      expect(source).not.toContain(banned);
    }
    // 試卷與聽力只給目錄：不選題目、答案、逐字稿、音檔網址。
    for (const banned of ["listeningSets.script", "listeningSets.audioUrl", "questions.answer", "previousExamQuestions"]) {
      expect(source).not.toContain(banned);
    }
  });
});

describe("extractVocabSearch", () => {
  it("extracts english terms and unit number", () => {
    expect(extractVocabSearch("單字總匯第 9 單元的 creature 和 leap")).toEqual({
      terms: ["creature", "leap"],
      unitNo: 9,
      page: 1,
    });
  });
});

describe("admin page context is never read", () => {
  it("client guard blocks admin paths", () => {
    expect(isAdminPath("/admin")).toBe(true);
    expect(isAdminPath("/admin/mailing")).toBe(true);
    expect(isAdminPath("/admin-access")).toBe(true);
    expect(isAdminPath("/exam-vocabulary")).toBe(false);
  });

  it("server drops admin page text even if the client sends it", () => {
    const page = { url: "/admin/mailing", title: "寄件專區", text: "收件人名單" };
    expect(pageContextPart(["page"], page)).toBeNull();
    const student = { url: "/exam-vocabulary", title: "單字總匯", text: "creature 生物" };
    expect(pageContextPart(["page"], student)).toContain("creature");
  });
});
