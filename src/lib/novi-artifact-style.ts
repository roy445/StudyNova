/**
 * Novi 產物風格系統（Wei 2026-12-16：使用者有千萬種，不能只應付一種）。
 *
 * 每種風格都是獨立的視覺語言：自己的紙紋、框線、標題帶、條目卡、
 * 裝飾與字體模式，不是換個顏色或多三個小圖示。學生用自己的話說
 * （手寫／塗鴉／漫畫／黑板／霓虹／復古／海洋／星空…中英文同義詞），
 * 解析成渲染參數；多個風格詞以第一個為主版面、其餘混合配色與裝飾。
 * 沒指定就用預設薄荷，不另外問。
 */

export type ArtifactStyleId =
  | "default" | "handwritten" | "doodle" | "minimal" | "pastel" | "cute" | "dark"
  | "neon" | "retro" | "nature" | "ocean" | "galaxy" | "comic" | "watercolor"
  | "chalkboard" | "editorial" | "luxury" | "sport";

export type ArtifactVisual = {
  pattern: "none" | "lines" | "dots" | "grid" | "halftone" | "stars" | "waves" | "diagonal" | "blobs";
  frame: "card" | "sketch" | "none" | "thick" | "dashed" | "double" | "sticky";
  header: "band" | "wavy" | "burst" | "masthead" | "pill" | "plain" | "stripe";
  decor: "none" | "doodles" | "hearts" | "leaves" | "bubbles" | "planets" | "chalk" | "gold" | "bolts";
  font: "print" | "hand";
  card: string;       // 條目區底色（可為 transparent）
  accent2: string;    // 第二強調色
  highlight: string;  // 螢光筆色
  radius: number;
  tilt: boolean;      // 條目卡微傾斜（塗鴉便利貼）
};

export type ArtifactStyle = {
  ids: ArtifactStyleId[];
  label: string;
  promptText: string | null;
  handwritten: boolean; doodle: boolean; minimal: boolean;
  pastel: boolean; cute: boolean; dark: boolean;
  palette: { bg: string; ink: string; muted: string; accent: string; paperLine: string | null };
  visual: ArtifactVisual;
};

type Def = { label: string; pattern: RegExp; palette: ArtifactStyle["palette"]; visual: ArtifactVisual };

const V = (v: Partial<ArtifactVisual>): ArtifactVisual => ({
  pattern: "none", frame: "card", header: "band", decor: "none", font: "print",
  card: "rgba(255,255,255,0.65)", accent2: "#F59E0B", highlight: "#fff3a6", radius: 28, tilt: false, ...v,
});

