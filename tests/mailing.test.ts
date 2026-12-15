import { describe, expect, it } from "vitest";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { eq, ilike, inArray, sql } from "drizzle-orm";
import { db } from "@/db";
import { DEFAULT_MAILING_TEMPLATE_SCENARIOS, emailMessageLogs, jobQueue, mailingTemplates, users } from "@/db/schema";
import { INACTIVE_REMINDER_DISABLED_MESSAGE, runCronTask } from "@/server/queue";
import {
  DEFAULT_TEMPLATES,
  MAILING_EMAILS_PER_RUN_CAP,
  OLD_INACTIVITY_WARNING_BODY_HTML,
  OLD_INACTIVITY_WARNING_BODY_TEXT,
  OLD_INACTIVITY_WARNING_SUBJECT,
  assertNoDefaultTemplate,
  buildTemplateValues,
  ensureDefaultTemplates,
  flagForUser,
  generateTemplatePreview,
  htmlToText,
  inactivityTemplateNeedsUpgrade,
  listMailingTemplates,
  mailingHtmlShell,
  renderTemplate,
  resolveMailingRecipients,
  runMailingBulkSend,
  type MailingBulkSendRow,
  type MailingRecipientProfile,
  type MailingStore,
} from "@/server/mailing";
import { routes } from "@/server/routes/admin-routes";
import { fail } from "@/server/core";

const NOW = new Date("2026-12-13T12:00:00Z"); // 台北 2026-12-13 20:00
const DAY = 86_400_000;
const daysAgo = (n: number) => new Date(NOW.getTime() - n * DAY);

/* ---------------------------------------------------------- 旗標邏輯 */

describe("flagForUser", () => {
  const base = {
    lastLoginAt: daysAgo(40),
    lastSeenAt: null,
    createdAt: daysAgo(200),
    inactiveReminderCount: 0,
    inactiveFirstNotifiedAt: null as Date | null,
  };

  it("29 days inactive is not listed", () => {
    expect(flagForUser({ ...base, lastLoginAt: daysAgo(29) }, NOW)).toBe("active");
  });

  it("30 days inactive, never reminded, is a reminder candidate", () => {
    expect(flagForUser({ ...base, lastLoginAt: daysAgo(30) }, NOW)).toBe("reminder-candidate");
  });

  it("reminded 6 days ago is in-window", () => {
    expect(
      flagForUser({ ...base, inactiveReminderCount: 1, inactiveFirstNotifiedAt: daysAgo(6) }, NOW),
    ).toBe("in-window");
  });

  it("reminded 7 days ago is a deletion candidate (boundary day counts)", () => {
    expect(
      flagForUser({ ...base, inactiveReminderCount: 1, inactiveFirstNotifiedAt: daysAgo(7) }, NOW),
    ).toBe("deletion-candidate");
  });

  it("returns to active when the user came back after the reminder", () => {
    expect(
      flagForUser(
        {
          ...base,
          lastLoginAt: daysAgo(2),
          inactiveReminderCount: 2,
          inactiveFirstNotifiedAt: daysAgo(10),
        },
        NOW,
      ),
    ).toBe("active");
  });

  it("ignores a stale deletionScheduledAt left by the old auto job", () => {
    // 舊 job 殘留的排程不參與旗標計算：40 天未登入、從未手動提醒 → 待提醒，
    // 不是刪除候選人；已提醒 3 天 → 寬限期內。
    expect(flagForUser({ ...base }, NOW)).toBe("reminder-candidate");
    expect(
      flagForUser({ ...base, inactiveReminderCount: 1, inactiveFirstNotifiedAt: daysAgo(3) }, NOW),
    ).toBe("in-window");
  });
});

/* ---------------------------------------------------------- 範本渲染 */

describe("renderTemplate", () => {
  it("substitutes variables and HTML-escapes values", () => {
    const { rendered, missingVariables } = renderTemplate("嗨 {{name}}，連結：{{loginLink}}", {
      name: "<小明>&\"'",
      loginLink: "https://example.com/login?a=1&b=2",
    });
    expect(rendered).toContain("嗨 &lt;小明&gt;&amp;&quot;&#39;");
    expect(rendered).toContain("https://example.com/login?a=1&amp;b=2");
    expect(missingVariables).toEqual([]);
  });

  it("keeps unknown variables verbatim and reports them", () => {
    const { rendered, missingVariables } = renderTemplate("你好 {{name}}，{{unknown}} 留著", { name: "小明" });
    expect(rendered).toBe("你好 小明，{{unknown}} 留著");
    expect(missingVariables).toEqual(["unknown"]);
  });

  it("renders the login link as both button and plain text", () => {
    const { rendered } = renderTemplate('<a href="{{loginLink}}">登入</a><br>{{loginLink}}', {
      loginLink: "https://study-nova-psi.vercel.app/login",
    });
    expect(rendered).toContain('href="https://study-nova-psi.vercel.app/login"');
    expect(rendered).toContain("<br>https://study-nova-psi.vercel.app/login");
  });
});

