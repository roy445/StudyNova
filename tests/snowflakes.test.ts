import { describe, expect, it } from "vitest";
import { SNOWFLAKES, buildSnowflakePath } from "@/lib/snowflakes";

describe("buildSnowflakePath", () => {
  it("draws six arms from the centre in both variants", () => {
    for (const variant of ["full", "simple"] as const) {
      const d = buildSnowflakePath(variant);
      expect(d.match(/M50 50L/g)?.length).toBe(6);
    }
  });

  it("full variant adds two side branches per arm", () => {
    const full = buildSnowflakePath("full");
    const simple = buildSnowflakePath("simple");
    // 6 arms + 12 branches = 18 segments; simple has only the 6 arms.
    expect(full.split("M").length - 1).toBe(18);
    expect(simple.split("M").length - 1).toBe(6);
  });

  it("stays inside the 100x100 viewBox", () => {
    const d = buildSnowflakePath("full");
    const numbers = d.match(/-?\d+(\.\d+)?/g)?.map(Number) ?? [];
    expect(numbers.length).toBeGreaterThan(0);
    for (const n of numbers) {
      expect(n).toBeGreaterThanOrEqual(0);
      expect(n).toBeLessThanOrEqual(100);
    }
  });
});

describe("SNOWFLAKES config", () => {
  it("has enough flakes to read as snowfall", () => {
    expect(SNOWFLAKES.length).toBeGreaterThanOrEqual(20);
  });

  it("every flake is in range and already mid-fall on first paint", () => {
    for (const flake of SNOWFLAKES) {
      expect(flake.left).toBeGreaterThanOrEqual(0);
      expect(flake.left).toBeLessThanOrEqual(100);
      expect(flake.size).toBeGreaterThanOrEqual(10);
      expect(flake.size).toBeLessThanOrEqual(26);
      expect(flake.fallSeconds).toBeGreaterThanOrEqual(9);
      expect(flake.fallSeconds).toBeLessThanOrEqual(20);
      expect(flake.fallDelaySeconds).toBeLessThanOrEqual(0);
      expect(flake.swaySeconds).toBeGreaterThan(0);
      expect(flake.swayPx).toBeGreaterThan(0);
      expect(flake.spinSeconds).toBeGreaterThan(0);
      expect(flake.opacity).toBeGreaterThan(0);
      expect(flake.opacity).toBeLessThanOrEqual(1);
      expect(["white", "gold"]).toContain(flake.tone);
    }
  });

  it("mixes sizes, speeds and tones instead of uniform dots", () => {
    const sizes = new Set(SNOWFLAKES.map((f) => f.size));
    const falls = new Set(SNOWFLAKES.map((f) => f.fallSeconds));
    const tones = new Set(SNOWFLAKES.map((f) => f.tone));
    expect(sizes.size).toBeGreaterThanOrEqual(8);
    expect(falls.size).toBeGreaterThanOrEqual(8);
    expect(tones.size).toBe(2);
  });

  it("larger flakes fall faster, like real snow", () => {
    const large = SNOWFLAKES.filter((f) => f.size >= 22).map((f) => f.fallSeconds);
    const small = SNOWFLAKES.filter((f) => f.size <= 12).map((f) => f.fallSeconds);
    expect(Math.max(...large)).toBeLessThan(Math.min(...small));
  });
});
