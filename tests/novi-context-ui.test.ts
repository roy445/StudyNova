import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

const page = readFileSync("src/app/(app)/ai/page.tsx", "utf8");

test("context options explain purpose and on/off state", () => {
  for (const label of ["學習設定", "我的成績", "我的錯題", "今日讀書計畫", "我的待辦"]) assert.ok(page.includes(label), label);
  assert.ok(page.includes("要讓 Novi 讀你的資料嗎？（可以不開）"));
  assert.ok(page.includes("預設全部關閉"));
  assert.ok(page.includes("✓ 已開啟") && page.includes("未開啟"));
  assert.ok(page.includes("aria-pressed"));
});

test("material selector is a prominent custom dropdown, not a native select", () => {
  assert.ok(page.includes("📚 選擇教材，讓 Novi 照著教材回答"));
  assert.ok(page.includes('aria-haspopup="listbox"'));
  assert.ok(page.includes('role="listbox"') && page.includes('role="option"'));
  assert.ok(page.includes("點這裡選擇教材"));
  assert.ok(page.includes("不使用教材"));
  assert.ok(page.includes("你還沒有教材"));
  assert.ok(!page.includes("<Select"));
});

test("consent flow preserved for materials and context", () => {
  assert.ok(page.includes('setConsentRequest({ key: "materials", materialId: m.id, materialTitle: m.title })'));
  assert.ok(page.includes("setConsentRequest({ key: o.key })"));
});
