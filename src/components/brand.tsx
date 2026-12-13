"use client";

import type { ReactNode } from "react";
import Image from "next/image";
import { SymbolIcon } from "./Symbol";

export type NoviState = "idle" | "thinking" | "happy" | "cheer" | "analyze" | "speak" | "success" | "error" | "remind" | "levelup";

/** 狀態點的顏色：小機器人是靜態圖，臉不會變，狀態改用右下角的彩色狀態點表示。 */
const STATE_COLOR: Record<NoviState, string> = {
  idle: "#0E9F8A",
  thinking: "#7CC7E8",
  happy: "#0e9f8a",
  cheer: "#ff7a6b",
  analyze: "#7CC7E8",
  speak: "#7CC7E8",
  success: "#34d399",
  error: "#fb7185",
  remind: "#FF7A6B",
  levelup: "#ff7a6b",
};

const STATE_LABEL: Record<NoviState, string> = {
  idle: "待命",
  thinking: "思考中",
  happy: "開心",
  cheer: "加油",
  analyze: "分析中",
  speak: "說話中",
  success: "完成",
  error: "發生錯誤",
  remind: "提醒",
  levelup: "升級",
};

/** 思考／分析／說話時，狀態點會脈衝。 */
const PULSING_STATES: NoviState[] = ["thinking", "analyze", "speak"];

/** StudyNova square mark——Wei 2026-12-13 17:58 選定的 SN 字母 mark
 *  （v6 選項 4「SN 字標組合」的上半部：青綠圓角方塊＋白色 SN）。
 *  透明底，白色 SN 字母是不透明的（去背時用 flood-fill 保留被青綠
 *  包住的白色字母，不要用單純亮度去背，否則字母會變透明）。
 *  渲染機制：不做 rounded-full 圓形裁切＋方框陰影（那會在白底頂欄上
 *  框出一個白色圓盤）；只用跟著透明形狀走的 drop-shadow，讓 mark
 *  直接融進背景。 */
export function LogoMark({ size = 60, glow = true }: { size?: number; glow?: boolean }) {
  return (
    <Image
      src="/brand/studynova-logo-sn-mark.png"
      width={size}
      height={size}
      alt=""
      aria-hidden="true"
      sizes={`${size}px`}
      className="bg-transparent"
      style={glow ? { filter: "drop-shadow(0 2px 3px rgba(30,41,59,0.18))" } : undefined}
    />
  );
}

/** The horizontal wordmark——Wei 2026-12-13 17:58 選定的 SN 字標組合
 *  （v6 選項 4），重排成橫式：左邊 SN mark＋右邊 StudyNova 字，
 *  透明底。`variant="sidebar"` 是專給青綠桌面側欄的反白版
 *  （白色方塊＋青綠 SN＋白色 StudyNova），因為正常版的深藍 Study
 *  和青綠方塊在青綠側欄上幾乎看不見（Wei 2026-12-11 21:33）。
 *  其他 call site（白／淺色背景）都用 default。白色橫式舊檔
 *  studynova-logo-horizontal-white.webp 仍是不接線的備份，不要接
 *  （見 tests/sidebar-logo.test.ts）。
 *  比例：新圖檔實為 2092x600（3.487:1），width/height 屬性必須是
 *  3.487:1；舊的 3:1 是上一版圖檔的比例。`size` 是縮放係數
 *  （沿用舊 call site 的語意），width=size*7.4，height=width/3.487。 */
export function Wordmark({ size = 26, variant = "default" }: { size?: number; variant?: "default" | "sidebar" }) {
  return (
    <Image
      src={variant === "sidebar" ? "/brand/studynova-logo-sn-sidebar.png" : "/brand/studynova-logo-sn-horizontal.png"}
      alt="StudyNova"
      width={Math.round(size * 7.4)}
      height={Math.round(size * 7.4 / 3.487)}
      sizes="(max-width: 640px) 72vw, 360px"
      className="h-auto max-h-20 w-auto max-w-full bg-transparent object-contain object-left"
    />
  );
}

/** 可見學生專區的標頭（mark＋專區名）：每個專區有自己的主題色
 *  （見 globals.css 的 .zone-theme-*，--zone-accent 系列變數）。
 *  mark 盡量用現有品牌資產：題庫／首頁用 StudyNova mark，AI 區用
 *  Novi 頭像，其他區用導覽列同款 SymbolIcon 做純色 chip，不產生
 *  新的假品牌圖。 */
export type ZoneId = "ai" | "question-bank" | "exam-hub" | "exam-vocabulary" | "exam-prep" | "leaderboard" | "dashboard" | "gsat";

