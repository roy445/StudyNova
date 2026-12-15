/**
 * 題庫大雜燴的年級分流（Wei 2026-12-12）：進題庫先選年級（高一／高二／高三），
 * 再顯示該年級的練習。年級一律來自各筆資料本身的真實欄位，絕不推測：
 * - 段考專區：hub.grade，否則 formalScope.grade（見 src/lib/level-map.ts hubGrade）。
 * - 段考衝刺：activity.grade（DB 必填整數），且只收高中（educationLevel === "senior"）；
 *   國中活動沒有高中年級可歸，算不分年級。
 * 不分年級的項目放在每一個年級視圖共用的「不分年級」區，並標明不是按年級篩選。
 * 英文專用（Wei 2026-12-12：整個網站都是英文為主，不會有其他科目的題目）：
 * 題庫只開放 Wei 給的英文試卷——段考專區只收 formalScope.subject === "英文" 的 hub
 * （公民與其他科目、以及沒有標示英文的 hub 都不列出）；段考衝刺只收用 Wei 的
 * 英文試卷題庫建成的活動（見 isBuiltFromWeisPaper）。單字已於 2026-12-12 隱藏，
 * 不再是題庫的資料來源。
 */

export type GradeChoice = 1 | 2 | 3;

export const GRADE_CHOICES: readonly GradeChoice[] = [1, 2, 3];

/** ?grade= 只接受 1／2／3，其餘（缺失、非數字、超出範圍）都回 null → 顯示選年級畫面。 */
export function parseGradeParam(value: string | string[] | null | undefined): GradeChoice | null {
  if (typeof value !== "string") return null;
  if (value === "1" || value === "2" || value === "3") return Number(value) as GradeChoice;
  return null;
}

/**
 * /exam-hubs/available 的 ?grade=（Wei 2026-12-13：題庫要能看全部年級）：
 * all → 全部年級；1／2／3 → 該年級；其他（缺失、認不得）→ null，代表看
 * 學生自己的年級（預設：儀表板學習地圖、段考專區列表、學習頁的「我的年級」視圖）。
 */
export type AvailableGrade = GradeChoice | "all";

export function parseAvailableGradeParam(value: string | null | undefined): AvailableGrade | null {
  if (value === "all") return "all";
  if (value === "1" || value === "2" || value === "3") return Number(value) as GradeChoice;
  return null;
}

export type GradeHubLike = {
  grade?: number;
  formalScope?: { subject?: string; grade?: number } | null;
};

/** 段考專區的年級：DB grade 欄位優先，formalScope.grade 備援；都沒有就是不分年級。 */
export function hubGradeValue(hub: GradeHubLike): number | null {
  const g = hub.grade ?? hub.formalScope?.grade;
  return typeof g === "number" && Number.isFinite(g) ? g : null;
}

export function hubMatchesGrade(hub: GradeHubLike, grade: GradeChoice): boolean {
  return hubGradeValue(hub) === grade;
}

/** 這個段考專區是不是公民（formalScope.subject === "公民"）。 */
export function isCivicsHub(hub: { formalScope?: { subject?: string } | null }): boolean {
  return (hub.formalScope?.subject ?? "").trim() === "公民";
}

/**
 * 這個段考專區是不是 Wei 給的英文試卷：formalScope.subject 必須是「英文」。
 * 九份英文試卷（0164–0172）的 formalScope.subject 都是 "英文"；公民與其他
 * 科目、以及沒有標示英文的 hub 都不算 Wei 的英文試卷，不列入題庫。
 * /exam-hubs/available 在伺服器端用同一個規則濾，這裡是題庫頁自己的第二道防線。
 */
export function isWeisPaperHub(hub: { formalScope?: { subject?: string } | null }): boolean {
  return (hub.formalScope?.subject ?? "").trim() === "英文";
}

/**
 * 這個段考專區是不是學測歷屆（Wei 2026-12-13）：formalScope.kind === "gsat"。
 * 學測不分年級（hub.grade = 0），所以不進年級分流的卡片，只在 /gsat 與
 * 題庫首頁的學測入口出現。
 */
export function isGsatHub(hub: { formalScope?: { kind?: string } | null }): boolean {
  return (hub.formalScope?.kind ?? "").trim() === "gsat";
}

/**
 * 模擬考（Wei 2026-12-15）：formalScope.kind === "mock"，grade = 0
 * 不分年級，所以不進年級／學期／段分流，只在題庫首頁的模擬考區
 * 依學年度＋主辦單位列出。SQL 0209–0231 已把 year/organizer 寫進
 * formalScope；沒有這區入口時，跑完 SQL 網站也看不到（本次根因）。
 */
