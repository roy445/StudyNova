import { describe, expect, it } from "vitest";
import { readFileSync, writeFileSync } from "node:fs";
import { SNOWFLAKES, buildSnowflakePath } from "@/lib/snowflakes";

/**
 * Visual harness: builds a standalone HTML page from the REAL snowfall CSS
 * (extracted from src/app/globals.css) and the REAL flake markup (same
 * structure/classes/inline styles ThemeLayer renders), so a real browser
 * screenshot proves the flakes read as snowflakes, not dots.
 * Writes /tmp/snowfall-harness.html. Run the screenshot separately.
 */
describe("snowfall visual harness", () => {
  it("generates a harness page from the real CSS and flake markup", () => {
    const css = readFileSync("src/app/globals.css", "utf8");
    const start = css.indexOf(".christmas-snowfall {");
    const rmStart = css.indexOf("@media (prefers-reduced-motion: reduce)", start);
    const endLine = css.indexOf("\n}\n", rmStart) + 3;
    const snowCss = css.slice(start, endLine);
    expect(snowCss).toContain(".christmas-snowflake");
    expect(snowCss).toContain("snowflake-fall");
    expect(snowCss).not.toContain("radial-gradient");

    const flakes = SNOWFLAKES.map((flake) => {
      const variant = flake.size >= 16 ? "full" : "simple";
      return `<span class="christmas-snowflake" style="left:${flake.left}%;animation-duration:${flake.fallSeconds}s;animation-delay:${flake.fallDelaySeconds}s"><span class="christmas-snowflake-sway" style="animation-duration:${flake.swaySeconds}s;animation-delay:${flake.swayDelaySeconds}s;--snow-sway:${flake.swayPx}px"><svg width="${flake.size}" height="${flake.size}" viewBox="0 0 100 100" class="christmas-snowflake-svg" style="color:${flake.tone === "gold" ? "#ffc857" : "#ffffff"};opacity:${flake.opacity};animation-duration:${flake.spinSeconds}s;animation-direction:${flake.spinReverse ? "reverse" : "normal"}"><path d="${buildSnowflakePath(variant)}" fill="none" stroke="currentColor" stroke-width="${variant === "full" ? 6 : 7.5}" stroke-linecap="round" /><circle cx="50" cy="50" r="5" fill="currentColor" /></svg></span></span>`;
    }).join("\n");

    const html = `<!DOCTYPE html><html data-festival="christmas" data-festival-intensity="balanced" data-christmas-snow="on"><head><meta charset="utf-8"><style>
html{background:#041323} body{margin:0;background:linear-gradient(180deg,#041323 0%,#071a2b 54%,#06111f 100%);min-height:100vh;color:#f2fbf5;font-family:sans-serif}
.hero{position:relative;z-index:1;padding:120px 24px;text-align:center}
.hero h1{font-size:44px;margin:0} .hero p{color:#a9c6b4}
${snowCss}</style></head><body>
<div class="christmas-snowfall" aria-hidden="true">
${flakes}
</div>
<div class="hero"><h1>StudyNova</h1><p>Christmas snowfall harness — real page content underneath the snow</p></div>
</body></html>`;
    writeFileSync("/tmp/snowfall-harness.html", html);
    expect(flakes.match(/christmas-snowflake"/g)?.length).toBe(SNOWFLAKES.length);
    expect(html).toContain("snowflake-fall");
  });
});