describe("inactivity_warning default template", () => {
  const user = {
    displayName: "陳小明",
    novaId: "NV-ABCD-1234",
    email: "a@example.com",
    lastLoginAt: new Date("2026-11-01T08:00:00Z"),
    lastSeenAt: null,
    createdAt: new Date("2026-09-01T00:00:00Z"),
  };

  it("builds Taipei deadline (+7d) and last-active date", () => {
    const values = buildTemplateValues(user, {}, NOW);
    expect(values.deadlineDate).toBe("2026-12-20");
    expect(values.lastActiveDate).toBe("2026-11-01");
    expect(values.daysInactive).toBe("42");
    expect(values.loginLink).toBe("https://study-nova-psi.vercel.app/login");
  });

  it("renders the loud template: red banner, big deadline, login button, no auto-delete wording", () => {
    const template = DEFAULT_TEMPLATES.find((t) => t.scenario === "inactivity_warning")!;
    expect(template).toBeDefined();
    const values = buildTemplateValues(user, {}, NOW);
    const subject = renderTemplate(template.subject, values);
    const body = renderTemplate(template.body, values);
    expect(subject.rendered).toContain("2026-12-20");
    expect(body.rendered).toContain("帳號即將刪除");
    expect(body.rendered).toContain("請在 2026-12-20 前重新登入");
    expect(body.rendered).toContain("您的帳號已經 42 天沒有登入");
    expect(body.rendered).toContain("上次活動：2026-11-01");
    expect(body.rendered).toContain("可能會被永久刪除");
    expect(body.rendered).toContain("是否刪除由 StudyNova 管理員決定");
    expect(body.rendered).toContain("立即登入，保住我的帳號");
    expect(body.rendered).toContain('href="https://study-nova-psi.vercel.app/login"');
    expect(body.missingVariables).toEqual([]);
    // 文案紅線：不得暗示系統會自動刪除。
    expect(body.rendered).not.toContain("自動刪除");
    expect(body.rendered).not.toContain("系統將在");
  });

  it("wraps the body in the brand shell and derives plain text", () => {
    const html = mailingHtmlShell({ bodyHtml: "<p>嗨</p>" });
    expect(html).toContain("Study<span");
    expect(html).toContain("此信由 StudyNova 系統發送，請勿直接回覆。");
    expect(htmlToText("<p>第一行</p><p>第二行</p>")).toContain("第一行");
    expect(htmlToText("<p>第一行</p><p>第二行</p>")).toContain("第二行");
  });
});

/* --------------------------- 範本去重（靜態：seed／schema／SQL／頁面一致） */

describe("mailing template dedupe (static)", () => {
  const repoRoot = process.cwd();
  const schemaSrc = readFileSync(join(repoRoot, "src", "db", "schema", "mailing.ts"), "utf8");
  const migration0190 = readFileSync(join(repoRoot, "drizzle", "0190_mailing_default_template_unique.sql"), "utf8");
  const migration0233 = readFileSync(join(repoRoot, "drizzle", "0233_mailing_campaign.sql"), "utf8");
  const dedupeSql = readFileSync(join(repoRoot, "drizzle", "mailing_dedupe_default_templates.sql"), "utf8");
  const pageSrc = readFileSync(join(repoRoot, "src", "app", "admin", "mailing", "page.tsx"), "utf8");

  it("the 11 default scenarios agree across seed, schema, migration and dedupe SQL", () => {
    const seeded = [...DEFAULT_TEMPLATES.map((t) => t.scenario)].sort();
    expect([...DEFAULT_MAILING_TEMPLATE_SCENARIOS].sort()).toEqual(seeded);
    expect(seeded).toHaveLength(11);
    for (const scenario of seeded) {
      expect(schemaSrc).toContain(`"${scenario}"`);
      // 原 10 個在 0190；redesign_announcement 是第 11 個，在 0233 更新索引。
      if (scenario === "redesign_announcement") expect(migration0233).toContain(`'${scenario}'`);
      else expect(migration0190).toContain(`'${scenario}'`);
      expect(dedupeSql).toContain(`'${scenario}'`);
    }
    expect(migration0233).toContain("mailing_campaigns");
    expect(migration0233).toContain("mailing_campaign_recipients");
    expect(migration0233).toContain('REFERENCES "users"("id")');
    expect(migration0233).not.toContain('REFERENCES "users"("user_id")');
  });

  it("the schema has a partial unique index on scenario (not a plain unique index)", () => {
    expect(schemaSrc).toContain('uniqueIndex("mailing_templates_default_scenario_uq")');
    expect(schemaSrc).toContain("defaultMailingTemplateScenarioCondition");
    expect(migration0190).toContain('CREATE UNIQUE INDEX IF NOT EXISTS "mailing_templates_default_scenario_uq"');
    expect(migration0190).toContain('WHERE "scenario" IN (');
    // 不是整欄唯一：general／announcement／custom 不在判斷式內，照樣可以多筆。
    expect(migration0190).not.toContain("'general'");
    expect(migration0190).not.toContain("'announcement'");
    expect(migration0190).not.toContain("'custom'");
  });

  it("0190 says to run the dedupe cleanup first (the index fails on duplicates)", () => {
    expect(migration0190).toContain("mailing_dedupe_default_templates.sql");
    expect(migration0190).toContain("先跑");
    expect(dedupeSql).toContain("0190_mailing_default_template_unique.sql");
    expect(dedupeSql).toContain("BEFORE 0190");
  });

  it("dedupe SQL keeps the newest row per default scenario and never touches admin templates", () => {
    expect(dedupeSql).toContain("PARTITION BY scenario");
    expect(dedupeSql).toContain("ORDER BY updated_at DESC, created_at DESC");
    expect(dedupeSql).toContain("rn > 1");
    expect(dedupeSql).not.toContain("'general'");
    expect(dedupeSql).not.toContain("'announcement'");
    expect(dedupeSql).not.toContain("'custom'");
  });

  it("per-template preview lives inside the card (390px: fluid, scrollable, no shared box below the grid)", () => {
    // 預覽掛在卡片內：打同一支 generate endpoint，主旨＋缺少變數＋品牌 HTML 都在卡片裡。
    expect(pageSrc).toContain("templatePreviews[template.id]");
    expect(pageSrc).toContain("/admin/mailing/templates/${template.id}/generate");
    expect(pageSrc).toContain("主旨：{templatePreviews[template.id].subject}");
    expect(pageSrc).toContain("缺少變數：{templatePreviews[template.id].missingVariables.join(");
    expect(pageSrc).toContain("dangerouslySetInnerHTML={{ __html: templatePreviews[template.id].html }}");
    // 390px 不爆版：卡片與預覽框都是流式寬度，預覽框內部可捲動。
    expect(pageSrc).toContain("max-h-80 min-w-0 overflow-auto");
    // 格子下方共用的那個預覽框已經拿掉。
    expect(pageSrc).not.toContain("generateFor");
    expect(pageSrc).not.toContain("預覽渲染");
    expect(pageSrc).not.toContain("渲染預覽（");
  });
});

/* -------------------------------------------------- 品牌版式與範本庫 */

