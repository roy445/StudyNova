"use client";

import { Suspense, useEffect, useRef, useState } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { Badge, Button, Card, EmptyState, Select, Skeleton, useToast } from "@/components/ui";
import { apiPost, useApi } from "@/lib/api";
import { AIStudyWorkspace, MaterialsPanel, NotesPanel, OcrPanel } from "@/features/study/panels-a";
import { QuizPanel, WrongPanel } from "@/features/study/panels-b";
import { FocusPanel, MyVocabularyPanel, QuickMemoryPanel, SentencesPanel, VoicePanel, VisualNotesPanel, WordLibraryPanel, WordsPanel } from "@/features/study/panels-c";
import { learningSubjects } from "@/content/learning/ch1";

const MORE_TOOLS = [
  { key: "one-page", label: "考前一頁紙", icon: "▤", description: "把重點整理成一頁" },
  { key: "materials", label: "教材", icon: "▦", description: "管理與閱讀教材" },
  { key: "english-reader", label: "英文閱讀器", icon: "🔊", description: "PRO・文章分析與逐句朗讀" },
  { key: "ocr", label: "圖片 OCR", icon: "▧", description: "從圖片辨識內容" },
  { key: "visual-notes", label: "重點心智圖", icon: "✦", description: "把內容整理成視覺重點" },
  { key: "voice", label: "錄音", icon: "◉", description: "用語音複習" },
  { key: "focus", label: "專注計時", icon: "◷", description: "記錄專注學習時間" },
  { key: "notes", label: "筆記", icon: "▤", description: "整理自己的學習筆記" },
];

function OnePagePanel() {
  const toast = useToast();
  const modes = useApi<{ policies: Array<{ mode: string; label: string }> }>("/exam-modes");
  const [mode, setMode] = useState("general");
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<{ note: { id: string; title: string }; sections: Array<{ subject: string; bullets: string[] }>; evidence: Record<string, number> } | null>(null);
  async function generate() {
    setBusy(true);
    try { const res = await apiPost<typeof result>("/learning/one-page", { title: `考前一頁紙・${modes.data?.policies.find((item) => item.mode === mode)?.label ?? mode}`, examMode: mode }); setResult(res); toast.push("success", "考前一頁紙已產生並保存到我的筆記"); } catch (err) { toast.push("error", err instanceof Error ? err.message : "產生失敗"); } finally { setBusy(false); }
  }
  return <Card title="📄 產生考前一頁紙" subtitle="Novi 只會從你的錯題、單字、教材與成績挑出最值得看的內容，並保存到我的筆記。" action={<Select value={mode} onChange={(e) => setMode(e.target.value)} className="!w-auto !py-1.5 text-xs">{(modes.data?.policies ?? [{ mode: "general", label: "一般練習" }]).map((item) => <option key={item.mode} value={item.mode}>{item.label}</option>)}</Select>}>
    <Button loading={busy} onClick={generate}>✨ 產生並保存</Button>
    {result && <div className="mt-3 space-y-3">{result.sections.map((section) => <div key={section.subject} className="glass-soft rounded-xl p-3"><p className="font-semibold text-[#7dd3fc]">{section.subject}</p><ul className="mt-1 list-disc space-y-1 pl-5 text-xs leading-5">{section.bullets.map((bullet) => <li key={bullet}>{bullet}</li>)}</ul></div>)}<p className="text-[10px] text-muted">資料依據：錯題 {result.evidence.wrong} 筆・單字 {result.evidence.vocabulary} 筆・教材 {result.evidence.materials} 份・成績 {result.evidence.grades} 筆；已保存筆記：{result.note.title}</p></div>}
  </Card>;
}

