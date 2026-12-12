import { beforeEach, describe, expect, it, vi } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const hoisted = vi.hoisted(() => ({
  notifyMock: vi.fn(),
  notifyAdminsMock: vi.fn(),
  adminLogMock: vi.fn(),
  grantMembershipMock: vi.fn(),
  sendAccountEmailMock: vi.fn(),
  dbState: {
    rowsByTable: new Map<unknown, unknown[]>(),
    insertedRow: null as unknown,
    claimedRow: null as unknown,
    capturedInsert: null as unknown,
  },
}));

vi.mock("@/db", () => ({
  db: {
    select: () => ({
      from: (table: unknown) => ({
        where: () => ({
          limit: async () => hoisted.dbState.rowsByTable.get(table) ?? [],
          orderBy: () => ({ limit: async () => hoisted.dbState.rowsByTable.get(table) ?? [] }),
        }),
      }),
    }),
    insert: () => ({
      values: (v: unknown) => {
        hoisted.dbState.capturedInsert = v;
        return {
          onConflictDoUpdate: () => ({ returning: async () => [hoisted.dbState.insertedRow] }),
          returning: async () => [hoisted.dbState.insertedRow],
        };
      },
    }),
    update: () => ({
      set: () => ({ where: () => ({ returning: async () => [hoisted.dbState.claimedRow] }) }),
    }),
  },
}));
vi.mock("@/server/notify", () => ({ notify: hoisted.notifyMock, notifyAdmins: hoisted.notifyAdminsMock }));
vi.mock("@/server/economy", () => ({ adminLog: hoisted.adminLogMock, grantMembership: hoisted.grantMembershipMock }));
vi.mock("@/server/email", async (importOriginal) => {
  const orig = await importOriginal<typeof import("@/server/email")>();
  return { ...orig, sendAccountEmail: hoisted.sendAccountEmailMock };
});

import { routes, buildCustomerLetter, buildActivationCustomerMessage } from "@/server/routes/pro-renewal-routes";
import { proRenewalLetterEmailTemplate, PRO_RENEWAL_LETTER_SUBJECT } from "@/server/email";
import { memberships, proActivationLinks, proExtensionAudits, proRenewalRequests, users } from "@/db/schema";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const routesSrc = read("src/server/routes/pro-renewal-routes.ts");
const pageSrc = read("src/app/admin/pro-renewals/page.tsx");
const notifySrc = read("src/server/notify.ts");

function handlerBlock(source: string, path: string) {
  const start = source.indexOf(`path: "${path}"`);
  expect(start).toBeGreaterThan(-1);
  const end = source.indexOf("  }}),", start);
  expect(end).toBeGreaterThan(start);
  return source.slice(start, end);
}

function taipeiText(value: Date) {
  return value.toLocaleString("zh-TW", { timeZone: "Asia/Taipei" });
}

function findRoute(method: string, path: string) {
  const route = routes.find((item) => item.method === method && item.path === path) as any;
  expect(route).toBeDefined();
  return route;
}

beforeEach(() => {
  vi.clearAllMocks();
  hoisted.dbState.rowsByTable.clear();
  hoisted.dbState.insertedRow = null;
  hoisted.dbState.claimedRow = null;
  hoisted.dbState.capturedInsert = null;
});

describe("Item 1 — customer letter states the granted days and expiry", () => {
  it("extend with 30 days: letter says 30天 and expiry = base + 30d", () => {
    const base = new Date("2026-12-11T00:00:00Z");
    const expiresAt = new Date(base.getTime() + 30 * 86_400_000);
    const letter = buildCustomerLetter({ displayName: "小明", days: 30, expiresAt, feedback: "很好", note: "" });
    expect(letter).toContain("延長天數：30 天");
    expect(letter).toContain(`新到期時間為：${taipeiText(expiresAt)}`);
    expect(letter).not.toContain("3 天");
  });

  it("letter without a grant omits the days line instead of inventing one", () => {
    const letter = buildCustomerLetter({ displayName: "小明", days: null, expiresAt: new Date("2027-01-10T00:00:00Z"), feedback: "", note: "" });
    expect(letter).not.toContain("延長天數");
    expect(letter).toContain("新到期時間為：");
  });

  it("extend handler builds the letter from the same grant (days + new expiry)", () => {
    const block = handlerBlock(routesSrc, "/admin/pro-renewals/:userId/extend");
    expect(block).toContain("grantMembership({ userId: target.userId, days: body.days");
    expect(block).toContain("days: body.days, expiresAt: after?.expiresAt");
    expect(block).toContain("buildCustomerLetter(");
  });
});

