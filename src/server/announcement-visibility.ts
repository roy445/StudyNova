/**
 * 公告可見性（純函式，可單元測試）。
 *
 * Wei 規則：公告是給登入使用者的；訪客頁只顯示管理員特別勾選
 * showHome=true 的公告。因此：
 * - 訪客（未登入）：只看得到 showHome=true 且 audience=all 的已發布公告。
 * - 登入使用者：看得到全部已發布、且符合 audience 的公告
 *   （pro 只給 Pro、users 只給名單內、group 只給群組成員；管理員全看）。
 * - 草稿／排程未到／已過期／已封存：一律看不到（管理員走後台 API）。
 *
 * 公開 GET /announcements 的 SQL 條件必須與這裡的判斷一致：
 * 已發布 + 開始時間已到 + 未過期；首頁（?home=true）再多一個 showHome。
 * showHome 為 undefined 時視為顯示：fallback 查詢不一定帶此欄位，舊資料不應因此消失。
 */
export type AnnouncementVisibilityRow = {
  status: string;
  showHome?: boolean | null;
  audience?: string | null;
  audienceIds?: string[] | null;
  startsAt: Date | string;
  endsAt?: Date | string | null;
};

export type AnnouncementViewer = {
  userId: string;
  isPro?: boolean;
  role?: string;
  groupIds?: string[];
} | null;

export function isAnnouncementLive(row: AnnouncementVisibilityRow, now = new Date()): boolean {
  if (row.status !== "published") return false;
  const startsAt = new Date(row.startsAt).getTime();
  if (Number.isNaN(startsAt) || startsAt > now.getTime()) return false;
  if (row.endsAt) {
    const endsAt = new Date(row.endsAt).getTime();
    if (!Number.isNaN(endsAt) && endsAt < now.getTime()) return false;
  }
  return true;
}

export function isHomeAnnouncement(row: AnnouncementVisibilityRow, now = new Date()): boolean {
  if (row.showHome === false) return false;
  return isAnnouncementLive(row, now);
}

function isAdminViewer(viewer: AnnouncementViewer): boolean {
  return viewer?.role === "admin" || viewer?.role === "owner";
}

/** audience 是否包含這位觀看者（訪客只算 audience=all）。 */
export function announcementAudienceMatches(row: AnnouncementVisibilityRow, viewer: AnnouncementViewer): boolean {
  const audience = (row.audience ?? "all").trim().toLowerCase() || "all";
  if (audience === "all") return true;
  if (!viewer) return false;
  if (isAdminViewer(viewer)) return true;
  if (audience === "pro") return Boolean(viewer.isPro);
  if (audience === "users") return (row.audienceIds ?? []).includes(viewer.userId);
  if (audience === "group") {
    const groups = new Set(viewer.groupIds ?? []);
    return (row.audienceIds ?? []).some((id) => groups.has(id));
  }
  if (audience === "admin") return false;
  // 未知 audience 值不外放，避免後台打錯字就變成全公開。
  return false;
}

/**
 * 這位觀看者能不能看這則公告（列表與詳細頁共用同一套規則）。
 * homeOnly=true 時套訪客頁規則（showHome + audience=all），
 * 即使已登入也一樣，因為那是公開首頁的內容。
 */
export function canViewAnnouncement(
  row: AnnouncementVisibilityRow,
  viewer: AnnouncementViewer,
  now = new Date(),
  options: { homeOnly?: boolean } = {},
): boolean {
  if (!isAnnouncementLive(row, now)) return false;
  if (options.homeOnly || !viewer) {
    if (row.showHome === false) return false;
    return announcementAudienceMatches(row, null);
  }
  return announcementAudienceMatches(row, viewer);
}

export function filterAnnouncementsForViewer<T extends AnnouncementVisibilityRow>(
  rows: T[],
  viewer: AnnouncementViewer,
  now = new Date(),
  options: { homeOnly?: boolean } = {},
): T[] {
  return rows.filter((row) => canViewAnnouncement(row, viewer, now, options));
}

/**
 * 公開 API 只回學生端需要的欄位，不外洩 audienceIds（使用者 UUID 名單）、
 * createdBy、notify/push/email 等內部欄位。
 */
/** List variant: clients only render a <=140-char excerpt, so shipping the
 * full body (often KBs x20) wastes origin transfer. ?summary=1 opts in;
 * detail/admin keep the full body. 600 chars leaves headroom for the
 * excerpt stripper (markdown links/URLs) to reach the same 140 chars. */
export function publicAnnouncementSummary<T extends Record<string, unknown>>(row: T) {
  const full = publicAnnouncement(row);
  return { ...full, body: typeof full.body === "string" ? full.body.slice(0, 600) : full.body };
}

export function publicAnnouncement<T extends Record<string, unknown>>(row: T) {
  return {
    id: row.id,
    title: row.title,
    body: row.body,
    link: row.link,
    category: row.category,
    announcementType: row.announcementType,
    importance: row.importance,
    tags: row.tags,
    image: row.image,
    pinned: row.pinned,
    ctaLabel: row.ctaLabel,
    ctaUrl: row.ctaUrl,
    startsAt: row.startsAt,
    endsAt: row.endsAt,
  };
}
