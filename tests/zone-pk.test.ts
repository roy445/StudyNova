import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import { joinCode } from "../src/server/core";
import {
  ZONE_PK_ASYNC_LABEL,
  ZONE_PK_MODES,
  determineWinner,
} from "../src/server/zone-pk";

const here = dirname(fileURLToPath(import.meta.url));
const readSource = (rel: string) => readFileSync(join(here, "..", rel), "utf8");

describe("winner determination (pure)", () => {
  it("host wins on a higher ratio", () => {
    expect(determineWinner({ score: 8, total: 10 }, { score: 6, total: 10 })).toBe("host");
  });

  it("opponent wins on a higher ratio", () => {
    expect(determineWinner({ score: 5, total: 10 }, { score: 9, total: 10 })).toBe("opponent");
  });

  it("equal ratios are a draw, even with different totals", () => {
    expect(determineWinner({ score: 8, total: 10 }, { score: 16, total: 20 })).toBe("draw");
  });

  it("is pending while either side has not submitted", () => {
    expect(determineWinner(null, { score: 5, total: 10 })).toBe("pending");
    expect(determineWinner({ score: 5, total: 10 }, null)).toBe("pending");
    expect(determineWinner(null, null)).toBe("pending");
  });
});

describe("scope: PK has ONLY the invite-friends mode (Wei 2026-12-07)", () => {
  it("ZONE_PK_MODES has only friend — no random, no bot", () => {
    expect([...ZONE_PK_MODES]).toEqual(["friend"]);
    expect(ZONE_PK_MODES).not.toContain("random");
    expect(ZONE_PK_MODES).not.toContain("bot");
  });

  it("the server has no bot accuracy model or bot helpers left", () => {
    const src = readSource("src/server/zone-pk.ts");
    expect(src).not.toContain("BOT_ACCURACY");
    expect(src).not.toContain("botScoreForDifficulty");
    expect(src).not.toContain("sampleBotAnswers");
    expect(src).not.toContain("機器人");
  });

  it("the component has no mode picker and no bot UI", () => {
    const src = readSource("src/components/ZonePk.tsx");
    expect(src).not.toContain("隨機配對");
    expect(src).not.toContain("跟機器人PK");
    expect(src).not.toContain("機器人");
    expect(src).not.toContain("random");
    expect(src).toContain("邀請朋友");
    expect(src).toContain("加入朋友的房號");
  });

  it("the routes accept only friend mode", () => {
    const src = readSource("src/server/routes/zone-pk-routes.ts");
    expect(src).toContain('z.enum(["friend"])');
    expect(src).not.toContain('"random"');
    expect(src).not.toContain('"bot"');
    expect(src).not.toContain("difficulty");
  });
});

describe("async-challenge labelling (honest, never same-time play)", () => {
  it("labels the challenge as async, not live/realtime", () => {
    expect(ZONE_PK_ASYNC_LABEL).toContain("非同步挑戰");
    expect(ZONE_PK_ASYNC_LABEL).toContain("先做完、再比成績");
    expect(ZONE_PK_ASYNC_LABEL).not.toContain("即時");
    expect(ZONE_PK_ASYNC_LABEL).not.toContain("實時");
  });

  it("the component carries the async label and never claims live play", () => {
    const src = readSource("src/components/ZonePk.tsx");
    expect(src).toContain("非同步挑戰（先做完、再比成績）");
    expect(src).toContain("這不是即時對戰");
    expect(src).not.toContain("即時配對");
    expect(src).not.toContain("實時對戰");
    expect(src).not.toContain("live");
  });

  it("the routes return the async label on every response", () => {
    const src = readSource("src/server/routes/zone-pk-routes.ts");
    expect(src).toContain("asyncLabel: ZONE_PK_ASYNC_LABEL");
  });
});

describe("friend room codes", () => {
  it("joinCode produces a short 6-char code from the unambiguous alphabet", () => {
    for (let i = 0; i < 20; i += 1) {
      const code = joinCode();
      expect(code).toMatch(/^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$/);
    }
  });

  it("the routes expose the room-code lookup, join, submit and state endpoints", () => {
    const routes = readSource("src/server/routes/zone-pk-routes.ts");
    expect(routes).toContain("/zones/pk/rooms/:code");
    expect(routes).toContain("/zones/pk/:id/join");
    expect(routes).toContain("/zones/pk/:id/submit");
    expect(routes).toContain("/zones/pk/:id");
    expect(routes).toContain("/zones/pk/challenge");
    const ui = readSource("src/components/ZonePk.tsx");
    expect(ui).toContain("?room=");
    expect(ui).toContain("複製邀請連結");
  });

  it("scores are never trusted from the client (server looks them up by attemptId)", () => {
    const src = readSource("src/server/zone-pk.ts");
    expect(src).toContain("listeningAttempts");
    expect(src).toContain("attempt.setId !== challenge.setId");
    const routes = readSource("src/server/routes/zone-pk-routes.ts");
    expect(routes).toContain("attemptId: z.string().uuid()");
    expect(routes).not.toMatch(/score:\s*z\.number/);
  });
});

describe("migration 0154", () => {
  it("creates the two zone-PK tables idempotently, with no bot columns", () => {
    const sql = readSource("drizzle/0154_zone_pk.sql");
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "zone_pk_challenges"');
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "zone_pk_entries"');
    expect(sql).toContain("zone_pk_entries_challenge_user_uq");
    expect(sql).not.toContain("bot_score");
    expect(sql).not.toContain("bot_seed");
    expect(sql).not.toContain("difficulty");
  });
});
