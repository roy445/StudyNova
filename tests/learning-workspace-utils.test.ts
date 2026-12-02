import { describe, expect, it } from "vitest";
import { isPackageActive, packageStatusLabel, workspacePackagePayload, workspaceQuizPayload, WORKSPACE_STEPS } from "@/server/learning-workspace-utils";

describe("AI learning workspace contracts", () => {
  it("always sends the selected real material id to the learning package API", () => {
    const materialId = "bbc6cf9a-a63d-42a5-868d-9d185714d908";
    expect(workspacePackagePayload(materialId)).toEqual({ materialId, steps: [...WORKSPACE_STEPS] });
  });

  it("does not create a second upload when opening quiz from a workspace", () => {
    const materialId = "bbc6cf9a-a63d-42a5-868d-9d185714d908";
    expect(workspaceQuizPayload(materialId, "package-id")).toEqual({ materialId, source: "learning_workspace", packageId: "package-id" });
    expect(workspaceQuizPayload(materialId)).toEqual({ materialId, source: "learning_workspace" });
  });

  it("keeps active and terminal package states distinct", () => {
    expect(isPackageActive("queued")).toBe(true);
    expect(isPackageActive("processing")).toBe(true);
    expect(isPackageActive("completed")).toBe(false);
    expect(packageStatusLabel("partial")).toBe("部分完成");
    expect(packageStatusLabel("failed")).toBe("失敗");
  });
});
