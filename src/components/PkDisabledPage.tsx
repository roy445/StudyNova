import Link from "next/link";

export function PkDisabledPage() {
  return (
    <main className="mx-auto flex min-h-[60vh] w-full max-w-3xl items-center justify-center px-4 py-12">
      <section className="w-full overflow-hidden rounded-[2rem] border border-[var(--mint-line)] bg-white p-8 text-center shadow-[0_2px_0_var(--mint-line)] sm:p-14">
        <div className="mx-auto flex h-20 w-20 items-center justify-center rounded-full border border-[var(--mint-amber)]/40 bg-[var(--mint-amber)]/10 text-4xl shadow-[0_2px_0_var(--mint-line)]" aria-hidden="true">
          !
        </div>
        <p className="mt-7 text-xs font-bold uppercase tracking-[0.28em] text-[var(--mint-teal-dark)]/75">StudyNova 線上 PK</p>
        <h1 className="mt-4 text-2xl font-black leading-tight sm:text-4xl">Oops 😬</h1>
        <p className="mx-auto mt-4 max-w-xl text-base leading-8 text-[var(--mint-ink-2)] sm:text-lg">
          這個功能好像有點問題，改天再回來看看吧。
        </p>
        <p className="mx-auto mt-3 max-w-lg text-sm leading-7 text-[var(--mint-muted)]">
          線上 PK 目前暫時關閉，配對、房間與 Bot 練習會在重新開放後恢復。
        </p>
        <Link href="/dashboard" className="mt-8 inline-flex rounded-xl border border-[var(--mint-teal)]/35 bg-[var(--mint-teal)]/10 px-5 py-3 text-sm font-bold text-[var(--mint-teal-dark)] transition hover:border-[var(--mint-teal)]/60 hover:bg-[var(--mint-teal)]/20">
          返回首頁
        </Link>
      </section>
    </main>
  );
}
