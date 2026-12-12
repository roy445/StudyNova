// Shared question-type constants for the timed exam (client + server).
// New types (Wei 2026-12-12): "multiple" (multi-select, exact set),
// "fill" (type the missing word, per-blank points), "translation"
// (AI-judged on meaning, never auto-scored).
//
// FILL BLANK MARKER: the import writes this exact string into the stem
// wherever a blank goes (e.g. "her moment of ＿＿＿＿, a reward for years").
// The paper's own letter hint (e.g. "t___h") is NOT in the stem — it lives
// in metadata.blanks[i].hint and is shown as the input placeholder.
// One marker per blank, in order; the count must match metadata.blanks.
export const FILL_BLANK_MARKER = "＿＿＿＿";

// What the timed-exam questions endpoint sends for a fill-in question:
// the hint to show and the points that blank is worth. The accepted
// answers are NEVER sent to the client.
export type FillBlankClient = { hint: string; points: number };
