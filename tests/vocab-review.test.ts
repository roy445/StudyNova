import { describe, expect, it } from "vitest";
import { blankWordInSentence, buildClozeQuestion, buildClozeQuestions, examDurationSec, formatExamCountdown, mistakeItemIds, pickDistractors, remainingSeconds, ratingForVocabAnswer, scoreExam, sortVocabItemsByDue, type VocabReviewProgress } from "@/lib/vocab-review";
import { initialReviewState, scheduleReview } from "@/server/review-scheduler";

function progressEntry(dueAt: string | null, lastRating = ""): VocabReviewProgress {
  return { dueAt, state: "review", reps: 1, lapses: 0, lastRating, lastReviewedAt: "2026-12-05T00:00:00.000Z" };
}

describe("ratingForVocabAnswer", () => {
  it("maps correct to good and wrong to again", () => {
    expect(ratingForVocabAnswer(true)).toBe("good");
    expect(ratingForVocabAnswer(false)).toBe("again");
  });

  it("lets an explicit self-rating win over the correct flag", () => {
    expect(ratingForVocabAnswer(true, "easy")).toBe("easy");
    expect(ratingForVocabAnswer(false, "hard")).toBe("hard");
    expect(ratingForVocabAnswer(true, null)).toBe("good");
  });
});

describe("sortVocabItemsByDue", () => {
  const now = new Date("2026-12-06T12:00:00.000Z");
  const items = [{ id: "a" }, { id: "b" }, { id: "c" }, { id: "d" }, { id: "e" }];

  it("orders overdue first, then never-reviewed, then not-yet-due by due date", () => {
    const progress: Record<string, VocabReviewProgress> = {
      a: progressEntry("2026-12-07T12:00:00.000Z"), // due tomorrow
      b: progressEntry("2026-12-06T10:00:00.000Z"), // overdue by 2h
      d: progressEntry("2026-12-06T18:00:00.000Z"), // due later today
    };
    // c and e were never reviewed -> due now, after the overdue item, before future ones
    expect(sortVocabItemsByDue(items, progress, now).map((item) => item.id)).toEqual(["b", "c", "e", "d", "a"]);
  });

  it("treats a null or unparseable due date as due now and keeps ties stable", () => {
    const progress: Record<string, VocabReviewProgress> = {
      a: progressEntry(null),
      b: progressEntry("not-a-date"),
    };
    expect(sortVocabItemsByDue(items, progress, now).map((item) => item.id)).toEqual(["a", "b", "c", "d", "e"]);
  });

  it("keeps the original order when nothing has been reviewed", () => {
    expect(sortVocabItemsByDue(items, {}, now).map((item) => item.id)).toEqual(["a", "b", "c", "d", "e"]);
  });
});

describe("FSRS due dates (the single scheduler wordProgress now mirrors)", () => {
  it("schedules again sooner than good, and good sooner than easy, for a new card", () => {
    const now = new Date("2026-12-06T12:00:00.000Z");
    const again = scheduleReview(initialReviewState(now), "again", now);
    const good = scheduleReview(initialReviewState(now), "good", now);
    const easy = scheduleReview(initialReviewState(now), "easy", now);
    expect(again.dueAt.getTime()).toBeGreaterThan(now.getTime());
    expect(again.dueAt.getTime()).toBeLessThan(good.dueAt.getTime());
    expect(good.dueAt.getTime()).toBeLessThan(easy.dueAt.getTime());
  });

  it("a wrong answer on a graduated card sends it to relearning with a sooner due date", () => {
    const now = new Date("2026-12-06T12:00:00.000Z");
    const reviewed = scheduleReview(initialReviewState(now), "easy", now);
    expect(reviewed.state).toBe("review");
    const lapsed = scheduleReview(reviewed, "again", now);
    expect(lapsed.state).toBe("relearning");
    expect(lapsed.dueAt.getTime()).toBeLessThan(reviewed.dueAt.getTime());
  });
});

describe("blankWordInSentence", () => {
  it("blanks the first whole-word occurrence, case-insensitively", () => {
    expect(blankWordInSentence("She felt a sense of accomplish when she finished.", "accomplish")).toBe(
      "She felt a sense of ＿＿＿＿ when she finished.",
    );
  });

  it("does not blank a word that only appears inside another word", () => {
    expect(blankWordInSentence("The accomplishment was huge.", "accomplish")).toBeNull();
  });

  it("returns null when the sentence is empty or lacks the word", () => {
    expect(blankWordInSentence("", "brave")).toBeNull();
    expect(blankWordInSentence("A brave new world.", "courage")).toBeNull();
    expect(blankWordInSentence("A brave new world.", "")).toBeNull();
  });
});

describe("pickDistractors", () => {
  it("excludes the correct option, dedupes case-insensitively, and caps the count", () => {
    expect(pickDistractors("brave", ["Brave", "brave ", "bold", "BOLD", "fearless", "timid"], 3)).toEqual([
      "bold",
      "fearless",
      "timid",
    ]);
  });
});

