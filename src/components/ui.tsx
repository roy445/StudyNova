"use client";

import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";

/* ---------------------------------------------------------------
   Mint primitives (fresh-teal rebuild, plan §1).
   White cards, teal #0E9F8A primary, coral #FF7A6B highlights,
   sky #7CC7E8 details, dark slate text. No gradients, no glass blur,
   no neon glow. Contrast: white text on #0E9F8A is ~3.3:1, so it is
   only used at ≥15px / font-extrabold (large-text AA); smaller text
   uses the darker teal #0B7A6B (~4.6:1). Coral never takes white text.
   Legacy prop names ("gold", "green", "blue", "rose") are kept as
   mint-styled aliases because other pages still pass them; their
   colours are mint, not the old Duolingo green/yellow.
   --------------------------------------------------------------- */

/* --------------------------------------------------------------- toast */

type Toast = { id: number; kind: "success" | "error" | "info"; text: string };
type ToastCtx = { push: (kind: Toast["kind"], text: string) => void };
const ToastContext = createContext<ToastCtx>({ push: () => {} });

export function ToastProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<Toast[]>([]);
  const push = useCallback((kind: Toast["kind"], text: string) => {
    const id = Date.now() + Math.random();
    setItems((prev) => [...prev.slice(-3), { id, kind, text }]);
    setTimeout(() => setItems((prev) => prev.filter((t) => t.id !== id)), 4200);
  }, []);
  const value = useMemo(() => ({ push }), [push]);
  return (
    <ToastContext.Provider value={value}>
      {children}
      <div className="pointer-events-none fixed left-1/2 top-4 z-[200] flex w-[min(94vw,420px)] -translate-x-1/2 flex-col gap-2">
        {items.map((t) => (
          <div
            key={t.id}
            role="status"
            className={`anim-pop pointer-events-auto rounded-2xl border-2 border-[#1e293b] border-l-4 bg-white px-4 py-3 text-sm font-medium text-[#1e293b] shadow-[0_4px_0_#1e293b] ${
              t.kind === "success"
                ? "border-[#0e9f8a] border-l-[#0e9f8a]"
                : t.kind === "error"
                  ? "border-[#e5484d] border-l-[#e5484d]"
                  : "border-[#4aa8d8] border-l-[#4aa8d8]"
            }`}
          >
            {t.text}
          </div>
        ))}
      </div>
    </ToastContext.Provider>
  );
}

export const useToast = () => useContext(ToastContext);

/* -------------------------------------------------------------- button */

type ButtonProps = {
  children: ReactNode;
  onClick?: () => void | Promise<void>;
  type?: "button" | "submit";
  variant?: "primary" | "ghost" | "outline" | "danger" | "gold" | "blue" | "secondary" | "sky" | "coral" | "game-teal" | "game-coral" | "game-gold" | "game-white";
  size?: "sm" | "md" | "lg";
  loading?: boolean;
  disabled?: boolean;
  className?: string;
  title?: string;
  full?: boolean;
};

