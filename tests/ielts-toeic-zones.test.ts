import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("IELTS / TOEIC zone pages", () => {
  const ielts = read("src/app/(zones)/ielts/page.tsx");
  const toeic = read("src/app/(zones)/toeic/page.tsx");

  it("IELTS page carries the non-official notice", () => {
    expect(ielts).toContain("非官方教材，與 British Council／IDP／Cambridge 無關；分數為練習預估，僅供參考。");
  });

  it("TOEIC page carries the non-official notice", () => {
    expect(toeic).toContain("非官方教材，與 ETS 無關；分數為練習預估，僅供參考。");
  });

  it("IELTS page lists all four listening Parts", () => {
    for (const part of ["Part 1 填表／筆記", "Part 2 地圖／計畫標示", "Part 3 討論", "Part 4 講座"]) {
      expect(ielts).toContain(part);
    }
  });

  it("TOEIC page lists all four listening Parts", () => {
    for (const part of ["Part 1 照片描述", "Part 2 問答", "Part 3 對話", "Part 4 短講"]) {
      expect(toeic).toContain(part);
    }
  });

  it("zone pages show raw scores only and never convert to a band or TOEIC score", () => {
    expect(ielts).toContain("不換算雅思級分");
    expect(toeic).toContain("不換算多益分數");
    expect(ielts).not.toMatch(/Band\s*[0-9]|雅思級分：[0-9]/);
    expect(toeic).not.toMatch(/多益分數：[0-9]/);
  });

  it("zone pages link the vocab sets and credit their sources", () => {
    expect(ielts).toContain("84d68574-ed2e-4042-b832-df9c3f2da4e0");
    expect(ielts).toContain("單字資料來源：Word Atlas (CC BY 4.0)");
    expect(toeic).toContain("35df5ceb-47cb-4364-ac7b-36820904a490");
    expect(toeic).toContain("單字資料來源：TOEIC Service List 與 New General Service List (CC)");
  });

  it("zone pages use the real listening API and player with three modes", () => {
    for (const page of [ielts, toeic]) {
      expect(page).toContain("/listening/sets?zone=");
      expect(page).toContain("ListeningPlayer");
      expect(page).toContain("LISTENING_MODE_META");
      expect(page).toContain("listeningModeStorageKey");
      expect(page).toContain("第一次請選一個模式，之後會記住你的選擇");
      expect(page).toContain("/listening/sets/${set.id}/submit");
      expect(page).toContain("/listening/sets/${set.id}/check");
    }
  });

  it("zone pages reference the zone logos as decorative images", () => {
    expect(ielts).toContain("/ielts-zone-logo.webp");
    expect(toeic).toContain("/toeic-zone-logo.webp");
  });
});

describe("VOA daily listening", () => {
  it("VoaDaily shows the public-domain credit and hides the transcript by default", () => {
    const component = read("src/components/VoaDaily.tsx");
    expect(component).toContain("來源：VOA Learning English（美國政府作品，公有領域）");
    expect(component).toContain("顯示逐字稿");
    expect(component).toContain("/voa/today");
    expect(component).toContain("/voa/${story.id}/complete");
    expect(component).toContain("完成今日聽力");
  });

  it("VOA seed has 14 real stories, each with a non-empty audio URL and transcript", () => {
    const sql = read("drizzle/0152_voa_stories.sql");
    const inserts = sql.match(/^INSERT INTO voa_stories[\s\S]*?WHERE NOT EXISTS \(SELECT 1 FROM voa_stories WHERE source_url = '[^']+'\);$/gm) ?? [];
    expect(inserts.length).toBe(14);
    for (const insert of inserts) {
      expect(insert).toMatch(/https:\/\/voa-audio\.voanews\.eu\/\S+\.mp3/);
      // transcript is the 3rd quoted value; it must be substantial real text
      const quoted = [...insert.matchAll(/'((?:[^']|'')*)'/g)].map((m) => m[1]);
      expect(quoted.length).toBeGreaterThanOrEqual(6);
      const transcript = quoted[2];
      expect(transcript.split(/\s+/).length).toBeGreaterThan(40);
      expect(insert).toMatch(/learningenglish\.voanews\.com\/a\//);
    }
  });

  it("VOA seed is idempotent and covers both levels", () => {
    const sql = read("drizzle/0152_voa_stories.sql");
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS voa_stories");
    expect(sql).toContain("WHERE NOT EXISTS (SELECT 1 FROM voa_stories WHERE source_url =");
    expect(sql).toContain("'beginner'");
    expect(sql).toContain("'intermediate'");
  });
});

describe("Symbols, navigation and logos", () => {
  it("Symbol.tsx defines the ielts and toeic symbols", () => {
    const symbol = read("src/components/Symbol.tsx");
    expect(symbol).toContain('"ielts" | "toeic"');
    expect(symbol).toContain("ielts:");
    expect(symbol).toContain("toeic:");
  });

  it("features page no longer lists the zones (hide, not delete): only 刷題區", () => {
    // Hide batch (Wei 2026-12-10): student surfaces show only 刷題區 and
    // 單字區. The zones stay in code and stay admin-gated at the route
    // level, but no longer appear on 功能總覽 at all — not even as reserved.
    // Vocab hidden 2026-12-12 (Wei: 單字也是，先隱藏）: the 單字區 card is
    // gone too; only 刷題區 remains.
    const features = read("src/app/(app)/features/page.tsx");
    expect(features).not.toContain('"/ielts"');
    expect(features).not.toContain('"/toeic"');
    expect(features).not.toContain("IELTS 專區");
    expect(features).not.toContain("TOEIC 專區");
    expect(features).not.toContain("預留");
    expect(features).toContain('{ href: "/exam-hubs", icon: "school", title: "刷題區"');
    expect(features).not.toContain('{ href: "/exam-vocabulary", icon: "tag", title: "單字區"');
  });

  it("dashboard no longer carries zone cards and has no zone-adjacent links at all (pivot 2026-12-12: civics hidden)", () => {
    // Mint rebuild (plan §2.1): the dashboard feature grid is gone — the
    // homepage shows 刷題 + 社會科 only. Zone entries live on the features
    // page (see the test above and zone-closed-to-non-admin.test.ts). Pivot
    // 2026-12-12 (Wei: 全心全力做英文): the 公民 sprint-hub entry is gone
    // too — the dashboard never names the civics hub any more. The old
    // admin-only reading API is gone entirely.
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain('href="/ielts"');
    expect(dashboard).not.toContain('href="/toeic"');
    expect(dashboard).not.toContain("IELTS 專區{!isAdmin &&");
    expect(dashboard).not.toContain("TOEIC 專區{!isAdmin &&");
    expect(dashboard).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(dashboard).not.toContain('hub.formalScope?.subject === "公民"');
    expect(dashboard).not.toContain("civicsHub");
  });

  it("both zone logo files exist in public/", () => {
    expect(existsSync(resolve(root, "public/ielts-zone-logo.webp"))).toBe(true);
    expect(existsSync(resolve(root, "public/toeic-zone-logo.webp"))).toBe(true);
  });
});
