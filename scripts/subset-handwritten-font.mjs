/**
 * Build-time handwritten font subsetting (Wei 2026-12-15: real handwritten
 * characters, not printed font with decorations).
 *
 * Full Iansui (芫荽, OFL) is 9.4MB and Caveat (OFL) ~0.4MB; shipping them
 * whole would bloat every traced function. Instead subset at build time to
 * the charset students actually hit (scripts/handwritten-charset.txt:
 * Big5 level-1 common characters + every CJK character used in this repo,
 * ~5.6k glyphs) plus ASCII/punctuation/bopomofo. Rare characters outside
 * the subset fall back to Noto Sans CJK at render time (canvas font stack),
 * never tofu.
 *
 * Output lands in src/server/fonts/, which next.config.ts already traces
 * ONLY into the API dispatcher / queue-drain / font route
 * (outputFileTracingIncludes) — no tracing change, no node_modules paths
 * (pnpm symlinks there broke a deployment on 2026-12-15).
 *
 * Fail-soft: if subsetting fails the build continues and handwritten style
 * falls back to the printed CJK font instead of breaking the deploy.
 */
import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";

const require = createRequire(import.meta.url);
const root = process.cwd();
const outDir = path.join(root, "src", "server", "fonts");

async function subsetOne({ pkg, file, out, text }) {
  const src = path.join(root, "node_modules", pkg, file);
  if (!fs.existsSync(src)) throw new Error(`font source missing: ${src}`);
  const subsetFont = require("subset-font");
  const result = await subsetFont(fs.readFileSync(src), text, { targetFormat: "truetype" });
  fs.writeFileSync(path.join(outDir, out), result);
  const license = path.join(root, "node_modules", pkg, "LICENSE_FONT");
  if (fs.existsSync(license)) {
    fs.copyFileSync(license, path.join(outDir, out.replace(/-Subset\.ttf$/, "-LICENSE.txt")));
  }
  console.log(`[handwritten-font] ${out}: ${(result.length / 1024).toFixed(0)}KB`);
}

async function main() {
  const charset = fs.readFileSync(path.join(root, "scripts", "handwritten-charset.txt"), "utf8");
  const asciiPunct = Array.from({ length: 0x7f - 0x20 }, (_, i) => String.fromCharCode(0x20 + i)).join("");
  const extra = "，。、；：？！「」『』（）【】《》〈〉…—～·﹏﹋＼／｜＠＃＄％＾＆＊＋＝＜＞＄€£¥°±×÷√∞≤≥≠→←↑↓↔★☆♥♡✓✔✗✘○●◎△▲▽▼□■◇◆※§¶†‡•‣◦";
  const bopomofo = Array.from({ length: 0x312f - 0x3105 + 1 }, (_, i) => String.fromCharCode(0x3105 + i)).join("");
  await subsetOne({
    pkg: "@expo-google-fonts/iansui",
    file: "400Regular/Iansui_400Regular.ttf",
    out: "Iansui-Subset.ttf",
    text: charset + asciiPunct + extra + bopomofo,
  });
  await subsetOne({
    pkg: "@expo-google-fonts/caveat",
    file: "700Bold/Caveat_700Bold.ttf",
    out: "Caveat-Subset.ttf",
    text: asciiPunct + extra,
  });
}

main().catch((error) => {
  console.warn(`[handwritten-font] subsetting failed, handwritten style will fall back to printed font: ${error.message}`);
});
