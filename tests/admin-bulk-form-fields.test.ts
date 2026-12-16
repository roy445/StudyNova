import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import ts from "typescript";

// 批次操作表單欄位錯位回歸測試：
// (1) grant_pro / extend_pro 沒有「資格標題」欄位，title 又與通知／活躍稱號共用，
//     預設值還是通知標題「🎁 StudyNova 最新通知」，會直接變成 Pro 資格標題。
// (2) reset_quota 沒有功能欄位，但 set_unlimited 選過的 feature 會殘留並被送出，
//     靜默地只重設單一功能。
// (3) 封鎖天數標籤寫「留空或 0 代表永久」，但 days 是 number 且永遠送出，
//     0 會被後端 zod（days min 1）擋下，永久封鎖根本送不出去。
//
// 純函式（bulkFormForAction / buildBulkPayload）放在 page.tsx 內，
// 這裡把標記區間的原始碼轉譯後直接執行，測的是真實邏輯而不是字串比對；
// JSX 欄位標籤與綁定另外用原始碼斷言守住。

const root = process.cwd();
const pageSource = readFileSync(resolve(root, "src/app/admin/page.tsx"), "utf8");

type BulkForm = {
  action: string;
  reason: string;
  amount: number;
  days: string;
  feature: string;
  role: string;
  proTitle: string;
  activeTitle: string;
  notificationTitle: string;
  message: string;
  link: string;
};

type BulkPayload = {
  userIds: string[];
  action: string;
  reason: string;
  amount?: number;
  days?: number;
  feature?: string;
  role?: string;
  title?: string;
  message?: string;
  link?: string;
};

function loadBulkFormHelpers(): {
  bulkFormForAction: (action: string, reason?: string) => BulkForm;
  buildBulkPayload: (form: BulkForm, userIds: string[]) => { payload: BulkPayload } | { error: string };
} {
  const start = pageSource.indexOf("// bulk-form-helpers:start");
  const end = pageSource.indexOf("// bulk-form-helpers:end");
  if (start === -1 || end === -1 || end <= start) {
    throw new Error("page.tsx is missing the bulk-form-helpers markers");
  }
  const snippet = pageSource.slice(start, end);
  const { outputText } = ts.transpileModule(snippet, {
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 },
  });
  const factory = new Function(`${outputText}\nreturn { bulkFormForAction, buildBulkPayload };`);
  return factory();
}

const { bulkFormForAction, buildBulkPayload } = loadBulkFormHelpers();

function payloadOf(form: BulkForm): BulkPayload {
  const built = buildBulkPayload(form, ["user-1"]);
  if ("error" in built) throw new Error(`unexpected buildBulkPayload error: ${built.error}`);
  return built.payload;
}

