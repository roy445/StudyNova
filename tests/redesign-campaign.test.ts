import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import {
  campaignRates,
  campaignRecipientsCsv,
  claimDeadlineText,
  parseExperienceInput,
  validateExperienceCoupon,
} from "@/lib/redesign-campaign";
import { DEFAULT_TEMPLATES, renderTemplate, runMailingBulkSend, type MailingStore } from "@/server/mailing";

/* 大改版全員信：體驗連結解析／驗證、成效定義、範本文案、逐人追蹤寄送。 */

describe("parseExperienceInput", () => {
  it("accepts Wei's own coupon link, relative link and bare code", () => {
    expect(parseExperienceInput("https://study-nova-psi.vercel.app/profile?tab=pro&coupon=sn-pro-abcd1234")).toEqual({
      ok: true, code: "SN-PRO-ABCD1234", source: "link",
    });
    expect(parseExperienceInput("/profile?tab=pro&coupon=SN-PRO-ABCD1234")).toEqual({
      ok: true, code: "SN-PRO-ABCD1234", source: "link",
    });
    expect(parseExperienceInput(" sn-pro-abcd1234 ")).toEqual({ ok: true, code: "SN-PRO-ABCD1234", source: "code" });
  });

  it("rejects external links, links without a code, and empty input", () => {
    expect(parseExperienceInput("https://evil.example.com/profile?coupon=SN-PRO-X").ok).toBe(false);
    expect(parseExperienceInput("https://study-nova-psi.vercel.app/login").ok).toBe(false);
    expect(parseExperienceInput("").ok).toBe(false);
    expect(parseExperienceInput("!!!").ok).toBe(false);
  });
});

describe("validateExperienceCoupon", () => {
  const base = {
    kind: "pro", value: 30, maxRedemptions: 500, redeemedCount: 3,
    enabled: true, startsAt: new Date("2026-12-01T00:00:00Z"), endsAt: new Date("2027-01-15T00:00:00Z"),
  };
  const now = new Date("2026-12-15T00:00:00Z");

  it("passes a 30-day pro coupon with enough redemptions", () => {
    const result = validateExperienceCoupon(base, { recipientCount: 200, now });
    expect(result.ok).toBe(true);
    expect(result.remainingRedemptions).toBe(497);
  });

  it("blocks the single-use link-centre coupon for an all-registrants send", () => {
    const result = validateExperienceCoupon({ ...base, maxRedemptions: 1, redeemedCount: 0 }, { recipientCount: 200, now });
    expect(result.ok).toBe(false);
    expect(result.errors.join("")).toContain("還剩 1 人");
    expect(result.errors.join("")).toContain("可領人數至少 200 人");
  });

  it("blocks missing, non-pro, wrong-days, disabled and expired coupons", () => {
    expect(validateExperienceCoupon(null, { now }).ok).toBe(false);
    expect(validateExperienceCoupon({ ...base, kind: "nova" }, { now }).ok).toBe(false);
    expect(validateExperienceCoupon({ ...base, value: 7 }, { now }).ok).toBe(false);
    expect(validateExperienceCoupon({ ...base, enabled: false }, { now }).ok).toBe(false);
    expect(validateExperienceCoupon({ ...base, endsAt: new Date("2026-12-01T00:00:00Z") }, { now }).ok).toBe(false);
    expect(validateExperienceCoupon(base, { now, claimExpiresAt: new Date("2026-12-01T00:00:00Z") }).ok).toBe(false);
  });
});

describe("campaign rates and CSV", () => {
  it("rates use sent as denominator (sent rate uses recipients)", () => {
    const rates = campaignRates({ recipients: 200, sent: 180, failed: 20, opened: 90, clicked: 45, loggedInAfter: 60, claimed: 36 });
    expect(rates).toEqual({ sentRate: 90, openRate: 50, clickRate: 25, loginRate: 33.3, claimRate: 20, clickToClaimRate: 80 });
    expect(campaignRates({ recipients: 0, sent: 0, failed: 0, opened: 0, clicked: 0, loggedInAfter: 0, claimed: 0 }).openRate).toBeNull();
  });

  it("CSV has BOM, header and escaped cells", () => {
    const csv = campaignRecipientsCsv([{
      name: "陳,小明", novaId: "NV-1", email: "a@example.com", sendStatus: "sent",
      sentAt: "2026/12/15 20:00", openedAt: null, openCount: 0, clickedAt: null, clickCount: 0,
      firstLoginAfterAt: null, loginCountAfter: 0, claimedAt: "2026/12/15 21:00", claimedByNovaId: "NV-1",
    }]);
    expect(csv.startsWith("﻿姓名,Nova ID,Email")).toBe(true);
    expect(csv).toContain('"陳,小明"');
    expect(csv).toContain("領取30天時間");
  });

  it("claim deadline text never invents a date", () => {
    expect(claimDeadlineText(null, () => "2027-01-12")).toContain("以領取頁顯示為準");
    expect(claimDeadlineText(new Date(), () => "2027-01-12")).toContain("2027-01-12");
  });
});