function ZoneDefaultMark({ zone }: { zone: ZoneId }) {
  switch (zone) {
    case "ai":
      return <NoviAvatar size={44} />;
    case "question-bank":
    case "dashboard":
      return <LogoMark size={40} />;
    case "exam-hub":
      return <span className="zone-mark-icon"><SymbolIcon name="school" size={22} /></span>;
    case "exam-vocabulary":
      return <span className="zone-mark-icon"><SymbolIcon name="tag" size={22} /></span>;
    case "exam-prep":
      return <span className="zone-mark-icon"><SymbolIcon name="weekly" size={22} /></span>;
    case "leaderboard":
      return <span className="zone-mark-icon"><SymbolIcon name="crown" size={22} /></span>;
    case "gsat":
      return <span className="zone-mark-icon"><SymbolIcon name="history" size={22} /></span>;
  }
}

export function ZoneHeader({ zone, title, subtitle, kicker, mark, children }: { zone: ZoneId; title: string; subtitle?: string; kicker?: string; mark?: ReactNode; children?: ReactNode }) {
  return (
    <header className={`zone-header zone-theme-${zone}`}>
      <div className="zone-mark" aria-hidden="true">{mark ?? <ZoneDefaultMark zone={zone} />}</div>
      <div className="min-w-0">
        {kicker ? <p className="zone-kicker">{kicker}</p> : null}
        <h1 className="zone-title">{title}</h1>
        {subtitle ? <p className="zone-subtitle">{subtitle}</p> : null}
        {children}
      </div>
    </header>
  );
}

/**
 * Novi —— 全站唯一的 AI 助理外觀：小機器人（style A，薄荷綠＋白色，星星天線，肚子上有小書徽章）。
 * 頭像圖檔是 /brand/novi-stellar-avatar.png，全站所有 Novi 頭像都走這個元件、
 * 同一個圖檔；不管主題是什麼（包含聖誕主題），永遠都是這一個樣子，沒有舊版、
 * 沒有主題限定的替換。舊的外觀偏好不再被讀取，留著也不會生效。
 * 小機器人是靜態圖，臉不會變：狀態改用右下角的彩色狀態點表示（思考／分析／說話時會脈衝），
 * 無障礙標籤也會讀出目前狀態。
 */
export function NoviAvatar({
  size = 72,
  state = "idle",
  float = "none",
}: {
  size?: number;
  state?: NoviState;
  float?: string;
}) {
  const badge = Math.max(12, Math.round(size * 0.24));
  return (
    <div className={`relative select-none ${float === "float-hover" ? "anim-float" : ""}`} style={{ width: size, height: size, animationDuration: float === "float-hover" ? "2.6s" : undefined }} aria-label={`Novi 狀態：${STATE_LABEL[state]}，小機器人外觀`}>
      {/* Mint avatar: soft teal-to-sky halo behind the robot; the art itself is untouched. */}
      <div className="absolute inset-0 rounded-full bg-gradient-to-br from-[#d9f2ee] via-white to-[#dceffb]" />
      <Image src="/brand/novi-stellar-avatar.png" width={size} height={size} alt="Novi AI" sizes={`${size}px`} className="relative h-full w-full rounded-full bg-white object-cover shadow-[0_3px_0_#1e293b] ring-[3px] ring-[#1e293b]" />
      <span
        title={`Novi 狀態：${STATE_LABEL[state]}`}
        className={`absolute bottom-0 right-0 rounded-full border-2 border-white shadow-[0_1px_3px_rgba(30,41,59,0.25)] ${PULSING_STATES.includes(state) ? "anim-pulse" : ""}`}
        style={{ width: badge, height: badge, background: STATE_COLOR[state] }}
      />
    </div>
  );
}

/** Confetti dots (direction B): teal / coral / sky / gold squares and
    dots used on the landing / loading screen. CSS-only, pointer-events
    none; hidden under prefers-reduced-motion by globals.css. */
export function StarField({ count = 26 }: { count?: number }) {
  const colors = ["#0e9f8a", "#ff7a6b", "#7cc7e8", "#ffc53d"];
  const seeds = Array.from({ length: count }, (_, i) => ({
    x: (i * 37 + 11) % 100,
    y: (i * 61 + 17) % 100,
    d: (i * 29) % 40 / 10,
    s: 4 + ((i * 19) % 22) / 10,
    color: colors[i % colors.length],
    square: i % 3 === 0,
    rotate: (i * 47) % 360,
  }));
  return (
    <div className="pointer-events-none absolute inset-0 overflow-hidden" aria-hidden>
      {seeds.map((s, i) => (
        <span
          key={i}
          className="game-confetti anim-pulse"
          style={{ left: `${s.x}%`, top: `${s.y}%`, width: s.s, height: s.s, background: s.color, borderRadius: s.square ? 2 : 999, transform: `rotate(${s.rotate}deg)`, animationDelay: `${s.d}s`, opacity: 0.55 }}
        />
      ))}
    </div>
  );
}