export function isMockHub(hub: { formalScope?: { kind?: string } | null }): boolean {
  return (hub.formalScope?.kind ?? "").trim() === "mock";
}

export type MockHubLike = {
  name: string;
  formalScope?: { kind?: string; year?: number; organizer?: string; code?: string } | null;
};

export type MockGroup<T extends MockHubLike> = { year: number | null; organizer: string; hubs: T[] };

/** 模考依學年度（新到舊）＋主辦單位分組；缺資料誠實標示，不推測。 */
export function groupMockHubs<T extends MockHubLike>(hubs: readonly T[]): MockGroup<T>[] {
  const groups = new Map<string, MockGroup<T>>();
  for (const hub of hubs.filter(isMockHub)) {
    const year = typeof hub.formalScope?.year === "number" ? hub.formalScope.year : null;
    const organizer = (hub.formalScope?.organizer ?? "").trim() || "主辦單位未標示";
    const key = `${year ?? "?"}|${organizer}`;
    const group = groups.get(key) ?? { year, organizer, hubs: [] };
    group.hubs.push(hub);
    groups.set(key, group);
  }
  return [...groups.values()].sort((a, b) =>
    (b.year ?? 0) - (a.year ?? 0) || a.organizer.localeCompare(b.organizer, "zh-TW"));
}

export function mockRegion(hub: MockHubLike): string {
  const text = `${hub.name} ${hub.formalScope?.organizer ?? ""}`;
  for (const region of ["北北基", "新竹區", "臺中區", "台中區", "全國"]) if (text.includes(region)) return region === "台中區" ? "臺中區" : region;
  return (hub.formalScope?.organizer ?? "").trim() || "地區未標示";
}
export function mockSubdivision(hub: MockHubLike): string {
  const text = `${hub.name} ${hub.formalScope?.organizer ?? ""}`;
  const round = text.match(/第[一二三四五六七八九十]+次/);
  if (round) return round[0];
  if (text.includes("聯合複習")) return "聯合複習考試";
  if (text.includes("聯合模擬")) return "聯合模擬考";
  return "模擬考";
}
export type MockYearGroup<T extends MockHubLike> = { year: number | null; regions: { region: string; subdivisions: { label: string; hubs: T[] }[]; hubs: T[] }[]; hubs: T[] };
/** 模考三層分類：學年度 → 地區 → 細分（次別／聯合模擬等）。 */
export function classifyMockHubs<T extends MockHubLike>(hubs: readonly T[]): MockYearGroup<T>[] {
  const years = new Map<string, MockYearGroup<T>>();
  for (const hub of hubs.filter(isMockHub)) {
    const year = typeof hub.formalScope?.year === "number" ? hub.formalScope.year : null;
    const y = years.get(String(year)) ?? { year, regions: [], hubs: [] };
    y.hubs.push(hub);
    const regionName = mockRegion(hub);
    let region = y.regions.find((r) => r.region === regionName);
    if (!region) { region = { region: regionName, subdivisions: [], hubs: [] }; y.regions.push(region); }
    region.hubs.push(hub);
    const label = mockSubdivision(hub);
    let sub = region.subdivisions.find((x) => x.label === label);
    if (!sub) { sub = { label, hubs: [] }; region.subdivisions.push(sub); }
    sub.hubs.push(hub);
    years.set(String(year), y);
  }
  return [...years.values()].sort((a,b)=>(b.year??0)-(a.year??0)).map(y=>({...y,regions:y.regions.sort((a,b)=>a.region.localeCompare(b.region,"zh-TW"))}));
}

export type PaperBankHubLike = {
  questionBankId?: string | null;
};

/** Wei 的英文試卷題庫 id 集合：由題庫頁已經抓到的段考專區 hub 收集而來。 */
export function paperBankIds(hubs: readonly PaperBankHubLike[]): Set<string> {
  const ids = new Set<string>();
  for (const hub of hubs) {
    if (typeof hub.questionBankId === "string" && hub.questionBankId) ids.add(hub.questionBankId);
  }
  return ids;
}

export type PaperBankActivityLike = {
  questionBankId?: string | null;
  subjects: Array<{ questionBankId?: string | null }>;
};

