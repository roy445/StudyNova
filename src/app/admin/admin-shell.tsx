"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";

type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

type Props = {
  groups: AdminNavGroup[];
  role: string;
  children: React.ReactNode;
};

function isActive(pathname: string, href: string) {
  return href === "/admin" ? pathname === href : pathname === href || pathname.startsWith(`${href}/`);
}

export default function AdminShell({ groups, role, children }: Props) {
  const pathname = usePathname();
  const [open, setOpen] = useState(false);
  const [compact, setCompact] = useState(false);
  const [contrast, setContrast] = useState(false);

  useEffect(() => {
    setCompact(window.localStorage.getItem("studynova-admin-density") === "compact");
    setContrast(window.localStorage.getItem("studynova-admin-contrast") === "high");
  }, []);

  useEffect(() => {
    window.localStorage.setItem("studynova-admin-density", compact ? "compact" : "comfortable");
    window.localStorage.setItem("studynova-admin-contrast", contrast ? "high" : "standard");
  }, [compact, contrast]);

  const activeGroup = useMemo(
    () => groups.find((group) => group.items.some((item) => isActive(pathname, item.href))) ?? groups[0],
    [groups, pathname],
  );

  return (
    <div className={`min-h-dvh bg-[color:var(--bg)] ${compact ? "admin-density-compact" : ""} ${contrast ? "admin-contrast-high" : ""}`}>
      <div className="flex min-h-dvh">
        {open && <button aria-label="關閉管理導覽" className="fixed inset-0 z-40 bg-black/65 lg:hidden" onClick={() => setOpen(false)} />}
        <aside className={`fixed inset-y-0 left-0 z-50 flex w-[min(88vw,330px)] -translate-x-full flex-col border-r border-[var(--line)] bg-[#0b1220]/[.98] shadow-2xl backdrop-blur-xl transition-transform lg:sticky lg:top-0 lg:h-dvh lg:w-72 lg:translate-x-0 lg:shadow-none ${open ? "translate-x-0" : ""}`}>
          <div className="border-b border-[var(--line)] px-5 py-5">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="text-[11px] font-bold uppercase tracking-[0.2em] text-[#7dd3fc]">StudyNova</p>
                <h1 className="mt-1 text-xl font-black text-white">管理工作台</h1>
                <p className="mt-1 text-xs text-muted">集中管理網站、內容、AI 與使用者服務</p>
              </div>
              <button className="rounded-lg border border-[var(--line)] px-2 py-1 text-xs text-muted lg:hidden" onClick={() => setOpen(false)} aria-label="關閉">×</button>
            </div>
            <div className="mt-4 flex items-center justify-between rounded-xl border border-cyan-300/20 bg-cyan-300/5 px-3 py-2 text-xs">
              <span className="text-muted">目前身分</span><span className="font-semibold text-cyan-100">{role}</span>
            </div>
          </div>
          <nav aria-label="管理員功能分類" className="min-h-0 flex-1 space-y-5 overflow-y-auto px-3 py-4">
            {groups.map((group) => (
              <section key={group.label}>
                <div className="px-2 pb-1.5">
                  <p className="text-[10px] font-black uppercase tracking-[0.16em] text-[#7dd3fc]">{group.label}</p>
                  <p className="mt-0.5 text-[11px] leading-4 text-muted">{group.description}</p>
                </div>
                <div className="space-y-1">
                  {group.items.map((item) => {
                    const active = isActive(pathname, item.href);
                    return <Link key={item.href} href={item.href} onClick={() => setOpen(false)} className={`group flex items-center gap-3 rounded-xl border px-3 py-2.5 transition ${active ? "border-cyan-300/35 bg-cyan-300/10 text-white shadow-[inset_3px_0_0_#67e8f9]" : "border-transparent text-white/75 hover:border-[var(--line)] hover:bg-white/[.06] hover:text-white"}`}>
                      <SymbolIcon name={item.icon} size={17} active={active} className={active ? "text-cyan-200" : "text-white/55 group-hover:text-white"} />
                      <span className="min-w-0 flex-1"><span className="block text-[13px] font-semibold leading-5">{item.label}</span>{item.description && <span className="block truncate text-[10px] text-muted">{item.description}</span>}</span>
                    </Link>;
                  })}
                </div>
              </section>
            ))}
          </nav>
          <div className="border-t border-[var(--line)] p-3 text-xs text-muted">
            <p className="mb-2 font-semibold text-white/80">管理介面</p>
            <div className="grid grid-cols-2 gap-2">
              <button onClick={() => setCompact((value) => !value)} className="rounded-lg border border-[var(--line)] px-2 py-2 hover:bg-white/10">{compact ? "舒適密度" : "緊湊密度"}</button>
              <button onClick={() => setContrast((value) => !value)} className="rounded-lg border border-[var(--line)] px-2 py-2 hover:bg-white/10">{contrast ? "標準對比" : "高對比"}</button>
            </div>
          </div>
        </aside>
        <div className="min-w-0 flex-1">
          <header className="sticky top-0 z-30 border-b border-[var(--line)] bg-[color:var(--bg)]/90 px-3 py-3 backdrop-blur-xl sm:px-5 lg:px-8">
            <div className="mx-auto flex max-w-7xl items-center justify-between gap-3">
              <div className="flex min-w-0 items-center gap-3">
                <button onClick={() => setOpen(true)} className="rounded-xl border border-[var(--line)] px-3 py-2 text-sm text-white lg:hidden" aria-label="開啟管理導覽">☰</button>
                <div className="min-w-0"><p className="truncate text-xs text-[#7dd3fc]">{activeGroup?.label}</p><p className="truncate text-sm font-semibold text-white">{activeGroup?.items.find((item) => isActive(pathname, item.href))?.label ?? "管理工作台"}</p></div>
              </div>
              <Link href="/dashboard" className="shrink-0 rounded-xl border border-[var(--line)] px-3 py-2 text-xs text-white/85 hover:bg-white/10">回學生端</Link>
            </div>
          </header>
          <main className="mx-auto max-w-7xl px-3 py-5 sm:px-5 sm:py-7 lg:px-8">{children}</main>
        </div>
      </div>
    </div>
  );
}
