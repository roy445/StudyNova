/**
 * Real Christmas snowfall: recognizable snowflake shapes (not dots).
 *
 * One entry per flake (26). The rendered fall stays light on the white
 * page: globals.css halves it (every 2nd flake hidden, snowfall opacity
 * 0.35), and ThemeLayer renders "gold"-tone flakes as pale grey (#e2e8f0),
 * never saturated gold. Sizes, fall speeds, sway and spin are all varied
 * so the fall reads as snow at a glance. Delays are negative so flakes
 * are already distributed mid-fall on first paint. Larger flakes fall
 * faster, like real snow. Deterministic on purpose: the same list renders
 * on server and client, so there is no hydration mismatch.
 */

export type SnowflakeTone = "white" | "gold";

export type SnowflakeConfig = {
  /** Horizontal position, percent of viewport width. */
  left: number;
  /** Flake diameter in px. */
  size: number;
  /** Seconds for one full fall from above the viewport to below it. */
  fallSeconds: number;
  /** Negative offset into the fall animation, seconds. */
  fallDelaySeconds: number;
  /** Seconds for one sway cycle (side to side). */
  swaySeconds: number;
  /** Negative offset into the sway animation, seconds. */
  swayDelaySeconds: number;
  /** Sway amplitude in px. */
  swayPx: number;
  /** Seconds for one full rotation. */
  spinSeconds: number;
  /** Spin counter-clockwise instead of clockwise. */
  spinReverse: boolean;
  /** Flake opacity, 0-1. */
  opacity: number;
  tone: SnowflakeTone;
};

