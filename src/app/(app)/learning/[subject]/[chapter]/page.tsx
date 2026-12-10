import Link from "next/link";
import { notFound } from "next/navigation";
import { Badge, Card } from "@/components/ui";
import { learningCurriculum } from "@/content/learning/ch1";

export default async function ChapterPage({ params }: { params: Promise<{ subject: string; chapter: string }> }) {
  const { subject, chapter } = await params;
  const curriculum = learningCurriculum[subject as keyof typeof learningCurriculum];
  if (!curriculum) notFound();
  const currentChapter = "chapters" in curriculum ? curriculum.chapters.find((item) => item.slug === chapter) : curriculum.chapter.slug === chapter ? curriculum.chapter : undefined;
  if (!currentChapter) { notFound(); return null; }
  const lessons = "lessons" in currentChapter ? currentChapter.lessons : curriculum.lessons;
  return <div className="space-y-6 pb-24"><header><Link href={`/learning/${subject}`} className="text-xs text-[#0b6fa4] hover:underline">← 課程章節</Link><div className="mt-3 flex flex-wrap items-end justify-between gap-4"><div><p className="text-xs font-semibold tracking-[.25em] text-[#0b6fa4]">COURSE MAP · {currentChapter.slug.toUpperCase()}</p><h1 className="mt-2 text-3xl font-black">{currentChapter.title}</h1><p className="mt-3 max-w-2xl text-sm leading-7 text-muted">{currentChapter.subtitle}</p></div><Badge tone="cyan">教材來源：{currentChapter.sourcePages}</Badge></div></header>
    <Card title="學習路徑" subtitle="本頁只列出目前章節的課次；完成度會在實際完成活動後更新。"><div className="grid gap-3">{lessons.map((lesson) => <Link href={`/learning/${subject}/${chapter}/${lesson.slug}`} key={lesson.slug} className="group rounded-2xl border border-[var(--line)] bg-white/[0.025] p-4 transition hover:-translate-y-0.5 hover:border-cyan-300/40"><div className="flex flex-wrap items-start justify-between gap-3"><div className="flex gap-3"><span className="grid h-9 w-9 shrink-0 place-items-center rounded-xl bg-cyan-300/10 text-sm font-bold text-[#0b6fa4]">{lesson.number}</span><div><h2 className="font-bold">{lesson.title}</h2><p className="mt-1 text-sm leading-6 text-muted">{lesson.summary}</p></div></div><div className="text-right text-xs text-muted">約 {lesson.minutes} 分鐘<br /><span className="text-[#0b6fa4]">開始 →</span></div></div><div className="mt-3 flex flex-wrap gap-2">{lesson.concepts.slice(0, 4).map((concept) => <span key={concept} className="rounded-full bg-[#f1f5f9] px-2.5 py-1 text-[11px] text-muted">{concept}</span>)}</div></Link>)}</div></Card>
  </div>;
}
