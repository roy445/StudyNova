import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { computeDailyGoalProgress, computeStreak, daysUntilExam, ZONE_DAILY_GOAL } from "../src/lib/zone-progress";
import { canPlayListening } from "../src/components/ListeningPlayer";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

describe("zone shell: separate (zones) layout without AppShell", () => {
  it("the (zones) layout exists and never imports or renders AppShell or its popups", () => {
    const layout = read("src/app/(zones)/layout.tsx");
    // The popup names appear only in the doc comment explaining the
    // exclusion; the layout must never import or render any of them.
    expect(layout).not.toContain('from "@/components/AppShell"');
    expect(layout).not.toContain("<AppShell");
    expect(layout).not.toContain("<GiftRain");
    expect(layout).not.toContain("<GiftEventPopup");
    expect(layout).not.toContain("<FestivalBanner");
    expect(layout).not.toContain("<MaintenanceNotice");
    expect(layout).not.toContain("GiftRain />");
    expect(layout).not.toContain("GiftEventPopup />");
    expect(layout).toContain("getSession");
    expect(layout).toContain('redirect("/login")');
  });

  it("the (zones) layout is not the (app) layout (no AppShell in this tree)", () => {
    expect(existsSync(resolve(root, "src/app/(zones)/layout.tsx"))).toBe(true);
    const appLayout = read("src/app/(app)/layout.tsx");
    expect(appLayout).toContain("AppShell");
    // The root layout does not apply AppShell, so the route group alone
    // excludes it — no suppression mechanism is needed.
    expect(read("src/app/layout.tsx")).not.toContain("AppShell");
  });

  it("zone pages live under (zones) and the (app) versions are gone", () => {
    expect(existsSync(resolve(root, "src/app/(zones)/ielts/page.tsx"))).toBe(true);
    expect(existsSync(resolve(root, "src/app/(zones)/toeic/page.tsx"))).toBe(true);
    expect(existsSync(resolve(root, "src/app/(app)/ielts/page.tsx"))).toBe(false);
    expect(existsSync(resolve(root, "src/app/(app)/toeic/page.tsx"))).toBe(false);
  });

  it("zone pages render no nav, bell, banner or AppShell popup — only one back button", () => {
    for (const page of [read("src/app/(zones)/ielts/page.tsx"), read("src/app/(zones)/toeic/page.tsx")]) {
      expect(page).not.toContain("AppShell");
      expect(page).not.toContain("GiftRain");
      expect(page).not.toContain("GiftEventPopup");
      expect(page).not.toContain("FestivalBanner");
      expect(page).toContain("← 返回");
      expect(page).toContain('href="/dashboard"');
      // The only href out of the zone is the single back button (it appears
      // in both the invite branch and the main view, both to /dashboard).
      const hrefs = [...page.matchAll(/href="([^"]+)"/g)].map((m) => m[1]);
      expect(hrefs.length).toBeGreaterThan(0);
      expect(hrefs.every((href) => href === "/dashboard")).toBe(true);
    }
  });

  it("zone pages mount the intro, invite, quota, assistant and PK components (integration step)", () => {
    for (const page of [read("src/app/(zones)/ielts/page.tsx"), read("src/app/(zones)/toeic/page.tsx")]) {
      expect(page).toContain("ZoneIntro");
      expect(page).toContain("ZoneInvite");
      expect(page).toContain("ZoneQuota");
      // Integration step: the mount-point comments are replaced by real mounts.
      expect(page).not.toContain("ZoneAssistant mounts here");
      expect(page).not.toContain("ZonePk mounts here");
      expect(page).toContain('from "@/components/ZoneAssistant"');
      expect(page).toContain('from "@/components/ZonePk"');
      expect(page).toContain("<ZoneAssistant");
      expect(page).toContain("<ZonePk");
    }
    // Assistant is mounted with the zone prop; display names (Ivy / Victor)
    // come from the shared ZONE_ASSISTANT_NAMES constant, not a page literal.
    expect(read("src/app/(zones)/ielts/page.tsx")).toContain('<ZoneAssistant zone="ielts"');
    expect(read("src/app/(zones)/toeic/page.tsx")).toContain('<ZoneAssistant zone="toeic"');
    expect(read("src/app/(zones)/ielts/page.tsx")).toContain('<ZonePk\n        zone="ielts"');
    expect(read("src/app/(zones)/toeic/page.tsx")).toContain('<ZonePk\n        zone="toeic"');
    // PK is wired to the selected set and the just-submitted attempt.
    for (const page of [read("src/app/(zones)/ielts/page.tsx"), read("src/app/(zones)/toeic/page.tsx")]) {
      expect(page).toContain("setId={selectedSetId ?? undefined}");
      expect(page).toContain("attemptId={result?.attemptId ?? null}");
    }
  });
});

