"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { NoviAvatar, Wordmark } from "@/components/brand";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import AnnouncementCarousel, { type HomeAnnouncementItem } from "@/components/AnnouncementCarousel";
import { MaintenanceCountdown } from "@/components/MaintenanceCountdown";
import { NoviConstruction } from "@/components/NoviConstruction";
import { formatTaipeiDateTime } from "@/lib/date-time";
import { maintenanceCategoryLabel } from "@/lib/maintenance";
import { useApi } from "@/lib/api";
import type { MaintenanceState } from "@/server/maintenance";

// 訪客頁功能清單（2026-12-11 全改版，Wei：「跟著功能增加一起改」）：
// 訪客頁只介紹學生端現在真正看得到、用得到的東西——刷題區、單字區、
// Novi 助理。沒有編造的功能、數據、見證或人數。
//
// 以後 Wei 開放一個新功能時，只要在這裡加一筆（id、圖示、標題、介紹、
// 幾個要點、登入後要去的頁面、色調），訪客頁的功能區就會多一張卡片，
// 不用重排整頁。色調只用 teal / sky / coral 三種，跟網站配色一致。
// 注意：還沒開放給學生的功能不要加進來（隱藏的功能不在這裡出現）。
type GuestFeature = {
  id: string;
  icon: SymbolName;
  eyebrow: string;
  title: string;
  desc: string;
  points: string[];
  href: string;
  tone: "teal" | "sky" | "coral";
};

const GUEST_FEATURES: GuestFeature[] = [
  {
    id: "exam-practice",
    icon: "question",
    eyebrow: "練習與複習",
    title: "刷題區",
    desc: "段考衝刺題目，照題目順序一題一題練。",
    points: ["公民、地理、歷史段考題目", "照題目順序，一題一題練", "計時衝刺模式"],
    href: "/login?next=%2Fdashboard",
    tone: "teal",
  },
  {
    id: "vocabulary",
    icon: "tag",
    eyebrow: "段考準備",
    title: "單字區",
    desc: "段考英文單字，翻面背誦、克漏字、模擬考。",
    points: ["記憶卡翻面背誦", "克漏字填空練習", "照 FSRS 排程複習"],
    href: "/login?next=%2Fexam-vocabulary",
    tone: "sky",
  },
  {
    id: "online-learning",
    icon: "book",
    eyebrow: "課程學習",
    title: "線上學習",
    desc: "線上課程，照科目、章節一步一步學。",
    points: ["科目、章節互動課程", "課程、互動教學、練習與回饋", "學習路徑幫你排好順序"],
    href: "/login?next=%2Flearning",
    tone: "teal",
  },
  {
    id: "novi",
    icon: "nova",
    eyebrow: "隨時都在",
    title: "Novi 助理",
    desc: "題目和單字卡住了，直接問 Novi。",
    points: ["題目卡住直接問", "單字意思、用法一起問", "隨時都能問，不用等"],
    href: "/login?next=%2Fai",
    tone: "coral",
  },
];

const STEPS = [
  ["01", "註冊一個帳號", "免費註冊，建立自己的 NOVA ID。"],
  ["02", "選刷題或背單字", "想練題目就去刷題區，想背單字就去單字區。"],
  ["03", "不會的就問 Novi", "題目或單字卡住了，直接問 Novi 就好。"],
] as const;

/** Category pill tint — same values as MaintenanceScreen, so the guest banner matches the logged-in maintenance screen. */
const MAINTENANCE_CATEGORY_TONE: Record<MaintenanceState["category"], string> = {
  maintenance: "border-amber-200/30 bg-amber-300/10 text-[#92400e]",
  repair: "border-cyan-200/30 bg-cyan-300/10 text-[#0b6fa4]",
  major_release: "border-violet-300/30 bg-violet-400/10 text-[#6d28d9]",
};