describe("admin bulk form: Pro 資格標題與其他標題分開", () => {
  it("grant_pro / extend_pro 預設資格標題是 Pro 資格標題，不是通知標題", () => {
    for (const action of ["grant_pro", "extend_pro"]) {
      const form = bulkFormForAction(action);
      expect(form.proTitle).toBe("你收到一份 Nova Pro 資格");
      expect(form.proTitle).not.toContain("StudyNova 最新通知");
    }
  });

  it("三種標題各自獨立：活躍稱號預設留空（後端預設），通知標題保留自己的預設", () => {
    const form = bulkFormForAction("grant_active_title");
    expect(form.activeTitle).toBe("");
    expect(form.notificationTitle).toBe("🎁 StudyNova 最新通知");
    expect(form.proTitle).toBe("你收到一份 Nova Pro 資格");
  });

  it("grant_pro 送出的是資格標題，不帶殘留的通知／稱號／功能等無關欄位", () => {
    const form: BulkForm = {
      ...bulkFormForAction("grant_pro", "活動獎勵"),
      proTitle: "  段考衝刺 Pro 資格  ",
      activeTitle: "本月活躍學習者",
      notificationTitle: "🎁 StudyNova 最新通知",
      message: "不該送出的通知內容",
      link: "/dashboard",
      feature: "ai_chat",
      role: "admin",
      amount: 999,
    };
    const payload = payloadOf(form);
    expect(payload.title).toBe("段考衝刺 Pro 資格");
    expect(payload.days).toBe(30);
    expect(payload.feature).toBeUndefined();
    expect(payload.message).toBeUndefined();
    expect(payload.link).toBeUndefined();
    expect(payload.role).toBeUndefined();
    expect(payload.amount).toBeUndefined();
  });

  it("extend_pro 資格標題留空時不送 title，讓後端用預設標題", () => {
    const payload = payloadOf({ ...bulkFormForAction("extend_pro", "續約"), proTitle: "   " });
    expect(payload.title).toBeUndefined();
    expect(JSON.parse(JSON.stringify(payload))).not.toHaveProperty("title");
  });

  it("grant_active_title 送出的是活躍稱號，留空不送 title（不用通知標題冒充）", () => {
    const custom = payloadOf({
      ...bulkFormForAction("grant_active_title", "活躍獎勵"),
      activeTitle: "刷題達人",
      notificationTitle: "🎁 StudyNova 最新通知",
      proTitle: "你收到一份 Nova Pro 資格",
    });
    expect(custom.title).toBe("刷題達人");

    const blank = payloadOf({ ...bulkFormForAction("grant_active_title", "活躍獎勵"), activeTitle: "" });
    expect(blank.title).toBeUndefined();
    expect(JSON.parse(JSON.stringify(blank))).not.toHaveProperty("title");
  });

  it("send_notification 送出的仍是通知標題／內容／連結", () => {
    const payload = payloadOf({
      ...bulkFormForAction("send_notification", "公告"),
      proTitle: "你收到一份 Nova Pro 資格",
      activeTitle: "刷題達人",
    });
    expect(payload.title).toBe("🎁 StudyNova 最新通知");
    expect(payload.message).toBe("Novi 有一則新消息想告訴你！");
    expect(payload.link).toBe("/dashboard");
    expect(payload.days).toBeUndefined();
    expect(payload.feature).toBeUndefined();
  });
});

describe("admin bulk form: 切換操作時清掉無關欄位", () => {
  it("從 set_unlimited 切到 reset_quota，殘留的 feature 被清掉（留空＝全部）", () => {
    const previous: BulkForm = {
      ...bulkFormForAction("set_unlimited", "測試"),
      feature: "ai_chat",
      amount: 999,
      days: "7",
      proTitle: "自訂資格標題",
      notificationTitle: "自訂通知標題",
    };
    const next = bulkFormForAction("reset_quota", previous.reason);
    expect(next.feature).toBe("");
    expect(next.amount).toBe(100);
    expect(next.days).toBe("30");
    expect(next.proTitle).toBe("你收到一份 Nova Pro 資格");
    expect(next.notificationTitle).toBe("🎁 StudyNova 最新通知");
    // 操作原因是所有操作共用的，切換時保留。
    expect(next.reason).toBe("測試");
    expect(payloadOf(next).feature).toBeUndefined();
  });

  it("從通知切到 grant_pro，資格標題回到 Pro 預設，不沿用自訂通知標題", () => {
    const previous: BulkForm = {
      ...bulkFormForAction("send_notification", "公告"),
      notificationTitle: "自訂通知標題",
      message: "自訂內容",
    };
    const next = bulkFormForAction("grant_pro", previous.reason);
    expect(next.proTitle).toBe("你收到一份 Nova Pro 資格");
    expect(payloadOf(next).title).toBe("你收到一份 Nova Pro 資格");
  });
});

