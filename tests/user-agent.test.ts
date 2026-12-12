import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { parseUserAgent } from "@/lib/user-agent";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// Wei 當初貼的那條：明明是 Chrome，卻有 Safari 字樣；學生明明是安卓手機，卻顯示 Windows。
const WEI_UA =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36";
const PIXEL_UA =
  "Mozilla/5.0 (Linux; Android 14; Pixel 8 Build/AP1A.240505.004; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/131.0.0.0 Mobile Safari/537.36";
const SAMSUNG_UA =
  "Mozilla/5.0 (Linux; Android 14; SM-S918B Build/UP1A.231005.007; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/131.0.0.0 Mobile Safari/537.36";
const REDMI_UA =
  "Mozilla/5.0 (Linux; Android 13; Redmi Note 13 Build/TKQ1.220905.001; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/120.0.0.0 Mobile Safari/537.36";
const IPHONE_UA =
  "Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Mobile/15E148 Safari/604.1";
const IPAD_UA =
  "Mozilla/5.0 (iPad; CPU OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Mobile/15E148 Safari/604.1";
const MAC_SAFARI_UA =
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_2) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.2 Safari/605.1.15";
const EDGE_UA =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36 Edg/131.0.0.0";
const FIREFOX_UA =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:133.0) Gecko/20100101 Firefox/133.0";
const LINE_UA =
  "Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 Safari/604.1 Line/14.20.0";
const OPERA_UA =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36 OPR/115.0.0.0";
const SAMSUNG_INTERNET_UA =
  "Mozilla/5.0 (Linux; Android 14; SAMSUNG SM-S918B) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/27.0 Chrome/125.0.0.0 Mobile Safari/537.36";
const ANDROID_TABLET_UA =
  "Mozilla/5.0 (Linux; Android 14; SM-X910 Build/UP1A.231005.007) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
const REDACTED_MODEL_UA =
  "Mozilla/5.0 (Linux; Android 10; K Build/QQ3A.200805.001; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/131.0.0.0 Mobile Safari/537.36";

describe("parseUserAgent: Wei 的那條 UA", () => {
  it("Windows + Chrome 157：是 Chrome，不是 Safari", () => {
    const p = parseUserAgent(WEI_UA);
    expect(p.summary).toBe("Windows 電腦 · Chrome 157");
    expect(p.browser).toBe("Chrome 157");
    expect(p.os).toBe("Windows 10/11");
    expect(p.deviceType).toBe("desktop");
    expect(p.deviceLabel).toBe("電腦");
    expect(p.browser).not.toContain("Safari");
    expect(p.summary).not.toContain("Safari");
  });

  it("誠實限制：安卓手機開電腦版模式，送來的就是這條 Windows 字串，解析器看不出來", () => {
    // 電腦版模式下的 Android 手機送出的 UA，跟真的 Windows 電腦一字不差；
    // 解析器只能照字串說話，不能假裝看穿它。這個測試把這個限制釘住。
    const p = parseUserAgent(WEI_UA);
    expect(p.deviceType).toBe("desktop");
    expect(p.os).toBe("Windows 10/11");
  });
});

describe("parseUserAgent: 手機型號", () => {
  it("Android Pixel：型號 Pixel 8，摘要帶型號", () => {
    const p = parseUserAgent(PIXEL_UA);
    expect(p.model).toBe("Pixel 8");
    expect(p.summary).toBe("Pixel 8 · Android 14 · Chrome 131");
    expect(p.deviceType).toBe("mobile");
    expect(p.os).toBe("Android 14");
  });

  it("三星 SM-S918B：型號代碼照原樣顯示，不猜它是 S23 Ultra", () => {
    const p = parseUserAgent(SAMSUNG_UA);
    expect(p.model).toBe("SM-S918B");
    expect(p.summary).toBe("SM-S918B · Android 14 · Chrome 131");
    expect(p.model).not.toContain("S23");
    expect(p.model).not.toContain("Ultra");
  });

  it("Redmi Note 13：多字型號完整保留", () => {
    const p = parseUserAgent(REDMI_UA);
    expect(p.model).toBe("Redmi Note 13");
    expect(p.summary).toBe("Redmi Note 13 · Android 13 · Chrome 120");
  });

  it("Android 平板有型號時也顯示型號", () => {
    const p = parseUserAgent(ANDROID_TABLET_UA);
    expect(p.model).toBe("SM-X910");
    expect(p.deviceType).toBe("tablet");
    expect(p.summary).toBe("SM-X910 · Android 14 · Chrome 131");
  });

  it("型號被隱藏成單獨一個 K：不算型號，當成沒有", () => {
    const p = parseUserAgent(REDACTED_MODEL_UA);
    expect(p.model).toBeNull();
    expect(p.summary).toBe("Android 手機 · Chrome 131");
  });

  it("iPhone：型號一律 null，不是錯誤；瀏覽器根本不給細部型號", () => {
    const p = parseUserAgent(IPHONE_UA);
    expect(p.model).toBeNull();
    expect(p.modelNote).toBe("瀏覽器未提供細部型號");
    expect(p.summary).toBe("iPhone · Safari 18");
    expect(p.deviceType).toBe("mobile");
    expect(p.os).toBe("iOS 18.1");
  });
});