describe("redesign announcement template", () => {
  const template = DEFAULT_TEMPLATES.find((t) => t.scenario === "redesign_announcement")!;

  it("exists, fits the admin editor body limit, and thanks early registrants", () => {
    expect(template).toBeTruthy();
    expect(template.body.length).toBeLessThan(10000);
    expect(template.subject).toContain("大改版");
    expect(template.body).toContain("很早期的時候就註冊");
    expect(template.body).toContain("30 天");
  });

  it("covers the real current features, honestly labelled", () => {
    for (const keyword of ["題庫大雜燴", "學測歷屆", "111–115", "模擬考", "聽力專區", "注意事項", "60 分鐘", "50 分鐘",
      "解析與評語", "AI 生成", "單字總匯", "PDF", "Nova", "簽到", "每月結算", "依年級", "寶箱", "Novi",
      "公告", "通知按鈕", "PRO 權限", "組合包", "主畫面", "新 Logo"]) {
      expect(template.body).toContain(keyword);
    }
    // 定位紅線與不編造：不用誇大詞、不寫學測級距、不寫死兌換碼。
    expect(template.body).not.toContain("強大讀書神器");
    expect(template.body).not.toContain("超強讀書學習網站");
    expect(template.body).not.toContain("級距");
    expect(template.body).not.toMatch(/SN-PRO-[A-Z0-9]{4,}/);
    expect(template.body).toContain("{{experienceLink}}");
    expect(template.body).toContain("{{experienceCode}}");
  });

  it("renders with per-recipient values and no missing variables", () => {
    const values = {
      name: "陳小明", experienceLink: "https://study-nova-psi.vercel.app/experience/claim?c=1&r=2&t=3",
      experienceCode: "SN-PRO-TEST", claimDeadline: "請在 2027-01-12 前領取，逾期連結失效。",
      questionBankLink: "https://study-nova-psi.vercel.app/question-bank",
      loginLink: "https://study-nova-psi.vercel.app/login",
      supportLink: "https://study-nova-psi.vercel.app/support",
    };
    const body = renderTemplate(template.body, values);
    expect(body.missingVariables).toEqual([]);
    expect(body.rendered).toContain("experience/claim?c=1&amp;r=2&amp;t=3");
  });
});

describe("runMailingBulkSend with campaign tracking", () => {
  it("sends per-recipient claim links + open pixel, logs campaignId, marks sent/failed", async () => {
    const template = DEFAULT_TEMPLATES.find((t) => t.scenario === "redesign_announcement")!;
    const marked: Array<[string, string]> = [];
    const store: MailingStore = {
      async getBulkSend() {
        return {
          id: "bulk-1", templateId: "tpl-1", scenario: "redesign_announcement", channel: "email",
          subject: template.subject, body: template.body, audience: "all", audienceIds: [],
          recipientIds: ["u1", "u2"], status: "queued", total: 2, sent: 0, failed: 0, skipped: 0,
          cap: 400, error: "", createdBy: "admin-1",
          createdAt: new Date(), updatedAt: new Date(), completedAt: null,
        } as Awaited<ReturnType<MailingStore["getBulkSend"]>>;
      },
      async setRunning() {},
      async listSentEmailRecipients() { return new Set<string>(); },
      async getRecipient(userId) {
        return {
          userId, email: `${userId}@example.com`, displayName: userId, novaId: `NV-${userId}`,
          lastLoginAt: null, lastSeenAt: null, createdAt: new Date("2026-09-01T00:00:00Z"),
          inactiveReminderCount: 0, inactiveFirstNotifiedAt: null,
        };
      },
      async recordReminder() {},
      async updateBulkSend() {},
      async getCampaignId() { return "campaign-1"; },
      async prepareCampaignLinks({ userId }) {
        return {
          experienceLink: `https://study-nova-psi.vercel.app/experience/claim?c=campaign-1&r=${userId}&t=tok-${userId}`,
          openPixelUrl: `https://study-nova-psi.vercel.app/api/v1/campaigns/experience/open?c=campaign-1&r=${userId}&t=tok-${userId}`,
          experienceCode: "SN-PRO-TEST",
          claimDeadline: "請在 2027-01-12 前領取，逾期連結失效。",
        };
      },
      async markCampaignSent(_campaignId, userId) { marked.push(["sent", userId]); },
      async markCampaignFailed(_campaignId, userId) { marked.push(["failed", userId]); },
    };
    const sentMail: Array<{ to: string; html: string; metadata: Record<string, unknown> }> = [];
    const result = await runMailingBulkSend("bulk-1", {
      store,
      sendEmail: async (to, message, meta) => {
        sentMail.push({ to, html: message.html, metadata: meta.metadata });
        return { sent: to.startsWith("u1"), configured: true };
      },
      sendNotification: async () => true,
      notifyAdminsFn: async () => 0,
      job: { variables: {} },
    });
    expect(result.sent).toBe(1);
    expect(result.failed).toBe(1);
    expect(sentMail[0].html).toContain("r=u1");
    expect(sentMail[0].html).toContain("campaigns/experience/open");
    expect(sentMail[0].html).toContain("SN-PRO-TEST");
    expect(sentMail[0].metadata.campaignId).toBe("campaign-1");
    expect(sentMail[1].html).toContain("r=u2");
    expect(marked).toEqual([["sent", "u1"], ["failed", "u2"]]);
  });

  it("refuses to send the redesign email without a campaign record", async () => {
    const store = {
      async getBulkSend() {
        return {
          id: "bulk-2", templateId: "tpl-1", scenario: "redesign_announcement", channel: "email",
          subject: "s", body: "b", audience: "all", audienceIds: [], recipientIds: ["u1"],
          status: "queued", total: 1, sent: 0, failed: 0, skipped: 0, cap: 400, error: "",
          createdBy: "admin-1", createdAt: new Date(), updatedAt: new Date(), completedAt: null,
        };
      },
      async setRunning() {},
      async listSentEmailRecipients() { return new Set<string>(); },
      async getRecipient() { return null; },
      async recordReminder() {},
      async updateBulkSend() {},
      async getCampaignId() { return null; },
    } as unknown as MailingStore;
    await expect(runMailingBulkSend("bulk-2", {
      store,
      sendEmail: async () => ({ sent: true, configured: true }),
      sendNotification: async () => true,
      notifyAdminsFn: async () => 0,
    })).rejects.toThrow("找不到活動紀錄");
  });
});

