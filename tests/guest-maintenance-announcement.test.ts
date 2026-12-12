import { describe, expect, it, vi } from "vitest";
import { readFileSync } from "node:fs";
import { createElement, type ReactNode } from "react";
import { renderToStaticMarkup } from "react-dom/server";

// next/image has no Next runtime in this node test env — render it as a plain img.
vi.mock("next/image", () => ({
  default: (props: Record<string, unknown>) =>
    createElement("img", { src: props.src as string, alt: (props.alt as string) ?? "", width: props.width as number, height: props.height as number }),
}));

vi.mock("next/link", () => ({
  default: (props: Record<string, unknown>) =>
    createElement("a", { href: props.href as string, className: props.className as string }, props.children as ReactNode),
}));

import LandingPageClient from "@/app/LandingPageClient";
import { NoviConstruction } from "@/components/NoviConstruction";

const pageSrc = readFileSync("src/app/page.tsx", "utf8");
const landingSrc = readFileSync("src/app/LandingPageClient.tsx", "utf8");
const noviConstructionSrc = readFileSync("src/components/NoviConstruction.tsx", "utf8");
const maintenanceScreenSrc = readFileSync("src/components/MaintenanceScreen.tsx", "utf8");
const css = readFileSync("src/app/globals.css", "utf8");

const MAINTENANCE_ON = {
  enabled: true,
  category: "maintenance",
  title: "StudyNova 正在維修冷氣",
  reason: "資料庫升級",
  description: "我們正在進行系統維護與更新，請稍候。",
  badgeText: "系統維護中，請稍候",
  estimatedRecoveryAt: "2031-01-02T15:04:05.000Z",
  notice: "請稍後再回來看看！",
  startedAt: "2031-01-02T12:00:00.000Z",
  updatedByName: "管理員",
  updatedAt: "2031-01-02T12:00:00.000Z",
} as const;

const MAINTENANCE_OFF = { ...MAINTENANCE_ON, enabled: false };

function renderLanding(maintenance: unknown): string {
  return renderToStaticMarkup(createElement(LandingPageClient, { maintenance } as never));
}

describe("guest page reads the maintenance state", () => {
  it("page.tsx fetches the maintenance state and passes it to the landing client", () => {
    expect(pageSrc).toContain("getMaintenanceState");
    expect(pageSrc).toContain("<LandingPageClient maintenance={maintenance} />");
  });

  it("page.tsx still redirects logged-in users instead of showing the guest page", () => {
    expect(pageSrc).toContain("redirect(session.user.onboarded ? \"/dashboard\" : \"/onboarding\")");
  });

  it("the client component only type-imports the server maintenance module (no db code in the client bundle)", () => {
    expect(landingSrc).toContain("import type { MaintenanceState }");
    expect(landingSrc).not.toMatch(/import \{[^}]*getMaintenanceState[^}]*\} from "@\/server\/maintenance"/);
    expect(landingSrc).not.toContain("from \"@/db\"");
  });
});

