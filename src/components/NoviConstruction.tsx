import { NoviAvatar } from "@/components/brand";

/**
 * Novi 施工中動畫（Wei 2026-12-11 21:52：「我要她在施工」，像 Muse 在打字
 * 工作那樣）：Novi 坐在小鍵盤前面敲鍵盤趕工修網站。
 *
 * 純 CSS 動畫，沒有影片、沒有音效、沒有新的圖片依賴（頭像就是現有的
 * NoviAvatar，鍵盤是純 CSS 按鍵）：
 * - Novi 輕輕起伏，像在打字時身體跟著動；
 * - 12 顆按鍵輪流按下，像真的在敲鍵盤；
 * - 「施工中…」刪節號跳動。
 * 動畫輕量、不搶戲；沒有假的進度百分比或修復進度條。
 *
 * reduced-motion 時動畫全部關掉，顯示靜態的 Novi＋鍵盤＋「施工中…」文字
 *（見 globals.css 的 prefers-reduced-motion 規則）。
 */

// 12 顆按鍵的按下時間差：錯開 0.12s，敲起來像一排字打過去。
const KEY_DELAYS = [0, 0.12, 0.24, 0.36, 0.48, 0.6, 0.18, 0.3, 0.42, 0.54, 0.66, 0.78];

export function NoviConstruction({
  line = "Novi 說：正在維修，很快回來！",
  subline,
  className = "",
}: {
  /** 大字：預設就是維護畫面那句話。 */
  line?: string;
  /** 小字：不傳就是「施工中」；訪客頁傳「Novi 也在施工中，恢復後再回來問我」。刪節號由元件補上。 */
  subline?: string;
  /** 外層排版（例如 mx-auto mt-6 max-w-xl）；底色與邊框由 game-novi-banner 提供。 */
  className?: string;
}) {
  return (
    <div className={`game-novi-banner novi-construction flex items-center gap-3 p-3 text-left ${className}`}>
      {/* Novi 坐在鍵盤前面：頭像輕輕起伏，下面是正在被敲的小鍵盤 */}
      <div className="flex shrink-0 flex-col items-center">
        <span className="novi-construction-bob">
          <NoviAvatar size={48} state="remind" />
        </span>
        <span className="novi-construction-keyboard mt-1 grid grid-cols-6 gap-[3px]" aria-hidden="true">
          {KEY_DELAYS.map((delay, index) => (
            <span key={index} className="novi-construction-key" style={{ animationDelay: `${delay}s` }} />
          ))}
        </span>
      </div>
      <div className="min-w-0">
        <p className="text-sm font-extrabold text-[#1e293b]">{line}</p>
        <p className="mt-0.5 text-xs leading-5 text-[#0b7a6b]">
          {subline ?? "施工中"}
          <span className="novi-construction-dots" aria-hidden="true">
            <span>.</span>
            <span>.</span>
            <span>.</span>
          </span>
        </p>
      </div>
    </div>
  );
}
