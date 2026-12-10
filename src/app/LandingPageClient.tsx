"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { LogoMark, Wordmark } from "@/components/brand";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import AnnouncementCarousel, { type HomeAnnouncementItem } from "@/components/AnnouncementCarousel";
import { useApi } from "@/lib/api";

// Hide-features batch (2026-12-10, Wei): the guest landing shows ONLY
// 刷題區 + 單字區 previews + login/register entry. All other feature cards
// were removed (not deleted — the routes still exist in the reserved area).
const FEATURES: Array<{ icon: SymbolName; eyebrow: string; title: string; desc: string; href: string; tone: string }> = [
  { icon: "question", eyebrow: "練習與複習", title: "刷題區", desc: "段考衝刺題目：公民、地理、歷史，照題目順序一題一題練。", href: "/login?next=%2Fdashboard", tone: "cyan" },
  { icon: "tag", eyebrow: "段考準備", title: "段考單字總複習", desc: "段考英文單字：記憶卡翻面背誦、克漏字與模擬考，複習進度依 FSRS 排程。", href: "/login?next=%2Fexam-vocabulary", tone: "cyan" },
];

const STEPS = [
  ["01", "先選一個方向", "從刷題區或單字區開始，不必一次設定所有內容。"],
  ["02", "照今天的目的練習", "想練題目就去刷題，想背單字就去單字區。"],
  ["03", "留下你的學習紀錄", "登入後，學習內容與紀錄會保留在自己的 StudyNova 空間。"],
] as const;

export default function LandingPageClient() {
  const [ready, setReady] = useState(false);
  // 首頁公告：只顯示管理員已發布、排程已到、且勾選「顯示在首頁」的公告；沒有公告時整個區塊不出現，不放假內容。
  const homeAnnouncements = useApi<{ announcements: HomeAnnouncementItem[] }>("/announcements?home=true");
  const homeItems = homeAnnouncements.data?.announcements ?? [];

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
          <Link href="/login" className="landing-login focus-ring">登入</Link>
          <Link href="/register" className="landing-signup focus-ring">免費註冊 <span aria-hidden="true">↗</span></Link>
        </div>
      </header>

      <main>
        <section className="landing-hero">
          <div className="landing-hero-copy">
            <p className="landing-kicker"><span className="landing-kicker-dot" /> YOUR STUDY SPACE</p>
            <h1>讓學習更有方向，<br /><span>從今天開始進步。</span></h1>
            <p className="landing-lead">StudyNova 先專注兩件事：刷題和背單字。登入後，從公民、地理、歷史題目或段考單字開始，一步一步來。</p>
            <div className="landing-actions">
              <Link href="/register" className="landing-primary focus-ring">開始使用 <span aria-hidden="true">→</span></Link>
              <a href="#features" className="landing-secondary focus-ring">先了解功能</a>
            </div>
            <p className="landing-note"><span aria-hidden="true">✓</span> 註冊後建立自己的 NOVA ID　·　登入即可保留學習內容</p>
          </div>
          <div className="landing-preview" aria-label="StudyNova 學習空間示意">
            <div className="landing-preview-top"><div><span className="landing-preview-label">MY STUDY SPACE</span><h2>今天，從一小步開始</h2></div><LogoMark size={38} glow={false} /></div>
            <div className="landing-preview-rule" />
            <div className="landing-preview-focus"><div className="landing-preview-check">✓</div><div><p>今日學習入口</p><span>刷題或背單字，先選一個開始</span></div><span className="landing-preview-arrow">→</span></div>
            <div className="landing-preview-grid"><div><SymbolIcon name="question" size={20} /><span>刷題區</span></div><div><SymbolIcon name="tag" size={20} /><span>段考單字</span></div></div>
            <div className="landing-preview-footer"><span className="landing-pulse" />StudyNova learning space <span>可從這裡開始</span></div>
          </div>
        </section>

        {homeItems.length > 0 && (
          <section id="announcements" className="landing-section" aria-label="最新公告">
            <div className="landing-section-heading"><div><p className="landing-kicker">ANNOUNCEMENTS</p><h2>最新公告</h2></div><Link href="/login?next=%2Fannouncements" className="landing-nav-link focus-ring">查看全部 →</Link></div>
            <AnnouncementCarousel items={homeItems} />
          </section>
        )}

        <section id="features" className="landing-section">
          <div className="landing-section-heading"><div><p className="landing-kicker">WHAT YOU CAN DO</p><h2>把刷題和背單字，放在同一個地方</h2></div><p>登入後就能直接開始練習。</p></div>
          <div className="landing-feature-grid">
            {FEATURES.map((feature, index) => <Link key={feature.title} href={feature.href} className={`landing-feature landing-feature-${feature.tone} focus-ring`} style={{ "--delay": `${index * 55}ms` } as React.CSSProperties}>
              <div className="landing-feature-icon"><SymbolIcon name={feature.icon} size={21} /></div><div className="landing-feature-content"><p>{feature.eyebrow}</p><h3>{feature.title}</h3><span>{feature.desc}</span><b>登入後使用 <i aria-hidden="true">↗</i></b></div>
            </Link>)}
          </div>
        </section>

        <section id="start" className="landing-section landing-start-section">
          <div className="landing-section-heading"><div><p className="landing-kicker">A SIMPLE START</p><h2>第一次使用，從這裡開始</h2></div><p>不需要先熟悉所有功能，照著自己的需要選擇下一步即可。</p></div>
          <div className="landing-steps">{STEPS.map(([number, title, desc]) => <div key={number} className="landing-step"><span className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-[#0E9F8A] font-mono text-xs font-bold !text-white">{number}</span><div><h3>{title}</h3><p>{desc}</p></div></div>)}</div>
        </section>

        <section className="landing-cta"><div><p className="landing-kicker">READY WHEN YOU ARE</p><h2>準備好開始了嗎？</h2><p>建立帳號，從刷題或背單字開始。</p></div><div className="landing-cta-actions"><Link href="/register" className="landing-primary focus-ring">免費註冊 <span aria-hidden="true">→</span></Link><Link href="/login" className="landing-cta-login focus-ring">登入帳號</Link></div></section>
      </main>

      <footer className="landing-footer"><span>© StudyNova · 你的學習空間</span><span className="landing-footer-links"><Link href="/privacy">隱私條款</Link><Link href="/terms">使用條款</Link><Link href="/support">回報問題</Link></span></footer>
    </div>
  );
}
