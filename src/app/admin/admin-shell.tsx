"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";

type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

type Props = { groups: AdminNavGroup[]; pinned?: AdminNavItem[]; role: string; children: React.ReactNode };

function isActive(pathname: string, href: string) {
  return href === "/admin" ? pathname === href : pathname === href || pathname.startsWith(`${href}/`);
}

/* Admin display modes (light only, never a dark mode):
   - compact: tighter spacing for density-first admin work.
   - high contrast: thicker borders + darker text. */
const ADMIN_DISPLAY_CSS = `
.admin-density-compact .admin-nav-scroll { padding-top: 0.5rem; padding-bottom: 0.5rem; }
.admin-density-compact .admin-nav-item { padding-top: 0.375rem; padding-bottom: 0.375rem; }
.admin-density-compact .admin-group-btn { padding-top: 0.5rem; padding-bottom: 0.5rem; }
.admin-density-compact .admin-main { padding-top: 1rem; padding-bottom: 1rem; }
.admin-density-compact .mint-card, .admin-density-compact .glass { padding: 0.75rem !important; }
.admin-density-compact .mint-card-soft, .admin-density-compact .glass-soft { padding: 0.5rem 0.75rem !important; }
.admin-density-compact table th, .admin-density-compact table td { padding-top: 0.375rem !important; padding-bottom: 0.375rem !important; }
.admin-contrast-high { --line: #94a3b8; }
.admin-contrast-high .mint-card, .admin-contrast-high .glass,
.admin-contrast-high .mint-card-soft, .admin-contrast-high .glass-soft { border-width: 2px; }
.admin-contrast-high .admin-shell-text { color: #0f172a; }
.admin-contrast-high .admin-shell-muted { color: #334155; }
/* Section labels sit on the teal sidebar, never on white: keep them white
   (pure white in high-contrast mode) instead of the muted dark tone. */
.admin-contrast-high .admin-shell-section-label { color: #ffffff; }
`;

