import Link from "next/link";

/**
 * Honest "not ready yet" state for a temporarily closed IELTS / TOEIC zone.
 *
 * Shown server-side (by the per-zone layout) to every non-admin, including
 * logged-out visitors who reach the URL directly. No fake content, no fake
 * progress, no launch date or countdown — just the plain statement that the
 * zone is not finished yet, plus the one way out (back to the dashboard).
 * Campus style: light card, dashed border, grey 尚未完成 badge, green pill CTA.
 * Fresh-teal rebuild: light teal-tint dashed card, zone logo without glow,
 * grey 尚未完成 badge, teal pill CTA.
 */
export default function ZoneNotReady({ zone }: { zone: "ielts" | "toeic" }) {
  const isIelts = zone === "ielts";
  const zoneName = isIelts ? "IELTS" : "TOEIC";
  const accent = isIelts ? "cyan" : "violet";
  const pillClass =
    accent === "cyan"
      ? "border-[#7dd3fc] bg-[#ddf4ff] text-[#0b6fa4]"
      : "border-[#c4b5fd] bg-[#ede9fe] text-[#6d28d9]";
  return (
    <div className="mx-auto flex min-h-dvh w-full max-w-2xl flex-col items-center justify-center bg-white px-5 py-10 text-center">
      <div className="w-full rounded-[24px] border-[1.5px] border-dashed border-[var(--mint-line-strong)] bg-[var(--mint-teal-softer)] px-6 py-10">
        <img
          src={isIelts ? "/ielts-zone-logo.webp" : "/toeic-zone-logo.webp"}
          alt={`${zoneName} 專區`}
          className="mx-auto h-20 w-20 rounded-[16px] border-2 border-[#e2e8f0] bg-white object-contain"
        />
        <p className={`mt-6 inline-block rounded-full border-[1.5px] px-3 py-1 text-xs font-extrabold ${pillClass}`}>
          {zoneName} 專區
        </p>
        <h1 className="mt-3 text-2xl font-black text-[#1e293b] sm:text-3xl">{zoneName} 專區尚未完成</h1>
        <p className="mt-2 text-sm leading-6 text-[#64748b]">
          {zoneName} 專區尚未完成，敬請期待。
        </p>
        <p className="mt-4 inline-block rounded-full border-[1.5px] border-dashed border-[#cbd5e1] bg-[#f1f5f9] px-3 py-1 text-xs font-extrabold text-[#64748b]">
          尚未完成
        </p>
        <div className="mt-6">
          <Link
            href="/dashboard"
            className="inline-flex items-center justify-center rounded-full bg-[var(--mint-teal)] px-6 py-3 text-sm font-black text-white shadow-[0_4px_0_var(--mint-teal-dark)] transition hover:bg-[var(--mint-teal-dark)] active:translate-y-1 active:shadow-none"
          >
            ← 返回首頁
          </Link>
        </div>
        <p className="mt-4 text-xs text-[#94a3b8]">專區內容正在準備中；非官方教材，分數為原始答對題數，僅供參考。</p>
      </div>
    </div>
  );
}
