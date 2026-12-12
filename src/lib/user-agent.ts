/**
 * User-Agent 解析：把後台看到的原始 UA 字串翻成人看得懂的中文摘要。
 *
 * 誠實限制（不要在 UI 上假裝能做到）：
 * - Chrome 的 UA 裡一定有 Safari/537.36，那只是相容標示，不是真的 Safari。
 *   只有「有 Version/、有 Safari/、又沒有 Chrome/」才是真的 Safari。
 * - Android 手機開了「電腦版網站」模式，會直接送一組 Windows 桌機 UA，
 *   從字串上跟真的 Windows 電腦一模一樣，解析器看不出來，只能照字串說話。
 * - Windows NT 10.0 分不出 Windows 10 還是 11，統一寫 Windows 10/11。
 * - iPhone 的 UA 裡只有 "iPhone" 三個字，瀏覽器不給細部型號，型號一律 null，不猜。
 * - Android 型號代碼（例如 SM-S918B）照原樣顯示，不用對照表去猜它是 S23 Ultra。
 */

export type DeviceType = "mobile" | "tablet" | "desktop" | "unknown";

export type ParsedUserAgent = {
  deviceType: DeviceType;
  /** 手機 / 平板 / 電腦 / 未知裝置 */
  deviceLabel: string;
  /** 摘要用的裝置名稱：iPhone / iPad / Android 手機 / Windows 電腦 / Mac 電腦 / … */
  deviceName: string;
  /** 系統含版本：Android 14 / iOS 18.1 / Windows 10/11 / macOS 14.2 / … */
  os: string;
  /** 瀏覽器含主版本：Chrome 157 / Safari 18 / Edge 131 / LINE 內建瀏覽器 / … */
  browser: string;
  /** 手機型號（只有 Android 才有）：Pixel 8 / SM-S918B / Redmi Note 13；iPhone 一律 null */
  model: string | null;
  /** iPhone 時才有：瀏覽器未提供細部型號 */
  modelNote: string | null;
  /** 有型號：「Pixel 8 · Android 14 · Chrome 157」；無型號：「Android 手機 · Chrome 157」 */
  summary: string;
  raw: string;
};

function major(match: RegExpMatchArray | null): string | null {
  if (!match) return null;
  return match[1].split(".")[0];
}

function dotVersion(value: string): string {
  return value.replace(/_/g, ".");
}