describe("branded email shell", () => {
  it("has the StudyNova logo, the Novi IP, the current palette and a formal footer", () => {
    const html = mailingHtmlShell({ bodyHtml: "<p>嗨</p>" });
    // LOGO（方形標誌，絕對網址）與 IP（Novi 頭像，絕對網址）
    expect(html).toContain("https://study-nova-psi.vercel.app/brand/studynova-logo-sn-mark.png");
    expect(html).toContain("https://study-nova-psi.vercel.app/brand/novi-stellar-avatar.png");
    expect(html).toContain('alt="StudyNova"');
    expect(html).toContain('alt="Novi"');
    // 文字字標（圖片被信箱擋住時仍看得到品牌）
    expect(html).toContain("Study<span");
    // 目前網站配色（白底、墨色字、青色主色），不是舊的深藍＋米色
    expect(html).toContain("#0e9f8a");
    expect(html).toContain("#1e293b");
    expect(html).not.toContain("#102940");
    expect(html).not.toContain("#f4ebdd");
    // 正式信尾：團隊署名＋聯絡方式＋請勿回覆
    expect(html).toContain("StudyNova 團隊 敬上");
    expect(html).toContain("r03259468@gmail.com");
    expect(html).toContain("此信由 StudyNova 系統發送，請勿直接回覆。");
  });
});

describe("DEFAULT_TEMPLATES (formal library)", () => {
  const demoValues: Record<string, string> = {
    name: "陳小明",
    novaId: "NV-ABCD-1234",
    email: "a@example.com",
    daysInactive: "42",
    lastActiveDate: "2026-11-01",
    deadlineDate: "2026-12-20",
    loginLink: "https://study-nova-psi.vercel.app/login",
    reason: "邀請獎勵",
    supportLink: "https://study-nova-psi.vercel.app/support",
    questionBankLink: "https://study-nova-psi.vercel.app/question-bank",
    paperTitle: "高一英文 第一次段考",
    paperInfo: "高一・上學期・第一次段考・80 題",
    examName: "第一次段考",
    examDate: "2026-12-27",
    proDays: "30",
    expiryDate: "2027-01-12",
    novaAmount: "100",
    festivalName: "農曆新年",
    maintenanceDate: "2026-12-16",
    maintenanceWindow: "凌晨 2:00–4:00（台北時間）",
    experienceLink: "https://study-nova-psi.vercel.app/experience/claim?preview=1",
    experienceCode: "SN-PRO-TESTONLY",
    claimDeadline: "請在 2027-01-12 前領取，逾期連結失效。",
  };

  it("has 11 templates with unique scenarios", () => {
    expect(DEFAULT_TEMPLATES).toHaveLength(11);
    const scenarios = DEFAULT_TEMPLATES.map((t) => t.scenario);
    expect(new Set(scenarios).size).toBe(11);
    for (const scenario of ["inactivity_warning", "welcome", "new_paper", "exam_reminder", "pro_notice", "study_reminder", "maintenance", "festival", "nova_reward", "invite_friends", "redesign_announcement"]) {
      expect(scenarios).toContain(scenario);
    }
  });

  it("every template is formal, substantial and renders with no missing variables", () => {
    for (const template of DEFAULT_TEMPLATES) {
      expect(template.name.trim()).not.toBe("");
      expect(template.subject.trim()).not.toBe("");
      expect(template.body.length).toBeGreaterThan(400);
      expect(template.body).toContain("{{name}}，您好：");
      expect(template.body).toContain("敬祝");
      const subject = renderTemplate(template.subject, demoValues);
      const body = renderTemplate(template.body, demoValues);
      expect(subject.missingVariables).toEqual([]);
      expect(body.missingVariables).toEqual([]);
      expect(body.rendered).not.toContain("{{");
      // 宣告的變數都要在主旨或內文裡真的用到
      for (const v of template.variables) {
        expect(template.subject.includes(`{{${v}}}`) || template.body.includes(`{{${v}}}`)).toBe(true);
      }
    }
  });

  it("no template implies automatic deletion", () => {
    for (const template of DEFAULT_TEMPLATES) {
      expect(template.body).not.toContain("自動刪除");
    }
  });
});

describe("inactivityTemplateNeedsUpgrade", () => {
  it("upgrades only the untouched old loud template (HTML or plain-text)", () => {
    expect(inactivityTemplateNeedsUpgrade({ subject: OLD_INACTIVITY_WARNING_SUBJECT, body: OLD_INACTIVITY_WARNING_BODY_HTML })).toBe(true);
    expect(inactivityTemplateNeedsUpgrade({ subject: OLD_INACTIVITY_WARNING_SUBJECT, body: OLD_INACTIVITY_WARNING_BODY_TEXT })).toBe(true);
    // 管理員改過內文就不覆寫
    expect(inactivityTemplateNeedsUpgrade({ subject: OLD_INACTIVITY_WARNING_SUBJECT, body: `${OLD_INACTIVITY_WARNING_BODY_HTML}<p>自訂</p>` })).toBe(false);
    expect(inactivityTemplateNeedsUpgrade({ subject: "自訂主旨", body: OLD_INACTIVITY_WARNING_BODY_HTML })).toBe(false);
    // 新版正式文案不需要再升級
    const current = DEFAULT_TEMPLATES.find((t) => t.scenario === "inactivity_warning")!;
    expect(inactivityTemplateNeedsUpgrade({ subject: current.subject, body: current.body })).toBe(false);
  });
});

describe("rendered sample email", () => {
  it("renders the full inactivity email with logo, IP, warning and formal body", () => {
    const template = DEFAULT_TEMPLATES.find((t) => t.scenario === "inactivity_warning")!;
    const user = { displayName: "陳小明", novaId: "NV-ABCD-1234", email: "a@example.com", lastLoginAt: new Date("2026-11-01T08:00:00Z"), lastSeenAt: null, createdAt: new Date("2026-09-01T00:00:00Z") };
    const values = buildTemplateValues(user, {}, NOW);
    const subject = renderTemplate(template.subject, values).rendered;
    const body = renderTemplate(template.body, values).rendered;
    const html = mailingHtmlShell({ bodyHtml: body });
    expect(subject).toContain("2026-12-20");
    expect(html).toContain("studynova-logo-sn-mark.png");
    expect(html).toContain("novi-stellar-avatar.png");
    expect(html).toContain("帳號即將刪除");
    expect(html).toContain("請在 2026-12-20 前重新登入");
    expect(html).toContain("您的帳號已經 42 天沒有登入");
    expect(html).toContain("敬祝 學業進步");
    expect(html).toContain("StudyNova 團隊 敬上");
    expect(html.length).toBeGreaterThan(2000);
    // 證據檔：WRITE_MAILING_SAMPLE=路徑 時把完整 HTML 寫出
    const out = process.env.WRITE_MAILING_SAMPLE;
    if (out) {
      mkdirSync(dirname(out), { recursive: true });
      writeFileSync(out, `<!-- subject: ${subject} -->\n${html}`);
    }
  });
});

