"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";

type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

type Props = { groups: AdminNavGroup[]; role: string; children: React.ReactNode };

function isActive(pathname: string, href: string) {
  return href === "/admin" ? pathname === href : pathname === href || pathname.startsWith(`${href}/`);
}

export default function AdminShell({ groups, role, children }: Props) {
  const pathname = usePathname();
  const [mobileOpen, setMobileOpen] = useState(false);
  const [compact, setCompact] = useState(false);
  const [contrast, setContrast] = useState(false);
  const [expanded, setExpanded] = useState<string[]>([]);

  useEffect(() => {
    // Read persisted admin display preferences after hydration to avoid SSR access to localStorage.
    // eslint-disable-next-line react-hooks/set-state-in-effect
    setCompact(window.localStorage.getItem("studynova-admin-density") === "compact");
    setContrast(window.localStorage.getItem("studynova-admin-contrast") === "high");
  }, []);

  useEffect(() => {
    window.localStorage.setItem("studynova-admin-density", compact ? "compact" : "comfortable");
    window.localStorage.setItem("studynova-admin-contrast", contrast ? "high" : "standard");
  }, [compact, contrast]);

  const activeGroup = useMemo(() => groups.find((group) => group.items.some((item) => isActive(pathname, item.href))) ?? groups[0], [groups, pathname]);
  const activeItem = activeGroup?.items.find((item) => isActive(pathname, item.href));
  const expandedGroups = expanded.length ? expanded : activeGroup ? [activeGroup.label] : [];

  const toggleGroup = (label: string) => setExpanded((current) => {
    const base = current.length ? current : [activeGroup?.label ?? ""];
    return base.includes(label) ? base.filter((item) => item !== label) : [...base, label];
  });

  return (
    <div className={`min-h-dvh bg-[#07101d] text-white ${compact ? "admin-density-compact" : ""} ${contrast ? "admin-contrast-high" : ""}`}>
      {mobileOpen && <button aria-label="關閉管理導覽" className="fixed inset-0 z-40 bg-slate-950/75 backdrop-blur-sm lg:hidden" onClick={() => setMobileOpen(false)} />}
      <div className="flex min-h-dvh">
        <aside className={`fixed inset-y-0 left-0 z-50 flex w-[min(88vw,292px)] -translate-x-full flex-col border-r border-white/[.09] bg-[#0b1627] shadow-2xl transition-transform lg:sticky lg:top-0 lg:h-dvh lg:w-[272px] lg:translate-x-0 lg:shadow-none ${mobileOpen ? "translate-x-0" : ""}`}>
          <div className="border-b border-white/[.08] px-5 pb-4 pt-5">
            <div className="flex items-start justify-between gap-3">
              <Link href="/admin" onClick={() => setMobileOpen(false)} className="flex items-center gap-3">
                <span className="grid size-10 place-items-center rounded-2xl bg-gradient-to-br from-cyan-300 to-blue-600 text-lg font-black text-slate-950 shadow-[0_8px_24px_rgba(34,211,238,.2)]">S</span>
                <span><span className="block text-[11px] font-bold uppercase tracking-[.2em] text-cyan-200">StudyNova</span><span className="mt-0.5 block text-lg font-black tracking-tight">管理後台</span></span>
              </Link>
              <button className="rounded-lg border border-white/10 px-2 py-1 text-xs text-white/60 lg:hidden" onClick={() => setMobileOpen(false)} aria-label="關閉">×</button>
            </div>
            <div className="mt-5 flex items-center justify-between rounded-xl border border-emerald-300/20 bg-emerald-300/[.06] px-3 py-2.5">
              <span className="flex items-center gap-2 text-xs text-emerald-100"><span className="size-2 rounded-full bg-emerald-300 shadow-[0_0_10px_#6ee7b7]" />服務運作中</span>
              <span className="rounded-md bg-white/[.08] px-2 py-1 text-[10px] font-semibold uppercase tracking-wide text-white/70">{role}</span>
            </div>
          </div>

          <nav aria-label="管理員功能分類" className="min-h-0 flex-1 overflow-y-auto px-3 py-4">
            <p className="mb-3 px-2 text-[10px] font-bold uppercase tracking-[.18em] text-white/35">Navigation</p>
            <div className="space-y-2">
              {groups.map((group) => {
                const groupOpen = expandedGroups.includes(group.label);
                const groupActive = group.items.some((item) => isActive(pathname, item.href));
                return <section key={group.label} className="overflow-hidden rounded-2xl border border-white/[.06] bg-white/[.018]">
                  <button onClick={() => toggleGroup(group.label)} className={`flex w-full items-center gap-2 px-3 py-3 text-left transition ${groupActive ? "bg-cyan-300/[.06]" : "hover:bg-white/[.04]"}`} aria-expanded={groupOpen}>
                    <span className={`size-1.5 rounded-full ${groupActive ? "bg-cyan-300 shadow-[0_0_8px_#67e8f9]" : "bg-white/20"}`} />
                    <span className="min-w-0 flex-1"><span className={`block text-[12px] font-bold ${groupActive ? "text-cyan-100" : "text-white/80"}`}>{group.label}</span><span className="mt-0.5 block truncate text-[10px] text-white/35">{group.description}</span></span>
                    <span className={`text-xs text-white/40 transition-transform ${groupOpen ? "rotate-180" : ""}`}>⌄</span>
                  </button>
                  {groupOpen && <div className="border-t border-white/[.06] px-1.5 py-1.5">
                    {group.items.map((item) => {
                      const active = isActive(pathname, item.href);
                      return <Link key={item.href} href={item.href} onClick={() => setMobileOpen(false)} className={`group flex items-center gap-3 rounded-xl px-3 py-2.5 transition ${active ? "bg-cyan-300/15 text-white shadow-[inset_3px_0_0_#67e8f9]" : "text-white/60 hover:bg-white/[.06] hover:text-white"}`}>
                        <SymbolIcon name={item.icon} size={16} active={active} className={active ? "text-cyan-200" : "text-white/40 group-hover:text-white/80"} />
                        <span className="min-w-0 flex-1"><span className="block truncate text-[12px] font-semibold">{item.label}</span>{item.description && <span className="mt-0.5 block truncate text-[10px] text-white/35">{item.description}</span>}</span>
                        {active && <span className="size-1.5 rounded-full bg-cyan-200" />}
                      </Link>;
                    })}
                  </div>}
                </section>;
              })}
            </div>
          </nav>

          <div className="border-t border-white/[.08] p-3">
            <p className="mb-2 px-1 text-[10px] font-bold uppercase tracking-[.16em] text-white/35">Display</p>
            <div className="grid grid-cols-2 gap-2">
              <button onClick={() => setCompact((value) => !value)} className="rounded-xl border border-white/10 bg-white/[.03] px-2 py-2 text-[11px] text-white/65 transition hover:border-cyan-300/30 hover:bg-cyan-300/[.07]">{compact ? "舒適間距" : "緊湊間距"}</button>
              <button onClick={() => setContrast((value) => !value)} className="rounded-xl border border-white/10 bg-white/[.03] px-2 py-2 text-[11px] text-white/65 transition hover:border-cyan-300/30 hover:bg-cyan-300/[.07]">{contrast ? "標準對比" : "高對比"}</button>
            </div>
          </div>
        </aside>

        <div className="min-w-0 flex-1">
          <header className="sticky top-0 z-30 border-b border-white/[.08] bg-[#07101d]/85 backdrop-blur-xl">
            <div className="mx-auto flex min-h-[72px] max-w-[1500px] items-center justify-between gap-4 px-4 sm:px-6 lg:px-9">
              <div className="flex min-w-0 items-center gap-3">
                <button onClick={() => setMobileOpen(true)} className="grid size-10 place-items-center rounded-xl border border-white/10 bg-white/[.03] text-lg text-white lg:hidden" aria-label="開啟管理導覽">☰</button>
                <div className="min-w-0"><div className="flex items-center gap-2 text-[11px] text-white/35"><span>管理後台</span><span>/</span><span className="truncate text-cyan-200/80">{activeGroup?.label}</span></div><h2 className="mt-1 truncate text-base font-bold text-white sm:text-lg">{activeItem?.label ?? "管理工作台"}</h2></div>
              </div>
              <div className="flex shrink-0 items-center gap-2 sm:gap-3">
                <div className="hidden items-center gap-2 rounded-xl border border-white/[.08] bg-white/[.03] px-3 py-2 text-xs text-white/55 sm:flex"><span className="size-1.5 rounded-full bg-emerald-300" />系統正常</div>
                <Link href="/dashboard" className="rounded-xl border border-white/10 bg-white/[.03] px-3 py-2 text-xs font-semibold text-white/75 transition hover:border-cyan-300/30 hover:bg-cyan-300/[.08] hover:text-white">回到網站</Link>
              </div>
            </div>
          </header>
          <main className="mx-auto max-w-[1500px] px-4 py-6 sm:px-6 sm:py-8 lg:px-9">{children}</main>
        </div>
      </div>
    </div>
  );
}
