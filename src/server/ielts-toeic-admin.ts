/**
 * IELTS / TOEIC admin console data (admin-only, /admin/ielts-toeic).
 *
 * All counts come from real DB queries — nothing here is hardcoded, except
 * the two zone vocab set ids (the same ids the zone pages link to).
 * Every section is read inside its own try/catch: if a query fails the
 * section reports an honest error and its counts stay `null`, never 0
 * presented as a measured value.
 *
 * Migration flags (Wei 2026-12-09): reading passages (0157) and VOA quiz
 * questions (0158) were pushed in bc15d293 but may not have been run in
 * Neon yet. A count of 0 — or a missing table — means "not run yet" and is
 * flagged as such on the admin page. These flags are admin-only; the
 * student-facing zone UI only ever shows an honest empty state.
 */
import { and, asc, count, eq, inArray } from "drizzle-orm";
import { db } from "@/db";
import { examVocabularyItems, examVocabularySets, platformSettings } from "@/db/schema";
import {
  DEFAULT_SPEAKING_TICKET_SETTINGS,
  SPEAKING_TICKET_SETTINGS_KEY,
  sanitizeSpeakingTicketSettings,
  type SpeakingTicketSettings,
} from "@/lib/speaking";
import {
  LISTENING_QUESTION_IMAGE_MAP,
  LISTENING_QUESTION_IMAGES_SETTING_KEY,
  normalizeListeningQuestionImages,
  resolveListeningQuestionImage,
} from "@/lib/listening-question-images";
import {
  TOEIC_PART1_IMAGES_SETTING_KEY,
  normalizeToeicPart1Images,
  resolveToeicPart1Image,
  type ToeicPart1ImageOverrides,
} from "@/lib/toeic-part1-images";
import { listeningQuestions, listeningSets, voaStories } from "./listening";
import { listReadingPassages, voaQuizQuestions } from "./reading";

/** Zone vocab set ids — the same ids the IELTS/TOEIC zone pages link to. */
export const IELTS_VOCAB_SET_ID = "84d68574-ed2e-4042-b832-df9c3f2da4e0";
export const TOEIC_VOCAB_SET_ID = "35df5ceb-47cb-4364-ac7b-36820904a490";
export const ZONE_VOCAB_SET_IDS = [IELTS_VOCAB_SET_ID, TOEIC_VOCAB_SET_ID] as const;

type SafeResult<T> = { ok: true; value: T } | { ok: false; error: string };

async function safe<T>(fn: () => Promise<T>): Promise<SafeResult<T>> {
  try {
    return { ok: true, value: await fn() };
  } catch (err) {
    return { ok: false, error: err instanceof Error ? err.message : "讀取失敗" };
  }
}

function isMissingTableError(error: string): boolean {
  return /does not exist/i.test(error);
}

/* ------------------------------------------------------------ settings KV */

async function readSettingValue(key: string): Promise<Record<string, unknown> | null> {
  const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, key)).limit(1))[0];
  return (row?.value as Record<string, unknown> | undefined) ?? null;
}

async function upsertSettingValue(key: string, value: Record<string, unknown>): Promise<void> {
  await db
    .insert(platformSettings)
    .values({ key, value, updatedAt: new Date() })
    .onConflictDoUpdate({ target: platformSettings.key, set: { value, updatedAt: new Date() } });
}

/* ------------------------------------------------------------ overview */

export type ListeningZonePartCount = {
  zone: string;
  part: string;
  sets: number | null;
  questions: number | null;
};

export type ZoneVocabSetSummary = {
  id: string;
  title: string;
  examLabel: string;
  published: boolean;
  enabled: boolean;
  /** null when the set row is missing or its word count could not be read. */
  wordCount: number | null;
  /** True when the set row itself is absent (migration 0150/0151 not run). */
  missing: boolean;
};

export type ReadingPassageSummary = {
  id: string;
  zone: string;
  category: string;
  title: string;
  questionCount: number | null;
};

export type VoaStorySummary = {
  id: string;
  title: string;
  quizQuestionCount: number | null;
};