/**
 * 這個段考衝刺活動是不是用 Wei 的英文試卷題庫建成的：活動自己的題庫，
 * 或任一科目的題庫，必須是 Wei 的英文試卷題庫（paperBankIds）之一。
 * 沒有題庫的活動（題目還沒正式建好）不算——它本來就沒有題目可練。
 * 題目來源與段考衝刺建立題目的邏輯一致（見 exam-prep-routes.ts：先用科目題庫，
 * 沒有科目題庫才用活動自己的題庫）。
 */
export function isBuiltFromWeisPaper(activity: PaperBankActivityLike, paperBanks: ReadonlySet<string>): boolean {
  if (paperBanks.size === 0) return false;
  const banks = [activity.questionBankId, ...activity.subjects.map((s) => s.questionBankId)];
  return banks.some((id) => typeof id === "string" && id !== "" && paperBanks.has(id));
}

export type GradeActivityLike = {
  educationLevel: string;
  grade: number;
  subjects: Array<{ subject: string }>;
};

/** 段考衝刺活動是否屬於這個高中年級（只收高中；國中活動不歸任何高中年級）。 */
export function activityMatchesGrade(activity: GradeActivityLike, grade: GradeChoice): boolean {
  return activity.educationLevel === "senior" && activity.grade === grade;
}

/** 活動的科目是否全部都是公民（整筆隱藏的條件）。 */
export function isCivicsOnlyActivity(activity: { subjects: Array<{ subject: string }> }): boolean {
  const subjects = activity.subjects.map((s) => s.subject.trim()).filter(Boolean);
  return subjects.length > 0 && subjects.every((s) => s === "公民");
}

/** 混合活動顯示用的科目：去掉公民科目 chip（活動本身仍顯示）。 */
export function visibleActivitySubjects<T extends { subject: string }>(subjects: readonly T[]): T[] {
  return subjects.filter((s) => s.subject.trim() !== "公民");
}

/* -------------------------------------------- 學期（Wei 2026-12-12） */

/**
 * 學期怎麼來的——先講清楚，因為三種入口的學期資料狀況完全不同：
 * - 段考專區（exam hubs）：目前沒有任何學期資料。exam_hubs 沒有 semester 欄位，
 *   formalScope 也沒有 semester；題庫 questionBanks.semester 欄位存在，但段考專區
 *   建題庫時從不寫入（預設 ""），匯入 SQL 也從不寫。沒有遷移、也沒有在這裡補寫。
 *   提案：學期就寫在 hub 自己的 formalScope.semester（1 或 2，jsonb 不用遷移，
 *   hub 列已經帶著 formalScope 回傳）；匯入時在 hub SQL 補上即可。下面的
 *   hubSemesterValue 已經會讀它，寫入後 hub 會自動落入對應學期的段考專區，不用改頁面。
 *   備選：寫 questionBanks.semester，但要改 /exam-hubs/available 去 join 題庫才讀得到。
 * - 段考衝刺：activity.semester 是真實的自由文字欄位（管理員建立時填，placeholder 是
 *   「上學期」），用 parseSemesterText 正規化成 1／2，認不得的算沒有學期。
 * 沒有學期資料的項目一律進「不分學期」區，兩個學期都能看到並標明，絕不猜學期。
 * （單字集以前也放在「不分學期」，但單字已於 2026-12-12 從題庫隱藏，不再是資料來源。）
 */

export type SemesterChoice = 1 | 2;

export const SEMESTER_CHOICES: readonly SemesterChoice[] = [1, 2];

/** ?semester= 只接受 1／2，其餘（缺失、非數字、超出範圍）都回 null → 顯示選學期畫面。 */
export function parseSemesterParam(value: string | string[] | null | undefined): SemesterChoice | null {
  if (typeof value !== "string") return null;
  if (value === "1" || value === "2") return Number(value) as SemesterChoice;
  return null;
}

/** 1 → 上學期，2 → 下學期。 */
export function semesterLabel(semester: SemesterChoice): string {
  return semester === 1 ? "上學期" : "下學期";
}

/**
 * 自由文字學期 → 1／2。認得：上／下學期、第一／第二學期、第 1／2 學期、
 * 113-1／113-2、113 上／下、 bare "1"／"2"。其他（空白、認不得的寫法）回 null。
 */
export function parseSemesterText(value: string | null | undefined): SemesterChoice | null {
  const t = (value ?? "").trim();
  if (!t) return null;
  if (t.includes("下")) return 2;
  if (t.includes("上")) return 1;
  if (/第\s*二\s*學期|第\s*2\s*學期/.test(t)) return 2;
  if (/第\s*一\s*學期|第\s*1\s*學期/.test(t)) return 1;
  const tail = t.match(/[-–_ ]?([12])\s*(學期)?$/);
  if (tail) return Number(tail[1]) as SemesterChoice;
  return null;
}

