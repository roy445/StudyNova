import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";
const page = readFileSync(join(process.cwd(), "src/app/admin/mailing/page.tsx"), "utf8");
describe("寄件專區分類去重", () => {
  it("五個分類", () => { for (const l of ["✉️ 寄信","📄 範本與文案","🔗 連結產生器","👥 名單與待刪除","🧾 紀錄與成效"]) expect(page).toContain(l); });
  it("重複只留一個", () => {
    expect(page).not.toContain('title="連結與郵件紀錄"');
    expect(page).not.toContain('title="產生密碼重設連結"');
    expect(page.split("建立大聲版提醒範本").length - 1).toBeLessThanOrEqual(2);
  });
  it("連結可選全部人或指定對象", () => {
    expect(page).toContain("全部人（公開連結）");
    expect(page).toContain("指定對象（填 Email）");
    expect(page).toContain('linkAudience'); expect(page).not.toContain('linkAudience === "all" ? (Number(linkForm.maxRedemptions)');
  });
});