describe("zone intro animation", () => {
  it("ZoneIntro is skippable, time-boxed ~1.5s, and skips entirely on reduced motion", () => {
    const intro = read("src/components/ZoneIntro.tsx");
    expect(intro).toContain("跳過");
    expect(intro).toContain("prefers-reduced-motion");
    expect(intro).toContain("1500");
    expect(intro).toContain("onDone");
  });
});

describe("zone invite / team-up", () => {
  it("ZoneInvite reuses the existing referral link and lists joined friends", () => {
    const invite = read("src/components/ZoneInvite.tsx");
    expect(invite).toContain("/referrals/mine");
    expect(invite).toContain("/register?ref=");
    expect(invite).toContain("自己進去");
    expect(invite).toContain("跟朋友一起進去");
    expect(invite).toContain("複製連結");
    expect(invite).not.toContain("password");
  });

  it("consent storage is the zone_sharing table (default OFF) with an idempotent migration", () => {
    const sql = read("drizzle/0153_zone_sharing.sql");
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS zone_sharing");
    expect(sql).toContain('REFERENCES "users"("id") ON DELETE CASCADE');
    expect(sql).toContain("share_progress boolean NOT NULL DEFAULT false");
    const helper = read("src/server/zone-sharing.ts");
    expect(helper).toContain("shareProgress");
    expect(helper).toContain("default(false)");
  });
});

describe("zone quota display", () => {
  it("ZoneQuota reads the real /quotas endpoint and labels vocab + VOA as free", () => {
    const quota = read("src/components/ZoneQuota.tsx");
    expect(quota).toContain('"/quotas"');
    expect(quota).toContain("ielts_listening");
    expect(quota).toContain("toeic_listening");
    expect(quota).toContain("免費・不限");
  });
});

describe("listening speed control", () => {
  it("ListeningPlayer takes a rate prop and applies it to audio and speech", () => {
    const player = read("src/components/ListeningPlayer.tsx");
    expect(player).toContain("rate?: ListeningRate");
    expect(player).toContain("0.75");
    expect(player).toContain("1.25");
    expect(player).toContain("playbackRate");
    // Speech speed goes through warm-voice: rateScale = speed / base rate,
    // so the utterance ends up speaking at the user's chosen speed.
    expect(player).toContain("rateScale: speed / profile.rate");
  });

  it("exam-mode single-play rule is unchanged by the speed control", () => {
    expect(canPlayListening("exam", false)).toBe(true);
    expect(canPlayListening("exam", true)).toBe(false);
    expect(canPlayListening("training", true)).toBe(true);
  });
});

describe("listening history + wrong-question book routes", () => {
  it("listening-routes exposes zone-filtered history and wrong endpoints (read-only, auth user)", () => {
    const routes = read("src/server/routes/listening-routes.ts");
    expect(routes).toContain('path: "/listening/history"');
    expect(routes).toContain('path: "/listening/wrong"');
    expect(routes).toContain('path: "/listening/teammate"');
    expect(routes).toContain('path: "/zone-sharing"');
    // Wrong items carry the question, correct answer, explanation and set link.
    expect(routes).toContain("correctAnswer");
    expect(routes).toContain("explanation");
  });
});