export function parseUserAgent(input: string | null | undefined): ParsedUserAgent {
  const raw = (input ?? "").trim();
  if (!raw) {
    return {
      deviceType: "unknown",
      deviceLabel: "未知裝置",
      deviceName: "未知裝置",
      os: "未知系統",
      browser: "未知瀏覽器",
      model: null,
      modelNote: null,
      summary: "裝置資訊未提供",
      raw: "",
    };
  }
  const ua = raw;

  // ---- 瀏覽器（順序重要）----
  // 先抓內嵌瀏覽器（LINE / Facebook / Instagram / WeChat），它們的 UA 裡也常帶 Chrome 或 Safari 字樣。
  let browser = "未知瀏覽器";
  if (/Line\//i.test(ua)) browser = "LINE 內建瀏覽器";
  else if (/FBAN\/|FBAV\//i.test(ua)) browser = "Facebook 內建瀏覽器";
  else if (/Instagram/i.test(ua)) browser = "Instagram 內建瀏覽器";
  else if (/MicroMessenger\//i.test(ua)) browser = "WeChat 內建瀏覽器";
  else {
    const edge = ua.match(/Edg(?:e|A|iOS)?\/([\d.]+)/);
    const opera = ua.match(/(?:OPR|Opera)\/([\d.]+)/);
    const samsung = ua.match(/SamsungBrowser\/([\d.]+)/);
    const chrome = ua.match(/(?:Chrome|CriOS)\/([\d.]+)/);
    const firefox = ua.match(/(?:Firefox|FxiOS)\/([\d.]+)/);
    const safariVersion = ua.match(/Version\/([\d.]+)/);
    const hasSafari = /Safari\//.test(ua);
    if (edge) browser = `Edge ${major(edge)}`;
    else if (opera) browser = `Opera ${major(opera)}`;
    else if (samsung) browser = `Samsung Internet ${major(samsung)}`;
    else if (chrome) browser = `Chrome ${major(chrome)}`;
    else if (firefox) browser = `Firefox ${major(firefox)}`;
    // Chrome 的 UA 裡一定有 Safari/537.36，那只是相容標示。真的 Safari 要同時有 Version/ 和 Safari/，而且沒有 Chrome/。
    else if (safariVersion && hasSafari) browser = `Safari ${major(safariVersion)}`;
    else if (hasSafari) browser = "Safari";
  }

  // ---- 系統與裝置 ----
  let os = "未知系統";
  let deviceType: DeviceType = "unknown";
  let deviceLabel = "未知裝置";
  let deviceName = "未知裝置";
  let model: string | null = null;
  let modelNote: string | null = null;

  const android = ua.match(/Android ([\d.]+)/);
  const isIPhone = /iPhone/.test(ua);
  const isIPad = /iPad/.test(ua);

  if (android) {
    os = `Android ${android[1]}`;
    // 型號：Android 版本後、Build 之前那段，例如 Pixel 8、SM-S918B、Redmi Note 13。
    // 代碼照原樣顯示，不猜對照表。單獨一個 "K" 是 Chrome 隱藏型號的佔位符，不是型號。
    const modelMatch = ua.match(/Android [\d.]+; ([^;)]+?)(?: Build\/|;|\))/);
    const candidate = modelMatch?.[1]?.trim() ?? "";
    model = candidate && candidate !== "K" ? candidate : null;
    if (/Tablet/i.test(ua) || !/Mobile/i.test(ua)) {
      deviceType = "tablet";
      deviceLabel = "平板";
      deviceName = "Android 平板";
    } else {
      deviceType = "mobile";
      deviceLabel = "手機";
      deviceName = "Android 手機";
    }
  } else if (isIPhone) {
    const ios = ua.match(/iPhone OS ([\d_]+)/);
    os = ios ? `iOS ${dotVersion(ios[1])}` : "iOS";
    deviceType = "mobile";
    deviceLabel = "手機";
    deviceName = "iPhone";
    // iPhone 的 UA 裡只有 "iPhone" 三個字，瀏覽器根本不給細部型號：不要猜，型號就是 null。
    model = null;
    modelNote = "瀏覽器未提供細部型號";
  } else if (isIPad) {
    const ipados = ua.match(/CPU OS ([\d_]+) like Mac OS X/);
    os = ipados ? `iPadOS ${dotVersion(ipados[1])}` : "iPadOS";
    deviceType = "tablet";
    deviceLabel = "平板";
    deviceName = "iPad";
    model = null;
  } else if (/Windows NT/.test(ua)) {
    const nt = ua.match(/Windows NT ([\d.]+)/)?.[1];
    os =
      nt === "10.0"
        ? "Windows 10/11" // NT 10.0 分不出 10 還是 11，不猜
        : nt === "6.3"
          ? "Windows 8.1"
          : nt === "6.2"
            ? "Windows 8"
            : nt === "6.1"
              ? "Windows 7"
              : "Windows";
    deviceType = "desktop";
    deviceLabel = "電腦";
    deviceName = "Windows 電腦";
  } else if (/CrOS/.test(ua)) {
    os = "ChromeOS";
    deviceType = "desktop";
    deviceLabel = "電腦";
    deviceName = "Chromebook";
  } else if (/Mac OS X/.test(ua)) {
    const mac = ua.match(/Mac OS X ([\d_]+)/);
    os = mac ? `macOS ${dotVersion(mac[1])}` : "macOS";
    deviceType = "desktop";
    deviceLabel = "電腦";
    deviceName = "Mac 電腦";
  } else if (/Linux/.test(ua)) {
    os = "Linux";
    deviceType = "desktop";
    deviceLabel = "電腦";
    deviceName = "Linux 電腦";
  }

  const summary = model ? `${model} · ${os} · ${browser}` : `${deviceName} · ${browser}`;
  return { deviceType, deviceLabel, deviceName, os, browser, model, modelNote, summary, raw };
}
