import { describe, expect, it } from "vitest";
import { accountEmailTemplate, brandedEmailShell, cleanEmailBodyHtml } from "@/server/email";
import { DEFAULT_TEMPLATES, htmlToText, renderTemplate } from "@/server/mailing";

const LONG_CLAIM =
  "https://study-nova-psi.vercel.app/experience/claim?c=11111111-2222-3333-4444-555555555555&r=66666666-7777-8888-9999-000000000000&t=AbCdEfGhIjKlMnOpQrStUvWxYz0123456789";

describe("cleanEmailBodyHtml (fallback link kept, small + wrapped)", () => {
  it("keeps the fallback claim URL visible but small and wrapped", () => {
    const out = cleanEmailBodyHtml(
      `<p>若按鈕無法使用，請將下方連結貼到瀏覽器：<br>${LONG_CLAIM}</p>`,
    );
    expect(out).toContain("按鈕打不開時，複製下方備用連結到瀏覽器：");
    expect(out).toContain(`<a href="${LONG_CLAIM}"`);
    // 備用連結保留可複製，但小字＋自動換行，不攤滿畫面
    expect(out).toContain("font-size:11px");
    expect(out).toContain("word-break:break-all");
    expect(out).toContain(`>${LONG_CLAIM}</a>`);
  });

  it("keeps bare fallback URLs small/wrapped and leaves button hrefs untouched", () => {
    const out = cleanEmailBodyHtml(
      `<a href="https://study-nova-psi.vercel.app/login">立即登入</a><p>https://study-nova-psi.vercel.app/question-bank</p><p>https://study-nova-psi.vercel.app/support</p>`,
    );
    expect(out).toContain(">立即登入</a>");
    expect(out).toContain(">https://study-nova-psi.vercel.app/question-bank</a>");
    expect(out).toContain(">https://study-nova-psi.vercel.app/support</a>");
    expect(out).toContain("word-break:break-all");
    expect(out.match(/href="https:\/\/study-nova-psi\.vercel\.app\/login"/g)).toHaveLength(1);
  });

  it("shell declares light color-scheme and mobile padding rules", () => {
    const html = brandedEmailShell({ bodyHtml: `<p>${LONG_CLAIM}</p>` });
    expect(html).toContain('name="color-scheme" content="light"');
    expect(html).toContain("@media only screen and (max-width:600px)");
    expect(html).toContain("word-break:break-all");
    expect(html).toContain(`>${LONG_CLAIM}</a>`);
  });
});

describe("default templates keep a clean fallback link", () => {
  it("fallback link lines are labelled as backup links", () => {
    for (const t of DEFAULT_TEMPLATES) {
      expect(t.body).not.toContain("請將下方連結貼到瀏覽器");
      if (/\{\{\w*Link\}\}/.test(t.body.replace(/href="\{\{\w*Link\}\}"/g, ""))) {
        expect(t.body).toContain("備用連結");
      }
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
    // 備用連結保留（小字換行），按鈕打不開時可複製
    expect(html).toContain("備用連結");
    expect(html).toContain("word-break:break-all");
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