export const SNOWFLAKES: SnowflakeConfig[] = [
  { left: 3, size: 22, fallSeconds: 10, fallDelaySeconds: -2, swaySeconds: 4.2, swayDelaySeconds: -1, swayPx: 34, spinSeconds: 26, spinReverse: false, opacity: 0.9, tone: "white" },
  { left: 8, size: 13, fallSeconds: 17, fallDelaySeconds: -9, swaySeconds: 5.1, swayDelaySeconds: -2.5, swayPx: 46, spinSeconds: 34, spinReverse: true, opacity: 0.65, tone: "white" },
  { left: 12, size: 18, fallSeconds: 13, fallDelaySeconds: -5, swaySeconds: 3.8, swayDelaySeconds: -0.6, swayPx: 28, spinSeconds: 22, spinReverse: false, opacity: 0.85, tone: "white" },
  { left: 17, size: 11, fallSeconds: 19, fallDelaySeconds: -14, swaySeconds: 5.6, swayDelaySeconds: -3.2, swayPx: 52, spinSeconds: 38, spinReverse: true, opacity: 0.6, tone: "white" },
  { left: 21, size: 25, fallSeconds: 9, fallDelaySeconds: -1, swaySeconds: 3.4, swayDelaySeconds: -1.8, swayPx: 24, spinSeconds: 20, spinReverse: false, opacity: 0.95, tone: "white" },
  { left: 26, size: 15, fallSeconds: 14, fallDelaySeconds: -7, swaySeconds: 4.6, swayDelaySeconds: -0.8, swayPx: 38, spinSeconds: 30, spinReverse: true, opacity: 0.75, tone: "white" },
  { left: 30, size: 20, fallSeconds: 12, fallDelaySeconds: -4, swaySeconds: 4.0, swayDelaySeconds: -2.2, swayPx: 30, spinSeconds: 24, spinReverse: false, opacity: 0.88, tone: "white" },
  { left: 35, size: 12, fallSeconds: 18, fallDelaySeconds: -11, swaySeconds: 5.3, swayDelaySeconds: -4, swayPx: 48, spinSeconds: 36, spinReverse: true, opacity: 0.62, tone: "white" },
  { left: 39, size: 23, fallSeconds: 10, fallDelaySeconds: -6, swaySeconds: 3.6, swayDelaySeconds: -1.2, swayPx: 26, spinSeconds: 21, spinReverse: false, opacity: 0.92, tone: "white" },
  { left: 44, size: 14, fallSeconds: 16, fallDelaySeconds: -3, swaySeconds: 4.9, swayDelaySeconds: -3.6, swayPx: 42, spinSeconds: 32, spinReverse: true, opacity: 0.7, tone: "white" },
  { left: 48, size: 26, fallSeconds: 9, fallDelaySeconds: -8, swaySeconds: 3.2, swayDelaySeconds: -0.4, swayPx: 22, spinSeconds: 19, spinReverse: false, opacity: 0.95, tone: "white" },
  { left: 52, size: 16, fallSeconds: 13, fallDelaySeconds: -12, swaySeconds: 4.4, swayDelaySeconds: -2.8, swayPx: 36, spinSeconds: 28, spinReverse: true, opacity: 0.8, tone: "white" },
  { left: 57, size: 11, fallSeconds: 19, fallDelaySeconds: -2, swaySeconds: 5.8, swayDelaySeconds: -1.5, swayPx: 55, spinSeconds: 40, spinReverse: false, opacity: 0.58, tone: "white" },
  { left: 59, size: 18, fallSeconds: 12, fallDelaySeconds: -6, swaySeconds: 4.2, swayDelaySeconds: -1.2, swayPx: 33, spinSeconds: 24, spinReverse: true, opacity: 0.87, tone: "white" },
  { left: 61, size: 19, fallSeconds: 12, fallDelaySeconds: -6, swaySeconds: 4.3, swayDelaySeconds: -1.4, swayPx: 32, spinSeconds: 25, spinReverse: false, opacity: 0.86, tone: "white" },
  { left: 65, size: 12, fallSeconds: 18, fallDelaySeconds: -10, swaySeconds: 5.4, swayDelaySeconds: -2.1, swayPx: 50, spinSeconds: 37, spinReverse: true, opacity: 0.64, tone: "gold" },
  { left: 69, size: 24, fallSeconds: 10, fallDelaySeconds: -3, swaySeconds: 3.5, swayDelaySeconds: -0.9, swayPx: 26, spinSeconds: 21, spinReverse: false, opacity: 0.93, tone: "white" },
  { left: 73, size: 14, fallSeconds: 15, fallDelaySeconds: -8, swaySeconds: 4.8, swayDelaySeconds: -3.0, swayPx: 40, spinSeconds: 31, spinReverse: true, opacity: 0.72, tone: "white" },
  { left: 77, size: 21, fallSeconds: 11, fallDelaySeconds: -5, swaySeconds: 3.9, swayDelaySeconds: -1.6, swayPx: 30, spinSeconds: 23, spinReverse: false, opacity: 0.9, tone: "gold" },
  { left: 81, size: 11, fallSeconds: 20, fallDelaySeconds: -13, swaySeconds: 5.7, swayDelaySeconds: -3.8, swayPx: 54, spinSeconds: 39, spinReverse: true, opacity: 0.6, tone: "white" },
  { left: 85, size: 17, fallSeconds: 13, fallDelaySeconds: -4, swaySeconds: 4.1, swayDelaySeconds: -0.7, swayPx: 34, spinSeconds: 26, spinReverse: false, opacity: 0.84, tone: "white" },
  { left: 88, size: 13, fallSeconds: 17, fallDelaySeconds: -9, swaySeconds: 5.0, swayDelaySeconds: -2.6, swayPx: 44, spinSeconds: 33, spinReverse: true, opacity: 0.68, tone: "gold" },
  { left: 91, size: 23, fallSeconds: 9, fallDelaySeconds: -2, swaySeconds: 3.3, swayDelaySeconds: -1.1, swayPx: 24, spinSeconds: 20, spinReverse: false, opacity: 0.94, tone: "white" },
  { left: 94, size: 15, fallSeconds: 14, fallDelaySeconds: -7, swaySeconds: 4.5, swayDelaySeconds: -2.0, swayPx: 38, spinSeconds: 29, spinReverse: true, opacity: 0.76, tone: "white" },
  { left: 97, size: 12, fallSeconds: 19, fallDelaySeconds: -11, swaySeconds: 5.5, swayDelaySeconds: -3.4, swayPx: 50, spinSeconds: 38, spinReverse: false, opacity: 0.62, tone: "gold" },
  { left: 99, size: 10, fallSeconds: 20, fallDelaySeconds: -15, swaySeconds: 5.9, swayDelaySeconds: -4.2, swayPx: 56, spinSeconds: 41, spinReverse: true, opacity: 0.58, tone: "white" },
];

/**
 * SVG path for a six-armed snowflake in a 100x100 viewBox, centred at 50,50.
 * "full" adds small side branches to every arm (readable at 16px and up);
 * "simple" is a bare six-arm star for the smallest flakes, where branches
 * would blur into a blob. Returns only the `d` attribute content.
 */
export function buildSnowflakePath(variant: "full" | "simple"): string {
  const cx = 50;
  const cy = 50;
  const round = (n: number) => Math.round(n * 10) / 10;
  const segments: string[] = [];
  for (const deg of [0, 60, 120, 180, 240, 300]) {
    const rad = (deg * Math.PI) / 180;
    const tipX = round(cx + 44 * Math.cos(rad));
    const tipY = round(cy + 44 * Math.sin(rad));
    segments.push(`M${cx} ${cy}L${tipX} ${tipY}`);
    if (variant === "full") {
      const bx = cx + 27 * Math.cos(rad);
      const by = cy + 27 * Math.sin(rad);
      for (const offset of [-38, 38]) {
        const branchRad = ((deg + offset) * Math.PI) / 180;
        const ex = round(bx + 13 * Math.cos(branchRad));
        const ey = round(by + 13 * Math.sin(branchRad));
        segments.push(`M${round(bx)} ${round(by)}L${ex} ${ey}`);
      }
    }
  }
  return segments.join("");
}
