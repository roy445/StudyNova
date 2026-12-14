"use client";

import { Button, useToast } from "@/components/ui";
import { SymbolIcon } from "@/components/Symbol";
import { apiGet, apiPost } from "@/lib/api";

export const SHARE_TITLE = "一起用 StudyNova";
export const SHARE_TEXT = "加入 StudyNova AI 讀書，註冊就拿迎新 Nova！";

/** Pure: the user's real referral link, same shape as /invite builds it. */
export function buildInviteLink(origin: string, code: string): string {
  return `${origin}/register?ref=${code}`;
}

/**
 * Share button (Wei 2026-12-14: header 分享 replaces 功能總覽;
 * homepage 分享給好友 hero button removed). Tapping it fetches the user's
 * real referral link (GET /referrals/mine, only on tap — no extra request on
 * page load), then opens the native share sheet when the device has one,
 * otherwise copies the link. If the link cannot be fetched, it falls back to
 * /invite, where the full share page (tiers, stats, LINE/WhatsApp/Facebook)
 * lives. Reward values, tiers and grant timing are untouched — the existing
 * referral system grants them (src/server/referrals.ts: register with code,
 * inviter rewarded after the invitee uses a feature, checked at next login,
 * daily cap 10, tiers T1–T5 with Nova + Pro days + daily quota bonus).
 * The Button shows its own spinner while the async share runs.
 */
export default function ShareInviteButton({ source = "header", variant = "header" }: { source?: string; variant?: "header" | "hero" }) {
  const toast = useToast();

  const logShare = (action: "copied" | "shared") => {
    void apiPost("/referrals/share-event", { action, source }).catch(() => undefined);
  };

  async function onShare() {
    let link = "";
    try {
      const mine = await apiGet<{ code: string }>("/referrals/mine");
      if (!mine.code) throw new Error("no referral code");
      link = buildInviteLink(window.location.origin, mine.code);
    } catch {
      // Link unavailable (offline / session expired) — the /invite page shows
      // the same link with its own error state, so send the user there.
      window.location.href = "/invite";
      return;
    }
    try {
      if (navigator.share) {
        try {
          await navigator.share({ title: SHARE_TITLE, text: SHARE_TEXT, url: link });
          logShare("shared");
        } catch {
          /* 使用者取消分享 — 不跳轉、不報錯 */
        }
      } else {
        await navigator.clipboard.writeText(link);
        toast.push("success", "邀請連結已複製，傳給好友吧！");
        logShare("copied");
      }
    } catch {
      toast.push("error", "分享失敗，請到邀請頁再試一次。");
    }
  }

  if (variant === "header") {
    return (
      <button
        type="button"
        onClick={onShare}
        title="分享給好友"
        aria-label="分享"
        className="focus-ring flex shrink-0 items-center gap-1 rounded-xl border border-[#0E9F8A]/30 bg-white px-2.5 py-2 text-xs font-bold text-[#0B7A6B] hover:bg-[#EAF7F5]"
      >
        <SymbolIcon name="share" size={15} />
        <span className="hidden min-[480px]:inline">分享</span>
      </button>
    );
  }
  return (
    <Button size="lg" variant="ghost" className="!rounded-full px-6" onClick={onShare} title="分享給好友">
      <SymbolIcon name="share" size={18} />
      分享給好友
    </Button>
  );
}
