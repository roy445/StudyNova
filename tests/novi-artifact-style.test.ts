import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { parseArtifactStyle, artifactStyleLine, ARTIFACT_STYLE_DEFS } from "@/lib/novi-artifact-style";
import { assessArtifactCrowding, detectNoviOutputIntent, enforceNoviOutputIntent } from "@/lib/novi-output-intent";
import { ensureHandwrittenCanvasFonts, handwrittenFontStack, renderNoteImagesFromBody } from "@/server/ai-artifact-render";

const tenWords = ["## WordBank 單字區", ...Array.from({ length: 10 }, (_, i) =>
  `· word${i + 1}：完整中文意思${i + 1}（補充：常見搭配與用法說明${i + 1}）（例句：This is a full example sentence for word${i + 1} in daily life.）`)].join("\n");

describe("Novi artifact style + one-image preference (Wei 2026-12-15 23:29)", () => {
  it("no style specified uses default and does not ask", () => {
    const style = parseArtifactStyle("幫我隨機挑10個然後生成圖片給我");
    expect(style.ids).toEqual(["default"]);
    expect(artifactStyleLine(style)).toContain("預設薄荷");
    const out = enforceNoviOutputIntent({ userText: "幫我隨機挑10個然後生成圖片給我", reply: "x", action: { type: "create_artifact", payload: { kind: "handwritten_note", title: "t", body: tenWords }, preview: "生成" } });
    expect(out.reply).not.toContain("太擠");
    expect((out.action?.payload as any)?.style?.label).toBe("預設薄荷");
    expect(out.action?.preview).toContain("風格：預設薄荷");
  });

  it("parses and blends user style words; consent override wins", () => {
    expect(parseArtifactStyle("手寫風格").handwritten).toBe(true);
    const blend = parseArtifactStyle("粉彩塗鴉手寫");
    expect(blend.label).toBe("粉彩＋塗鴉＋手寫"); // 出現順序：第一個主版面
    expect(blend.visual.font).toBe("hand");
    expect(parseArtifactStyle("手寫 風格：極簡").ids).toEqual(["minimal"]);
    expect(parseArtifactStyle("深色可愛").dark).toBe(true);
  });

  it("挑10個 parses as 10 words (no extra zones, supplement stays in items)", () => {
    const intent = detectNoviOutputIntent("幫我隨機挑10個然後生成圖片給我 要附完整意思和例句和補充 手寫風格");
    expect(intent.requestedWordCount).toBe(10);
    expect(intent.style.handwritten).toBe(true);
    const body = `${tenWords}\n## 易混淆提醒\n· efficient vs effective：不要搞混`;
    const rendered = renderNoteImagesFromBody("10字", body, { maxPages: 1, wordLimit: 10, wordOnly: true, style: intent.style });
    expect(rendered.images).toHaveLength(1);
    expect(rendered.zones.map((z) => z.kind)).toEqual(["wordbank"]);
    expect(rendered.zones[0].items).toHaveLength(10);
    expect(rendered.omittedCount).toBe(0);
  });

  it("10 words with meaning/example/supplement fits 1 long image without crowding question", () => {
    expect(assessArtifactCrowding({ body: tenWords, kind: "handwritten_note", requestedCount: 1 })).toBeNull();
    const rendered = renderNoteImagesFromBody("10字手寫", tenWords, { maxPages: 1, style: parseArtifactStyle("手寫塗鴉") });
    expect(rendered.images).toHaveLength(1);
    expect(rendered.omittedCount).toBe(0);
  });

  it("handwritten style uses real handwritten fonts, subset at build time", () => {
    // Wei 2026-12-15: real handwritten characters, not printed font + decorations.
    expect(handwrittenFontStack("body")).toContain("StudyNova Handwritten");
    expect(handwrittenFontStack("term")).toContain("StudyNova Handwritten EN");
    expect(handwrittenFontStack("body")).toContain("StudyNova CJK"); // rare-char fallback, never tofu
    const render = readFileSync("src/server/ai-artifact-render.ts", "utf8");
    expect(render).toContain("Iansui-Subset.ttf");
    expect(render).toContain("Caveat-Subset.ttf");
    const script = readFileSync("scripts/subset-handwritten-font.mjs", "utf8");
    expect(script).toContain("@expo-google-fonts/iansui");
    expect(script).toContain("handwritten-charset.txt");
    const pkg = JSON.parse(readFileSync("package.json", "utf8"));
    expect(pkg.scripts.build).toContain("subset-handwritten-font.mjs");
    expect(pkg.dependencies["@expo-google-fonts/iansui"]).toBeTruthy();
    // tracing already covers src/server/fonts/** — no next.config change needed
    expect(readFileSync("next.config.ts", "utf8")).toContain("./src/server/fonts/**/*");
    // subset files are build-generated, not committed binaries
    expect(readFileSync(".gitignore", "utf8")).toContain("Iansui-Subset.ttf");
    if (ensureHandwrittenCanvasFonts()) {
      const rendered = renderNoteImagesFromBody("手寫", tenWords, { maxPages: 1, style: parseArtifactStyle("手寫") });
      expect(rendered.images).toHaveLength(1);
    }
  });

  it("17 styles are truly distinct visual languages, doodle != handwritten", () => {
    const hw = parseArtifactStyle("手寫風格"), dd = parseArtifactStyle("塗鴉風格");
    expect(hw.visual.pattern).toBe("lines"); expect(dd.visual.pattern).toBe("dots");
    expect(dd.visual.frame).toBe("sticky"); expect(dd.visual.decor).toBe("doodles"); expect(dd.visual.tilt).toBe(true);
    expect(dd.palette.bg).not.toBe(hw.palette.bg);
    const sigs = new Set(Object.keys(ARTIFACT_STYLE_DEFS).map((id) => {
      const st = parseArtifactStyle(ARTIFACT_STYLE_DEFS[id as keyof typeof ARTIFACT_STYLE_DEFS].label);
      return [st.palette.bg, st.visual.pattern, st.visual.frame, st.visual.header, st.visual.decor].join("|");
    }));
    expect(sigs.size).toBeGreaterThanOrEqual(15);
    // many user phrasings
    for (const [text, id] of [["漫畫風","comic"],["黑板粉筆","chalkboard"],["霓虹賽博","neon"],["復古懷舊","retro"],["海洋清涼","ocean"],["星空銀河","galaxy"],["水彩暈染","watercolor"],["雜誌排版","editorial"],["黑金高級","luxury"],["運動熱血","sport"],["森系文青","nature"],["極簡留白","minimal"]] as const)
      expect(parseArtifactStyle(text).ids[0]).toBe(id);
    // rendered images differ byte-wise across styles
    const imgs = ["手寫","塗鴉","漫畫","黑板","霓虹","極簡"].map((w) =>
      renderNoteImagesFromBody("10字", tenWords, { maxPages: 1, style: parseArtifactStyle(w) }).images[0]);
    expect(new Set(imgs.map((b) => b.length)).size).toBeGreaterThanOrEqual(5);
  });

  it("download is separate from share and toolbar is at preview top", () => {
    const card = readFileSync("src/components/ArtifactResult.tsx", "utf8");
    expect(card).toContain("⬇ 下載");
    expect(card).toContain(">分享</button>");
    expect(card).not.toContain("分享／下載</button>");
    expect(card).toContain("link.download = filename");
    // download handler must not call navigator.share
    const downloadFn = card.slice(card.indexOf("async function downloadImage"), card.indexOf("return (", card.indexOf("async function downloadImage")));
    expect(downloadFn).not.toContain("navigator.share");
    expect(card.indexOf("⬇ 下載")).toBeLessThan(card.indexOf("<img src={imageUrl} alt={title} className=\"mx-auto"));
    for (const f of ["src/app/(app)/ai/page.tsx", "src/components/NoviFloatingChat.tsx"]) {
      const s = readFileSync(f, "utf8");
      expect(s).not.toContain("ArtifactStyleChips");
      expect(s).not.toContain("artifactStyle");
      expect(s).not.toContain("生成手寫重點／心智圖／PDF");
      expect(s).toContain('m.action.type === "create_artifact" ? "mt-2 text-xs"');
    }
  });
});

