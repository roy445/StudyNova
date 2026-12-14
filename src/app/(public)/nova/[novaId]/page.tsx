"use client";

import { useParams } from "next/navigation";
import { NoviAvatar } from "@/components/brand";
import { UserAvatar } from "@/components/UserAvatar";
import { CosmeticName, TitleBadge } from "@/components/CosmeticName";
import { Badge, Button, Card, ErrorState, Skeleton, useToast } from "@/components/ui";
import { errorMessage, shareContent, useApi } from "@/lib/api";

type PublicNovi = {
  profile: {
    userId: string;
    novaId: string;
    displayName: string;
    avatarSeed: string;
    avatarChoice: string;
    equippedFrameCode: string | null;
    equippedTitleCode?: string | null;
    equippedNameStyleCode?: string | null;
    bio: string | null;
    skin: string;
    core: string;
    effect: string;
    float: string;
    title: string;
    badge: string;
    isPro: boolean;
    inventory: Array<{ code: string; name: string; category: string }>;
  };
};

export default function PublicNoviPage() {
  const params = useParams<{ novaId: string }>();
  const toast = useToast();
  const novaId = String(params.novaId ?? "").toUpperCase();
  const profile = useApi<PublicNovi>(`/users/${encodeURIComponent(novaId)}/public`);
  const data = profile.data?.profile;

  async function share() {
    if (!data) return;
    try {
      const result = await shareContent({ title: `${data.displayName} 的 StudyNova NOVA`, text: `來看看 ${data.displayName} 的 Novi！`, url: window.location.href });
      toast.push("success", result === "copied" ? "已複製展示頁連結" : "已開啟分享");
    } catch (err) {
      toast.push("error", errorMessage(err));
    }
  }

  return (
    <main className="mx-auto min-h-screen max-w-4xl px-4 py-8 sm:px-6">
      {profile.loading && <Card><Skeleton lines={6} /></Card>}
      {profile.error && <ErrorState message={profile.error} onRetry={profile.reload} />}
      {data && (
        <div className="space-y-4">
          <Card className="overflow-hidden !p-0">
            <div className="relative flex flex-col items-center gap-4 bg-[var(--mint-sky-soft)] p-6 text-center sm:flex-row sm:text-left">
              <div className="flex items-end gap-3">
                <UserAvatar userId={data.userId} avatarSeed={data.avatarSeed} displayName={data.displayName} avatarChoice={data.avatarChoice} frameCode={data.equippedFrameCode} size={72} className="ring-2 ring-[var(--mint-line)]" />
                <div className="rounded-3xl border border-[var(--mint-line)] bg-[var(--mint-surface-2)] px-4 pt-2 shadow-[0_2px_0_var(--mint-line)]">
                  <NoviAvatar size={112} float={data.float} state="happy" />
                </div>
              </div>
              <div className="min-w-0 flex-1">
                <div className="flex flex-wrap items-center justify-center gap-2 sm:justify-start">
                  <h1 className="flex flex-wrap items-center gap-2 text-2xl font-extrabold"><CosmeticName name={data.displayName} nameStyleCode={data.equippedNameStyleCode} className={!data.equippedNameStyleCode && data.isPro ? "pro-name" : ""} /><TitleBadge titleCode={data.equippedTitleCode} className="max-w-[10rem]" /></h1>
                  {data.isPro && <Badge tone="gold">Nova Pro</Badge>}
                  {data.title && <Badge tone="violet">{data.title}</Badge>}
                  {data.badge && <Badge tone="cyan">{data.badge}</Badge>}
                </div>
                <p className="mt-1 tracking-[0.2em] text-[var(--mint-teal-dark)]">{data.novaId}</p>
                {data.bio && <p className="mt-3 max-w-xl text-sm text-muted">{data.bio}</p>}
                <div className="mt-4 flex flex-wrap justify-center gap-2 sm:justify-start">
                  <Button size="sm" onClick={share}>分享這張 NOVA 卡</Button>
                  <Button size="sm" variant="ghost" onClick={() => navigator.clipboard.writeText(data.novaId).then(() => toast.push("success", "已複製 NOVA ID"))}>複製 ID</Button>
                </div>
              </div>
            </div>
          </Card>
          <div className="grid gap-4 lg:grid-cols-2">
            <Card title="✦ 裝備展示" subtitle="這是對方目前公開展示的 Novi 外觀與效果。">
              <div className="grid grid-cols-2 gap-2 text-xs">
                {[['外觀', data.skin], ['核心', data.core], ['特效', data.effect], ['漂浮', data.float]].map(([label, value]) => <div key={label} className="glass-soft p-3"><p className="text-muted">{label}</p><p className="mt-1 font-semibold text-[var(--mint-ink)]">{value === "none" ? "預設" : value}</p></div>)}
              </div>
            </Card>
            <Card title="▧ 收藏櫃" subtitle={`已解鎖 ${data.inventory.length} 件 Novi 商品，繼續努力也能打造自己的風格。`}>
              <div className="flex flex-wrap gap-2">{data.inventory.map((item) => <Badge key={item.code} tone={item.category === "skin" ? "violet" : item.category === "effect" ? "cyan" : "gold"}>{item.name}</Badge>)}</div>
              {!data.inventory.length && <p className="text-sm text-muted">目前還沒有公開收藏品。</p>}
            </Card>
          </div>
        </div>
      )}
    </main>
  );
}
