export const WORKSPACE_STEPS = ["notes", "key_points", "handout", "vocabulary", "quiz", "flashcards", "review"] as const;

export type WorkspaceStep = (typeof WORKSPACE_STEPS)[number];

export function workspacePackagePayload(materialId: string, steps: readonly WorkspaceStep[] = WORKSPACE_STEPS) {
  return { materialId, steps: Array.from(new Set(steps)) };
}

export function workspaceQuizPayload(materialId: string, packageId?: string) {
  return { materialId, source: "learning_workspace", ...(packageId ? { packageId } : {}) };
}

export function packageStatusLabel(status: string) {
  return ({ queued: "等待處理", processing: "整理中", completed: "已完成", partial: "部分完成", failed: "失敗" } as Record<string, string>)[status] ?? status;
}

export function isPackageActive(status: string) {
  return status === "queued" || status === "processing";
}
