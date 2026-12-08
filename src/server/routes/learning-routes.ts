import { z } from "zod";
import { and, asc, count, desc, eq, gte, sql, isNull, lte, inArray, ne } from "drizzle-orm";
import { db } from "@/db";
import {
  gradeRecords,
  grades,
  exams,
  examSubjects,
  studyPlans,
  studyRecords,
  focusSessions,
  tasks,
  assignments,
  dailyTasks,
  wrongQuestions,
  quizAttempts,
  userSettings,
  announcements,
  activities,
  activityParticipants,
  weeklyExamWeeks,
  novaAccounts,
  assistantProfiles,
  achievements,
  userAchievements,
  dailyWords,
  dailyWordAppearances,
  wordExamples,
  platformSettings,
  wordProgress,
  questions,
  userVocabularies,
  learningEvents,
  reviewItems,
  knowledgeNodes,
} from "@/db/schema";
import { route, zDate, type RouteDef } from "../router";
import { addDaysStr, badRequest, daysBetween, fail, notFound, randomToken, round1, todayStr, trend, toCsv } from "../core";
import {
  bumpAchievement,
  claimDailyTask,
  ensureDailyTasks,
  grantLearningReward,
  grantNova,
  progressActivities,
  progressDailyTask,
} from "../economy";
import { isProUser } from "../economy";
import { grantStreakSpeakingBonus } from "../speaking";
import { isWeekOpen } from "../queue";
import { unreadCount } from "../notify";
import { assertCanCreateNovaPlan } from "../study-plan-limits";

function taipeiDateKey(date = new Date()) {
  const parts = new Intl.DateTimeFormat("en-US", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit", day: "2-digit" }).formatToParts(date);
  const values = Object.fromEntries(parts.map((part) => [part.type, part.value]));
  return `${values.year}-${values.month}-${values.day}`;
}

import { runAiJson, aiConfigured } from "../ai";
import { ensureSeeded } from "../seed";
import { initialReviewState, scheduleReview, type ReviewRating } from "../review-scheduler";

/* --------------------------------------------------------- analytics */

export type SubjectStat = {
  subject: string;
  count: number;
  average: number;
  best: number;
  worst: number;
  latest: number;
  first: number;
  trend: "up" | "down" | "flat" | "volatile";
  delta: number;
  series: Array<{ date: string; percentage: number; examName: string }>;
};

export async function subjectStats(userId: string): Promise<SubjectStat[]> {
  const rows = await db
    .select()
    .from(gradeRecords)
    .where(eq(gradeRecords.userId, userId))
    .orderBy(asc(gradeRecords.examDate));
  const bySubject = new Map<string, typeof rows>();
  for (const r of rows) {
    const list = bySubject.get(r.subject) ?? [];
    list.push(r);
    bySubject.set(r.subject, list);
  }
  return [...bySubject.entries()].map(([subject, list]) => {
    const pcts = list.map((l) => l.percentage);
    return {
      subject,
      count: list.length,
      average: round1(pcts.reduce((a, b) => a + b, 0) / pcts.length),
      best: round1(Math.max(...pcts)),
      worst: round1(Math.min(...pcts)),
      latest: round1(pcts[pcts.length - 1]),
      first: round1(pcts[0]),
      trend: trend(pcts),
      delta: round1(pcts[pcts.length - 1] - pcts[0]),
      series: list.map((l) => ({ date: l.examDate, percentage: round1(l.percentage), examName: l.examName })),
    };
  });
}

async function streakDays(userId: string): Promise<number> {
  const rows = await db
    .select({ d: studyRecords.recordDate })
    .from(studyRecords)
    .where(eq(studyRecords.userId, userId))
    .groupBy(studyRecords.recordDate)
    .orderBy(desc(studyRecords.recordDate))
    .limit(400);
  const days = new Set(rows.map((r) => r.d));
  let streak = 0;
  let cursor = todayStr();
  if (!days.has(cursor)) cursor = addDaysStr(cursor, -1);
  while (days.has(cursor)) {
    streak += 1;
    cursor = addDaysStr(cursor, -1);
  }
  return streak;
}

export async function recordStudy(params: {
  userId: string;
  kind: string;
  subject: string;
  minutes: number;
  detail?: Record<string, unknown>;
}) {
  await db.insert(studyRecords).values({
    userId: params.userId,
    kind: params.kind,
    subject: params.subject,
    minutes: params.minutes,
    detail: params.detail ?? {},
    recordDate: todayStr(),
  });
  if (params.minutes > 0) {
    await progressDailyTask(params.userId, "focus_minutes", params.minutes);
    await progressActivities(params.userId, "minutes", params.minutes);
  }
  const total = await db
    .select({ minutes: sql<number>`coalesce(sum(${studyRecords.minutes}),0)::int` })
    .from(studyRecords)
    .where(eq(studyRecords.userId, params.userId));
  await bumpAchievement(params.userId, "total_minutes", total[0]?.minutes ?? 0);
  const streak = await streakDays(params.userId);
  await bumpAchievement(params.userId, "streak_days", streak);
  // 7 天連勝口說票獎勵 — best-effort，失敗絕不影響學習紀錄寫入。
  try {
    await grantStreakSpeakingBonus(params.userId, streak);
  } catch {
    /* speaking ticket bonus is best-effort */
  }
  return { streak };
}

/* ------------------------------------------------------ plan builder */

type PlanBlock = { subject: string; minutes: number; focus: string; done: boolean };

export async function buildPlan(userId: string, date: string) {
  const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, userId)).limit(1))[0];
  const goal = settings?.dailyGoalMinutes ?? 45;
  const stats = await subjectStats(userId);
  const wrongs = await db
    .select({ subject: wrongQuestions.subject, count: sql<number>`count(*)::int` })
    .from(wrongQuestions)
    .where(and(eq(wrongQuestions.userId, userId), isNull(wrongQuestions.resolvedAt)))
    .groupBy(wrongQuestions.subject);
  const upcoming = await db
    .select()
    .from(exams)
    .where(and(eq(exams.userId, userId), gte(exams.examDate, date)))
    .orderBy(asc(exams.examDate))
    .limit(3);
  const upcomingSubjects = new Set<string>();
  for (const e of upcoming) {
    const subs = await db.select().from(examSubjects).where(eq(examSubjects.examId, e.id));
    subs.forEach((s) => upcomingSubjects.add(s.subject));
  }

  // Weight = weakness + wrong-question pressure + exam proximity + preference
  const weights = new Map<string, { weight: number; focus: string[] }>();
  const bump = (subject: string, w: number, reason: string) => {
    const cur = weights.get(subject) ?? { weight: 0, focus: [] };
    cur.weight += w;
    if (reason && !cur.focus.includes(reason)) cur.focus.push(reason);
    weights.set(subject, cur);
  };
  for (const s of stats) {
    bump(s.subject, Math.max(0, (85 - s.average) / 8), s.average < 70 ? "弱科補強" : "維持穩定");
    if (s.trend === "down") bump(s.subject, 2, "近期下降，需要止跌");
    if (s.trend === "volatile") bump(s.subject, 1.2, "分數波動大");
  }
  for (const w of wrongs) bump(w.subject, Math.min(4, w.count * 0.5), `${w.count} 題錯題待複習`);
  for (const s of upcomingSubjects) bump(s, 3, "考試將近");
  for (const s of settings?.favoriteSubjects ?? []) bump(s, 0.4, "偏好科目");
  if (!weights.size) {
    (settings?.favoriteSubjects?.length ? settings.favoriteSubjects : ["英文", "數學", "自然"]).forEach((s) => bump(s, 1, "建立學習節奏"));
  }

  const sorted = [...weights.entries()].sort((a, b) => b[1].weight - a[1].weight).slice(0, 4);
  const totalWeight = sorted.reduce((acc, [, v]) => acc + v.weight, 0) || 1;
  const blocks: PlanBlock[] = sorted.map(([subject, v]) => ({
    subject,
    minutes: Math.max(8, Math.round((goal * (v.weight / totalWeight)) / 5) * 5),
    focus: v.focus.slice(0, 2).join("・") || "基礎複習",
    done: false,
  }));
  const totalMinutes = blocks.reduce((a, b) => a + b.minutes, 0);
  const rationale = `依據你的 ${stats.length} 個科目成績趨勢、${wrongs.reduce((a, b) => a + b.count, 0)} 題未解決錯題${upcoming[0] ? `，以及 ${upcoming[0].name}（還有 ${daysBetween(date, upcoming[0].examDate)} 天）` : ""} 計算出今天的分配。`;

  const existing = (await db.select({ id: studyPlans.id }).from(studyPlans).where(and(eq(studyPlans.userId, userId), eq(studyPlans.planDate, date))).limit(1))[0];
  if (!existing) await assertCanCreateNovaPlan(userId, await isProUser(userId));

  const rows = await db
    .insert(studyPlans)
    .values({ userId, planDate: date, totalMinutes, blocks, rationale, generatedBy: "engine" })
    .onConflictDoUpdate({
      target: [studyPlans.userId, studyPlans.planDate],
      set: { totalMinutes, blocks, rationale, generatedBy: "engine" },
    })
    .returning();
  return rows[0];
}

/* ------------------------------------------------------------ routes */

type ExportKind = "vocabulary" | "wrong";
type ExportSettings = { enabled: boolean; proOnly: boolean; allowedKinds: ExportKind[]; novaPerKb: number; minimumNova: number };
const DEFAULT_EXPORT_SETTINGS: ExportSettings = { enabled: true, proOnly: true, allowedKinds: ["vocabulary", "wrong"], novaPerKb: 1, minimumNova: 5 };

