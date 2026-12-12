import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolveMaintenanceCompletionCopy } from "@/server/routes/admin-routes";

// 維護恢復公告（Wei 2026-12-11）：恢復完成公告要真的用管理員填的內容，
// 不能再寫死「StudyNova 維護完成」那一句。恢復表單是從維護中的
// service_control 預填的，沒改過的欄位送來的仍是維護文案——只有真的
// 改過／選了恢復預設的內容才用，否則退回原本的固定文案。
const adminSrc = readFileSync("src/server/routes/admin-routes.ts", "utf8");

const HARDCODED_TITLE = "StudyNova 維護完成";
const HARDCODED_BODY = "網站維護已完成，所有主要功能現在可以正常使用。感謝你的耐心等候。";

// 開始維護時用「更新」預設寫進去的文案（stored = 維護中的 service_control）。
const STORED = {
  storedTitle: "系統更新中",
  storedDescription: "StudyNova 目前正在進行系統更新，暫時無法使用。",
  storedMessage: "更新完成後會自動通知。",
};

describe("resolveMaintenanceCompletionCopy: restore with admin content", () => {
  it("uses the 更新 preset title + description when the admin picks it on restore", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "StudyNova 已更新完成",
      description: "網站已更新完成，恢復正常服務。",
      message: "更新完成，歡迎回來繼續學習！",
      ...STORED,
    });
    expect(result).toEqual({ title: "StudyNova 已更新完成", body: "網站已更新完成，恢復正常服務。" });
  });

  it("uses the 搶救 preset title + description when the admin picks it on restore", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "網站已搶救完成",
      description: "網站已搶救完成，恢復正常服務。維護期間造成不便，敬請見諒。",
      message: "網站已恢復，歡迎回來繼續學習！",
      ...STORED,
    });
    expect(result).toEqual({
      title: "網站已搶救完成",
      body: "網站已搶救完成，恢復正常服務。維護期間造成不便，敬請見諒。",
    });
  });

  it("uses admin-typed title + description verbatim when they differ from the stored maintenance copy", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "今晚九點已全數恢復",
      description: "資料庫升級完成，比預期提早兩小時恢復。",
      message: "謝謝大家等候。",
      ...STORED,
    });
    expect(result).toEqual({ title: "今晚九點已全數恢復", body: "資料庫升級完成，比預期提早兩小時恢復。" });
  });

  it("uses the edited description even when the title was left untouched", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "系統更新中",
      description: "更新完成，全部功能恢復正常。",
      message: "更新完成後會自動通知。",
      ...STORED,
    });
    expect(result).toEqual({ title: HARDCODED_TITLE, body: "更新完成，全部功能恢復正常。" });
  });
});

describe("resolveMaintenanceCompletionCopy: fallback to the hardcoded text", () => {
  it("falls back to the hardcoded title + body when the admin changed nothing (form still holds the maintenance copy)", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "系統更新中",
      description: "StudyNova 目前正在進行系統更新，暫時無法使用。",
      message: "更新完成後會自動通知。",
      ...STORED,
    });
    expect(result).toEqual({ title: HARDCODED_TITLE, body: HARDCODED_BODY });
  });

  it("falls back when the submitted values are the zod schema defaults (client omitted the keys)", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "系統施工中",
      description: "StudyNova 目前正在進行系統維護與更新，暫時無法使用。",
      message: "請稍後再回來看看！",
      storedTitle: "系統更新中",
      storedDescription: "StudyNova 目前正在進行系統更新，暫時無法使用。",
      storedMessage: "更新完成後會自動通知。",
    });
    expect(result).toEqual({ title: HARDCODED_TITLE, body: HARDCODED_BODY });
  });

  it("falls back to the hardcoded body when description is empty and message is unchanged", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "StudyNova 已更新完成",
      description: "",
      message: "更新完成後會自動通知。",
      ...STORED,
    });
    expect(result).toEqual({ title: "StudyNova 已更新完成", body: HARDCODED_BODY });
  });

  it("uses the edited message as the body when description is empty but the message was changed", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "StudyNova 已更新完成",
      description: "",
      message: "都修好了，回來吧！",
      ...STORED,
    });
    expect(result).toEqual({ title: "StudyNova 已更新完成", body: "都修好了，回來吧！" });
  });

  it("treats whitespace-only description and message as empty", () => {
    const result = resolveMaintenanceCompletionCopy({
      title: "   ",
      description: "   ",
      message: "  ",
      ...STORED,
    });
    expect(result).toEqual({ title: HARDCODED_TITLE, body: HARDCODED_BODY });
  });
});

describe("PATCH /admin/service-control restore: announcement carries the resolved copy", () => {
  it("resolves the completion copy from the submitted form + stored maintenance values", () => {
    expect(adminSrc).toContain("const completion = resolveMaintenanceCompletionCopy({");
    expect(adminSrc).toContain("title: body.title,");
    expect(adminSrc).toContain("description: body.description,");
    expect(adminSrc).toContain("message: body.message,");
    expect(adminSrc).toContain('storedTitle: typeof current.title === "string" ? current.title : "",');
    expect(adminSrc).toContain('storedDescription: typeof current.description === "string" ? current.description : "",');
    expect(adminSrc).toContain('storedMessage: typeof current.message === "string" ? current.message : "",');
  });

  it("inserts the announcement with the resolved title + body, not hardcoded text", () => {
    expect(adminSrc).toContain("title: completion.title, body: completion.body,");
    expect(adminSrc).not.toMatch(/db\.insert\(announcements\)\.values\(\{ title: "StudyNova 維護完成"/);
  });

  it("the in-site notification still reads the inserted announcement title + body, so it carries the admin content too", () => {
    expect(adminSrc).toContain("title: `📢 ${announcement.title}`, body: announcement.body,");
  });

  it("the hardcoded text survives only as the fallback constants", () => {
    expect(adminSrc).toContain('const MAINTENANCE_COMPLETION_TITLE = "StudyNova 維護完成";');
    expect(adminSrc).toContain('const MAINTENANCE_COMPLETION_BODY = "網站維護已完成，所有主要功能現在可以正常使用。感謝你的耐心等候。";');
  });
});
