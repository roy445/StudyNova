"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { NoviAvatar } from "@/components/brand";
import { Button, Card, Field, Input, Select, useToast } from "@/components/ui";
import { apiPatch, errorMessage } from "@/lib/api";

type SchoolLevel = "junior" | "senior";
type EnglishLevel = "A1" | "A2" | "B1" | "B2" | "C1";

// 英文程度選項依學制過濾：國中不出現學測／C1，高中不出現入門／國中標籤。
// 中段（A2／B1）兩邊都保留，程度較弱的高中生與程度較好的國中生都選得到。
const ENGLISH_LEVEL_OPTIONS: Record<SchoolLevel, Array<{ value: EnglishLevel; label: string }>> = {
  junior: [
    { value: "A1", label: "A1 入門" },
    { value: "A2", label: "A2 基礎（國中程度）" },
    { value: "B1", label: "B1 進階（會考程度）" },
  ],
  senior: [
    { value: "A2", label: "A2 基礎" },
    { value: "B1", label: "B1 進階（高中程度）" },
    { value: "B2", label: "B2 高階（學測程度）" },
    { value: "C1", label: "C1 精熟" },
  ],
};
const GRADE_LABELS: Record<SchoolLevel, string[]> = {
  junior: ["國一", "國二", "國三"],
  senior: ["高一", "高二", "高三"],
};
// 切換學制時，把不在新學制選項內的程度換成該學制的預設值，避免送出看不見的選項。
function englishLevelForSchoolLevel(schoolLevel: SchoolLevel, current: EnglishLevel): EnglishLevel {
  if (ENGLISH_LEVEL_OPTIONS[schoolLevel].some((option) => option.value === current)) return current;
  return schoolLevel === "junior" ? "A2" : "B1";
}

export default function OnboardingPage() {
  const router = useRouter();
  const toast = useToast();
  const [step, setStep] = useState(0);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [form, setForm] = useState({
    preferredName: "",
    schoolLevel: "junior" as SchoolLevel,
    schoolName: "",
    grade: 1,
    dailyGoalMinutes: 45,
    englishLevel: "A2" as EnglishLevel,
    dailyWordCount: 10,
    learningStyle: "例題＋圖像",
    explanationPreference: "simple_then_deep" as "simple_then_deep" | "detailed" | "examples_first" | "visual_first",
  });

  async function save() {
    setPending(true);
    setError(null);
    try {
      await apiPatch("/account/settings", form);
      toast.push("success", "學習設定已儲存，Novi 會依此安排你的計畫");
      router.replace("/dashboard");
      router.refresh();
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="mx-auto max-w-2xl space-y-4">
      <Card className="text-center">
        <div className="flex justify-center">
          <NoviAvatar size={86} state={step === 2 ? "cheer" : "analyze"} />
        </div>
        <h1 className="mt-2 text-xl font-bold">先讓我認識你 ✨</h1>
        <p className="mt-1 text-sm text-muted">這些設定會直接影響每日單字量、AI 建議、模擬考難度與讀書計畫。</p>
        <div className="mt-3 flex justify-center gap-1.5">
          {[0, 1, 2].map((i) => (
            <span key={i} className={`h-1.5 w-10 rounded-full ${i <= step ? "bg-[var(--mint-teal)]" : "bg-[var(--mint-surface-2)]"}`} />
          ))}
        </div>
      </Card>

      {step === 0 && (
        <Card title="1／3 學制與年級">
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="Novi 怎麼稱呼你？（選填）">
              <Input value={form.preferredName} placeholder="例如：小明" onChange={(e) => setForm({ ...form, preferredName: e.target.value })} />
            </Field>
            <Field label="學校名稱（選填）">
              <Input value={form.schoolName} placeholder={form.schoolLevel === "junior" ? "例如：○○國中" : "例如：○○高中"} onChange={(e) => setForm({ ...form, schoolName: e.target.value })} />
            </Field>
            <Field label="學制">
              <Select value={form.schoolLevel} onChange={(e) => { const schoolLevel = e.target.value as SchoolLevel; setForm({ ...form, schoolLevel, englishLevel: englishLevelForSchoolLevel(schoolLevel, form.englishLevel) }); }}>
                <option value="junior">國中</option>
                <option value="senior">高中</option>
              </Select>
            </Field>
            <Field label="年級">
              <Select value={form.grade} onChange={(e) => setForm({ ...form, grade: Number(e.target.value) })}>
                {GRADE_LABELS[form.schoolLevel].map((label, index) => (
                  <option key={label} value={index + 1}>{label}</option>
                ))}
              </Select>
            </Field>
          </div>
          <div className="mt-4 flex justify-end">
            <Button onClick={() => setStep(1)}>下一步 →</Button>
          </div>
        </Card>
      )}

      {step === 1 && (
        <Card title="2／3 學習目標">
          <div className="space-y-3">
            <Field label={`每日學習目標：${form.dailyGoalMinutes} 分鐘`}>
              <input
                type="range"
                min={15}
                max={240}
                step={5}
                value={form.dailyGoalMinutes}
                onChange={(e) => setForm({ ...form, dailyGoalMinutes: Number(e.target.value) })}
                className="w-full accent-[var(--mint-teal)]"
              />
            </Field>
          </div>
          <div className="mt-4 flex justify-between">
            <Button variant="ghost" onClick={() => setStep(0)}>
              ← 上一步
            </Button>
            <Button onClick={() => setStep(2)}>下一步 →</Button>
          </div>
        </Card>
      )}

      {step === 2 && (
        <Card title="3／3 英文與學習方式">
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="英文程度">
              <Select value={form.englishLevel} onChange={(e) => setForm({ ...form, englishLevel: e.target.value as EnglishLevel })}>
                {ENGLISH_LEVEL_OPTIONS[form.schoolLevel].map((option) => (
                  <option key={option.value} value={option.value}>{option.label}</option>
                ))}
              </Select>
            </Field>
            <Field label="每日單字量">
              <Input type="number" min={3} max={60} value={form.dailyWordCount} onChange={(e) => setForm({ ...form, dailyWordCount: Number(e.target.value) })} />
            </Field>
            <Field label="你偏好的學習方式">
              <Select value={form.learningStyle} onChange={(e) => setForm({ ...form, learningStyle: e.target.value })}>
                <option>例題＋圖像</option><option>條列重點</option><option>先做題再講解</option><option>逐步推導</option>
              </Select>
            </Field>
            <Field label="Novi 解釋偏好">
              <Select value={form.explanationPreference} onChange={(e) => setForm({ ...form, explanationPreference: e.target.value as typeof form.explanationPreference })}>
                <option value="simple_then_deep">先簡單，需要時深入</option><option value="detailed">一開始就詳細</option><option value="examples_first">先看例子</option><option value="visual_first">先用圖像或比喻</option>
              </Select>
            </Field>
          </div>
          {error && <p className="mt-3 rounded-xl border border-[var(--mint-red)]/30 bg-[var(--mint-red)]/10 px-3 py-2 text-xs text-[var(--mint-red)]">{error}</p>}
          <div className="mt-4 flex justify-between">
            <Button variant="ghost" onClick={() => setStep(1)}>
              ← 上一步
            </Button>
            <Button loading={pending} onClick={save}>
              完成設定，開始學習 🚀
            </Button>
          </div>
        </Card>
      )}
    </div>
  );
}
