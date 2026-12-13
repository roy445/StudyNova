import type { SymbolName } from "@/components/Symbol";

export type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
export type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

// 後台導覽的唯一來源：左側導覽（layout.tsx）與總覽頁（page.tsx）共用同一份資料，
// 避免兩邊各自維護、改一邊漏一邊。所有 href 都維持原來的路由，只重新分組與改名。
// 沒有列進來的頁面：
// - /admin/ai：就是 /admin/ops 的 AI 分頁，同一頁，不再佔兩個入口。
// - /admin/content-console：就是 /admin/ops 的學習分頁，同一頁。
// - /admin/teaching：舊連結，會自動轉到 /admin/online-learning。
// - /admin/users：只有使用者個人分析頁（/admin/users/[id]），從總覽的使用者管理點「分析」進入。
// Pivot 2026-12-12（Wei：後台只留現在前端所需的）：這裡只列目前前端需要的
// 後台入口；其他頁面只是從導覽隱藏，檔案與路由都還在，直接輸入網址仍可進入，
// 要加回時把下面對應的 item 加回來即可。隱藏的入口：
// - 隱藏功能的管理：IELTS／TOEIC（/admin/ielts-toeic、/admin/ielts-toeic-assistant）、
//   口說票（/admin/speaking-tickets）、線上學習／教材（/admin/online-learning、/admin/content）、
//   化學（/admin/chemistry）、挑戰／PK（/admin/challenges、/admin/online-pk）、
//   歷屆試題（/admin/previous-exams）、每週小考（/admin/weekly）、單字自動出題
//   （/admin/exam-vocab-generation）、Nova Plan（/admin/study-plans）。
// - 暫不列入（不確定是否還需要，加回只需一行）：網站分析、版本中心、系統效能、
//   錯誤日誌、操作紀錄、品牌與介面風格、整合工具箱、預覽中心、測試員管理、
//   測試心得看板、回報與表單回覆、內容審查與停權、模型與任務路由、AI 背景工作、
//   題目互動化、AI 出題使用量、AI 參考資料、段考倒數、段考日期異議申請、
//   段考衝刺分析、獎勵與促銷、禮物盒管理、分享與邀請分析。
export const NAV_GROUPS: AdminNavGroup[] = [
  { label: "工作台", description: "先看整體狀態，再去處理事情", items: [
    { href: "/admin", label: "總覽", description: "服務、使用者與待處理數量", icon: "home" },
  ] },
  { label: "網站設定", description: "開關、維護與公告都在這裡", items: [
    { href: "/admin/features", label: "用量限制", description: "每日額度、Pro 限制與功能開關", icon: "settings" },
    { href: "/admin/system", label: "系統與維護", description: "維護模式、服務與測試", icon: "wrench" },
    { href: "/admin/announcements", label: "公告管理", description: "首頁與站內公告", icon: "megaphone" },
  ] },
  { label: "會員與客服", description: "管帳號與會員", items: [
    { href: "/admin/members", label: "會員與權限", description: "帳號、Pro、額度與使用狀況", icon: "users" },
    { href: "/admin/mailing", label: "寄件專區", description: "寄信、通知與久未登入名單", icon: "inbox" },
    { href: "/admin/pro-renewals", label: "Pro 續約與資格", description: "人工授予與續約處理", icon: "crown" },
  ] },
  { label: "AI", description: "AI 用量", items: [
    { href: "/admin/ai-usage", label: "AI 用量與活躍 Pro", description: "額度、Nova 與使用趨勢", icon: "gauge" },
  ] },
  { label: "教材與學習", description: "題庫管理", items: [
    { href: "/admin/question-banks", label: "題庫管理", description: "題庫、匯入與檢查", icon: "database" },
  ] },
  { label: "考試與段考", description: "段考、單字與段考衝刺", items: [
    { href: "/admin/exam-hubs", label: "段考專區", description: "段考教材、題目與單字", icon: "school" },
    { href: "/admin/exam-vocabulary", label: "英文段考單字", description: "單字單元與匯入工作", icon: "translate" },
    { href: "/admin/exam-prep", label: "段考衝刺活動", description: "活動、匯入與發布", icon: "zap" },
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