describe("campaign wiring (static)", () => {
  const root = process.cwd();
  const read = (path: string) => readFileSync(join(root, path), "utf8");

  it("admin send validates the experience link and creates the campaign before enqueue", () => {
    const admin = read("src/server/routes/admin-routes.ts");
    expect(admin).toContain("validateExperienceLink");
    expect(admin).toContain("createMailingCampaign");
    expect(admin).toContain("/admin/mailing/campaigns/validate-experience");
    expect(admin).toContain("/admin/mailing/campaigns/:id/stats");
    expect(admin).toContain("/admin/mailing/campaigns/:id/export.csv");
    expect(admin).toContain("maxRedemptions: body.maxRedemptions");
  });

  it("claim page prompts login/register with next, and shows PRO rights", () => {
    const page = read("src/app/experience/claim/page.tsx");
    expect(page).toContain("/login?next=");
    expect(page).toContain("/register?next=");
    expect(page).toContain("PRO_RIGHTS");
    expect(page).toContain("/campaigns/experience/claim");
  });

  it("login and coupon redeem feed campaign attribution", () => {
    expect(read("src/server/routes/auth-routes.ts")).toContain("recordCampaignLogin");
    expect(read("src/server/routes/economy-routes.ts")).toContain("markCampaignClaimedForCoupon");
    expect(read("src/server/router.ts")).toContain("campaign-routes");
  });

  it("SQL is re-run safe and FKs target users(id)", () => {
    const sql = read("drizzle/0233_mailing_campaign.sql");
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS");
    expect(sql).toContain('REFERENCES "users"("id")');
    expect(sql).not.toContain('REFERENCES "users"("user_id")');
    expect(sql).not.toContain("REFERENCES users(user_id)");
  });
});

import { expiryToMinutes } from "@/lib/redesign-campaign";
describe("claim capacity + expiry unit (Wei 2026-12-15)", () => {
  it("error shows total/redeemed/remaining/recipients/shortfall numbers", () => {
    const r = validateExperienceCoupon({ kind:"pro", value:30, maxRedemptions:1, redeemedCount:0, enabled:true, startsAt:null, endsAt:null }, { recipientCount:200, now:new Date() });
    expect(r.ok).toBe(false);
    expect(r.errors.join("")).toContain("總共可領 1 人");
    expect(r.errors.join("")).toContain("還差 199 人");
    expect(r.maxRedemptions).toBe(1); expect(r.recipientCount).toBe(200);
  });
  it("capacity greater than recipients passes", () => {
    expect(validateExperienceCoupon({ kind:"pro", value:30, maxRedemptions:500, redeemedCount:0, enabled:true, startsAt:null, endsAt:null }, { recipientCount:200, now:new Date() }).ok).toBe(true);
  });
  it("expiry accepts days or minutes", () => {
    expect(expiryToMinutes(30,"days")).toEqual({ok:true,minutes:43200});
    expect(expiryToMinutes(60,"minutes")).toEqual({ok:true,minutes:60});
    expect(expiryToMinutes(91,"days").ok).toBe(false);
    expect(expiryToMinutes(5,"minutes").ok).toBe(false);
  });
  it("link generator does not force capacity to 1 for specific audience", () => {
    const page = readFileSync(join(process.cwd(),"src/app/admin/mailing/page.tsx"),"utf8");
    expect(page).not.toContain('linkAudience === "all" ? (Number(linkForm.maxRedemptions)');
    expect(page).toContain("可領人數照你填的數字，不會被改成 1");
    expect(page).toContain('<option value="days">天</option>');
    expect(page).toContain('<option value="minutes">分鐘</option>');
  });
});