async function exportSettings(): Promise<ExportSettings> {
  const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, "learning_exports")).limit(1))[0];
  const value = (row?.value ?? {}) as Partial<ExportSettings>;
  return {
    enabled: value.enabled ?? DEFAULT_EXPORT_SETTINGS.enabled,
    proOnly: value.proOnly ?? DEFAULT_EXPORT_SETTINGS.proOnly,
    allowedKinds: (value.allowedKinds ?? DEFAULT_EXPORT_SETTINGS.allowedKinds).filter((k): k is ExportKind => k === "vocabulary" || k === "wrong"),
    novaPerKb: Math.max(0, Number(value.novaPerKb ?? DEFAULT_EXPORT_SETTINGS.novaPerKb)),
    minimumNova: Math.max(0, Math.floor(Number(value.minimumNova ?? DEFAULT_EXPORT_SETTINGS.minimumNova))),
  };
}

async function buildLearningExport(userId: string, kind: ExportKind) {
  const rows = kind === "wrong"
    ? await db.select({ subject: wrongQuestions.subject, wrongCount: wrongQuestions.wrongCount, mastery: wrongQuestions.mastery, reason: wrongQuestions.reason, nextReviewAt: wrongQuestions.nextReviewAt }).from(wrongQuestions).where(eq(wrongQuestions.userId, userId)).orderBy(desc(wrongQuestions.wrongCount))
    : await db.select({ word: userVocabularies.word, meaning: userVocabularies.meaning, partOfSpeech: userVocabularies.partOfSpeech, phonetic: userVocabularies.phonetic, example: userVocabularies.example, exampleZh: userVocabularies.exampleZh, familiarity: userVocabularies.familiarity, reviewCount: userVocabularies.reviewCount }).from(userVocabularies).where(eq(userVocabularies.userId, userId)).orderBy(asc(userVocabularies.word));
  const csv = toCsv(rows as Array<Record<string, unknown>>);
  const bytes = Buffer.byteLength(csv, "utf8");
  return { csv, bytes };
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/learning/center-control",
    auth: "user",
    handler: async () => {
      const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, "learning_center_control")).limit(1))[0];
      const value = (row?.value ?? {}) as Record<string, unknown>;
      return { status: value.status === "repairing" || value.status === "disabled" ? value.status : "enabled", message: typeof value.message === "string" ? value.message : "學習中心目前正常運作。", updatedAt: row?.updatedAt?.toISOString?.() ?? null };
    },
  }),
  /* ----------------------------------------------- intelligent review */
  route({
    method: "GET",
    path: "/review/due",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const limit = Math.min(100, Math.max(1, Number(ctx.query.get("limit") ?? 30)));
      const rows = await db
        .select()
        .from(reviewItems)
        .where(and(eq(reviewItems.userId, user.userId), lte(reviewItems.dueAt, new Date()), ne(reviewItems.state, "suspended")))
        .orderBy(asc(reviewItems.dueAt))
        .limit(limit);
      return { items: rows, count: rows.length };
    },
  }),

  route({
    method: "POST",
    path: "/review/items",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        contentType: z.enum(["vocabulary", "wrong_question", "material_highlight", "knowledge_point", "sentence"]),
        contentId: z.string().uuid(),
        conceptId: z.string().uuid().nullable().optional(),
        metadata: z.record(z.string(), z.unknown()).optional(),
      }));
      const initial = initialReviewState();
      await db.insert(reviewItems).values({
        userId: user.userId,
        contentType: body.contentType,
        contentId: body.contentId,
        conceptId: body.conceptId ?? null,
        dueAt: initial.dueAt,
        metadata: body.metadata ?? {},
      }).onConflictDoNothing();
      const item = (await db.select().from(reviewItems).where(and(eq(reviewItems.userId, user.userId), eq(reviewItems.contentType, body.contentType), eq(reviewItems.contentId, body.contentId))).limit(1))[0];
      return { item };
    },
  }),

  route({
    method: "POST",
    path: "/review/items/:id/review",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        rating: z.enum(["again", "hard", "good", "easy"]),
        responseTimeMs: z.number().int().min(0).max(86_400_000).default(0),
        hintUsed: z.boolean().default(false),
        confidence: z.number().int().min(0).max(100).nullable().optional(),
        source: z.string().max(40).default("review"),
        idempotencyKey: z.string().max(160).optional(),
      }));
      const item = (await db.select().from(reviewItems).where(and(eq(reviewItems.id, ctx.params.id), eq(reviewItems.userId, user.userId))).limit(1))[0];
      if (!item) throw notFound("找不到複習項目");
      if (item.state === "suspended") throw badRequest("這個複習項目目前已暫停");
      const now = new Date();
      const next = scheduleReview(item, body.rating as ReviewRating, now);
      const updated = await db.update(reviewItems).set({ ...next, updatedAt: now }).where(eq(reviewItems.id, item.id)).returning();
      const idempotencyKey = body.idempotencyKey ?? `review:${item.id}:${now.getTime()}:${randomToken()}`;
      await db.insert(learningEvents).values({
        userId: user.userId,
        eventType: "review",
        objectType: item.contentType,
        objectId: item.contentId,
        conceptId: item.conceptId,
        occurredAt: now,
        responseTimeMs: body.responseTimeMs,
        correct: body.rating !== "again",
        hintUsed: body.hintUsed,
        confidence: body.confidence ?? null,
        source: body.source,
        idempotencyKey,
        metadata: { rating: body.rating, reviewItemId: item.id },
      }).onConflictDoNothing();
      return { item: updated[0], eventRecorded: true };
    },
  }),

  route({
    method: "GET",
    path: "/dashboard",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      try {
      const today = todayStr();
      const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, user.userId)).limit(1))[0];
      await ensureDailyTasks(user.userId, today);

      const [todayMinutes] = await db
        .select({ minutes: sql<number>`coalesce(sum(${studyRecords.minutes}),0)::int` })
        .from(studyRecords)
        .where(and(eq(studyRecords.userId, user.userId), eq(studyRecords.recordDate, today)));
      const [focusToday] = await db
        .select({ minutes: sql<number>`coalesce(sum(${focusSessions.minutes}),0)::int` })
        .from(focusSessions)
        .where(and(eq(focusSessions.userId, user.userId), sql`${focusSessions.completedAt} >= current_date`));

      const tasksToday = await db
        .select()
        .from(dailyTasks)
        .where(and(eq(dailyTasks.userId, user.userId), eq(dailyTasks.taskDate, today)));

      const [weeklyTaskProgress] = await db
        .select({ completed: sql<number>`count(*)::int` })
        .from(dailyTasks)
        .where(and(
          eq(dailyTasks.userId, user.userId),
          gte(dailyTasks.taskDate, sql`to_char(date_trunc('week', current_date), 'YYYY-MM-DD')`),
          sql`${dailyTasks.claimedAt} is not null`,
        ));

      const stats = await subjectStats(user.userId);
      const weakest = [...stats].sort((a, b) => a.average - b.average)[0] ?? null;
      const recentGrades = await db
        .select()
        .from(gradeRecords)
        .where(eq(gradeRecords.userId, user.userId))
        .orderBy(desc(gradeRecords.examDate))
        .limit(5);

      const upcomingExams = await db
        .select()
        .from(exams)
        .where(and(eq(exams.userId, user.userId), sql`${exams.examDate} > ${today}`))
        .orderBy(asc(exams.examDate))
        .limit(3);
      const countdownSetting = (await db.select().from(platformSettings).where(eq(platformSettings.key, "exam_countdowns")).limit(1))[0];
      const countdownConfig = (countdownSetting?.value ?? {}) as { exam?: { name?: string; date?: string; enabled?: boolean }; gsat?: { name?: string; date?: string; enabled?: boolean } };
      const countdowns = [countdownConfig.exam ? { type: "exam", name: countdownConfig.exam.name ?? "考試倒數", date: countdownConfig.exam.date ?? "", enabled: countdownConfig.exam.enabled !== false } : null, countdownConfig.gsat ? { type: "gsat", name: countdownConfig.gsat.name ?? "學測倒數", date: countdownConfig.gsat.date ?? "", enabled: countdownConfig.gsat.enabled !== false } : null].filter((item): item is { type: string; name: string; date: string; enabled: boolean } => Boolean(item?.enabled && item.date && item.date > today)).map((item) => ({ ...item, daysLeft: Math.ceil((new Date(`${item.date}T00:00:00`).getTime() - Date.now()) / 86400000), urgent: Math.ceil((new Date(`${item.date}T00:00:00`).getTime() - Date.now()) / 86400000) <= 5 }));

      const [dueWrong] = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(wrongQuestions)
        .where(and(eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt), lte(wrongQuestions.nextReviewAt, new Date())));

      const [wordsDue] = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(wordProgress)
        .where(and(eq(wordProgress.userId, user.userId), lte(wordProgress.nextReviewAt, new Date())));

      const plan =
        (await db.select().from(studyPlans).where(and(eq(studyPlans.userId, user.userId), eq(studyPlans.planDate, today))).limit(1))[0] ??
        (await buildPlan(user.userId, today));

      const nova = (await db.select().from(novaAccounts).where(eq(novaAccounts.userId, user.userId)).limit(1))[0];
      const novi = (await db.select().from(assistantProfiles).where(eq(assistantProfiles.userId, user.userId)).limit(1))[0];
      const streak = await streakDays(user.userId);
      try {
        await bumpAchievement(user.userId, "streak_days", streak);
      } catch (error) {
        console.error("[dashboard] achievement update skipped", error);
      }

      const now = new Date();
      const liveActivities = await db
        .select()
        .from(activities)
        .where(and(eq(activities.published, true), lte(activities.startsAt, now), gte(activities.endsAt, now)))
        .orderBy(asc(activities.sortOrder))
        .limit(5);
      const myActivity = await db.select().from(activityParticipants).where(eq(activityParticipants.userId, user.userId));

      // 儀表板是給已登入使用者的公告：全部已發布、排程內公告都顯示（置頂優先），
      // 不用 showHome 過濾 —— showHome 現在只是訪客頁（公開首頁）的旗標。
      const anns = await db
        .select()
        .from(announcements)
        .where(and(eq(announcements.status, "published"), lte(announcements.startsAt, now), sql`(${announcements.endsAt} is null or ${announcements.endsAt} >= now())`))
        .orderBy(desc(announcements.pinned), asc(announcements.sortOrder), desc(announcements.startsAt))
        .limit(20);

      const publishedWeeks = await db.select().from(weeklyExamWeeks).where(eq(weeklyExamWeeks.status, "published")).orderBy(desc(weeklyExamWeeks.weekCode)).limit(6);
      const openWeek = publishedWeeks.find((w) => isWeekOpen(w)) ?? null;

      const goal = settings?.dailyGoalMinutes ?? 45;
      const minutes = todayMinutes?.minutes ?? 0;

      const advice = buildNoviAdvice({
        displayName: user.displayName,
        minutes,
        goal,
        streak,
        weakest,
        dueWrong: dueWrong?.count ?? 0,
        upcoming: upcomingExams[0] ? { name: upcomingExams[0].name, days: daysBetween(today, upcomingExams[0].examDate) } : null,
        stats,
      });

      return {
        today,
        greeting: advice,
        minutes,
        focusMinutes: focusToday?.minutes ?? 0,
        goal,
        streak,
        tasks: tasksToday,
        weeklyTask: { title: "本週完成 5 個簡單任務", progress: Math.min(weeklyTaskProgress?.completed ?? 0, 5), target: 5, rewardNova: 30, rewardXp: 60 },
        plan,
        stats,
        weakest,
        recentGrades,
        upcomingExams: upcomingExams.map((e) => ({ ...e, daysLeft: daysBetween(today, e.examDate) })),
        countdowns,
        dueWrong: dueWrong?.count ?? 0,
        wordsDue: wordsDue?.count ?? 0,
        nova: nova?.balance ?? 0,
        novi,
        activities: liveActivities.map((a) => ({ ...a, progress: myActivity.find((p) => p.activityId === a.id)?.progress ?? 0 })),
        announcements: anns,
        marquee: anns.filter((a) => a.marquee),
        openWeek: openWeek ? { id: openWeek.id, weekCode: openWeek.weekCode, title: openWeek.title } : null,
        unread: await unreadCount(user.userId),
        isPro: user.isPro,
        aiEnabled: aiConfigured(),
      };
      } catch (error) {
        console.error("[dashboard] read failed; returning safe shell", error);
        return { today: todayStr(), greeting: `嗨，${user.displayName}！`, minutes: 0, focusMinutes: 0, goal: 45, streak: 0, tasks: [], weeklyTask: { title: "本週完成 5 個簡單任務", progress: 0, target: 5, rewardNova: 30, rewardXp: 60 }, plan: { totalMinutes: 0, rationale: "資料暫時載入中，稍後可重新整理。", blocks: [] }, stats: [], weakest: null, recentGrades: [], upcomingExams: [], countdowns: [], dueWrong: 0, wordsDue: 0, nova: 0, novi: null, activities: [], announcements: [], marquee: [], openWeek: null, unread: 0, isPro: user.isPro, aiEnabled: aiConfigured(), degraded: true };
      }
    },
  }),

  /* ------------------------------------------------------- grades */
  route({
    method: "GET",
    path: "/grades",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const records = await db.select().from(gradeRecords).where(eq(gradeRecords.userId, user.userId)).orderBy(desc(gradeRecords.examDate));
      const goals = await db.select().from(grades).where(eq(grades.userId, user.userId));
      return { records, goals, stats: await subjectStats(user.userId), gradeInputWindow: await getGradeInputWindow(), examDateInputWindow: await getExamDateInputWindow() };
    },
  }),

  route({
    method: "POST",
    path: "/grades",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await assertGradeInputOpen();
      const body = await ctx.json(
        z.object({
          subject: z.string().min(1).max(20),
          examName: z.string().min(1).max(60),
          examType: z.enum(["midterm", "quiz", "mock", "homework", "daily"]),
          examDate: zDate,
          fullScore: z.number().min(1).max(1000),
          score: z.number().min(0).max(1000),
          scope: z.string().max(300).optional(),
          classAverage: z.number().min(0).max(1000).nullable().optional(),
          note: z.string().max(500).optional(),
        }),
      );
      if (body.score > body.fullScore) throw fail("REQ_SCORE_OVER_FULL");
      const percentage = round1((body.score / body.fullScore) * 100);
      const rows = await db
        .insert(gradeRecords)
        .values({
          userId: user.userId,
          subject: body.subject,
          examName: body.examName,
          examType: body.examType,
          examDate: body.examDate,
          fullScore: body.fullScore,
          score: body.score,
          percentage,
          scope: body.scope ?? "",
          classAverage: body.classAverage ?? null,
          note: body.note ?? "",
        })
        .returning();

      // Goal tracking
      const goal = (await db.select().from(grades).where(and(eq(grades.userId, user.userId), eq(grades.subject, body.subject))).limit(1))[0];
      let goalAchieved = false;
      if (goal?.targetScore && percentage >= goal.targetScore && !goal.achievedAt) {
        await db.update(grades).set({ achievedAt: new Date(), updatedAt: new Date() }).where(eq(grades.id, goal.id));
        await grantLearningReward({ userId: user.userId, nova: 60, xp: 120, reason: `達成 ${body.subject} 目標分數`, idempotencyKey: `goal:${goal.id}` });
        await bumpAchievement(user.userId, "goal_reached", 1);
        goalAchieved = true;
      }
      const count = await db.select({ c: sql<number>`count(*)::int` }).from(gradeRecords).where(eq(gradeRecords.userId, user.userId));
      await bumpAchievement(user.userId, "grades_logged", count[0]?.c ?? 1);
      return { record: rows[0], goalAchieved, stats: await subjectStats(user.userId) };
    },
  }),

  route({
    method: "DELETE",
    path: "/grades/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const deleted = await db
        .delete(gradeRecords)
        .where(and(eq(gradeRecords.id, ctx.params.id), eq(gradeRecords.userId, user.userId)))
        .returning({ id: gradeRecords.id });
      if (!deleted[0]) throw notFound("找不到這筆成績");
      return { deleted: true };
    },
  }),

  route({
    method: "PUT",
    path: "/grades/goals",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({ subject: z.string().min(1).max(20), targetScore: z.number().min(1).max(100), baselineScore: z.number().min(0).max(100).optional() }),
      );
      const rows = await db
        .insert(grades)
        .values({ userId: user.userId, subject: body.subject, targetScore: body.targetScore, baselineScore: body.baselineScore ?? null })
        .onConflictDoUpdate({
          target: [grades.userId, grades.subject],
          set: { targetScore: body.targetScore, baselineScore: body.baselineScore ?? null, achievedAt: null, updatedAt: new Date() },
        })
        .returning();
      return { goal: rows[0] };
    },
  }),

  route({
    method: "POST",
    path: "/grades/analyze",
    auth: "user",
    rate: { limit: 20, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const stats = await subjectStats(user.userId);
      if (!stats.length) throw fail("REQ_NO_GRADE_DATA");
      const deterministic = stats.map((s) => {
        const arrow = s.trend === "up" ? "上升" : s.trend === "down" ? "下降" : s.trend === "volatile" ? "波動" : "持平";
        return `${s.subject} ${s.series.map((x) => Math.round(x.percentage)).join(" → ")}，目前呈現${arrow}趨勢（平均 ${s.average}）。`;
      });
      let aiSummary = "";
      let priority = [...stats].sort((a, b) => a.average - b.average).slice(0, 3).map((s) => s.subject);
      if (aiConfigured()) {
        const { data } = await runAiJson<{ summary?: string; priority?: string[]; suggestions?: string[] }>(
          {
            feature: "grade_analysis",
            userId: user.userId,
            system: "你是台灣國高中學習教練 Novi。只根據提供的真實數據分析，不得杜撰數據。回傳 JSON：{summary, priority:[科目], suggestions:[3 條建議]}。使用繁體中文。",
            parts: [{ kind: "text", text: `學生成績統計：${JSON.stringify(stats)}` }],
            maxOutputTokens: 900,
          },
          {},
        );
        aiSummary = data.summary ?? "";
        if (Array.isArray(data.priority) && data.priority.length) priority = data.priority.slice(0, 3);
        return { facts: deterministic, summary: aiSummary, priority, suggestions: data.suggestions ?? [], aiUsed: true };
      }
      return {
        facts: deterministic,
        summary: `你目前有 ${stats.length} 個科目資料，平均最低的是 ${priority[0]}。`,
        priority,
        suggestions: priority.map((p) => `優先安排 ${p} 的複習與錯題重做。`),
        aiUsed: false,
      };
    },
  }),

  /* -------------------------------------------------------- exams */
  route({
    method: "GET",
    path: "/exams",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const list = await db.select().from(exams).where(eq(exams.userId, user.userId)).orderBy(asc(exams.examDate));
      const out = [];
      for (const e of list) {
        const subs = await db.select().from(examSubjects).where(eq(examSubjects.examId, e.id));
        out.push({ ...e, subjects: subs, daysLeft: daysBetween(todayStr(), e.examDate) });
      }
      return { exams: out };
    },
  }),

  route({
    method: "POST",
    path: "/exams",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await assertExamDateInputOpen();
      const body = await ctx.json(
        z.object({
          name: z.string().min(1).max(60),
          examDate: zDate,
          note: z.string().max(300).optional(),
          subjects: z
            .array(z.object({ subject: z.string().min(1).max(20), scope: z.string().max(300).optional(), targetScore: z.number().min(0).max(100).optional() }))
            .max(12)
            .optional(),
        }),
      );
      const rows = await db.insert(exams).values({ userId: user.userId, name: body.name, examDate: body.examDate, note: body.note ?? "" }).returning();
      for (const s of body.subjects ?? []) {
        await db.insert(examSubjects).values({ examId: rows[0].id, subject: s.subject, scope: s.scope ?? "", targetScore: s.targetScore ?? null });
      }
      await buildPlan(user.userId, todayStr());
      return { exam: rows[0] };
    },
  }),

  route({
    method: "DELETE",
    path: "/exams/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const deleted = await db.delete(exams).where(and(eq(exams.id, ctx.params.id), eq(exams.userId, user.userId))).returning({ id: exams.id });
      if (!deleted[0]) throw notFound("找不到這場考試");
      return { deleted: true };
    },
  }),

  /* --------------------------------------------------------- plan */
  route({
    method: "GET",
    path: "/plan",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const date = ctx.query.get("date") ?? todayStr();
      const existing = (await db.select().from(studyPlans).where(and(eq(studyPlans.userId, user.userId), eq(studyPlans.planDate, date))).limit(1))[0];
      return { plan: existing ?? (await buildPlan(user.userId, date)) };
    },
  }),

  route({
    method: "POST",
    path: "/plan/regenerate",
    auth: "user",
    rate: { limit: 20, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const plan = await buildPlan(user.userId, todayStr());
      return { plan };
    },
  }),

  route({
    method: "POST",
    path: "/plan/block-done",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ index: z.number().int().min(0).max(20), done: z.boolean() }));
      const date = todayStr();
      const plan = (await db.select().from(studyPlans).where(and(eq(studyPlans.userId, user.userId), eq(studyPlans.planDate, date))).limit(1))[0];
      if (!plan) throw notFound("今天還沒有讀書計畫");
      const blocks = [...plan.blocks];
      if (!blocks[body.index]) throw badRequest("找不到這個學習區塊");
      blocks[body.index] = { ...blocks[body.index], done: body.done };
      const updated = await db.update(studyPlans).set({ blocks }).where(eq(studyPlans.id, plan.id)).returning();
      if (body.done) {
        await recordStudy({ userId: user.userId, kind: "plan_block", subject: blocks[body.index].subject, minutes: blocks[body.index].minutes });
        await grantLearningReward({
          userId: user.userId,
          nova: 5,
          xp: 10,
          reason: `完成今日計畫：${blocks[body.index].subject}`,
          idempotencyKey: `planblock:${plan.id}:${body.index}`,
        });
      }
      return { plan: updated[0] };
    },
  }),

  /* -------------------------------------------------------- focus */
  route({
    method: "POST",
    path: "/focus/start",
    auth: "user",
    rate: { limit: 10, windowSec: 3600, key: "focus-start" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ minutes: z.number().int().min(1).max(300) }));
      const now = new Date();
      const rows = await db.transaction(async (tx) => {
        await tx.update(focusSessions).set({ status: "cancelled", completedAt: now }).where(and(eq(focusSessions.userId, user.userId), inArray(focusSessions.status, ["running", "paused"])));
        return tx.insert(focusSessions).values({ userId: user.userId, minutes: 0, plannedMinutes: body.minutes, elapsedSeconds: 0, status: "running", startedAt: now, rewardGranted: false, studyRecorded: false, completedAt: null }).returning();
      });
      return { session: rows[0] };
    },
  }),

  route({
    method: "POST",
    path: "/focus/pause",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
      const session = (await db.select().from(focusSessions).where(and(eq(focusSessions.id, body.sessionId), eq(focusSessions.userId, user.userId), eq(focusSessions.status, "running"))).limit(1))[0];
      if (!session) throw badRequest("找不到進行中的專注計時，請重新開始");
      const now = new Date();
      const elapsedSeconds = session.elapsedSeconds + Math.max(0, Math.floor((now.getTime() - session.startedAt.getTime()) / 1000));
      const rows = await db.update(focusSessions).set({ status: "paused", elapsedSeconds, pausedAt: now }).where(and(eq(focusSessions.id, session.id), eq(focusSessions.userId, user.userId), eq(focusSessions.status, "running"))).returning();
      if (!rows[0]) throw badRequest("專注計時狀態已變更，請重新整理");
      return { session: rows[0] };
    },
  }),

  route({
    method: "POST",
    path: "/focus/resume",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
      const now = new Date();
      const rows = await db.update(focusSessions).set({ status: "running", startedAt: now, pausedAt: null }).where(and(eq(focusSessions.id, body.sessionId), eq(focusSessions.userId, user.userId), eq(focusSessions.status, "paused"))).returning();
      if (!rows[0]) throw badRequest("找不到暫停中的專注計時，請重新開始");
      return { session: rows[0] };
    },
  }),

  route({
    method: "POST",
    path: "/focus/cancel",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
      const rows = await db.update(focusSessions).set({ status: "cancelled", completedAt: new Date() }).where(and(eq(focusSessions.id, body.sessionId), eq(focusSessions.userId, user.userId), inArray(focusSessions.status, ["running", "paused"]))).returning({ id: focusSessions.id });
      return { cancelled: Boolean(rows[0]) };
    },
  }),

  route({
    method: "POST",
    path: "/focus/complete",
    auth: "user",
    rate: { limit: 30, windowSec: 3600, key: "focus-complete" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sessionId: z.string().uuid(), subject: z.string().min(1).max(20), reflection: z.string().max(500).optional() }));
      let session = (await db.select().from(focusSessions).where(and(eq(focusSessions.id, body.sessionId), eq(focusSessions.userId, user.userId))).limit(1))[0];
      if (!session || session.status === "cancelled") throw badRequest("專注計時不存在或已取消，請重新開始");
      if (session.status !== "completed") {
        const now = new Date();
        const elapsed = session.elapsedSeconds + (session.status === "running" ? Math.max(0, Math.floor((now.getTime() - session.startedAt.getTime()) / 1000)) : 0);
        const billableSeconds = Math.min(elapsed, session.plannedMinutes * 60);
        const minutes = Math.floor(billableSeconds / 60);
        if (minutes < 1) throw badRequest("至少專注一分鐘後才能完成記錄");
        const completed = await db.update(focusSessions).set({ minutes, subject: body.subject, reflection: body.reflection ?? "", elapsedSeconds: billableSeconds, status: "completed", completedAt: now, pausedAt: null }).where(and(eq(focusSessions.id, session.id), eq(focusSessions.userId, user.userId), inArray(focusSessions.status, ["running", "paused"]))).returning();
        if (!completed[0]) throw badRequest("專注計時狀態已變更，請重新整理");
        session = completed[0];
      }
      let streak = 0;
      if (!session.studyRecorded) {
        const recorded = await recordStudy({ userId: user.userId, kind: "focus", subject: session.subject, minutes: session.minutes, detail: { sessionId: session.id } });
        streak = recorded.streak;
        await db.update(focusSessions).set({ studyRecorded: true }).where(and(eq(focusSessions.id, session.id), eq(focusSessions.userId, user.userId), eq(focusSessions.studyRecorded, false)));
      }
      let reward = { nova: 0, xp: 0 };
      if (!session.rewardGranted) {
        reward = await grantLearningReward({ userId: user.userId, nova: Math.max(3, Math.round(session.minutes / 5)), xp: Math.max(5, session.minutes * 2), reason: `專注學習 ${session.minutes} 分鐘`, idempotencyKey: `focus:${session.id}` });
        await db.update(focusSessions).set({ rewardGranted: true }).where(and(eq(focusSessions.id, session.id), eq(focusSessions.userId, user.userId), eq(focusSessions.rewardGranted, false)));
      }
      session = (await db.select().from(focusSessions).where(eq(focusSessions.id, session.id)).limit(1))[0] ?? session;
      return { session, reward, streak };
    },
  }),

  route({
    method: "GET",
    path: "/focus/history",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db.select().from(focusSessions).where(and(eq(focusSessions.userId, user.userId), eq(focusSessions.status, "completed"), sql`${focusSessions.completedAt} is not null`)).orderBy(desc(focusSessions.completedAt)).limit(50);
      return { sessions: rows };
    },
  }),

  /* --------------------------------------------------- daily tasks */
  route({
    method: "GET",
    path: "/tasks/daily",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return { tasks: await ensureDailyTasks(user.userId) };
    },
  }),

  route({
    method: "POST",
    path: "/tasks/daily/:id/claim",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return claimDailyTask(user.userId, ctx.params.id);
    },
  }),

  route({
    method: "GET",
    path: "/tasks",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db.select().from(tasks).where(eq(tasks.userId, user.userId)).orderBy(desc(tasks.createdAt)).limit(100);
      const hw = await db.select().from(assignments).where(eq(assignments.userId, user.userId)).orderBy(asc(assignments.dueDate)).limit(100);
      return { tasks: rows, assignments: hw };
    },
  }),

  route({
    method: "POST",
    path: "/tasks",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({ title: z.string().min(1).max(120), detail: z.string().max(1000).optional(), dueDate: zDate.nullable().optional(), source: z.string().max(30).optional() }),
      );
      const rows = await db
        .insert(tasks)
        .values({ userId: user.userId, title: body.title, detail: body.detail ?? "", dueDate: body.dueDate ?? null, source: body.source ?? "manual" })
        .returning();
      return { task: rows[0] };
    },
  }),

  route({
    method: "PATCH",
    path: "/tasks/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ done: z.boolean().optional(), title: z.string().min(1).max(120).optional() }));
      const rows = await db
        .update(tasks)
        .set(body)
        .where(and(eq(tasks.id, ctx.params.id), eq(tasks.userId, user.userId)))
        .returning();
      if (!rows[0]) throw notFound("找不到任務");
      return { task: rows[0] };
    },
  }),

  route({
    method: "DELETE",
    path: "/tasks/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await db.delete(tasks).where(and(eq(tasks.id, ctx.params.id), eq(tasks.userId, user.userId)));
      return { deleted: true };
    },
  }),

  route({
    method: "POST",
    path: "/assignments",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ title: z.string().min(1).max(120), subject: z.string().max(20), dueDate: zDate, note: z.string().max(500).optional() }));
      const rows = await db.insert(assignments).values({ userId: user.userId, ...body, note: body.note ?? "" }).returning();
      return { assignment: rows[0] };
    },
  }),

  route({
    method: "PATCH",
    path: "/assignments/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ done: z.boolean() }));
      const rows = await db
        .update(assignments)
        .set({ done: body.done })
        .where(and(eq(assignments.id, ctx.params.id), eq(assignments.userId, user.userId)))
        .returning();
      if (!rows[0]) throw notFound("找不到作業");
      return { assignment: rows[0] };
    },
  }),

  /* ------------------------------------------------------- report */
  route({
    method: "GET",
    path: "/report",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const range = ctx.query.get("range") ?? "week";
      const days = range === "month" ? 30 : range === "last_week" ? 14 : 7;
      const from = addDaysStr(todayStr(), -days + 1);
      const to = range === "last_week" ? addDaysStr(todayStr(), -7) : todayStr();

      const records = await db
        .select()
        .from(studyRecords)
        .where(and(eq(studyRecords.userId, user.userId), gte(studyRecords.recordDate, from), lte(studyRecords.recordDate, to)));

      const daily = new Map<string, number>();
      const bySubject = new Map<string, number>();
      for (const r of records) {
        daily.set(r.recordDate, (daily.get(r.recordDate) ?? 0) + r.minutes);
        bySubject.set(r.subject, (bySubject.get(r.subject) ?? 0) + r.minutes);
      }
      const dailySeries: Array<{ date: string; minutes: number }> = [];
      for (let i = days - 1; i >= 0; i -= 1) {
        const d = addDaysStr(to, -i);
        dailySeries.push({ date: d, minutes: daily.get(d) ?? 0 });
      }

      const [xpSum] = await db
        .select({ total: sql<number>`coalesce(sum(${studyRecords.minutes}),0)::int` })
        .from(studyRecords)
        .where(and(eq(studyRecords.userId, user.userId), gte(studyRecords.recordDate, from)));

      const attempts = await db
        .select()
        .from(quizAttempts)
        .where(and(eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "submitted")))
        .orderBy(desc(quizAttempts.submittedAt))
        .limit(20);

      const [resolved] = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(wrongQuestions)
        .where(and(eq(wrongQuestions.userId, user.userId), sql`${wrongQuestions.resolvedAt} is not null`));
      const [openWrong] = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(wrongQuestions)
        .where(and(eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt)));

      const tasksDone = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(dailyTasks)
        .where(and(eq(dailyTasks.userId, user.userId), gte(dailyTasks.taskDate, from), sql`${dailyTasks.claimedAt} is not null`));

      const novi = (await db.select().from(assistantProfiles).where(eq(assistantProfiles.userId, user.userId)).limit(1))[0];
      const nova = (await db.select().from(novaAccounts).where(eq(novaAccounts.userId, user.userId)).limit(1))[0];

      return {
        range,
        from,
        to,
        totalMinutes: xpSum?.total ?? 0,
        dailySeries,
        subjectSplit: [...bySubject.entries()].map(([subject, minutes]) => ({ subject, minutes })).sort((a, b) => b.minutes - a.minutes),
        attempts,
        wrongResolved: resolved?.count ?? 0,
        wrongOpen: openWrong?.count ?? 0,
        tasksClaimed: tasksDone[0]?.count ?? 0,
        streak: await streakDays(user.userId),
        xp: novi?.xp ?? 0,
        level: novi?.level ?? 1,
        nova: nova?.balance ?? 0,
        stats: await subjectStats(user.userId),
      };
    },
  }),

  route({
    method: "GET",
    path: "/wrong-questions",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const subject = ctx.query.get("subject")?.trim();
      const page = Math.max(1, Number(ctx.query.get("page") ?? 1) || 1);
      const limit = Math.min(50, Math.max(1, Number(ctx.query.get("limit") ?? 20) || 20));
      const filters = [eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt), ...(subject ? [eq(wrongQuestions.subject, subject)] : [])];
      const rows = await db.select({ wrong: wrongQuestions, question: questions }).from(wrongQuestions).innerJoin(questions, eq(questions.id, wrongQuestions.questionId)).where(and(...filters)).orderBy(desc(wrongQuestions.lastWrongAt)).limit(limit).offset((page - 1) * limit);
      const [{ count: total }] = await db.select({ count: sql<number>`count(*)::int` }).from(wrongQuestions).where(and(...filters));
      return { items: rows.map((row) => ({ ...row.wrong, question: row.question })), page, limit, total, hasNext: page * limit < Number(total) };
    },
  }),

  route({
    method: "POST",
    path: "/wrong-questions/:id/answer",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ response: z.array(z.string().max(500)).max(10), idempotencyKey: z.string().max(100).optional() }));
      const row = (await db.select({ wrong: wrongQuestions, question: questions }).from(wrongQuestions).innerJoin(questions, eq(questions.id, wrongQuestions.questionId)).where(and(eq(wrongQuestions.id, ctx.params.id), eq(wrongQuestions.userId, user.userId))).limit(1))[0];
      if (!row) throw notFound("找不到這題錯題");
      const expected = row.question.answer.map((value) => String(value).trim().toLocaleLowerCase());
      const actual = body.response.map((value) => value.trim().toLocaleLowerCase());
      const correct = expected.length === actual.length && expected.every((value) => actual.includes(value));
      const nextMastery = Math.min(100, Math.max(0, row.wrong.mastery + (correct ? 25 : -5)));
      const updated = (await db.update(wrongQuestions).set({ mastery: nextMastery, reviewCount: sql`${wrongQuestions.reviewCount} + 1`, wrongCount: correct ? row.wrong.wrongCount : sql`${wrongQuestions.wrongCount} + 1`, resolvedAt: correct && nextMastery >= 80 ? new Date() : null, nextReviewAt: new Date(Date.now() + (correct ? 3 : 1) * 86_400_000) }).where(eq(wrongQuestions.id, row.wrong.id)).returning())[0];
      return { correct, expected: row.question.answer, explanation: row.question.explanation, item: updated };
    },
  }),

  route({
    method: "GET",
    path: "/adaptive/next",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      try {
        const dueItems = await db.select().from(reviewItems).where(and(eq(reviewItems.userId, user.userId), lte(reviewItems.dueAt, new Date()), ne(reviewItems.state, "suspended"))).orderBy(asc(reviewItems.dueAt)).limit(20);
      const weakConcepts = await db.select().from(knowledgeNodes).where(and(eq(knowledgeNodes.userId, user.userId), sql`${knowledgeNodes.mastery} < 70`)).orderBy(asc(knowledgeNodes.mastery), desc(knowledgeNodes.updatedAt)).limit(10);
      const since = new Date(Date.now() - 30 * 86_400_000);
      const [eventSummary] = await db.select({ total: count(), correct: sql<number>`coalesce(sum(case when ${learningEvents.correct} then 1 else 0 end),0)::int`, seconds: sql<number>`coalesce(sum(${learningEvents.durationSec}),0)::int`, activeDays: sql<number>`count(distinct date(${learningEvents.occurredAt}))::int` }).from(learningEvents).where(and(eq(learningEvents.userId, user.userId), gte(learningEvents.occurredAt, since)));
      const weakSubjects = await db.select({ subject: wrongQuestions.subject, count: sql<number>`count(*)::int` }).from(wrongQuestions).where(and(eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt))).groupBy(wrongQuestions.subject).orderBy(desc(sql`count(*)`)).limit(5);
      const recommendations = [
        ...(dueItems.length ? [{ kind: "review", priority: 1, title: `先複習 ${dueItems.length} 個到期項目`, reason: "依 FSRS 排程，現在是較有效率的回憶時機。", count: dueItems.length }] : []),
        ...weakConcepts.slice(0, 3).map((node, index) => ({ kind: "concept", priority: 2 + index, title: `補強「${node.title}」`, reason: `目前熟練度約 ${node.mastery}%，建議先閱讀相關教材，再做一次主動回憶。`, nodeId: node.id, mastery: node.mastery })),
        ...(weakSubjects[0] ? [{ kind: "wrong", priority: 6, title: `處理 ${weakSubjects[0].subject} 錯題`, reason: `目前有 ${weakSubjects[0].count} 題未解決錯題，適合安排短時段集中修正。`, subject: weakSubjects[0].subject, count: weakSubjects[0].count }] : []),
      ].slice(0, 6);
      return {
        generatedAt: new Date().toISOString(),
        metrics: { reviewsDue: dueItems.length, events30d: Number(eventSummary?.total ?? 0), correctEvents30d: Number(eventSummary?.correct ?? 0), studySeconds30d: Number(eventSummary?.seconds ?? 0), activeDays30d: Number(eventSummary?.activeDays ?? 0) },
        dueItems,
        weakConcepts,
        weakSubjects,
        recommendations,
        };
      } catch (error) {
        console.error("[adaptive] read failed; returning empty plan", error);
        return { generatedAt: new Date().toISOString(), metrics: { reviewsDue: 0, events30d: 0, correctEvents30d: 0, studySeconds30d: 0, activeDays30d: 0 }, dueItems: [], weakConcepts: [], weakSubjects: [], recommendations: [], degraded: true };
      }
    },
  }),

  route({
    method: "GET",
    path: "/achievements",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const defs = await db.select().from(achievements).orderBy(asc(achievements.sortOrder));
      const mine = await db.select().from(userAchievements).where(eq(userAchievements.userId, user.userId));
      return {
        achievements: defs.map((d) => {
          const m = mine.find((x) => x.achievementId === d.id);
          return { ...d, progress: m?.progress ?? 0, unlockedAt: m?.unlockedAt ?? null };
        }),
      };
    },
  }),

  route({
    method: "GET",
    path: "/search",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const q = (ctx.query.get("q") ?? "").trim();
      if (q.length < 1) return { results: [] };
      const like = `%${q}%`;
      const tsQuery = q.replace(/[!&|():*<>]/g, " ").trim() || q;
      const [mats, nts, qzs, words, wrongs, ai, acts] = await Promise.all([
        db.execute(sql`
          select 'material' as kind, id::text, title, subject, created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(content,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from study_materials
          where user_id = ${user.userId} and (title ilike ${like} or content ilike ${like} or to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(content,'')) @@ websearch_to_tsquery('simple', ${tsQuery}))
          order by rank desc, created_at desc limit 12`),
        db.execute(sql`
          select 'note' as kind, id::text, title, subject, created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(body,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from notes
          where user_id = ${user.userId} and (title ilike ${like} or body ilike ${like} or to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(body,'')) @@ websearch_to_tsquery('simple', ${tsQuery}))
          order by rank desc, created_at desc limit 12`),
        db.execute(sql`
          select 'quiz' as kind, id::text, title, subject, created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(title,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from quizzes
          where user_id = ${user.userId} and (title ilike ${like} or to_tsvector('simple', coalesce(title,'')) @@ websearch_to_tsquery('simple', ${tsQuery}))
          order by rank desc, created_at desc limit 8`),
        db.execute(sql`
          select 'vocabulary' as kind, id::text, word as title, '單字' as subject, created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(word,'') || ' ' || coalesce(meaning,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from daily_words
          where word ilike ${like} or meaning ilike ${like} or to_tsvector('simple', coalesce(word,'') || ' ' || coalesce(meaning,'')) @@ websearch_to_tsquery('simple', ${tsQuery})
          order by rank desc, word asc limit 12`),
        db.execute(sql`
          select 'wrong' as kind, w.id::text, left(q.stem, 100) as title, w.subject, w.last_wrong_at as created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(q.stem,'') || ' ' || coalesce(w.reason,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from wrong_questions w join questions q on q.id = w.question_id
          where w.user_id = ${user.userId} and (q.stem ilike ${like} or w.reason ilike ${like} or to_tsvector('simple', coalesce(q.stem,'') || ' ' || coalesce(w.reason,'')) @@ websearch_to_tsquery('simple', ${tsQuery}))
          order by rank desc, w.last_wrong_at desc limit 10`),
        db.execute(sql`
          select 'ai_conversation' as kind, c.id::text, c.title, 'Novi' as subject, c.updated_at as created_at,
            ts_rank_cd(to_tsvector('simple', coalesce(c.title,'') || ' ' || coalesce(m.content,'')), websearch_to_tsquery('simple', ${tsQuery})) as rank
          from ai_conversations c join ai_messages m on m.conversation_id = c.id
          where c.user_id = ${user.userId} and (c.title ilike ${like} or m.content ilike ${like} or to_tsvector('simple', coalesce(c.title,'') || ' ' || coalesce(m.content,'')) @@ websearch_to_tsquery('simple', ${tsQuery}))
          order by rank desc, c.updated_at desc limit 10`),
        db.select({ id: activities.id, title: activities.title, startsAt: activities.startsAt }).from(activities).where(and(eq(activities.published, true), sql`${activities.title} ilike ${like}`)).limit(5),
      ]);
      const resultRows = [
        ...(mats.rows as Array<Record<string, unknown>>),
        ...(nts.rows as Array<Record<string, unknown>>),
        ...(qzs.rows as Array<Record<string, unknown>>),
        ...(words.rows as Array<Record<string, unknown>>),
        ...(wrongs.rows as Array<Record<string, unknown>>),
        ...(ai.rows as Array<Record<string, unknown>>),
        ...acts.map((a) => ({ kind: "activity", id: a.id, title: a.title, subject: "活動", created_at: a.startsAt })),
      ];
      return { query: q, mode: "postgres-hybrid", results: resultRows.slice(0, 60) };
    },
  }),

  route({
    method: "GET",
    path: "/words/catalog",
    auth: "user",
    handler: async () => {
      await ensureSeeded();
      const rows = await db.execute(sql`select level, count(*)::int as count from daily_words where level in ('junior', 'senior') group by level`);
      const counts = new Map(rows.rows.map((row) => [String(row.level), Number(row.count)]));
      const settingRow = (await db.select().from(platformSettings).where(eq(platformSettings.key, "challenge_vocabulary_source")).limit(1))[0];
      const setting = (settingRow?.value ?? {}) as { manualOpen?: boolean; minimumWords?: number };
      const totalWords = [...counts.values()].reduce((sum, value) => sum + value, 0);
      const minimumWords = Math.max(100, Number(setting.minimumWords ?? 100));
      return {
        sourceAvailability: { unlocked: setting.manualOpen === true || totalWords >= minimumWords, totalWords, minimumWords, manualOpen: setting.manualOpen === true },
        tracks: [
          { id: "senior", label: "高中 7000 單挑戰", description: "依高中英文參考詞彙表，適合高中學習與大考準備", count: counts.get("senior") ?? 0 },
          { id: "junior", label: "國中 2000 單挑戰", description: "依國中英文 2000 字，打好基礎字彙力", count: counts.get("junior") ?? 0 },
        ],
      };
    },
  }),

  route({
    method: "GET",
    path: "/vocabulary-overview/catalog",
    auth: "user",
    handler: async () => {
      const rows = await db.execute(sql`select level, count(*)::int as count from daily_words where level in ('junior', 'senior') group by level`);
      const counts = new Map(rows.rows.map((row) => [String(row.level), Number(row.count)]));
      return {
        levels: [
          { id: "junior", label: "國中 2000 字", description: "教育部 108 課綱附錄五常用 2,000 字參考字彙", count: counts.get("junior") ?? 0, target: 2000, sourceUrl: "https://cirn.k12ea.gov.tw/TWELVE/List.aspx?fid=11064" },
          { id: "senior", label: "高中官方約 6000 字", description: "大考中心 111 學年度起適用高中英文參考詞彙表；官方文件載明約 6,000 詞條", count: counts.get("senior") ?? 0, target: 6000, sourceUrl: "https://www.ceec.edu.tw/xmdoc?xsmsid=0K213553204833715309" },
        ],
      };
    },
  }),

  route({
    method: "GET",
    path: "/vocabulary-overview/suggestions",
    auth: "user",
    handler: async (ctx) => {
      const level = ctx.query.get("level") === "senior" ? "senior" : "junior";
      const query = (ctx.query.get("q") ?? "").trim().slice(0, 60);
      if (!query) return { suggestions: [] };
      const pattern = `%${query}%`;
      const prefix = `${query}%`;
      const rows = await db.execute(sql`
        select dw.word, dw.meaning, dw.level
        from daily_words dw
        where dw.level = ${level}
          and (dw.word ilike ${pattern} or dw.meaning ilike ${pattern})
        order by case when dw.word ilike ${prefix} then 0 else 1 end, lower(trim(dw.word)), dw.id
        limit 8
      `);
      return { suggestions: rows.rows.map((row) => ({ word: String(row.word ?? ""), meaning: String(row.meaning ?? ""), level: String(row.level ?? level) })) };
    },
  }),

  route({
    method: "GET",
    path: "/vocabulary-overview/:level",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const level = ctx.params.level === "senior" || ctx.params.level === "junior" ? ctx.params.level : null;
      if (!level) throw badRequest("單字程度只能選擇 junior 或 senior");
      const letter = (ctx.query.get("letter") ?? "all").trim().toUpperCase();
      if (letter !== "ALL" && !/^[A-Z]$/.test(letter)) throw badRequest("字母只能選擇 A 到 Z 或 all");
      const search = (ctx.query.get("search") ?? "").trim().slice(0, 80);
      // The raw queries below alias daily_words as `dw`; referencing the
      // Drizzle column here emits "daily_words"."word", which PostgreSQL
      // rejects because only the `dw` alias is visible in these queries.
      const letterFilter = letter !== "ALL" && /^[A-Z]$/.test(letter) ? sql`and upper(left(trim(dw.word), 1)) = ${letter}` : sql``;
      const searchFilter = search ? sql`and (dw.word ilike ${`%${search}%`} or dw.meaning ilike ${`%${search}%`} or coalesce(dw.example, '') ilike ${`%${search}%`} or coalesce(dw.example_zh, '') ilike ${`%${search}%`} or coalesce(dw.part_of_speech, '') ilike ${`%${search}%`} or cast(coalesce(dw.meanings, '[]'::jsonb) as text) ilike ${`%${search}%`} or cast(coalesce(dw.phrases, '[]'::jsonb) as text) ilike ${`%${search}%`})` : sql``;
      const requestedLimit = Number(ctx.query.get("limit") ?? 120);
      const requestedOffset = Number(ctx.query.get("offset") ?? 0);
      const limit = Number.isFinite(requestedLimit) ? Math.min(Math.max(Math.trunc(requestedLimit), 1), 200) : 120;
      const offset = Number.isFinite(requestedOffset) ? Math.max(Math.trunc(requestedOffset), 0) : 0;
      const totalRows = await db.execute(sql`select count(*)::int as count from daily_words dw where dw.level = ${level} ${letterFilter} ${searchFilter}`);
      const total = Number(totalRows.rows[0]?.count ?? 0);
      const rows = await db.execute(sql`
        select
          dw.id,
          dw.word,
          dw.meaning,
          dw.meanings,
          dw.phrases,
          dw.part_of_speech as "partOfSpeech",
          dw.us_phonetic as phonetic,
          dw.example,
          dw.example_zh as "exampleZh",
          coalesce(wp.familiarity, 0)::int as familiarity,
          coalesce(wp.correct_count, 0)::int as "correctCount",
          coalesce(wp.wrong_count, 0)::int as "wrongCount"
        from daily_words dw
        left join word_progress wp on wp.word_id = dw.id and wp.user_id = ${user.userId}
        where dw.level = ${level} ${letterFilter} ${searchFilter}
        order by lower(trim(dw.word)), dw.id
        limit ${limit} offset ${offset}
      `);
      return { level, letter: letter === "ALL" ? "all" : letter, count: rows.rows.length, total, hasMore: offset + rows.rows.length < total, words: rows.rows };
    },
  }),

  route({
    method: "GET",
    path: "/words/daily",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, user.userId)).limit(1))[0];
      // 同一學制的所有使用者每天看到同一批單字；個人設定只影響學習提醒，不改變共同題目。
      const dailyTarget = 10;
      const requestedTrack = ctx.query.get("track");
      const track = requestedTrack === "senior" || requestedTrack === "junior" ? requestedTrack : settings?.schoolLevel === "senior" ? "senior" : "junior";
      const dateKey = taipeiDateKey();
      const [{ total }] = await db.select({ total: count() }).from(dailyWords).where(eq(dailyWords.level, track));
      const totalWords = Number(total ?? 0);
      const resetAt = "每天 00:00（台灣時間）";
      if (!totalWords) return { words: [], level: track, track, count: 0, dailyTarget, appearedCount: 0, totalWords: 0, resetAt, appearanceDate: dateKey };
      const previousAppearances = await db.select({ wordId: dailyWordAppearances.wordId, appearanceDate: dailyWordAppearances.appearanceDate }).from(dailyWordAppearances).innerJoin(dailyWords, eq(dailyWords.id, dailyWordAppearances.wordId)).where(and(eq(dailyWordAppearances.userId, user.userId), eq(dailyWords.level, track)));
      const todayWordIds = new Set(previousAppearances.filter((row) => row.appearanceDate === dateKey).map((row) => row.wordId));
      const priorWordIds = new Set(previousAppearances.filter((row) => row.appearanceDate < dateKey).map((row) => row.wordId));
      const priorUniqueCount = priorWordIds.size;
      const offset = priorUniqueCount % totalWords;
      const fetchWords = (limit: number, skip: number) => db
        .select({
          id: dailyWords.id,
          word: dailyWords.word,
          meaning: dailyWords.meaning,
          meanings: dailyWords.meanings,
          phrases: dailyWords.phrases,
          part_of_speech: dailyWords.partOfSpeech,
          phonetic: dailyWords.usPhonetic,
          example: dailyWords.example,
          example_zh: dailyWords.exampleZh,
          level: dailyWords.level,
          familiarity: sql<number>`coalesce(${wordProgress.familiarity}, 0)`,
          correct_count: sql<number>`coalesce(${wordProgress.correctCount}, 0)`,
          wrong_count: sql<number>`coalesce(${wordProgress.wrongCount}, 0)`,
          memory_tip: wordProgress.memoryTip,
        })
        .from(dailyWords)
        .leftJoin(wordProgress, and(eq(wordProgress.wordId, dailyWords.id), eq(wordProgress.userId, user.userId)))
        .where(eq(dailyWords.level, track))
        .orderBy(asc(dailyWords.word))
        .limit(limit)
        .offset(skip);
      const fetchTodayWords = (ids: string[]) => ids.length
        ? db.select({
            id: dailyWords.id,
            word: dailyWords.word,
            meaning: dailyWords.meaning,
            meanings: dailyWords.meanings,
            phrases: dailyWords.phrases,
            part_of_speech: dailyWords.partOfSpeech,
            phonetic: dailyWords.usPhonetic,
            example: dailyWords.example,
            example_zh: dailyWords.exampleZh,
            level: dailyWords.level,
            familiarity: sql<number>`coalesce(${wordProgress.familiarity}, 0)`,
            correct_count: sql<number>`coalesce(${wordProgress.correctCount}, 0)`,
            wrong_count: sql<number>`coalesce(${wordProgress.wrongCount}, 0)`,
            memory_tip: wordProgress.memoryTip,
          }).from(dailyWords).leftJoin(wordProgress, and(eq(wordProgress.wordId, dailyWords.id), eq(wordProgress.userId, user.userId))).where(inArray(dailyWords.id, ids)).orderBy(asc(dailyWords.word))
        : Promise.resolve([] as Awaited<ReturnType<typeof fetchWords>>);
      const todayRows = await fetchTodayWords([...todayWordIds]);
      const first = todayRows.length ? todayRows : await fetchWords(dailyTarget, offset);
      const remaining = dailyTarget - first.length;
      const rows = remaining > 0 ? [...first, ...(await fetchWords(remaining, (offset + first.length) % totalWords))] : first;
      if (rows.length) {
        await db.insert(dailyWordAppearances).values(rows.map((row) => ({ userId: user.userId, wordId: row.id, appearanceDate: dateKey }))).onConflictDoNothing();
      }
      const exampleRows = await db
        .select({ wordId: wordExamples.wordId, english: wordExamples.english, chinese: wordExamples.chinese, level: wordExamples.level, sourceKind: wordExamples.sourceKind, createdAt: wordExamples.createdAt })
        .from(wordExamples)
        .where(inArray(wordExamples.wordId, rows.map((row) => row.id)))
        .orderBy(asc(wordExamples.createdAt));
      const examplesByWord = new Map<string, Array<{ english: string; chinese: string; level: string; sourceKind: string }>>();
      for (const example of exampleRows) {
        const list = examplesByWord.get(example.wordId) ?? [];
        const normalized = example.english.trim().toLocaleLowerCase().replace(/[^a-z0-9]+/g, " ").trim();
        if (normalized && !list.some((item) => item.english.trim().toLocaleLowerCase().replace(/[^a-z0-9]+/g, " ").trim() === normalized)) {
          list.push({ english: example.english, chinese: example.chinese, level: example.level, sourceKind: example.sourceKind });
        }
        examplesByWord.set(example.wordId, list);
      }
      const enrichedRows = rows.map((row) => {
        const relatedExamples = examplesByWord.get(row.id) ?? [];
        const examples = relatedExamples.length
          ? relatedExamples
          : row.example.trim()
            ? [{ english: row.example, chinese: row.example_zh, level: "一般", sourceKind: "source" }]
            : [];
        return { ...row, examples, exampleSentences: examples };
      });
      const appearanceRows = await db.select({ wordId: dailyWordAppearances.wordId }).from(dailyWordAppearances).innerJoin(dailyWords, eq(dailyWords.id, dailyWordAppearances.wordId)).where(and(eq(dailyWordAppearances.userId, user.userId), eq(dailyWords.level, track)));
      const appearedCount = new Set(appearanceRows.map((row) => row.wordId)).size;
      return { words: enrichedRows, level: track, track, count: enrichedRows.length, dailyTarget, appearedCount, totalWords, resetAt, appearanceDate: dateKey };
    },
  }),

  route({
    method: "GET",
    path: "/words/all",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const requestedTrack = ctx.query.get("track");
      const source = ctx.query.get("source");
      if (source === "vocabulary") {
        const settingRow = (await db.select().from(platformSettings).where(eq(platformSettings.key, "challenge_vocabulary_source")).limit(1))[0];
        const setting = (settingRow?.value ?? {}) as { manualOpen?: boolean; minimumWords?: number };
        const [{ total: vocabularyTotal }] = await db.select({ total: count() }).from(dailyWords);
        const minimumWords = Math.max(100, Number(setting.minimumWords ?? 100));
        if (setting.manualOpen !== true && Number(vocabularyTotal ?? 0) < minimumWords) throw badRequest(`字詞百科題庫尚未開放，目前 ${Number(vocabularyTotal ?? 0)}/${minimumWords} 個單字`);
      }
      const track = requestedTrack === "senior" || requestedTrack === "junior" ? requestedTrack : null;
      const q = (ctx.query.get("q") ?? "").trim().slice(0, 80);
      const requestedLimit = Number(ctx.query.get("limit") ?? 500);
      const requestedOffset = Number(ctx.query.get("offset") ?? 0);
      // 只有明確開放且透過 source=vocabulary 的百科挑戰可讀取全庫；一般查詢不可用 query 參數繞過解鎖。
      const unlockedOnly = source !== "vocabulary";
      const baseLimit = Number.isFinite(requestedLimit) ? Math.max(1, Math.min(100, Math.floor(requestedLimit))) : 60;
      const offset = Number.isFinite(requestedOffset) ? Math.max(0, Math.floor(requestedOffset)) : 0;
      const searchCondition = q ? sql`(${dailyWords.word} ilike ${`%${q}%`} or ${dailyWords.meaning} ilike ${`%${q}%`})` : undefined;
      const [{ total: catalogTotalRow }] = await db.select({ total: count() }).from(dailyWords).where(track ? eq(dailyWords.level, track) : undefined);
      const [{ total: totalRow }] = await db.select({ total: count() }).from(dailyWords).where(and(track ? eq(dailyWords.level, track) : undefined, searchCondition));
      const totalWords = Number(catalogTotalRow ?? 0);
      const unlockedCount = unlockedOnly
        ? Number((await db.select({ total: sql<number>`count(distinct ${dailyWordAppearances.wordId})::int` }).from(dailyWordAppearances).innerJoin(dailyWords, eq(dailyWords.id, dailyWordAppearances.wordId)).where(and(eq(dailyWordAppearances.userId, user.userId), track ? eq(dailyWords.level, track) : undefined)))[0]?.total ?? 0)
        : totalWords;
      const limit = baseLimit;
      const unlockedCondition = unlockedOnly
        ? sql`exists (select 1 from daily_word_appearances dwa where dwa.word_id = ${dailyWords.id} and dwa.user_id = ${user.userId})`
        : undefined;
      const rows = await db.select({
        id: dailyWords.id,
        word: dailyWords.word,
        meaning: dailyWords.meaning,
        meanings: dailyWords.meanings,
        phrases: dailyWords.phrases,
        partOfSpeech: dailyWords.partOfSpeech,
        example: dailyWords.example,
        exampleZh: dailyWords.exampleZh,
        level: dailyWords.level,
        familiarity: sql<number>`coalesce(${wordProgress.familiarity}, 0)`,
      }).from(dailyWords).leftJoin(wordProgress, and(eq(wordProgress.wordId, dailyWords.id), eq(wordProgress.userId, user.userId))).where(and(track ? eq(dailyWords.level, track) : undefined, searchCondition, unlockedCondition)).orderBy(asc(dailyWords.word)).limit(limit).offset(offset);
      return { words: rows, unlockedCount, totalWords, totalMatchingWords: Number(totalRow ?? 0), offset, limit, hasMore: offset + rows.length < Number(totalRow ?? 0), unlockedOnly };
    },
  }),
  route({
    method: "GET",
    path: "/exports/my-learning/estimate",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const settings = await exportSettings();
      const kind = ctx.query.get("kind") === "wrong" ? "wrong" : "vocabulary";
      if (!settings.enabled || !settings.allowedKinds.includes(kind)) throw fail("QUOTA_FEATURE_DISABLED", { message: "此匯出項目目前未開放" });
      if (settings.proOnly && !(await isProUser(user.userId))) throw fail("QUOTA_PRO_REQUIRED", { message: "學習紀錄匯出功能僅限 PRO 會員" });
      const file = await buildLearningExport(user.userId, kind);
      const novaCost = Math.max(settings.minimumNova, Math.ceil(file.bytes / 1024) * settings.novaPerKb);
      return { kind, bytes: file.bytes, rows: file.csv.split("\n").length - 1, novaCost, currency: "Nova", warning: `下載前會消耗 ${novaCost} Nova，檔案大小約 ${(file.bytes / 1024).toFixed(1)} KB。` };
    },
  }),
  route({
    method: "GET",
    path: "/exports/my-learning",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const settings = await exportSettings();
      const kind = ctx.query.get("kind") === "wrong" ? "wrong" : "vocabulary";
      if (!settings.enabled || !settings.allowedKinds.includes(kind)) throw fail("QUOTA_FEATURE_DISABLED", { message: "此匯出項目目前未開放" });
      if (settings.proOnly && !(await isProUser(user.userId))) throw fail("QUOTA_PRO_REQUIRED", { message: "學習紀錄匯出功能僅限 PRO 會員" });
      const file = await buildLearningExport(user.userId, kind);
      const novaCost = Math.max(settings.minimumNova, Math.ceil(file.bytes / 1024) * settings.novaPerKb);
      const charge = await grantNova({ userId: user.userId, amount: -novaCost, reason: `匯出學習紀錄：${kind}`, source: "learning_export", idempotencyKey: `export:${user.userId}:${kind}:${randomToken(12)}` });
      return new Response(file.csv, { headers: { "content-type": "text/csv; charset=utf-8", "content-disposition": `attachment; filename="studynova-${kind}.csv"`, "x-nova-charged": String(novaCost), "x-nova-balance": String(charge.balance) } });
    },
  }),
];

