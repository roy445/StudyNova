"use client";

import Link from "next/link";
import { SymbolIcon, type SymbolName } from "@/components/Symbol";
import { useApi } from "@/lib/api";
import { isAdminRole } from "@/lib/is-admin";
import { NAV_GROUPS } from "@/app/admin/nav-sections";

type Feature = { href: string; icon: SymbolName; image?: string; title: string; description: string; tone: string; isNew?: boolean };

// 預留區：全站學生端功能都要有一張卡，連結到能正常運作的頁面。
// 學生端卡片（41 張）＋管理後台（僅管理員可見：總覽卡＋nav-sections.ts 的 46 個入口）。
const FEATURES: Feature[] = [
  { href: "/ielts", icon: "ielts", title: "IELTS 專區", description: "雅思聽力 Part 1–4 練習、核心單字與 VOA 每日聽力", tone: "sky" },
  { href: "/toeic", icon: "toeic", title: "TOEIC 專區", description: "多益聽力 Part 1–4 練習、核心單字與 VOA 每日聽力", tone: "violet" },
  { href: "/ai", icon: "nova", title: "Novi AI 助教", description: "提問、解析與執行學習操作", tone: "violet" },
  { href: "/study", icon: "study", title: "學習中心", description: "教材、AI 出題、錯題與單字", tone: "teal" },
  { href: "/english-reader", icon: "reader", image: "/brand/english-reader-feature.png", title: "英文雜誌閱讀器", description: "上傳英文雜誌、PDF 或句子，AI 分析單字並逐句朗讀高亮（PRO）", tone: "coral" },
  { href: "/vocabulary-overview", icon: "translate", title: "單字總覽", description: "A～Z、國中 2000 單、高中 7000 單，支援單字卡、朗讀與 AI", tone: "sky" },
  { href: "/ai-question-converter", icon: "convert", title: "AI 題目互動化", description: "PDF 題目先預覽，再建立互動題組", tone: "violet" },
  { href: "/ai-quiz", icon: "clipboard", title: "AI 測驗", description: "建立互動測驗並查看解析", tone: "violet" },
  { href: "/learning", icon: "book", title: "線上學習", description: "依章節閱讀課程與教材", tone: "blue" },
  { href: "/learning", icon: "play", image: "/brand/studynova-logo-square.png", title: "影片學習", description: "段考限時重點整理講解影片（Nova Pro／試看碼）", tone: "teal", isNew: true },
  { href: "/solve", icon: "camera", title: "拍照解題", description: "上傳題目取得步驟解析", tone: "teal" },
  { href: "/chemistry", icon: "science", title: "數學與自然", description: "公式、化學式與科學工具", tone: "amber" },
  { href: "/weekly", icon: "weekly", title: "每週小考", description: "完成週考並查看解析", tone: "amber" },
  { href: "/challenge", icon: "challenge", title: "好友挑戰", description: "與同學進行限時練習", tone: "coral" },
  { href: "/pk", icon: "duel", title: "線上 PK", description: "真人配對即時作答競賽", tone: "coral" },
  { href: "/online-pk", icon: "crown", title: "線上 PK 賽場", description: "線上 PK 賽場、配對、房間與即時對戰", tone: "coral" },
  { href: "/grades", icon: "grades", title: "成績分析", description: "查看成績、弱科與趨勢", tone: "blue" },
  { href: "/essay", icon: "pen", title: "作文批改", description: "取得文章結構與表達建議", tone: "teal" },
  { href: "/announcements", icon: "bell", title: "重要更新公告", description: "查看 v1.2.0 新功能、使用規則與詳細說明", tone: "violet" },
  { href: "/ai", icon: "spark", title: "新版 Novi 星旅", description: "固定式 AI 助教、個人化學習建議與透明等待", tone: "violet" },
  { href: "/dashboard", icon: "badge", title: "Nova 任務與獎勵", description: "完成簡單每日／每週任務，直接領取 Nova 與 XP", tone: "amber" },
  { href: "/introduce", icon: "home", title: "v1.2.0 更新介紹", description: "了解 StudyNova 的新功能與學習體驗", tone: "sky" },
  { href: "/compress", icon: "wrench", title: "智慧壓縮", description: "整理與壓縮學習檔案", tone: "sky" },
  { href: "/exam-prep", icon: "zap", title: "段考衝刺中心", description: "段考衝刺活動、題目練習與段考 PK 房", tone: "sky" },
  { href: "/exam-hubs", icon: "school", title: "段考專區", description: "依學校、學制與年級顯示目前開放的段考內容", tone: "teal" },
  { href: "/exam-vocabulary", icon: "tag", title: "段考總單字", description: "段考英文單字：單字卡、克漏字、綜合學習與模擬考", tone: "teal" },
  { href: "/learning-workspace", icon: "toolbox", title: "AI 教材工作區", description: "一份教材集中整理摘要、手繪講義、單字、測驗與複習", tone: "teal" },
  { href: "/study-plan", icon: "timer", title: "Nova Plan", description: "依真實學習紀錄建立個人化讀書安排", tone: "violet" },
  { href: "/learning-paths", icon: "target", title: "學習路徑", description: "依目標建立的學習路徑與進度", tone: "blue" },
  { href: "/review", icon: "check", title: "今日複習", description: "到期複習卡片，FSRS 依自評排好下一次複習", tone: "teal" },
  { href: "/study/wrong", icon: "question", title: "錯題本", description: "依錯題記錄重新作答，掌握度會隨作答更新", tone: "coral" },
  { href: "/invite", icon: "share", title: "邀請好友", description: "把連結傳給朋友，對方註冊後你們兩個都有獎勵", tone: "amber" },
  { href: "/report", icon: "report", title: "學習報告", description: "學習期間、正確率、錯題與弱點趨勢", tone: "blue" },
  { href: "/export", icon: "archive", title: "資料匯出", description: "匯出你的單字與學習資料", tone: "sky" },
  { href: "/profile", icon: "profile", title: "個人設定", description: "帳號、學習設定、會員資訊與方案額度", tone: "sky" },
  { href: "/previous-exams", icon: "file", title: "歷屆試題", description: "歷屆試題刷題與科目練習", tone: "blue" },
  { href: "/textbooks", icon: "database", title: "教材管理", description: "上傳與整理課本、講義與考卷", tone: "teal" },
  { href: "/updates", icon: "history", title: "更新紀錄", description: "新增功能、改善與修正紀錄", tone: "sky" },
  { href: "/teaching-room", icon: "users", title: "AI 教學小間", description: "AI 老師拆解觀念、即時黑板與課堂紀錄", tone: "violet" },
  { href: "/ai/jobs", icon: "clock", title: "AI 分析工作", description: "AI 分析工作的排隊與完成狀態", tone: "violet" },
  { href: "/tester/apply", icon: "vial", title: "成為測試員", description: "申請加入測試員，搶先體驗新功能並回報問題", tone: "violet" },
];