describe("Item 1 — activation link days are admin-chosen end to end", () => {
  it("link message with 7 days states 7天, the 1-hour link validity, and the grant", () => {
    const linkExpiresAt = new Date(Date.now() + 60 * 60_000);
    const message = buildActivationCustomerMessage({ days: 7, linkExpiresAt, link: "https://example.com/profile?tab=pass&proActivation=abc" });
    expect(message).toContain("Nova Pro 7 天啟用連結");
    expect(message).toContain("有效期限為 1 小時");
    expect(message).toContain(`並於 ${taipeiText(linkExpiresAt)} 失效`);
    expect(message).toContain("延長 7 天");
    expect(message).not.toContain("3 天");
  });

  it("create-link handler stores and reports the admin-chosen days", async () => {
    hoisted.dbState.rowsByTable.set(users, [{ email: "student@example.com" }]);
    hoisted.dbState.insertedRow = { id: "link-1" };
    const route = findRoute("POST", "/admin/pro-activation-links");
    const before = Date.now();
    const response = await route.handler({
      requireUser: () => ({ userId: "admin-1" }),
      json: async () => ({ targetUserId: "00000000-0000-0000-0000-000000000001", baseUrl: "https://study-nova-psi.vercel.app", days: 7 }),
      ip: "127.0.0.1",
    });
    const stored = hoisted.dbState.capturedInsert as { days: number; expiresAt: Date };
    expect(stored.days).toBe(7);
    expect(stored.expiresAt.getTime() - before).toBeGreaterThan(55 * 60_000);
    expect(stored.expiresAt.getTime() - before).toBeLessThan(65 * 60_000);
    expect(response.days).toBe(7);
    expect(response.customerMessage).toContain("Nova Pro 7 天啟用連結");
    expect(response.customerMessage).toContain("延長 7 天");
    expect(hoisted.adminLogMock).toHaveBeenCalledWith(expect.objectContaining({ action: "membership.activation_link.create", reason: expect.stringContaining("7 天") }));
  });

  it("create-link schema defaults to 3 days and caps at 365", () => {
    const block = handlerBlock(routesSrc, "/admin/pro-activation-links");
    expect(block).toContain("days: z.number().int().min(1).max(365).default(3)");
    expect(block).toContain("days: body.days");
  });

  it("redeem with a 7-day link grants 7 days and notifies with 7天 + new expiry", async () => {
    const newExpiry = new Date("2027-01-18T00:00:00Z");
    hoisted.dbState.rowsByTable.set(proActivationLinks, [{ id: "link-1", tokenHash: "hash", targetUserId: "user-1", targetEmail: "", days: 7, expiresAt: new Date(Date.now() + 60 * 60_000), usedAt: null }]);
    hoisted.dbState.claimedRow = { id: "link-1" };
    hoisted.grantMembershipMock.mockResolvedValue([{ expiresAt: newExpiry }]);
    const route = findRoute("POST", "/membership/pro-activation/redeem");
    const response = await route.handler({
      requireUser: () => ({ userId: "user-1", email: "Student@Example.com" }),
      json: async () => ({ token: "t".repeat(64) }),
    });
    expect(response.activated).toBe(true);
    expect(hoisted.grantMembershipMock).toHaveBeenCalledWith(expect.objectContaining({ userId: "user-1", days: 7, action: "extend" }));
    expect(hoisted.notifyMock).toHaveBeenCalledWith(expect.objectContaining({ title: "✨ Nova Pro 7 天已啟用", body: `新到期日：${taipeiText(newExpiry)}` }));
  });

  it("no hardcoded 3天 remains in the renewal flow", () => {
    expect(routesSrc).not.toContain("Nova Pro 3 天");
    expect(routesSrc).not.toContain("days: 3");
    expect(pageSrc).not.toContain("建立 3 天一次性連結");
  });
});

