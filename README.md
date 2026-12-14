# StudyNova 高中英文題庫

專為高中生打造的英文題庫與刷題練習：段考題庫、學測歷屆、模擬考、聽力練習與單字總匯，每天刷一點，英文慢慢變好。

正式網站：https://study-nova-psi.vercel.app

> 本文件最後更新：2026-12-15。功能以正式網站實際開放的為準；未開放或隱藏的功能不在此宣稱。

---

## 功能

### 題庫大雜燴

- **段考試卷**：依年級 → 學期 → 一段／二段／三段分類，標題格式「{年級} {上/下}學期 第{N}次段考」。
- **學測歷屆**：111–115 學年度英文試卷，放在題庫大雜燴內，依年度分類（不分年級）。學測不顯示級距。
- **模擬考**：依學年度＋主辦單位分類（全國模擬考、北北基、新竹區、臺中區等）；級距與五標只用該卷自己的統計資料，僅適用於模擬考。
- **聽力練習**：獨立專區，範例卷含圖片選項與音檔。

### 考試模式

- 段考、學測、聽力開始前都先顯示**注意事項**，確認後才開始計時。
- 時間：段考 60 分鐘、學測英文 100 分鐘、聽力固定 50 分鐘；時間到自動交卷。
- 考試期間隱藏上方／下方導覽列與 AI 助理，確保公平；交卷後才可詢問 AI。
- 題號狀態顏色：目前作答（黃）、已作答（綠）、跳過（橘）、聽力已鎖定（紫）、未作答（白），附圖示與圖例。
- 聽力音檔自動播放，不能暫停、拖動或快轉，進度條僅供顯示；全部題目作答完畢才能送出試卷。
- 提早結束測驗時顯示「你這次的作答將不會被記錄」。
- 中譯英以意思評分（0.5 分為單位）；作文不自動計分，提供評分規準供自我檢視。

### 作答完畢分析

- 成績、逐題檢討、題型正確率與弱點分析、學習報表（可匯出圖片／PDF／Markdown／TXT）。
- 解析標明來源：官方詳解優先；沒有官方詳解時可由 AI 生成並標示「AI生成」，生成後保存供之後的學生查看。
- 附本次作答評語。

### 單字總匯

- 單元選擇卡片（名稱＋字數、滑動桿），單卡／條列兩種檢視，朗讀，鎖定單字。
- PDF 匯出：欄位含項次、英文單字（詞性、音標）、中文意思、相關片語、例句（英文＋中文）、補充／小提點；沒有資料的欄位自動隱藏，不編造內容。
- 網站其他匯出（分析、錯題、學習報表等）皆為中文欄位名稱。

### Nova 點數、簽到、排行榜、寶箱

- 做題庫獲得 Nova：每 2 題 +1，高分另有獎勵；重做遞減，每日有上限。右上角即時顯示餘額。
- 分享邀請：好友註冊與完成第一份試卷，邀請者可獲得 Nova 獎勵。
- 每日簽到：月曆樣式、簽到印章，連續天數越長給越多，整月不中斷另有額外獎勵；導覽列有簽到入口。
- 排行榜：每月依高一／高二／高三分別累計排名（不同年級程度不同，分開才公平），前三名大頭像頒獎台，每月結算頒發專屬頭像框。
- 終身寶箱：累計點數達門檻開啟，內容事先可見，含寶箱專屬頭像、頭像框、稱號與名稱樣式，不與商店可購買商品重複。
- 商店：頭像（上傳）、頭像框、稱號、名稱樣式以 Nova 兌換；只有高價頭像框有動畫。

### Novi AI 助理

- 右下角漂浮 Novi，點開直接在原頁對話；可詢問目前頁面內容（需使用者同意）。
- 生成圖片直接顯示，點按可分享／下載；單字、片語、文法、易混淆分區呈現（WordBank、Phrase Vault、Grammar Lab、易混淆提醒）。
- 只要求圖片時只給圖片加一句話，不附冗長重複文字。

### 公告、帳號與其他

- 公告：貼紙泡泡風格，首頁輪播＋登入後跑馬燈，重要公告標示，詳細頁可點連結與複製。
- 註冊需 Email 驗證碼；忘記密碼寄送重設連結與 6 位數代碼（可在已安裝的 App 內完成）。
- 可安裝為手機主畫面 App（PWA）；換新 LOGO 後，舊版安裝會跳窗提示重新安裝，附可複製連結。
- 常見問題、問題回報（附錯誤代碼）、隱私權政策與使用條款。

### 管理後台

- 工作台、題庫與單字、會員與客服、AI 用量、獎勵與分享、系統等分組。
- 題庫分析：單份試卷的作答次數、平均／中位數／標準差、平均作答時間、圖表、逐題正確率與選項分布、每位學生逐題紀錄，可匯出多種格式與列印。
- 寄件專區（Email 與站內通知）、簽到情形總覽、公告管理、優惠碼、錯誤紀錄、Cron／Queue 狀態。
- 長期未登入與註冊未完成的使用者由管理員手動處理，不自動寄提醒、不自動刪除。

---

## 技術架構

- **前端**：TypeScript、React 19、Next.js 16（App Router）、Tailwind CSS 4；手機（390px）與桌面皆完整支援。
- **後端**：Next.js Route Handlers、自製 REST Router、zod 驗證、Server-side Auth／授權。
- **資料庫**：PostgreSQL（Neon）＋ Drizzle ORM；migration 在 `drizzle/`，依編號順序執行，皆可重跑。
- **檔案**：Vercel Blob（私有儲存、短效簽名連結直連播放／下載）；未設定時使用資料庫物件儲存。
- **AI**：多供應商備援，公開文件與介面只使用通用 AI 說法，不公開模型或供應商名稱；AI 生成內容一律標示。
- **部署**：Vercel（push 到 `main` 自動部署）；亦可 Docker 自架。
- **用量保護**：系統字型（不下載大型中文字型）、公開內容 CDN 快取、圖片最佳化尺寸、輪詢節流、依身分（訪客／一般／Pro／管理員）分級流量限制。

