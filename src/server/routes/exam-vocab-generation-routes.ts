import { and, asc, count, desc, eq, inArray, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import {
  examHubs,
  examQuestionGenerationItems,
  examQuestionGenerationJobs,
  examVocabularyItems,
  examVocabularySets,
  examVocabularyUnits,
} from "@/db/schema";
import { createAiBackgroundJob } from "../ai-background";
import {
  VOCAB_GENERATION_JOB_KIND,
  planVocabGeneration,
  type VocabGenerationContext,
  type VocabGenerationPlanItem,
  type VocabQuestionType,
  type VocabWordInput,
} from "../exam-vocab-generation";
import { route, type RouteDef } from "../router";
import { fail, notFound } from "../core";
import { queue } from "../queue";

const vocabType = z.enum(["word_to_meaning", "meaning_to_word", "sentence_cloze"]);

async function enqueueAiBackground(jobId: string) {
  await queue().enqueue({ name: "ai_background_batch", payload: { jobId }, uniqueKey: `ai-background:${jobId}:wake:${Date.now()}` });
  void queue().drain(1);
}

function isVocabJob(job: typeof examQuestionGenerationJobs.$inferSelect): boolean {
  return (job.requirements as Record<string, unknown>)?.vocabGeneration === true;
}

export const routes: RouteDef[] = [
  route({ method: "GET", path: "/admin/exam-vocab-generation/ranges", auth: "admin", handler: async () => {
    const sets = await db.select().from(examVocabularySets).orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularySets.createdAt));
    const result = [];
    for (const set of sets) {
      const units = await db.select().from(examVocabularyUnits).where(eq(examVocabularyUnits.setId, set.id)).orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt));
      const counts = units.length
        ? await db.select({ unitId: examVocabularyItems.unitId, itemCount: count() }).from(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), inArray(examVocabularyItems.unitId, units.map((unit) => unit.id)))).groupBy(examVocabularyItems.unitId)
        : [];
      const countByUnit = new Map(counts.map((row) => [row.unitId, Number(row.itemCount ?? 0)]));
      const total = [...countByUnit.values()].reduce((sum, value) => sum + value, 0);
      result.push({
        id: set.id,
        title: set.title,
        description: set.description,
        examLabel: set.examLabel,
        enabled: set.enabled,
        published: set.published,
        itemCount: total,
        units: units.map((unit) => ({ id: unit.id, title: unit.title, enabled: unit.enabled, itemCount: countByUnit.get(unit.id) ?? 0 })),
      });
    }
    return { sets: result };
  }}),
  route({ method: "GET", path: "/admin/exam-vocab-generation/jobs", auth: "admin", handler: async () => {
    const all = await db.select().from(examQuestionGenerationJobs).orderBy(desc(examQuestionGenerationJobs.createdAt)).limit(100);
    const jobs = all.filter(isVocabJob).slice(0, 20);
    const counts = jobs.length
      ? await db.select({ jobId: examQuestionGenerationItems.jobId, status: examQuestionGenerationItems.status, total: sql<number>`count(*)::int` }).from(examQuestionGenerationItems).where(inArray(examQuestionGenerationItems.jobId, jobs.map((job) => job.id))).groupBy(examQuestionGenerationItems.jobId, examQuestionGenerationItems.status)
      : [];
    const byJob = new Map<string, { total: number; generated: number; failed: number; queued: number }>();
    for (const row of counts) {
      const entry = byJob.get(row.jobId) ?? { total: 0, generated: 0, failed: 0, queued: 0 };
      entry.total += row.total;
      if (row.status === "generated" || row.status === "approved") entry.generated += row.total;
      else if (row.status === "quality_failed" || row.status === "answer_conflict") entry.failed += row.total;
      else entry.queued += row.total;
      byJob.set(row.jobId, entry);
    }
    return { jobs: jobs.map((job) => ({ ...job, counts: byJob.get(job.id) ?? { total: 0, generated: 0, failed: 0, queued: 0 } })) };
  }}),
  route({ method: "POST", path: "/admin/exam-vocab-generation/generate", auth: "admin", rate: { limit: 10, windowSec: 3600, key: "exam-vocab-generation" }, handler: async (ctx) => {
    const admin = ctx.requireUser();
    const body = await ctx.json(z.object({
      examHubId: z.string().uuid(),
      setId: z.string().uuid(),
      unitIds: z.array(z.string().uuid()).max(100).default([]),
      count: z.number().int().min(1).max(20),
      types: z.array(vocabType).min(1).max(3),
    }));
    const hub = (await db.select().from(examHubs).where(eq(examHubs.id, body.examHubId)).limit(1))[0];
    if (!hub) throw notFound("找不到目標段考專區");
    const set = (await db.select().from(examVocabularySets).where(eq(examVocabularySets.id, body.setId)).limit(1))[0];
    if (!set) throw notFound("找不到段考單字總範圍");
    const allUnits = await db.select().from(examVocabularyUnits).where(eq(examVocabularyUnits.setId, set.id)).orderBy(asc(examVocabularyUnits.sortOrder));
    const selectedUnits = body.unitIds.length
      ? allUnits.filter((unit) => body.unitIds.includes(unit.id))
      : allUnits.filter((unit) => unit.enabled);
    if (body.unitIds.length && selectedUnits.length !== body.unitIds.length) throw fail("SYS_CONFLICT", { message: "選取的單元不屬於這個單字範圍。" });
    if (!selectedUnits.length) throw fail("SYS_CONFLICT", { message: "這個單字範圍沒有可用的單元，請先建立單元或匯入單字。" });
    const rows = await db.select().from(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), inArray(examVocabularyItems.unitId, selectedUnits.map((unit) => unit.id)))).orderBy(asc(examVocabularyItems.word));
    const words: VocabWordInput[] = rows.map((row) => ({ id: row.id, word: row.word, meaning: row.meaning, partOfSpeech: row.partOfSpeech, example: row.example, exampleZh: row.exampleZh }));
    let plan: VocabGenerationPlanItem[];
    try {
      plan = planVocabGeneration(words, { count: body.count, types: body.types as VocabQuestionType[] });
    } catch (error) {
      throw fail("SYS_CONFLICT", { message: error instanceof Error ? error.message : "這個範圍無法出題。" });
    }
    const unitTitles = selectedUnits.map((unit) => unit.title);
    const context: VocabGenerationContext = { setId: set.id, setTitle: set.title, unitIds: selectedUnits.map((unit) => unit.id), unitTitles, examHubId: hub.id };
    const requirements = {
      educationLevel: hub.educationLevel,
      schoolName: hub.schoolName ?? "",
      grade: hub.grade,
      subject: "英文",
      examNumber: hub.examNumber,
      chapters: [],
      units: unitTitles,
      vocabularyRange: [set.title, ...unitTitles],
      questionTypes: body.types,
      difficulty: "normal",
      vocabGeneration: true,
      vocabSetId: set.id,
      vocabUnitIds: context.unitIds,
    };
    const job = (await db.insert(examQuestionGenerationJobs).values({
      examHubId: hub.id,
      requestedBy: admin.userId,
      status: "generating",
      requirements,
      sourcePolicy: { useGlobalBank: false, useMaterials: false, useExisting: false, generateNew: true, materialIds: [], questionIds: [] },
    }).returning())[0];
    const itemRows = await db.insert(examQuestionGenerationItems).values(plan.map((item) => ({ jobId: job.id, itemIndex: item.itemIndex, sourceMetadata: { vocabGeneration: true, vocabSetId: set.id, questionType: item.type } }))).returning();
    // 背景工作只帶本次用到的單字（目標＋干擾項），不帶整個範圍，避免輸入過大。
    const usedIds = new Set(plan.flatMap((item) => [item.targetWordId, ...item.distractorWordIds]));
    const planWords = words.filter((word) => usedIds.has(word.id));
    const background = await createAiBackgroundJob({
      userId: admin.userId,
      kind: VOCAB_GENERATION_JOB_KIND,
      feature: "exam_question_generation",
      idempotencyKey: `exam-vocab-generation:${job.id}`,
      batchSize: 1,
      input: { generationJobId: job.id, requirements, plan, words: planWords, context },
      items: itemRows.map((item) => ({ generationItemId: item.id, itemIndex: item.itemIndex })),
    });
    await db.update(examQuestionGenerationJobs).set({ backgroundJobId: background.job.id, updatedAt: new Date() }).where(eq(examQuestionGenerationJobs.id, job.id));
    if (!background.deduplicated) await enqueueAiBackground(background.job.id);
    return {
      job,
      itemCount: itemRows.length,
      range: { setTitle: set.title, unitTitles, wordCount: words.filter((word) => word.word.trim() && word.meaning.trim()).length },
      targetHub: { id: hub.id, name: hub.name },
      message: `已排入 ${itemRows.length} 題，正在依選取範圍產生草稿；完成後請逐題審核再發布。`,
    };
  }}),
];