describe("Item 2 — renewal-intent members sort first", () => {
  it("GET /admin/pro-renewals orders wantsRenewal first, then updatedAt desc, then name", () => {
    const block = handlerBlock(routesSrc, "/admin/pro-renewals");
    expect(block).toContain("wantsRenewal} DESC NULLS LAST");
    expect(block).toContain("updatedAt} DESC NULLS LAST");
    expect(block).toContain("asc(users.displayName)");
    const wants = block.indexOf("wantsRenewal} DESC NULLS LAST");
    const updated = block.indexOf("updatedAt} DESC NULLS LAST");
    const name = block.indexOf("asc(users.displayName)");
    expect(wants).toBeLessThan(updated);
    expect(updated).toBeLessThan(name);
  });

  it("admin page has an all / wants-renewal-only filter reusing ?status=pending", () => {
    expect(pageSrc).toContain("只看想續約");
    expect(pageSrc).toContain("`/admin/pro-renewals?status=${filter}`");
    expect(pageSrc).toContain('"pending"');
  });
});

describe("Item 3 — renewal submission notifies admins in-site", () => {
  it("notifyAdmins helper notifies every active admin/owner with a per-admin dedupe key", () => {
    expect(notifySrc).toContain("export async function notifyAdmins");
    expect(notifySrc).toContain("in ('admin', 'owner')");
    expect(notifySrc).toContain("`${input.dedupeKey}:${admin.userId}`");
  });

  it("POST /membership/renewal notifies the member AND the admins", async () => {
    const updatedAt = new Date("2026-12-11T12:00:00Z");
    hoisted.dbState.insertedRow = { userId: "user-1", wantsRenewal: true, reason: "想繼續用 Pro 刷題", updatedAt };
    const route = findRoute("POST", "/membership/renewal");
    await route.handler({
      requireUser: () => ({ userId: "user-1", displayName: "小明", email: "a@b.c" }),
      json: async () => ({ wantsRenewal: true, reason: "想繼續用 Pro 刷題", requestedFeatures: [], otherFeedback: "" }),
    });
    expect(hoisted.notifyMock).toHaveBeenCalledWith(expect.objectContaining({ userId: "user-1", title: "已收到 Nova Pro 續約意願" }));
    expect(hoisted.notifyAdminsMock).toHaveBeenCalledWith(expect.objectContaining({
      kind: "membership",
      title: "小明 想續約 Nova Pro",
      link: "/admin/pro-renewals",
      dedupeKey: `pro-renewal-admin:user-1:${updatedAt.getTime()}`,
    }));
    const adminCall = hoisted.notifyAdminsMock.mock.calls[0][0] as { body: string };
    expect(adminCall.body).toContain("想繼續用 Pro 刷題");
  });
});

