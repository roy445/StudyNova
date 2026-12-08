"use client";

import { useState, type ReactNode } from "react";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import type { ZoneNavCategory } from "@/components/ZoneBottomNav";

/**
 * 專區「選擇畫面」的總覽格子：先選類別與模式，再進入正式測驗區。
 * 格子上的數字是教材目錄的真實數量（聽力 24 份、單字 IELTS 7,298／TOEIC 4,062、
 * VOA 14 篇、閱讀 12 篇；閱讀篇數由統籌提供，樹裡目前沒有閱讀資料可對照）。
 * 點格子是「選擇」，不是同一頁跳轉——選好後下方出現該類別的選擇面板，
 * 在面板選好模式、按開始才進入正式測驗區。
 */

export type ZoneOverviewCounts = {
  listening: number;
  vocab: number;
  reading: number;
  voa: number;
};

type ZoneOverviewProps = {
  zone: "ielts" | "toeic";
  counts: ZoneOverviewCounts;
  active: ZoneNavCategory;
  onSelect: (category: ZoneNavCategory) => void;
};

const CARDS: Array<{
  key: ZoneNavCategory;
  title: string;
  icon: SymbolName;
  meta: (counts: ZoneOverviewCounts) => string;
  desc: string;
}> = [
  {
    key: "listening",
    title: "聽力",
    icon: "audio",
    meta: (counts) => `${counts.listening} 份練習`,
    desc: "Part 1–4，先選模式再測驗",
  },
  {
    key: "vocab",
    title: "單字",
    icon: "book",
    meta: (counts) => `${counts.vocab.toLocaleString("en-US")} 字`,
    desc: "核心單字，複習不扣額度",
  },
  {
    key: "reading",
    title: "閱讀",
    icon: "reader",
    meta: (counts) => `${counts.reading} 篇文章`,
    desc: "文章閱讀與題目作答",
  },
  {
    key: "voa",
    title: "VOA",
    icon: "play",
    meta: (counts) => `${counts.voa} 篇故事`,
    desc: "每天一篇，先聽再看逐字稿",
  },
  {
    key: "speaking",
    title: "口說",
    icon: "speaking",
    meta: () => "AI 對話練習",
    desc: "依考試流程分段對話",
  },
  {
    key: "pk",
    title: "PK",
    icon: "duel",
    meta: () => "好友挑戰",
    desc: "同一份聽力，非同步比成績",
  },
];

export default function ZoneOverview({ zone, counts, active, onSelect }: ZoneOverviewProps) {
  const accent = zone === "ielts" ? "cyan" : "violet";
  const selectedClass =
    accent === "cyan"
      ? "border-cyan-300/70 bg-cyan-300/10 ring-2 ring-cyan-300/40"
      : "border-violet-300/70 bg-violet-300/10 ring-2 ring-violet-300/40";
  const selectedText = accent === "cyan" ? "text-cyan-100" : "text-violet-100";

  return (
    <div className="grid grid-cols-2 gap-2 sm:grid-cols-3" role="group" aria-label="選擇練習類別">
      {CARDS.map((card) => {
        const selected = active === card.key;
        return (
          <button
            key={card.key}
            type="button"
            aria-pressed={selected}
            onClick={() => onSelect(card.key)}
            className={`min-h-11 rounded-2xl border p-4 text-left transition hover:-translate-y-0.5 ${
              selected ? selectedClass : "border-white/10 bg-white/[.03] hover:border-white/25"
            }`}
          >
            <span className={`flex items-center gap-2 font-black ${selected ? selectedText : "text-white"}`}>
              <SymbolIcon name={card.icon} size={20} active={selected} />
              {card.title}
              {selected && <span className="ml-auto text-xs font-bold">已選擇</span>}
            </span>
            <span className="mt-1 block text-sm font-bold text-slate-100">{card.meta(counts)}</span>
            <span className="mt-0.5 block text-xs leading-5 text-muted">{card.desc}</span>
          </button>
        );
      })}
    </div>
  );
}

/**
 * 選擇畫面上的分組區塊：標題清楚分組，內容多時可以收起。
 * 預設展開；隊友與分享這類次要區塊可以預設收起。
 */
export function ZoneSection({
  title,
  subtitle,
  defaultOpen = true,
  children,
}: {
  title: string;
  subtitle?: string;
  defaultOpen?: boolean;
  children: ReactNode;
}) {
  const [open, setOpen] = useState(defaultOpen);
  return (
    <section className="zone-section space-y-4" aria-label={title}>
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 className="text-lg font-black text-white">{title}</h2>
          {subtitle && <p className="mt-1 text-sm leading-6 text-muted">{subtitle}</p>}
        </div>
        <button
          type="button"
          aria-expanded={open}
          onClick={() => setOpen((value) => !value)}
          className="min-h-11 shrink-0 rounded-xl border border-white/15 bg-white/5 px-3 text-sm font-bold text-slate-100"
        >
          {open ? "收起 ▾" : "展開 ▸"}
        </button>
      </div>
      {open && <div className="space-y-5">{children}</div>}
    </section>
  );
}