/* ------------------------------------------------- bulk-send（記憶體 store） */

type MemUser = MailingRecipientProfile & { deletionScheduledAt: Date | null };

function makeUser(id: string, overrides: Partial<MemUser> = {}): MemUser {
  return {
    userId: id,
    email: `${id}@example.com`,
    displayName: `學生${id}`,
    novaId: `NV-${id.toUpperCase()}`,
    lastLoginAt: daysAgo(40),
    lastSeenAt: null,
    createdAt: daysAgo(200),
    inactiveReminderCount: 0,
    inactiveFirstNotifiedAt: null,
    deletionScheduledAt: new Date("2026-12-20T00:00:00Z"), // 舊自動排程殘留
    ...overrides,
  };
}

function makeBulkSend(overrides: Partial<MailingBulkSendRow> = {}): MailingBulkSendRow {
  return {
    id: "bulk-1",
    templateId: "tpl-1",
    scenario: "inactivity_warning",
    channel: "email",
    subject: DEFAULT_TEMPLATES[0].subject,
    body: DEFAULT_TEMPLATES[0].body,
    audience: "users",
    audienceIds: [],
    recipientIds: [],
    status: "queued",
    total: 0,
    sent: 0,
    failed: 0,
    skipped: 0,
    cap: MAILING_EMAILS_PER_RUN_CAP,
    error: "",
    createdBy: "admin-1",
    createdAt: NOW,
    updatedAt: NOW,
    completedAt: null,
    ...overrides,
  };
}

interface MemWorld {
  store: MailingStore;
  users: Map<string, MemUser>;
  row: MailingBulkSendRow;
  emailLogs: Array<{ recipient: string; status: string; metadata: Record<string, unknown> }>;
  sentCalls: Array<{ to: string; metadata: Record<string, unknown> }>;
  notifiedKeys: Set<string>;
  reminders: Array<{ userId: string; at: Date }>;
  failEmails: Set<string>;
}

function makeWorld(users: MemUser[], bulkSend: MailingBulkSendRow): MemWorld {
  const usersById = new Map(users.map((u) => [u.userId, u]));
  const row: MailingBulkSendRow = { ...bulkSend, total: bulkSend.recipientIds.length };
  const emailLogs: MemWorld["emailLogs"] = [];
  const sentCalls: MemWorld["sentCalls"] = [];
  const notifiedKeys = new Set<string>();
  const reminders: MemWorld["reminders"] = [];
  const failEmails = new Set<string>();
  const store: MailingStore = {
    async getBulkSend(id) {
      return id === row.id ? { ...row, recipientIds: [...row.recipientIds] } : null;
    },
    async setRunning(id) {
      if (id === row.id) row.status = "running";
    },
    async listSentEmailRecipients(bulkSendId) {
      return new Set(
        emailLogs
          .filter((l) => l.metadata.mailingBulkSendId === bulkSendId && l.status === "sent")
          .map((l) => l.recipient.toLowerCase()),
      );
    },
    async getRecipient(userId) {
      const u = usersById.get(userId);
      return u ? { ...u } : null;
    },
    async recordReminder(userId, at) {
      const u = usersById.get(userId);
      if (!u) return;
      u.inactiveFirstNotifiedAt = at;
      u.inactiveReminderCount += 1;
      u.deletionScheduledAt = null;
      reminders.push({ userId, at });
    },
    async updateBulkSend(id, patch) {
      if (id !== row.id) return;
      row.sent = patch.sent;
      row.failed = patch.failed;
      row.skipped = patch.skipped;
      row.status = patch.status;
      row.error = patch.error ?? "";
      row.completedAt = patch.completedAt ?? null;
    },
  };
  return { store, users: usersById, row, emailLogs, sentCalls, notifiedKeys, reminders, failEmails };
}

/** 模擬 sendAccountEmail：成功就寫一筆 sent log；failEmails 內的收件人回傳 sent:false。 */
function makeSendEmail(world: MemWorld) {
  return async (
    to: string,
    _message: { subject: string; html: string; text: string },
    meta: { actorId: string | null; kind: string; displayName: string; metadata: Record<string, unknown> },
  ) => {
    world.sentCalls.push({ to, metadata: meta.metadata });
    if (world.failEmails.has(to)) {
      world.emailLogs.push({ recipient: to, status: "failed", metadata: meta.metadata });
      return { sent: false, configured: true };
    }
    world.emailLogs.push({ recipient: to, status: "sent", metadata: meta.metadata });
    return { sent: true, configured: true };
  };
}

/** 模擬 notify：dedupeKey 重複回傳 false（靠 notif_dedupe_uq 冪等）。 */
function makeSendNotification(world: MemWorld) {
  return async (input: { userId: string; dedupeKey?: string }) => {
    if (input.dedupeKey && world.notifiedKeys.has(input.dedupeKey)) return false;
    if (input.dedupeKey) world.notifiedKeys.add(input.dedupeKey);
    return true;
  };
}

