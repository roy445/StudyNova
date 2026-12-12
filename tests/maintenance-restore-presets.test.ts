import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";

// 維護恢復流程（Wei 2026-12-11）：恢復就是現在，不該再問預計恢復時間；
// 更新／除錯／搶救／改版四種文案要能一鍵帶入，帶入後仍可再修改。
const systemSrc = readFileSync("src/app/admin/system/page.tsx", "utf8");
const featuresSrc = readFileSync("src/app/admin/features/page.tsx", "utf8");

const RESTORE_COPY = [
  "StudyNova 已更新完成",
  "網站已更新完成，恢復正常服務。",
  "問題已修復",
  "先前的問題已經修復完成，網站恢復正常服務。",
  "網站已搶救完成",
  "網站已搶救完成，恢復正常服務。維護期間造成不便，敬請見諒。",
  "網站改版完成",
  "網站改版完成，恢復正常服務。",
];

describe("maintenance restore: never asks for a recovery time", () => {
  it("system modal only shows the estimated recovery field when starting maintenance", () => {
    expect(systemSrc).toMatch(/maintenanceAction === "start" && \(\s*<Field label="預計恢復時間/);
    expect(systemSrc).not.toMatch(/<Field label="預計恢復時間[^>]*>\s*<Input type="datetime-local" value=\{maintenanceForm\.estimatedRecoveryAt\}[^>]*\/>\s*<\/Field>\s*\n\s*<div className="grid gap-2/);
  });

  it("system modal sends null estimatedRecoveryAt when restoring, never the stale pre-filled time", () => {
    expect(systemSrc).toContain("const estimatedRecoveryAt = isRestore ? null : parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt);");
    expect(systemSrc).toMatch(/enabled: maintenanceAction === "restore",\s*\n\s*\.\.\.maintenanceForm,\s*\n\s*estimatedRecoveryAt,/);
  });

  it("system modal keeps format + future-time validation for starting maintenance only", () => {
    expect(systemSrc).toContain("if (!isRestore && maintenanceForm.estimatedRecoveryAt && !estimatedRecoveryAt) {");
    expect(systemSrc).toContain("if (maintenanceAction === \"start\" && estimatedRecoveryAt && Date.parse(estimatedRecoveryAt) <= Date.now()) {");
  });

  it("system preview countdown is hidden in restore mode", () => {
    expect(systemSrc).toContain("maintenanceAction === \"start\" && parseTaipeiDateTimeInput(maintenanceForm.estimatedRecoveryAt) &&");
  });

  it("features page restore ignores the estimated recovery time and sends null", () => {
    expect(featuresSrc).toContain("const estimatedRecoveryAt = enabled ? null : parseTaipeiDateTimeInput(maintenanceDraft.estimatedRecoveryAt);");
    expect(featuresSrc).toContain("if (!enabled && maintenanceDraft.estimatedRecoveryAt && !estimatedRecoveryAt) {");
    expect(featuresSrc).toContain("if (!enabled && estimatedRecoveryAt && Date.parse(estimatedRecoveryAt) <= Date.now()) {");
  });

  it("features page says the recovery time is only for starting maintenance", () => {
    expect(featuresSrc).toContain("只在「開始施工」時使用；點「立即恢復網站」時不需要填寫，恢復就是現在");
  });
});

describe("maintenance restore: preset copy for 更新／除錯／搶救／改版", () => {
  it("system modal offers the four presets and says they stay editable", () => {
    for (const label of ["更新", "除錯", "搶救", "改版"]) {
      expect(systemSrc).toContain(`label: "${label}"`);
    }
    expect(systemSrc).toContain("快速帶入文案");
    expect(systemSrc).toContain("點一下帶入文案，可再修改。");
    for (const text of RESTORE_COPY) expect(systemSrc).toContain(text);
  });

  it("system presets cover both the start side and the restore side", () => {
    expect(systemSrc).toContain("StudyNova 目前正在進行系統更新，暫時無法使用。");
    expect(systemSrc).toContain("StudyNova 目前正在修復問題，暫時無法使用。");
    expect(systemSrc).toContain("StudyNova 目前正在緊急搶救，暫時無法使用。");
    expect(systemSrc).toContain("StudyNova 目前正在進行改版，暫時無法使用。");
  });

  it("applying a restore preset clears the stale estimated recovery time", () => {
    expect(systemSrc).toContain("...(isRestore ? { estimatedRecoveryAt: \"\" } : {})");
    expect(featuresSrc).toContain("...(isRestore ? { estimatedRecoveryAt: \"\" } : {})");
  });

  it("features page offers the same four presets with the same restore copy", () => {
    for (const label of ["更新", "除錯", "搶救", "改版"]) {
      expect(featuresSrc).toContain(`label: "${label}"`);
    }
    expect(featuresSrc).toContain("快速帶入文案");
    expect(featuresSrc).toContain("恢復網站時不需要填寫預計恢復時間。");
    for (const text of RESTORE_COPY) expect(featuresSrc).toContain(text);
  });
});