export function Button({
  children,
  onClick,
  type = "button",
  variant = "primary",
  size = "md",
  loading = false,
  disabled = false,
  className = "",
  title,
  full = false,
}: ButtonProps) {
  const [busy, setBusy] = useState(false);
  const isBusy = loading || busy;
  const base =
    "focus-ring inline-flex items-center justify-center gap-2 rounded-full font-extrabold transition-all active:translate-y-[2px] disabled:cursor-not-allowed disabled:border-[#e2e8f0] disabled:bg-[#e2e8f0] disabled:text-[#94a3b8] disabled:shadow-none";
  const sizes = { sm: "px-3 py-1.5 text-xs min-h-[36px]", md: "px-5 py-2.5 text-[15px] min-h-[48px]", lg: "px-6 py-3 text-base min-h-[56px]" };
  // Primary: md/lg use #0E9F8A with white 800 text at ≥15px (large-text AA);
  // sm text is smaller, so it uses the darker teal #0B7A6B (AA at any size).
  const primary = size === "sm" ? "bg-[#0b7a6b] text-white border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#0e9f8a] active:shadow-none" : "bg-[#0e9f8a] text-white border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#0b7a6b] active:shadow-none";
  const variants: Record<NonNullable<ButtonProps["variant"]>, string> = {
    primary,
    // "blue" is the old name for the sky variant; kept as an alias.
    blue: "bg-[#4aa8d8] text-white border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#0e9f8a] active:shadow-none",
    sky: "bg-[#4aa8d8] text-white border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#0e9f8a] active:shadow-none",
    // Coral never takes white text: dark text on the coral fill.
    coral: "bg-[#ff7a6b] text-[#7a2e25] border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#ff8f82] active:shadow-none",
    secondary: "bg-white text-[#1e293b] border-2 border-[#1e293b] shadow-[0_3px_0_#1e293b] hover:bg-[#f4faf9] active:shadow-none",
    ghost: "bg-transparent text-[#1e293b] hover:bg-[#f4faf9]",
    outline: "border-2 border-[#1e293b] bg-white text-[#1e293b] shadow-[0_3px_0_#1e293b] hover:bg-[#f4faf9] active:shadow-none",
    danger: "bg-[#e5484d] text-white border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#c62f33] active:shadow-none",
    // "gold" is the old name for the Pro/amber variant; kept as an alias.
    // Amber fill takes dark text, never white.
    gold: "bg-[#fef3c7] text-[#92400e] border-2 border-[#fcd34d] shadow-[0_3px_0_#1e293b] hover:bg-[#fde68a] active:shadow-none",
    // Direction B game variants (plan §1.3): chunky pill buttons.
    "game-teal": "bg-[#0e9f8a] text-white border-2 border-[#1e293b] shadow-[0_6px_0_#0b7a6b] hover:bg-[#0b7a6b] active:shadow-none",
    "game-coral": "bg-[#ff7a6b] text-[#7a2e25] border-2 border-[#1e293b] shadow-[0_6px_0_#e85a4a] hover:bg-[#ff8f82] active:shadow-none",
    "game-gold": "bg-[#ffc53d] text-[#92400e] border-2 border-[#1e293b] shadow-[0_4px_0_#b45309] hover:bg-[#ffd166] active:shadow-none",
    "game-white": "bg-white text-[#1e293b] border-2 border-[#1e293b] shadow-[0_4px_0_#1e293b] hover:bg-[#f4faf9] active:shadow-none",
  };
  return (
    <button
      type={type}
      title={title}
      disabled={disabled || isBusy}
      onClick={async () => {
        if (!onClick) return;
        setBusy(true);
        try {
          await onClick();
        } finally {
          setBusy(false);
        }
      }}
      className={`${base} ${sizes[size]} ${variants[variant]} ${full ? "w-full" : ""} ${className}`}
    >
      {isBusy && <span className="h-3.5 w-3.5 animate-spin rounded-full border-2 border-current/30 border-t-current" />}
      {children}
    </button>
  );
}

/* ---------------------------------------------------------------- card */

export function Card({ children, className = "", title, subtitle, action, delay = 0 }: { children?: ReactNode; className?: string; title?: ReactNode; subtitle?: ReactNode; action?: ReactNode; delay?: number }) {
  return (
    <section className={`mint-card anim-in min-w-0 max-w-full p-4 sm:p-5 ${className}`} style={{ animationDelay: `${delay}ms` }}>
      {(title || action) && (
        <header className="mb-3 flex flex-wrap items-start justify-between gap-2">
          <div className="min-w-0">
            {title && <h2 className="text-base font-extrabold tracking-tight text-[#1e293b] sm:text-lg">{title}</h2>}
            {subtitle && <p className="mt-0.5 text-xs text-[#64748b] sm:text-sm">{subtitle}</p>}
          </div>
          {action}
        </header>
      )}
      {children}
    </section>
  );
}

