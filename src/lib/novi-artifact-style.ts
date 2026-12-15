/**
 * Novi 產物風格（Wei 2026-12-15 23:29）。
 *
 * 學生用自己的話指定風格（手寫／塗鴉／極簡／粉彩／可愛／深色…），
 * 系統解析成渲染參數並混合；沒指定就用預設風格，不另外問。
 * 選到的風格會顯示在同意卡上，讓學生知道有被聽見。
 */

export type ArtifactStyleId =
  | "default"
  | "handwritten"
  | "doodle"
  | "minimal"
  | "pastel"
  | "cute"
  | "dark";

export type ArtifactStyle = {
  /** 混合後的風格 id 清單；沒指定時只有 default。 */
  ids: ArtifactStyleId[];
  /** 顯示用標籤，例如「手寫＋塗鴉」；預設是「預設薄荷」。 */
  label: string;
  /** 學生原話裡的風格詞（自調提示詞），顯示在同意卡。 */
  promptText: string | null;
  handwritten: boolean;
  doodle: boolean;
  minimal: boolean;
  pastel: boolean;
  cute: boolean;
  dark: boolean;
  palette: {
    bg: string;
    ink: string;
    muted: string;
    accent: string;
    paperLine: string | null;
  };
};

const STYLE_KEYWORDS: Array<{ id: Exclude<ArtifactStyleId, "default">; label: string; pattern: RegExp }> = [
  { id: "handwritten", label: "手寫", pattern: /手寫|手繪筆記|筆記風|handwrit|hand-drawn note/i },
  { id: "doodle", label: "塗鴉", pattern: /塗鴉|doodle|手繪風|插畫風/i },
  { id: "minimal", label: "極簡", pattern: /極簡|簡約|minimal|乾淨俐落|素一點/i },
  { id: "pastel", label: "粉彩", pattern: /粉彩|馬卡龍|pastel|柔和配色|淺色系/i },
  { id: "cute", label: "可愛", pattern: /可愛|cute|萌|少女|粉紅/i },
  { id: "dark", label: "深色", pattern: /深色|暗色|黑底|dark|夜間模式/i },
];

export const DEFAULT_ARTIFACT_STYLE: ArtifactStyle = {
  ids: ["default"],
  label: "預設薄荷",
  promptText: null,
  handwritten: false,
  doodle: false,
  minimal: false,
  pastel: false,
  cute: false,
  dark: false,
  palette: { bg: "#F7FBFA", ink: "#1e293b", muted: "#64748b", accent: "#0E9F8A", paperLine: null },
};

/**
 * 解析學生提示詞裡的風格。沒指定 → 預設風格（不問）。
 * 多個風格詞會混合（例如「粉彩手寫塗鴉」）。
 */
export function parseArtifactStyle(userText: string): ArtifactStyle {
  // 同意卡快選覆寫（「風格：極簡」）優先於原提示詞風格。
  const override = (userText ?? "").match(/風格：([^\s，。]+)/)?.[1];
  const text = override ?? userText ?? "";
  const matched = STYLE_KEYWORDS.filter((s) => s.pattern.test(text));
  if (!matched.length) return { ...DEFAULT_ARTIFACT_STYLE, palette: { ...DEFAULT_ARTIFACT_STYLE.palette } };

  const ids = matched.map((s) => s.id);
  const has = (id: Exclude<ArtifactStyleId, "default">) => ids.includes(id);
  const promptWords = matched
    .map((s) => text.match(s.pattern)?.[0])
    .filter(Boolean)
    .join("＋");

  const palette = { ...DEFAULT_ARTIFACT_STYLE.palette };
  if (has("handwritten") || has("doodle")) {
    // 筆記紙：米白紙面＋藍筆墨色＋橫線。
    palette.bg = "#FFFDF4";
    palette.ink = "#243b6b";
    palette.muted = "#5b6b8c";
    palette.paperLine = "rgba(96,140,220,0.20)";
  }
  if (has("pastel")) {
    palette.bg = "#FFF7FB";
    palette.accent = "#E88BB8";
    if (!has("handwritten") && !has("doodle")) palette.ink = "#4a3b52";
  }
  if (has("cute")) {
    palette.bg = "#FFF5F8";
    palette.accent = "#F06FA8";
    if (!has("handwritten") && !has("doodle")) palette.ink = "#59324a";
  }
  if (has("minimal")) {
    palette.bg = "#FFFFFF";
    palette.accent = "#334155";
    palette.paperLine = null;
  }
  if (has("dark")) {
    palette.bg = "#141B26";
    palette.ink = "#F1F5F9";
    palette.muted = "#A8B6C6";
    palette.accent = "#2DD4BF";
    palette.paperLine = has("handwritten") || has("doodle") ? "rgba(148,197,255,0.16)" : null;
  }

  return {
    ids,
    label: matched.map((s) => s.label).join("＋"),
    promptText: promptWords || null,
    handwritten: has("handwritten"),
    doodle: has("doodle"),
    minimal: has("minimal"),
    pastel: has("pastel"),
    cute: has("cute"),
    dark: has("dark"),
    palette,
  };
}

/** 同意卡上顯示的一行：讓學生看到風格有被聽見；預設也明示，不另外問。 */
export function artifactStyleLine(style: ArtifactStyle): string {
  return style.ids.includes("default")
    ? "風格：預設薄荷（想換可以在訊息裡說，例如手寫、塗鴉、粉彩）"
    : `風格：${style.label}${style.promptText ? `（依你說的「${style.promptText}」）` : ""}`;
}