describe("zone assistant naming (Wei: Ivy / Victor)", () => {
  it("the shared name constant is Ivy for IELTS and Victor for TOEIC", () => {
    const names = read("src/lib/zone-assistant.ts");
    expect(names).toContain('ielts: "Ivy"');
    expect(names).toContain('toeic: "Victor"');
  });

  it("system prompts introduce the assistants by name with their coach roles", () => {
    const prompts = read("src/server/zone-assistant.ts");
    expect(prompts).toContain("你是 Ivy，StudyNova IELTS 專區的考試助理");
    expect(prompts).toContain("你是 Victor，StudyNova TOEIC 專區的考試助理");
    expect(prompts).toContain("雅思學術教練");
    expect(prompts).toContain("多益商務教練");
  });

  it("the admin settings page uses the shared names for its zone cards", () => {
    const admin = read("src/app/admin/ielts-toeic-assistant/page.tsx");
    expect(admin).toContain("ZONE_ASSISTANT_NAMES");
    expect(admin).not.toContain('"IELTS 助理"');
    expect(admin).not.toContain('"TOEIC 助理"');
  });
});

describe("computeStreak (Taipei calendar days)", () => {
  it("counts consecutive days ending today", () => {
    expect(computeStreak(["2026-12-07", "2026-12-06", "2026-12-05"], "2026-12-07")).toBe(3);
  });

  it("stays alive when today is empty but yesterday is active", () => {
    expect(computeStreak(["2026-12-06", "2026-12-05"], "2026-12-07")).toBe(2);
  });

  it("breaks at the first gap and is zero with no activity", () => {
    expect(computeStreak(["2026-12-07", "2026-12-05"], "2026-12-07")).toBe(1);
    expect(computeStreak([], "2026-12-07")).toBe(0);
  });
});

describe("daysUntilExam (client-only countdown, never a fake date)", () => {
  it("counts whole days and returns null for garbage", () => {
    expect(daysUntilExam("2026-12-17", "2026-12-07")).toBe(10);
    expect(daysUntilExam("2026-12-07", "2026-12-07")).toBe(0);
    expect(daysUntilExam("2026-12-01", "2026-12-07")).toBe(-6);
    expect(daysUntilExam("not-a-date", "2026-12-07")).toBeNull();
  });
});

describe("computeDailyGoalProgress (constant goal: 3 sets + 10 words + VOA + 1 reading)", () => {
  it("goal constant is 3 listening sets, 10 words, 1 VOA, 1 reading passage", () => {
    expect(ZONE_DAILY_GOAL).toEqual({ listeningSets: 3, vocabWords: 10, voa: 1, readingSets: 1 });
  });

  it("scores a full day at 100% with 4/4 sub-goals", () => {
    const full = computeDailyGoalProgress({ listeningSetsToday: 3, vocabWordsToday: 10, voaDone: true, readingSetsToday: 1 });
    expect(full.doneCount).toBe(4);
    expect(full.pct).toBe(100);
    expect(full.readingSets).toBe(1);
  });

  it("old-style calls without reading still work (reading defaults to 0)", () => {
    const full = computeDailyGoalProgress({ listeningSetsToday: 3, vocabWordsToday: 10, voaDone: true });
    expect(full.doneCount).toBe(3);
    expect(full.readingSets).toBe(0);
    expect(full.pct).toBe(75); // 3 of 4 sub-goals met
  });

  it("scores partial progress proportionally and caps each sub-goal", () => {
    const partial = computeDailyGoalProgress({ listeningSetsToday: 1, vocabWordsToday: 5, voaDone: false });
    expect(partial.doneCount).toBe(0);
    expect(partial.pct).toBe(21); // (1/3 + 5/10 + 0 + 0) / 4 ≈ 21%
    const over = computeDailyGoalProgress({ listeningSetsToday: 9, vocabWordsToday: 40, voaDone: true, readingSetsToday: 5 });
    expect(over.pct).toBe(100);
  });
});
