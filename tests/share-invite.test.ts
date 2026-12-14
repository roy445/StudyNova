import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { buildInviteLink, SHARE_TITLE, SHARE_TEXT } from "@/components/ShareInviteButton";

const read = (p: string) => readFileSync(p, "utf8");

/** Wei 2026-12-11 21:33: reconnect the share feature + rewards, desktop and
 *  mobile. The referral system already exists (/invite, tiers, grant logic);
 *  the hide-everything batch only removed the visible entries. This batch
 *  reconnects the surface — no reward value, tier or grant timing changed. */
describe("share button + referral rewards", () => {
  it("builds the user's real referral link in the same shape as /invite", () => {
    expect(buildInviteLink("https://study-nova-psi.vercel.app", "NV-ABC-123"))
      .toBe("https://study-nova-psi.vercel.app/register?ref=NV-ABC-123");
    expect(buildInviteLink("http://localhost:3000", "X1")).toBe(
      "http://localhost:3000/register?ref=X1",
    );
  });

  it("shares with the same copy as /invite (no invented wording)", () => {
    expect(SHARE_TITLE).toBe("一起用 StudyNova");
    expect(SHARE_TEXT).toBe("加入 StudyNova AI 讀書，註冊就拿迎新 Nova！");
    expect(read("src/app/(app)/invite/page.tsx")).toContain(SHARE_TITLE);
    expect(read("src/app/(app)/invite/page.tsx")).toContain(SHARE_TEXT);
  });

  it("Wei 2026-12-14: homepage hero has no 分享給好友; header has 分享 instead of 功能總覽", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).not.toContain("ShareInviteButton");
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('<ShareInviteButton source="header" variant="header" />');
    expect(shell).not.toContain('href="/features"');
    expect(shell).not.toContain("功能總覽");
    const button = read("src/components/ShareInviteButton.tsx");
    expect(button).toContain('aria-label="分享"');
  });

  it("the hero CTA row stacks on mobile and rows on desktop (390px-safe)", () => {
    const dashboard = read("src/app/(app)/dashboard/page.tsx");
    expect(dashboard).toContain("flex shrink-0 flex-col items-start gap-2 sm:flex-row sm:items-center");
  });

  it("share fetches the real link on tap only, native share first, copy fallback, /invite fallback", () => {
    const button = read("src/components/ShareInviteButton.tsx");
    expect(button).toContain('apiGet<{ code: string }>("/referrals/mine")');
    expect(button).not.toContain("useApi(");
    expect(button).not.toContain("useEffect(");
    expect(button).toContain("navigator.share");
    expect(button).toContain("navigator.clipboard.writeText(link)");
    expect(button).toContain('apiPost("/referrals/share-event"');
    expect(button).toContain('window.location.href = "/invite"');
    expect(button).toContain("buildInviteLink(window.location.origin, mine.code)");
  });

  it("account menu has one share entry to /invite (opens on mobile too)", () => {
    const shell = read("src/components/AppShell.tsx");
    expect(shell).toContain('href="/invite"');
    expect(shell).toContain("分享給好友");
    expect(shell).toContain('<SymbolIcon name="share" size={15} />');
    // Exactly one /invite link in the shell: the menu entry. The mobile
    // bottom nav is untouched (still at most 5 items, no 6th share item).
    expect(shell.split('href="/invite"').length - 1).toBe(1);
  });

  it("reward paths are unchanged: tiers, daily cap, grant timing", () => {
    const referrals = read("src/server/referrals.ts");
    expect(referrals).toContain('{ id: "t1", friends: 1, nova: 50, proDays: 0, quotaBonus: 0 }');
    expect(referrals).toContain('{ id: "t2", friends: 3, nova: 150, proDays: 0, quotaBonus: 0 }');
    expect(referrals).toContain('{ id: "t3", friends: 5, nova: 300, proDays: 3, quotaBonus: 5 }');
    expect(referrals).toContain('{ id: "t4", friends: 10, nova: 500, proDays: 7, quotaBonus: 10 }');
    expect(referrals).toContain('{ id: "t5", friends: 20, nova: 1000, proDays: 30, quotaBonus: 20 }');
    expect(referrals).toContain("maxRewardsPerDay: 10");
    // Inviter is rewarded only after the invitee uses a feature (checked at login).
    expect(referrals).toContain("featureUsage");
    const auth = read("src/server/routes/auth-routes.ts");
    expect(auth).toContain("maybeQualifyReferral(user.userId)");
    expect(auth).toContain("handleReferralRegistration");
  });

  it("the /invite page and referral routes are still wired", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain("referral-routes");
    const invite = read("src/app/(app)/invite/page.tsx");
    expect(invite).toContain('useApi<Mine>("/referrals/mine")');
    expect(invite).toContain("navigator.share");
  });
});
