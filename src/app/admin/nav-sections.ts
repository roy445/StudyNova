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
export const NAV_GROUPS: AdminNavGroup[] = [
  { label: "工作台", description: "先看整體狀態，再去處理事情", items: [
    { href: "/admin", label: "總覽", description: "服務、使用者與待處理數量", icon: "home" },
    { href: "/admin/analytics", label: "網站分析", description: "活躍、使用與版本資料", icon: "grades" },
    { href: "/admin/releases", label: "版本中心", description: "發布、排程與更新內容", icon: "tag" },
    { href: "/admin/performance", label: "系統效能", description: "網站速度與服務狀態", icon: "activity" },
    { href: "/admin/error-logs", label: "錯誤日誌", description: "哪裡出錯、錯在哪裡", icon: "alert" },
    { href: "/admin/audit", label: "操作紀錄", description: "誰在後台做了什麼事", icon: "history" },
  ] },
  { label: "網站設定", description: "開關、外觀與公告都在這裡", items: [
    { href: "/admin/features", label: "用量限制", description: "每日額度、Pro 限制與功能開關", icon: "settings" },
    { href: "/admin/system", label: "系統與維護", description: "維護模式、服務與測試", icon: "wrench" },
    { href: "/admin/customization", label: "品牌與介面風格", description: "網站外觀、顏色與版本", icon: "palette" },
    { href: "/admin/themes", label: "節慶主題專區", description: "節慶主題、排程與橫幅", icon: "flag" },
    { href: "/admin/announcements", label: "公告管理", description: "首頁與站內公告", icon: "megaphone" },
    { href: "/admin/ops", label: "整合工具箱", description: "進階工具和批次處理", icon: "toolbox" },
    { href: "/admin/preview", label: "預覽中心", description: "不用切換頁面，直接預覽使用者看到的畫面", icon: "play" },
  ] },
  { label: "會員與客服", description: "管帳號、會員和大家的回報", items: [
    { href: "/admin/members", label: "會員與權限", description: "帳號、Pro、額度與使用狀況", icon: "users" },
    { href: "/admin/pro-renewals", label: "Pro 續約與資格", description: "人工授予與續約處理", icon: "crown" },
    { href: "/admin/testers", label: "測試員管理", description: "測試員名單、權限與統計", icon: "vial" },
    { href: "/admin/testers/feedback", label: "測試心得看板", description: "貼文、留言與測試回饋", icon: "chat" },
    { href: "/admin/support", label: "回報與表單回覆", description: "問題回報、附件與回覆通知", icon: "report" },
    { href: "/admin/moderation", label: "內容審查與停權", description: "安全事件與申訴處理", icon: "shield" },
  ] },
  { label: "AI", description: "AI 模型、用量和背景工作", items: [
    { href: "/admin/ai-models", label: "模型與任務路由", description: "哪個 AI 模型負責哪個任務", icon: "cpu" },
    { href: "/admin/ai-jobs", label: "AI 背景工作", description: "排隊中的 AI 工作、重試與失敗", icon: "clock" },
    { href: "/admin/ai-usage", label: "AI 用量與活躍 Pro", description: "額度、Nova 與使用趨勢", icon: "gauge" },
    { href: "/admin/ai-question-converter", label: "題目互動化", description: "轉換任務與設定", icon: "question" },
    { href: "/admin/ai-quiz", label: "AI 出題使用量", description: "AI 出了多少題、用掉多少量", icon: "clipboard" },
    { href: "/admin/ielts-toeic-assistant", label: "IELTS／TOEIC 助理設定", description: "專區助理語氣、語言與嚴格程度", icon: "ielts-coach" },
    { href: "/admin/ielts-toeic", label: "IELTS／TOEIC 專區總覽", description: "聽力、單字、閱讀與 VOA 數量、發布與圖片", icon: "ielts" },
    { href: "/admin/speaking-tickets", label: "口說票規則", description: "口說練習票的贈送規則與持有上限", icon: "speaking" },
  ] },
  { label: "教材與學習", description: "課程、題庫和學習教材", items: [
    { href: "/admin/online-learning", label: "線上學習管理", description: "影片、課程與發布狀態", icon: "study" },
    { href: "/admin/content", label: "Content Studio", description: "教材內容與章節編輯", icon: "book" },
    { href: "/admin/study-plans", label: "Nova Plan 規劃管理", description: "計畫、教材與會員限制", icon: "target" },
    { href: "/admin/reference-materials", label: "AI 參考資料", description: "上傳與分類參考檔案", icon: "archive" },
    { href: "/admin/question-banks", label: "題庫管理", description: "題庫、匯入與檢查", icon: "database" },
    { href: "/admin/chemistry", label: "化學教學管理", description: "化學概念、課程與學習順序", icon: "science" },
  ] },
  { label: "考試與段考", description: "段考、單字和歷屆試題", items: [
    { href: "/admin/exam-hubs", label: "段考專區", description: "段考教材、題目與單字", icon: "school" },
    { href: "/admin/exam-countdowns", label: "段考倒數", description: "學校、年級與段考日期", icon: "timer" },
    { href: "/admin/exam-appeals", label: "段考日期異議申請", description: "學生申請改段考日期，審核用", icon: "inbox" },
    { href: "/admin/previous-exams", label: "歷屆試題", description: "歷屆刷題與科目", icon: "file" },
    { href: "/admin/exam-vocabulary", label: "英文段考單字", description: "單字單元與匯入工作", icon: "translate" },
    { href: "/admin/exam-vocab-generation", label: "單字自動出題", description: "選單字範圍，自動產生段考題目", icon: "spark" },
    { href: "/admin/weekly", label: "英文隨堂考", description: "範本、考試與題目", icon: "weekly" },
  ] },
  { label: "活動與競賽", description: "挑戰、PK 和獎勵活動", items: [
    { href: "/admin/challenges", label: "挑戰管理", description: "挑戰題庫與活動規則", icon: "challenge" },
    { href: "/admin/online-pk", label: "線上 PK", description: "賽場、房間與監控", icon: "duel" },
    { href: "/admin/exam-prep", label: "段考衝刺活動", description: "活動、匯入與發布", icon: "zap" },
    { href: "/admin/exam-prep/analytics", label: "段考衝刺分析", description: "參與與學習成效", icon: "pie" },
    { href: "/admin/economy", label: "獎勵與促銷", description: "Nova、兌換碼與獎勵", icon: "shop" },
    { href: "/admin/giftbox", label: "禮物盒管理", description: "獎品機率與中獎紀錄", icon: "gift" },
    { href: "/admin/referrals", label: "分享與邀請分析", description: "邀請連結、等級獎勵與轉換率", icon: "social" },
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