export const ARTIFACT_STYLE_DEFS: Record<Exclude<ArtifactStyleId, "default">, Def> = {
  handwritten: { label: "手寫", pattern: /手寫|手繪筆記|筆記風|handwrit|hand-drawn note|notebook/i,
    palette: { bg: "#FFFDF4", ink: "#243b6b", muted: "#5b6b8c", accent: "#0E9F8A", paperLine: "rgba(96,140,220,0.20)" },
    visual: V({ pattern: "lines", frame: "sketch", header: "wavy", font: "hand", card: "rgba(255,253,244,0.55)" }) },
  doodle: { label: "塗鴉", pattern: /塗鴉|doodle|手繪風|插畫風|sketchy|scribble/i,
    palette: { bg: "#FFFBEA", ink: "#263238", muted: "#5f6b73", accent: "#F97316", paperLine: null },
    visual: V({ pattern: "dots", frame: "sticky", header: "wavy", decor: "doodles", font: "hand", card: "#FFF3C4", accent2: "#EC4899", highlight: "#FDE68A", radius: 18, tilt: true }) },
  minimal: { label: "極簡", pattern: /極簡|簡約|minimal|乾淨俐落|素一點|留白|北歐/i,
    palette: { bg: "#FFFFFF", ink: "#1f2937", muted: "#6b7280", accent: "#334155", paperLine: null },
    visual: V({ frame: "none", header: "plain", card: "transparent", accent2: "#94A3B8", highlight: "#E2E8F0", radius: 4 }) },
  pastel: { label: "粉彩", pattern: /粉彩|馬卡龍|pastel|柔和配色|淺色系|奶油色/i,
    palette: { bg: "#FFF7FB", ink: "#4a3b52", muted: "#8a7396", accent: "#E88BB8", paperLine: null },
    visual: V({ pattern: "blobs", header: "pill", card: "rgba(255,255,255,0.72)", accent2: "#8FD8CB", highlight: "#FFE3F1", radius: 44 }) },
  cute: { label: "可愛", pattern: /可愛|cute|萌|少女|粉紅|kawaii|甜美/i,
    palette: { bg: "#FFF5F8", ink: "#59324a", muted: "#9a6b82", accent: "#F06FA8", paperLine: null },
    visual: V({ pattern: "dots", header: "pill", decor: "hearts", card: "rgba(255,255,255,0.8)", accent2: "#FFB3CD", highlight: "#FFD6E7", radius: 48 }) },
  dark: { label: "深色", pattern: /深色|暗色|黑底|dark|夜間模式/i,
    palette: { bg: "#141B26", ink: "#F1F5F9", muted: "#A8B6C6", accent: "#2DD4BF", paperLine: null },
    visual: V({ card: "rgba(255,255,255,0.06)", accent2: "#38BDF8", highlight: "rgba(45,212,191,0.35)" }) },
  neon: { label: "霓虹", pattern: /霓虹|neon|賽博|cyberpunk|電競|未來感|科技感/i,
    palette: { bg: "#0B0620", ink: "#F5F3FF", muted: "#B8B2E8", accent: "#22D3EE", paperLine: null },
    visual: V({ pattern: "grid", frame: "double", header: "stripe", card: "rgba(124,58,237,0.16)", accent2: "#F472B6", highlight: "rgba(34,211,238,0.4)", radius: 14 }) },
  retro: { label: "復古", pattern: /復古|retro|懷舊|老派|vintage|70年代|80年代/i,
    palette: { bg: "#F7E8C9", ink: "#4A2C14", muted: "#8A6242", accent: "#D96C27", paperLine: null },
    visual: V({ pattern: "halftone", frame: "double", header: "stripe", card: "#FFF6DE", accent2: "#2E7D6B", highlight: "#F5C86B", radius: 10 }) },
  nature: { label: "森系", pattern: /森系|自然|森林|植物|nature|forest|綠意|文青/i,
    palette: { bg: "#F2F7EC", ink: "#2F4630", muted: "#687C66", accent: "#5B8C5A", paperLine: null },
    visual: V({ pattern: "blobs", decor: "leaves", header: "pill", card: "rgba(255,255,255,0.75)", accent2: "#A8C686", highlight: "#DCECC8", radius: 36 }) },
  ocean: { label: "海洋", pattern: /海洋|海邊|ocean|sea|藍色系|水感|清涼/i,
    palette: { bg: "#EAF6FB", ink: "#123B5C", muted: "#5B7E99", accent: "#0E7FB8", paperLine: null },
    visual: V({ pattern: "waves", decor: "bubbles", header: "pill", card: "rgba(255,255,255,0.78)", accent2: "#38BDF8", highlight: "#BAE6FD", radius: 36 }) },
  galaxy: { label: "星空", pattern: /星空|宇宙|銀河|galaxy|space|星際|夢幻紫/i,
    palette: { bg: "#171233", ink: "#F3EFFF", muted: "#BDB3E8", accent: "#A78BFA", paperLine: null },
    visual: V({ pattern: "stars", decor: "planets", card: "rgba(167,139,250,0.14)", accent2: "#F9A8D4", highlight: "rgba(167,139,250,0.45)", radius: 30 }) },
  comic: { label: "漫畫", pattern: /漫畫|comic|manga|美式漫畫|波普|pop art/i,
    palette: { bg: "#FFF7D6", ink: "#171717", muted: "#57534E", accent: "#E63946", paperLine: null },
    visual: V({ pattern: "halftone", frame: "thick", header: "burst", card: "#FFFFFF", accent2: "#FFC300", highlight: "#FFE45E", radius: 6 }) },
  watercolor: { label: "水彩", pattern: /水彩|watercolor|暈染|柔焦|藝術感/i,
    palette: { bg: "#FCFAF5", ink: "#3D405B", muted: "#7D7F96", accent: "#81B29A", paperLine: null },
    visual: V({ pattern: "blobs", frame: "dashed", header: "wavy", card: "rgba(255,255,255,0.55)", accent2: "#E07A5F", highlight: "#F2CC8F", radius: 40 }) },
  chalkboard: { label: "黑板", pattern: /黑板|chalkboard|粉筆|教室風/i,
    palette: { bg: "#22392F", ink: "#F8FAF5", muted: "#C9D6CB", accent: "#FDE68A", paperLine: null },
    visual: V({ frame: "dashed", header: "wavy", decor: "chalk", font: "hand", card: "rgba(255,255,255,0.04)", accent2: "#FCA5A5", highlight: "rgba(253,230,138,0.35)", radius: 16 }) },
  editorial: { label: "雜誌", pattern: /雜誌|報紙|editorial|newspaper|雜誌風|排版感/i,
    palette: { bg: "#FAF7F0", ink: "#171717", muted: "#66615A", accent: "#B91C1C", paperLine: null },
    visual: V({ frame: "none", header: "masthead", card: "transparent", accent2: "#171717", highlight: "#E7E0CF", radius: 2 }) },
  luxury: { label: "高級", pattern: /高級|奢華|luxury|金色|黑金|質感|精品/i,
    palette: { bg: "#12100D", ink: "#F5EEDD", muted: "#B9AB8C", accent: "#C9A227", paperLine: null },
    visual: V({ frame: "double", header: "plain", decor: "gold", card: "rgba(201,162,39,0.07)", accent2: "#E7C873", highlight: "rgba(201,162,39,0.4)", radius: 12 }) },
  sport: { label: "運動", pattern: /運動|sport|熱血|活力|動感|球隊/i,
    palette: { bg: "#F4F7FF", ink: "#14213D", muted: "#5B6B8C", accent: "#2563EB", paperLine: null },
    visual: V({ pattern: "diagonal", header: "stripe", decor: "bolts", card: "#FFFFFF", accent2: "#F97316", highlight: "#BFDBFE", radius: 16 }) },
};

