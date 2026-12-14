"use client";

import { useEffect, useState } from "react";
import { detectPwaInstallState, isAppleMobile, type PwaInstallState } from "@/lib/pwa-install";

export function PwaOpenGuidance({ context = "reset" }: { context?: "reset" | "login" | "done" }) {
  const [state, setState] = useState<PwaInstallState>("unknown");
  const [appleMobile] = useState(() => typeof window !== "undefined" && isAppleMobile(window.navigator.userAgent));
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    let cancelled = false;
    void detectPwaInstallState().then((next) => {
      if (!cancelled) setState(next);
    });
    return () => { cancelled = true; };
  }, []);

  if (state === "standalone" || state === "unknown") return null;

  async function copyCurrentLink() {
    try {
      await navigator.clipboard.writeText(window.location.href);
      setCopied(true);
    } catch {
      setCopied(false);
    }
  }

  const installed = state === "installed";
  const title = installed
    ? "你已安裝 StudyNova App"
    : appleMobile
      ? "iPhone 請回到桌面開啟 StudyNova"
      : "已安裝桌面版 StudyNova？";
  const body = installed
    ? context === "login"
      ? "這個瀏覽器分頁無法直接切換到已安裝的 App。請回到桌面開啟 StudyNova，在 App 裡登入，就不用在瀏覽器登入完再回去重登。"
      : "這個瀏覽器分頁無法直接切換到已安裝的 App。請回到桌面開啟 StudyNova；重設密碼時，直接在 App 裡輸入信件中的 6 位數驗證碼，不用再點連結跳出來。"
    : appleMobile
      ? context === "login"
        ? "iPhone 的信件連結只會在 Safari 開啟，網站無法自動跳到主畫面 App，也無法偵測你是否已安裝。已加入主畫面的話，請回到桌面開啟 StudyNova 在 App 裡登入；還沒安裝的話，先用 Safari 分享選單「加入主畫面」。"
        : "iPhone 的信件連結只會在 Safari 開啟，網站無法自動跳到主畫面 App，也無法偵測你是否已安裝。請回到桌面開啟 StudyNova，在 App 裡輸入信件中的 6 位數驗證碼完成重設；還沒安裝的話，先用 Safari 分享選單「加入主畫面」。"
      : context === "done"
        ? "密碼已更新。請回到桌面開啟 StudyNova App，用新密碼登入；還沒安裝的話，可以先把 StudyNova 加入主畫面／桌面，之後信件連結會優先在 App 開啟（支援的 Android／Chrome）。"
        : "Android／桌面 Chrome 已安裝時，信件連結會優先在 StudyNova App 開啟。若現在仍在瀏覽器，請回到桌面開啟 App，並在 App 裡輸入信件中的 6 位數驗證碼；還沒安裝的話，先把 StudyNova 加入主畫面／桌面。";

  return (
    <div className="rounded-2xl border border-[#0E9F8A]/30 bg-[#EAF7F5] px-4 py-3 text-left" role="status">
      <p className="text-sm font-bold text-[#0B7A6B]">{title}</p>
      <p className="mt-1 text-xs leading-6 text-slate-700">{body}</p>
      {context === "reset" && (
        <button
          type="button"
          onClick={() => void copyCurrentLink()}
          className="focus-ring mt-2 rounded-lg border border-[#0E9F8A]/40 bg-white px-3 py-2 text-xs font-bold text-[#0B7A6B]"
        >
          {copied ? "已複製目前連結" : "複製目前連結"}
        </button>
      )}
    </div>
  );
}