export default function AdminShell({ groups, pinned = [], role, children }: Props) {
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

  const activeGroup = useMemo(() => groups.find((group) => group.items.some((item) => isActive(pathname, item.href))), [groups, pathname]);
  const pinnedActive = useMemo(() => pinned.find((item) => isActive(pathname, item.href)), [pinned, pathname]);
  const activeItem = pinnedActive ?? activeGroup?.items.find((item) => isActive(pathname, item.href));
  const expandedGroups = expanded.length ? expanded : activeGroup ? [activeGroup.label] : [];

  const toggleGroup = (label: string) => setExpanded((current) => {
    const base = current.length ? current : [activeGroup?.label ?? ""];
    return base.includes(label) ? base.filter((item) => item !== label) : [...base, label];
  });

  return (
    <div className={`admin-shell-text min-h-dvh bg-white text-[#1e293b] ${compact ? "admin-density-compact" : ""} ${contrast ? "admin-contrast-high" : ""}`}>
      <style>{ADMIN_DISPLAY_CSS}</style>
      {mobileOpen && <button aria-label="關閉管理導覽" className="fixed inset-0 z-40 bg-black/40 lg:hidden" onClick={() => setMobileOpen(false)} />}
      <div className="flex min-h-dvh">
        <aside className={`fixed inset-y-0 left-0 z-50 flex w-[min(88vw,292px)] -translate-x-full flex-col border-r-[3px] border-[#1e293b] bg-[#0e9f8a] shadow-2xl transition-transform lg:sticky lg:top-0 lg:h-dvh lg:w-[272px] lg:translate-x-0 lg:shadow-none ${mobileOpen ? "translate-x-0" : ""}`}>
          <div className="border-b border-white/25 px-5 pb-4 pt-5">
            <div className="flex items-start justify-between gap-3">
              <Link href="/admin" onClick={() => setMobileOpen(false)} className="flex items-center gap-3">
                <span className="grid size-10 place-items-center rounded-2xl border-2 border-[#1e293b] bg-white text-lg font-black text-[#0B7A6B] shadow-[0_3px_0_#1e293b]">S</span>
                <span><span className="block text-[11px] font-bold uppercase tracking-[.2em] text-white">StudyNova</span><span className="mt-0.5 block text-lg font-black tracking-tight text-white">管理後台</span></span>
              </Link>
              <button className="rounded-lg border border-white/30 px-2 py-1 text-xs text-white transition hover:bg-white/15 lg:hidden" onClick={() => setMobileOpen(false)} aria-label="關閉">×</button>
            </div>
            <div className="mt-5 flex items-center justify-between rounded-xl border border-[#0E9F8A]/25 bg-[#D9F2EE] px-3 py-2.5">
              <span className="flex items-center gap-2 text-xs font-semibold text-[#0B3D36]"><span className="size-2 rounded-full bg-[#0E9F8A]" />服務運作中</span>
              <span className="rounded-md bg-white px-2 py-1 text-[10px] font-semibold uppercase tracking-wide text-slate-500">{role}</span>
            </div>
          </div>

          <nav aria-label="管理員功能分類" className="admin-nav-scroll min-h-0 flex-1 overflow-y-auto px-3 py-4">
            <p className="admin-shell-section-label mb-3 px-2 text-[10px] font-bold uppercase tracking-[.18em] text-white">Navigation</p>
            {pinned.length > 0 && (
              <div className="mb-3">
                <p className="admin-shell-section-label mb-2 px-2 text-[10px] font-bold uppercase tracking-[.18em] text-white">常用</p>
                <div className="space-y-1.5">
                  {pinned.map((item) => {
                    const active = isActive(pathname, item.href);
                    return <Link key={item.href} href={item.href} onClick={() => setMobileOpen(false)} className={`admin-nav-item group flex items-center gap-3 rounded-xl border-2 border-[#1e293b] bg-white px-3 py-2.5 shadow-[0_3px_0_#1e293b] transition ${active ? "bg-[#D9F2EE] font-semibold text-[#0B3D36]" : "text-[#1e293b] hover:bg-[#EAF7F5] hover:text-[#0B3D36]"}`}>
                      <SymbolIcon name={item.icon} size={16} active={active} className={active ? "text-[#0B3D36]" : "text-slate-500 group-hover:text-[#0B7A6B]"} />
                      <span className="min-w-0 flex-1"><span className="block truncate text-[12px] font-semibold">{item.label}</span>{item.description && <span className="admin-shell-muted mt-0.5 block truncate text-[10px] text-slate-500">{item.description}</span>}</span>
                      {active && <span className="size-1.5 rounded-full bg-[#0E9F8A]" />}
                    </Link>;
                  })}
                </div>
              </div>
            )}
            <div className="space-y-2">
              {groups.map((group) => {
                const groupOpen = expandedGroups.includes(group.label);
                const groupActive = group.items.some((item) => isActive(pathname, item.href));
                return <section key={group.label} className="overflow-hidden rounded-2xl border-2 border-[#1e293b] bg-white shadow-[0_3px_0_#1e293b]">
                  <button onClick={() => toggleGroup(group.label)} className={`admin-group-btn flex w-full items-center gap-2 px-3 py-3 text-left transition ${groupActive ? "bg-[#D9F2EE]" : "hover:bg-[#EAF7F5]"}`} aria-expanded={groupOpen}>
                    <span className={`size-1.5 rounded-full ${groupActive ? "bg-[#0E9F8A]" : "bg-[#cbd5e1]"}`} />
                    <span className="min-w-0 flex-1"><span className={`block text-[12px] font-bold ${groupActive ? "text-[#0B3D36]" : "text-slate-700"}`}>{group.label}</span><span className="admin-shell-muted mt-0.5 block truncate text-[10px] text-slate-500">{group.description}</span></span>
                    <span className={`text-xs text-slate-500 transition-transform ${groupOpen ? "rotate-180" : ""}`}>⌄</span>
                  </button>
                  {groupOpen && <div className="border-t border-[#e2e8f0] px-1.5 py-1.5">
                    {group.items.map((item) => {
                      const active = isActive(pathname, item.href);
                      return <Link key={item.href} href={item.href} onClick={() => setMobileOpen(false)} className={`admin-nav-item group flex items-center gap-3 rounded-xl px-3 py-2.5 transition ${active ? "bg-[#D9F2EE] font-semibold text-[#0B3D36] shadow-[0_3px_0_#1e293b]" : "text-[#1e293b] hover:bg-[#EAF7F5] hover:text-[#0B3D36]"}`}>
                        <SymbolIcon name={item.icon} size={16} active={active} className={active ? "text-[#0B3D36]" : "text-slate-500 group-hover:text-[#0B7A6B]"} />
                        <span className="min-w-0 flex-1"><span className="block truncate text-[12px] font-semibold">{item.label}</span>{item.description && <span className="admin-shell-muted mt-0.5 block truncate text-[10px] text-slate-500">{item.description}</span>}</span>
                        {active && <span className="size-1.5 rounded-full bg-[#0E9F8A]" />}
                      </Link>;
                    })}
                  </div>}
                </section>;
              })}
            </div>
          </nav>

          <div className="border-t border-[#e2e8f0] p-3">
            <p className="admin-shell-section-label mb-2 px-1 text-[10px] font-bold uppercase tracking-[.16em] text-white">Display</p>
            <div className="grid grid-cols-2 gap-2">
              <button onClick={() => setCompact((value) => !value)} className="rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] px-2 py-2 text-[11px] text-slate-500 transition hover:border-[#0E9F8A] hover:bg-[#D9F2EE]">{compact ? "舒適間距" : "緊湊間距"}</button>
              <button onClick={() => setContrast((value) => !value)} className="rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] px-2 py-2 text-[11px] text-slate-500 transition hover:border-[#0E9F8A] hover:bg-[#D9F2EE]">{contrast ? "標準對比" : "高對比"}</button>
            </div>
          </div>
        </aside>

        <div className="min-w-0 flex-1">
          <header className="sticky top-0 z-30 border-b border-[#e2e8f0] bg-white">
            <div className="mx-auto flex min-h-[72px] max-w-[1500px] items-center justify-between gap-4 px-4 sm:px-6 lg:px-9">
              <div className="flex min-w-0 items-center gap-3">
                <button onClick={() => setMobileOpen(true)} className="grid size-10 place-items-center rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] text-lg text-[#1e293b] lg:hidden" aria-label="開啟管理導覽">☰</button>
                <div className="min-w-0"><div className="flex items-center gap-2 text-[11px] text-slate-500"><span>管理後台</span><span>/</span><span className="truncate text-[#0B7A6B]">{pinnedActive ? "常用" : (activeGroup?.label ?? groups[0]?.label)}</span></div><h2 className="mt-1 truncate text-base font-bold text-[#1e293b] sm:text-lg">{activeItem?.label ?? "管理工作台"}</h2></div>
              </div>
              <div className="flex shrink-0 items-center gap-2 sm:gap-3">
                <div className="hidden items-center gap-2 rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] px-3 py-2 text-xs text-slate-500 sm:flex"><span className="size-1.5 rounded-full bg-[#0E9F8A]" />系統正常</div>
                <Link href="/dashboard" className="rounded-xl border border-[#e2e8f0] bg-[#F4FAF9] px-3 py-2 text-xs font-semibold text-slate-600 transition hover:border-[#0E9F8A] hover:bg-[#D9F2EE] hover:text-[#1e293b]">回到網站</Link>
              </div>
            </div>
          </header>
          <main className="admin-main mx-auto max-w-[1500px] px-4 py-6 sm:px-6 sm:py-8 lg:px-9">{children}</main>
        </div>
      </div>
    </div>
  );
}
