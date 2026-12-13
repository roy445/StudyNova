import { beforeEach, describe, expect, it, vi } from "vitest";

const { mockDb } = vi.hoisted(() => ({
  mockDb: { error: null as unknown },
}));

vi.mock("@/db", () => ({
  db: {
    select: () => {
      const chain: Record<string, unknown> = {};
      chain.from = () => chain;
      chain.where = () => chain;
      chain.limit = async () => {
        if (mockDb.error) throw mockDb.error;
        return [];
      };
      return chain;
    },
  },
}));

import { fetchAvatarDisplay, fetchAvatarDisplays } from "@/server/avatar-display";
import { isMissingColumnError, isMissingRelationError } from "@/server/db-diagnostics";

function wrappedError(outerMessage: string, causeMessage: string, code: string) {
  return Object.assign(new Error(outerMessage), {
    cause: Object.assign(new Error(causeMessage), { code }),
  });
}

describe("pre-migration missing schema tolerance with Drizzle-wrapped errors", () => {
  beforeEach(() => {
    mockDb.error = null;
  });

  it("avatar display falls back to defaults for the exact production wrapped 42P01 shape", async () => {
    mockDb.error = wrappedError(
      'Failed query: select "user_id", "avatar_choice", "equipped_frame_code" from "user_avatar_settings" where "user_avatar_settings"."user_id" in ($1) limit $2',
      'relation "user_avatar_settings" does not exist',
      "42P01",
    );

    await expect(fetchAvatarDisplay("user-1")).resolves.toEqual({ avatarChoice: "initial", equippedFrameCode: null });
    await expect(fetchAvatarDisplays(["user-1"])).resolves.toEqual(new Map());
  });

  it("avatar display does not swallow unrelated wrapped database errors", async () => {
    mockDb.error = wrappedError(
      'Failed query: select "user_id" from "user_avatar_settings"',
      'relation "users" does not exist',
      "42P01",
    );
    await expect(fetchAvatarDisplay("user-1")).rejects.toThrow("Failed query");

    mockDb.error = wrappedError(
      'Failed query: select "user_id" from "user_avatar_settings"',
      "connection terminated unexpectedly",
      "08006",
    );
    await expect(fetchAvatarDisplay("user-1")).rejects.toThrow("Failed query");
  });

  it("recognizes only intended missing relations in wrapped errors", () => {
    const avatarFrames = wrappedError(
      'Failed query: select "id" from "user_avatar_frames"',
      'relation "user_avatar_frames" does not exist',
      "42P01",
    );
    const settlements = wrappedError(
      'Failed query: select "week_key" from "weekly_leaderboard_settlements"',
      'relation "weekly_leaderboard_settlements" does not exist',
      "42P01",
    );
    const gradePromotions = wrappedError(
      'Failed query: select "school_year" from "grade_promotions"',
      'relation "grade_promotions" does not exist',
      "42P01",
    );
    const zoneSharing = wrappedError(
      'Failed query: select "share_progress" from "zone_sharing"',
      'relation "zone_sharing" does not exist',
      "42P01",
    );

    expect(isMissingRelationError(avatarFrames, ["user_avatar_frames", "user_avatar_settings"])).toBe(true);
    expect(isMissingRelationError(settlements, ["user_avatar_frames", "weekly_leaderboard_settlements"])).toBe(true);
    expect(isMissingRelationError(gradePromotions, ["grade_promotions"])).toBe(true);
    expect(isMissingRelationError(zoneSharing, ["zone_sharing"])).toBe(true);
    expect(isMissingRelationError(avatarFrames, ["weekly_leaderboard_settlements"])).toBe(false);
    expect(isMissingRelationError(wrappedError("Failed query", 'relation "users" does not exist', "42P01"), ["user_avatar_settings"])).toBe(false);
  });

  it("recognizes the wrapped support details 42703 error and rejects other columns", () => {
    const missingDetails = wrappedError(
      'Failed query: insert into "issue_reports" ("details") values ($1)',
      'column "details" of relation "issue_reports" does not exist',
      "42703",
    );
    const qualifiedDetails = wrappedError(
      'Failed query: select "details" from "issue_reports"',
      "column issue_reports.details does not exist",
      "42703",
    );
    const otherColumn = wrappedError(
      'Failed query: insert into "issue_reports" ("details") values ($1)',
      'column "attachment_id" of relation "issue_reports" does not exist',
      "42703",
    );

    expect(isMissingColumnError(missingDetails, "details", "issue_reports")).toBe(true);
    expect(isMissingColumnError(qualifiedDetails, "details", "issue_reports")).toBe(true);
    expect(isMissingColumnError(otherColumn, "details", "issue_reports")).toBe(false);
    expect(isMissingColumnError(missingDetails, "details", "users")).toBe(false);
  });
});