// 白卡＋彩色 icon 方塊（薄荷／天空藍／珊瑚／紫／藍／金棕），24px 圓角。
const iconTone: Record<string, string> = {
  teal: "bg-[#0E9F8A] text-white",
  sky: "bg-[#4AA8D8] text-white",
  coral: "bg-[#E85A4A] text-white",
  violet: "bg-[#8B5CF6] text-white",
  blue: "bg-[#0B6FA4] text-white",
  amber: "bg-[#B45309] text-white",
};

function FeatureCard({ feature, disabled, reserved }: { feature: Feature; disabled?: boolean; reserved?: boolean }) {
  return (
    <Link
      key={`${feature.href}:${feature.title}`}
      href={feature.href}
      aria-disabled={disabled}
      onClick={disabled ? (event) => event.preventDefault() : undefined}
      tabIndex={disabled ? -1 : undefined}
      className={`group flex min-h-[104px] items-center gap-2 rounded-3xl border border-[#E2E8F0] bg-white p-3 transition duration-150 hover:-translate-y-0.5 hover:border-[#0E9F8A] hover:shadow-[0_8px_24px_rgba(30,41,59,0.06)] focus:outline-none focus:ring-2 focus:ring-[#0E9F8A]/50 sm:min-h-[92px] sm:gap-3 sm:p-4 ${disabled ? " pointer-events-none border-dashed bg-[#F8FAFC] opacity-75" : ""}`}
    >
      <span className={`grid h-9 w-9 shrink-0 place-items-center overflow-hidden rounded-xl sm:h-11 sm:w-11 ${feature.image ? "bg-[#F4FAF9]" : iconTone[feature.tone] ?? iconTone.teal}`}>
        {feature.image ? <img src={feature.image} alt="" className="h-full w-full object-cover" /> : <SymbolIcon name={feature.icon} size={20} />}
      </span>
      <span className="min-w-0">
        <span className="flex items-center gap-1.5 text-xs font-bold text-[#1E293B] sm:text-sm">
          {feature.title}
          {disabled && <b className="rounded-full bg-[#E2E8F0] px-1.5 py-0.5 text-[8px] font-bold text-[#64748B]">尚未完成</b>}
          {reserved && !disabled && <b className="rounded-full bg-[#FEF3C7] px-1.5 py-0.5 text-[8px] font-bold text-[#92400E]">預留</b>}
          {feature.isNew && <b className="rounded-full bg-[#E85A4A] px-1.5 py-0.5 text-[8px] font-bold text-white">NEW</b>}
        </span>
        <span className="mt-1 block text-[10px] leading-4 text-muted sm:text-xs sm:leading-5">{feature.description}</span>
      </span>
      {!disabled && <span className="ml-auto hidden text-lg text-[#94A3B8] transition group-hover:translate-x-0.5 group-hover:text-[#0E9F8A] sm:block">→</span>}
    </Link>
  );
}