export type IeltsToeicOverview = {
  listening: { byZonePart: ListeningZonePartCount[]; error?: string };
  vocabulary: { sets: ZoneVocabSetSummary[]; error?: string };
  reading: {
    byZone: Array<{ zone: string; passages: number | null; questions: number | null }>;
    /** false when 0 passages (migration 0157 not run yet); null when unreadable. */
    migration0157Run: boolean | null;
    error?: string;
  };
  voa: {
    stories: number | null;
    quizQuestions: number | null;
    /** false when 0 quiz questions (migration 0158 not run yet); null when unreadable. */
    migration0158Run: boolean | null;
    error?: string;
  };
  speaking: { settings: SpeakingTicketSettings | null; error?: string };
  readingLists: { passages: ReadingPassageSummary[]; error?: string };
  voaLists: { stories: VoaStorySummary[]; error?: string };
};

async function listeningCounts(): Promise<ListeningZonePartCount[]> {
  const setRows = await db
    .select({ zone: listeningSets.zone, part: listeningSets.part, n: count() })
    .from(listeningSets)
    .groupBy(listeningSets.zone, listeningSets.part);
  const questionRows = await db
    .select({ zone: listeningSets.zone, part: listeningSets.part, n: count() })
    .from(listeningQuestions)
    .innerJoin(listeningSets, eq(listeningQuestions.setId, listeningSets.id))
    .groupBy(listeningSets.zone, listeningSets.part);
  const setsByKey = new Map(setRows.map((r) => [`${r.zone}:${r.part}`, Number(r.n)]));
  const questionsByKey = new Map(questionRows.map((r) => [`${r.zone}:${r.part}`, Number(r.n)]));
  const keys = new Set([...setsByKey.keys(), ...questionsByKey.keys()]);
  const rows: ListeningZonePartCount[] = [...keys]
    .map((key) => {
      const [zone, part] = key.split(":");
      return { zone, part, sets: setsByKey.get(key) ?? 0, questions: questionsByKey.get(key) ?? 0 };
    })
    .sort((a, b) => (a.zone === b.zone ? a.part.localeCompare(b.part) : a.zone.localeCompare(b.zone)));
  return rows;
}

async function vocabSummaries(): Promise<ZoneVocabSetSummary[]> {
  const rows = await db
    .select()
    .from(examVocabularySets)
    .where(inArray(examVocabularySets.id, [...ZONE_VOCAB_SET_IDS]));
  const counts = await db
    .select({ setId: examVocabularyItems.setId, n: count() })
    .from(examVocabularyItems)
    .where(inArray(examVocabularyItems.setId, [...ZONE_VOCAB_SET_IDS]))
    .groupBy(examVocabularyItems.setId);
  const byId = new Map(rows.map((r) => [r.id, r]));
  const countById = new Map(counts.map((c) => [c.setId, Number(c.n)]));
  return ZONE_VOCAB_SET_IDS.map((id) => {
    const row = byId.get(id);
    if (!row) {
      return { id, title: "", examLabel: "", published: false, enabled: false, wordCount: null, missing: true };
    }
    return {
      id: row.id,
      title: row.title,
      examLabel: row.examLabel,
      published: row.published,
      enabled: row.enabled,
      wordCount: countById.get(id) ?? 0,
      missing: false,
    };
  });
}