type GradeInputWindow = { enabled: boolean; startsAt: string | null; endsAt: string | null; open: boolean };

async function getGradeInputWindow(): Promise<GradeInputWindow> {
  const setting = (await db.select().from(platformSettings).where(eq(platformSettings.key, "grade_input_window")).limit(1))[0];
  const value = (setting?.value ?? {}) as { enabled?: boolean; startsAt?: string | null; endsAt?: string | null };
  const startsAt = value.startsAt || null;
  const endsAt = value.endsAt || null;
  const now = Date.now();
  const open = value.enabled !== false && (!startsAt || Number.isNaN(new Date(startsAt).getTime()) || new Date(startsAt).getTime() <= now) && (!endsAt || Number.isNaN(new Date(endsAt).getTime()) || new Date(endsAt).getTime() >= now);
  return { enabled: value.enabled !== false, startsAt, endsAt, open };
}

async function assertGradeInputOpen() {
  const window = await getGradeInputWindow();
  if (!window.enabled) throw fail("QUOTA_FEATURE_DISABLED", { message: "目前未開放成績輸入，請等待管理員開放。" });
  if (window.startsAt && new Date(window.startsAt).getTime() > Date.now()) throw fail("QUOTA_FEATURE_DISABLED", { message: `成績輸入將於 ${new Date(window.startsAt).toLocaleString("zh-TW")} 開放。` });
  if (window.endsAt && new Date(window.endsAt).getTime() < Date.now()) throw fail("QUOTA_FEATURE_DISABLED", { message: "本次成績輸入時段已結束，請等待管理員重新開放。" });
}

