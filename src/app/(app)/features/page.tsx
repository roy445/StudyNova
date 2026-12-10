"use client";

import Link from "next/link";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import { useApi } from "@/lib/api";
import { isAdminRole } from "@/lib/is-admin";

type Feature = { href: string; icon: SymbolName; image?: string; title: string; description: string; tone: string; isNew?: boolean };

const FEATURES: Feature[] = [
  { href: "/ielts", icon: "ielts", title: "IELTS 專區", description: "雅思聽力 Part 1–4 練習、核心單字與 VOA 每日聽力", tone: "cyan" },
  { href: "/toeic", icon: "toeic", title: "TOEIC 專區", description: "多益聽力 Part 1–4 練習、核心單字與 VOA 每日聽力", tone: "violet" },
  { href: "/ai", icon: "nova", title: "Novi AI 助教", description: "提問、解析與執行學習操作", tone: "violet" },
  { href: "/study", icon: "study", title: "學習中心", description: "教材、AI 出題、錯題與單字", tone: "cyan" },
  { href: "/english-reader", icon: "reader", image: "/brand/english-reader-feature.png", title: "英文雜誌閱讀器", description: "上傳英文雜誌、PDF 或句子，AI 分析單字並逐句朗讀高亮（PRO）", tone: "rose" },
  { href: "/vocabulary-overview", icon: "translate", title: "單字總覽", description: "A～Z、國中 2000 單、高中 7000 單，支援單字卡、朗讀與 AI", tone: "cyan" },
  { href: "/ai-question-converter", icon: "convert", title: "AI 題目互動化", description: "PDF 題目先預覽，再建立互動題組", tone: "violet" },
  { href: "/ai-quiz", icon: "clipboard", title: "AI 測驗", description: "建立互動測驗並查看解析", tone: "violet" },
  { href: "/learning", icon: "book", title: "線上學習", description: "依章節閱讀課程與教材", tone: "blue" },
  { href: "/learning", icon: "play", image: "/brand/studynova-logo-square.png", title: "影片學習", description: "段考限時重點整理講解影片（Nova Pro／試看碼）", tone: "cyan", isNew: true },
  { href: "/solve", icon: "camera", title: "拍照解題", description: "上傳題目取得步驟解析", tone: "emerald" },
  { href: "/chemistry", icon: "science", title: "數學與自然", description: "公式、化學式與科學工具", tone: "amber" },
  { href: "/weekly", icon: "weekly", title: "每週小考", description: "完成週考並查看解析", tone: "amber" },
  { href: "/challenge", icon: "challenge", title: "好友挑戰", description: "與同學進行限時練習", tone: "rose" },
  { href: "/pk", icon: "duel", title: "線上 PK", description: "真人配對即時作答競賽", tone: "rose" },
  { href: "/grades", icon: "grades", title: "成績分析", description: "查看成績、弱科與趨勢", tone: "blue" },
  { href: "/essay", icon: "pen", title: "作文批改", description: "取得文章結構與表達建議", tone: "emerald" },
  { href: "/announcements", icon: "bell", title: "重要更新公告", description: "查看 v1.2.0 新功能、使用規則與詳細說明", tone: "violet" },
  { href: "/ai", icon: "spark", title: "新版 Novi 星旅", description: "固定式 AI 助教、個人化學習建議與透明等待", tone: "violet" },
  { href: "/dashboard", icon: "badge", title: "Nova 任務與獎勵", description: "完成簡單每日／每週任務，直接領取 Nova 與 XP", tone: "gold" },
  { href: "/introduce", icon: "home", title: "v1.2.0 更新介紹", description: "了解 StudyNova 的新功能與學習體驗", tone: "cyan" },
  { href: "/compress", icon: "archive", title: "智慧壓縮", description: "整理與壓縮學習檔案", tone: "cyan" },
];

const toneClass: Record<string, string> = {
  violet: "border-[#c4b5fd] bg-[#ede9fe] hover:border-[#8b5cf6]",
  cyan: "border-[#7dd3fc] bg-[#ddf4ff] hover:border-[#1cb0f6]",
  blue: "border-[#93c5fd] bg-[#eff6ff] hover:border-[#1cb0f6]",
  emerald: "border-[#86efac] bg-[#d7ffb8] hover:border-[#58cc02]",
  amber: "border-[#fcd34d] bg-[#fef3c7] hover:border-[#ffc800]",
  rose: "border-[#fca5a5] bg-[#ffdfe0] hover:border-[#ff4b4b]",
  gold: "border-[#fcd34d] bg-[#fef3c7] hover:border-[#ffc800]",
};

export default function FeaturesPage() {
  const me = useApi<{ user: { role: string } | null }>("/auth/me");
  // Zones are admin-only while they are unfinished. Defaults to non-admin
  // until /auth/me proves otherwise (fail closed).
  const isAdmin = isAdminRole(me.data?.user?.role);
  return (
    <main className="mx-auto w-full max-w-6xl py-1 sm:py-5">
      <header className="mb-4 border-b border-[#e2e8f0] pb-4">
        <p className="text-[11px] font-semibold uppercase tracking-[.22em] text-[#0b6fa4]/80">StudyNova</p>
        <h1 className="mt-1 text-2xl font-black tracking-tight text-[#1e293b] sm:text-3xl">功能總覽</h1>
        <p className="mt-1 text-sm text-muted">選擇你現在要使用的學習工具</p>
      </header>
      <section aria-label="StudyNova 功能列表" className="grid grid-cols-2 gap-2 sm:grid-cols-2 sm:gap-3 lg:grid-cols-3">
        {FEATURES.map((feature) => {
          const closed = feature.href === "/ielts" || feature.href === "/toeic";
          const disabled = closed && !isAdmin;
          return (
          <Link key={`${feature.href}:${feature.title}`} href={feature.href} aria-disabled={disabled} onClick={disabled ? (event) => event.preventDefault() : undefined} tabIndex={disabled ? -1 : undefined} className={`group flex min-h-[104px] items-center gap-2 rounded-2xl border p-3 transition duration-150 hover:-translate-y-0.5 hover:bg-[#f1f5f9] focus:outline-none focus:ring-2 focus:ring-cyan-300/60 sm:min-h-[92px] sm:gap-3 sm:p-4 ${toneClass[feature.tone]}${disabled ? " pointer-events-none opacity-75 border-dashed bg-[#f8fafc]" : ""}`}>
            <span className="grid h-9 w-9 shrink-0 place-items-center overflow-hidden rounded-xl bg-[#f1f5f9] text-[#0b6fa4] sm:h-11 sm:w-11">{feature.image ? <img src={feature.image} alt="" className="h-full w-full object-cover" /> : <SymbolIcon name={feature.icon} size={20} />}</span>
            <span className="min-w-0">
              <span className="flex items-center gap-1.5 text-xs font-bold text-[#1e293b] sm:text-sm">{feature.title}{disabled && <b className="rounded-full bg-white/15 px-1.5 py-0.5 text-[8px] text-slate-500">尚未完成</b>}{feature.isNew && <b className="rounded-full bg-[#ff4b4b] px-1.5 py-0.5 text-[8px] text-white">NEW</b>}</span>
              <span className="mt-1 block text-[10px] leading-4 text-muted sm:text-xs sm:leading-5">{feature.description}</span>
            </span>
            {!disabled && <span className="ml-auto hidden text-lg text-slate-400 transition group-hover:translate-x-0.5 group-hover:text-slate-500 sm:block">→</span>}
          </Link>
          );
        })}
      </section>
    </main>
  );
}