export default function FeaturesPage() {
  const me = useApi<{ user: { role: string } | null }>("/auth/me");
  // Zones are admin-only while they are unfinished. Defaults to non-admin
  // until /auth/me proves otherwise (fail closed).
  const isAdmin = isAdminRole(me.data?.user?.role);
  return (
    <main className="mx-auto w-full max-w-6xl py-1 sm:py-5">
      <header className="mb-4 border-b border-[#E2E8F0] pb-4">
        <p className="text-[11px] font-semibold uppercase tracking-[.22em] text-[#0B6FA4]/80">StudyNova</p>
        <h1 className="mt-1 text-2xl font-black tracking-tight text-[#1E293B] sm:text-3xl">功能總覽</h1>
        <p className="mt-1 text-sm text-muted">目前僅開放刷題（社會科）。以下功能尚未開放，僅作預留；點進卡片可以查看，正式開放後會再公告。</p>
      </header>
      <section aria-label="StudyNova 功能列表" className="grid grid-cols-2 gap-2 sm:grid-cols-2 sm:gap-3 lg:grid-cols-3">
        {FEATURES.map((feature) => {
          const closed = feature.href === "/ielts" || feature.href === "/toeic";
          const disabled = closed && !isAdmin;
          return <FeatureCard key={`${feature.href}:${feature.title}`} feature={feature} disabled={disabled} reserved={!closed} />;
        })}
      </section>

      {isAdmin && (
        <section aria-label="管理後台功能列表" className="mt-10">
          <header className="mb-4 border-b border-[#E2E8F0] pb-4">
            <p className="text-[11px] font-semibold uppercase tracking-[.22em] text-[#6D28D9]/80">Admin</p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-[#1E293B] sm:text-3xl">管理後台</h2>
            <p className="mt-1 text-sm text-muted">僅管理員可見；入口與後台左側導覽共用同一份清單（nav-sections.ts）</p>
          </header>
          <div className="mb-3 grid grid-cols-2 gap-2 sm:gap-3 lg:grid-cols-3">
            <FeatureCard feature={{ href: "/admin", icon: "admin", title: "管理後台總覽", description: "服務、使用者與待處理數量", tone: "violet" }} />
          </div>
          {NAV_GROUPS.map((group) => (
            <div key={group.label} className="mt-6">
              <h3 className="mb-2 text-sm font-extrabold text-[#1E293B]">{group.label}</h3>
              <p className="mb-3 text-xs text-muted">{group.description}</p>
              <div className="grid grid-cols-2 gap-2 sm:gap-3 lg:grid-cols-3">
                {group.items.map((item) => (
                  <FeatureCard key={item.href} feature={{ href: item.href, icon: item.icon, title: item.label, description: item.description ?? "", tone: "violet" }} />
                ))}
              </div>
            </div>
          ))}
        </section>
      )}
    </main>
  );
}
