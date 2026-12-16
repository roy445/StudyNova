import { describe, expect, it } from "vitest";
import { accountEmailTemplate, brandedEmailShell, cleanEmailBodyHtml } from "@/server/email";
import { DEFAULT_TEMPLATES, htmlToText, renderTemplate } from "@/server/mailing";

const LONG_CLAIM =
  "https://study-nova-psi.vercel.app/experience/claim?c=11111111-2222-3333-4444-555555555555&r=66666666-7777-8888-9999-000000000000&t=AbCdEfGhIjKlMnOpQrStUvWxYz0123456789";

describe("cleanEmailBodyHtml (raw URL hiding)", () => {
  it("turns a bare long claim URL into a short labelled link", () => {
    const out = cleanEmailBodyHtml(
      `<p>若按鈕無法使用，請將下方連結貼到瀏覽器：<br>${LONG_CLAIM}</p>`,
    );
    expect(out).toContain("按鈕打不開時，點這裡：");
    expect(out).toContain(`<a href="${LONG_CLAIM}"`);
    expect(out).toContain(">開啟領取頁面</a>");
    // 原始網址只留在 href 裡，不再當文字印出來
    expect(out.replace(`href="${LONG_CLAIM}"`, "")).not.toContain("experience/claim?c=");
    expect(out).not.toContain("貼到瀏覽器");
  });

  it("labels login / question-bank / support links and leaves hrefs untouched", () => {
    const out = cleanEmailBodyHtml(
      `<a href="https://study-nova-psi.vercel.app/login">立即登入</a><p>https://study-nova-psi.vercel.app/question-bank</p><p>https://study-nova-psi.vercel.app/support</p>`,
    );
    expect(out).toContain(">立即登入</a>");
    expect(out).toContain(">開啟題庫大雜燴</a>");
    expect(out).toContain(">開啟客服中心</a>");
    expect(out.match(/href="https:\/\/study-nova-psi\.vercel\.app\/login"/g)).toHaveLength(1);
  });

  it("shell declares light color-scheme and mobile padding rules", () => {
    const html = brandedEmailShell({ bodyHtml: `<p>${LONG_CLAIM}</p>` });
    expect(html).toContain('name="color-scheme" content="light"');
    expect(html).toContain("@media only screen and (max-width:600px)");
    expect(html).toContain(">開啟領取頁面</a>");
  });
});

describe("default templates carry no raw-URL lines", () => {
  it("no template prints a bare {{...Link}} as text", () => {
    for (const t of DEFAULT_TEMPLATES) {
      expect(t.body).not.toContain("貼到瀏覽器");
      expect(t.body).not.toMatch(/<br>\{\{\w*Link\}\}/);
    }
  });

  it("redesign claim card keeps the code discreet with a do-not-forward note", () => {
    const t = DEFAULT_TEMPLATES.find((x) => x.scenario === "redesign_announcement")!;
    const body = renderTemplate(t.body, {
      name: "陳小明",
      experienceLink: LONG_CLAIM,
      experienceCode: "SN-PRO-TESTONLY",
      claimDeadline: "",
      questionBankLink: "https://study-nova-psi.vercel.app/question-bank",
      loginLink: "https://study-nova-psi.vercel.app/login",
      supportLink: "https://study-nova-psi.vercel.app/support",
    }).rendered;
    const html = brandedEmailShell({ bodyHtml: body });
    expect(html).toContain("備用兌換碼");
    expect(html).toContain("請勿轉傳");
    expect(html.replace(/href="[^"]*experience\/claim[^"]*"/g, "")).not.toContain("experience/claim?c=");
    // 純文字版仍要有完整網址，只看純文字也打得開
    expect(htmlToText(body)).toContain(LONG_CLAIM);
  });
});

describe("template copy matches purpose", () => {
  it("redesign email has no inactive-user copy and no register prompt", () => {
    const t = DEFAULT_TEMPLATES.find((x) => x.scenario === "redesign_announcement")!;
    expect(t.body).not.toContain("很久沒回來");
    expect(t.body).not.toContain("或註冊");
    expect(t.variables).not.toContain("loginLink");
  });

  it("cleaning strips the inactive copy from the stored old template", () => {
    const old = `<p>如果您很久沒回來了，帳號與學習紀錄都還在，從 <a href="https://study-nova-psi.vercel.app/login" style="color:#0e9f8a">登入頁</a> 回來就能接著用。使用上有任何問題，請聯絡我們。</p><p>點按鈕後登入（或註冊）即可領取。</p>`;
    const out = cleanEmailBodyHtml(old);
    expect(out).not.toContain("很久沒回來");
    expect(out).toContain("使用上有任何問題");
    expect(out).toContain("點按鈕後登入即可領取");
  });

  it("pro / nova / welcome copy only claims real rights and uses", () => {
    const pro = DEFAULT_TEMPLATES.find((x) => x.scenario === "pro_notice")!;
    expect(pro.body).not.toContain("優先處理");
    expect(pro.body).toContain("學習獎勵雙倍 Nova");
    const nova = DEFAULT_TEMPLATES.find((x) => x.scenario === "nova_reward")!;
    expect(nova.body).not.toContain("AI 學習功能");
    expect(nova.body).toContain("商店兌換");
    const welcome = DEFAULT_TEMPLATES.find((x) => x.scenario === "welcome")!;
    expect(welcome.body).toContain("英文題庫");
    expect(welcome.body).not.toContain("閱讀學習工具");
  });

  it("account inactivity warning never implies automatic deletion", () => {
    const mail = accountEmailTemplate({ kind: "inactivity_warning", displayName: "陳小明", link: "https://study-nova-psi.vercel.app/login" });
    expect(mail.html).toContain("是否刪除由 StudyNova 管理員決定");
    expect(mail.html).not.toContain("將會永久刪除");
    expect(mail.text).not.toContain("將會永久刪除");
  });
});
