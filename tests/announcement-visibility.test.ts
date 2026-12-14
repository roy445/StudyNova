import { describe, expect, it } from "vitest";
import { isAnnouncementLive, isHomeAnnouncement, publicAnnouncement, publicAnnouncementSummary } from "@/server/announcement-visibility";

const NOW = new Date("2026-12-06T12:00:00+08:00");
const base = {
  status: "published",
  showHome: true,
  startsAt: new Date("2026-12-06T09:00:00+08:00"),
  endsAt: null as Date | null,
};

describe("isAnnouncementLive", () => {
  it("published + in schedule is live", () => {
    expect(isAnnouncementLive(base, NOW)).toBe(true);
  });

  it("draft / scheduled / archived are not live", () => {
    expect(isAnnouncementLive({ ...base, status: "draft" }, NOW)).toBe(false);
    expect(isAnnouncementLive({ ...base, status: "scheduled" }, NOW)).toBe(false);
    expect(isAnnouncementLive({ ...base, status: "archived" }, NOW)).toBe(false);
  });

  it("future startsAt is not live; expired endsAt is not live", () => {
    expect(isAnnouncementLive({ ...base, startsAt: new Date("2026-12-07T00:00:00+08:00") }, NOW)).toBe(false);
    expect(isAnnouncementLive({ ...base, endsAt: new Date("2026-12-06T11:00:00+08:00") }, NOW)).toBe(false);
    expect(isAnnouncementLive({ ...base, endsAt: new Date("2026-12-07T00:00:00+08:00") }, NOW)).toBe(true);
  });
});

describe("isHomeAnnouncement", () => {
  it("showHome off is excluded from the homepage even when live", () => {
    expect(isHomeAnnouncement({ ...base, showHome: false }, NOW)).toBe(false);
    expect(isHomeAnnouncement(base, NOW)).toBe(true);
  });

  it("showHome missing (old fallback rows) fails open instead of hiding the announcement", () => {
    const { showHome: _ignored, ...row } = base;
    expect(isHomeAnnouncement(row, NOW)).toBe(true);
  });

  it("draft or expired is excluded from the homepage even with showHome on", () => {
    expect(isHomeAnnouncement({ ...base, status: "draft" }, NOW)).toBe(false);
    expect(isHomeAnnouncement({ ...base, endsAt: new Date("2026-12-06T11:00:00+08:00") }, NOW)).toBe(false);
  });
});

describe("publicAnnouncementSummary", () => {
  it("truncates list body to 600 chars but keeps other public fields", () => {
    const row = { id: "a1", title: "t", body: "x".repeat(5000), audienceIds: ["secret-user"] };
    const summary = publicAnnouncementSummary(row);
    expect(summary.body).toHaveLength(600);
    expect(summary.title).toBe("t");
    expect(summary).not.toHaveProperty("audienceIds");
    expect(publicAnnouncement(row).body).toHaveLength(5000);
  });
});