### 專案結構

```
src/
  app/            # 頁面（App Router）：學生端、admin 後台、api、公告、登入註冊
  components/     # UI 元件、品牌（SN LOGO、Novi）、AppShell、浮動導覽列
  server/         # auth、AI、storage、queue、mailing、ranking、seed、router
  db/             # Drizzle schema 與連線
drizzle/          # SQL migration（依編號順序在 Neon 執行）
tests/            # Vitest 測試
public/           # 靜態資產（品牌圖、題目圖片放根目錄）
docs/             # 錯誤代碼、部署與維運文件
```

---

## 本地開發

需求：Node.js 22+、PostgreSQL 14+（或 Neon）。

```bash
git clone https://github.com/roy445/StudyNova.git && cd StudyNova
pnpm install
cp .env.example .env    # 至少填 DATABASE_URL 與 SESSION_SECRET
pnpm dev                # http://localhost:3000
```

其他指令：

```bash
pnpm lint          # ESLint
pnpm typecheck     # TypeScript
pnpm test          # Vitest
pnpm build         # 生產建置
```

---

## 環境變數

見 `.env.example`（只列名稱，不要把真實金鑰寫進 repo）。重點：

| 變數 | 用途 |
| --- | --- |
| `DATABASE_URL` | PostgreSQL 連線字串（Neon 建議用 pooled 連線） |
| `SESSION_SECRET` | Session 簽名密鑰 |
| `APP_URL` / `NEXT_PUBLIC_APP_URL` | 正式站網址（Email 連結用） |
| `BLOB_READ_WRITE_TOKEN` | Vercel Blob 私有儲存（聽力音檔、大檔案直傳） |
| `CRON_SECRET` | Cron 驗證（放在 header，不要放在網址） |
| `SMTP_HOST` / `SMTP_PORT` / `SMTP_USER` / `SMTP_PASSWORD` / `EMAIL_FROM` | 寄信（註冊驗證、密碼重設、寄件專區） |
| `VAPID_PUBLIC_KEY` / `VAPID_PRIVATE_KEY` / `VAPID_SUBJECT` | Web Push |
| AI 供應商金鑰 | 見 `.env.example` 的 AI 區段；未設定時 AI 功能停用、其餘功能正常 |
| `REDIS_URL`（選用） | 未設定時使用 PostgreSQL 佇列 |

---

## 資料庫與 SQL

- 新環境：依 `drizzle/` 編號由小到大在 PostgreSQL 執行；檔案皆設計為可重跑（re-run-safe）。
- 大型試卷 SQL 可能超過貼上長度限制，請分段依序執行，不要一次貼整份。
- 注意：`users` 資料表的主鍵欄位是 `id`，外鍵應寫 `REFERENCES users(id)`。
- 題目圖片放在 GitHub `public/` 根目錄（不要改檔名、不要加子資料夾）；聽力音檔上傳到 Vercel Blob 私有儲存後，再以 SQL 更新 `listening_sets.audio_url`。
- Seed 由 `src/server/seed.ts` 控制，不會覆蓋或刪除學生資料。

## Cron 排程

外部排程（例如 cron-job.org）以 `POST /api/v1/system/cron?task=<task>&uid=<unique>` 呼叫，header 帶 `x-cron-secret`，時區 Asia/Taipei。主要任務：

| 任務 | 時間 |
| --- | --- |
| `queue_drain`（`GET /api/cron/queue-drain`） | 每分鐘（必要，佇列靠它執行） |
| `monthly_leaderboard_settlement` | 每月 1 日 00:05（每年級前 3 名專屬頭像框） |
| `active_pro_monthly` | 每月 1 日 03:20 |
| `study_reminder` | 每日 20:00（只排入佇列，由 queue_drain 執行） |
| `session_cleanup` | 每日 03:00 |
| 年級升級（grade promotion） | 每年 9 月 1 日 03:00 |

舊的每週排行榜結算已停用，不要再新增該排程。

## 部署（Vercel）

1. Import repo，設定上述環境變數。
2. Push 到 `main` 自動部署；部署完成後實測桌面與 390px 手機版。
3. 在 Neon 依序執行尚未跑過的 `drizzle/` SQL。
4. 設定 Cron 排程（見上表），secret 只放在 header。

## 安全

- 密碼雜湊、登入失敗鎖定、Email 驗證註冊、檔案類型 magic-byte 檢查。
- HttpOnly Session Cookie、CSRF Origin 檢查、CSP Report-Only。
- 私有檔案以短效簽名連結存取；考試期間隱藏 AI 助理確保公平。
- 錯誤皆有代碼 `SN-<類別>-<編號>`，可在站內常見問題查詢並回報。

## 文件

| 文件 | 內容 |
| --- | --- |
| [`docs/ERROR_CODES.md`](./docs/ERROR_CODES.md) | 錯誤代碼說明 |
| [`docs/DEPLOYMENT_CONFIG.md`](./docs/DEPLOYMENT_CONFIG.md) | 部署設定 |
| [`docs/OPS_SETUP.md`](./docs/OPS_SETUP.md) | 維運設定 |
| `/faq`、`/support` | 站內常見問題與問題回報 |
| `/privacy`、`/terms` | 隱私權政策與使用條款 |

---

© StudyNova 高中英文題庫