describe("runMailingBulkSend (in-memory store)", () => {
  it("sends one log per recipient and records the manual reminder on success", async () => {
    const users = [makeUser("u1"), makeUser("u2"), makeUser("u3")];
    const world = makeWorld(users, makeBulkSend({ recipientIds: ["u1", "u2", "u3"] }));
    const result = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(result.status).toBe("done");
    expect(result.sent).toBe(3);
    expect(result.failed).toBe(0);
    expect(result.skipped).toBe(0);
    expect(world.row.status).toBe("done");
    expect(world.emailLogs).toHaveLength(3);
    expect(world.emailLogs.every((l) => l.status === "sent")).toBe(true);
    expect(world.emailLogs[0].metadata).toEqual({ mailingBulkSendId: "bulk-1", templateId: "tpl-1", scenario: "inactivity_warning" });
    // 提醒紀錄：次數 +1、首次提醒時間＝寄送時間、舊自動排程殘留清為 null。
    for (const u of users) {
      const after = world.users.get(u.userId)!;
      expect(after.inactiveReminderCount).toBe(1);
      expect(after.inactiveFirstNotifiedAt).toEqual(NOW);
      expect(after.deletionScheduledAt).toBeNull();
    }
    expect(world.reminders).toHaveLength(3);
  });

  it("a single failure does not stop the batch, and no reminder is recorded for the failed recipient", async () => {
    const users = [makeUser("u1"), makeUser("u2"), makeUser("u3")];
    const world = makeWorld(users, makeBulkSend({ recipientIds: ["u1", "u2", "u3"] }));
    world.failEmails.add("u2@example.com");
    const result = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(result.status).toBe("done");
    expect(result.sent).toBe(2);
    expect(result.failed).toBe(1);
    expect(world.sentCalls.map((c) => c.to)).toEqual(["u1@example.com", "u2@example.com", "u3@example.com"]);
    expect(world.users.get("u2")!.inactiveReminderCount).toBe(0);
    expect(world.users.get("u2")!.inactiveFirstNotifiedAt).toBeNull();
    expect(world.users.get("u1")!.inactiveReminderCount).toBe(1);
    expect(world.users.get("u3")!.inactiveReminderCount).toBe(1);
  });

  it("is idempotent: a re-run after done sends nothing new", async () => {
    const users = [makeUser("u1"), makeUser("u2")];
    const world = makeWorld(users, makeBulkSend({ recipientIds: ["u1", "u2"] }));
    const sendEmail = makeSendEmail(world);
    const first = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail,
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(first.status).toBe("done");
    const second = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail,
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(second.detail).toBe("大量寄送 bulk-1 已完成，不重複寄送");
    expect(second.sent).toBe(2);
    expect(world.sentCalls).toHaveLength(2);
    expect(world.emailLogs.filter((l) => l.status === "sent")).toHaveLength(2);
  });

  it("is idempotent inside the loop: a lease-recovery re-run skips every already-sent recipient", async () => {
    const users = [makeUser("u1"), makeUser("u2")];
    const world = makeWorld(users, makeBulkSend({ recipientIds: ["u1", "u2"] }));
    await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    // 模擬第一次執行在標記 done 前當掉：queue lease 回收後重跑，狀態仍是 running。
    world.row.status = "running";
    const second = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(second.status).toBe("done");
    expect(second.skipped).toBe(2);
    expect(second.sent).toBe(2);
    expect(world.sentCalls).toHaveLength(2);
    expect(world.emailLogs.filter((l) => l.status === "sent")).toHaveLength(2);
  });

  it("notification dedupe: a re-run does not rebuild notifications", async () => {
    const users = [makeUser("u1"), makeUser("u2")];
    const world = makeWorld(users, makeBulkSend({ channel: "notification", scenario: "general", recipientIds: ["u1", "u2"] }));
    const sendNotification = makeSendNotification(world);
    const first = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification,
      notifyAdminsFn: async () => 0,
    });
    expect(first.sent).toBe(2);
    expect(world.notifiedKeys.size).toBe(2);
    world.row.status = "running";
    const second = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification,
      notifyAdminsFn: async () => 0,
    });
    expect(second.skipped).toBe(2);
    expect(second.sent).toBe(2);
    expect(world.notifiedKeys.size).toBe(2);
  });

  it("caps at 400 emails per run and resumes the rest without resending", async () => {
    const users = Array.from({ length: 500 }, (_, i) => makeUser(`u${i + 1}`));
    const world = makeWorld(users, makeBulkSend({ recipientIds: users.map((u) => u.userId) }));
    const sendEmail = makeSendEmail(world);
    const first = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail,
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(first.status).toBe("partial_capped");
    expect(first.sent).toBe(400);
    expect(first.capped).toBe(true);
    expect(first.detail).toContain("已達單輪上限 400");
    expect(first.detail).toContain("剩餘 100 人");
    expect(world.sentCalls).toHaveLength(400);
    // 隔天續寄：同一 bulkSendId 重新執行。
    const second = await runMailingBulkSend("bulk-1", {
      now: new Date(NOW.getTime() + DAY),
      store: world.store,
      sendEmail,
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(second.status).toBe("done");
    expect(second.sent).toBe(500);
    expect(second.skipped).toBe(400);
    expect(world.sentCalls).toHaveLength(500);
    expect(new Set(world.sentCalls.map((c) => c.to)).size).toBe(500);
  });

  it("resending a reminder resets the 7-day window", async () => {
    const user = makeUser("u1", { inactiveReminderCount: 1, inactiveFirstNotifiedAt: daysAgo(10) });
    const world = makeWorld([user], makeBulkSend({ recipientIds: ["u1"] }));
    const result = await runMailingBulkSend("bulk-1", {
      now: NOW,
      store: world.store,
      sendEmail: makeSendEmail(world),
      sendNotification: makeSendNotification(world),
      notifyAdminsFn: async () => 0,
    });
    expect(result.sent).toBe(1);
    const after = world.users.get("u1")!;
    expect(after.inactiveReminderCount).toBe(2);
    expect(after.inactiveFirstNotifiedAt).toEqual(NOW);
    expect(flagForUser(after, NOW)).toBe("in-window");
  });
});

/* ------------------------------------------------------ 路由層（admin） */

const sendEmailRoute = routes.find((r) => r.method === "POST" && r.path === "/admin/mailing/send-email") as unknown as {
  handler: (ctx: unknown) => Promise<unknown>;
};