export function Stat({ label, value, hint, tone = "default" }: { label: string; value: ReactNode; hint?: string; tone?: "default" | "gold" | "cyan" | "violet" }) {
  const tones = {
    default: "text-[#1e293b]",
    // "gold" = Pro/amber tone (mint-amber #B45309); "cyan" = IELTS blue-dark #0B6FA4.
    gold: "text-[#b45309]",
    cyan: "text-[#0b6fa4]",
    violet: "text-[#6d28d9]",
  };
  return (
    <div className="mint-card-soft p-3 shadow-[0_3px_0_#1e293b]">
      <p className="truncate text-[11px] font-bold uppercase tracking-wide text-[#64748b]">{label}</p>
      <p className={`mt-1 text-xl font-black tabular-nums sm:text-2xl ${tones[tone]}`}>{value}</p>
      {hint && <p className="mt-0.5 truncate text-[11px] text-[#64748b]">{hint}</p>}
    </div>
  );
}

/* --------------------------------------------------------------- input */

export function Field({ label, children, hint, required }: { label: string; children: ReactNode; hint?: string; required?: boolean }) {
  return (
    <label className="block">
      <span className="mb-1.5 flex items-center gap-1 text-xs font-bold text-[#334155]">
        {label}
        {required && <span className="text-[#e5484d]">*</span>}
      </span>
      {children}
      {hint && <span className="mt-1 block text-[11px] text-[#64748b]">{hint}</span>}
    </label>
  );
}

const inputBase =
  "focus-ring w-full rounded-[14px] border-2 border-[#cbd5e1] bg-white px-3.5 py-3 text-sm text-[#1e293b] placeholder:text-[#94a3b8] transition focus:border-[#0e9f8a] focus:shadow-[0_0_0_3px_#d9f2ee]";

export function Input(props: React.InputHTMLAttributes<HTMLInputElement>) {
  const { className = "", ...rest } = props;
  return <input {...rest} className={`${inputBase} ${className}`} />;
}

export function Textarea(props: React.TextareaHTMLAttributes<HTMLTextAreaElement>) {
  const { className = "", ...rest } = props;
  return <textarea {...rest} className={`${inputBase} min-h-[96px] resize-y ${className}`} />;
}

export function Select(props: React.SelectHTMLAttributes<HTMLSelectElement>) {
  const { className = "", children, style, ...rest } = props;
  return (
    <select {...rest} style={{ colorScheme: "light", ...style }} className={`${inputBase} appearance-none bg-white ${className}`}>
      {children}
    </select>
  );
}

/* ---------------------------------------------------------------- misc */

export function Badge({ children, tone = "violet" }: { children: ReactNode; tone?: "violet" | "cyan" | "gold" | "green" | "rose" | "muted" | "streak" | "locked" | "teal" | "coral" | "sky" | "amber" | "red" }) {
  const tones = {
    violet: "bg-[#ede9fe] text-[#6d28d9] border-[#c4b5fd]",
    cyan: "bg-[#e3f3fb] text-[#0b6fa4] border-[#7cc7e8]",
    sky: "bg-[#e3f3fb] text-[#0b6fa4] border-[#7cc7e8]",
    teal: "bg-[#d9f2ee] text-[#0b7a6b] border-[#0e9f8a]",
    green: "bg-[#d9f2ee] text-[#0b7a6b] border-[#0e9f8a]",
    gold: "bg-[#fef3c7] text-[#92400e] border-[#fcd34d]",
    amber: "bg-[#fef3c7] text-[#92400e] border-[#fcd34d]",
    rose: "bg-[#ffdfe0] text-[#b42318] border-[#fca5a5]",
    red: "bg-[#ffdfe0] text-[#b42318] border-[#fca5a5]",
    coral: "bg-[#ffe4e0] text-[#7a2e25] border-[#ff7a6b]",
    muted: "bg-[#f1f5f9] text-[#64748b] border-[#e2e8f0]",
    streak: "bg-[#ffe4e0] text-[#9a3412] border-[#ff7a6b]",
    locked: "bg-[#f1f5f9] text-[#64748b] border-dashed border-[#cbd5e1]",
    "game-gold": "bg-[#ffc53d] text-[#92400e] border-[#1e293b] shadow-[0_2px_0_#1e293b]",
  };
  return <span className={`inline-flex items-center gap-1 rounded-full border-[1.5px] px-2.5 py-0.5 text-[11px] font-extrabold ${tones[tone]}`}>{children}</span>;
}

