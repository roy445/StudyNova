import { describe, expect, it } from "vitest";
import { buildReportLink, formatReportPrefill, resolveReportPageUrl, REPORT_PREFILL_MAX_CHARS } from "@/lib/report";

const DOC = {
  id: "4149cfec-f0d1-4e7f-b7b0-4bebe8e39625",
  title: "翻譯",
  error: "Failed query: select \"id\" from \"english_reading_documents\" where \"id\" = $1",
};

describe("buildReportLink", () => {
  it("builds a /support link carrying title, code, page, origin and details", () => {
    const link = buildReportLink({
      title: `英文閱讀器分析失敗：${DOC.title}`,
      page: "英文閱讀器",
      from: "/english-reader",
      details: [
        `文件：${DOC.title}`,
        `文件編號：${DOC.id}`,
        `失敗原因：${DOC.error}`,
        "發生時間：2026/12/6 上午10:07:33",
      ],
    });
    expect(link.startsWith("/support?")).toBe(true);
    const params = new URLSearchParams(link.slice("/support?".length));
    expect(params.get("topic")).toBe("英文閱讀器分析失敗：翻譯");
    expect(params.get("page")).toBe("英文閱讀器");
    expect(params.get("from")).toBe("/english-reader");
    const details = params.get("details") ?? "";
    expect(details).toContain(DOC.id);
    expect(details).toContain(DOC.error);
    expect(details).toContain("2026/12/6 上午10:07:33");
  });

  it("round-trips through formatReportPrefill with doc id, error and page", () => {
    const link = buildReportLink({
      title: "英文閱讀器問題",
      code: "SN-AI-6003",
      page: "英文閱讀器",
      from: "/english-reader",
      details: [`文件編號：${DOC.id}`, `失敗原因：${DOC.error}`],
    });
    const params = new URLSearchParams(link.slice("/support?".length));
    expect(params.get("code")).toBe("SN-AI-6003");
    const prefill = formatReportPrefill({
      page: params.get("page"),
      from: params.get("from"),
      details: params.get("details"),
    });
    expect(prefill).toContain("英文閱讀器");
    expect(prefill).toContain("/english-reader");
    expect(prefill).toContain(DOC.id);
    expect(prefill).toContain(DOC.error);
    expect(prefill.length).toBeLessThanOrEqual(4000);
  });

  it("empty context leaves the form usable (plain /support, empty prefill)", () => {
    expect(buildReportLink({})).toBe("/support");
    expect(formatReportPrefill({ page: null, from: null, details: null })).toBe("");
    expect(formatReportPrefill({})).toBe("");
  });

  it("truncates a very long error so the prefill stays within limits", () => {
    const longError = `失敗原因：${"x".repeat(5000)}`;
    const link = buildReportLink({ page: "英文閱讀器", details: [longError] });
    const params = new URLSearchParams(link.slice("/support?".length));
    const prefill = formatReportPrefill({ page: params.get("page"), details: params.get("details") });
    expect(prefill.length).toBeLessThanOrEqual(REPORT_PREFILL_MAX_CHARS + 20);
    expect(prefill).toContain("系統自動帶入");
  });
});

describe("resolveReportPageUrl", () => {
  it("accepts plain relative paths", () => {
    expect(resolveReportPageUrl("/english-reader")).toBe("/english-reader");
  });

  it("rejects absolute URLs, protocol-relative and javascript: origins", () => {
    expect(resolveReportPageUrl("https://evil.example/x")).toBeNull();
    expect(resolveReportPageUrl("//evil.example/x")).toBeNull();
    expect(resolveReportPageUrl("javascript:alert(1)")).toBeNull();
    expect(resolveReportPageUrl("")).toBeNull();
    expect(resolveReportPageUrl(null)).toBeNull();
  });
});