export default function LandingPageClient({ maintenance }: { maintenance?: MaintenanceState | null }) {
  const [ready, setReady] = useState(false);
  // 首頁公告：只顯示管理員已發布、排程已到、且勾選「顯示在首頁」的公告；沒有公告時整個區塊不出現，不放假內容。
  const homeAnnouncements = useApi<{ announcements: HomeAnnouncementItem[] }>("/announcements?home=true");
  const homeItems = homeAnnouncements.data?.announcements ?? [];

  // 維護期間（2026-12-11, Wei）：訪客頁頂部顯示大大的維護公告，註冊與
  // 登入入口全部停用，Novi 顯示敲鍵盤施工動畫。訪客頁本來沒有任何 Novi
  // 入口，所以施工中的 Novi 放在公告裡面（NoviConstruction）。
  const inMaintenance = maintenance?.enabled === true;
  const recoveryLabel = inMaintenance && maintenance?.estimatedRecoveryAt ? formatTaipeiDateTime(maintenance.estimatedRecoveryAt) : null;
  const startedLabel = inMaintenance && maintenance?.startedAt ? formatTaipeiDateTime(maintenance.startedAt) : null;

  useEffect(() => {
    const timer = window.setTimeout(() => setReady(true), 60);
    return () => window.clearTimeout(timer);
  }, []);

  return (
    <div className={`landing-page ${ready ? "landing-ready" : ""}`}>
      <header className="landing-nav">
        <Link href="/" className="landing-brand focus-ring" aria-label="StudyNova 首頁"><Wordmark size={38} /></Link>
        <nav className="hidden items-center gap-7 md:flex" aria-label="首頁導覽">
          <a href="#features" className="landing-nav-link focus-ring">學習功能</a>
          <a href="#start" className="landing-nav-link focus-ring">使用方式</a>
          {homeItems.length > 0 && <a href="#announcements" className="landing-nav-link focus-ring">最新公告</a>}
          <Link href="/faq" className="landing-nav-link focus-ring">常見問題</Link>
        </nav>
        <div className="flex items-center gap-2">
          {inMaintenance ? (
            <>
              <span className="landing-login cursor-not-allowed opacity-50" aria-disabled="true" title="維護期間暫停登入">登入</span>
              <span className="landing-signup cursor-not-allowed opacity-50" aria-disabled="true" title="維護期間暫停註冊">免費註冊</span>
            </>
          ) : (
            <>
              <Link href="/login" className="landing-login focus-ring">登入</Link>
              <Link href="/register" className="landing-signup focus-ring">免費註冊 <span aria-hidden="true">↗</span></Link>
            </>
          )}
        </div>
      </header>

      <main>
        {inMaintenance && maintenance && (
          <section className="mx-auto w-full max-w-5xl px-4 pt-6 sm:px-6" aria-label="系統維護公告">
            <div className="overflow-hidden rounded-t-[20px] border-[3px] border-b-0 border-[#1e293b] bg-[#fbbf24] py-2" aria-hidden="true">
              <p className="whitespace-nowrap text-center text-xs font-black tracking-wider text-[#1e293b]">{"🚧 系統維護中 · STUDYNOVA · 暫時維護 · ".repeat(6)}</p>
            </div>
            <div className="rounded-b-[20px] border-[3px] border-[#1e293b] bg-white px-5 py-8 text-center shadow-[0_4px_0_#1e293b] sm:px-10">
              <NoviConstruction className="mx-auto max-w-xl" subline="Novi 也在施工中，恢復後再回來問我" />
              <p className="mt-6 flex flex-wrap items-center justify-center gap-2">
                <span className={`rounded-full border-2 border-[#1e293b] px-3 py-1 text-xs font-black shadow-[0_2px_0_#1e293b] ${MAINTENANCE_CATEGORY_TONE[maintenance.category]}`}>{maintenanceCategoryLabel(maintenance.category)}</span>
                <span className="text-xs font-bold text-slate-400">{maintenance.badgeText}</span>
              </p>
              <h1 className="mt-3 text-2xl font-black tracking-tight text-[#1E293B] sm:text-4xl">{maintenance.title || "StudyNova 正在進行系統維護"}</h1>
              {maintenance.reason && <p className="mt-3 text-sm font-semibold text-[#92400e]">維護原因：{maintenance.reason}</p>}
              <p className="mx-auto mt-4 max-w-xl whitespace-pre-line text-sm leading-7 text-[#64748B] sm:text-base">{maintenance.description || "我們正在進行系統維護與更新。"}</p>
              {maintenance.notice && <p className="mx-auto mt-5 max-w-xl rounded-2xl border border-amber-200/15 bg-amber-300/[0.07] px-4 py-3 text-sm leading-6 text-[#92400e]">{maintenance.notice}</p>}
              <p className="mx-auto mt-5 max-w-xl rounded-2xl border-2 border-[#1e293b] bg-[#fff7ed] px-4 py-3 text-sm font-bold text-[#92400e]">維護期間暫停註冊與登入</p>
              <MaintenanceCountdown targetAt={maintenance.estimatedRecoveryAt} />
              <div className="mx-auto mt-6 grid max-w-xl gap-3 text-left sm:grid-cols-2">
                {maintenance.startedAt && <div className="rounded-2xl border border-[#e2e8f0] bg-[#F4FAF9] p-4"><p className="text-[11px] font-bold uppercase tracking-wider text-[#64748B]">開始時間</p><p className="mt-1 text-sm font-semibold text-[#1E293B]">{startedLabel}</p></div>}
                <div className={`rounded-2xl border border-amber-200/20 bg-amber-300/[0.06] p-4${maintenance.startedAt ? "" : " sm:col-span-2"}`}><p className="text-[11px] font-bold uppercase tracking-wider text-[#92400e]/75">預計恢復時間（台灣時間）</p><p className="mt-1 text-sm font-semibold text-[#92400e]">{recoveryLabel ?? "尚未公告"}</p>{!recoveryLabel && <p className="mt-1 text-xs leading-5 text-[#92400e]/70">恢復時間尚未公告，請稍候再回來查看。</p>}</div>
              </div>
            </div>
          </section>
        )}

        <section className="landing-hero">
          <div className="landing-hero-copy">
            <p className="landing-kicker"><span className="landing-kicker-dot" /> YOUR STUDY SPACE</p>
            <h1>刷題、背單字，<br /><span>都在同一個地方。</span></h1>
            <p className="landing-lead">StudyNova 現在就做兩件事：段考題目一題一題練，英文單字一張一張背。不會的題目和單字，直接問 Novi。</p>
            <div className="landing-actions">
              {inMaintenance ? (
                <span className="landing-primary cursor-not-allowed opacity-60" aria-disabled="true" title="維護期間暫停註冊與登入">維護期間暫停註冊與登入</span>
              ) : (
                <Link href="/register" className="landing-primary focus-ring">開始使用 <span aria-hidden="true">→</span></Link>
              )}
              <a href="#features" className="landing-secondary focus-ring">先了解功能</a>
            </div>
            {inMaintenance ? (
              <p className="landing-note">維護期間暫停註冊與登入，恢復後再回來。</p>
            ) : (
              <p className="landing-note"><span aria-hidden="true">✓</span> 免費註冊，建立自己的 NOVA ID；登入後，學習紀錄會留著。</p>
            )}
          </div>
          <div className="landing-preview" aria-label="StudyNova 學習空間示意">
            <div className="landing-preview-top">
              <div><span className="landing-preview-label">NOVI · 你的學習助理</span><h2>嗨，我是 Novi。</h2></div>
              <span className="novi-hero-bob shrink-0"><NoviAvatar size={56} state="happy" /></span>
            </div>
            <p className="landing-novi-bubble">今天想先練什麼？刷題還是背單字，不會的問我。</p>
            <div className="landing-preview-rule" />
            <div className="landing-preview-focus"><div className="landing-preview-check">✓</div><div><p>今日學習入口</p><span>刷題或背單字，先選一個開始</span></div><span className="landing-preview-arrow">→</span></div>
            <div className="landing-preview-grid"><div><SymbolIcon name="question" size={20} /><span>刷題區</span></div><div><SymbolIcon name="tag" size={20} /><span>單字區</span></div><div><SymbolIcon name="nova" size={20} /><span>Novi 助理</span></div></div>
            <div className="landing-preview-footer"><span className="landing-pulse" />StudyNova learning space <span>登入後就能直接開始</span></div>
          </div>
        </section>

        {homeItems.length > 0 && (
          <section id="announcements" className="landing-section" aria-label="最新公告">
            <div className="landing-section-heading"><div><p className="landing-kicker">ANNOUNCEMENTS</p><h2>最新公告</h2></div>{!inMaintenance && <Link href="/login?next=%2Fannouncements" className="landing-nav-link focus-ring">查看全部 →</Link>}</div>
            <AnnouncementCarousel items={homeItems} />
          </section>
        )}

        <section id="features" className="landing-section">
          <div className="landing-section-heading"><div><p className="landing-kicker">WHAT YOU CAN DO</p><h2>現在就能用的功能</h2></div><p>先專注這幾件事，做好就夠了。</p></div>
          <div className="landing-feature-grid">
            {GUEST_FEATURES.map((feature, index) => {
              const cardInner = (
                <>
                  <div className="landing-feature-icon"><SymbolIcon name={feature.icon} size={21} /></div>
                  <div className="landing-feature-content">
                    <p>{feature.eyebrow}</p>
                    <h3>{feature.title}</h3>
                    <span>{feature.desc}</span>
                    <ul className="landing-feature-points">
                      {feature.points.map((point) => <li key={point}>{point}</li>)}
                    </ul>
                    <b>{inMaintenance ? "維護期間暫停使用" : <>登入後使用 <i aria-hidden="true">↗</i></>}</b>
                  </div>
                </>
              );
              return inMaintenance ? (
                <div key={feature.id} className={`landing-feature landing-feature-${feature.tone}`} style={{ "--delay": `${index * 55}ms` } as React.CSSProperties}>
                  {cardInner}
                </div>
              ) : (
                <Link key={feature.id} href={feature.href} className={`landing-feature landing-feature-${feature.tone} focus-ring`} style={{ "--delay": `${index * 55}ms` } as React.CSSProperties}>
                  {cardInner}
                </Link>
              );
            })}
          </div>
        </section>

        <section id="start" className="landing-section landing-start-section">
          <div className="landing-section-heading"><div><p className="landing-kicker">A SIMPLE START</p><h2>第一次使用，從這裡開始</h2></div><p>不需要先熟悉所有功能，照著自己的需要選擇下一步即可。</p></div>
          <div className="landing-steps">{STEPS.map(([number, title, desc]) => <div key={number} className="landing-step"><span className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-[#0E9F8A] font-mono text-xs font-bold !text-white">{number}</span><div><h3>{title}</h3><p>{desc}</p></div></div>)}</div>
        </section>

        <section className="landing-cta"><div><p className="landing-kicker">READY WHEN YOU ARE</p><h2>準備好開始了嗎？</h2><p>免費註冊，從今天的題目或單字開始。</p></div><div className="landing-cta-actions">{inMaintenance ? <span className="landing-primary cursor-not-allowed opacity-60" aria-disabled="true" title="維護期間暫停註冊與登入">維護期間暫停註冊與登入</span> : <><Link href="/register" className="landing-primary focus-ring">免費註冊 <span aria-hidden="true">→</span></Link><Link href="/login" className="landing-cta-login focus-ring">登入帳號</Link></>}</div></section>
      </main>

      <footer className="landing-footer"><span>© StudyNova · 你的學習空間</span><span className="landing-footer-links"><Link href="/privacy">隱私條款</Link><Link href="/terms">使用條款</Link><Link href="/support">回報問題</Link></span></footer>
    </div>
  );
}
