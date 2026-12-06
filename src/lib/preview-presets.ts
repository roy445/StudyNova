/**
 * 預覽中心（/admin/preview）的預設清單：所有可以預覽的使用者頁面。
 * 純資料模組，不依賴 React，方便測試與共用。
 *
 * 沒有列進來的頁面（原因）：
 * - 動態內容頁（/announcements/:id、/learning/:subject/:chapter/:lesson、
 *   /exam-hubs/:id、/exam-prep/:id、/previous-exams/:id、/nova/:novaId、
 *   /materials/shared/:slug）：需要真實的 id，預設只列清單頁，
 *   在預覽內點連結就能進到內容頁，或用自訂網址輸入真實 id。
 * - /s/:slug：短網址，本身沒有畫面，只會轉址。
 * - /admin-access：維護期間管理員登入用的入口，不是使用者頁面。
 * - /tester/decision：測試員審核結果頁，需由審核連結進入。
 */

export type PreviewPreset = { label: string; path: string; note?: string };
export type PreviewPresetGroup = { label: string; description: string; items: PreviewPreset[] };

export const PREVIEW_PRESET_GROUPS: PreviewPresetGroup[] = [
  {
    label: "訪客頁面",
    description: "不用登入就能看的頁面",
    items: [
      { label: "首頁", path: "/" },
      { label: "登入", path: "/login", note: "已登入會直接進儀表板" },
      { label: "註冊", path: "/register" },
      { label: "忘記密碼", path: "/reset-password" },
      { label: "介紹", path: "/introduce" },
      { label: "常見問題", path: "/faq" },
      { label: "隱私條款", path: "/privacy" },
      { label: "使用條款", path: "/terms" },
      { label: "回報問題", path: "/support" },
      { label: "測試員", path: "/tester" },
      { label: "測試員申請", path: "/tester/apply" },
      { label: "測試員註冊", path: "/tester/register" },
    ],
  },
  {
    label: "登入後頁面",
    description: "登入後才看得到的頁面（預覽用管理員帳號登入）",
    items: [
      { label: "儀表板", path: "/dashboard" },
      { label: "公告", path: "/announcements" },
      { label: "邀請好友", path: "/invite" },
      { label: "個人設定", path: "/profile" },
      { label: "功能總覽", path: "/features" },
      { label: "新手導覽", path: "/onboarding", note: "已完成導覽會直接進儀表板" },
    ],
  },
  {
    label: "AI 與學習",
    description: "Novi、閱讀、單字、計畫與學習工具",
    items: [
      { label: "Novi AI 助教", path: "/ai" },
      { label: "AI 題目互動化", path: "/ai-question-converter" },
      { label: "AI 測驗", path: "/ai-quiz" },
      { label: "AI 工作", path: "/ai/jobs" },
      { label: "線上學習", path: "/learning" },
      { label: "學習路徑", path: "/learning-paths" },
      { label: "學習工作區", path: "/learning-workspace" },
      { label: "英文雜誌閱讀器", path: "/english-reader" },
      { label: "作文批改", path: "/essay" },
      { label: "拍照解題", path: "/solve" },
      { label: "教學室", path: "/teaching-room" },
      { label: "學習中心", path: "/study" },
      { label: "錯題複習", path: "/review" },
      { label: "錯題本", path: "/study/wrong" },
      { label: "單字總覽", path: "/vocabulary-overview" },
      { label: "英文段考單字", path: "/exam-vocabulary" },
      { label: "讀書計畫", path: "/study-plan" },
      { label: "今日計畫", path: "/study-plan/today" },
      { label: "計畫行事曆", path: "/study-plan/calendar" },
      { label: "建立計畫", path: "/study-plan/create" },
      { label: "計畫教材", path: "/study-plan/materials" },
      { label: "計畫設定", path: "/study-plan/settings" },
      { label: "計畫分析", path: "/study-plan/analysis" },
      { label: "課本", path: "/textbooks" },
      { label: "成績分析", path: "/grades" },
      { label: "數學與自然", path: "/chemistry" },
      { label: "智慧壓縮", path: "/compress" },
      { label: "匯出", path: "/export" },
      { label: "報告", path: "/report" },
      { label: "更新", path: "/updates" },
    ],
  },
  {
    label: "考試與活動",
    description: "段考、隨堂考、挑戰與 PK",
    items: [
      { label: "段考專區", path: "/exam-hubs" },
      { label: "段考衝刺", path: "/exam-prep" },
      { label: "歷屆試題", path: "/previous-exams" },
      { label: "每週小考", path: "/weekly" },
      { label: "好友挑戰", path: "/challenge" },
      { label: "線上 PK", path: "/online-pk" },
      { label: "線上 PK（配對）", path: "/pk" },
    ],
  },
  {
    label: "特殊預覽",
    description: "只有在特定狀態才出現的畫面，用專用預覽呈現",
    items: [
      { label: "維護畫面", path: "/admin/preview/maintenance", note: "管理員專用預覽，用目前的維護設定呈現" },
      { label: "禮物盒", path: "/admin/preview/giftbox", note: "使用者端抽獎畫面預覽，不會真的發放" },
      { label: "禮物盒管理（後台・含試播）", path: "/admin/giftbox", note: "後台的禮物盒管理與試播動畫" },
    ],
  },
];

/** 預覽 iframe 的網址：只在選了節慶主題時加上 previewFestival 參數。 */
export function buildPreviewSrc(path: string, festival: string | null): string {
  if (!festival || festival === "default") return path;
  const separator = path.includes("?") ? "&" : "?";
  return `${path}${separator}previewFestival=${encodeURIComponent(festival)}`;
}