/**
 * 段考專區的學期：formalScope.semester（1／2，數字或文字；見上方提案）。
 * 目前沒有任何 hub 寫這個欄位，所以現況一律回 null → 全部進「不分學期」。
 */
export function hubSemesterValue(hub: { formalScope?: { semester?: number | string } | null }): SemesterChoice | null {
  const raw = hub.formalScope?.semester;
  if (typeof raw === "number") return raw === 1 || raw === 2 ? (raw as SemesterChoice) : null;
  if (typeof raw === "string") return parseSemesterText(raw);
  return null;
}

export function hubMatchesSemester(hub: { formalScope?: { semester?: number | string } | null }, semester: SemesterChoice): boolean {
  return hubSemesterValue(hub) === semester;
}

/** 段考衝刺活動的學期：activity.semester 自由文字正規化後比對。 */
export function activitySemesterValue(activity: { semester?: string | null }): SemesterChoice | null {
  return parseSemesterText(activity.semester ?? null);
}

export function activityMatchesSemester(activity: { semester?: string | null }, semester: SemesterChoice): boolean {
  return activitySemesterValue(activity) === semester;
}

/** 年級比對（含無年級資料者）：有年級就必須相符，沒有年級資料就每個年級都顯示。 */
export function hubGradeMatchesOrUngraded(hub: GradeHubLike, grade: GradeChoice): boolean {
  const g = hubGradeValue(hub);
  return g === null || g === grade;
}

/** 段考衝刺年級比對（含無高中年級者）：有高中年級就必須相符；國中或年級不在 1–3 就每個年級都顯示。 */
export function activityGradeMatchesOrUngraded(activity: GradeActivityLike, grade: GradeChoice): boolean {
  if (activity.educationLevel === "senior" && activity.grade >= 1 && activity.grade <= 3) {
    return activity.grade === grade;
  }
  return true;
}

/* -------------------------------------------- 段（Wei 2026-12-12） */

/**
 * 段考專區再按「段」細分：一段／二段／三段（Wei 2026-12-12：題庫要細分一段二段三段）。
 *
 * 段怎麼來的——只認 hub.examNumber（DB exam_hubs.exam_number 欄位，題庫頁抓到的
 * hub 本來就帶著它；/exam-hubs/available 整列回傳，不用改後端、不用改 SQL、
 * 不用重跑 Neon）：
 * - 名字裡有「第一次」→ 一段，「第二次」→ 二段，「第三次」→ 三段
 *   （例如「第三次期中考」「第三次段考」都算三段）。
 * - 「期末考」→ 三段：期末考就是該學期的第三次段考（0170 匯入註解：答案卷頁
 *   寫「第03次期末考」，第三次考試就是期末考；九份試卷裡 8 份的 examNumber
 *   都是「期末考」，1 份（0166）是「第三次期中考」——九份全是三段）。
 * - 其他寫法（空白、認不得的考試名）→ null：不亂猜，進「未分類」區另列，
 *   絕不默默丟掉或放錯段。
 * 一段／二段目前還沒有試卷（九份全是三段），空段老實顯示「題目準備中」；
 * Wei 之後送一段／二段的試卷，匯入時 examNumber 照實寫，進來就自動歸位。
 */

export type SectionChoice = 1 | 2 | 3;

export const SECTION_CHOICES: readonly SectionChoice[] = [1, 2, 3];

/** 1 → 一段，2 → 二段，3 → 三段。 */
export function sectionLabel(section: SectionChoice): string {
  return section === 1 ? "一段" : section === 2 ? "二段" : "三段";
}

export type SectionHubLike = {
  examNumber?: string | null;
};

/** 段考專區的段：見上方說明；認不得的回 null（未分類）。 */
export function hubSectionValue(hub: SectionHubLike): SectionChoice | null {
  const name = String(hub.examNumber ?? "").trim();
  if (!name) return null;
  if (name.includes("第一次")) return 1;
  if (name.includes("第二次")) return 2;
  if (name.includes("第三次")) return 3;
  if (name === "期末考") return 3;
  return null;
}

export function hubMatchesSection(hub: SectionHubLike, section: SectionChoice): boolean {
  return hubSectionValue(hub) === section;
}
