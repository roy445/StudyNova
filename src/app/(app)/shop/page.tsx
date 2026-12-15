"use client";

import { useRef, useState } from "react";
import Link from "next/link";
import { AvatarFrame } from "@/components/AvatarFrame";
import { CosmeticName, TitleBadge } from "@/components/CosmeticName";
import { Button, Card, EmptyState, Skeleton, useToast } from "@/components/ui";
import { UserAvatar } from "@/components/UserAvatar";
import { apiDelete, apiPost, errorMessage, useApi } from "@/lib/api";
import { prepareAvatarImage, verifyAvatarImageLoads } from "@/lib/avatar-upload";
import { confirmNovaSpend } from "@/components/NovaCostNotice";
import { PRO_RIGHTS } from "@/lib/pro-rights";
import type { ShopCosmeticView, ShopState } from "@/server/routes/avatar-shop-routes";

type MeResponse = {
  user: { userId: string; displayName: string; avatarSeed: string } | null;
};

/**
 * 商店：自己上傳頭像 + 精緻頭像框 + 稱號 + 名稱流動樣式。
 * Wei 2026-12-14：頭像不提供可選圖案，自己上傳就好；沒有上傳時
 * 顯示預設機器人。框／稱號／名稱樣式都用自己的頭像與名字即時預覽。
 */
type BundleView = { code: string; name: string; description: string; includesPro: boolean; available: boolean; reason: string | null; plan: { id: string; days: number; priceNova: number } | null; items: Array<{ kind: string; code: string; name: string; priceNova: number; owned: boolean }>; priceNova: number | null };
type CouponView = { id: string; monthKey: string; grade: number; rank: number; novaAmount: number; status: string; redeemedChoice: string | null; bundleCode: string | null; expiresAt: string };
type CouponsResponse = { migrationMissing: boolean; coupons: CouponView[]; decorBundles: Array<{ code: string; name: string }> };
type BundlesResponse = { enabled: boolean; reason: string | null; bundles: BundleView[] };

/**
 * 禮包組合預覽舞台（Wei 2026-12-15「禮包一樣要可以預覽，高級感」）：
 * 每包用自己的頭像同時套上該包的頭像框＋名稱樣式＋稱號，一眼看完整組合。
 * 深色舞台＋金箔細邊＋柔光底座做高級感，配色仍守網站薄荷／深綠／金；
 * 頭像在 AvatarFrame 內縮至 72% 且裝飾遮罩挖空中心，框不蓋原頭像。
 */
const BUNDLE_STAGE: Record<string, { stage: string; glow: string; foil: string; label: string }> = {
  "mint-starter": { stage: "linear-gradient(160deg,#0B3D36 0%,#0a5c4d 55%,#0e9f8a 130%)", glow: "rgba(94,234,212,.55)", foil: "#f3d27a", label: "MINT STARTER" },
  "exam-boost": { stage: "linear-gradient(160deg,#3a2403 0%,#7c4a03 55%,#d97706 130%)", glow: "rgba(250,204,21,.5)", foil: "#fde68a", label: "EXAM BOOST" },
  "sakura-decor": { stage: "linear-gradient(160deg,#3d0a24 0%,#831843 55%,#db2777 130%)", glow: "rgba(249,168,212,.55)", foil: "#fbcfe8", label: "SAKURA SET" },
  "ocean-decor": { stage: "linear-gradient(160deg,#06283d 0%,#075985 55%,#0284c7 130%)", glow: "rgba(125,211,252,.55)", foil: "#bae6fd", label: "OCEAN SET" },
  "galaxy-flagship": { stage: "linear-gradient(160deg,#171233 0%,#4c1d95 55%,#7c3aed 130%)", glow: "rgba(196,181,253,.6)", foil: "#f3d27a", label: "GALAXY FLAGSHIP" },
};
const BUNDLE_STAGE_FALLBACK = { stage: "linear-gradient(160deg,#0B3D36,#0e9f8a)", glow: "rgba(94,234,212,.5)", foil: "#f3d27a", label: "STUDYNOVA SET" };