export async function getIeltsToeicOverview(): Promise<IeltsToeicOverview> {
  const [listeningRes, vocabRes, readingRes, voaRes, speakingRes] = await Promise.all([
    safe(listeningCounts),
    safe(vocabSummaries),
    safe(async () => {
      const [ielts, toeic] = await Promise.all([listReadingPassages("ielts"), listReadingPassages("toeic")]);
      return { ielts, toeic };
    }),
    safe(async () => {
      const stories = await db
        .select({ id: voaStories.id, title: voaStories.title })
        .from(voaStories)
        .orderBy(asc(voaStories.sortOrder), asc(voaStories.createdAt));
      const quizCounts = await db
        .select({ storyId: voaQuizQuestions.storyId, n: count() })
        .from(voaQuizQuestions)
        .groupBy(voaQuizQuestions.storyId);
      return { stories, quizCounts: new Map(quizCounts.map((c) => [c.storyId, Number(c.n)])) };
    }),
    safe(async () => {
      const row = (await db.select().from(platformSettings).where(eq(platformSettings.key, SPEAKING_TICKET_SETTINGS_KEY)).limit(1))[0];
      return sanitizeSpeakingTicketSettings(row?.value ?? DEFAULT_SPEAKING_TICKET_SETTINGS);
    }),
  ]);

  const readingByZone =
    readingRes.ok
      ? (["ielts", "toeic"] as const).map((zone) => {
          const passages = readingRes.value[zone];
          return {
            zone,
            passages: passages.length,
            questions: passages.reduce((sum, p) => sum + p.questionCount, 0),
          };
        })
      : (["ielts", "toeic"] as const).map((zone) => ({ zone, passages: null, questions: null }));
  const totalPassages = readingRes.ok
    ? readingRes.value.ielts.length + readingRes.value.toeic.length
    : null;
  const readingMigrationRun: boolean | null = readingRes.ok
    ? (totalPassages ?? 0) > 0
    : isMissingTableError(readingRes.error)
      ? false
      : null;

  const totalQuiz = voaRes.ok ? [...voaRes.value.quizCounts.values()].reduce((a, b) => a + b, 0) : null;
  const voaMigrationRun: boolean | null = voaRes.ok
    ? (totalQuiz ?? 0) > 0
    : isMissingTableError(voaRes.error)
      ? false
      : null;

  return {
    listening: listeningRes.ok
      ? { byZonePart: listeningRes.value }
      : { byZonePart: [], error: listeningRes.error },
    vocabulary: vocabRes.ok ? { sets: vocabRes.value } : { sets: [], error: vocabRes.error },
    reading: {
      byZone: readingByZone,
      migration0157Run: readingMigrationRun,
      ...(readingRes.ok ? {} : { error: readingRes.error }),
    },
    voa: {
      stories: voaRes.ok ? voaRes.value.stories.length : null,
      quizQuestions: totalQuiz,
      migration0158Run: voaMigrationRun,
      ...(voaRes.ok ? {} : { error: voaRes.error }),
    },
    speaking: speakingRes.ok
      ? { settings: speakingRes.value }
      : { settings: null, error: speakingRes.error },
    readingLists: readingRes.ok
      ? {
          passages: [...readingRes.value.ielts, ...readingRes.value.toeic].map((p) => ({
            id: p.id,
            zone: p.zone,
            category: p.category,
            title: p.title,
            questionCount: p.questionCount,
          })),
        }
      : { passages: [], error: readingRes.error },
    voaLists: voaRes.ok
      ? {
          stories: voaRes.value.stories.map((s) => ({
            id: s.id,
            title: s.title,
            quizQuestionCount: voaRes.value.quizCounts.get(s.id) ?? 0,
          })),
        }
      : { stories: [], error: voaRes.error },
  };
}

/* ------------------------------------------------------------ TOEIC Part 1 photos */

export type ToeicPart1ImageRow = {
  sortOrder: number;
  setId: string | null;
  title: string | null;
  imagePath: string;
  isDefault: boolean;
  /** True when the listening set row itself is absent (0149 not run). */
  missingSet: boolean;
};

export async function getToeicPart1Images(): Promise<{ rows: ToeicPart1ImageRow[] }> {
  const stored = normalizeToeicPart1Images(await readSettingValue(TOEIC_PART1_IMAGES_SETTING_KEY));
  const sets = await db
    .select({ id: listeningSets.id, sortOrder: listeningSets.sortOrder, title: listeningSets.title })
    .from(listeningSets)
    .where(and(eq(listeningSets.zone, "toeic"), eq(listeningSets.part, "1")))
    .orderBy(asc(listeningSets.sortOrder));
  const byOrder = new Map(sets.map((s) => [s.sortOrder, s]));
  const rows: ToeicPart1ImageRow[] = [1, 2, 3, 4, 5, 6].map((sortOrder) => {
    const set = byOrder.get(sortOrder);
    return {
      sortOrder,
      setId: set?.id ?? null,
      title: set?.title ?? null,
      imagePath: resolveToeicPart1Image(sortOrder, stored),
      isDefault: !(sortOrder.toString() in stored),
      missingSet: !set,
    };
  });
  return { rows };
}

export async function updateToeicPart1Images(input: unknown): Promise<{ images: ToeicPart1ImageOverrides }> {
  const overrides = normalizeToeicPart1Images(input);
  await upsertSettingValue(TOEIC_PART1_IMAGES_SETTING_KEY, overrides);
  return { images: overrides };
}

/** Public (logged-in) read for the student zone UI: sort_order -> path. */
export async function getPublicToeicPart1Images(): Promise<{ images: Record<string, string> }> {
  const stored = normalizeToeicPart1Images(await readSettingValue(TOEIC_PART1_IMAGES_SETTING_KEY));
  return {
    images: Object.fromEntries([1, 2, 3, 4, 5, 6].map((o) => [String(o), resolveToeicPart1Image(o, stored)])),
  };
}

