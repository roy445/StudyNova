import { redirect } from "next/navigation";
import { getSession, isAdminRole } from "@/server/auth";
import type { SymbolName } from "@/components/Symbol";
import AdminShell from "./admin-shell";

export const dynamic = "force-dynamic";

type AdminNavItem = { href: string; label: string; description?: string; icon: SymbolName };
type AdminNavGroup = { label: string; description: string; items: AdminNavItem[] };

// 導覽只保留管理入口；舊頁面 URL 仍保留，避免舊書籤與外部連結失效。
const NAV_GROUPS: AdminNavGroup[] = [
  { label: "工作台", description: "先看整體狀態，再處理待辦事項", items: [
    { href: "/admin", label: "總覽", description: "服務、使用者與待處理數量", icon: "home" },
    { href: "/admin/analytics", label: "網站分析", description: "活躍、使用與版本資料", icon: "grades" },
    { href: "/admin/releases", label: "版本中心", description: "發布、排程與更新內容", icon: "admin" },
  ] },
  { label: "全站控制", description: "網站開關、功能權限與外觀", items: [
    { href: "/admin/features", label: "用量限制", description: "每日額度、Pro 限制與功能開關", icon: "settings" },
    { href: "/admin/system", label: "系統與維護", description: "維護模式、服務與測試", icon: "admin" },
    { href: "/admin/customization", label: "品牌與介面風格", description: "網站視覺與版本管理", icon: "spark" },
    { href: "/admin/themes", label: "節慶主題專區", description: "節慶主題、排程與橫幅", icon: "spark" },
    { href: "/admin/ops", label: "整合工具箱", description: "相容的進階工具與批次作業", icon: "archive" },
  ] },
  { label: "使用者與客服", description: "會員、權限、回報與表單回覆", items: [
    { href: "/admin/members", label: "會員與權限", description: "帳號、Pro、額度與使用狀況", icon: "profile" },
    { href: "/admin/support", label: "回報與表單回覆", description: "問題回報、附件與回覆通知", icon: "report" },
    { href: "/admin/testers", label: "測試員管理", description: "Beta 名單、權限與統計", icon: "spark" },
    { href: "/admin/testers/feedback", label: "測試心得看板", description: "貼文、留言與測試回饋", icon: "book" },
    { href: "/admin/moderation", label: "內容審查與停權", description: "安全事件與申訴處理", icon: "report" },
    { href: "/admin/pro-renewals", label: "Pro 續約與資格", description: "人工授予與續約處理", icon: "nova" },
  ] },
  { label: "AI 與用量", description: "模型、任務佇列、品質與點數", items: [
    { href: "/admin/ai", label: "AI 控制台", description: "Provider 健康與路由控制", icon: "nova" },
    { href: "/admin/ai-models", label: "模型與任務路由", description: "Provider、模型與 fallback", icon: "nova" },
    { href: "/admin/ai-jobs", label: "AI 背景工作", description: "佇列、重試與失敗任務", icon: "weekly" },
    { href: "/admin/ai-usage", label: "AI 用量與活躍 Pro", description: "額度、Nova 與使用趨勢", icon: "grades" },
    { href: "/admin/ai-question-converter", label: "題目互動化", description: "轉換任務與設定", icon: "question" },
  ] },
  { label: "教材與學習內容", description: "教材、影片、題庫與英文學習資源", items: [
    { href: "/admin/study-plans", label: "Nova Plan 規劃管理", description: "計畫、教材與會員限制", icon: "spark" },
    { href: "/admin/online-learning", label: "線上學習管理", description: "影片、課程與發布狀態", icon: "study" },
    { href: "/admin/content", label: "Content Studio", description: "教材內容與章節編輯", icon: "book" },
    { href: "/admin/reference-materials", label: "AI 參考資料", description: "上傳與分類參考檔案", icon: "archive" },
    { href: "/admin/question-banks", label: "題庫管理", description: "題庫、匯入與檢查", icon: "question" },
    { href: "/admin/previous-exams", label: "歷屆試題", description: "歷屆刷題與科目", icon: "weekly" },
    { href: "/admin/exam-vocabulary", label: "英文段考單字", description: "單字單元與匯入工作", icon: "study" },
    { href: "/admin/exam-hubs", label: "段考專區", description: "段考教材、題目與單字", icon: "grades" },
    { href: "/admin/weekly", label: "英文隨堂考", description: "範本、考試與題目", icon: "weekly" },
  ] },
  { label: "活動與競賽", description: "挑戰、PK 與段考衝刺活動", items: [
    { href: "/admin/challenges", label: "挑戰管理", description: "挑戰題庫與活動規則", icon: "challenge" },
    { href: "/admin/online-pk", label: "線上 PK", description: "賽場、房間與監控", icon: "duel" },
    { href: "/admin/exam-prep", label: "段考衝刺活動", description: "活動、匯入與發布", icon: "weekly" },
    { href: "/admin/exam-prep/analytics", label: "段考衝刺分析", description: "參與與學習成效", icon: "grades" },
    { href: "/admin/economy", label: "獎勵與促銷", description: "Nova、兌換碼與獎勵", icon: "shop" },
    { href: "/admin/giftbox", label: "禮物盒管理", description: "獎品機率與中獎紀錄", icon: "shop" },
    { href: "/admin/announcements", label: "公告管理", description: "首頁與站內公告", icon: "bell" },
  ] },
  { label: "監控與稽核", description: "效能、錯誤、資料與操作紀錄", items: [
    { href: "/admin/performance", label: "系統效能", description: "Web Vitals 與服務狀態", icon: "grades" },
    { href: "/admin/error-logs", label: "錯誤日誌", description: "錯誤追蹤與診斷", icon: "report" },
    { href: "/admin/audit", label: "操作稽核紀錄", description: "管理員操作與時間線", icon: "archive" },
  ] },
];

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const session = await getSession();
  if (!session) redirect("/login");
  if (!isAdminRole(session.user.role)) redirect("/dashboard");
  return <AdminShell groups={NAV_GROUPS} role={session.user.role}>{children}</AdminShell>;
}
