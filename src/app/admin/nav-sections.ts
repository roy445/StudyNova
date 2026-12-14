import type { SymbolName } from "@/components/Symbol";

export type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
export type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

// 後台導覽的唯一來源：左側導覽（layout.tsx）與總覽頁（page.tsx）共用同一份資料，
// 避免兩邊各自維護、改一邊漏一邊。所有 href 都維持原來的路由，只重新分組與改名。
// 2026-12-13（Wei：側邊欄選什麼就只顯示什麼，不要上面又有分類卡片）：
// - PINNED_NAV：最常用的四個功能，直接釘在側邊欄最上方，不包在任何分類卡片裡；
//   點進去只顯示那個功能本身（AI 服務／優惠碼／促銷總覽走 /admin/ops 的獨立模式，
//   不顯示上面三組分類；題庫分析是獨立頁面）。
// - NAV_GROUPS：只留營運必需的基本功能，其他全部隱藏（檔案與路由都還在，
//   直接輸入網址仍可進入，要加回時把對應的 item 加回來即可）。
// 沒有列進來的頁面：
// - /admin/ai：就是 /admin/ops 的 AI 分頁，同一頁，不再佔兩個入口。
// - /admin/content-console：就是 /admin/ops 的學習分頁，同一頁。
// - /admin/teaching：舊連結，會自動轉到 /admin/online-learning。
// - /admin/users：只有使用者個人分析頁（/admin/users/[id]），從總覽的使用者管理點「分析」進入。
// Pivot 2026-12-12（Wei：後台只留現在前端所需的）＋ 2026-12-13 精簡：
// 隱藏的入口：
// - 隱藏功能的管理：IELTS／TOEIC（/admin/ielts-toeic、/admin/ielts-toeic-assistant）、
//   口說票（/admin/speaking-tickets）、線上學習／教材（/admin/online-learning、/admin/content）、
//   化學（/admin/chemistry）、挑戰／PK（/admin/challenges、/admin/online-pk）、
//   歷屆試題（/admin/previous-exams）、每週小考（/admin/weekly）、單字自動出題
//   （/admin/exam-vocab-generation）、Nova Plan（/admin/study-plans）。
// - 暫不列入（不確定是否還需要，加回只需一行）：網站分析、版本中心、系統效能、
//   操作紀錄、品牌與介面風格、整合工具箱、預覽中心、測試員管理、
//   測試心得看板、回報與表單回覆、內容審查與停權、模型與任務路由、AI 背景工作、
//   題目互動化、AI 出題使用量、AI 參考資料、段考倒數、段考日期異議申請、
// 2026-12-14 後台重做（Wei：後台一堆舊的都沒刪掉）：導覽只留現行產品
// （高中英文題庫、單字總匯、Novi、會員／公告／寄件、AI 用量、獎勵、系統）。
// 舊功能頁面（段考衝刺、IELTS/TOEIC、線上學習、每週小考、挑戰/PK、化學、
// 歷屆舊專區、口說票、讀書計畫、客製化風格、預覽中心等）已移除或改導向總覽；
// 底層資料表保留不刪。
// 注意：錯誤日誌（/admin/error-logs）2026-12-13 加回來——錯誤存在 Neon 的 systemLogs，
// 不會被 Vercel 重部署刷掉；之前只是從導覽拿掉，頁面與 API 一直都在。

// 側邊欄最上方釘住的常用功能：不包在分類卡片裡，點進去只顯示該功能。
export const PINNED_NAV: AdminNavItem[] = [
  { href: "/admin/ai", label: "AI 服務", description: "AI 供應商狀態、用量與政策", icon: "nova" },
  { href: "/admin/coupons", label: "優惠碼", description: "建立、管理與停用優惠碼", icon: "badge" },
  { href: "/admin/promo", label: "促銷總覽", description: "活動成效與優惠碼使用狀況", icon: "spark" },
  { href: "/admin/question-bank-analytics", label: "題庫分析", description: "單份試卷分析與作答記錄", icon: "database" },
];

