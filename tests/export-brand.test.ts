// Export style overhaul (Wei 2026-12-14): shared brand, Chinese field
// labels, Taipei dates, vocab PDF labelled fields incl. 補充／小提點.
import { describe, expect, it } from "vitest";
import { EXPORT_BRAND, exportCellValue, exportFieldLabel, labelledExportRows } from "@/server/export-brand";
import { createExamVocabularyPdf } from "@/server/routes/exam-vocabulary-routes";

describe("export brand", () => {
  it("uses current mint brand name", () => {
    expect(EXPORT_BRAND.name).toBe("StudyNova 高中英文題庫");
    expect(EXPORT_BRAND.tealDark).toBe("FF0B7A6B");
  });

  it("labels raw fields in Chinese", () => {
    expect(exportFieldLabel("meaning")).toBe("中文意思");
    expect(exportFieldLabel("importantInfo")).toBe("補充／小提點");
    expect(exportFieldLabel("createdAt")).toBe("建立時間");
    expect(exportFieldLabel("unknownKey")).toBe("unknownKey");
  });

  it("renders dates in Taipei time and booleans in Chinese", () => {
    expect(exportCellValue(new Date("2026-12-14T00:00:00Z"))).toBe("2026/12/14 08:00:00");
    expect(exportCellValue(true)).toBe("是");
    expect(exportCellValue(null)).toBe("");
  });

  it("labelled rows carry Chinese headers", () => {
    const rows = labelledExportRows([{ word: "affect", meaning: "影響", createdAt: new Date("2026-12-14T00:00:00Z") }]);
    expect(rows[0]).toEqual({ 英文單字: "affect", 中文意思: "影響", 建立時間: "2026/12/14 08:00:00" });
  });

  it("vocab PDF renders with supplement/tips data", async () => {
    const set = { id: "00000000-0000-0000-0000-000000000001", title: "高一三段英文總單字", examLabel: "高一三段" } as never;
    const units = [{ id: "u1", title: "Unit 1" }] as never;
    const items = [
      {
        id: "i1", unitId: "u1", word: "affect", meaning: "影響", partOfSpeech: "動詞", phonetic: "/əˈfekt/",
        phrase: "affect the result", phraseMeaning: "影響結果",
        example: "Weather can affect the result.", exampleZh: "天氣會影響結果。",
        metadata: { importantInfo: "易混淆：affect 是動詞，effect 多為名詞。" },
      },
      {
        id: "i2", unitId: "u1", word: "specific", meaning: "特定的", partOfSpeech: "形容詞", phonetic: "",
        phrase: "", phraseMeaning: "", example: "", exampleZh: "", metadata: {},
      },
    ] as never;
    const pdf = await createExamVocabularyPdf(set, units, items);
    expect(pdf.subarray(0, 4).toString()).toBe("%PDF");
    expect(pdf.length).toBeGreaterThan(5000);
  });
});