describe("Item 4 — letter preview and backend send", () => {
  it("renewal letter email template: fixed subject, verbatim body, escaped html", () => {
    expect(PRO_RENEWAL_LETTER_SUBJECT).toBe("StudyNova Nova Pro 續約完成");
    const letter = "您好 小明：\n\n延長天數：30 天。\n<script>alert(1)</script>";
    const email = proRenewalLetterEmailTemplate({ displayName: "小明", letter });
    expect(email.subject).toBe("StudyNova Nova Pro 續約完成");
    expect(email.text).toBe(letter);
    expect(email.html).toContain("&lt;script&gt;");
    expect(email.html).not.toContain("<script>alert(1)</script>");
  });

  it("extend and draft endpoints return a preview (to / subject / body) matching the letter", () => {
    const extendBlock = handlerBlock(routesSrc, "/admin/pro-renewals/:userId/extend");
    expect(extendBlock).toContain("preview: { to: target.email, subject: PRO_RENEWAL_LETTER_SUBJECT, body: letter }");
    const draftBlock = handlerBlock(routesSrc, "/admin/pro-renewals/:userId/customer-letter");
    expect(draftBlock).toContain("preview: { to: target.email, subject: PRO_RENEWAL_LETTER_SUBJECT, body: letter }");
    // The draft only states days when the latest audit produced the current expiry.
    expect(draftBlock).toContain("auditMatchesCurrent");
    expect(draftBlock).toContain("const days = auditMatchesCurrent ? latestAudit!.days : null");
  });

  it("send-letter sends the exact previewed text and returns the real sent status", async () => {
    const letter = "您好 小明：\n\n延長天數：30 天。\n新到期時間為：2027/1/10 下午8:00:00。";
    hoisted.dbState.rowsByTable.set(users, [{ userId: "user-1", displayName: "小明", email: "student@example.com" }]);
    hoisted.sendAccountEmailMock.mockResolvedValue({ sent: true, configured: true, id: "msg-1" });
    const route = findRoute("POST", "/admin/pro-renewals/:userId/send-letter");
    const response = await route.handler({
      requireUser: () => ({ userId: "admin-1" }),
      params: { userId: "user-1" },
      json: async () => ({ letter }),
      ip: "127.0.0.1",
    });
    expect(response.sent).toBe(true);
    expect(response.subject).toBe("StudyNova Nova Pro 續約完成");
    expect(hoisted.sendAccountEmailMock).toHaveBeenCalledWith(
      "student@example.com",
      expect.objectContaining({ subject: "StudyNova Nova Pro 續約完成", text: letter }),
      expect.objectContaining({ actorId: "admin-1", kind: "pro_renewal_letter" }),
    );
    expect(hoisted.adminLogMock).toHaveBeenCalledWith(expect.objectContaining({ action: "membership.renewal_letter.send", targetId: "user-1" }));
  });

  it("send-letter reports a real failure instead of faking sent", async () => {
    hoisted.dbState.rowsByTable.set(users, [{ userId: "user-1", displayName: "小明", email: "student@example.com" }]);
    hoisted.sendAccountEmailMock.mockResolvedValue({ sent: false, configured: false, reason: "尚未設定 Gmail SMTP：SMTP_USER 與 SMTP_PASSWORD", code: "SMTP_NOT_CONFIGURED" });
    const route = findRoute("POST", "/admin/pro-renewals/:userId/send-letter");
    const response = await route.handler({
      requireUser: () => ({ userId: "admin-1" }),
      params: { userId: "user-1" },
      json: async () => ({ letter: "您好 小明：" }),
      ip: "127.0.0.1",
    });
    expect(response.sent).toBe(false);
    expect(response.reason).toContain("SMTP");
  });

  it("admin page previews to/subject/body, sends the previewed text, and keeps copy", () => {
    expect(pageSrc).toContain("客服信件預覽");
    expect(pageSrc).toContain("收件人：");
    expect(pageSrc).toContain("主旨：");
    expect(pageSrc).toContain("預覽內容與寄出內容完全一致");
    expect(pageSrc).toContain("`/admin/pro-renewals/${selected.user.userId}/send-letter`");
    expect(pageSrc).toContain("{ letter }");
    expect(pageSrc).toContain("寄出信件");
    expect(pageSrc).toContain("複製客服信件");
    expect(pageSrc).not.toContain("不會自動寄出");
  });

  it("admin page has a link-days input and a dynamic create-link label", () => {
    expect(pageSrc).toContain("啟用連結天數");
    expect(pageSrc).toContain("linkDays");
    expect(pageSrc).toContain("建立 {linkDays || \"3\"} 天一次性連結");
    expect(pageSrc).toContain("days: Number(linkDays)");
  });

  it("admin page new rows wrap instead of overflowing at 390px", () => {
    expect(pageSrc).toContain("flex flex-wrap gap-2");
    expect(pageSrc).toContain("sm:grid-cols-[1fr_auto]");
    expect(pageSrc).not.toContain("min-w-[");
  });
});