export function Progress({ value, max = 100, tone = "violet" }: { value: number; max?: number; tone?: "violet" | "gold" | "cyan" | "green" | "teal" | "sky" | "amber" | "coral" | "star" }) {
  const pct = Math.max(0, Math.min(100, (value / (max || 1)) * 100));
  // Solid colours only, no gradients.
  const tones = {
    violet: "bg-[#8b5cf6]",
    gold: "bg-[#b45309]",
    amber: "bg-[#b45309]",
    cyan: "bg-[#4aa8d8]",
    sky: "bg-[#4aa8d8]",
    green: "bg-[#0e9f8a]",
    teal: "bg-[#0e9f8a]",
    coral: "bg-[#ff7a6b]",
    star: "bg-[#ffc53d]",
  };
  return (
    <div className="h-3 w-full overflow-hidden rounded-full bg-[#e2e8f0]">
      <div className={`h-full rounded-full ${tones[tone]} transition-all duration-500`} style={{ width: `${pct}%` }} />
    </div>
  );
}

export function Skeleton({ lines = 3, className = "" }: { lines?: number; className?: string }) {
  return (
    <div className={`space-y-2 ${className}`}>
      {Array.from({ length: lines }).map((_, i) => (
        <div key={i} className="skeleton h-4" style={{ width: `${100 - i * 12}%` }} />
      ))}
    </div>
  );
}

