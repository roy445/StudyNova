import type { SVGProps } from "react";

export type SymbolName = "home" | "study" | "nova" | "challenge" | "duel" | "profile" | "grades" | "weekly" | "report" | "admin" | "search" | "bell" | "settings" | "pen" | "camera" | "question" | "book" | "shop" | "badge" | "audio" | "math" | "science" | "social" | "share" | "spark" | "archive" | "tag" | "wrench" | "palette" | "flag" | "megaphone" | "toolbox" | "users" | "crown" | "vial" | "chat" | "shield" | "cpu" | "clock" | "gauge" | "clipboard" | "target" | "database" | "file" | "translate" | "school" | "timer" | "inbox" | "zap" | "pie" | "gift" | "activity" | "alert" | "history" | "reader" | "play" | "convert" | "check" | "ielts" | "toeic" | "ielts-coach" | "toeic-coach" | "speaking";

type Props = SVGProps<SVGSVGElement> & { name: SymbolName; size?: number; active?: boolean };

const paths: Record<SymbolName, string> = {
  home: "M3 10.5 12 3l9 7.5v9a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 19.5v-9ZM8 21v-6h8v6",
  study: "M4 5.5A2.5 2.5 0 0 1 6.5 3H20v16H6.5A2.5 2.5 0 0 0 4 21.5v-16ZM4 5.5v16M8 7h8M8 11h8",
  nova: "M12 2 14.5 9.5 22 12l-7.5 2.5L12 22l-2.5-7.5L2 12l7.5-2.5L12 2Z",
  challenge: "M5 4h14v16H5zM8 8h8M8 12h5M8 16h8",
  duel: "M4 4l6 6m-4-6 4 4m-3 6-3 3m10-13 6-6m-4 4-2-2m5 8 3 3m-6-6-6 6m5-3 3 3m-3-7-6 6m8-1 3 3",
  profile: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4 21a8 8 0 0 1 16 0",
  grades: "M4 19V5m0 14h16M8 16l3-4 3 2 5-7",
  weekly: "M6 3v3M18 3v3M4 8h16M5 5h14a1 1 0 0 1 1 1v13H4V6a1 1 0 0 1 1-1ZM8 12h3M8 16h6",
  report: "M5 3h14v18H5zM8 7h8M8 11h8M8 15h5",
  admin: "M4 4h16v16H4zM8 8h8M8 12h5M8 16h8",
  search: "m20 20-4.5-4.5M10.5 17a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13Z",
  bell: "M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9ZM10 21h4",
  settings: "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8Zm0-6v3m0 14v3M4.2 4.2l2.1 2.1m11.4 11.4 2.1 2.1M2 12h3m14 0h3M4.2 19.8l2.1-2.1M17.7 6.3l2.1-2.1",
  pen: "m4 20 4.2-1 9.7-9.7a2.1 2.1 0 0 0-3-3L5.2 16 4 20ZM14 7l3 3M4 20h16",
  camera: "M4 7h3l1.5-2h7L17 7h3v12H4V7Zm8 3.2a3.3 3.3 0 1 0 0 6.6 3.3 3.3 0 0 0 0-6.6Z",
  question: "M4 4h16v16H4zM8 8h8M8 12h6M8 16h4",
  book: "M4 4h7a3 3 0 0 1 3 3v13H7a3 3 0 0 0-3 3V4Zm16 0h-6a3 3 0 0 0-3 3v13h7a3 3 0 0 1 3 3V4Z",
  shop: "M4 8h16l-1 12H5L4 8ZM3 8l2-4h14l2 4M9 12v4M15 12v4",
  badge: "M12 3l2.2 2.1 3-.3.8 2.9 2.6 1.5-1.5 2.6.8 2.9-2.9.8-1.5 2.6-2.6-1.5-2.6 1.5-1.5-2.6-2.9-.8.8-2.9L3.9 9.2l2.6-1.5.8-2.9 3 .3L12 3Z",
  audio: "M4 14a2 2 0 0 0 2 2h2V8H6a2 2 0 0 0-2 2v4Zm4 2 5 4V4L8 8m9 1a5 5 0 0 1 0 6m2-9a9 9 0 0 1 0 12",
  math: "M4 18 9 6l4 12 3-7 4 7M7 13h4",
  science: "M9 3h6M10 3v6l-5 9a2 2 0 0 0 1.8 3h10.4A2 2 0 0 0 19 18l-5-9V3M7 16h10",
  social: "M4 5h16v14H4zM4 9h16M8 5v14M16 5v14",
  share: "M21 5a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z M9 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z M21 19a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z M8.59 13.51 15.42 17.49 M15.41 6.51 8.59 10.49",
  spark: "M12 3l1.2 6.8L20 12l-6.8 1.2L12 20l-1.2-6.8L4 12l6.8-2.2L12 3Z",
  archive: "M4 7h16v13H4zM3 4h18v3H3zM9 11h6",
  tag: "M3 3h8l9 9-8 8-9-9V3Z M7.5 7.5h.01",
  wrench: "M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z",
  palette: "M12 22a10 10 0 1 1 10-10c0 4.99-3.657 6-6.5 6a2.5 2.5 0 0 0-2.5 2.5c0 .5-.5 1-1 1s-1-.5-1-1a5 5 0 0 1 1-3Z M7.5 10.5h.01 M12 7.5h.01 M16.5 10.5h.01",
  flag: "M5 21V3 M5 4h12l-2.5 4L17 12H5",
  megaphone: "M4 10v4h3l5 4V6L7 10H4Z M16 9a4 4 0 0 1 0 6 M18.5 6.5a8 8 0 0 1 0 11",
  toolbox: "M4 8h16v12a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V8Z M9 8V6a3 3 0 0 1 6 0v2 M4 13h16",
  users: "M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2 M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z M22 21v-2a4 4 0 0 0-3-3.87 M16 3.13a4 4 0 0 1 0 7.75",
  crown: "M3 7l4.5 3.5L12 4l4.5 6.5L21 7l-1.5 11h-15L3 7Z M5 21h14",
  vial: "M9 3h6 M10 3v6l-4.5 8A2.5 2.5 0 0 0 7.8 21h8.4a2.5 2.5 0 0 0 2.3-4L14 9V3 M7.5 14.5h9",
  chat: "M4 4h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H9l-5 4V5a1 1 0 0 1 1-1Z M8 9h8 M8 13h5",
  shield: "M12 3l7 3v5c0 5-3.5 8.5-7 10-3.5-1.5-7-5-7-10V6l7-3Z M9 12l2 2 4-4",
  cpu: "M7 7h10v10H7Z M10 2v3 M14 2v3 M10 19v3 M14 19v3 M2 10h3 M2 14h3 M19 10h3 M19 14h3",
  clock: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z M12 7v5l3 2",
  gauge: "M5 19a9 9 0 1 1 14 0 M12 14l3.5-5 M12 14h.01",
  clipboard: "M9 4h6v3H9Z M7 5H6a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V6a1 1 0 0 0-1-1h-1 M9 12l2 2 4-4",
  target: "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10Z M12 12h.01",
  database: "M12 8c4.4 0 8-1.1 8-2.5S16.4 3 12 3 4 4.1 4 5.5 7.6 8 12 8Z M4 5.5v13C4 19.9 7.6 21 12 21s8-1.1 8-2.5v-13 M4 12c0 1.4 3.6 2.5 8 2.5s8-1.1 8-2.5",
  file: "M6 2h8l4 4v16H6V2Z M14 2v4h4 M9 12h6 M9 16h6",
  translate: "M4 6h8 M8 4v2c0 3.5-2 6.5-4.5 8 M5.5 9.5c1 2 2.8 3.8 5 4.8 M13 20l4.5-10L22 20 M14.8 16.5h5.4",
  school: "M3 21h18 M5 21v-8l7-5 7 5v8 M9 21v-5h6v5",
  timer: "M10 2h4 M12 4v3 M12 9a7 7 0 1 0 0 14 7 7 0 0 0 0-14Z M12 12v4l2.5 2",
  inbox: "M4 13l2.5-8h11L20 13v6a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1v-6Z M4 13h5a3 3 0 0 0 6 0h5",
  zap: "M13 2 4.5 13.5H11l-1 8.5L18.5 10H12l1-8Z",
  pie: "M21 12a9 9 0 1 1-9-9 M12 3v9h9",
  gift: "M4 9h16v11a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9Z M12 9v12 M4 13h16 M12 9C9 9 8 7 9 5.5 10 4 12 6 12 9Z M12 9c3 0 4-2 3-3.5C14 4 12 6 12 9Z",
  activity: "M3 12h4l2.5-7 4 14 2.5-7h5",
  alert: "M12 3 2.5 20h19L12 3Z M12 10v4 M12 17.5h.01",
  history: "M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8 M3 3v5h5 M12 7v5l4 2",
  reader: "M4 5h13v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V5Z M17 8h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-2 M8 9h5 M8 13h5 M8 17h3",
  play: "M8 5l11 7-11 7V5Z",
  convert: "M4 7h13l-3-3 M20 17H7l3 3",
  check: "M4 12.5l5 5L20 6.5",
  ielts: "M9 18a6 6 0 1 0 0-12 6 6 0 0 0 0 12Z M3 12h12 M9 6c-2.2 1.8-2.2 10.2 0 12 M9 6c2.2 1.8 2.2 10.2 0 12 M17.5 9.5a3 3 0 0 1 0 5 M20 9a3.5 3.5 0 0 1 0 6",
  toeic: "M8 6a4 4 0 0 1 8 0 M8 6v3 M16 6v3 M4 9h16v10a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V9Z M9 9V7a3 3 0 0 1 6 0v2 M4 14h16",
  // 專區助理教練（圖示版占位）：Wei 另外提供 WebP 頭像後，ZoneAssistant 會優先用圖片，圖示只作備援。
  "ielts-coach": "M12 3 2 8l10 5 10-5-10-5Z M6 10.5V16c0 1.5 2.7 3 6 3s6-1.5 6-3v-5.5 M22 8v6",
  "toeic-coach": "M12 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7Z M5 21a7 7 0 0 1 14 0 M12 11l-1.5 3 1.5 4 1.5-4-1.5-3Z",
  speaking: "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3Z M5 11a7 7 0 0 0 14 0 M12 18v3",
};

export function SymbolIcon({ name, size = 20, active, className, ...props }: Props) {
  // Icons inherit currentColor from their parent; when no colour is given,
  // default to dark slate on white (teal when active) so strokes stay readable.
  const fallback = active ? "text-[#0b7a6b]" : "text-[#1e293b]";
  return <svg {...props} className={className ?? fallback} width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={active ? 2.35 : 1.8} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"><path d={paths[name]} /></svg>;
}