function StudyInner() {
  const params = useSearchParams();
  const centerControl = useApi<{ status: "enabled" | "repairing" | "disabled"; message: string }>("/learning/center-control");
  const examHubs = useApi<{ hubs: Array<{ id: string; name: string; examNumber: string; closeAt: string | null }> }>("/exam-hubs/available");
  const previousExams = useApi<{ collections: Array<{ id: string; title: string; examType: string; year: number; subjects: Array<{ id: string; subjectName: string; questionCount: number }> }> }>("/previous-exams/available");
  const requestedTab = params.get("tab");
  const [tab, setTab] = useState(requestedTab === "ai-generate" ? "quiz" : requestedTab === "timeline" || requestedTab === "plan" || !requestedTab ? "workspace" : requestedTab);
  const [autoGenerate, setAutoGenerate] = useState(params.get("tab") === "ai-generate");
  const contentRef = useRef<HTMLDivElement>(null);
  const firstRender = useRef(true);

  useEffect(() => {
    if (firstRender.current) {
      firstRender.current = false;
      return;
    }
    const frame = window.requestAnimationFrame(() => contentRef.current?.scrollIntoView({ behavior: "smooth", block: "start" }));
    return () => window.cancelAnimationFrame(frame);
  }, [tab]);

  if (centerControl.data && centerControl.data.status !== "enabled") return <Card title={centerControl.data.status === "repairing" ? "🛠️ 學習中心修復中" : "🔒 學習中心目前關閉"} subtitle="為避免資料在維護期間不完整，暫時不能使用學習中心功能。"><div className="rounded-2xl border border-amber-300/25 bg-amber-300/[0.06] p-5 text-sm leading-7 text-amber-50">{centerControl.data.message}<br />請稍後再回來查看。</div></Card>;

  return (
    <div className="space-y-4">
      <Link href="/learning" className="learning-hero-link group block overflow-hidden rounded-[2rem] border-2 border-cyan-300/45 bg-[radial-gradient(circle_at_85%_15%,rgba(55,211,255,.35),transparent_34%),radial-gradient(circle_at_8%_100%,rgba(124,92,255,.3),transparent_42%),linear-gradient(135deg,rgba(8,28,58,.98),rgba(32,25,78,.94))] p-6 shadow-[0_0_34px_rgba(55,211,255,.2)] transition hover:-translate-y-0.5 hover:border-cyan-200/80 hover:shadow-[0_0_48px_rgba(55,211,255,.34)] sm:p-8">
        <div className="flex min-h-44 items-center justify-between gap-6 sm:min-h-56">
          <div className="relative z-10 max-w-2xl"><div className="mb-3 flex flex-wrap items-center gap-2"><Badge tone="cyan">StudyNova Learning</Badge><Badge tone="gold">推薦入口</Badge></div><h1 className="text-3xl font-black tracking-tight text-white sm:text-5xl">📚 線上學習</h1><p className="mt-4 max-w-xl text-sm leading-7 text-slate-200 sm:text-base">進入互動課程、詳細知識、比較表、AI 問答與隨堂練習。從這裡開始你的完整學習路線。</p><span className="mt-6 inline-flex items-center rounded-xl bg-gradient-to-r from-cyan-300 to-violet-400 px-5 py-3 text-sm font-black text-slate-950 shadow-[0_0_22px_rgba(55,211,255,.45)]">立即開始線上學習 <span className="ml-2 transition group-hover:translate-x-1">→</span></span></div>
          <div className="hidden select-none text-[9rem] opacity-25 drop-shadow-[0_0_30px_rgba(55,211,255,.9)] sm:block">✦</div>
        </div>
      </Link>
      <header className="space-y-1">
        <h1 className="text-xl font-bold sm:text-2xl">學習專區</h1>
        <p className="text-xs text-muted sm:text-sm">線上課程、教材、OCR、測驗、錯題、單字、句子、錄音與專注計時，全部在同一個地方。</p>
      </header>

      {examHubs.data?.hubs.length ? <Link href={`/exam-hubs/${examHubs.data.hubs[0].id}`} className="group block overflow-hidden rounded-[1.75rem] border-2 border-[#ffc857]/65 bg-[radial-gradient(circle_at_85%_15%,rgba(255,200,87,.3),transparent_35%),linear-gradient(135deg,rgba(52,27,72,.98),rgba(8,28,58,.98))] p-5 shadow-[0_0_32px_rgba(255,200,87,.17)] transition hover:-translate-y-0.5 hover:shadow-[0_0_48px_rgba(255,200,87,.3)]"><div className="flex flex-wrap items-center justify-between gap-4"><div><div className="flex flex-wrap items-center gap-2"><Badge tone="gold">限時段考考題專區</Badge><Badge tone="rose">現在開放</Badge></div><h2 className="mt-2 text-xl font-black text-white sm:text-2xl">{examHubs.data.hubs[0].name}</h2><p className="mt-1 text-sm text-slate-200">{examHubs.data.hubs[0].examNumber}・計時作答、完成後留下個人紀錄。</p></div><span className="rounded-xl bg-[#ffc857] px-4 py-2.5 text-sm font-black text-slate-950">立即作答 →</span></div></Link> : null}
      {previousExams.data?.collections.length ? <Link href="/previous-exams" className="group block overflow-hidden rounded-[1.75rem] border-2 border-violet-300/70 bg-[radial-gradient(circle_at_85%_15%,rgba(167,139,250,.35),transparent_35%),linear-gradient(135deg,rgba(58,35,98,.98),rgba(8,28,58,.98))] p-5 shadow-[0_0_34px_rgba(167,139,250,.2)] transition hover:-translate-y-0.5 hover:border-violet-200 hover:shadow-[0_0_52px_rgba(167,139,250,.35)]"><div className="flex flex-wrap items-center justify-between gap-4"><div><div className="flex flex-wrap items-center gap-2"><Badge tone="cyan">學測主打功能</Badge><Badge tone="rose">現在開放</Badge></div><h2 className="mt-2 text-xl font-black text-white sm:text-2xl">歷屆學測刷題專區</h2><p className="mt-1 text-sm text-slate-200">{previousExams.data.collections.map((item) => `${item.year} 年 ${item.examType}`).join("、")}・{previousExams.data.collections.reduce((total, item) => total + item.subjects.length, 0)} 個科目可練習。</p></div><span className="rounded-xl bg-violet-200 px-4 py-2.5 text-sm font-black text-violet-950">立即刷題 →</span></div></Link> : null}

      <div className="grid grid-cols-2 gap-2 sm:gap-3 lg:grid-cols-4">
        <button type="button" onClick={() => setTab("workspace")} className="group col-span-2 flex items-center justify-between rounded-2xl border-2 border-cyan-300/50 bg-[radial-gradient(circle_at_85%_15%,rgba(55,211,255,.28),transparent_35%),linear-gradient(135deg,rgba(9,56,82,.34),rgba(7,22,42,.92))] p-4 text-left transition hover:-translate-y-0.5 hover:border-cyan-200/80 sm:p-5"><div><span className="text-xs font-bold uppercase tracking-[.2em] text-cyan-200">工作區主入口</span><h2 className="mt-1 text-xl font-black text-white sm:text-2xl">StudyNova AI 教材工作區</h2><p className="mt-1 text-xs leading-5 text-slate-200 sm:text-sm">一份教材，整理重點、手繪講義、單字、測驗與複習</p><p className="mt-3 text-xs font-semibold text-cyan-200">開啟工作區 →</p></div><span className="text-5xl opacity-80 sm:text-6xl">✦</span></button>
        <Link href="/learning" className="group rounded-2xl border border-cyan-300/30 bg-cyan-300/[0.06] p-3 transition hover:-translate-y-0.5 hover:border-cyan-200/70 sm:p-4"><span className="text-2xl sm:text-3xl">📚</span><h2 className="mt-1.5 font-black sm:mt-2">繼續學習</h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">回到線上課程</p></Link>
        <button type="button" onClick={() => setTab("ocr")} className="group rounded-2xl border border-emerald-300/35 bg-emerald-300/[0.06] p-3 text-left transition hover:-translate-y-0.5 hover:border-emerald-200/75 sm:p-4"><span className="text-2xl sm:text-3xl">▧</span><h2 className="mt-1.5 font-black sm:mt-2">圖片 OCR</h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">拍照辨識講義與題目</p></button>
        <Link href="/english-reader" className="group col-span-2 rounded-2xl border-2 border-cyan-300/40 bg-cyan-300/[0.07] p-3 transition hover:-translate-y-0.5 hover:border-cyan-200/80 sm:p-4"><span className="text-2xl sm:text-3xl">🔊</span><h2 className="mt-1.5 font-black sm:mt-2">英文閱讀器 <Badge tone="gold">PRO</Badge></h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">上傳雜誌、PDF 或句子，分析單字並逐句朗讀高亮</p></Link>
        <button type="button" onClick={() => { setTab("quiz"); setAutoGenerate(false); }} className="group rounded-2xl border border-amber-300/30 bg-amber-300/[0.05] p-3 text-left transition hover:-translate-y-0.5 hover:border-amber-200/70 sm:p-4"><span className="text-2xl sm:text-3xl">✓</span><h2 className="mt-1.5 font-black sm:mt-2">練習與單字</h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">測驗與錯題複習</p></button>
        <Link href="/ai-question-converter" className="group col-span-2 rounded-2xl border border-fuchsia-300/35 bg-fuchsia-300/[0.06] p-3 transition hover:-translate-y-0.5 hover:border-fuchsia-200/75 sm:p-4"><span className="text-2xl sm:text-3xl">🧩</span><h2 className="mt-1.5 font-black sm:mt-2">AI 題目互動化</h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">上傳含答案的 PDF，先預覽再建立互動題組</p></Link>
        <button type="button" onClick={() => setTab("more")} className="group rounded-2xl border border-white/15 bg-white/[0.03] p-3 text-left transition hover:-translate-y-0.5 hover:border-white/35 sm:p-4"><span className="text-2xl sm:text-3xl">⋯</span><h2 className="mt-1.5 font-black sm:mt-2">更多功能</h2><p className="mt-1 text-[11px] leading-4 text-muted sm:text-xs">筆記、專注與工具</p></button>
      </div>

      {tab === "more" && <Card title="更多功能" subtitle="常用功能已放在上方，其他工具集中收在這裡。"><div className="grid grid-cols-2 gap-2 sm:grid-cols-2 lg:grid-cols-4">{MORE_TOOLS.map((tool) => <button type="button" key={tool.key} onClick={() => setTab(tool.key)} className="rounded-2xl border border-[var(--line)] bg-white/[.025] p-2.5 text-left transition hover:border-cyan-300/40 sm:p-3"><span className="text-xl sm:text-2xl">{tool.icon}</span><p className="mt-1.5 text-xs font-bold sm:mt-2 sm:text-sm">{tool.label}</p><p className="mt-1 text-[10px] leading-4 text-muted sm:text-xs">{tool.description}</p></button>)}</div></Card>}

      <div ref={contentRef} className={`scroll-mt-24 scroll-mb-24 pb-[calc(5rem+env(safe-area-inset-bottom))] ${tab === "words" || tab === "word-library" || tab === "my-vocabulary" || tab === "visual-notes" ? "study-vocabulary-fullbleed" : ""}`}>
        {tab === "workspace" && <AIStudyWorkspace onNavigate={setTab} />}
        {tab === "online-courses" && <OnlineCoursesPanel />}
        {tab === "one-page" && <OnePagePanel />}
        {tab === "materials" && <MaterialsPanel />}
        {tab === "english-reader" && <EnglishReaderEntry />}
        {tab === "ocr" && <OcrPanel />}
        {tab === "quiz" && <QuizPanel key={autoGenerate ? "ai-generate" : "quiz"} autoGenerate={autoGenerate} />}
        {tab === "wrong" && <WrongPanel />}
        {tab === "words" && <WordsPanel />}
        {tab === "visual-notes" && <VisualNotesPanel />}
        {tab === "word-library" && <WordLibraryPanel />}
        {tab === "my-vocabulary" && <MyVocabularyPanel />}
        {tab === "quick-memory" && <QuickMemoryPanel />}
        {tab === "sentences" && <SentencesPanel />}
        {tab === "voice" && <VoicePanel />}
        {tab === "focus" && <FocusPanel />}
        {tab === "notes" && <NotesPanel />}
      </div>
    </div>
  );
}