export function EmptyState({ icon = "◇", title, hint, action }: { icon?: ReactNode; title: string; hint?: string; action?: ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-2 rounded-[24px] border-[1.5px] border-dashed border-[#cbd5e1] bg-[#f4faf9] px-4 py-8 text-center">
      <span className="grid h-14 w-14 place-items-center rounded-full bg-[#eaf7f5] text-3xl text-[#0b7a6b]">{icon}</span>
      <p className="text-sm font-extrabold text-[#1e293b]">{title}</p>
      {hint && <p className="max-w-sm text-xs text-[#64748b]">{hint}</p>}
      {action}
    </div>
  );
}

export function ErrorState({ message, onRetry, code, requestId }: { message: string; onRetry?: () => void; code?: string | null; requestId?: string | null }) {
  return (
    <div role="alert" className="rounded-[24px] border-2 border-[#e5484d] bg-[#ffdfe0]/40 p-4 text-sm text-[#1e293b]">
      <p className="font-bold"><span className="mr-1 text-[#e5484d]">!</span>{message}</p>
      {(code || requestId) && (
        <p className="mt-1 font-mono text-[11px] text-[#64748b]">
          {code ? `錯誤代碼：${code}` : ""}
          {code && requestId ? "　" : ""}
          {requestId ? `追蹤編號：${requestId}` : ""}
        </p>
      )}
      <div className="mt-3 flex flex-wrap gap-2">
        {onRetry && (
          <Button size="sm" variant="outline" onClick={onRetry}>
            重試
          </Button>
        )}
        {code && (
          <a href={`/faq?code=${encodeURIComponent(code)}`} className="focus-ring inline-flex items-center rounded-xl border-2 border-[#fca5a5] px-3 py-1.5 text-xs font-bold text-[#b42318]">
            查看這個代碼
          </a>
        )}
        <a
          href={`/support?code=${encodeURIComponent(code ?? "")}${requestId ? `&requestId=${encodeURIComponent(requestId)}` : ""}`}
          className="focus-ring inline-flex items-center rounded-xl border-2 border-[#fca5a5] px-3 py-1.5 text-xs font-bold text-[#b42318]"
        >
          回報問題
        </a>
      </div>
    </div>
  );
}

export function Modal({ open, onClose, title, children, wide = false, fullScreen = false }: { open: boolean; onClose: () => void; title: string; children: ReactNode; wide?: boolean; fullScreen?: boolean }) {
  useEffect(() => {
    if (!open) return;
    const handler = (e: KeyboardEvent) => {
      if (e.key === "Escape") onClose();
    };
    document.addEventListener("keydown", handler);
    document.body.style.overflow = "hidden";
    return () => {
      document.removeEventListener("keydown", handler);
      document.body.style.overflow = "";
    };
  }, [open, onClose]);
  if (!open) return null;
  return (
    <div className={`fixed inset-0 z-[150] flex justify-center overflow-y-auto bg-black/40 ${fullScreen ? "p-0" : "p-3 sm:p-4"}`} onClick={onClose}>
      <div
        role="dialog"
        aria-modal="true"
        aria-label={title}
        onClick={(e) => e.stopPropagation()}
        className={`anim-pop m-auto overflow-y-auto scroll-thin bg-white ${fullScreen ? "h-[100dvh] w-full max-w-none rounded-none px-4 pb-[max(1rem,env(safe-area-inset-bottom))] pt-[max(1rem,env(safe-area-inset-top))] sm:p-8" : `max-h-[calc(100dvh-1.5rem)] w-[min(94vw,44rem)] rounded-[24px] border-2 border-[#1e293b] p-4 shadow-[0_4px_0_#1e293b,0_12px_32px_rgba(30,41,59,0.16)] sm:max-h-[calc(100dvh-2rem)] sm:p-5 ${wide ? "sm:max-w-3xl" : "sm:max-w-lg"}`}`}
      >
        <div className={`${fullScreen ? "sticky top-0 z-10 -mx-4 mb-4 bg-white px-4 py-2 sm:-mx-8 sm:px-8" : "mb-3"} flex items-center justify-between gap-3`}>
          <h3 className="min-w-0 truncate text-base font-extrabold text-[#1e293b]">{title}</h3>
          <button onClick={onClose} aria-label={fullScreen ? "返回" : "關閉"} className="focus-ring min-h-10 shrink-0 rounded-full border-[1.5px] border-[#e2e8f0] bg-[#f1f5f9] px-3 py-2 text-xs font-bold text-[#64748b] hover:bg-[#e2e8f0]">
            {fullScreen ? "返回" : "✕"}
          </button>
        </div>
        {children}
      </div>
    </div>
  );
}

export function Tabs({ tabs, active, onChange }: { tabs: Array<{ key: string; label: string; icon?: ReactNode; featured?: boolean }>; active: string; onChange: (key: string) => void }) {
  return (
    <div className="no-scrollbar -mx-1 flex gap-1.5 overflow-x-auto px-1 pb-1">
      {tabs.map((t) => (
        <button
          key={t.key}
          onClick={() => onChange(t.key)}
          className={`focus-ring shrink-0 rounded-full px-3.5 py-2 text-xs font-extrabold transition sm:text-sm ${
            // Active pill: darker teal so small white text stays AA.
            active === t.key ? "bg-[#0b7a6b] text-white shadow-[0_1px_2px_rgba(30,41,59,0.12)]" : t.featured ? "border-[1.5px] border-[#7cc7e8] bg-[#e3f3fb] text-[#0b6fa4]" : "border-[1.5px] border-[#e2e8f0] bg-white text-[#64748b] hover:text-[#1e293b]"
          }`}
        >
          {t.icon && <span className="mr-1">{t.icon}</span>}
          {t.label}
        </button>
      ))}
    </div>
  );
}

export function Confirm({ open, title, description, onCancel, onConfirm, danger = false }: { open: boolean; title: string; description?: string; onCancel: () => void; onConfirm: () => Promise<void> | void; danger?: boolean }) {
  return (
    <Modal open={open} onClose={onCancel} title={title}>
      {description && <p className="text-sm text-[#64748b]">{description}</p>}
      <div className="mt-4 flex justify-end gap-2">
        <Button variant="ghost" onClick={onCancel}>
          取消
        </Button>
        <Button variant={danger ? "danger" : "primary"} onClick={onConfirm}>
          確認
        </Button>
      </div>
    </Modal>
  );
}
