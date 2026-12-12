"use client";

import Image from "next/image";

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

/** StudyNova square logo supplied by the product owner. The source art is intentionally kept intact. */
export function LogoMark({ size = 60, glow = true }: { size?: number; glow?: boolean }) {
  return (
    <Image
      src="/brand/studynova-logo-square.png"
      width={size}
      height={size}
      alt=""
      aria-hidden="true"
      sizes={`${size}px`}
      className={glow ? "rounded-full shadow-[0_2px_0_#e2e8f0]" : "rounded-full"}
    />
  );
}

/** The horizontal wordmark. `variant="sidebar"` is the dedicated teal-background
 *  version (white hexagon + white "Study" + coral "Nova", transparent bg) for
 *  the green desktop sidebar — the normal dark-teal wordmark is unreadable
 *  there (Wei 2026-12-11 21:33). Every other call site (white/light
 *  backgrounds) uses the default variant. The white-text variant file stays
 *  an unwired backup — do not wire it (see tests/sidebar-logo.test.ts). */
export function Wordmark({ size = 26, variant = "default" }: { size?: number; variant?: "default" | "sidebar" }) {
  return (
    <Image
      src={variant === "sidebar" ? "/brand/studynova-logo-sidebar.webp" : "/brand/studynova-logo-horizontal.webp"}
      alt="StudyNova"
      width={Math.round(size * 7.4)}
      height={Math.round(size * 4.95)}
      sizes="(max-width: 640px) 72vw, 360px"
      className="h-auto max-h-20 w-auto max-w-full object-contain object-left"
    />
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
