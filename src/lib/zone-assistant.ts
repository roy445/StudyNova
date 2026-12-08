/**
 * IELTS / TOEIC 專區助理的共用常數（客戶端與服務端共用，不可引用任何 server 模組）。
 */

export type ZoneAssistantZone = "ielts" | "toeic";

export type ZoneAssistantTone = "professional" | "encouraging" | "strict";
export type ZoneAssistantLanguage = "zh-TW" | "en" | "bilingual";
export type ZoneAssistantStrictness = "standard" | "strict" | "lenient";

export type ZoneAssistantSettings = {
  /** 回覆語氣：專業 / 鼓勵 / 嚴格。 */
  tone: ZoneAssistantTone;
  /** 講解語言：預設繁體中文。 */
  language: ZoneAssistantLanguage;
  /** 嚴格程度：嚴格會直接指出錯誤、不給模稜兩可的安慰。 */
  strictness: ZoneAssistantStrictness;
  /** 是否在回覆結尾附上「引用依據」段落。 */
  showEvidence: boolean;
  /** 語音偏好（瀏覽器朗讀用）：想用的語音名稱片段，空字串＝自動挑最自然的。 */
  voiceName?: string;
  /** 語音偏好語言：auto＝按教練預設（Ivy 英式、Victor 美式），或強制 en-GB / en-US。 */
  voiceLang?: "auto" | "en-GB" | "en-US";
};

/** platformSettings KV 的 key（每專區獨立）。 */
export const ZONE_ASSISTANT_SETTING_KEYS: Record<ZoneAssistantZone, string> = {
  ielts: "ielts_assistant_settings",
  toeic: "toeic_assistant_settings",
};

export const DEFAULT_ZONE_ASSISTANT_SETTINGS: ZoneAssistantSettings = {
  tone: "professional",
  language: "zh-TW",
  strictness: "strict",
  showEvidence: true,
  voiceName: "",
  voiceLang: "auto",
};

/** 專區助理的顯示名稱（Wei 命名）：IELTS 助理 Ivy（青色學術教練）、TOEIC 助理 Victor（紫色商務教練）。 */
export const ZONE_ASSISTANT_NAMES: Record<ZoneAssistantZone, string> = {
  ielts: "Ivy",
  toeic: "Victor",
};