describe("parseUserAgent: 其他裝置與瀏覽器", () => {
  it("iPad 是平板，不是手機", () => {
    const p = parseUserAgent(IPAD_UA);
    expect(p.deviceType).toBe("tablet");
    expect(p.deviceLabel).toBe("平板");
    expect(p.summary).toBe("iPad · Safari 18");
    expect(p.os).toBe("iPadOS 18.1");
  });

  it("macOS 真 Safari：有 Version/、有 Safari/、沒有 Chrome/", () => {
    const p = parseUserAgent(MAC_SAFARI_UA);
    expect(p.browser).toBe("Safari 17");
    expect(p.os).toBe("macOS 14.2");
    expect(p.summary).toBe("Mac 電腦 · Safari 17");
  });

  it("Edge 要先於 Chrome 判斷，不能誤認成 Chrome", () => {
    const p = parseUserAgent(EDGE_UA);
    expect(p.browser).toBe("Edge 131");
    expect(p.summary).toBe("Windows 電腦 · Edge 131");
  });

  it("Firefox", () => {
    const p = parseUserAgent(FIREFOX_UA);
    expect(p.browser).toBe("Firefox 133");
    expect(p.summary).toBe("Windows 電腦 · Firefox 133");
  });

  it("Opera", () => {
    const p = parseUserAgent(OPERA_UA);
    expect(p.browser).toBe("Opera 115");
  });

  it("Samsung Internet", () => {
    const p = parseUserAgent(SAMSUNG_INTERNET_UA);
    expect(p.browser).toBe("Samsung Internet 27");
  });

  it("LINE 內嵌瀏覽器要認出來，不能只說 Safari", () => {
    const p = parseUserAgent(LINE_UA);
    expect(p.browser).toBe("LINE 內建瀏覽器");
    expect(p.deviceName).toBe("iPhone");
    expect(p.model).toBeNull();
  });

  it("空 UA：裝置資訊未提供，不是錯誤", () => {
    expect(parseUserAgent("").summary).toBe("裝置資訊未提供");
    expect(parseUserAgent(undefined).deviceType).toBe("unknown");
    expect(parseUserAgent(null).model).toBeNull();
  });
});

describe("admin user page: 裝置資訊顯示", () => {
  const page = read("src/app/admin/users/[id]/page.tsx");

  it("目前裝置與 Session 紀錄顯示解析後的摘要，不再直接貼原始字串", () => {
    expect(page).toContain('parseUserAgent');
    expect(page).toContain("currentDevice.summary");
    expect(page).toContain("{parsed.summary}");
    expect(page).not.toContain('{session.userAgent || "裝置資訊未提供"}');
    expect(page).not.toContain('{analytics.loginSessions[0]?.userAgent || "尚無資料"}');
  });

  it("原始 UA 收在「原始資訊」摺疊裡，預設不展開（手機不爆版）", () => {
    expect(page).toContain("<details");
    expect(page).toContain("原始資訊");
  });

  it("iPhone 顯示「瀏覽器未提供細部型號」", () => {
    expect(page).toContain("modelNote");
  });

  it("頁面上有兩個困惑的白話說明", () => {
    expect(page).toContain("Chrome 的資訊裡一定會有 Safari 字樣，那是相容標示，不是真的 Safari");
    expect(page).toContain("如果學生手機開了電腦版模式，這裡會顯示 Windows 電腦，實際仍是手機");
  });
});
