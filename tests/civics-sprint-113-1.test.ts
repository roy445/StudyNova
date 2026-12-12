import { describe, expect, it } from "vitest";
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const sql = read("drizzle/0163_minglun_113_1_civics_sprint.sql");

export const HUB_ID = "29bc0be8-633f-4f22-b5bb-61caa15ef80a";
export const BANK_ID = "8fa60ad1-ad37-423f-8311-b482b824f190";

// 0163 question inserts use $r$...$r$ dollar-quoting (same as 0162):
//   SELECT $r$<bank>$r$::uuid, ..., $r$<stem>$r$, $r$[<options json>]$r$::jsonb,
//          $r$[<answer json>]$r$::jsonb, $r$<explanation>$r$,
//          $r$<metadata json>$r$::jsonb, $r$<fingerprint>$r$,
//          now() + (N * interval '1 second'), now() + (N * interval '1 second')
type ParsedQuestion = {
  paperNo: number;
  stem: string;
  options: string[];
  answer: string[];
  explanation: string;
  metadata: Record<string, unknown>;
  fingerprint: string;
  createdOffsetSeconds: number;
};

function parseQuestions(text: string): ParsedQuestion[] {
  const re =
    /-- Q(\d+)\nINSERT INTO questions \([^)]*\)\s+SELECT [\s\S]*?\$r\$single\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$::jsonb, \$r\$([0-9a-f]{64})\$r\$, now\(\) \+ \((\d+) \* interval '1 second'\)/g;
  return [...text.matchAll(re)].map((m) => ({
    paperNo: Number(m[1]),
    stem: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: JSON.parse(m[4]) as string[],
    explanation: m[5],
    metadata: JSON.parse(m[6]) as Record<string, unknown>,
    fingerprint: m[7],
    createdOffsetSeconds: Number(m[8]),
  }));
}

const questions = parseQuestions(sql);

// Answer key read from the paper's page-7 answer table (answers.json in
// ~/workspace/proactivity/minglun-113-1-civics/). Letters, 1-based paper
// question number -> option letter. Independently re-checked here against
// the SQL: the parsed answer must equal [options[letter]].
const ANSWER_KEY: Record<number, string> = {
  1: "D", 2: "C", 3: "C", 4: "C", 5: "B", 6: "A", 7: "B", 8: "D", 9: "D", 10: "A",
  11: "B", 12: "A", 13: "C", 14: "A", 15: "C", 16: "A", 17: "D", 18: "C", 19: "B", 20: "C",
  21: "D", 22: "B", 23: "B", 24: "D", 25: "C", 26: "C", 27: "D", 28: "C", 29: "A", 30: "C",
  31: "C", 32: "B", 33: "A", 34: "D", 35: "C", 36: "C", 37: "B", 38: "D", 39: "B", 40: "A",
  41: "D", 42: "C", 43: "B", 44: "D", 45: "C", 46: "B", 47: "A", 48: "B", 49: "C", 50: "C",
};

const GROUP_PASSAGES: Record<string, string> = {
  "41-43": "美國哈佛大學基於《平權法案》設立「種族多元」招生政策",
  "44-46": "國內某新聞台依《衛星廣播電視法》申請換照",
  "47-48": "教育部YouTube頻道2023年9月推出「0-6歲國家一起養」宣傳廣告片",
  "49-50": "政府為將經濟成長與全民共享，111年7月正式實施「300億元中央擴大租金補貼專案計畫」",
};

function groupRange(paperNo: number): string | null {
  if (paperNo >= 41 && paperNo <= 43) return "41-43";
  if (paperNo >= 44 && paperNo <= 46) return "44-46";
  if (paperNo >= 47 && paperNo <= 48) return "47-48";
  if (paperNo >= 49 && paperNo <= 50) return "49-50";
  return null;
}