const ORDER = Object.keys(ARTIFACT_STYLE_DEFS) as Array<Exclude<ArtifactStyleId, "default">>;

export const DEFAULT_ARTIFACT_STYLE: ArtifactStyle = {
  ids: ["default"], label: "預設薄荷", promptText: null,
  handwritten: false, doodle: false, minimal: false, pastel: false, cute: false, dark: false,
  palette: { bg: "#F7FBFA", ink: "#1e293b", muted: "#64748b", accent: "#0E9F8A", paperLine: null },
  visual: V({ card: "rgba(255,255,255,0.65)" }),
};

export function parseArtifactStyle(userText: string): ArtifactStyle {
  const override = (userText ?? "").match(/風格：([^\s，。]+)/)?.[1];
  const text = override ?? userText ?? "";
  // 依在句子中出現的順序：第一個是主版面，其餘混合。
  const matched = ORDER
    .map((id) => ({ id, def: ARTIFACT_STYLE_DEFS[id], at: text.search(ARTIFACT_STYLE_DEFS[id].pattern) }))
    .filter((m) => m.at >= 0)
    .sort((a, b) => a.at - b.at);
  if (!matched.length) return { ...DEFAULT_ARTIFACT_STYLE, palette: { ...DEFAULT_ARTIFACT_STYLE.palette }, visual: { ...DEFAULT_ARTIFACT_STYLE.visual } };

  const primary = matched[0];
  const ids = matched.map((m) => m.id);
  const has = (id: ArtifactStyleId) => ids.includes(id as never);
  const palette = { ...primary.def.palette };
  const visual = { ...primary.def.visual };
  // 次要風格混合：手寫字體、裝飾、第二強調色帶進來，不蓋掉主版面。
  for (const m of matched.slice(1)) {
    if (m.def.visual.font === "hand") visual.font = "hand";
    if (visual.decor === "none" && m.def.visual.decor !== "none") visual.decor = m.def.visual.decor;
    visual.accent2 = m.def.palette.accent;
    if (has("dark") || has("galaxy") || has("neon") || has("chalkboard") || has("luxury")) {
      // 深色系混合時保留主版面但確保文字可讀：主風格非深色時換深底淺字。
      if (!["dark", "galaxy", "neon", "chalkboard", "luxury"].includes(primary.id)) {
        const darkDef = matched.find((x) => ["dark", "galaxy", "neon", "chalkboard", "luxury"].includes(x.id))!;
        palette.bg = darkDef.def.palette.bg; palette.ink = darkDef.def.palette.ink; palette.muted = darkDef.def.palette.muted;
      }
    }
  }
  if (visual.font === "hand" && !palette.paperLine && primary.id === "handwritten") palette.paperLine = "rgba(96,140,220,0.20)";

  return {
    ids, label: matched.map((m) => m.def.label).join("＋"),
    promptText: matched.map((m) => text.match(m.def.pattern)?.[0]).filter(Boolean).join("＋") || null,
    handwritten: has("handwritten") || visual.font === "hand" && has("chalkboard"),
    doodle: has("doodle"), minimal: has("minimal"), pastel: has("pastel"), cute: has("cute"),
    dark: ["dark", "galaxy", "neon", "chalkboard", "luxury"].some((id) => has(id as ArtifactStyleId)),
    palette, visual,
  };
}

export function artifactStyleLine(style: ArtifactStyle): string {
  return style.ids.includes("default")
    ? "風格：預設薄荷（想換可以在訊息裡說，例如手寫、塗鴉、漫畫、黑板、霓虹）"
    : `風格：${style.label}${style.promptText ? `（依你說的「${style.promptText}」）` : ""}`;
}