describe("artifact kind normalization (invalid_value regression)", () => {
  it("normalizes synonyms and style names, never throws", async () => {
    const { normalizeArtifactKind } = await import("@/lib/novi-output-intent");
    for (const k of ["doodle","塗鴉","handwritten","handwriting","image","png","note","comic","chalkboard","unknown_x","",null,undefined,42])
      expect(normalizeArtifactKind(k)).toBe("handwritten_note");
    expect(normalizeArtifactKind("mindmap")).toBe("mind_map");
    expect(normalizeArtifactKind("mind-map")).toBe("mind_map");
    expect(normalizeArtifactKind("心智圖")).toBe("mind_map");
    expect(normalizeArtifactKind("PDF")).toBe("pdf");
    expect(normalizeArtifactKind("document")).toBe("pdf");
  });
  it("enforce normalizes stored action kind and keeps handwritten style line", () => {
    const out = enforceNoviOutputIntent({ userText: "Unit10全部單字用手寫風格生成圖片", reply: "x",
      action: { type: "create_artifact", payload: { kind: "doodle", title: "t", body: "· a：甲" }, preview: "生成" } });
    expect((out.action?.payload as { kind: string }).kind).toBe("handwritten_note");
    expect(out.action?.preview).toContain("風格：手寫");
    expect(out.action?.preview).not.toContain("預設薄荷");
  });
  it("server fetches all unit words without model listing", () => {
    const routes = readFileSync("src/server/routes/ai-routes.ts", "utf8");
    const brain = readFileSync("src/server/novi-site-brain.ts", "utf8");
    expect(routes).toContain("buildUnitVocabArtifact(effectiveUserText)");
    expect(brain).toContain("export async function buildUnitVocabArtifact");
    expect(routes).toContain("normalizeArtifactKind(payload.kind)");
    expect(routes).not.toContain("}).parse(payload)");
  });
});
