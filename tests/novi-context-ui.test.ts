import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

const page = readFileSync("src/app/(app)/ai/page.tsx", "utf8");

test("context cards are removed, textbook selector remains", () => {
  for (const label of ["學習設定", "我的成績", "我的錯題", "今日要讀什麼、完成了沒", "我的待辦", "CONTEXT_OPTIONS"]) {
    assert.ok(!page.includes(label), label);
  }
  assert.ok(page.includes("要讓 Novi 照教材回答嗎？（可以不選）"));
  assert.ok(page.includes("只有教材可以選"));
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

test("consent flow is textbook-only and legacy context is stripped", () => {
  assert.ok(page.includes('setConsentRequest({ key: "materials", materialId: m.id, materialTitle: m.title })'));
  assert.ok(page.includes('const nextAllow = ["materials"]'));
  assert.ok(page.includes("textbookOnlyAllow"));
  assert.ok(page.includes("allowContext: []"));
});
