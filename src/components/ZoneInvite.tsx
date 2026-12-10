"use client";

import { useMemo, useState } from "react";
import { Badge, Button, Card, EmptyState, ErrorState, Skeleton, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";
import { formatTaipeiDateTime } from "@/lib/date-time";

export type ZoneInviteFriend = {
  id: string;
  inviteeId: string;
  inviteeDisplayName: string;
  inviteeNovaId: string;
  status: string;
  rewardNova: number;
  createdAt: string;
  rewardedAt: string | null;
};

type ReferralsMine = {
  code: string;
  referrals: ZoneInviteFriend[];
};

/**
 * Pre-entry invite / team-up screen for a zone.
 *
 * Shows the user's real referral link (GET /referrals/mine — the
 * existing referral system; no new account system), a copy button, and
 * the friends who joined via that link. The user then enters either
 * alone ("自己進去") or with a picked friend ("跟朋友一起進去").
 * With no friends yet, team-up shows a prompt to share the link first.
 *
 * The parent decides when this screen shows (once per session, via
 * sessionStorage) and receives the choice through onEnter.
 */
export default function ZoneInvite({
  zoneName,
  onEnter,
}: {
  zoneName: string;
  onEnter: (teammate: { id: string; displayName: string } | null) => void;
}) {
  const toast = useToast();
  const mine = useApi<ReferralsMine>("/referrals/mine");
  const [copied, setCopied] = useState(false);
  const [selectedFriendId, setSelectedFriendId] = useState<string | null>(null);

  const link = useMemo(() => {
    if (typeof window === "undefined" || !mine.data?.code) return "";
    return `${window.location.origin}/register?ref=${mine.data.code}`;
  }, [mine.data?.code]);

  const friends = mine.data?.referrals ?? [];
  const selectedFriend = friends.find((f) => f.id === selectedFriendId) ?? null;

  const copyLink = async () => {
    if (!link) return;
    try {
      await navigator.clipboard.writeText(link);
      setCopied(true);
      void apiPost("/referrals/share-event", { action: "copied", source: `zone-${zoneName}` }).catch(() => undefined);
      toast.push("success", "邀請連結已複製，傳給好友吧！");
      window.setTimeout(() => setCopied(false), 2000);
    } catch {
      toast.push("error", "複製失敗，請手動選取連結複製。");
    }
  };

  const shareLink = async () => {
    if (!link) return;
    try {
      if (navigator.share) {
        await navigator.share({ title: `一起練${zoneName}`, text: `跟我一起進${zoneName}專區練聽力吧！`, url: link });
        void apiPost("/referrals/share-event", { action: "shared", source: `zone-${zoneName}` }).catch(() => undefined);
      } else {
        await copyLink();
      }
    } catch {
      /* 使用者取消分享 */
    }
  };

  return (
    <div className="mx-auto w-full max-w-2xl space-y-5 pb-8">
      <Card title={`進${zoneName}專區之前`} subtitle="找朋友一起練，互相看得到進度；也可以自己先進去。">
        {mine.loading && <Skeleton lines={5} />}
        {mine.error && <ErrorState message={mine.error} onRetry={mine.reload} />}
        {mine.data && (
          <div className="space-y-5">
            <div>
              <p className="text-xs font-semibold text-muted">你的邀請連結</p>
              <p className="mt-1 break-all text-sm font-semibold text-[var(--mint-teal-dark)]">{link}</p>
              <p className="mt-1 text-xs text-muted">
                邀請碼：<span className="font-mono font-bold tracking-widest">{mine.data.code}</span>
              </p>
              <div className="mt-3 flex flex-wrap gap-2">
                <Button size="sm" onClick={() => void copyLink()}>
                  {copied ? "已複製 ✓" : "複製連結"}
                </Button>
                <Button size="sm" variant="outline" onClick={() => void shareLink()}>
                  分享連結
                </Button>
              </div>
              <p className="mt-2 text-[11px] text-muted">好友透過連結註冊並開始使用後，你們兩個都有獎勵；獎勵要等好友真的開始使用才發放。</p>
            </div>

            <div>
              <p className="text-sm font-bold">透過你的連結加入的好友</p>
              {friends.length === 0 ? (
                <div className="mt-2">
                  <EmptyState title="還沒有好友透過連結加入" hint="先把上面的連結傳給同學或朋友，第一位加入後，這裡就可以選隊友一起進去。" />
                </div>
              ) : (
                <div className="mt-2 space-y-2" role="radiogroup" aria-label="選擇一起進去的好友">
                  {friends.map((friend) => {
                    const picked = selectedFriendId === friend.id;
                    return (
                      <button
                        key={friend.id}
                        type="button"
                        role="radio"
                        aria-checked={picked}
                        onClick={() => setSelectedFriendId(picked ? null : friend.id)}
                        className={`flex min-h-14 w-full flex-wrap items-center justify-between gap-2 rounded-xl border p-3 text-left transition ${
                          picked ? "border-[var(--mint-teal)]/70 bg-[var(--mint-teal)]/10" : "border-[var(--mint-line)] bg-[var(--mint-bg-soft)] hover:border-[var(--mint-teal)]/35"
                        }`}
                      >
                        <span className="min-w-0">
                          <span className="block truncate text-sm font-semibold">{friend.inviteeDisplayName}</span>
                          <span className="mt-0.5 block text-xs text-muted">
                            {friend.inviteeNovaId}・加入：{formatTaipeiDateTime(friend.createdAt)}
                          </span>
                        </span>
                        <Badge tone={friend.status === "rewarded" ? "green" : "gold"}>
                          {friend.status === "rewarded" ? "已加入" : "已加入・獎勵處理中"}
                        </Badge>
                      </button>
                    );
                  })}
                </div>
              )}
            </div>

            <div className="flex flex-wrap gap-2">
              <Button className="w-full sm:w-auto" onClick={() => onEnter(null)}>
                自己進去
              </Button>
              <Button
                className="w-full sm:w-auto"
                variant="outline"
                disabled={friends.length === 0}
                onClick={() => {
                  if (!selectedFriend) {
                    toast.push("info", "請先從上方選一位好友，再一起進去。");
                    return;
                  }
                  onEnter({ id: selectedFriend.inviteeId, displayName: selectedFriend.inviteeDisplayName });
                }}
              >
                跟朋友一起進去
              </Button>
            </div>
            {friends.length === 0 && (
              <p className="text-xs leading-5 text-muted">還沒有好友加入時，只能自己進去；分享連結給朋友，對方註冊後下次就能一起進來。</p>
            )}
            {friends.length > 0 && !selectedFriend && (
              <p className="text-xs leading-5 text-muted">要跟朋友一起進去，請先點選一位好友。隊友的進度只有在他允許分享時才會顯示。</p>
            )}
            {selectedFriend && (
              <p className="text-xs leading-5 text-muted">
                將和 {selectedFriend.inviteeDisplayName} 一起進去；進去後會顯示「隊友進度」面板（只有對方允許分享的部分）。
              </p>
            )}
          </div>
        )}
      </Card>
    </div>
  );
}