describe("0163 sprint: hub", () => {
  it("creates one published hub: 高一三段・公民， senior / grade 1 / any school", () => {
    expect(sql).toContain(`$r$${HUB_ID}$r$::uuid`);
    expect(sql).toContain("$r$高一三段・公民$r$");
    expect(sql).toContain("$r$published$r$");
    // Any school: school_name is the empty string, not a school name.
    const hub = sql.match(/INSERT INTO exam_hubs[\s\S]*?WHERE NOT EXISTS \(SELECT 1 FROM exam_hubs/);
    expect(hub).not.toBeNull();
    expect(hub![0]).toContain("$r$senior$r$, $r$$r$, 1, $r$第三次段考$r$, 100, NULL, NULL");
    expect(hub![0]).toContain("明倫高中 113 學年度第 1 學期期末考 一年級公民與社會科試題卷。範圍 B1L2、L5、L6、L7，50 題單選，每題 2 分，滿分 100 分，答錯不倒扣。");
    expect(hub![0]).toContain(`$r$${BANK_ID}$r$::uuid, NULL`);
  });

  it("hub flags: vocabulary + self-quiz off, timed exam on, score analysis on", () => {
    const hub = sql.match(/INSERT INTO exam_hubs[\s\S]*?WHERE NOT EXISTS \(SELECT 1 FROM exam_hubs/)![0];
    expect(hub).toContain("false, false, true, true");
  });

  it("hub formalScope: 公民， B1L2/L5/L6/L7, 2250s (50 x 45s)", () => {
    expect(sql).toContain('"subject": "公民"');
    expect(sql).toContain('"examNumber": "第三次段考"');
    expect(sql).toContain('"chapters": ["B1L2", "B1L5", "B1L6", "B1L7"]');
    expect(sql).toContain('"questionTypes": ["single"]');
    expect(sql).toContain('"timeLimitSeconds": 2250');
  });

  it("hub insert is guarded on its fixed id", () => {
    expect(sql).toContain(`WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$${HUB_ID}$r$::uuid)`);
  });
});

describe("0163 sprint: bank", () => {
  it("creates one dedicated bank scoped exam:<hubId>", () => {
    expect(sql).toContain(`$r$${BANK_ID}$r$::uuid`);
    expect(sql).toContain("$r$高一三段・公民 專屬題庫$r$");
    expect(sql).toContain("$r$明倫高中 113-1 期末考 公民與社會：管理員匯入的原卷題目$r$");
    expect(sql).toContain(`$r$exam:${HUB_ID}$r$`);
    expect(sql).toContain(`"examHubId": "${HUB_ID}"`);
    expect(sql).toContain("$r$exam$r$,");
    expect(sql).toContain("$r$private$r$, $r$published$r$");
    // question_banks.created_by is NOT NULL: earliest owner stands in.
    expect(sql).toContain("(SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)");
    expect(sql).toContain(`WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:${HUB_ID}$r$)`);
  });
});

describe("0163 sprint: questions", () => {
  it("has 50 questions, paper Q1-Q50, createdAt strictly increasing in paper order", () => {
    expect(questions).toHaveLength(50);
    expect(questions.map((q) => q.paperNo)).toEqual(Array.from({ length: 50 }, (_, i) => i + 1));
    expect(questions.map((q) => q.createdOffsetSeconds)).toEqual(Array.from({ length: 50 }, (_, i) => i));
    for (let i = 1; i < questions.length; i++) {
      expect(questions[i].createdOffsetSeconds).toBeGreaterThan(questions[i - 1].createdOffsetSeconds);
    }
  });

  it("every question has 4 distinct options, answer exactly one of its options, non-empty explanation", () => {
    for (const q of questions) {
      expect(q.options).toHaveLength(4);
      expect(new Set(q.options).size).toBe(4);
      expect(q.answer).toHaveLength(1);
      expect(q.options).toContain(q.answer[0]);
      expect(q.stem.trim().length).toBeGreaterThan(0);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
      expect(q.metadata.paperNumber).toBe(q.paperNo);
      expect(q.metadata.paper).toBe("明倫高中 113-1 期末考 公民與社會");
      expect(q.metadata.source).toBe("minglun-113-1");
    }
  });

  it("answers match the paper answer key (letter -> option text)", () => {
    for (const q of questions) {
      const letter = ANSWER_KEY[q.paperNo];
      expect(letter).toBeDefined();
      expect(q.answer[0]).toBe(q.options["ABCD".indexOf(letter)]);
    }
  });

  it("explanations are minimal factual only: correct letter + its option text, nothing else", () => {
    for (const q of questions) {
      const letter = ANSWER_KEY[q.paperNo];
      expect(q.explanation).toBe(`正確答案：(${letter})${q.answer[0]}。`);
    }
  });

  it("question fields are the sprint values (2 pts, 45s, published, hard, single, exam)", () => {
    expect(sql).toContain('45, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$');
    expect(sql).toContain("$r$公民段考$r$, $r$B1L2、L5、L6、L7$r$");
    expect(sql).toContain("$r$uploaded_exam_paper$r$");
  });

  it("stems carry no printed number prefix; options carry no (A) prefix", () => {
    for (const q of questions) {
      // 題組 stems start with the 【第 X–Y 題】 header, never a number.
      expect(q.stem).not.toMatch(/^\s*\d+\./);
      for (const o of q.options) expect(o).not.toMatch(/^\([A-D]\)/);
    }
  });

  it("題組 stems (Q41-50) carry the 【第 X–Y 題】 header + passage text; single questions carry none", () => {
    for (const q of questions) {
      const range = groupRange(q.paperNo);
      if (range) {
        expect(q.stem.startsWith(`【第 ${range} 題】\n`)).toBe(true);
        expect(q.stem).toContain(GROUP_PASSAGES[range]);
        expect(q.metadata.group).toBe(range);
      } else {
        expect(q.stem).not.toContain("【第 ");
        expect(q.metadata.group).toBeUndefined();
      }
    }
  });

  it("Q31 asks about 圖2 and its correct option is the 原住民族教育法 one", () => {
    const q31 = questions.find((q) => q.paperNo === 31)!;
    expect(q31.stem).toContain("「圖2」所呈現的精神與意涵");
    expect(q31.answer[0]).toContain("《原住民族教育法》");
  });

  it("Q31 metadata.images equals the two public paths with verbatim alt texts", () => {
    const q31 = questions.find((q) => q.paperNo === 31)!;
    expect(q31.metadata.images).toEqual([
      { src: "/civics-q31-fig1.png", alt: "第 31 題 圖 1：四位身高不同的人站在相同高度的墊箱上觀看海豚表演，坐在輪椅上的人在地面觀看" },
      { src: "/civics-q31-fig2.png", alt: "第 31 題 圖 2：四位身高不同的人站在不同高度的墊箱上觀看海豚表演，坐在輪椅上的人經由斜坡道到較高處觀看" },
    ]);
    for (const q of questions.filter((item) => item.paperNo !== 31)) {
      expect(q.metadata.images).toBeUndefined();
    }
  });

  it("fingerprints are unique and match the JS sha256 algorithm (subject/type/stem, trimmed + lowercased)", () => {
    const fps = questions.map((q) => q.fingerprint);
    expect(new Set(fps).size).toBe(50);
    for (const q of questions) {
      const js = createHash("sha256")
        .update(`${"公民"}\n${"single"}\n${q.stem}`.trim().toLocaleLowerCase())
        .digest("hex");
      expect(q.fingerprint).toBe(js);
    }
    // The same algorithm in Postgres — encode(sha256(convert_to(
    // lower(trim(subject || E'\n' || type || E'\n' || stem)), 'UTF8')),
    // 'hex') — is verified against the stored fingerprints in the
    // scratch-DB run (second run changes nothing), not in this file test:
    // the SQL carries the precomputed literals, not the expression.
    expect(sql).not.toContain("encode(sha256");
  });
});

describe("0163 sprint: verbatim spot-checks (read back against the scanned paper)", () => {
  it("Q1 stem matches page 1", () => {
    const q1 = questions.find((q) => q.paperNo === 1)!;
    expect(q1.stem).toContain("台灣同志諮詢熱線協會於2024年1月發布《2023台灣跨性別族群生活處境報告》");
    expect(q1.stem).toContain("32%跨性別者甚至直接選擇憋尿不如廁");
    expect(q1.options[3]).toContain("推動空間去性別化");
  });

  it("Q5 stem matches page 1", () => {
    const q5 = questions.find((q) => q.paperNo === 5)!;
    expect(q5.stem).toContain("教育部線上辭典因編修年代較早，許多詞條被批評不合時宜");
    expect(q5.stem).toContain("加註「今亦稱祖父、祖母、阿公、阿嬤」");
  });

  it("Q31 stem and options match page 4", () => {
    const q31 = questions.find((q) => q.paperNo === 31)!;
    expect(q31.stem).toContain("課堂中老師以右圖解釋權利平等與公平正義的關聯");
    expect(q31.options[0]).toContain("《身心障礙者權益保障法》");
    expect(q31.options[3]).toContain("《司法院釋字第748號解釋施行法》");
  });

  it("Q34 stem matches page 5", () => {
    const q34 = questions.find((q) => q.paperNo === 34)!;
    expect(q34.stem).toContain("媒體近用權包括「接近權」與「使用權」");
  });

  it("題組 41-43 question stems match the group (page 5-6)", () => {
    const q41 = questions.find((q) => q.paperNo === 41)!;
    expect(q41.stem).toContain("根據題文，哪一個說法最符合反向歧視論者的觀點？");
    const q43 = questions.find((q) => q.paperNo === 43)!;
    expect(q43.stem).toContain("若以羅爾斯正義論的角度分析美國最高法院認定違憲的理由");
  });

  it("Q50 stem matches the 49-50 group", () => {
    const q50 = questions.find((q) => q.paperNo === 50)!;
    expect(q50.stem).toContain("單身青年、新婚家庭、育有未成年子女家庭、社會經濟弱勢家庭可加碼補助");
    expect(q50.stem).toContain("此種差別待遇是為了實現何種平等？");
  });
});

describe("0163 sprint: memberships + sources", () => {
  it("links all 50 questions to the bank (relation included, ON CONFLICT DO NOTHING)", () => {
    const memberships = (sql.match(/INSERT INTO question_bank_memberships/g) ?? []).length;
    expect(memberships).toBe(50);
    expect((sql.match(/ON CONFLICT DO NOTHING;/g) ?? []).length).toBe(50);
    expect(sql).toContain(`"scope": "exam:${HUB_ID}", "source": "minglun-113-1"`);
  });

  it("records 50 question_sources rows (uploaded_exam_paper, nullable createdBy, guarded)", () => {
    const sources = (sql.match(/INSERT INTO question_sources/g) ?? []).length;
    expect(sources).toBe(50);
    expect(sql).toContain("AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$)");
  });
});

describe("0163 sprint: 0162 reading copy is deleted (single source of truth)", () => {
  it("deletes the 0162 reading rows (questions first, then the passage)", () => {
    expect(sql).toContain("DELETE FROM reading_questions WHERE passage_id IN (SELECT id FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 41);");
    expect(sql).toContain("DELETE FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 41;");
    expect(sql.indexOf("DELETE FROM reading_questions")).toBeLessThan(sql.indexOf("DELETE FROM reading_passages"));
  });

  it("inserts nothing into the reading tables", () => {
    expect(sql).not.toContain("INSERT INTO reading_passages");
    expect(sql).not.toContain("INSERT INTO reading_questions");
  });
});

describe("0163 sprint: header honesty + runner", () => {
  it("records the total, the key coverage and the low-confidence list", () => {
    expect(sql).toMatch(/-- TOTAL: 50 questions, 1 hub, 1 bank\./);
    expect(sql).toMatch(/-- LOW-CONFIDENCE ANSWERS: none\./);
    expect(sql).toMatch(/-- EXCLUDED QUESTIONS: none\./);
  });

  it("states raw score /100 only and no conversion", () => {
    expect(sql).toMatch(/50 x 2 pts = 100/);
    expect(sql).toMatch(/Nothing converts to any other scale/);
    expect(sql).not.toMatch(/金色證書|860|730|470|學測級分/);
  });

  it("documents the move (0162 -> sprint, single source) and the Q31 image gap", () => {
    expect(sql).toContain("MOVE (0162 -> sprint, single source of truth)");
    expect(sql).toContain("Q31 IMAGES");
    expect(sql).toContain("Wei uploads the files to public/");
  });

  it("is idempotent (guards on every insert)", () => {
    expect((sql.match(/WHERE NOT EXISTS \(SELECT 1 FROM exam_hubs/g) ?? []).length).toBe(1);
    expect((sql.match(/WHERE NOT EXISTS \(SELECT 1 FROM question_banks/g) ?? []).length).toBe(1);
    expect((sql.match(/WHERE NOT EXISTS \(SELECT 1 FROM questions WHERE fingerprint/g) ?? []).length).toBe(50);
    expect((sql.match(/ON CONFLICT DO NOTHING;/g) ?? []).length).toBe(50);
    expect((sql.match(/AND NOT EXISTS \(SELECT 1 FROM question_sources/g) ?? []).length).toBe(50);
  });

  it("migration runner registers 0163 after 0162", () => {
    const runner = read("scripts/apply-release-migrations.mjs");
    expect(runner.indexOf("0163_minglun_113_1_civics_sprint.sql")).toBeGreaterThan(
      runner.indexOf("0162_minglun_113_1_civics.sql"),
    );
  });
});

describe("0163 sprint: student access (route auth)", () => {
  it("a logged-in non-admin can reach the hub and its questions (auth: user, no admin gate)", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toContain('path: "/exam-hubs/available", auth: "user"');
    expect(routes).toContain('path: "/exam-hubs/:id/questions", auth: "user"');
    expect(routes).toContain('path: "/exam-hubs/:id/timed-start", auth: "user"');
    expect(routes).toContain('path: "/exam-hubs/:id/timed-attempt", auth: "user"');
  });

  it("/exam-hubs/available returns questionCount per hub (published questions in the hub bank)", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toContain("questionCount");
    expect(routes).toContain("eq(questions.status, \"published\")");
    expect(routes).toContain("questionCount: hub.questionBankId ? (countByBank.get(hub.questionBankId) ?? 0) : 0");
  });

  it("/exam-hubs/:id/questions returns images from question metadata (default []) and no answers", () => {
    const routes = read("src/server/routes/exam-hub-routes.ts");
    expect(routes).toContain("metadata");
    expect(routes).toContain("images");
    // The student response carries stem/options/points only — answer,
    // explanation and metadata never leave the server.
    const block = routes.slice(routes.indexOf('path: "/exam-hubs/:id/questions"'), routes.indexOf('path: "/exam-hubs/:id/timed-attempt"'));
    expect(block).not.toContain("answer: question.answer");
    expect(block).not.toContain("explanation");
  });

  it("/ielts, /toeic and /reading/passages stay admin-gated", () => {
    const readingRoutes = read("src/server/routes/zone-reading-routes.ts");
    expect(readingRoutes).not.toContain('auth: "user"');
    expect(readingRoutes).toContain('path: "/reading/passages"');
    expect(readingRoutes).toContain('auth: "admin"');
    for (const zone of ["ielts", "toeic"]) {
      const layout = read(`src/app/(zones)/${zone}/layout.tsx`);
      expect(layout).toContain("getSession");
      expect(layout).toContain("isAdminRole");
      expect(layout).toContain(`<ZoneNotReady zone="${zone}"`);
    }
    // The reading civics category is gone: no student or admin can ask for it.
    expect(readingRoutes).not.toContain('"civics"');
    expect(read("src/components/ReadingSection.tsx")).not.toContain("civics");
  });

  it("the dashboard no longer links to the civics hub at all (pivot 2026-12-12: civics hidden)", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain('"/reading/passages');
    expect(dashboard).not.toContain('hub.formalScope?.subject === "公民"');
    expect(dashboard).not.toContain("civicsHub");
    expect(dashboard).not.toContain("今天不如來刷點");
  });
});

describe("0163 sprint: exam-hub page", () => {
  it("renders question images above the timed stem and preserves 題組 line breaks", () => {
    const page = read("src/app/(app)/exam-hubs/[id]/page.tsx");
    expect(page).toContain("images?: Array<{ src: string; alt: string }>");
    expect(page).toContain("timedQuestions[timedIndex].images");
    expect(page).toContain('onError={(event) => { (event.currentTarget as HTMLImageElement).style.display = "none"; }}');
    expect(page).toContain("whitespace-pre-wrap");
  });

  it("header is subject-neutral and never shows any 正式範圍 / 單字 text (no vocabulary on the hub)", () => {
    const page = read("src/app/(app)/exam-hubs/[id]/page.tsx");
    expect(page).not.toContain("Exam Hub / English Vocabulary");
    expect(page).toContain("今天想來點刷刷題");
    expect(page).not.toContain("正式範圍");
    expect(page).not.toContain("個單字");
    expect(page).toContain("限時段考共 ${timedQuestions.length} 題");
  });
});