export const NAV_GROUPS: AdminNavGroup[] = [
  { label: "工作台", description: "先看整體狀態，再去處理事情", items: [
    { href: "/admin", label: "總覽", description: "服務、使用者與待處理數量", icon: "home" },
    { href: "/admin/analytics", label: "網站分析", description: "訪客、註冊與最常用功能", icon: "pie" },
  ] },
  { label: "題庫與單字", description: "段考專區、學測歷屆與單字總匯", items: [
    { href: "/admin/exam-hubs", label: "段考專區", description: "段考／學測試卷、題目與開放狀態", icon: "school" },
    { href: "/admin/exam-vocabulary", label: "單字總匯三明治", description: "單字集、單元與匯入", icon: "translate" },
    { href: "/admin/exam-vocab-generation", label: "單字出題", description: "用單字範圍產生練習題", icon: "pen" },
  ] },
  { label: "會員與客服", description: "管帳號、通知、公告與回報", items: [
    { href: "/admin/members", label: "會員與權限", description: "搜尋、封鎖、Pro 與額度調整", icon: "users" },
    { href: "/admin/mailing", label: "寄件專區", description: "寄信、通知與久未登入名單", icon: "inbox" },
    { href: "/admin/announcements", label: "公告管理", description: "首頁與站內公告", icon: "megaphone" },
    { href: "/admin/support", label: "回報與表單", description: "學生回報工單與回覆", icon: "report" },
    { href: "/admin/pro-renewals", label: "Pro 續約與資格", description: "續約申請、延長與客服信件", icon: "crown" },
    { href: "/admin/moderation", label: "內容審查", description: "Novi 對話警告與複核", icon: "shield" },
  ] },
  { label: "AI", description: "Novi AI 用量與額度", items: [
    { href: "/admin/ai-usage", label: "AI 用量與活躍 Pro", description: "額度、Nova 與使用趨勢", icon: "gauge" },
  ] },
  { label: "獎勵與分享", description: "禮物、商店與邀請獎勵", items: [
    { href: "/admin/giftbox", label: "禮物盒管理", description: "禮物活動與獎品設定", icon: "gift" },
    { href: "/admin/referrals", label: "分享與邀請分析", description: "邀請成效與獎勵統計", icon: "share" },
    { href: "/admin/checkins", label: "簽到情形", description: "大家的每日簽到、連續天數與全勤", icon: "check" },
  ] },
  { label: "系統", description: "維護、排程、錯誤與開關", items: [
    { href: "/admin/system", label: "系統與維護", description: "維護模式、Cron / Queue 與匯出", icon: "wrench" },
    { href: "/admin/error-logs", label: "錯誤日誌", description: "網站錯誤紀錄，不會被重部署刷掉", icon: "alert" },
    { href: "/admin/features", label: "用量限制", description: "每日額度、Pro 限制與功能開關", icon: "settings" },
    { href: "/admin/performance", label: "系統效能", description: "API 延遲、錯誤率與告警", icon: "activity" },
    { href: "/admin/audit", label: "操作紀錄", description: "使用者與管理操作紀錄", icon: "history" },
    { href: "/admin/releases", label: "版本中心", description: "版本發布與最低支援版本", icon: "archive" },
  ] },
];

// 總覽頁的搜尋：比對分類名稱、功能名稱與說明；打分類名稱會顯示整個分類。
export function filterAdminSections(groups: AdminNavGroup[], query: string): AdminNavGroup[] {
  const q = query.trim().toLowerCase();
  if (!q) return groups;
  return groups
    .map((group) => ({
      ...group,
      items: group.items.filter((item) =>
        `${group.label} ${item.label} ${item.description ?? ""}`.toLowerCase().includes(q),
      ),
    }))
    .filter((group) => group.items.length > 0);
}