describe("guest page during maintenance", () => {
  it("shows the big maintenance announcement from the real state, with nothing invented", () => {
    for (const piece of [
      "maintenance.title",
      "maintenance.reason",
      "maintenance.description",
      "maintenance.notice",
      "maintenance.estimatedRecoveryAt",
      "maintenance.startedAt",
      "maintenanceCategoryLabel(maintenance.category)",
      "MaintenanceCountdown",
    ]) {
      expect(landingSrc).toContain(piece);
    }
    expect(landingSrc).not.toMatch(/修復進度|完成度|百分比|progress/i);
  });

  it("shows Novi in a construction state, echoing the maintenance screen", () => {
    expect(landingSrc).toContain("NoviConstruction");
    expect(landingSrc).toContain('subline="Novi 也在施工中，恢復後再回來問我"');
    // NoviAvatar is still in the file, but only as the hero preview mascot —
    // the maintenance construction state goes through NoviConstruction.
    expect(landingSrc).toContain('<NoviAvatar size={56} state="happy" />');
    expect(landingSrc).not.toContain('state="remind"');
  });

  it("disables the register/login entries instead of letting guests click through", () => {
    expect(landingSrc).toContain("維護期間暫停註冊與登入");
    expect(landingSrc).toContain('aria-disabled="true"');
    // The header links, hero CTA and bottom CTA are all gated on inMaintenance.
    expect(landingSrc).toMatch(/inMaintenance \? \(/);
    // Feature cards stop being links during maintenance.
    expect(landingSrc).toContain("維護期間暫停使用");
  });

  it("renders the banner, the disabled entries and the Novi construction state (maintenance ON)", () => {
    const html = renderLanding(MAINTENANCE_ON);
    expect(html).toContain("系統維護公告");
    expect(html).toContain("StudyNova 正在維修冷氣");
    expect(html).toContain("維護原因：資料庫升級");
    expect(html).toContain("我們正在進行系統維護與更新，請稍候。");
    expect(html).toContain("請稍後再回來看看！");
    expect(html).toContain("維護期間暫停註冊與登入");
    expect(html).toContain("Novi 說：正在維修，很快回來！");
    expect(html).toContain("Novi 也在施工中，恢復後再回來問我");
    expect(html).toContain("novi-construction-keyboard");
    expect(html).toContain("novi-construction-dots");
    expect(html).toContain("距離預計恢復");
    expect(html).toContain("2031/01/02 23:04:05");
    expect(html).not.toContain('href="/login"');
    expect(html).not.toContain('href="/register"');
    expect(html).not.toContain("登入後使用");
  });

  it("is honest when no recovery time is set (maintenance ON, no estimated time)", () => {
    const html = renderLanding({ ...MAINTENANCE_ON, estimatedRecoveryAt: null });
    expect(html).toContain("預計恢復時間尚未公告");
    expect(html).toContain("維護期間暫停註冊與登入");
  });
});

describe("guest page when maintenance is off", () => {
  it("renders exactly like before: no banner, working login/register entries", () => {
    for (const maintenance of [MAINTENANCE_OFF, null, undefined]) {
      const html = renderLanding(maintenance);
      expect(html).not.toContain("系統維護公告");
      expect(html).not.toContain("維護期間暫停註冊與登入");
      expect(html).not.toContain("Novi 說：正在維修");
      expect(html).toContain('href="/login"');
      expect(html).toContain('href="/register"');
      expect(html).toContain("開始使用");
      expect(html).toContain("登入後使用");
    }
  });
});

describe("guest landing redo (Wei 2026-12-11: style + copy + layout all new)", () => {
  it("drives the features section from one data list — add one entry, get one card", () => {
    expect(landingSrc).toContain("GUEST_FEATURES");
    expect(landingSrc).toContain("GUEST_FEATURES.map((feature, index)");
    // Exactly the three features students can actually use today
    // (vocab restored 2026-12-12, Wei: 單字總匯要留著）.
    for (const title of ['title: "刷題區"', 'title: "單字區"', 'title: "Novi 助理"']) {
      expect(landingSrc).toContain(title);
    }
    // Every entry has an id, an icon, copy, bullet points, a login-gated href and a tone.
    expect(landingSrc).toMatch(/id: "exam-practice"/);
    expect(landingSrc).toMatch(/id: "vocabulary"/);
    expect(landingSrc).toMatch(/id: "novi"/);
    expect(landingSrc).toContain('href: "/login?next=%2Fdashboard"');
    expect(landingSrc).toContain('href: "/login?next=%2Fexam-vocabulary"');
    expect(landingSrc).toContain('href: "/login?next=%2Fai"');
    // Tones are only the site palette: teal / sky / coral.
    expect(landingSrc).toContain('tone: "teal"');
    expect(landingSrc).toContain('tone: "sky"');
    expect(landingSrc).toContain('tone: "coral"');
    expect(landingSrc).not.toMatch(/tone: "(violet|gold|blue|purple)"/);
    // The how-to-add rule is written in the file for the next feature.
    expect(landingSrc).toContain("只要在這裡加一筆");
  });

  it("rewrites the copy for high school students: only real features, nothing invented", () => {
    expect(landingSrc).toContain("段考英文，");
    expect(landingSrc).toContain("刷題、背單字。");
    expect(landingSrc).toContain("段考英文試卷一題一題練");
    expect(landingSrc).toContain("段考單字照排程背");
    expect(landingSrc).toContain("不會的題目，直接問 Novi。");
    expect(landingSrc).toContain("現在就能用的功能");
    // No invented features, data, testimonials, student counts or grades.
    // (Comments stating the rule are stripped before the check.)
    const copyOnly = landingSrc.replace(/\/\/.*$/gm, "").replace(/\/\*[\s\S]*?\*\//g, "");
    expect(copyOnly).not.toMatch(/見證|學員人數|平均分|第一名|保證提分|最強|全台|上千|上萬|成績進步|名學生|位同學/);
  });

  it("puts Novi the mascot in the hero preview", () => {
    expect(landingSrc).toContain("NoviAvatar");
    expect(landingSrc).toContain("嗨，我是 Novi。");
    expect(landingSrc).toContain("今天想先練哪一份試卷，還是背單字？不會的問我。");
  });

  it("renders the new hero, the two feature cards and their points (maintenance OFF)", () => {
    const html = renderLanding(MAINTENANCE_OFF);
    expect(html).toContain("段考英文");
    expect(html).toContain("刷題、背單字");
    expect(html).toContain("刷題區");
    expect(html).toContain("單字區");
    expect(html).toContain("Novi 助理");
    expect(html).toContain("計時衝刺模式");
    expect(html).toContain("照 FSRS 排程複習");
    expect(html).toContain("單字模擬考");
    expect(html).toContain("隨時都能問，不用等");
    expect(html).toContain("嗨，我是 Novi。");
    expect(html).toContain('href="/login?next=%2Fai"');
    expect(html).toContain("第一次使用，從這裡開始");
    expect(html).toContain("選年級，開始刷題或背單字");
    expect(html).toContain("準備好開始了嗎？");
  });

  it("keeps the new hero and features intact under maintenance, with entries disabled", () => {
    const html = renderLanding(MAINTENANCE_ON);
    expect(html).toContain("段考英文");
    expect(html).toContain("Novi 助理");
    expect(html).toContain("系統維護公告");
    expect(html).toContain("維護期間暫停註冊與登入");
    expect(html).toContain("維護期間暫停使用");
    expect(html).not.toContain('href="/login?next=%2Fai"');
  });

  it("restyles the landing in the light block: chunky mint cards, no violet/gold residue", () => {
    const landingStart = css.indexOf("/* Landing (public) — light");
    const authStart = css.indexOf("/* Auth — light */");
    expect(landingStart).toBeGreaterThan(-1);
    expect(authStart).toBeGreaterThan(landingStart);
    const landingCss = css.slice(landingStart, authStart);
    for (const piece of [
      "3px solid #1e293b",
      "0 4px 0 #1e293b",
      ".landing-feature-teal",
      ".landing-feature-sky",
      ".landing-feature-coral",
      ".landing-feature-points",
      ".landing-novi-bubble",
      "#0e9f8a",
      "#ffe4e0",
    ]) {
      expect(landingCss).toContain(piece);
    }
    expect(landingCss).not.toMatch(/violet|gold|#6d28d9|#ffd67d|#b9b1ff/);
    // The legacy dark block no longer defines the violet/gold/blue tones either.
    expect(css).not.toContain("landing-feature-violet");
    expect(css).not.toContain("landing-feature-gold");
  });
});

describe("guest maintenance banner fits mobile (390px)", () => {
  it("uses fluid widths and wrapping, with no fixed wide pixel width on the banner", () => {
    expect(landingSrc).toContain("max-w-5xl");
    expect(landingSrc).toContain("px-4 pt-6 sm:px-6");
    expect(landingSrc).toContain("flex flex-wrap items-center justify-center gap-2");
    expect(landingSrc).toContain("sm:grid-cols-2");
    expect(landingSrc).toContain("text-2xl font-black tracking-tight");
    expect(landingSrc).toContain("sm:text-4xl");
    expect(landingSrc).not.toMatch(/w-\[\d{3,}px\]/);
  });
});

describe("Novi construction animation (typing at a keyboard, Wei 2026-12-11)", () => {
  it("is a reusable component: existing Novi avatar + pure-CSS keyboard, no video/audio/new image", () => {
    expect(noviConstructionSrc).toContain("NoviAvatar");
    expect(noviConstructionSrc).toContain('state="remind"');
    expect(noviConstructionSrc).toContain("novi-construction-keyboard");
    expect(noviConstructionSrc).toContain("novi-construction-key");
    expect(noviConstructionSrc).toContain("novi-construction-bob");
    expect(noviConstructionSrc).toContain("novi-construction-dots");
    expect(noviConstructionSrc).toContain("Novi 說：正在維修，很快回來！");
    expect(noviConstructionSrc).not.toMatch(/<video|<audio|mp4|mp3|new Image|createElement\("img"/);
    // No fake progress or repair percentage — only typing + honest text.
    // (Comments explaining the absence are stripped before the check.)
    const codeOnly = noviConstructionSrc.replace(/\/\*[\s\S]*?\*\//g, "");
    expect(codeOnly).not.toMatch(/修復進度|完成度|百分比|progress/i);
  });

  it("presses the keys in a staggered wave, like real typing", () => {
    expect(noviConstructionSrc).toContain("KEY_DELAYS");
    expect(noviConstructionSrc).toContain("animationDelay");
    // 12 keys, two rows of six.
    expect(noviConstructionSrc).toContain("grid-cols-6");
  });

  it("defines the bob / key-press / dot keyframes in CSS", () => {
    for (const name of ["novi-construction-bob", "novi-construction-key-press", "novi-construction-dot"]) {
      expect(css).toContain(`@keyframes ${name}`);
    }
    expect(css).toContain(".novi-construction-key {");
    expect(css).toContain(".novi-construction-dots span:nth-child(2)");
  });

  it("turns every part of the animation off under prefers-reduced-motion, leaving a static Novi + 施工中 text", () => {
    expect(css).toMatch(/prefers-reduced-motion: reduce\) \{[^}]*\.novi-construction-bob[^}]*animation: none;/);
    expect(css).toContain(".novi-construction-key, .novi-construction-dots span { animation: none; }");
    // The static fallback text is still in the component (not hidden behind the animation).
    expect(noviConstructionSrc).toContain('"施工中"');
  });

  it("is used by the guest banner AND by the logged-in maintenance screen", () => {
    expect(landingSrc).toContain("NoviConstruction");
    expect(maintenanceScreenSrc).toContain("NoviConstruction");
    expect(maintenanceScreenSrc).toContain('<NoviConstruction className="mx-auto mt-6 max-w-xl" />');
    // The old static banner is gone from the maintenance screen.
    expect(maintenanceScreenSrc).not.toContain("NoviAvatar");
    expect(maintenanceScreenSrc).not.toMatch(/<p className="text-sm font-extrabold text-\[#1e293b\]">Novi 說/);
  });

  it("renders the typing Novi on the logged-in maintenance screen, with everything else unchanged", () => {
    // NOTE: MaintenanceScreen itself is not imported here — it pulls in the
    // server maintenance module (and the DB pool), which hangs the vitest
    // worker. The swap is covered by source assertions above, and the
    // component it renders is covered by the direct render below.
    const html = renderToStaticMarkup(createElement(NoviConstruction, {} as never));
    expect(html).toContain("novi-construction-keyboard");
    expect(html).toContain("novi-construction-dots");
    expect(html).toContain("Novi 說：正在維修，很快回來！");
    expect(html).toContain("施工中");
    // The maintenance screen keeps its own content around the banner.
    expect(maintenanceScreenSrc).toContain("StudyNova 正在進行系統維護");
    expect(maintenanceScreenSrc).toContain("MaintenanceCountdown");
    expect(maintenanceScreenSrc).toContain("你的帳號沒有被登出");
  });

  it("renders the typing Novi on the guest banner too (maintenance ON)", () => {
    const html = renderLanding(MAINTENANCE_ON);
    expect(html).toContain("novi-construction-keyboard");
    expect(html).toContain("novi-construction-bob");
    expect(html).toContain("施工中");
  });
});
