"use client";
import { useMemo, useState } from "react";
import Link from "next/link";
import { apiDelete, apiPost, errorMessage, useApi } from "@/lib/api";
import { Badge, Button, Card, EmptyState, Field, Input, Progress, Select, Textarea, useToast } from "@/components/ui";

type PathSummary = {
  id: string;
  goal: string;
  subject: string;
  level: string;
  status: string;
  summary: string;
  totalModules: number;
  doneModules: number;
  createdAt: string;
  completedAt: string | null;
};

type ModuleRow = {
  id: string;
  pathId: string;
  parentModuleId: string | null;
  orderIndex: number;
  title: string;
  objective: string;
  summary: string;
  lesson: string;
  keyPoints: string[];
  flashcards: Array<{ front: string; back: string }>;
  questionIds: string[];
  status: "locked" | "current" | "done";
  estimatedMinutes: number;
  completedAt: string | null;
  createdAt: string;
};

type QuestionRow = {
  id: string;
  stem: string;
  options: string[];
  answer: string[];
  explanation: string;
  type: string;
  topic: string;
};

type PathDetail = { path: PathSummary; modules: ModuleRow[]; questions: QuestionRow[] };

const statusBadge = (status: ModuleRow["status"]) => {
  if (status === "done") return <Badge tone="green">已完成</Badge>;
  if (status === "current") return <Badge tone="cyan">現在學這個</Badge>;
  return <Badge tone="muted">未解鎖</Badge>;
};