function fakeAdminCtx(body: unknown) {
  return {
    req: new Request("http://localhost/admin/mailing/send-email", { method: "POST" }),
    params: {},
    query: new URLSearchParams(),
    user: { userId: "admin-1", displayName: "管理員", role: "admin" },
    ip: "127.0.0.1",
    json: async (schema: { safeParse: (v: unknown) => { success: boolean; data?: unknown; error?: { issues: Array<{ path: Array<string | number>; message: string }> } } }) => {
      const parsed = schema.safeParse(body);
      if (!parsed.success) {
        throw fail("REQ_VALIDATION", {
          message: parsed.error!.issues.map((i) => `${i.path.join(".") || "欄位"}：${i.message}`).join("；"),
        });
      }
      return parsed.data;
    },
    formData: async () => new FormData(),
    requireUser: () => ({ userId: "admin-1", displayName: "管理員", role: "admin" }),
  };
}

describe("mailing admin routes", () => {
  it("every /admin/mailing/* route requires admin auth", () => {
    const mailingRoutes = routes.filter((r) => r.path.startsWith("/admin/mailing/"));
    expect(mailingRoutes.length).toBeGreaterThanOrEqual(12);
    for (const r of mailingRoutes) expect(r.auth).toBe("admin");
  });

  it("SMTP unconfigured: POST /admin/mailing/send-email returns 400 and does not enqueue", async () => {
    const prevUser = process.env.SMTP_USER;
    const prevPass = process.env.SMTP_PASSWORD;
    delete process.env.SMTP_USER;
    delete process.env.SMTP_PASSWORD;
    try {
      await expect(
        sendEmailRoute.handler(
          fakeAdminCtx({ templateId: "11111111-1111-4111-8111-111111111111", audience: "all", audienceIds: [], userIds: [], variables: {}, confirm: true }),
        ),
      ).rejects.toMatchObject({ status: 400 });
    } finally {
      if (prevUser !== undefined) process.env.SMTP_USER = prevUser;
      if (prevPass !== undefined) process.env.SMTP_PASSWORD = prevPass;
    }
  });

  it("confirm !== true: POST /admin/mailing/send-email returns 400", async () => {
    await expect(
      sendEmailRoute.handler(
        fakeAdminCtx({ templateId: "11111111-1111-4111-8111-111111111111", audience: "all", audienceIds: [], userIds: [], variables: {}, confirm: false }),
      ),
    ).rejects.toMatchObject({ status: 400 });
  });
});

/* --------------------------- 收件人解析（scratch Postgres，否則跳過） */

// 回歸測試：只帶 userIds、不帶 audience 時，後端不得把 audience 預設解析成
// 全體使用者（舊預設 "all" 會讓「單一 Email／測試信」誤寄給所有人）。
// 執行方式：DATABASE_URL=<scratch> MAILING_SCRATCH_DATABASE_URL=<scratch> npx vitest run tests/mailing.test.ts
// 預設不跑（未設 MAILING_SCRATCH_DATABASE_URL 時跳過）。
const SCRATCH_URL = process.env.MAILING_SCRATCH_DATABASE_URL ?? "";
const describeScratch = SCRATCH_URL && process.env.DATABASE_URL === SCRATCH_URL ? describe : describe.skip;

