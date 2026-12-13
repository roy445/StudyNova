"use client";

import { useState } from "react";
import Link from "next/link";
import { AvatarFrame } from "@/components/AvatarFrame";
import { Button, Card, EmptyState, Skeleton, useToast } from "@/components/ui";
import { UserAvatar } from "@/components/UserAvatar";
import { apiPost, errorMessage, useApi } from "@/lib/api";
import type { ShopState } from "@/server/routes/avatar-shop-routes";

type MeResponse = {
  user: { userId: string; displayName: string; avatarSeed: string } | null;
};

/**
 * 商店：頭像框 + 內建頭像。
 * - 每個頭像框卡片都用「你自己的頭像」即時預覽（點卡片不用買，先看效果）。
 * - 購買用 Nova 點數扣點（餘額不足會擋下）；已擁有的框改成「裝備」。
 * - 每週限定框（冠軍／亞軍／季軍）不在商店販售，只由每週一結算頒發。
 */
export default function ShopPage() {
  const shop = useApi<ShopState>("/shop");
  const me = useApi<MeResponse>("/auth/me");
  const toast = useToast();
  const [busyCode, setBusyCode] = useState<string | null>(null);

  const state = shop.data;
  const user = me.data?.user;
  const balance = state?.balance ?? 0;

  async function run(code: string, fn: () => Promise<unknown>, okMsg: string) {
    setBusyCode(code);
    try {
      await fn();
      toast.push("success", okMsg);
      await shop.reload();
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusyCode(null);
    }
  }

  const buy = (code: string, name: string, price: number) =>
    run(`buy:${code}`, () => apiPost(`/shop/frames/${code}/buy`), `已購買「${name}」，扣了 ${price} Nova`);
  const equip = (code: string, name: string) =>
    run(`equip:${code}`, () => apiPost(`/shop/frames/${code}/equip`), `已裝備「${name}」`);
  const unequip = () =>
    run("unequip", () => apiPost("/shop/frames/unequip"), "已卸下頭像框");
  const pickAvatar = (choice: string, label: string) =>
    run(`avatar:${choice}`, () => apiPost(`/shop/avatar/${choice}`), choice === "initial" ? "已換回名字首字頭像" : `已換成「${label}」頭像`);

  const shopFrames = state?.frames.filter((f) => f.source === "shop") ?? [];
  const exclusiveFrames = state?.frames.filter((f) => f.source === "weekly_top3") ?? [];
  const equipped = state?.equippedFrameCode ?? null;

  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-xl font-bold sm:text-2xl">🛍️ 商店</h1>
        <p className="text-xs text-muted sm:text-sm">用 Nova 點數買頭像框，裝在你的頭像外面。點卡片就能先看預覽，不用先買。</p>
      </header>

      {shop.loading && <Skeleton lines={6} />}
      {shop.error && (
        <Card title="商店暫時打不開">
          <p className="text-sm text-muted">{shop.error}</p>
          <div className="mt-3">
            <Button onClick={() => void shop.reload()}>再試一次</Button>
          </div>
        </Card>
      )}

      {!shop.loading && !shop.error && state && (
        <>
          {state.migrationMissing && (
            <Card title="⚠️ 商店還沒啟用">
              <p className="text-sm text-muted">
                頭像框的資料表還沒建立，請管理員先在 Neon 執行 drizzle/0191_avatar_frames_shop.sql。執行前可以先看目錄，但不能購買或裝備。
              </p>
            </Card>
          )}

          <Card title="💰 我的 Nova" subtitle="購買頭像框會直接從這裡扣點">
            <p className="text-2xl font-bold tabular-nums">
              {balance} <span className="text-sm font-normal text-muted">Nova</span>
            </p>
          </Card>

          <Card title="😊 我的頭像" subtitle="先選一個內建頭像（也可以到個人頁上傳自己的照片，照片優先顯示）">
            <div className="flex flex-wrap items-center gap-3">
              <UserAvatar
                userId={user?.userId}
                avatarSeed={user?.avatarSeed}
                displayName={user?.displayName}
                avatarChoice={state.avatarChoice}
                frameCode={equipped}
                size={72}
              />
              <div className="flex flex-wrap gap-2">
                <Button
                  size="sm"
                  variant={state.avatarChoice === "initial" ? "primary" : "outline"}
                  loading={busyCode === "avatar:initial"}
                  disabled={state.migrationMissing}
                  onClick={() => void pickAvatar("initial", "名字首字")}
                >
                  名字首字
                </Button>
                {state.builtinAvatars.map((a) => (
                  <Button
                    key={a.code}
                    size="sm"
                    variant={state.avatarChoice === a.code ? "primary" : "outline"}
                    loading={busyCode === `avatar:${a.code}`}
                    disabled={state.migrationMissing}
                    onClick={() => void pickAvatar(a.code, a.label)}
                    aria-label={`換成${a.label}頭像`}
                  >
                    <span aria-hidden="true">{a.emoji}</span> {a.label}
                  </Button>
                ))}
              </div>
            </div>
            <p className="mt-3 text-xs text-muted">
              <Link href="/profile" className="underline underline-offset-2">
                想用自己的照片當頭像？去個人頁上傳
              </Link>
            </p>
            {equipped && (
              <div className="mt-3">
                <Button size="sm" variant="outline" loading={busyCode === "unequip"} onClick={() => void unequip()}>
                  卸下頭像框
                </Button>
              </div>
            )}
          </Card>

          <Card title="🖼️ 頭像框" subtitle="每個框都用你的頭像即時預覽；買了之後點「裝備」就能戴上">
            {shopFrames.length === 0 ? (
              <EmptyState icon="🖼️" title="目前沒有頭像框" hint="請稍後再來看看。" />
            ) : (
              <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
                {shopFrames.map((frame) => {
                  const isEquipped = equipped === frame.code;
                  return (
                    <div key={frame.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] bg-white p-3 text-center">
                      <AvatarFrame frameCode={frame.code} size={72}>
                        <UserAvatar
                          userId={user?.userId}
                          avatarSeed={user?.avatarSeed}
                          displayName={user?.displayName}
                          avatarChoice={state.avatarChoice}
                          size={72}
                        />
                      </AvatarFrame>
                      <div>
                        <p className="text-sm font-bold">{frame.name}</p>
                        <p className="mt-0.5 text-xs text-muted">{frame.description}</p>
                        <p className="mt-1">
                          <span className="rounded-full bg-[var(--mint-teal-soft)] px-2 py-0.5 text-[11px] font-bold text-[var(--mint-teal-dark)]">
                            {frame.kind === "animated" ? "動態" : "靜態"}
                          </span>
                        </p>
                      </div>
                      <div className="mt-auto w-full">
                        {isEquipped ? (
                          <Button size="sm" variant="outline" className="w-full" disabled>
                            ✓ 已裝備
                          </Button>
                        ) : frame.owned ? (
                          <Button
                            size="sm"
                            className="w-full"
                            loading={busyCode === `equip:${frame.code}`}
                            disabled={state.migrationMissing}
                            onClick={() => void equip(frame.code, frame.name)}
                          >
                            裝備
                          </Button>
                        ) : (
                          <Button
                            size="sm"
                            className="w-full"
                            loading={busyCode === `buy:${frame.code}`}
                            disabled={state.migrationMissing || balance < frame.priceNova}
                            onClick={() => void buy(frame.code, frame.name, frame.priceNova)}
                          >
                            {balance < frame.priceNova ? `Nova 不足（${frame.priceNova}）` : `購買・${frame.priceNova} Nova`}
                          </Button>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </Card>

          <Card title="🏆 每週限定（前 3 名專屬）" subtitle="不在商店販售。每週一 00:05 結算上週的限時段考，前 3 名才能拿到">
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
              {exclusiveFrames.map((frame) => {
                const isEquipped = equipped === frame.code;
                return (
                  <div key={frame.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] bg-white p-3 text-center">
                    <AvatarFrame frameCode={frame.code} size={72}>
                      <UserAvatar
                        userId={user?.userId}
                        avatarSeed={user?.avatarSeed}
                        displayName={user?.displayName}
                        avatarChoice={state.avatarChoice}
                        size={72}
                      />
                    </AvatarFrame>
                    <div>
                      <p className="text-sm font-bold">
                        {frame.name}
                        {frame.rank === 1 ? " 🥇" : frame.rank === 2 ? " 🥈" : " 🥉"}
                      </p>
                      <p className="mt-0.5 text-xs text-muted">{frame.description}</p>
                      <p className="mt-1">
                        <span className="rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-bold text-amber-800">每週第 {frame.rank} 名專屬</span>
                      </p>
                    </div>
                    <div className="mt-auto w-full">
                      {frame.owned ? (
                        isEquipped ? (
                          <Button size="sm" variant="outline" className="w-full" disabled>
                            ✓ 已裝備
                          </Button>
                        ) : (
                          <Button
                            size="sm"
                            className="w-full"
                            loading={busyCode === `equip:${frame.code}`}
                            disabled={state.migrationMissing}
                            onClick={() => void equip(frame.code, frame.name)}
                          >
                            裝備
                          </Button>
                        )
                      ) : (
                        <Button size="sm" variant="outline" className="w-full" disabled>
                          非賣品
                        </Button>
                      )}
                    </div>
                  </div>
                );
              })}
            </div>
            <p className="mt-3 text-xs text-muted">
              想拿到嗎？去 <Link href="/leaderboard" className="underline underline-offset-2">排行榜</Link> 看看本週排名，多刷幾張限時段考往上衝。
            </p>
          </Card>
        </>
      )}

      <p className="text-center text-xs text-muted">
        <Link href="/dashboard" className="underline underline-offset-2">
          回儀表板
        </Link>
      </p>
    </div>
  );
}