/* ------------------------------------------------------------ question images */

export type ListeningQuestionImageRow = {
  key: string;
  setId: string;
  qIndex: number;
  label: string;
  zone: string | null;
  part: string | null;
  sortOrder: number | null;
  setTitle: string | null;
  question: string | null;
  imagePath: string;
  isDefault: boolean;
  /** True when the referenced set/question row is absent from the DB. */
  missingInDb: boolean;
};

export async function getListeningQuestionImages(): Promise<{ rows: ListeningQuestionImageRow[] }> {
  const stored = normalizeListeningQuestionImages(await readSettingValue(LISTENING_QUESTION_IMAGES_SETTING_KEY));
  const entries = Object.entries(LISTENING_QUESTION_IMAGE_MAP);
  if (entries.length === 0) return { rows: [] };
  const setIds = [...new Set(entries.map(([, e]) => e.setId))];
  const [sets, questions] = await Promise.all([
    db
      .select({ id: listeningSets.id, zone: listeningSets.zone, part: listeningSets.part, sortOrder: listeningSets.sortOrder, title: listeningSets.title })
      .from(listeningSets)
      .where(inArray(listeningSets.id, setIds)),
    db
      .select({ setId: listeningQuestions.setId, qIndex: listeningQuestions.qIndex, question: listeningQuestions.question })
      .from(listeningQuestions)
      .where(inArray(listeningQuestions.setId, setIds)),
  ]);
  const setById = new Map(sets.map((s) => [s.id, s]));
  const questionByKey = new Map(questions.map((q) => [`${q.setId}:${q.qIndex}`, q.question]));
  const rows: ListeningQuestionImageRow[] = entries.map(([key, entry]) => {
    const set = setById.get(entry.setId);
    const override = stored[key]?.trim();
    const imagePath = set
      ? resolveListeningQuestionImage(set.zone, set.part, set.sortOrder, entry.qIndex, key, stored)
      : (override ?? "");
    return {
      key,
      setId: entry.setId,
      qIndex: entry.qIndex,
      label: entry.label,
      zone: set?.zone ?? null,
      part: set?.part ?? null,
      sortOrder: set?.sortOrder ?? null,
      setTitle: set?.title ?? null,
      question: questionByKey.get(key) ?? null,
      imagePath,
      isDefault: !override,
      missingInDb: !set || !questionByKey.has(key),
    };
  });
  rows.sort((a, b) =>
    (a.zone ?? "").localeCompare(b.zone ?? "") ||
    (a.part ?? "").localeCompare(b.part ?? "") ||
    (a.sortOrder ?? 0) - (b.sortOrder ?? 0) ||
    a.qIndex - b.qIndex,
  );
  return { rows };
}

export async function updateListeningQuestionImages(input: unknown): Promise<{ images: Record<string, string> }> {
  const overrides = normalizeListeningQuestionImages(input);
  await upsertSettingValue(LISTENING_QUESTION_IMAGES_SETTING_KEY, overrides);
  return { images: overrides };
}

/**
 * Public (logged-in) read for the student zone UI: map key
 * `${setId}:${qIndex}` -> resolved image path. Entries whose set row is
 * missing from the DB are skipped unless an admin override exists.
 */
export async function getPublicListeningQuestionImages(): Promise<{ images: Record<string, string> }> {
  const stored = normalizeListeningQuestionImages(await readSettingValue(LISTENING_QUESTION_IMAGES_SETTING_KEY));
  const entries = Object.entries(LISTENING_QUESTION_IMAGE_MAP);
  if (entries.length === 0) return { images: {} };
  const setIds = [...new Set(entries.map(([, e]) => e.setId))];
  const sets = await db
    .select({ id: listeningSets.id, zone: listeningSets.zone, part: listeningSets.part, sortOrder: listeningSets.sortOrder })
    .from(listeningSets)
    .where(inArray(listeningSets.id, setIds));
  const setById = new Map(sets.map((s) => [s.id, s]));
  const images: Record<string, string> = {};
  for (const [key, entry] of entries) {
    const set = setById.get(entry.setId);
    if (set) {
      images[key] = resolveListeningQuestionImage(set.zone, set.part, set.sortOrder, entry.qIndex, key, stored);
    } else if (stored[key]) {
      images[key] = stored[key];
    }
  }
  return { images };
}