describeScratch("resolveMailingRecipients (scratch Postgres)", () => {
  it("userIds-only (no audience) resolves to exactly those users, not all active users", async () => {
    const stamp = Date.now().toString(36);
    const mk = (tag: string) => ({
      novaId: `NV-MAIL-${stamp}-${tag}`,
      email: `mailing-${stamp}-${tag}@example.com`,
      passwordHash: "test-hash",
      displayName: `測試${tag}`,
    });
    const [u1, u2] = await db.insert(users).values([mk("u1"), mk("u2")]).returning({ userId: users.userId });
    const [u3] = await db.insert(users).values([mk("u3")]).returning({ userId: users.userId });
    try {
      const noAudience = await resolveMailingRecipients({ audience: undefined, audienceIds: [], userIds: [u1.userId] });
      expect(noAudience.ids).toEqual([u1.userId]);
      expect(noAudience.profiles).toHaveLength(1);
      expect(noAudience.profiles[0].email).toBe(`mailing-${stamp}-u1@example.com`);
      const explicitUsers = await resolveMailingRecipients({ audience: "users", audienceIds: [], userIds: [u1.userId, u2.userId] });
      expect(explicitUsers.ids).toEqual([u1.userId, u2.userId]);
      expect(explicitUsers.ids).not.toContain(u3.userId);
    } finally {
      await db.delete(users).where(inArray(users.userId, [u1.userId, u2.userId, u3.userId]));
    }
  });

  it("runCronTask('inactive_reminder') end-to-end: a past-due user gets no email and is not deleted", async () => {
    const stamp = Date.now().toString(36);
    const [pastDue] = await db
      .insert(users)
      .values({
        novaId: `NV-MAIL-${stamp}-pastdue`,
        email: `mailing-${stamp}-pastdue@example.com`,
        passwordHash: "test-hash",
        displayName: "久未登入",
        lastLoginAt: daysAgo(40),
        createdAt: daysAgo(200),
        deletionScheduledAt: new Date("2026-12-20T00:00:00Z"), // 舊自動排程殘留
      })
      .returning();
    try {
      const logsBefore = await db.select({ id: emailMessageLogs.id }).from(emailMessageLogs);
      const userBefore = (await db.select().from(users).where(eq(users.userId, pastDue.userId)))[0];
      const out = await runCronTask("inactive_reminder", `verify-${stamp}`);
      expect(out.deduped).toBe(false);
      expect(out.failed).toBe(0);
      // Enqueue-only: the cron request returns immediately and the
      // per-minute queue_drain executes the (no-op) handler later.
      expect(out.queued).toBe(true);
      const mine = out.results.find((r) => r.name === "inactive_reminder");
      expect(mine?.ok).toBe(true);
      expect(mine?.detail).toContain("已排入背景佇列");
      const logsAfter = await db.select({ id: emailMessageLogs.id }).from(emailMessageLogs);
      expect(logsAfter.length).toBe(logsBefore.length);
      const userAfter = (await db.select().from(users).where(eq(users.userId, pastDue.userId)))[0];
      expect(userAfter).toEqual(userBefore);
    } finally {
      await db.delete(users).where(eq(users.userId, pastDue.userId));
      await db.delete(jobQueue).where(eq(jobQueue.uniqueKey, `inactive_reminder:verify-${stamp}`));
    }
  });

  it("ensureDefaultTemplates: inserts the 11 defaults, never duplicates, upgrades only the untouched old inactivity template", async () => {
    const scenarios = DEFAULT_TEMPLATES.map((t) => t.scenario);
    // 從乾淨狀態開始（只清預設情境的範本，不動管理員自訂的）。
    await db.delete(mailingTemplates).where(inArray(mailingTemplates.scenario, scenarios));
    try {
      await ensureDefaultTemplates();
      let rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, scenarios));
      expect(rows).toHaveLength(11);
      // 再跑一次也不重複
      await ensureDefaultTemplates();
      rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, scenarios));
      expect(rows).toHaveLength(11);
      // 舊版大聲提醒（HTML 版）會被升級成正式版
      const current = DEFAULT_TEMPLATES.find((t) => t.scenario === "inactivity_warning")!;
      await db.delete(mailingTemplates).where(eq(mailingTemplates.scenario, "inactivity_warning"));
      await db.insert(mailingTemplates).values({ name: "不活躍提醒（大聲版）", scenario: "inactivity_warning", subject: OLD_INACTIVITY_WARNING_SUBJECT, body: OLD_INACTIVITY_WARNING_BODY_HTML, variables: ["name"] });
      await ensureDefaultTemplates();
      const upgraded = (await db.select().from(mailingTemplates).where(eq(mailingTemplates.scenario, "inactivity_warning")))[0];
      expect(upgraded.body).toBe(current.body);
      expect(upgraded.subject).toBe(current.subject);
      // 管理員改過的範本絕不覆寫
      await db.update(mailingTemplates).set({ body: "<p>管理員自訂內文</p>" }).where(eq(mailingTemplates.scenario, "inactivity_warning"));
      await ensureDefaultTemplates();
      const kept = (await db.select().from(mailingTemplates).where(eq(mailingTemplates.scenario, "inactivity_warning")))[0];
      expect(kept.body).toBe("<p>管理員自訂內文</p>");
      rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, scenarios));
      expect(rows).toHaveLength(11);
    } finally {
      await db.delete(mailingTemplates).where(inArray(mailingTemplates.scenario, scenarios));
    }
  });

  /* --------------------------- 範本去重（scratch Postgres） */

  const runSqlFile = async (rel: string) => {
    await db.execute(sql.raw(readFileSync(join(process.cwd(), rel), "utf8")));
  };

  const cleanTemplateTestRows = async () => {
    await db.delete(mailingTemplates).where(inArray(mailingTemplates.scenario, [...DEFAULT_MAILING_TEMPLATE_SCENARIOS]));
    await db.delete(mailingTemplates).where(ilike(mailingTemplates.name, "去重測試%"));
  };

  const createTemplateRoute = routes.find((r) => r.method === "POST" && r.path === "/admin/mailing/templates") as unknown as {
    handler: (ctx: unknown) => Promise<unknown>;
  };

  function fakeAdminCtxWithUser(adminId: string, body: unknown) {
    return {
      ...fakeAdminCtx(body),
      user: { userId: adminId, displayName: "管理員", role: "admin" },
      requireUser: () => ({ userId: adminId, displayName: "管理員", role: "admin" }),
    };
  }

  it("listMailingTemplates: one row per default scenario even with duplicates in the table", async () => {
    // 先拿掉唯一索引，才塞得進重複列（模擬清重複 SQL 跑之前的 live DB）。
    await db.execute(sql.raw(`DROP INDEX IF EXISTS "mailing_templates_default_scenario_uq"`));
    await cleanTemplateTestRows();
    const old = new Date("2026-12-01T00:00:00Z");
    const mid = new Date("2026-12-05T00:00:00Z");
    const latest = new Date("2026-12-10T00:00:00Z");
    const mk = (scenario: string, tag: string, at: Date) => ({
      name: `去重測試-${tag}`,
      scenario,
      subject: "主旨",
      body: "內文",
      variables: [] as string[],
      createdAt: at,
      updatedAt: at,
    });
    await db.insert(mailingTemplates).values([
      mk("welcome", "welcome-old", old),
      mk("welcome", "welcome-mid", mid),
      mk("welcome", "welcome-new", latest),
      mk("inactivity_warning", "warn-old", old),
      mk("inactivity_warning", "warn-new", latest),
      mk("general", "general-1", old),
      mk("general", "general-2", latest),
      mk("custom", "custom-1", mid),
    ]);
    try {
      const listed = await listMailingTemplates();
      const welcome = listed.filter((t) => t.scenario === "welcome");
      expect(welcome).toHaveLength(1);
      expect(welcome[0].name).toBe("去重測試-welcome-new");
      expect(listed.filter((t) => t.scenario === "inactivity_warning")).toHaveLength(1);
      expect(listed.filter((t) => t.scenario === "general")).toHaveLength(2);
      expect(listed.filter((t) => t.scenario === "custom")).toHaveLength(1);
    } finally {
      await cleanTemplateTestRows();
    }
  });

  it("ensureDefaultTemplates called concurrently creates no duplicates (0190 index in place)", async () => {
    await runSqlFile("drizzle/0190_mailing_default_template_unique.sql");
    const idx = await db.execute(
      sql.raw(`SELECT indexname FROM pg_indexes WHERE schemaname = 'public' AND indexname = 'mailing_templates_default_scenario_uq'`),
    );
    expect(idx.rows).toHaveLength(1);
    await cleanTemplateTestRows();
    try {
      await Promise.all(Array.from({ length: 5 }, () => ensureDefaultTemplates()));
      let rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, [...DEFAULT_MAILING_TEMPLATE_SCENARIOS]));
      expect(rows).toHaveLength(11);
      expect(new Set(rows.map((r) => r.scenario)).size).toBe(10);
      await ensureDefaultTemplates();
      rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, [...DEFAULT_MAILING_TEMPLATE_SCENARIOS]));
      expect(rows).toHaveLength(11);
    } finally {
      await cleanTemplateTestRows();
    }
  });

  it("POST /admin/mailing/templates rejects a second default-scenario row but allows general", async () => {
    const stamp = Date.now().toString(36);
    await ensureDefaultTemplates();
    const [admin] = await db
      .insert(users)
      .values({
        novaId: `NV-MAIL-${stamp}-admin`,
        email: `mailing-${stamp}-admin@example.com`,
        passwordHash: "test-hash",
        displayName: "管理員",
        role: "admin",
      })
      .returning({ userId: users.userId });
    try {
      // 預設情境已有一筆：400，叫管理員去編輯現有範本。
      let thrown: unknown;
      try {
        await createTemplateRoute.handler(
          fakeAdminCtxWithUser(admin.userId, { name: "再建一次", scenario: "inactivity_warning", subject: "x", body: "y", variables: [] }),
        );
      } catch (error) {
        thrown = error;
      }
      expect(thrown).toMatchObject({ status: 400 });
      expect(String((thrown as Error).message)).toContain("編輯現有範本");
      await expect(assertNoDefaultTemplate("inactivity_warning")).rejects.toMatchObject({ status: 400 });
      // general 不受限：連建兩筆都 201。
      const first = (await createTemplateRoute.handler(
        fakeAdminCtxWithUser(admin.userId, { name: "去重測試-general-1", scenario: "general", subject: "s", body: "b", variables: [] }),
      )) as Response;
      expect(first.status).toBe(201);
      const second = (await createTemplateRoute.handler(
        fakeAdminCtxWithUser(admin.userId, { name: "去重測試-general-2", scenario: "general", subject: "s", body: "b", variables: [] }),
      )) as Response;
      expect(second.status).toBe(201);
      await expect(assertNoDefaultTemplate("general")).resolves.toBeUndefined();
    } finally {
      await cleanTemplateTestRows();
      await db.delete(users).where(eq(users.userId, admin.userId));
    }
  });

  it("generateTemplatePreview renders the branded shell with demo variables filled", async () => {
    await ensureDefaultTemplates();
    try {
      const row = (await db.select().from(mailingTemplates).where(eq(mailingTemplates.scenario, "inactivity_warning")).limit(1))[0];
      expect(row).toBeDefined();
      const preview = await generateTemplatePreview(row.id, {});
      const deadline = preview.subject.match(/20\d\d-\d\d-\d\d/)?.[0];
      expect(deadline).toBeTruthy();
      expect(preview.missingVariables).toEqual([]);
      expect(preview.body).toContain(`請在 ${deadline} 前重新登入`);
      expect(preview.body).not.toContain("{{");
      expect(preview.html).toContain("studynova-logo-sn-mark.png");
      expect(preview.html).toContain("novi-stellar-avatar.png");
      expect(preview.html).toContain("帳號即將刪除");
      expect(preview.html).toContain("StudyNova 團隊 敬上");
    } finally {
      await cleanTemplateTestRows();
    }
  });

  it("dedupe cleanup SQL keeps the newest row per default scenario, leaves admin templates alone, and is idempotent", async () => {
    await db.execute(sql.raw(`DROP INDEX IF EXISTS "mailing_templates_default_scenario_uq"`));
    await cleanTemplateTestRows();
    const old = new Date("2026-12-01T00:00:00Z");
    const mid = new Date("2026-12-05T00:00:00Z");
    const latest = new Date("2026-12-10T00:00:00Z");
    const mk = (scenario: string, tag: string, at: Date) => ({
      name: `去重測試-${tag}`,
      scenario,
      subject: "主旨",
      body: "內文",
      variables: [] as string[],
      createdAt: at,
      updatedAt: at,
    });
    await db.insert(mailingTemplates).values([
      mk("welcome", "welcome-old", old),
      mk("welcome", "welcome-mid", mid),
      mk("welcome", "welcome-new", latest),
      mk("inactivity_warning", "warn-old", old),
      mk("inactivity_warning", "warn-new", latest),
      mk("general", "general-1", old),
      mk("general", "general-2", latest),
    ]);
    try {
      await runSqlFile("drizzle/mailing_dedupe_default_templates.sql");
      let rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, ["welcome", "inactivity_warning", "general"]));
      expect(rows.filter((r) => r.scenario === "welcome")).toHaveLength(1);
      expect(rows.find((r) => r.scenario === "welcome")?.name).toBe("去重測試-welcome-new");
      expect(rows.filter((r) => r.scenario === "inactivity_warning")).toHaveLength(1);
      expect(rows.filter((r) => r.scenario === "general")).toHaveLength(2);
      // 再跑一次：什麼都不刪。
      await runSqlFile("drizzle/mailing_dedupe_default_templates.sql");
      rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, ["welcome", "inactivity_warning", "general"]));
      expect(rows).toHaveLength(4);
      // 收尾：清完後把 0190 索引建回來，留給後面的測試一個乾淨狀態。
      await runSqlFile("drizzle/0190_mailing_default_template_unique.sql");
      const idx = await db.execute(
        sql.raw(`SELECT indexname FROM pg_indexes WHERE schemaname = 'public' AND indexname = 'mailing_templates_default_scenario_uq'`),
      );
      expect(idx.rows).toHaveLength(1);
    } finally {
      await cleanTemplateTestRows();
    }
  });

  it("ensureDefaultTemplates still seeds when the 0190 index is not yet in the DB (42P10 fallback)", async () => {
    // 模擬程式先上線、0190 還沒跑的時間窗：ON CONFLICT 沒有仲裁目標會報
    // 42P10，seed 必須退回 check-then-insert 而不是讓管理頁 500。
    await db.execute(sql.raw(`DROP INDEX IF EXISTS "mailing_templates_default_scenario_uq"`));
    await cleanTemplateTestRows();
    try {
      await ensureDefaultTemplates();
      const rows = await db.select().from(mailingTemplates).where(inArray(mailingTemplates.scenario, [...DEFAULT_MAILING_TEMPLATE_SCENARIOS]));
      expect(rows).toHaveLength(11);
      expect(new Set(rows.map((r) => r.scenario)).size).toBe(10);
    } finally {
      await cleanTemplateTestRows();
      await runSqlFile("drizzle/0190_mailing_default_template_unique.sql");
    }
  });
});
