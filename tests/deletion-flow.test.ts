import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { deletionCountdownMs, deletionPhaseOf, DELETION_GRACE_DAYS } from "@/server/deletion-flow";
import { accountDeletedEmailTemplate, deriveEmailOrigin, preDeleteNoticeEmailTemplate } from "@/server/email";

const NOW = new Date("2026-12-15T12:00:00Z");
const DAY = 86_400_000;
const daysAgo = (n: number) => new Date(NOW.getTime() - n * DAY);

describe("deletionPhaseOf（待刪除階段）", () => {
  const base = { status: "warning", warningSentAt: daysAgo(3), deadlineAt: new Date(daysAgo(3).getTime() + 7 * DAY), lastLoginAt: daysAgo(40) };

  it("倒數中：警告後 3 天、未到期", () => {
    expect(deletionPhaseOf(base, NOW)).toBe("counting");
  });

  it("已到期：警告滿 7 天未回來 → 進待刪除清單等管理員決定（不自動刪）", () => {
    expect(deletionPhaseOf({ ...base, warningSentAt: daysAgo(7), deadlineAt: NOW }, NOW)).toBe("ready");
    expect(deletionPhaseOf({ ...base, warningSentAt: daysAgo(20), deadlineAt: daysAgo(13) }, NOW)).toBe("ready");
  });

  it("警告後重新登入 → returned（移出清單），即使已到期也不可刪", () => {
    expect(deletionPhaseOf({ ...base, warningSentAt: daysAgo(10), deadlineAt: daysAgo(3), lastLoginAt: daysAgo(1) }, NOW)).toBe("returned");
    expect(deletionPhaseOf({ ...base, status: "cancelled_login" }, NOW)).toBe("returned");
  });

  it("已寄刪除前通知 → notice_sent；取消／已刪除照實顯示", () => {
    expect(deletionPhaseOf({ ...base, status: "pre_delete_notice_sent", warningSentAt: daysAgo(8), deadlineAt: daysAgo(1) }, NOW)).toBe("notice_sent");
    expect(deletionPhaseOf({ ...base, status: "cancelled_admin" }, NOW)).toBe("cancelled");
    expect(deletionPhaseOf({ ...base, status: "deleted" }, NOW)).toBe("deleted");
  });

  it("寬限期沿用既有政策 7 天", () => {
    expect(DELETION_GRACE_DAYS).toBe(7);
    expect(deletionCountdownMs(new Date(NOW.getTime() + 2 * DAY), NOW)).toBe(2 * DAY);
  });
});

describe("deriveEmailOrigin（寄送紀錄自動／手動）", () => {
  it("有管理員 actor → manual；沒有 → automatic；明確指定優先", () => {
    expect(deriveEmailOrigin({ actorId: "admin-id" })).toBe("manual");
    expect(deriveEmailOrigin({ actorId: null })).toBe("automatic");
    expect(deriveEmailOrigin({})).toBe("automatic");
    expect(deriveEmailOrigin({ actorId: "admin-id", origin: "automatic" })).toBe("automatic");
  });
});

describe("刪除流程信件文案", () => {
  it("刪除前通知信：道歉、原因、30 分鐘內刪除、登入與客服連結", () => {
    const mail = preDeleteNoticeEmailTemplate({ displayName: "陳小明", reason: "久未登入" });
    expect(mail.subject).toContain("30 分鐘");
    expect(mail.text).toContain("很抱歉");
    expect(mail.text).toContain("刪除原因：久未登入");
    expect(mail.text).toContain("30 分鐘內被刪除");
    expect(mail.html).toContain("/login");
    expect(mail.html).toContain("StudyNova");
  });

  it("刪除完成信：已刪除帳號名稱＋註冊連結在下方", () => {
    const mail = accountDeletedEmailTemplate({ displayName: "陳小明", novaId: "NV-TEST-0001", reason: "久未登入" });
    expect(mail.text).toContain("已刪除帳號名稱：陳小明");
    expect(mail.text).toContain("/register");
    expect(mail.html).toContain("已刪除帳號名稱");
    expect(mail.html.indexOf("陳小明")).toBeLessThan(mail.html.indexOf("/register"));
  });

  it("名稱含 HTML 字元會被 escape，不會破版或注入", () => {
    const mail = accountDeletedEmailTemplate({ displayName: "<script>x</script>", novaId: "NV-1", reason: "" });
    expect(mail.html).not.toContain("<script>x</script>");
    expect(mail.html).toContain("&lt;script&gt;");
  });
});

describe("drizzle/0232 SQL 防呆", () => {
  const sqlText = readFileSync(join(process.cwd(), "drizzle/0232_email_origin_deletion_cases.sql"), "utf8");

  it("外鍵用 users(id)，絕不用 users(user_id)", () => {
    expect(sqlText).toContain("REFERENCES users(id)");
    expect(sqlText).not.toContain("REFERENCES users(user_id)");
  });

  it("可重跑：IF NOT EXISTS ＋ ON CONFLICT DO NOTHING", () => {
    expect(sqlText).toContain("ADD COLUMN IF NOT EXISTS");
    expect(sqlText).toContain("CREATE TABLE IF NOT EXISTS");
    expect(sqlText).toContain("ON CONFLICT");
    expect(sqlText).toContain("DO NOTHING");
  });
});
