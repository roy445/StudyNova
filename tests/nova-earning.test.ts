import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { computePaperReward, PAPER_DAILY_NOVA_CAP, REFERRAL_FIRST_PAPER_BONUS } from "@/lib/nova-earning";

describe("paper Nova earning (Wei 2026-12-14)", () => {
  it("full 80-question paper at 80% first time earns 55", () => {
    const r = computePaperReward({ answered: 80, percentage: 80, priorCompletions: 0, earnedToday: 0 });
    expect(r.base).toBe(40); expect(r.scoreBonus).toBe(15); expect(r.earned).toBe(55);
  });
  it("90%+ bonus, listening 40 questions", () => {
    expect(computePaperReward({ answered: 40, percentage: 95, priorCompletions: 0, earnedToday: 0 }).earned).toBe(45);
  });
  it("score bonus tiers 60/75/90", () => {
    expect(computePaperReward({ answered: 80, percentage: 60, priorCompletions: 0, earnedToday: 0 }).earned).toBe(48);
    expect(computePaperReward({ answered: 80, percentage: 90, priorCompletions: 0, earnedToday: 0 }).earned).toBe(65);
    expect(computePaperReward({ answered: 80, percentage: 59, priorCompletions: 0, earnedToday: 0 }).earned).toBe(40);
  });
  it("repeat completions reduced", () => {
    expect(computePaperReward({ answered: 80, percentage: 80, priorCompletions: 1, earnedToday: 0 }).earned).toBe(28);
    expect(computePaperReward({ answered: 80, percentage: 80, priorCompletions: 3, earnedToday: 0 }).earned).toBe(14);
  });
  it("daily cap prevents farming", () => {
    const r = computePaperReward({ answered: 80, percentage: 100, priorCompletions: 0, earnedToday: PAPER_DAILY_NOVA_CAP - 5 });
    expect(r.earned).toBe(5); expect(r.dailyCapReached).toBe(true);
    expect(computePaperReward({ answered: 80, percentage: 100, priorCompletions: 0, earnedToday: PAPER_DAILY_NOVA_CAP }).earned).toBe(0);
  });
  it("no answers earns nothing (abandon/blank)", () => {
    expect(computePaperReward({ answered: 0, percentage: 0, priorCompletions: 0, earnedToday: 0 }).earned).toBe(0);
  });
  it("referral first-paper bonus is verifiable-only", () => {
    expect(REFERRAL_FIRST_PAPER_BONUS).toBe(50);
    expect(PAPER_DAILY_NOVA_CAP).toBe(150);
    const src = readFileSync("src/server/question-bank-rewards.ts", "utf8");
    expect(src).toContain("referral-first-paper:");
    expect(src).toContain("question-bank:");
    // idempotent per attempt, daily cap from ledger
    expect(src).toContain("alreadyGranted");
  });
  it("header chip visible on mobile and realtime", () => {
    const shell = readFileSync("src/components/AppShell.tsx", "utf8");
    expect(shell).toContain("NOVA_BALANCE_EVENT");
    expect(shell).not.toContain("hidden items-center gap-1 rounded-full border-2 border-[#1e293b] bg-[#fef3c7]");
    const exam = readFileSync("src/app/(app)/exam-hubs/[id]/page.tsx", "utf8");
    expect(exam).toContain("announceNovaBalance");
    expect(exam).toContain("餘額");
  });
});
