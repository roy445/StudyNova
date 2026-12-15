import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { getArtifactView } from "@/components/ArtifactResult";

const read = (path: string) => readFileSync(path, "utf8");

// Wei 2026-12-15: 「PDF預覽我根本沒鎖權限，結果他一直說被擋住」
describe("PDF preview permission (no lock set = not blocked)", () => {
  it("file route has no hard-coded Pro wall for AI artifacts; owner check still applies", () => {
    const route = read("src/app/api/files/[id]/route.ts");
    expect(route).not.toContain("Nova Pro required");
    expect(route).not.toContain("isProUser");
    expect(route).toContain("ownerOk");
    expect(route).toContain("signedOk");
    expect(route).toContain('"Forbidden"');
  });

  it("free student's own PDF artifact is downloadable/openable", () => {
    const view = getArtifactView({
      artifact: { kind: "pdf", metadata: { mimeType: "application/pdf", filename: "x.pdf" } },
      downloadable: false, // old payload computed from isPro
      openUrl: "/api/files/def",
    });
    expect(view.downloadable).toBe(true);
    expect(view.openUrl).toBe("/api/files/def");
  });

  it("export defaults agree: unset proOnly means not locked", () => {
    expect(read("src/server/routes/export-routes.ts")).toContain("proOnly: value.proOnly === true");
    expect(read("src/server/routes/learning-routes.ts")).toContain("proOnly: false");
    expect(read("src/server/routes/learning-routes.ts")).not.toContain("proOnly: true, allowedKinds");
  });

  it("export preview surfaces the real block reason instead of silently hiding", () => {
    const page = read("src/app/(app)/export/page.tsx");
    expect(page).toContain("預覽被擋下：");
    expect(page).toContain("artifactError");
  });
});
