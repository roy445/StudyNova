"use client";

import Link from "next/link";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import { useApi } from "@/lib/api";
import { isAdminRole } from "@/lib/is-admin";
import { NAV_GROUPS } from "@/app/admin/nav-sections";

type Feature = { href: string; icon: SymbolName; image?: string; title: string; description: string; tone: string };

// 目前開放題庫大雜燴與單字區（單字區於 2026-12-12 恢復，Wei：單字總匯要留著；
// 段考專區列表頁已於 2026-12-14 移除，試卷都在題庫大雜燴裡；
// 線上課程卡片已於 2026-12-12 隱藏）。
// 其他學生端功能只是隱藏、沒有刪除，程式碼與路由都還在，
// 日後 Wei 說要加回時再把卡片加回來。
const FEATURES: Feature[] = [
  { href: "/question-bank", icon: "archive", title: "題庫大雜燴", description: "依年級、學期與段別顯示目前開放的段考試卷，學測歷屆也在這裡", tone: "teal" },
  { href: "/exam-vocabulary", icon: "tag", title: "單字區", description: "段考單字範圍，記憶卡、測驗與模擬考", tone: "sky" },
];

// 白卡＋彩色 icon 方塊（薄荷／天空藍／珊瑚／紫／藍／金棕），24px 圓角。
const iconTone: Record<string, string> = {
  teal: "bg-[#0E9F8A] text-white",
  sky: "bg-[#4AA8D8] text-white",
  coral: "bg-[#E85A4A] text-white",
  violet: "bg-[#8B5CF6] text-white",
  blue: "bg-[#0B6FA4] text-white",
  amber: "bg-[#B45309] text-white",
};

function FeatureCard({ feature }: { feature: Feature }) {
  return (
    <Link
      key={`${feature.href}:${feature.title}`}
      href={feature.href}
      className="group flex min-h-[104px] items-center gap-2 rounded-[28px] border-2 border-[#1e293b] bg-white p-3 shadow-[0_4px_0_#1e293b] transition duration-150 hover:-translate-y-0.5 focus:outline-none focus:ring-2 focus:ring-[#0E9F8A]/50 sm:min-h-[92px] sm:gap-3 sm:p-4"
    >
      <span className={`grid h-9 w-9 shrink-0 place-items-center overflow-hidden rounded-xl border-2 border-[#1e293b] sm:h-11 sm:w-11 ${feature.image ? "bg-[#F4FAF9]" : iconTone[feature.tone] ?? iconTone.teal}`}>
        {feature.image ? <img src={feature.image.startsWith("/") ? `/_next/image?url=${encodeURIComponent(feature.image)}&w=96&q=75` : feature.image} alt="" loading="lazy" decoding="async" className="h-full w-full object-cover" /> : <SymbolIcon name={feature.icon} size={20} />}
      </span>
      <span className="min-w-0">
        <span className="flex items-center gap-1.5 text-xs font-bold text-[#1E293B] sm:text-sm">
          {feature.title}
        </span>
        <span className="mt-1 block text-[10px] leading-4 text-muted sm:text-xs sm:leading-5">{feature.description}</span>
      </span>
      <span className="ml-auto hidden text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A] sm:block">→</span>
    </Link>
  );
}

export default function FeaturesPage() {
  const me = useApi<{ user: { role: string } | null }>("/auth/me");
  // 管理後台僅管理員可見；學生端卡片不再依角色開關。
  const isAdmin = isAdminRole(me.data?.user?.role);
  return (
    <main className="mx-auto w-full max-w-6xl py-1 sm:py-5">
      <header className="mb-4 border-b border-[#E2E8F0] pb-4">
        <p className="text-[11px] font-semibold uppercase tracking-[.22em] text-[#0B6FA4]/80">StudyNova</p>
        <h1 className="mt-1 text-2xl font-black tracking-tight text-[#1E293B] sm:text-3xl">功能總覽</h1>
        <p className="mt-1 text-sm text-muted">目前開放題庫大雜燴與單字區。</p>
      </header>
      <section aria-label="StudyNova 功能列表" className="grid grid-cols-2 gap-2 sm:grid-cols-2 sm:gap-3 lg:grid-cols-3">
        {FEATURES.map((feature) => (
          <FeatureCard key={`${feature.href}:${feature.title}`} feature={feature} />
        ))}
      </section>

      {isAdmin && (
        <section aria-label="管理後台功能列表" className="mt-10">
          <header className="mb-4 border-b border-[#E2E8F0] pb-4">
            <p className="text-[11px] font-semibold uppercase tracking-[.22em] text-[#0B7A6B]/80">Admin</p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-[#1E293B] sm:text-3xl">管理後台</h2>
            <p className="mt-1 text-sm text-muted">僅管理員可見；入口與後台左側導覽共用同一份清單（nav-sections.ts）</p>
          </header>
          <div className="mb-3 grid grid-cols-2 gap-2 sm:gap-3 lg:grid-cols-3">
            <FeatureCard feature={{ href: "/admin", icon: "admin", title: "管理後台總覽", description: "服務、使用者與待處理數量", tone: "teal" }} />
          </div>
          {NAV_GROUPS.map((group) => (
            <div key={group.label} className="mt-6">
              <h3 className="mb-2 text-sm font-extrabold text-[#1E293B]">{group.label}</h3>
              <p className="mb-3 text-xs text-muted">{group.description}</p>
              <div className="grid grid-cols-2 gap-2 sm:gap-3 lg:grid-cols-3">
                {group.items.map((item) => (
                  <FeatureCard key={item.href} feature={{ href: item.href, icon: item.icon, title: item.label, description: item.description ?? "", tone: "teal" }} />
                ))}
              </div>
            </div>
          ))}
        </section>
      )}
    </main>
  );
}