export default function ShopPage() {
  const shop = useApi<ShopState>("/shop");
  const bundles = useApi<BundlesResponse>("/shop/bundles");
  const coupons = useApi<CouponsResponse>("/shop/leaderboard-coupons");
  const [bundleObtained, setBundleObtained] = useState<string | null>(null);
  const me = useApi<MeResponse>("/auth/me");
  const toast = useToast();
  const [busyCode, setBusyCode] = useState<string | null>(null);
  const [avatarBusy, setAvatarBusy] = useState(false);
  const [avatarSeedOverride, setAvatarSeedOverride] = useState<string | null>(null);
  const [avatarLoadError, setAvatarLoadError] = useState<string | null>(null);
  const avatarInput = useRef<HTMLInputElement>(null);

  const state = shop.data;
  const user = me.data?.user;
  const balance = state?.balance ?? 0;
  const effectiveAvatarSeed = avatarSeedOverride ?? user?.avatarSeed;
  const hasUpload = Boolean(effectiveAvatarSeed?.startsWith("upload:"));

  async function run(code: string, fn: () => Promise<unknown>, okMsg: string) {
    setBusyCode(code);
    try {
      await fn();
      toast.push("success", okMsg);
      await Promise.all([shop.reload(), bundles.reload(), coupons.reload()]);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusyCode(null);
    }
  }

  async function uploadAvatar(file: File) {
    setAvatarBusy(true);
    try {
      const prepared = await prepareAvatarImage(file);
      const form = new FormData();
      form.append("file", prepared.blob, prepared.filename);
      const res = await apiPost<{ avatarSeed: string; avatarUrl?: string }>("/account/avatar", form);
      setAvatarSeedOverride(res.avatarSeed);
      setAvatarLoadError(null);
      if (res.avatarUrl) await verifyAvatarImageLoads(res.avatarUrl);
      await Promise.all([me.reload(), shop.reload()]);
      toast.push("success", "個人頭像已更新；其他 StudyNova 使用者也能看到。");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setAvatarBusy(false);
    }
  }

  async function removeAvatar() {
    setAvatarBusy(true);
    try {
      await apiDelete("/account/avatar");
      setAvatarSeedOverride("nova");
      setAvatarLoadError(null);
      await Promise.all([me.reload(), shop.reload()]);
      toast.push("success", "已移除自訂頭像，會顯示預設機器人");
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setAvatarBusy(false);
    }
  }

  const buyFrame = (code: string, name: string, price: number) =>
    run(`buy:${code}`, () => apiPost(`/shop/frames/${code}/buy`), `已購買「${name}」，扣了 ${price} Nova`);
  const equipFrame = (code: string, name: string) =>
    run(`equip:${code}`, () => apiPost(`/shop/frames/${code}/equip`), `已裝備「${name}」`);
  const unequipFrame = () => run("unequip", () => apiPost("/shop/frames/unequip"), "已取消裝備頭像框");
  const buyCosmetic = (item: ShopCosmeticView) =>
    run(`buy:${item.kind}:${item.code}`, () => apiPost(`/shop/cosmetics/${item.kind}/${item.code}/buy`), `已購買「${item.name}」，扣了 ${item.priceNova} Nova`);
  const equipCosmetic = (item: ShopCosmeticView) =>
    run(`equip:${item.kind}:${item.code}`, () => apiPost(`/shop/cosmetics/${item.kind}/${item.code}/equip`), `已裝備「${item.name}」`);
  const unequipCosmetic = (kind: "title" | "name_style") =>
    run(`unequip:${kind}`, () => apiPost(`/shop/cosmetics/${kind}/unequip`), kind === "title" ? "已取消裝備稱號" : "已取消裝備名稱樣式");

  const buyBundle = async (bundle: BundleView) => {
    if (bundle.priceNova == null || !bundle.available) return;
    if (!confirmNovaSpend(`購買禮包「${bundle.name}」`, bundle.priceNova, balance)) return;
    setBusyCode(`bundle:${bundle.code}`);
    try {
      const res = await apiPost<{ days: number; priceNova: number; balance: number; includesPro: boolean }>(`/shop/bundles/${bundle.code}/buy`, { requestId: crypto.randomUUID() });
      setBundleObtained(res.includesPro ? bundle.name : null);
      toast.push("success", res.includesPro ? `已購買「${bundle.name}」，Nova Pro ${res.days} 天已生效` : `已購買「${bundle.name}」，頭像框、稱號與名稱樣式已加入，可在下方裝備`);
      await Promise.all([shop.reload(), bundles.reload(), me.reload()]);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusyCode(null);
    }
  };

  const redeemCoupon = async (coupon: CouponView, choice: "nova" | "bundle", bundleCode?: string) => {
    setBusyCode(`coupon:${coupon.id}:${choice}:${bundleCode ?? ""}`);
    try {
      const res = await apiPost<{ choice: string; novaAmount: number; bundleName: string | null }>(`/shop/leaderboard-coupons/${coupon.id}/redeem`, { choice, bundleCode });
      toast.push("success", res.choice === "nova" ? `專屬券已兌換 ${res.novaAmount} Nova` : `專屬券已兌換「${res.bundleName}」，可在下方裝備`);
      await Promise.all([shop.reload(), bundles.reload(), coupons.reload(), me.reload()]);
    } catch (err) {
      toast.push("error", errorMessage(err));
    } finally {
      setBusyCode(null);
    }
  };

  const shopFrames = state?.frames.filter((f) => f.source === "shop") ?? [];
  const exclusiveFrames = state?.frames.filter((f) => f.source === "weekly_top3") ?? [];
  const chestFrames = state?.frames.filter((f) => f.source === "chest") ?? [];
  const equipped = state?.equippedFrameCode ?? null;

  // 按鈕三種狀態一眼分清（Wei 2026-12-15）：
  // 未擁有＝金色「購買・N Nova」（要花點）；已擁有＝薄荷綠「已擁有・裝備」；
  // 已裝備＝珊瑚色「✓ 已裝備・取消裝備」（點下去直接取消，不用去別區找）。
  const cosmeticButton = (item: ShopCosmeticView) => {
    if (item.equipped) {
      return (
        <Button size="sm" variant="coral" className="w-full" loading={busyCode === `unequip:${item.kind}`} onClick={() => void unequipCosmetic(item.kind)}>
          ✓ 已裝備・取消裝備
        </Button>
      );
    }
    if (item.owned) {
      return (
        <Button size="sm" variant="primary" className="w-full" loading={busyCode === `equip:${item.kind}:${item.code}`} disabled={state?.cosmeticsMigrationMissing} onClick={() => void equipCosmetic(item)}>
          已擁有・裝備
        </Button>
      );
    }
    return (
      <Button
        size="sm"
        variant="gold"
        className="w-full"
        loading={busyCode === `buy:${item.kind}:${item.code}`}
        disabled={state?.cosmeticsMigrationMissing || balance < item.priceNova}
        onClick={() => void buyCosmetic(item)}
      >
        {balance < item.priceNova ? `Nova 不足（${item.priceNova}）` : `購買・${item.priceNova} Nova`}
      </Button>
    );
  };

  // 頭像框按鈕同三種狀態：未擁有＝金色購買、已擁有＝薄荷綠裝備、
  // 已裝備＝珊瑚色取消裝備。商店框／寶箱框／每月限定框共用，
  // 已裝備不再是 disabled「✓ 已裝備」讓學生找不到取消入口。
  const frameButton = (frame: (typeof shopFrames)[number], notOwnedLabel?: string) => {
    if (equipped === frame.code) {
      return (
        <Button size="sm" variant="coral" className="w-full" loading={busyCode === "unequip"} onClick={() => void unequipFrame()}>
          ✓ 已裝備・取消裝備
        </Button>
      );
    }
    if (frame.owned) {
      return (
        <Button size="sm" variant="primary" className="w-full" loading={busyCode === `equip:${frame.code}`} disabled={state?.migrationMissing} onClick={() => void equipFrame(frame.code, frame.name)}>
          已擁有・裝備
        </Button>
      );
    }
    if (notOwnedLabel) return <Button size="sm" variant="outline" className="w-full" disabled>{notOwnedLabel}</Button>;
    return (
      <Button size="sm" variant="gold" className="w-full" loading={busyCode === `buy:${frame.code}`} disabled={state?.migrationMissing || balance < frame.priceNova} onClick={() => void buyFrame(frame.code, frame.name, frame.priceNova)}>
        {balance < frame.priceNova ? `Nova 不足（${frame.priceNova}）` : `購買・${frame.priceNova} Nova`}
      </Button>
    );
  };

  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-xl font-bold sm:text-2xl">🛍️ 商店</h1>
        <p className="text-xs text-muted sm:text-sm">上傳自己的頭像，再用 Nova 點數買精緻頭像框、稱號與名稱流動樣式。稱號與名稱樣式會顯示在排行榜上。</p>
      </header>

      {shop.loading && <Skeleton lines={6} />}
      {shop.error && (
        <Card title="商店暫時打不開">
          <p className="text-sm text-muted">{shop.error}</p>
          <div className="mt-3"><Button onClick={() => void shop.reload()}>再試一次</Button></div>
        </Card>
      )}

      {!shop.loading && !shop.error && state && (
        <>
          {state.migrationMissing && (
            <Card title="⚠️ 頭像框還沒啟用">
              <p className="text-sm text-muted">頭像框的資料表還沒建立，請管理員先在 Neon 執行 drizzle/0191_avatar_frames_shop.sql。執行前可以先看目錄，但不能購買或裝備。</p>
            </Card>
          )}
          {state.cosmeticsMigrationMissing && (
            <Card title="⚠️ 稱號與名稱樣式還沒啟用">
              <p className="text-sm text-muted">請管理員先在 Neon 執行 drizzle/0205_titles_name_styles.sql。執行前可以先看目錄，但不能購買或裝備；排行榜照常運作。</p>
            </Card>
          )}

          <Card title="💰 我的 Nova" subtitle="購買頭像框、稱號與名稱樣式會直接從這裡扣點">
            <p className="text-2xl font-bold tabular-nums">{balance} <span className="text-sm font-normal text-muted">Nova</span></p>
          </Card>

          <Card title="🎁 組合禮包" subtitle="頭像框＋稱號＋名稱樣式一次組合；有含 PRO 的，也有純裝飾包。價格是既有價格加總，已擁有的裝飾不重複收費">
            {bundleObtained && (
              <div className="mb-4 rounded-2xl border border-amber-300 bg-amber-50 p-4" role="status">
                <p className="font-black text-amber-900">「{bundleObtained}」購買完成，你已取得 Nova Pro</p>
                <p className="mt-1 text-sm text-amber-800">你現在得到了這些權利：</p>
                <ul className="mt-2 grid gap-1 text-sm text-amber-900 sm:grid-cols-2">{PRO_RIGHTS.map((r) => <li key={r.title}>✓ {r.title}</li>)}</ul>
                <Link href="/profile?tab=pro&obtained=1" className="mt-3 inline-block text-sm font-bold underline underline-offset-2">查看我的 PRO 權限</Link>
              </div>
            )}
            {bundles.loading && <Skeleton lines={4} />}
            {bundles.data && !bundles.data.enabled && <p className="rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-800">{bundles.data.reason ?? "禮包目前暫停販售。"}</p>}
            <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
              {(bundles.data?.bundles ?? []).map((bundle) => {
                const theme = BUNDLE_STAGE[bundle.code] ?? BUNDLE_STAGE_FALLBACK;
                const frameItem = bundle.items.find((i) => i.kind === "frame");
                const titleItem = bundle.items.find((i) => i.kind === "title");
                const styleItem = bundle.items.find((i) => i.kind === "name_style");
                return (
                <article key={bundle.code} className="flex flex-col overflow-hidden rounded-[1.4rem] border border-black/5 bg-white shadow-[0_18px_40px_-18px_rgba(11,61,54,.45)]">
                  {/* 組合預覽舞台：自己的頭像＋這包的框／名稱樣式／稱號同時呈現 */}
                  <div className="relative overflow-hidden px-4 pb-5 pt-4 text-center" style={{ background: theme.stage }}>
                    <div aria-hidden="true" className="pointer-events-none absolute inset-0" style={{ background: `radial-gradient(ellipse 70% 55% at 50% 38%, ${theme.glow} 0%, transparent 70%)` }} />
                    <div aria-hidden="true" className="bundle-stage-sheen pointer-events-none absolute inset-y-0 w-1/3 bg-gradient-to-r from-transparent via-white/15 to-transparent" />
                    <div aria-hidden="true" className="pointer-events-none absolute inset-2 rounded-[1.1rem] border border-white/20" />
                    <div className="relative flex items-center justify-between text-[10px] font-black tracking-[0.22em] text-white/70">
                      <span>{theme.label}</span>
                      <span className="rounded-full border px-2 py-0.5 tracking-normal" style={{ borderColor: theme.foil, color: theme.foil }}>
                        {bundle.includesPro ? `含 PRO${bundle.plan ? ` ${bundle.plan.days} 天` : ""}` : "純裝飾・不含 PRO"}
                      </span>
                    </div>
                    <div className="relative mt-2 grid place-items-center">
                      <div aria-hidden="true" className="absolute bottom-1 h-4 w-28 rounded-[50%] bg-black/35 blur-[6px]" />
                      <AvatarFrame frameCode={frameItem?.code} size={112}>
                        <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} size={112} />
                      </AvatarFrame>
                    </div>
                    <p className="relative mx-auto mt-2 flex w-fit max-w-full flex-wrap items-center justify-center gap-x-2 gap-y-1 rounded-full bg-white/90 px-3 py-1 shadow-[0_6px_18px_rgba(0,0,0,.28)] backdrop-blur">
                      <CosmeticName name={user?.displayName ?? "StudyNova 同學"} nameStyleCode={styleItem?.code} className="max-w-full truncate text-lg font-black " />
                      <TitleBadge titleCode={titleItem?.code} className="max-w-[10rem]" />
                    </p>
                    <p className="relative mt-1 text-[11px] font-bold text-white/75">用你的頭像與名字預覽・框不會蓋住頭像</p>
                  </div>
                  <div className="flex flex-1 flex-col p-4">
                    <p className="text-base font-black">{bundle.name}</p>
                    <p className="mt-1 text-xs leading-5 text-muted">{bundle.description}</p>
                    <ul className="mt-3 space-y-1.5 text-sm">
                      {bundle.includesPro
                        ? <li className="flex justify-between gap-2"><span>✓ Nova Pro {bundle.plan ? `${bundle.plan.days} 天` : "方案暫停"}</span>{bundle.plan && <span className="tabular-nums text-muted">{bundle.plan.priceNova} Nova</span>}</li>
                        : <li>✓ 純裝飾組合，不含 PRO</li>}
                      {bundle.items.map((item) => (
                        <li key={`${item.kind}:${item.code}`} className="flex justify-between gap-2">
                          <span>✓ <span className="text-muted">{item.kind === "frame" ? "頭像框" : item.kind === "title" ? "稱號" : "名稱樣式"}・</span>{item.name}</span>
                          <span className="shrink-0 tabular-nums text-muted">{item.owned ? "已擁有・不收費" : `${item.priceNova} Nova`}</span>
                        </li>
                      ))}
                    </ul>
                    <div className="mt-auto pt-4">
                      {bundle.priceNova != null && bundle.available && (
                        <p className="mb-2 text-right text-sm text-muted">合計 <span className="text-xl font-black tabular-nums text-[var(--mint-teal-dark)]">{bundle.priceNova}</span> Nova</p>
                      )}
                      <Button className="w-full" variant="gold" loading={busyCode === `bundle:${bundle.code}`} disabled={!bundle.available || bundle.priceNova == null || balance < bundle.priceNova} onClick={() => void buyBundle(bundle)}>
                        {!bundle.available ? (bundle.reason ?? "暫停販售") : bundle.priceNova == null ? "暫停販售" : balance < bundle.priceNova ? `Nova 不足（${bundle.priceNova}）` : `購買禮包・${bundle.priceNova} Nova`}
                      </Button>
                    </div>
                  </div>
                </article>
                );
              })}
            </div>
          </Card>

          {(coupons.data?.coupons.length ?? 0) > 0 && (
            <Card title="🎟️ 排行榜前 5 名專屬券" subtitle="每月每年級前 5 名各一張，二選一：領 Nova 點數，或兌換任一純裝飾禮包（頭像框＋稱號＋名稱樣式）。券不能購買，領到的 Nova 不計排行榜積分">
              <div className="grid gap-3 md:grid-cols-2">
                {coupons.data!.coupons.map((coupon) => (
                  <div key={coupon.id} className="rounded-2xl border border-amber-300 bg-amber-50 p-4">
                    <p className="font-black">{coupon.monthKey} 高{["", "一", "二", "三"][coupon.grade] ?? coupon.grade}第 {coupon.rank} 名專屬券</p>
                    <p className="mt-1 text-xs text-muted">
                      {coupon.status === "available" ? `可兌換 ${coupon.novaAmount} Nova 或純裝飾禮包・${new Date(coupon.expiresAt).toLocaleDateString("zh-TW")} 前有效`
                        : coupon.status === "expired" ? "已過期"
                        : coupon.redeemedChoice === "nova" ? `已兌換 ${coupon.novaAmount} Nova` : "已兌換裝飾禮包"}
                    </p>
                    {coupon.status === "available" && (
                      <div className="mt-3 flex flex-wrap gap-2">
                        <Button size="sm" variant="gold" loading={busyCode === `coupon:${coupon.id}:nova:`} onClick={() => void redeemCoupon(coupon, "nova")}>領 {coupon.novaAmount} Nova</Button>
                        {coupons.data!.decorBundles.map((b) => (
                          <Button key={b.code} size="sm" variant="outline" loading={busyCode === `coupon:${coupon.id}:bundle:${b.code}`} onClick={() => void redeemCoupon(coupon, "bundle", b.code)}>換{b.name}</Button>
                        ))}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </Card>
          )}

          <Card title="😊 我的頭像" subtitle="自己上傳就好；沒有上傳時會顯示預設機器人">
            <div className="flex flex-wrap items-center gap-4">
              <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} frameCode={equipped} size={84} onImageError={() => setAvatarLoadError("你上傳的頭像圖片載入失敗，所以暫時顯示預設機器人。請重新整理；若還是失敗，請重新上傳一次。")} />
              <div className="min-w-0 flex-1">
                <p className="flex flex-wrap items-center gap-2 font-bold">
                  <CosmeticName name={user?.displayName ?? "同學"} nameStyleCode={state.equippedNameStyleCode} className="max-w-full truncate" />
                  <TitleBadge titleCode={state.equippedTitleCode} className="max-w-[10rem]" />
                </p>
                <p className="mt-1 text-xs text-muted">{hasUpload ? "目前使用你上傳的頭像。" : "目前是預設機器人，上傳自己的照片就會換成你的頭像。"}</p>
                {avatarLoadError && <p role="alert" className="mt-2 rounded-xl bg-red-50 px-3 py-2 text-xs font-bold text-red-700">{avatarLoadError}</p>}
                <div className="mt-3 flex flex-wrap gap-2">
                  <Button size="sm" loading={avatarBusy} onClick={() => avatarInput.current?.click()}>上傳／更換頭像</Button>
                  {hasUpload && <Button size="sm" variant="outline" disabled={avatarBusy} onClick={() => void removeAvatar()}>移除，換回預設機器人</Button>}
                  {equipped && <Button size="sm" variant="coral" loading={busyCode === "unequip"} onClick={() => void unequipFrame()}>取消裝備頭像框</Button>}
                  {state.equippedTitleCode && <Button size="sm" variant="coral" loading={busyCode === "unequip:title"} onClick={() => void unequipCosmetic("title")}>取消裝備稱號</Button>}
                  {state.equippedNameStyleCode && <Button size="sm" variant="coral" loading={busyCode === "unequip:name_style"} onClick={() => void unequipCosmetic("name_style")}>取消裝備名稱樣式</Button>}
                </div>
                <input ref={avatarInput} type="file" accept="image/jpeg,image/png,image/webp" aria-label="選擇個人頭像圖片" className="sr-only" onChange={(event) => { const file = event.target.files?.[0]; event.target.value = ""; if (file) void uploadAvatar(file); }} />
                <p className="mt-2 text-xs text-muted">免費版每天最多更換 2 次頭像；Nova Pro 不限次數。也可以到<Link href="/profile" className="underline underline-offset-2">個人設定</Link>管理。</p>
              </div>
            </div>
          </Card>

          <Card title="🖼️ 精緻頭像框" subtitle="低價是精緻靜態金屬環，260 Nova 起才有豪華動態；每個框都用你的頭像即時預覽">
            {shopFrames.length === 0 ? (
              <EmptyState icon="🖼️" title="目前沒有頭像框" hint="請稍後再來看看。" />
            ) : (
              <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
                {shopFrames.map((frame) => {
                  return (
                    <div key={frame.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] bg-white p-3 text-center">
                      <AvatarFrame frameCode={frame.code} size={84}>
                        <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} size={84} />
                      </AvatarFrame>
                      <div>
                        <p className="text-sm font-bold">{frame.name}</p>
                        <p className="mt-0.5 text-xs text-muted">{frame.description}</p>
                        <p className="mt-1"><span className="rounded-full bg-[var(--mint-teal-soft)] px-2 py-0.5 text-[11px] font-bold text-[var(--mint-teal-dark)]">{frame.animationLabel}{frame.kind === "animated" ? "・會動" : ""}</span></p>
                      </div>
                      <div className="mt-auto w-full">{frameButton(frame)}</div>
                    </div>
                  );
                })}
              </div>
            )}
          </Card>

          <Card title="🏷️ 稱號" subtitle="裝備後會顯示在排行榜你的名字旁邊，一次裝一個">
            {state.equippedTitleCode && (
              <div className="mb-3"><Button size="sm" variant="coral" loading={busyCode === "unequip:title"} onClick={() => void unequipCosmetic("title")}>取消裝備稱號</Button></div>
            )}
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
              {state.titles.map((item) => (
                <div key={item.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] bg-white p-3 text-center">
                  <div className="flex min-h-16 flex-col items-center justify-center gap-1.5">
                    <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} frameCode={equipped} size={44} />
                    <TitleBadge titleCode={item.code} className="max-w-full" />
                  </div>
                  <div>
                    <p className="text-sm font-bold">{item.name}</p>
                    <p className="mt-0.5 text-xs text-muted">{item.description}</p>
                  </div>
                  <div className="mt-auto w-full">{cosmeticButton(item)}</div>
                </div>
              ))}
            </div>
          </Card>

          <Card title="✨ 名稱流動樣式" subtitle="裝備後你的名字會流動變色，排行榜、個人頁與導覽列都看得到">
            {state.equippedNameStyleCode && (
              <div className="mb-3"><Button size="sm" variant="coral" loading={busyCode === "unequip:name_style"} onClick={() => void unequipCosmetic("name_style")}>取消裝備名稱樣式</Button></div>
            )}
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
              {state.nameStyles.map((item) => (
                <div key={item.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] bg-white p-3 text-center">
                  <div className="flex min-h-16 max-w-full items-center justify-center px-1">
                    <CosmeticName name={user?.displayName ?? "StudyNova 同學"} nameStyleCode={item.code} className="max-w-full truncate text-lg font-black" />
                  </div>
                  <div>
                    <p className="text-sm font-bold">{item.name}</p>
                    <p className="mt-0.5 text-xs text-muted">{item.description}</p>
                  </div>
                  <div className="mt-auto w-full">{cosmeticButton(item)}</div>
                </div>
              ))}
            </div>
          </Card>

          <Card title="🎁 寶箱專屬" subtitle="不在商店販售。終身累計積分開寶箱取得，內容固定、每箱一次">
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
              {chestFrames.map((frame) => (
                <div key={frame.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] p-3 text-center">
                  <AvatarFrame frameCode={frame.code} size={92}>
                    <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} size={92} />
                  </AvatarFrame>
                  <div><p className="text-sm font-bold">{frame.name}</p><p className="mt-0.5 text-xs text-muted">{frame.description}</p></div>
                  <div className="mt-auto w-full">
                    {frameButton(frame, "開寶箱取得")}
                  </div>
                </div>
              ))}
              {(state.chestAvatars ?? []).map((a) => (
                <div key={a.code} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] p-3 text-center">
                  <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} chestAvatarCode={a.code} size={92} />
                  <div><p className="text-sm font-bold">{a.name}</p><p className="mt-0.5 text-xs text-muted">寶箱專屬 Novi 頭像，裝備後取代顯示頭像</p></div>
                  <div className="mt-auto w-full">
                    {a.owned ? (a.equipped
                      ? <Button size="sm" variant="coral" className="w-full" loading={busyCode === "unequip-chest-avatar"} onClick={() => void run("unequip-chest-avatar", () => apiPost("/shop/chest-avatar/unequip"), "已取消裝備寶箱頭像")}>✓ 已裝備・取消裝備</Button>
                      : <Button size="sm" variant="primary" className="w-full" loading={busyCode === `equip-avatar:${a.code}`} onClick={() => void run(`equip-avatar:${a.code}`, () => apiPost(`/shop/chest-avatar/${a.code}/equip`), `已裝備「${a.name}」`)}>已擁有・裝備</Button>)
                      : <Button size="sm" variant="outline" className="w-full" disabled>開寶箱取得</Button>}
                  </div>
                </div>
              ))}
              {[...(state.chestTitles ?? []), ...(state.chestNameStyles ?? [])].map((item) => (
                <div key={`${item.kind}:${item.code}`} className="flex flex-col items-center gap-2 rounded-2xl border border-[var(--line)] p-3 text-center">
                  <div className="grid h-[92px] place-items-center">
                    {item.kind === "title" ? <TitleBadge titleCode={item.code} /> : <CosmeticName name={user?.displayName ?? "StudyNova 同學"} nameStyleCode={item.code} className="text-lg font-black" />}
                  </div>
                  <div><p className="text-sm font-bold">{item.name}</p><p className="mt-0.5 text-xs text-muted">{item.description}</p></div>
                  <div className="mt-auto w-full">{item.owned ? cosmeticButton(item) : <Button size="sm" variant="outline" className="w-full" disabled>開寶箱取得</Button>}</div>
                </div>
              ))}
            </div>
            <p className="mt-3 text-xs text-muted">去 <Link href="/leaderboard" className="underline underline-offset-2">排行榜</Link> 看終身累計與寶箱進度。</p>
          </Card>

          <Card title="🏆 每月限定（年級前 3 名專屬）" subtitle="不在商店販售。每月 1 日 00:05 結算上月年級月榜，每年級前 3 名才能拿到">
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
              {exclusiveFrames.map((frame) => {
                return (
                  <div key={frame.code} className="flex flex-col items-center gap-2 rounded-2xl border border-amber-200 bg-amber-50/60 p-3 text-center">
                    <AvatarFrame frameCode={frame.code} size={92}>
                      <UserAvatar userId={user?.userId} avatarSeed={effectiveAvatarSeed} displayName={user?.displayName} size={92} />
                    </AvatarFrame>
                    <div>
                      <p className="text-sm font-bold">{frame.name}{frame.rank === 1 ? " 🥇" : frame.rank === 2 ? " 🥈" : " 🥉"}</p>
                      <p className="mt-0.5 text-xs text-muted">{frame.description}</p>
                      <p className="mt-1"><span className="rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-bold text-amber-800">每月年級第 {frame.rank} 名專屬・{frame.animationLabel}</span></p>
                    </div>
                    <div className="mt-auto w-full">
                      {frameButton(frame, "非賣品")}
                    </div>
                  </div>
                );
              })}
            </div>
            <p className="mt-3 text-xs text-muted">想拿到嗎？去 <Link href="/leaderboard" className="underline underline-offset-2">排行榜</Link> 看看本月年級排名，累積積分往上衝。</p>
          </Card>
        </>
      )}

      <p className="text-center text-xs text-muted"><Link href="/dashboard" className="underline underline-offset-2">回首頁</Link></p>
    </div>
  );
}
