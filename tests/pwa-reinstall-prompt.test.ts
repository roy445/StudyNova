import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { PWA_ICON_CUTOFF, PWA_ICON_VERSION, PWA_REINSTALL_URL, shouldPromptPwaReinstall } from "@/lib/pwa-reinstall";
const base={standalone:true,now:PWA_ICON_CUTOFF+86400000,firstSeenAt:null,iconVersion:null,snoozeUntil:null,dismissedVersion:null};
describe("PWA reinstall prompt",()=>{
 it("prompts unknown/old standalone, never browser",()=>{
  expect(shouldPromptPwaReinstall(base)).toBe(true);
  expect(shouldPromptPwaReinstall({...base,standalone:false})).toBe(false);
  expect(shouldPromptPwaReinstall({...base,firstSeenAt:PWA_ICON_CUTOFF-1})).toBe(true);
 });
 it("does not nag after confirm/snooze/new install",()=>{
  expect(shouldPromptPwaReinstall({...base,dismissedVersion:PWA_ICON_VERSION})).toBe(false);
  expect(shouldPromptPwaReinstall({...base,iconVersion:PWA_ICON_VERSION})).toBe(false);
  expect(shouldPromptPwaReinstall({...base,snoozeUntil:base.now+1000})).toBe(false);
 });
 it("manifest icons carry version marker and modal copy exists",()=>{
  const m=readFileSync(resolve(process.cwd(),"public/manifest.webmanifest"),"utf8");
  expect(m).toContain("?v=sn-logo-2026-12-15");
  const shell=readFileSync(resolve(process.cwd(),"src/components/AppShell.tsx"),"utf8");
  expect(shell).toContain("主畫面 LOGO 可能還是舊的");
  expect(shell).toContain("我的已經是新 LOGO");
  expect(shell).toContain("appinstalled");
  expect(PWA_REINSTALL_URL).toBe("https://study-nova-psi.vercel.app");
  expect(shell).toContain("複製連結");
  expect(shell).toContain("已複製 ✓");
  expect(shell).toContain("navigator.clipboard.writeText(PWA_REINSTALL_URL)");
 });
});