export default function LearningPathsPage() {
  const toast = useToast();
  const list = useApi<{ paths: PathSummary[] }>("/learning-paths");
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const detail = useApi<PathDetail>(selectedId ? `/learning-paths/${selectedId}` : null, [selectedId]);
  const [goal, setGoal] = useState("");
  const [subject, setSubject] = useState("");
  const [level, setLevel] = useState("senior");
  const [moduleCount, setModuleCount] = useState("6");
  const [creating, setCreating] = useState(false);
  const [selectedModuleId, setSelectedModuleId] = useState<string | null>(null);
  const [flipped, setFlipped] = useState<Record<string, boolean>>({});
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState("");
  const [deepDiveFocus, setDeepDiveFocus] = useState("");

  const selectedPath = detail.data?.path ?? null;
  const modules = useMemo(() => detail.data?.modules ?? [], [detail.data]);
  const selectedModule = modules.find((module) => module.id === selectedModuleId)
    ?? modules.find((module) => module.status === "current")
    ?? modules[0]
    ?? null;
  const moduleQuestions = useMemo(
    () => (detail.data?.questions ?? []).filter((question) => selectedModule?.questionIds.includes(question.id)),
    [detail.data, selectedModule],
  );

  async function createPath() {
    if (!goal.trim()) { toast.push("error", "請先寫下你的學習目標。"); return; }
    setCreating(true);
    try {
      const created = await apiPost<{ path: PathSummary }>("/learning-paths", {
        goal: goal.trim(),
        subject: subject.trim(),
        level,
        moduleCount: Number(moduleCount),
      });
      toast.push("success", "學習路徑已建立，AI 正在為你安排單元順序。");
      setGoal("");
      setSubject("");
      await list.reload();
      setSelectedId(created.path.id);
      setSelectedModuleId(null);
    } catch (error) { toast.push("error", errorMessage(error)); }
    finally { setCreating(false); }
  }

  async function refreshDetail() {
    await detail.reload();
  }

  async function generateModule(module: ModuleRow) {
    setBusy(`generate:${module.id}`);
    try {
      await apiPost(`/learning-paths/${selectedId}/modules/${module.id}/generate`, {});
      toast.push("success", "單元內容已產生，開始學習吧。");
      await refreshDetail();
    } catch (error) { toast.push("error", errorMessage(error)); }
    finally { setBusy(""); }
  }

  async function completeModule(module: ModuleRow) {
    setBusy(`complete:${module.id}`);
    try {
      const result = await apiPost<{ nextModuleId: string | null }>(`/learning-paths/${selectedId}/modules/${module.id}/complete`, {});
      toast.push("success", result.nextModuleId ? "完成！下一個單元已經解鎖。" : "整條學習路徑完成了，太厲害了！");
      setSelectedModuleId(result.nextModuleId);
      await refreshDetail();
      await list.reload();
    } catch (error) { toast.push("error", errorMessage(error)); }
    finally { setBusy(""); }
  }

  async function deepDive(module: ModuleRow) {
    if (!deepDiveFocus.trim()) { toast.push("error", "請輸入想深入探索的主題。"); return; }
    setBusy(`dive:${module.id}`);
    try {
      const result = await apiPost<{ module: ModuleRow }>(`/learning-paths/${selectedId}/modules/${module.id}/deep-dive`, { focus: deepDiveFocus.trim() });
      setDeepDiveFocus("");
      setSelectedModuleId(result.module.id);
      toast.push("success", "已建立深入探索單元，正在為你準備內容。");
      await refreshDetail();
      await generateModule(result.module);
    } catch (error) { toast.push("error", errorMessage(error)); }
    finally { setBusy(""); }
  }

  async function deletePath(path: PathSummary) {
    if (!window.confirm(`確定要刪除「${path.goal}」這條學習路徑嗎？已完成的單元紀錄也會一起刪除。`)) return;
    try {
      await apiDelete(`/learning-paths/${path.id}`);
      toast.push("success", "學習路徑已刪除。");
      if (selectedId === path.id) setSelectedId(null);
      await list.reload();
    } catch (error) { toast.push("error", errorMessage(error)); }
  }

  if (selectedId && selectedPath) {
    const done = modules.filter((module) => module.status === "done").length;
    return (
      <div className="space-y-6 pb-24">
        <div className="flex flex-wrap items-center gap-3">
          <Button variant="ghost" onClick={() => { setSelectedId(null); setSelectedModuleId(null); void list.reload(); }}>← 回到我的學習路徑</Button>
          <Link href="/study-plan" className="text-sm text-cyan-200 underline underline-offset-4">每日讀書計畫 →</Link>
        </div>
        <header className="rounded-[2rem] border border-cyan-300/20 bg-gradient-to-br from-slate-900 to-slate-800 p-6 sm:p-8">
          <Badge tone="cyan">學習路徑</Badge>
          <h1 className="mt-3 text-2xl font-black tracking-tight sm:text-3xl">{selectedPath.goal}</h1>
          <p className="mt-2 text-sm text-muted">
            {selectedPath.subject || "綜合"}・{selectedPath.level === "junior" ? "國中" : selectedPath.level === "senior" ? "高中" : "未指定程度"}
            ・{selectedPath.status === "completed" ? "已完成" : "進行中"}
          </p>
          <div className="mt-4"><Progress value={done} max={Math.max(1, modules.length)} tone="cyan" /></div>
          <p className="mt-2 text-xs text-muted">已完成 {done} / {modules.length} 個單元{selectedPath.status === "completed" ? "，整條路徑完成了！" : "，跟著順序一個一個學下去。"}</p>
          {selectedPath.summary && <p className="mt-4 rounded-2xl border border-white/10 bg-black/20 p-4 text-sm leading-7 text-slate-200">目前為止學過：{selectedPath.summary}</p>}
        </header>
        {detail.loading && <p className="text-sm text-muted">正在載入路徑內容…</p>}
        {detail.error && <p className="text-sm text-rose-300">{detail.error}</p>}
        <section>
          <h2 className="mb-3 text-xl font-bold">單元順序</h2>
          <div className="space-y-2">
            {modules.map((module, index) => (
              <button
                key={module.id}
                type="button"
                onClick={() => setSelectedModuleId(module.id)}
                className={`flex w-full items-start gap-3 rounded-2xl border p-4 text-left transition ${selectedModule?.id === module.id ? "border-cyan-300/60 bg-cyan-300/10" : "border-white/10 bg-white/[0.03] hover:border-white/25"}`}
              >
                <span className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-white/10 text-sm font-black">{module.parentModuleId ? "↳" : index + 1}</span>
                <span className="min-w-0 flex-1">
                  <span className="flex flex-wrap items-center gap-2">
                    <b className="text-sm sm:text-base">{module.title}</b>
                    {module.parentModuleId && <Badge tone="gold">深入探索</Badge>}
                    {statusBadge(module.status)}
                  </span>
                  <span className="mt-1 block text-xs leading-5 text-muted">{module.objective}</span>
                  <span className="mt-1 block text-[11px] text-muted">約 {module.estimatedMinutes} 分鐘</span>
                </span>
              </button>
            ))}
          </div>
        </section>
        {selectedModule && (
          <Card title={selectedModule.title} subtitle={selectedModule.objective}>
            <div className="space-y-5">
              {selectedModule.status === "locked" && <p className="text-sm leading-6 text-muted">這個單元還沒解鎖。請先完成前面的單元，路徑會一步一步帶你往前走。</p>}
              {selectedModule.status !== "locked" && !selectedModule.lesson && (
                <div className="space-y-3">
                  <p className="text-sm leading-6 text-muted">這個單元的教材還沒產生。AI 會根據你前面學過的內容來寫，絕不重複教過的主題。</p>
                  <Button loading={busy === `generate:${selectedModule.id}`} onClick={() => void generateModule(selectedModule)}>產生單元內容</Button>
                </div>
              )}
              {selectedModule.lesson && (
                <>
                  <div className="whitespace-pre-wrap rounded-2xl border border-white/10 bg-black/20 p-4 text-sm leading-7 text-slate-100">{selectedModule.lesson}</div>
                  {selectedModule.keyPoints.length > 0 && (
                    <div>
                      <h3 className="text-sm font-bold">關鍵概念</h3>
                      <ul className="mt-2 list-disc space-y-1 pl-5 text-sm leading-6 text-slate-200">
                        {selectedModule.keyPoints.map((point) => <li key={point}>{point}</li>)}
                      </ul>
                    </div>
                  )}
                  {selectedModule.flashcards.length > 0 && (
                    <div>
                      <h3 className="text-sm font-bold">記憶卡（點一下翻面）</h3>
                      <div className="mt-2 grid gap-2 sm:grid-cols-2">
                        {selectedModule.flashcards.map((card, cardIndex) => {
                          const key = `${selectedModule.id}:${cardIndex}`;
                          const isFlipped = flipped[key];
                          return (
                            <button key={key} type="button" onClick={() => setFlipped((prev) => ({ ...prev, [key]: !prev[key] }))} className="min-h-24 rounded-2xl border border-violet-300/30 bg-violet-500/10 p-4 text-left">
                              <span className="text-[11px] font-bold text-violet-200">{isFlipped ? "答案" : "問題"}</span>
                              <span className="mt-1 block text-sm leading-6">{isFlipped ? card.back : card.front}</span>
                            </button>
                          );
                        })}
                      </div>
                    </div>
                  )}
                  {moduleQuestions.length > 0 && (
                    <div>
                      <h3 className="text-sm font-bold">練習題</h3>
                      <div className="mt-2 space-y-4">
                        {moduleQuestions.map((question, questionIndex) => {
                          const picked = answers[question.id];
                          const answered = Boolean(picked);
                          const correct = answered && question.answer.includes(picked);
                          return (
                            <div key={question.id} className="rounded-2xl border border-white/10 bg-black/20 p-4">
                              <p className="text-sm font-semibold leading-6">Q{questionIndex + 1}．{question.stem}</p>
                              <div className="mt-3 grid gap-2">
                                {question.options.map((option) => {
                                  const isAnswer = question.answer.includes(option);
                                  const isPicked = picked === option;
                                  return (
                                    <button
                                      key={option}
                                      type="button"
                                      disabled={answered}
                                      onClick={() => setAnswers((prev) => ({ ...prev, [question.id]: option }))}
                                      className={`rounded-xl border px-3 py-2 text-left text-sm transition ${answered && isAnswer ? "border-green-400/60 bg-green-400/10 text-green-100" : answered && isPicked ? "border-rose-400/60 bg-rose-400/10 text-rose-100" : "border-white/15 bg-white/[0.03] hover:border-white/30"}`}
                                    >
                                      {option}
                                    </button>
                                  );
                                })}
                              </div>
                              {answered && (
                                <div className="mt-3 text-sm leading-6">
                                  <p className={correct ? "font-bold text-green-300" : "font-bold text-rose-300"}>{correct ? "答對了！" : `答錯了，正確答案是：${question.answer.join("、")}`}</p>
                                  {question.explanation && <p className="mt-1 text-slate-300">{question.explanation}</p>}
                                </div>
                              )}
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  )}
                  {selectedModule.status === "current" && (
                    <Button loading={busy === `complete:${selectedModule.id}`} onClick={() => void completeModule(selectedModule)}>我學完了，標記完成 →</Button>
                  )}
                  {selectedModule.status === "done" && (
                    <div className="rounded-2xl border border-amber-200/20 bg-amber-200/5 p-4">
                      <h3 className="text-sm font-bold">想再挖深一點嗎？</h3>
                      <p className="mt-1 text-xs leading-5 text-muted">輸入這個單元裡想深入的主題，AI 會為你開一個深入探索單元，只聚焦在這個主題上。</p>
                      <div className="mt-3 flex flex-col gap-2 sm:flex-row">
                        <Input value={deepDiveFocus} onChange={(event) => setDeepDiveFocus(event.target.value)} placeholder="例如：現在完成式的用法" />
                        <Button loading={busy === `dive:${selectedModule.id}`} disabled={!deepDiveFocus.trim()} onClick={() => void deepDive(selectedModule)}>深入探索</Button>
                      </div>
                    </div>
                  )}
                </>
              )}
            </div>
          </Card>
        )}
      </div>
    );
  }

  return (
    <div className="space-y-6 pb-24">
      <header className="rounded-[2rem] border border-cyan-300/20 bg-gradient-to-br from-slate-900 to-slate-800 p-6 sm:p-8">
        <Badge tone="cyan">學習路徑</Badge>
        <h1 className="mt-3 text-3xl font-black tracking-tight sm:text-4xl">我的學習路徑</h1>
        <p className="mt-3 max-w-2xl text-sm leading-7 text-slate-300">告訴 AI 你的學習目標，它會幫你排出一條由淺入深的單元順序。學完一個單元再解鎖下一個，AI 會記住你學過什麼，絕不重複教，也會在你需要時帶你深入探索。</p>
        <p className="mt-2 text-xs text-muted">和「每日讀書計畫」不同：計畫告訴你今天各科讀幾分鐘，路徑告訴你接下來該學什麼。</p>
      </header>
      <Card title="建立新的學習路徑" subtitle="設定目標，AI 會為你規劃單元順序">
        <div className="space-y-4">
          <Field label="學習目標" required hint="例如：段考英文 80 分、學會一元二次方程式、搞懂細胞分裂">
            <Textarea value={goal} onChange={(event) => setGoal(event.target.value)} placeholder="我想學會…" rows={2} />
          </Field>
          <div className="grid gap-4 sm:grid-cols-3">
            <Field label="科目">
              <Input value={subject} onChange={(event) => setSubject(event.target.value)} placeholder="例如：英文、數學" />
            </Field>
            <Field label="程度">
              <Select value={level} onChange={(event) => setLevel(event.target.value)}>
                <option value="junior">國中</option>
                <option value="senior">高中</option>
              </Select>
            </Field>
            <Field label="單元數量">
              <Select value={moduleCount} onChange={(event) => setModuleCount(event.target.value)}>
                <option value="4">4 個單元</option>
                <option value="6">6 個單元</option>
                <option value="8">8 個單元</option>
              </Select>
            </Field>
          </div>
          <Button loading={creating} disabled={!goal.trim()} onClick={() => void createPath()}>建立學習路徑</Button>
        </div>
      </Card>
      {list.loading && <p className="text-sm text-muted">正在載入學習路徑…</p>}
      {list.error && <p className="text-sm text-rose-300">{list.error}</p>}
      {list.data && list.data.paths.length === 0 && (
        <EmptyState icon="🧭" title="還沒有學習路徑" hint="在上面寫下目標，建立你的第一條學習路徑。" />
      )}
      <div className="grid gap-3 sm:grid-cols-2">
        {list.data?.paths.map((path) => (
          <Card key={path.id} className="flex flex-col">
            <div className="flex items-start justify-between gap-3">
              <div>
                <h2 className="text-lg font-bold leading-6">{path.goal}</h2>
                <p className="mt-1 text-xs text-muted">{path.subject || "綜合"}・{path.level === "junior" ? "國中" : path.level === "senior" ? "高中" : "未指定"}・{new Date(path.createdAt).toLocaleDateString("zh-TW")}</p>
              </div>
              <Badge tone={path.status === "completed" ? "green" : "cyan"}>{path.status === "completed" ? "已完成" : "進行中"}</Badge>
            </div>
            <div className="mt-4"><Progress value={path.doneModules} max={Math.max(1, path.totalModules)} tone="cyan" /></div>
            <p className="mt-2 text-xs text-muted">已完成 {path.doneModules} / {path.totalModules} 個單元</p>
            <div className="mt-4 flex gap-2">
              <Button onClick={() => { setSelectedId(path.id); setSelectedModuleId(null); }}>繼續學習 →</Button>
              <Button variant="ghost" onClick={() => void deletePath(path)}>刪除</Button>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}
