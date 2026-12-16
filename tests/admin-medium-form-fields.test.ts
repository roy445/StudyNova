import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";

// 後台表單欄位與後端對齊（medium 批次）：下拉選了要真的生效、
// 模板套用不殘留舊欄位、欄位標籤／單位／停用狀態要跟實際行為一致。
const ops = readFileSync("src/app/admin/ops/page.tsx", "utf8");
const support = readFileSync("src/app/admin/support/page.tsx", "utf8");
const analytics = readFileSync("src/app/admin/question-bank-analytics/page.tsx", "utf8");
const features = readFileSync("src/app/admin/features/page.tsx", "utf8");
const renewals = readFileSync("src/app/admin/pro-renewals/page.tsx", "utf8");
const releases = readFileSync("src/app/admin/releases/page.tsx", "utf8");

describe("ops 公告：狀態下拉、模板、對象", () => {
  it("儲存依內容狀態下拉，不再被按鈕寫死 draft/published", () => {
    expect(ops).toContain("const status = annForm.status");
    expect(ops).not.toContain('saveAnnouncement("draft")');
    expect(ops).not.toContain('saveAnnouncement("published")');
    expect(ops).toContain("已排程公告必須設定未來的開始時間");
  });
  it("模板套用從空白表單開始，不殘留上一則欄位", () => {
    expect(ops).toContain("applyAnnouncementTemplate");
    expect(ops).toContain("...EMPTY_ANN_FORM,\n      title: preset.title");
    expect(ops).not.toContain("setAnnForm({ ...annForm, title: preset.title");
  });
  it("對象含指定使用者／群組並要求 UUID 清單（後端 audience users/group）", () => {
    expect(ops).toContain('<option value="users">');
    expect(ops).toContain('<option value="group">');
    expect(ops).toContain("audienceIds");
  });
});

describe("ops 優惠碼：期限與單位", () => {
  it("有兌換期限欄位並送 endsAt，數值標籤依類型顯示單位", () => {
    expect(ops).toContain("兌換期限（台灣時間）");
    expect(ops).toContain("{ ...couponForm, endsAt }");
    expect(ops).toContain('pro: { label: "Nova Pro 天數", unit: "Pro 天數（天）", defaultValue: 7 }');
    expect(ops).toContain("COUPON_KINDS[kind].defaultValue");
  });
});

describe("ops 推播測試：範例下拉", () => {
  it("select 綁定 pushTemplate，不再寫死 custom；手動編輯回到自訂", () => {
    expect(ops).toContain("<Select value={pushTemplate}");
    expect(ops).not.toContain('<Select value="custom"');
    expect(ops).toContain('setPushTemplate("custom")');
  });
});

describe("ops AI 政策：欄位依策略", () => {
  it("考試模式強制禁止直接答案、直接答案策略停用提示程度", () => {
    expect(ops).toContain('disabled={policy.strategy === "exam" || policy.strategy === "direct"}');
    expect(ops).toContain('disabled={policy.strategy === "direct"}');
    expect(ops).toContain("AI_STRATEGY_HINT[policy.strategy]");
  });
});

describe("support 分類篩選", () => {
  it("含 account/weekly/membership/other，與後端分類一致", () => {
    for (const value of ["account", "weekly", "membership", "other"]) {
      expect(support).toContain(`<option value="${value}">`);
    }
  });
});

describe("題庫分析篩選", () => {
  it("年級／學期／段只在段考顯示，學測／聽力改年份篩選", () => {
    expect(analytics).toContain('category === "semester" && (<>');
    expect(analytics).toContain('(category === "gsat" || category === "listening") && years.length > 0');
    expect(analytics).toContain("paperYear(p.title) === year");
  });
});

describe("features 維護恢復與 PRO 額度", () => {
  it("施工中顯示恢復標籤且不顯示預計恢復時間", () => {
    expect(features).toContain('isRestoring ? "恢復公告標題" : "施工標題"');
    expect(features).toContain("{!isRestoring && <Field label=\"預計恢復時間");
  });
  it("僅 PRO 時免費每日額度停用並標示不適用", () => {
    expect(features).toContain("disabled={feature.proOnly}");
    expect(features).toContain("（僅 PRO，不適用）");
  });
});

describe("pro-renewals 天數欄位", () => {
  it("直接延長與連結天數分開說明且各自驗證 1–365", () => {
    expect(renewals).toContain("直接延長天數（天）");
    expect(renewals).toContain("啟用連結延長天數（天）");
    expect(renewals).toContain("互不影響、不會相加");
    expect(renewals).not.toContain("啟用後延長上面設定的天數");
  });
});

describe("releases 狀態／日期／啟用組合", () => {
  it("擋下排程無未來時間、排程未啟用、已發布配未來時間、封存仍啟用", () => {
    expect(releases).toContain("排程發布（SCHEDULED）必須設定未來的發布時間");
    expect(releases).toContain("到期也不會生效");
    expect(releases).toContain("請改選 SCHEDULED");
    expect(releases).toContain('enabled: releaseStatus === "ARCHIVED" ? false');
    expect(releases).toContain("排程發布時間必須在未來");
  });
});