describe("buildClozeQuestion", () => {
  // Deterministic rng so the option order is stable in tests.
  const rng = () => 0.999;
  const pool = [
    { id: "1", word: "brave", meaning: "勇敢的", example: "A brave firefighter saved the cat.", exampleZh: "勇敢的消防員救了貓。", partOfSpeech: "adj." },
    { id: "2", word: "bold", meaning: "大膽的", example: "She made a bold decision.", partOfSpeech: "adj." },
    { id: "3", word: "fearless", meaning: "無畏的", example: "The fearless climber reached the top.", partOfSpeech: "adj." },
    { id: "4", word: "timid", meaning: "膽小的", example: "The timid mouse hid in the corner.", partOfSpeech: "adj." },
    { id: "5", word: "courage", meaning: "勇氣", example: "It takes courage to speak up.", partOfSpeech: "n." },
  ];

  it("blanks the word, offers 4 distinct options, and points at the answer", () => {
    const question = buildClozeQuestion(pool[0], pool, "word", rng);
    expect(question).not.toBeNull();
    expect(question!.sentence).toBe("A ＿＿＿＿ firefighter saved the cat.");
    expect(question!.sentenceZh).toBe("勇敢的消防員救了貓。");
    expect(question!.options).toHaveLength(4);
    expect(new Set(question!.options.map((option) => option.toLowerCase())).size).toBe(4);
    expect(question!.options[question!.answerIndex]).toBe("brave");
    expect(question!.answer).toBe("brave");
  });

  it("prefers same-part-of-speech distractors and falls back to the rest of the set", () => {
    const question = buildClozeQuestion(pool[4], pool, "word", rng);
    expect(question).not.toBeNull();
    // courage is the only noun, so distractors come from the adjectives.
    expect(question!.options).toContain("courage");
    expect(question!.options).toHaveLength(4);
  });

  it("builds meaning-kind questions from other words' meanings", () => {
    const question = buildClozeQuestion(pool[0], pool, "meaning", rng);
    expect(question).not.toBeNull();
    expect(question!.answer).toBe("勇敢的");
    expect(question!.options).toContain("大膽的");
    expect(question!.options).toHaveLength(4);
  });

  it("uses confusions first when the item carries them", () => {
    const tricky = { ...pool[0], confusions: ["grave", "crave"] };
    const question = buildClozeQuestion(tricky, pool, "word", rng);
    expect(question).not.toBeNull();
    expect(question!.options).toContain("grave");
    expect(question!.options).toContain("crave");
  });

  it("returns null when the example does not contain the word", () => {
    const noExample = { id: "9", word: "silent", meaning: "安靜的", example: "The room was very quiet.", partOfSpeech: "adj." };
    expect(buildClozeQuestion(noExample, pool, "word", rng)).toBeNull();
  });

  it("returns null when the pool cannot supply 3 distinct distractors", () => {
    const tiny = [pool[0], pool[1]];
    expect(buildClozeQuestion(pool[0], tiny, "word", rng)).toBeNull();
  });
});

describe("buildClozeQuestions", () => {
  it("alternates word/meaning kinds and skips unbuildable items", () => {
    const items = [
      { id: "1", word: "brave", meaning: "勇敢的", example: "A brave firefighter saved the cat.", partOfSpeech: "adj." },
      { id: "2", word: "bold", meaning: "大膽的", example: "She made a bold decision.", partOfSpeech: "adj." },
      { id: "3", word: "quiet", meaning: "安靜的", example: "", partOfSpeech: "adj." },
      { id: "4", word: "timid", meaning: "膽小的", example: "The timid mouse hid in the corner.", partOfSpeech: "adj." },
      { id: "5", word: "courage", meaning: "勇氣", example: "It takes courage to speak up.", partOfSpeech: "n." },
    ];
    const questions = buildClozeQuestions(items, items, () => 0.999);
    // item 3 has no example, so it is skipped; the rest alternate kinds.
    expect(questions.map((question) => question.itemId)).toEqual(["1", "2", "4", "5"]);
    expect(questions.map((question) => question.kind)).toEqual(["word", "meaning", "word", "meaning"]);
    for (const question of questions) {
      expect(question.options).toHaveLength(4);
      expect(new Set(question.options.map((option) => option.toLowerCase())).size).toBe(4);
    }
  });
});

describe("mistakeItemIds", () => {
  it("collects lastRating again, lapsed items, and the session wrong list", () => {
    const progress: Record<string, VocabReviewProgress> = {
      a: progressEntry("2026-12-06T12:00:00.000Z", "again"),
      b: { ...progressEntry("2026-12-06T12:00:00.000Z", "good"), lapses: 2 },
      c: progressEntry("2026-12-06T12:00:00.000Z", "good"),
    };
    expect(mistakeItemIds(progress, ["d", "a"]).sort()).toEqual(["a", "b", "d"]);
  });

  it("returns only the session list when progress has not loaded", () => {
    expect(mistakeItemIds({}, ["x"])).toEqual(["x"]);
    expect(mistakeItemIds({})).toEqual([]);
  });
});

describe("mock-exam helpers", () => {
  it("gives 30 seconds per question with a 60 second floor", () => {
    expect(examDurationSec(10)).toBe(300);
    expect(examDurationSec(20)).toBe(600);
    expect(examDurationSec(1)).toBe(60);
  });

  it("formats the countdown as MM:SS and clamps at zero", () => {
    expect(formatExamCountdown(300)).toBe("05:00");
    expect(formatExamCountdown(59)).toBe("00:59");
    expect(formatExamCountdown(-5)).toBe("00:00");
  });

  it("counts down whole seconds from a deadline and never goes negative", () => {
    expect(remainingSeconds(170000, 100000)).toBe(70);
    expect(remainingSeconds(100500, 100000)).toBe(1);
    expect(remainingSeconds(90000, 100000)).toBe(0);
  });

  it("scores on the same 0-100 scale as quiz submit, clamped to the total", () => {
    expect(scoreExam(8, 10)).toEqual({ correct: 8, total: 10, score: 80 });
    expect(scoreExam(1, 3)).toEqual({ correct: 1, total: 3, score: 33.3 });
    expect(scoreExam(12, 10)).toEqual({ correct: 10, total: 10, score: 100 });
    expect(scoreExam(0, 0)).toEqual({ correct: 0, total: 0, score: 0 });
  });
});