function EnglishReaderEntry() {
  return <Card title="🔊 英文閱讀分析室" subtitle="英文雜誌、PDF、圖片或文字都可以交給 PRO 閱讀器分析。"><Link href="/english-reader" className="inline-flex rounded-xl bg-gradient-to-r from-[#7c5cff] to-[#37d3ff] px-4 py-3 text-sm font-bold text-white">開啟英文閱讀器 →</Link></Card>;
}
function OnlineCoursesPanel() {
  return <Card title="📚 線上學習" subtitle="從學習專區直接進入互動教材、詳細知識、AI 問答與課後練習。">
    <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      {learningSubjects.map((subject) => subject.status === "PUBLISHED" ? <Link key={subject.slug} href={`/learning/${subject.slug}`} className="group rounded-2xl border border-cyan-300/20 bg-cyan-300/[0.04] p-4 transition hover:-translate-y-0.5 hover:border-cyan-300/50">
        <div className="flex items-start justify-between gap-3"><span className="text-3xl">{subject.icon}</span><Badge tone="cyan">{subject.statusLabel}</Badge></div>
        <h3 className="mt-3 font-bold">{subject.title}</h3><p className="mt-1 text-xs leading-5 text-muted">{subject.subtitle}</p><p className="mt-3 text-xs font-semibold text-cyan-200">開始課程 →</p>
      </Link> : <div key={subject.slug} className="rounded-2xl border border-[var(--line)] p-4 opacity-70"><span className="text-3xl grayscale">{subject.icon}</span><h3 className="mt-3 font-bold">{subject.title}</h3><p className="mt-1 text-xs text-muted">{subject.statusLabel}</p></div>)}
    </div>
  </Card>;
}

export default function StudyPage() {
  return (
    <Suspense fallback={<p className="text-sm text-muted">載入中…</p>}>
      <StudyInner />
    </Suspense>
  );
}
