# TOEIC Chris 單元 — 接線說明

給正在改專區首頁的 batch：這些單元已經以「現有機制」做好，不需要新的後端。

## 已完成的東西（都在這一批次裡）

- `drizzle/0159_toeic_chris_grammar.sql`：10 個文法單元 → `reading_passages`
 （zone=toeic、category=`grammar`、sort_order 13–22，照單元規劃 Units 1–10 的順序：
  13 時態與語態（18 題）→ 14 假設語態（10）→ 15 介係詞（20）→ 16 連接副詞（10）→
  17 代名詞（20）→ 18 分詞與動名詞（20）→ 19 詞性（20）→ 20 易混淆詞（10）→
  21 多益精選單字（20）→ 22 文法綜合模擬考（49），共 197 題 → `reading_questions`。
  題數說明：規劃寫 181＋20＝201 是原始題數；實際匯入 197——模擬考 Q23 因選項重複
  排除、時態語態 3 題因與分詞動名詞重複排除（詳見 0159 檔頭）。單字本實際為 451 字
  （479 詞條含 28 重複），不是規劃估計的約 700 字。單元 11 閱讀測驗未匯入（Wei 未定）。
  每個單元的 passage 內文就是該單元的教學導讀（重點＋例句＋陷阱＋技巧）。
- `drizzle/0160_toeic_chris_vocab.sql`：單字集「多益衝刺單字」（published=true，
  跑完 SQL 就直接出現在單字區），9 個章節單元，451 個單字。
- `src/content/toeic-chris-lessons.ts`：每單元的教學內容（導讀、文法重點、單元單字、
  常見陷阱、應考技巧）＋考試架構參考。題目本身不在此檔，在 0159。
- `src/server/routes/zone-reading-routes.ts`：category enum 加入 `grammar`。
- `src/components/ReadingSection.tsx`：`CATEGORY_LABEL` 加入 `grammar: 文法單元`，
  `CATEGORIES.toeic` 加入 `grammar`。

## 專區首頁要接的地方（最小改動）

1. TOEIC 專區的閱讀分類篩選會自動出現「文法單元」：`ReadingSection` 的分類 chip 是
   從 `CATEGORIES` 長出來的，不需要再改首頁；只要確認分類列在新版首頁裡有出現即可。
2. 若新版首頁有「單元導讀／教材」區塊：`import { chrisToeicLessons, toeicUnitZeroGuide, chrisVocabStudyGuide } from "@/content/toeic-chris-lessons"`，
   用 `lesson.sortOrder` 對應 `reading_passages.sort_order`（13–22）連到該單元的測驗；
   `lesson.number` 是規劃的單元編號（01–10）；`questionCount`、`summary`、`keyVocab` 可直接顯示。
   單元 2（假設語態）的教學內容是規劃 §3 的完整版原文；單元 0 導覽用 `toeicUnitZeroGuide`，
   單字學習法（黃金四步驟）用 `chrisVocabStudyGuide`，放在單元 9 單字區。
3. 單字區不需要改程式：0160 的單字集是 published=true，跑完 SQL 就會列在現有的
   TOEIC 單字區裡（章節＝9 個單元）。
4. 考試架構參考：`toeicExamStructure` 可放在 TOEIC 專區的說明區；注意不要另外做
   分數換算功能（本站只顯示原始答對題數）。

## 跑完 push 後 Wei 要做的事

- 在 Neon 跑 `0159_toeic_chris_grammar.sql` 與 `0160_toeic_chris_vocab.sql`（冪等，可重跑）。
- 不需要再傳圖片或音檔：這批是 Part 5 文字題，沒有音檔。
- 6 份 TOEIC ReadingTest 完整模擬考沒有放進來（見 0159/0160 檔頭與主回報），
  需 Wei 確認來源後再決定用途。