async function getExamDateInputWindow(): Promise<GradeInputWindow> {
  const setting = (await db.select().from(platformSettings).where(eq(platformSettings.key, "exam_date_input_window")).limit(1))[0];
  const value = (setting?.value ?? {}) as { enabled?: boolean; startsAt?: string | null; endsAt?: string | null };
  const startsAt = value.startsAt || null;
  const endsAt = value.endsAt || null;
  const now = Date.now();
  const open = value.enabled !== false && (!startsAt || Number.isNaN(new Date(startsAt).getTime()) || new Date(startsAt).getTime() <= now) && (!endsAt || Number.isNaN(new Date(endsAt).getTime()) || new Date(endsAt).getTime() >= now);
  return { enabled: value.enabled !== false, startsAt, endsAt, open };
}

async function assertExamDateInputOpen() {
  const window = await getExamDateInputWindow();
  if (!window.enabled) throw fail("QUOTA_FEATURE_DISABLED", { message: "目前未開放段考日期輸入，請等待管理員開放。" });
  if (window.startsAt && new Date(window.startsAt).getTime() > Date.now()) throw fail("QUOTA_FEATURE_DISABLED", { message: `段考日期輸入將於 ${new Date(window.startsAt).toLocaleString("zh-TW")} 開放。` });
  if (window.endsAt && new Date(window.endsAt).getTime() < Date.now()) throw fail("QUOTA_FEATURE_DISABLED", { message: "本次段考日期輸入時段已結束，請等待管理員重新開放。" });
}

function buildNoviAdvice(input: {
  displayName: string;
  minutes: number;
  goal: number;
  streak: number;
  weakest: SubjectStat | null;
  dueWrong: number;
  upcoming: { name: string; days: number } | null;
  stats: SubjectStat[];
}) {
  const parts: string[] = [];
  parts.push(`今天累積學習 ${input.minutes} / ${input.goal} 分鐘`);
  if (input.streak > 1) parts.push(`連續學習紀錄：${input.streak} 天`);
  const rising = input.stats.find((s) => s.trend === "up");
  if (rising) parts.push(`${rising.subject}近期平均：${Math.round(rising.first)} → ${Math.round(rising.latest)} 分`);
  if (input.weakest && input.stats.length) parts.push(`${input.weakest.subject}平均 ${input.weakest.average} 分，是目前最需要補強的科目。`);
  if (input.dueWrong > 0) parts.push(`待複習錯題：${input.dueWrong} 題`);
  if (input.upcoming) parts.push(`距離「${input.upcoming.name}」還有 ${input.upcoming.days} 天。`);
  if (parts.length === 1) parts.push("目前沒有其他待處理項目。");
  return parts.join("　");
}