describe("admin bulk form: reset_quota 功能欄位", () => {
  it("feature 留空時不送 feature（重設全部），選了才只送該功能", () => {
    const all = payloadOf({ ...bulkFormForAction("reset_quota", "重置"), feature: "" });
    expect(all.feature).toBeUndefined();
    expect(JSON.parse(JSON.stringify(all))).not.toHaveProperty("feature");

    const one = payloadOf({ ...bulkFormForAction("reset_quota", "重置"), feature: "ai_chat" });
    expect(one.feature).toBe("ai_chat");
    expect(one.title).toBeUndefined();
    expect(one.days).toBeUndefined();
  });

  it("set_unlimited 沒選功能時擋下，不送出空 feature", () => {
    const built = buildBulkPayload({ ...bulkFormForAction("set_unlimited", "測試"), feature: "" }, ["user-1"]);
    expect("error" in built && built.error).toContain("功能");
  });
});

describe("admin bulk form: 封鎖天數與永久封鎖", () => {
  it("封鎖天數留空或 0 都不送 days（後端以省略 days 表示永久）", () => {
    for (const days of ["", "0", " 0 "]) {
      const payload = payloadOf({ ...bulkFormForAction("block", "違規"), days });
      expect(payload.days).toBeUndefined();
      expect(JSON.parse(JSON.stringify(payload))).not.toHaveProperty("days");
    }
  });

  it("封鎖天數填正整數時照常送出", () => {
    const payload = payloadOf({ ...bulkFormForAction("block", "違規"), days: "7" });
    expect(payload.days).toBe(7);
  });

  it("封鎖天數負數或小數擋下，不會默默變成永久封鎖", () => {
    for (const days of ["-1", "1.5", "abc"]) {
      const built = buildBulkPayload({ ...bulkFormForAction("block", "違規"), days }, ["user-1"]);
      expect("error" in built, `days=${days} should be rejected`).toBe(true);
    }
  });

  it("grant_pro / extend_pro 天數留空、0 或負數擋下，不默默用預設天數", () => {
    for (const action of ["grant_pro", "extend_pro"]) {
      for (const days of ["", "0", "-3", "2.5"]) {
        const built = buildBulkPayload({ ...bulkFormForAction(action, "獎勵"), days }, ["user-1"]);
        expect("error" in built, `${action} days=${days} should be rejected`).toBe(true);
      }
    }
  });
});

describe("admin bulk form: page.tsx 欄位標籤與綁定", () => {
  it("grant_pro / extend_pro 有資格標題欄位，reset_quota 有功能欄位", () => {
    expect(pageSource).toContain('{ key: "grant_pro", label: "授予 Nova Pro", needDays: true, needProTitle: true }');
    expect(pageSource).toContain('{ key: "extend_pro", label: "延長 Nova Pro", needDays: true, needProTitle: true }');
    expect(pageSource).toContain('{ key: "reset_quota", label: "重設今日／本月額度", needFeature: true }');
    expect(pageSource).toContain('label="資格標題"');
    expect(pageSource).toContain("功能（留空全部）");
    expect(pageSource).toContain("全部功能（留空）");
  });

  it("三種標題分別綁定 proTitle / activeTitle / notificationTitle，沒有共用的 form.title", () => {
    expect(pageSource).toContain("value={form.proTitle}");
    expect(pageSource).toContain("value={form.activeTitle}");
    expect(pageSource).toContain("value={form.notificationTitle}");
    expect(pageSource).not.toContain("form.title");
    expect(pageSource).not.toMatch(/(?<!notification)title: "🎁 StudyNova 最新通知"/);
  });

  it("封鎖天數標籤與輸入綁定讓留空真的留空（字串狀態，不轉 Number）", () => {
    expect(pageSource).toContain("封鎖天數（留空或 0 代表永久）");
    expect(pageSource).toContain("days: e.target.value");
    expect(pageSource).not.toContain("days: Number(e.target.value)");
  });

  it("切換操作走 bulkFormForAction 重設，送出走 buildBulkPayload 只帶相關欄位", () => {
    expect(pageSource).toContain("bulkFormForAction(e.target.value, current.reason)");
    expect(pageSource).toContain("buildBulkPayload(form, selected)");
  });
});
