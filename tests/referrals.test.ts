import { describe, expect, it } from "vitest";
import {
  buildInviteLink,
  decideReferralAction,
  DEFAULT_REFERRAL_REWARDS,
  generateReferralCode,
  handleReferralRegistration,
  normalizeReferralCode,
  parseReferralRewards,
  REFERRAL_CODE_ALPHABET,
  REFERRAL_CODE_LENGTH,
  referralGrantKeys,
} from "../src/server/referrals";

describe("generateReferralCode", () => {
  it("is 8 chars from the unambiguous alphabet", () => {
    const code = generateReferralCode(() => 0.5);
    expect(code).toHaveLength(REFERRAL_CODE_LENGTH);
    expect([...code].every((c) => REFERRAL_CODE_ALPHABET.includes(c))).toBe(true);
  });

  it("is deterministic for the same seed", () => {
    const seededRandom = (seed: number) => {
      let s = seed;
      return () => {
        s = (s * 1103515245 + 12345) % 2147483648;
        return s / 2147483648;
      };
    };
    expect(generateReferralCode(seededRandom(42))).toBe(generateReferralCode(seededRandom(42)));
    expect(generateReferralCode(seededRandom(42))).not.toBe(generateReferralCode(seededRandom(43)));
  });

  it("generates unique codes", () => {
    const codes = new Set(Array.from({ length: 500 }, () => generateReferralCode()));
    expect(codes.size).toBe(500);
  });
});

describe("normalizeReferralCode", () => {
  it("trims and uppercases", () => {
    expect(normalizeReferralCode("  ab12cd34 ")).toBe("AB12CD34");
    expect(normalizeReferralCode("")).toBe("");
  });
});

describe("buildInviteLink", () => {
  it("builds /register?ref=CODE and strips a trailing slash", () => {
    expect(buildInviteLink("https://study-nova-psi.vercel.app/", "AB12CD34")).toBe(
      "https://study-nova-psi.vercel.app/register?ref=AB12CD34",
    );
    expect(buildInviteLink("https://example.com", "AB12CD34")).toBe("https://example.com/register?ref=AB12CD34");
  });
});

describe("parseReferralRewards", () => {
  it("falls back to defaults on missing or invalid values", () => {
    expect(parseReferralRewards(undefined)).toEqual(DEFAULT_REFERRAL_REWARDS);
    expect(parseReferralRewards(null)).toEqual(DEFAULT_REFERRAL_REWARDS);
    expect(parseReferralRewards({ inviterNova: "lots", inviterProDays: -5, inviteeNova: 1.5 })).toEqual({
      ...DEFAULT_REFERRAL_REWARDS,
      inviteeNova: 30,
    });
  });

  it("accepts valid admin overrides, including 0 (means no grant)", () => {
    expect(parseReferralRewards({ inviterNova: 50, inviterProDays: 0, inviteeNova: 10 })).toEqual({
      inviterNova: 50,
      inviterProDays: 0,
      inviteeNova: 10,
      maxRewardsPerDay: 10,
    });
  });

  it("keeps partial overrides and defaults the rest", () => {
    expect(parseReferralRewards({ inviterNova: 200 })).toEqual({ ...DEFAULT_REFERRAL_REWARDS, inviterNova: 200 });
  });
});

describe("decideReferralAction", () => {
  const inviter = "11111111-1111-1111-1111-111111111111";
  const invitee = "22222222-2222-2222-2222-222222222222";
  it("rejects an unknown code", () => {
    expect(decideReferralAction({ inviterId: null, inviteeId: invitee, existingStatus: null })).toBe("invalid_code");
  });
  it("blocks self-invite", () => {
    expect(decideReferralAction({ inviterId: invitee, inviteeId: invitee, existingStatus: null })).toBe("self");
  });
  it("blocks a second reward for an already-rewarded invitee", () => {
    expect(decideReferralAction({ inviterId: inviter, inviteeId: invitee, existingStatus: "rewarded" })).toBe("already_rewarded");
  });
  it("grants for a fresh invitee, a clicked row, or a registered row", () => {
    for (const existingStatus of [null, "clicked", "registered"]) {
      expect(decideReferralAction({ inviterId: inviter, inviteeId: invitee, existingStatus })).toBe("grant");
    }
  });
});

describe("referralGrantKeys", () => {
  it("is deterministic per referral row and distinct per side", () => {
    const a = referralGrantKeys("row-1");
    const b = referralGrantKeys("row-1");
    const c = referralGrantKeys("row-2");
    expect(a).toEqual(b);
    expect(a.inviteeNova).not.toBe(a.inviterNova);
    expect(a.inviteeNova).not.toBe(c.inviteeNova);
    expect(a.inviterNova).not.toBe(c.inviterNova);
  });
});

describe("handleReferralRegistration without a code", () => {
  it("grants nothing and touches no reward path when no code is given", async () => {
    await expect(handleReferralRegistration({ inviteeId: "22222222-2222-2222-2222-222222222222", inviteeDisplayName: "測試", code: undefined })).resolves.toEqual({
      applied: false,
      reason: "no_code",
    });
    await expect(handleReferralRegistration({ inviteeId: "22222222-2222-2222-2222-222222222222", inviteeDisplayName: "測試", code: "   " })).resolves.toEqual({
      applied: false,
      reason: "no_code",
    });
  });
});
