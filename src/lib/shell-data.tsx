"use client";

import { createContext, useContext } from "react";
import type { QueryState } from "./api";
import type { ExamVocabCatalog } from "./exam-vocabulary-review";

/**
 * Shell data, fetched once by AppShell and shared with the page inside it.
 *
 * Before this, AppShell and the dashboard page each called the same
 * endpoints (/dashboard, /exam-prep/available, /exam-vocabulary/catalog)
 * on every entry — three duplicate round-trips on top of the shell's own
 * work. AppShell still owns the fetches (its header needs them); pages
 * read them from here and only fetch for themselves when rendered
 * outside the shell (useApi(null) is a no-op, so the fallback costs
 * nothing when the context is present).
 */

export type DashboardSummary = {
  today: string;
  greeting: string;
  streak: number;
  announcements: Array<{ id: string; title: string; body: string; link: string; pinned: boolean; importance?: string }>;
  novi: { level: number; xp: number } | null;
  /** Header Nova balance (AppShell). */
  nova: number;
  /** Header "最近錯題" badge count (AppShell). */
  dueWrong: number;
};

export type ExamPrepSummary = {
  activities: Array<{ id: string; name: string; closeAt: string | null; effectiveStatus: string; subjects: Array<{ subject: string }> }>;
};

export type ShellData = {
  dashboard: QueryState<DashboardSummary>;
  examPrep: QueryState<ExamPrepSummary>;
  examVocabulary: QueryState<ExamVocabCatalog>;
};

export const ShellDataContext = createContext<ShellData | null>(null);

export function useShellData(): ShellData | null {
  return useContext(ShellDataContext);
}
