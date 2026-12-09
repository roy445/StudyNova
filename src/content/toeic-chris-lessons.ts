/**
 * TOEIC Chris 單元教材：依單元規劃（lesson plan 2026-12-09 §2，Units 1–10，Wei 2026-12-09 核准），
 * 單字出自《多益衝刺單字分類整理》。題庫本體在 drizzle/0159（文法單元）與
 * drizzle/0160（單字集）；這個模組只放「教學內容」（單元導讀、文法重點、易錯
 * 陷阱、應考技巧、單元單字），不放題目本身。
 *
 * 資料來源與注意事項（匯入時請一併留意）：
 * - 50 題文法綜合模擬考在原檔案裡沒有附答案，答案是按文法規則解出的；Q45 是
 *   判斷題（would have gone vs was going），已在 flags 註明。
 * - 文法綜合模擬考 Q23 因原檔選項 (C)(D) 重複而排除；時態與語態有 3 題與分詞
 *   與動名詞重複，只保留一份。
 * - 多益精選單字題 Q10：原講義答案為 number，已修正為 fraction（見 0159 檔頭）。
 * - 單字本字數：規劃寫「約 700 字」是匯入前估計；實際逐 List 數過是 479 個詞條（含 28 個跨 List 重複），
 *   不重複 451 字（已逐一比對原文驗證，例如 List 20 有 8 字與 List 17／18 重複、List 24 的 lobby
 *   與 List 7 重複，只保留第一次出現）。匯入 451 字。
 * - 6 份 TOEIC ReadingTest 完整模擬考（掃描檔／備考書）沒有放進題庫：那是整本的
 *   第三方模擬考內容，不是 Wei 自己的題目，需由 Wei 確認來源後再決定用途。
 * - 考試架構（toeicExamStructure）出自 TOEIC考試架構.pdf；分數換算表刻意不收錄，
 *   因為 ETS 不公布換算方式，站內分數一律只顯示原始答對題數。
 *
 * 接線方式（給正在改專區首頁的另一個 batch）：見 docs/toeic-chris-units-integration.md。
 */

export type ChrisToeicLesson = {
  slug: string;
  number: string;
  title: string;
  summary: string;
  details: Array<{ title: string; body: string; example: string }>;
  keyVocab: Array<{ word: string; gloss: string }>;
  commonErrors: string[];
  examTips: string[];
  questionCount: number;
  sourceFile: string;
  sortOrder: number;
  flags: Array<{ n: number; issue: string }>;
};

export const chrisToeicChapter = {
  slug: "toeic-chris",
  title: "多益文法單元（Chris 講義）",
  subtitle: "依 Chris 老師課堂講義整理的 TOEIC Part 5 單句填空單元（單元規劃 Units 1–10）：每單元先讀重點，再做題目。單元 0 認識多益考試與單字學習法見 toeicUnitZeroGuide／chrisVocabStudyGuide。",
  source: "Chris Lin 課堂講義（2021），Google Drive 多益專區",
  questionCount: 197,
  unitCount: 10,
  vocabWordCount: 451,
};

export const chrisToeicLessons: ChrisToeicLesson[] = [
  {
    "slug": "tense-voice",
    "number": "01",
    "title": "時態與語態",
    "summary": "本單元訓練時態與語態的判斷：先找時間標記（recently、yesterday、next week、over the past week），再看主詞是主動還是被動。",
    "details": [
      {
        "body": "recently、ever since、over the past week 等標記，搭配 have/has + 過去分詞；若動作持續進行，用 have/has been + V-ing。",
        "example": "The price of gold has stabilized at $1,300 per ounce over the past week, yet most ﬁnancial experts agree that it is likely to rise due to a lack of investor conﬁdence in the stock market.",
        "title": "現在完成式：沒有明確過去時間點"
      },
      {
        "body": "主詞是動作的承受者時用被動，常見 must be + p.p.、will be + p.p.，by 後面接執行者。",
        "example": "The delegation will depart from the embassy at 9 A.M. and will be accompanied to the airport by the Minister of Sports.",
        "title": "被動語態：be + 過去分詞"
      },
      {
        "body": "條件句與時間副詞子句談未來時，子句用現在式，主句才用未來式。",
        "example": "If the shuttle bus leaves before you get into the station, we can arrange for someone to pick you up.",
        "title": "if / as soon as 子句用現在式表未來"
      },
      {
        "body": "yesterday、when + 過去式等明確過去標記，動詞用過去式，不用完成式。",
        "example": "Businesses on Ellory Avenue closed early yesterday to allow work crews to repave the street.",
        "title": "明確過去時間用過去式"
      }
    ],
    "keyVocab": [
      {
        "gloss": "歸因於",
        "word": "attributed"
      },
      {
        "gloss": "通貨膨脹",
        "word": "inflation"
      },
      {
        "gloss": "贊助的",
        "word": "sponsored"
      },
      {
        "gloss": "研討會",
        "word": "seminar"
      },
      {
        "gloss": "代表團",
        "word": "delegation"
      },
      {
        "gloss": "陪同",
        "word": "accompanied"
      },
      {
        "gloss": "到期；期滿",
        "word": "expire"
      },
      {
        "gloss": "會員資格",
        "word": "membership"
      },
      {
        "gloss": "重新鋪路",
        "word": "repave"
      },
      {
        "gloss": "資金；經費",
        "word": "funding"
      },
      {
        "gloss": "紀錄片",
        "word": "documentary"
      },
      {
        "gloss": "監督的；管理的",
        "word": "supervisory"
      }
    ],
    "commonErrors": [
      "if 子句誤用未來式（條件句的子句要用現在式表未來）。",
      "看到 by 就選被動，忽略主詞其實是主動者。",
      "over the past week、recently 誤配現在式或過去式。",
      "被動語態漏掉 be 動詞，只寫過去分詞。"
    ],
    "examTips": [
      "先圈出時間標記：yesterday 用過去式，next week 用未來式，over the past week 用完成式。",
      "看到 by + 人，先檢查主詞是不是被動作的對象。",
      "if、as soon as、when 子句裡不要用 will。"
    ],
    "questionCount": 18,
    "sourceFile": "07-tense-voice-chris.txt",
    "sortOrder": 13,
    "flags": []
  },
  {
    "slug": "subjunctive",
    "number": "02",
    "title": "假設語態",
    "summary": "本單元專練假設語氣與條件句：三種假設句的時態搭配（第一／第二／第三條件句），以及 Unless、倒裝、were to、混合條件句四個多益常考點。題目與答案出自 Chris《假設語態考題》10 題，解析按單元規劃 §3 全文採用。",
    "details": [
      {
        "title": "三種假設句，一張表記住",
        "body": "第一條件句：有可能發生，if 子句現在式，主要子句 will + 原形動詞。第二條件句：現在不可能／假想，if 子句過去式，主要子句 would + 原形動詞。第三條件句：過去已經不可能，if 子句 had + 過去分詞，主要子句 would have + 過去分詞。",
        "example": "If it rains, we will stay home. / If I had money, I would travel. / If I had studied, I would have passed."
      },
      {
        "title": "Unless = if not",
        "body": "Unless 後面接肯定句，意思等於 if not；主要子句講未來時用 will／won't，不要用 would。",
        "example": "Unless you promise, I won't take you.（= If you don't promise…）"
      },
      {
        "title": "倒裝：if 省略，助動詞提前",
        "body": "if 子句的 had／should／were 可以移到句首，省略 if。第三條件句倒裝用 Had，第二條件句倒裝用 Were，第一條件句倒裝用 Should；Would 不能倒裝。",
        "example": "Had we known…（= If we had known…）"
      },
      {
        "title": "were to + 原形動詞",
        "body": "比第二條件句更正式、更假想的語氣；多益考題裡 were to 是標準答案，was 在口語可以，但在考題裡不如 were to 正確。",
        "example": "If the CEO were to fire him, many staff would leave."
      },
      {
        "title": "混合條件句",
        "body": "if 子句講過去，主要子句講現在的結果；或是 if 子句用 had + 過去分詞，主要子句用 could／would have + 過去分詞，意思一樣是「過去沒做到，所以當時沒幫上忙」。題目第 10 題就是這種。",
        "example": "If I had arrived early, I could have helped you with your job."
      }
    ],
    "keyVocab": [
      {
        "gloss": "稅（複數）",
        "word": "taxes"
      },
      {
        "gloss": "經濟的",
        "word": "economic"
      },
      {
        "gloss": "退休金",
        "word": "pension"
      },
      {
        "gloss": "罷工",
        "word": "strike"
      },
      {
        "gloss": "經常費用、管理費用",
        "word": "overhead"
      },
      {
        "gloss": "忽略",
        "word": "neglect"
      },
      {
        "gloss": "開支、費用",
        "word": "expenses"
      },
      {
        "gloss": "遲到",
        "word": "tardiness"
      },
      {
        "gloss": "能幹的、稱職的",
        "word": "competent"
      },
      {
        "gloss": "承諾",
        "word": "promise"
      },
      {
        "gloss": "表現、舉止",
        "word": "behave"
      },
      {
        "gloss": "合約",
        "word": "contract"
      }
    ],
    "commonErrors": [
      "if 子句不放 will／would：看到 if + will／would，先懷疑。唯一的例外是 will 表示「願意」，多益幾乎不考。",
      "先看主要子句，再決定 if 子句：will → 現在式；would → 過去式；would have → had + 過去分詞。順序反過來想就對了。",
      "倒裝只認 Had／Should／Were：Had we known…、Should you need…、Were I you…，if 省略、助動詞提前。"
    ],
    "examTips": [
      "先找主句的助動詞：看到 would have 就知道是第三條件句，if 子句要用 had + 過去分詞。",
      "看到句首的 Had、Were、Should 加主詞，就是省略 if 的倒裝條件句。",
      "if 子句中出現 will 或 would 通常是錯的（除非表意願），先排除。"
    ],
    "questionCount": 10,
    "sourceFile": "03-subjunctive-chris.txt",
    "sortOrder": 14,
    "flags": []
  },
  {
    "slug": "preposition",
    "number": "03",
    "title": "介係詞",
    "summary": "本單元訓練介係詞與連接詞的搭配：先看空格後面接的是名詞片語還是子句，再判斷時間、讓步、條件等語意關係。",
    "details": [
      {
        "body": "for 接一段時間（持續多久），until 接時間點（持續到何時），within 接一段時間（在期限內），before 接時間點（在……之前）。",
        "example": "The crew from the Facility Department will be at your workplace for 60 minutes, so you need to plan your time accordingly.",
        "title": "時間介係詞：for、until、within、before"
      },
      {
        "body": "Despite 後接名詞片語表讓步，意思是「儘管」；other than 表「除了……之外」，用來排除某一項。",
        "example": "Despite his enthusiasm for the electric car, Mr. Jameson has failed to commercialize it thus far.",
        "title": "讓步與例外：Despite、other than"
      },
      {
        "body": "介係詞後面接名詞片語（because of、during），連接詞後面接完整子句（since、when、as long as、after），先看空格後面的結構再選。",
        "example": "Since the price of the product is expected to increase, potential buyers should make their purchases soon.",
        "title": "介係詞 vs 連接詞：看後面接什麼"
      },
      {
        "body": "under this warranty、upon arrival、from…to… 都是多益常見固定搭配，要整組記住，不要逐字翻譯。",
        "example": "Under this warranty, the manufacturer has obligations to repair any defective parts at no cost to the owner.",
        "title": "固定搭配：Under、Upon、from…to…"
      }
    ],
    "keyVocab": [
      {
        "gloss": "熱情",
        "word": "enthusiasm"
      },
      {
        "gloss": "使商業化",
        "word": "commercialize"
      },
      {
        "gloss": "保固；保證書",
        "word": "warranty"
      },
      {
        "gloss": "有瑕疵的",
        "word": "defective"
      },
      {
        "gloss": "義務；責任",
        "word": "obligations"
      },
      {
        "gloss": "車輛的",
        "word": "vehicular"
      },
      {
        "gloss": "大量地；廣泛地",
        "word": "extensively"
      },
      {
        "gloss": "資料袋；小包",
        "word": "packet"
      },
      {
        "gloss": "主管；監督者",
        "word": "supervisor"
      },
      {
        "gloss": "快遞公司；信差",
        "word": "courier"
      },
      {
        "gloss": "首次亮相；初次登場",
        "word": "debut"
      },
      {
        "gloss": "抵達；到達",
        "word": "arrival"
      }
    ],
    "commonErrors": [
      "Despite 後面誤接子句（表讓步加子句要用 Even though）。",
      "Because of 後面誤接完整子句（接子句要用 Because 或 Since）。",
      "for、within、before 搞混時間長度與時間點。",
      "during 後面誤接子句（during 只接名詞片語）。"
    ],
    "examTips": [
      "先看空格後面是名詞還是子句：名詞找介係詞，子句找連接詞。",
      "看到 for、within、until、before，先判斷後面是時間長度還是時間點。",
      "固定搭配（under warranty、upon arrival、from…to…）直接整組背起來。"
    ],
    "questionCount": 20,
    "sourceFile": "06-preposition-chris.txt",
    "sortOrder": 15,
    "flags": []
  },
  {
    "slug": "conjunctive-adverb",
    "number": "04",
    "title": "連接副詞",
    "summary": "本單元專練連接詞與連接副詞，重點在區分原因、條件、讓步、時間等關係，以及連接詞與介系詞片語的用法差異。",
    "details": [
      {
        "body": "if 表「如果」，once 表「一旦」，unless 表「除非」，三者後面都接完整子句；unless 相當於 if not，子句本身不加 not。",
        "example": "Incorrectly addressed packages must be delivered to their recipients once the correct addresses have been determined.",
        "title": "條件與時間連接詞"
      },
      {
        "body": "since 與 now that 都可表「由於、既然」，後面接完整子句；because of、due to 後面只能接名詞片語，不能接子句。",
        "example": "Now that Mr. Wong has been promoted to a managerial position, he will have the opportunity to oversee multiple projects.",
        "title": "原因連接詞"
      },
      {
        "body": "although 引導讓步子句，後面接完整子句；except（for）表「除了」，後面接名詞或名詞片語；in spite of 後面只能接名詞片語。",
        "example": "Although construction of the new building wing commenced last week, it will take longer than expected.",
        "title": "讓步與例外"
      },
      {
        "body": "along with（連同）、following（在……之後）、from（向……）都是介系詞，後面接名詞；看到空格後面是名詞時，優先考慮介系詞片語。",
        "example": "All applicants should submit a one-page statement summarizing their involvement in public service activities along with their application.",
        "title": "介系詞片語作連接"
      }
    ],
    "keyVocab": [
      {
        "gloss": "報名、註冊",
        "word": "enroll"
      },
      {
        "gloss": "會計",
        "word": "accounting"
      },
      {
        "gloss": "收件人",
        "word": "recipients"
      },
      {
        "gloss": "申請人",
        "word": "applicants"
      },
      {
        "gloss": "參與",
        "word": "involvement"
      },
      {
        "gloss": "沿海的",
        "word": "coastal"
      },
      {
        "gloss": "興旺的、蓬勃的",
        "word": "thriving"
      },
      {
        "gloss": "招募",
        "word": "recruit"
      },
      {
        "gloss": "潛在的",
        "word": "potential"
      },
      {
        "gloss": "委員會",
        "word": "committee"
      },
      {
        "gloss": "開始",
        "word": "commenced"
      },
      {
        "gloss": "監督、管理",
        "word": "oversee"
      }
    ],
    "commonErrors": [
      "把 because of、due to 當連接詞用：它們後面只能接名詞，不能接完整子句（Q10）。",
      "混淆 although 與 in spite of：although 後面接子句，in spite of 後面接名詞片語（Q7）。",
      "誤用 so 表條件：so 表結果，不是條件；條件要用 if、unless、once（Q1、Q6）。",
      "誤把 once 當副詞：once 作連接詞時意為「一旦」，後面接完整子句（Q3）。"
    ],
    "examTips": [
      "先判斷空格後面是子句還是名詞片語：接子句用連接詞（although、since），接名詞用介系詞（despite、because of、along with）。",
      "看到 due to、because of、in spite of，檢查後面是不是名詞；若是完整子句，立刻排除。",
      "區分 since 的兩種意思：接時間點表「自從」，接原因表「由於」，看主句時態判斷。"
    ],
    "questionCount": 10,
    "sourceFile": "04-conjunctive-adverb-chris.txt",
    "sortOrder": 16,
    "flags": []
  },
  {
    "slug": "pronouns",
    "number": "05",
    "title": "代名詞",
    "summary": "本單元訓練各類代名詞的格與用法，學會看空格在句中的功能（修飾名詞、作主詞、作受詞、引導子句），選出正確形式的代名詞。",
    "details": [
      {
        "body": "空格後面有名詞時，答案一定是所有格形容詞：their duties（他們的職責）、its rivals（它的競爭對手）、our website（我們的網站）、their contracted partner（其簽約夥伴）。they、them、theirs 都不能放在名詞前面。",
        "example": "The production supervisor must make sure that workers perform their speciﬁc duties eﬀectively.",
        "title": "所有格形容詞修飾名詞"
      },
      {
        "body": "空格作主詞用主格（they began、he submits、she received），作受詞用受格。先找出空格後面的動詞，判斷空格是動作的執行者還是接受者。",
        "example": "Mr. Kim can receive reimbursement for his travel expenses once he submits the appropriate paperwork to HR.",
        "title": "主格與受格代名詞看句中功能"
      },
      {
        "body": "that 引導限定關係子句、which 引導非限定關係子句（有逗號隔開）；which one、which new branches 這種 which + 名詞的結構用來問「哪一個」。看到逗號加關係子句，that 可直接刪去。",
        "example": "The Samar Art Museum, which houses several masterpieces, will host a special exhibition next month.",
        "title": "關係代名詞看逗號與先行詞"
      },
      {
        "body": "himself、yourself 這類反身代名詞放在動詞或受詞後面，表示「親自、自己動手」；on your own 則是「獨自地」的慣用語。看到「考慮自己做、後來決定請人」這種對比，就要想到反身代名詞。",
        "example": "Karl Palin considered painting the building’s interior himself but then decided to hire a painter instead.",
        "title": "反身代名詞表「親自」"
      }
    ],
    "keyVocab": [
      {
        "gloss": "他們的",
        "word": "their"
      },
      {
        "gloss": "每一個",
        "word": "every"
      },
      {
        "gloss": "哪一個；哪一些",
        "word": "which"
      },
      {
        "gloss": "無論誰",
        "word": "whoever"
      },
      {
        "gloss": "它本身；它自己",
        "word": "itself"
      },
      {
        "gloss": "幾個；好幾",
        "word": "several"
      },
      {
        "gloss": "那些（代替前述複數名詞）",
        "word": "ones"
      },
      {
        "gloss": "他們自己",
        "word": "themselves"
      },
      {
        "gloss": "誰的",
        "word": "whose"
      },
      {
        "gloss": "誰（受格）",
        "word": "whom"
      },
      {
        "gloss": "你自己的；獨自地",
        "word": "your own"
      },
      {
        "gloss": "沒有人",
        "word": "No one"
      }
    ],
    "commonErrors": [
      "用 they、them 修飾名詞，忘了修飾名詞要用所有格 their、its、our。",
      "非限定關係子句（有逗號）誤用 that，忘了 that 只能引導限定關係子句。",
      "把 whoever 與 whomever 搞混，忘了看它在子句中作主詞還是受詞。",
      "every 後面誤接複數名詞，忘了 every 只能接單數名詞。"
    ],
    "examTips": [
      "先看空格後面有沒有名詞：有就是所有格形容詞，沒有再看句中功能。",
      "先看空格在子句中作主詞還是受詞，主詞用主格、受詞用受格。",
      "看到逗號加關係子句，that 直接刪去；看到 which + 名詞，想想是不是在問「哪一個」。"
    ],
    "questionCount": 20,
    "sourceFile": "10-pronouns.txt",
    "sortOrder": 17,
    "flags": []
  },
  {
    "slug": "participle-gerund",
    "number": "06",
    "title": "分詞與動名詞",
    "summary": "本單元訓練分詞與動名詞的判斷：看到 -ing 或 -ed，先問是主動還是被動、是動詞還是名詞修飾語，再決定用現在分詞、過去分詞、動名詞或不定詞。",
    "details": [
      {
        "body": "修飾名詞或構成片語時，先判斷名詞與動作的關係：名詞主動執行用現在分詞，被動承受用過去分詞。",
        "example": "Davana Labs has created a suitable technique for repairing damaged components.",
        "title": "主動用 -ing，被動用 -ed"
      },
      {
        "body": "in favor of、while 等介係詞後面只能接動名詞，不能接動詞原形或過去式。",
        "example": "Homeowners are particularly in favor of revising the property tax code to reduce ﬁnancial burdens.",
        "title": "介係詞後面接動名詞"
      },
      {
        "body": "當「做某事」本身是句子的主詞時，動詞要變成動名詞 -ing 形式，不能用動詞原形或第三人稱單數。",
        "example": "Last month, Kimber Technology and Ace Electronics agreed that designing a line of products together would beneﬁt both companies alike.",
        "title": "動詞作主詞用動名詞"
      },
      {
        "body": "attempt 後面固定接 to + 動詞原形；表示「為了……」的目的時，也用不定詞，而不是 -ing。",
        "example": "An eﬀective department manager attempts to enhance collaboration between work groups as much as possible.",
        "title": "attempt 與表目的用不定詞"
      }
    ],
    "keyVocab": [
      {
        "gloss": "薪資（名詞）",
        "word": "payroll"
      },
      {
        "gloss": "臨時的；暫代的",
        "word": "interim"
      },
      {
        "gloss": "連續的",
        "word": "consecutive"
      },
      {
        "gloss": "報銷；償還",
        "word": "reimbursed"
      },
      {
        "gloss": "取決於……的",
        "word": "contingent"
      },
      {
        "gloss": "被任命的",
        "word": "appointed"
      },
      {
        "gloss": "貨件；一批貨物",
        "word": "shipment"
      },
      {
        "gloss": "贖金",
        "word": "ransom"
      },
      {
        "gloss": "問卷調查",
        "word": "surveys"
      },
      {
        "gloss": "合作；協作",
        "word": "collaboration"
      },
      {
        "gloss": "薪酬；補償",
        "word": "compensation"
      },
      {
        "gloss": "代表",
        "word": "representative"
      }
    ],
    "commonErrors": [
      "看到 -ing 就選現在分詞，忽略主詞與動作之間的主被動關係。",
      "介係詞 of、in favor of 後面誤接動詞原形或過去分詞，而不是動名詞。",
      "動名詞作主詞時，誤用動詞第三人稱單數（如 designs）來當主詞。",
      "attempt 後面誤接動名詞 enhancing，而不是不定詞 to enhance。"
    ],
    "examTips": [
      "先找句子的主要動詞，剩下的 -ing / -ed 多半是分詞修飾語。",
      "修飾名詞時問一句：這個名詞是做動作還是被動作？主動選 -ing，被動選 -ed。",
      "介係詞 of、in favor of、while 後面直接找 -ing 形式。"
    ],
    "questionCount": 20,
    "sourceFile": "05-confusing-participle-chris.txt",
    "sortOrder": 18,
    "flags": [
      {
        "issue": "低信心：Concerning 作介係詞表「關於」時，句首 Concerning the safety of his daughter 在文法上也說得通；答案 Concerned with 勝在表達「因為擔心」的原因語意，但兩者界線較模糊，建議課堂上特別說明。",
        "n": 20
      }
    ]
  },
  {
    "slug": "part-of-speech",
    "number": "07",
    "title": "詞性",
    "summary": "本單元訓練依空格在句中的位置判斷詞性，學會用字尾與前後線索（助動詞、冠詞、所有格）選出正確形式的單字。",
    "details": [
      {
        "body": "空格修飾動詞時，答案是 -ly 結尾的副詞：proceeding cautiously（謹慎地進行）、typically have to（通常必須）、worked persistently（堅持不懈地工作）、entering data accurately（準確地輸入資料）。看到動詞旁邊的空格，先想到副詞。",
        "example": "The negotiations are proceeding cautiously because specific information about the merger between both companies is unclear.",
        "title": "副詞修飾動詞，字尾多為 -ly"
      },
      {
        "body": "空格在名詞前面時，答案是形容詞：original photograph（原創照片）、confidential meetings（機密會議）、beneficial advice（有益的建議）。副詞（originally、confidentially）不能修飾名詞，看到名詞前面的空格就刪去副詞選項。",
        "example": "The original photograph on the book’s cover was taken by Pierre LeGrande last week.",
        "title": "形容詞修飾名詞"
      },
      {
        "body": "the、a、its 後面必須接名詞：its investigation（它的調查）、a delay（一次延誤）、the authenticity of…（……的真實性）、the instructions（指示）。看到這些線索，動詞與形容詞選項可直接刪去。",
        "example": "Flagstaﬀ Consulting plans to release the results of its investigation later this week.",
        "title": "冠詞與所有格後面接名詞"
      },
      {
        "body": "will 後面接原形動詞（will accelerate）、to 後面接原形動詞（to store）、be 動詞後面接過去分詞表被動（are advised）；動名詞可以作主詞（designing a line of products… would benefit…）。先看空格前面的助動詞，再決定動詞形式。",
        "example": "Highland Biotechnology’s new approach to create marketable products will accelerate growth for the company.",
        "title": "動詞形式看助動詞"
      }
    ],
    "keyVocab": [
      {
        "gloss": "謹慎地",
        "word": "cautiously"
      },
      {
        "gloss": "加速",
        "word": "accelerate"
      },
      {
        "gloss": "退款",
        "word": "Refunds"
      },
      {
        "gloss": "調查",
        "word": "investigation"
      },
      {
        "gloss": "延誤",
        "word": "delay"
      },
      {
        "gloss": "通常",
        "word": "typically"
      },
      {
        "gloss": "原創的",
        "word": "original"
      },
      {
        "gloss": "被建議的",
        "word": "advised"
      },
      {
        "gloss": "主持人；報告者",
        "word": "presenters"
      },
      {
        "gloss": "堅持不懈地",
        "word": "persistently"
      },
      {
        "gloss": "真實性",
        "word": "authenticity"
      },
      {
        "gloss": "指示；說明",
        "word": "instructions"
      }
    ],
    "commonErrors": [
      "修飾動詞卻選了形容詞，如 typical、accurate，忘了修飾動詞要用 -ly 副詞。",
      "will、to 後面誤接第三人稱單數或過去式，忘了助動詞後面接原形動詞。",
      "its、the 後面誤接動詞或形容詞，忘了冠詞與所有格後面一定是名詞。",
      "比較級前面有 even 卻選了原級 great，忘了 even 是修飾比較級的標誌。"
    ],
    "examTips": [
      "空格修飾動詞選 -ly 副詞，修飾名詞選形容詞，先看空格前後是什麼詞。",
      "看到 will、to、be 等助動詞，先決定動詞形式再選答案。",
      "看到冠詞（a、the）或所有格（its、their），後面一定是名詞，動詞與形容詞選項可直接刪去。"
    ],
    "questionCount": 20,
    "sourceFile": "11-pos-20.txt",
    "sortOrder": 19,
    "flags": []
  },
  {
    "slug": "confusing-vocab",
    "number": "08",
    "title": "易混淆詞",
    "summary": "本單元訓練易混淆單字的精確語意與固定搭配，學會看空格前後的搭配與句意，選出意思最貼切的單字。",
    "details": [
      {
        "body": "很多動詞只能接特定類型的受詞：achieve 接目標或成就，speak one's mind 是「直言不諱」的慣用語，cost 以事物為主詞表示花費。選字時先看動詞後面接的是什麼，再判斷哪個動詞搭得上。",
        "example": "What do you hope to achieve by the end of your ﬁrst year here in our graduate program?",
        "title": "動詞與受詞的固定搭配"
      },
      {
        "body": "freezing、exhausted 這類本身意思就很強烈的「極端形容詞」，不能用 very、extremely 修飾，要用 absolutely、totally 這類副詞，其中 absolutely freezing 是最常見的固定搭配。",
        "example": "The opening ceremony was held in late November, so it was absolutely freezing.",
        "title": "程度副詞與極端形容詞"
      },
      {
        "body": "fine、fee、fare、tax 都和錢有關，但只有 fine 是「罰款」；sponsorship 是「贊助」、obstacle 是「障礙」，意思相近的名詞一定要回到句子的情境來區分，不能只看中文直覺。",
        "example": "There is no doubt that corporate sponsorship plays an important role in community relations.",
        "title": "意思相近的名詞要看句意"
      }
    ],
    "keyVocab": [
      {
        "gloss": "達成（目標）",
        "word": "achieve"
      },
      {
        "gloss": "獲得（物品）",
        "word": "obtain"
      },
      {
        "gloss": "履行（承諾、職責）",
        "word": "fulfill"
      },
      {
        "gloss": "同意（的）",
        "word": "agreed"
      },
      {
        "gloss": "計畫",
        "word": "plans"
      },
      {
        "gloss": "花費（多少錢）",
        "word": "cost"
      },
      {
        "gloss": "說；直言",
        "word": "speak"
      },
      {
        "gloss": "極冷的",
        "word": "freezing"
      },
      {
        "gloss": "罰款",
        "word": "fine"
      },
      {
        "gloss": "贊助",
        "word": "sponsorship"
      },
      {
        "gloss": "障礙",
        "word": "obstacle"
      },
      {
        "gloss": "薪資",
        "word": "wage"
      }
    ],
    "commonErrors": [
      "把 obtain、achieve、fulfill 混用，沒注意 achieve 接目標、obtain 接具體物品、fulfill 接承諾或職責。",
      "在 freezing 等極端形容詞前面用 very 或 extremely，忘了極端形容詞要搭配 absolutely。",
      "把 fee、fare、tax 當成「罰款」，忘了只有 fine 有「受罰」的意思。",
      "寫出 accepted to a wage cut，忘了 accept 後面直接接受詞，同意某安排要用 agree to。"
    ],
    "examTips": [
      "先看空格前後的搭配線索（to、冠詞、介系詞），再從選項中挑搭配正確的單字。",
      "遇到意思相近的選項，先用中文想清楚句意，再回推哪個英文單字最貼切。",
      "看到 freezing、exhausted 這類極端形容詞，very、extremely 可直接刪去。"
    ],
    "questionCount": 10,
    "sourceFile": "08-confusing-words-chris.txt",
    "sortOrder": 20,
    "flags": [
      {
        "issue": "低信心：totally 在口語中也可修飾 freezing（totally freezing），但 absolutely freezing 是多益考題中的標準固定搭配，題目答案 C 仍以 absolutely 為佳。",
        "n": 6
      }
    ]
  },
  {
    "slug": "vocab-questions",
    "number": "09",
    "title": "多益精選單字",
    "summary": "本單元訓練多益高頻單字的語意與固定搭配，學會依上下文與詞性，選出意思最貼切的單字。",
    "details": [
      {
        "body": "很多形容詞只修飾特定名詞：acclaimed authors（受推崇的作家）、authentic dishes（道地菜餚）、sensitive topic（敏感話題）、absolute faith（絕對的信心）、feasible method（可行的方法）。背單字時要連同它常修飾的名詞一起記。",
        "example": "Our talented chefs at Giovanni’s Ristorante prepare a variety of authentic dishes from Northern Italy.",
        "title": "形容詞與名詞的固定搭配"
      },
      {
        "body": "副詞說明動作的方式或程度：systematically tested（有系統地檢測）、continually assessing（持續評估）、extremely rare（極為稀有）、prominently（顯眼地刊登）。先判斷空格修飾的是動詞還是形容詞，再選語意相符的副詞。",
        "example": "The computer technician systematically tested the network to determine the source of the connectivity problem.",
        "title": "副詞修飾動詞或形容詞"
      },
      {
        "body": "comply with（遵守）、arrange one's schedule（安排行程）、specify the exact number（明確指出確切數字）都是固定用法。看到 with、to 等介系詞時，先想哪個動詞與它固定搭配。",
        "example": "All restaurants must comply with the new health safety rules issued by the government.",
        "title": "動詞與介系詞的固定搭配"
      }
    ],
    "keyVocab": [
      {
        "gloss": "可相比的；相當的",
        "word": "comparable"
      },
      {
        "gloss": "有系統地",
        "word": "systematically"
      },
      {
        "gloss": "研究發現",
        "word": "findings"
      },
      {
        "gloss": "安排",
        "word": "arrange"
      },
      {
        "gloss": "備受讚譽的",
        "word": "acclaimed"
      },
      {
        "gloss": "分別地",
        "word": "respectively"
      },
      {
        "gloss": "敏感的",
        "word": "sensitive"
      },
      {
        "gloss": "道地的；正宗的",
        "word": "authentic"
      },
      {
        "gloss": "辭呈；辭職",
        "word": "resignation"
      },
      {
        "gloss": "遵守",
        "word": "comply"
      },
      {
        "gloss": "最終",
        "word": "eventually"
      },
      {
        "gloss": "可行的",
        "word": "feasible"
      }
    ],
    "commonErrors": [
      "把 suitable、relevant 當成 comparable，忘了比較句要用 comparable to。",
      "把 observe 當成 comply with 的同義搭配，忘了 observe 後面不接 with。",
      "忽略 respectively 必須對應兩個以上的人或事，看到兩個人名就該想到它。",
      "把 eventually（最終）與 recently（最近）混淆，沒注意句子的時間指向是未來。"
    ],
    "examTips": [
      "先判斷空格的詞性：修飾名詞選形容詞，修飾動詞或形容詞選副詞。",
      "看到 with、to 等介系詞，先想固定搭配是哪個動詞。",
      "不認識的單字先用句意刪去明顯不合的選項，再從剩下的選項判斷。"
    ],
    "questionCount": 20,
    "sourceFile": "09-vocab-questions-chris.txt",
    "sortOrder": 21,
    "flags": [
      {
        "n": 10,
        "issue": "KEY CORRECTED：原講義答案為 A（number），已改為 B（fraction），理由見 parsed/vocab-questions.json 的 keyOverride；Wei 可改回。"
      }
    ]
  },
  {
    "slug": "grammar-mock-50",
    "number": "10",
    "title": "文法綜合模擬考",
    "summary": "本單元是文法綜合模擬考，涵蓋固定片語、詞性判斷、假設語氣、被動語態與分詞構句等 TOEIC Part 5 核心考點。",
    "details": [
      {
        "body": "as a result of、account for、under warranty、at one's disposal、take for granted、on behalf of 等片語必須整組記熟，介系詞不能憑感覺替換；看到熟悉的片語開頭，先想它的固定介系詞。",
        "example": "As a result of the air traffic controllers’ strike, all flights have been diverted to alternative destinations.",
        "title": "固定片語與介系詞搭配"
      },
      {
        "body": "空格在名詞前通常考形容詞（beneficial effects、manufacturing facilities），作主詞考名詞（Financial analysts），be 動詞後考形容詞（It is likely that...）；先定詞性，再從同字根的選項中挑對的形式。",
        "example": "Health care workers should always explain the beneficial effects of physical exercise to their patients",
        "title": "詞性判斷：先看空格前後"
      },
      {
        "body": "if 子句與主句時態必須成對出現：與過去事實相反用 had + 過去分詞／would have + 過去分詞；recommend、suggest 後的 that 子句動詞用原形；unless 子句表未來條件用現在式。",
        "example": "If John had found the wallet, we would have called you right away.",
        "title": "假設語氣與條件句"
      },
      {
        "body": "All things considered、Weather permitting、Having dealt with 都是獨立分詞構句，整組背下來；-ing 形容詞描述事物本身令人如何，-ed 形容詞描述人的感受。",
        "example": "Weather permitting, the morning activity will be a hike in the mountains or, for those who are interested in fine art, a visit to the museum.",
        "title": "分詞構句與 -ing／-ed 形容詞"
      }
    ],
    "keyVocab": [
      {
        "gloss": "分析師",
        "word": "analysts"
      },
      {
        "gloss": "承擔（責任）",
        "word": "assume"
      },
      {
        "gloss": "危及、危害",
        "word": "jeopardize"
      },
      {
        "gloss": "支配、處置（at one's disposal：任憑支配）",
        "word": "disposal"
      },
      {
        "gloss": "令人失望的",
        "word": "disappointing"
      },
      {
        "gloss": "目的地",
        "word": "destinations"
      },
      {
        "gloss": "提交",
        "word": "submitted"
      },
      {
        "gloss": "不論、不管",
        "word": "regardless"
      },
      {
        "gloss": "很可能的",
        "word": "likely"
      },
      {
        "gloss": "力求、致力於",
        "word": "sought"
      },
      {
        "gloss": "有益的",
        "word": "beneficial"
      },
      {
        "gloss": "情況、環境",
        "word": "circumstances"
      }
    ],
    "commonErrors": [
      "把及物動詞 reduced 當不及物動詞用：risk 後面沒有受詞時要用 lessened（Q5）。",
      "混淆 -ing 與 -ed 形容詞：描述事物用 disappointing、touching，描述人的感受才用 disappointed、touched（Q15、Q48）。",
      "在 unless、if 條件子句中誤用 will：表未來條件時子句用現在式（Q41）。",
      "固定片語只記一半：neither 後面一定是 nor，account 後面是 for，take for granted 不能換成 accepted（Q7、Q20、Q42）。"
    ],
    "examTips": [
      "先看空格前後：空格在名詞前通常考形容詞，在動詞後常考副詞或受詞，先定詞性再選詞。",
      "看到 neither、recommend、suggest、It is likely that 等信號詞，立刻想起固定句型。",
      "條件句先看 if 子句的時態，主句時態必須成對出現。"
    ],
    "questionCount": 49,
    "sourceFile": "01-grammar-50.txt",
    "sortOrder": 22,
    "flags": [
      {
        "issue": "Q10 題幹空格位置疑似解析錯誤：題幹為「several customers of have ______ recently moved」，按答案 theirs 推斷原文應為「several customers of ______ have recently moved」（空格在 of 之後），目前的空格位置會讓句子不通。建議修正題幹後再使用。",
        "n": 10
      },
      {
        "issue": "Q45 為判斷題（JUDGMENT CALL）：keyed 答案 would have gone 採「even without」表與過去事實相反的假設語氣；was going 在文法上也可成立，只是無法傳達假設意味。本解釋採 would have gone，但信心較低。",
        "n": 45
      }
    ]
  }
];

export const chrisToeicVocabChapters = [
  {"chapter": 1, "title": "職業人員", "lists": [1, 2, 3], "wordCount": 81},
  {"chapter": 2, "title": "文具物品", "lists": [4], "wordCount": 30},
  {"chapter": 3, "title": "錢財費用", "lists": [5], "wordCount": 30},
  {"chapter": 4, "title": "公司會議", "lists": [6], "wordCount": 30},
  {"chapter": 5, "title": "地點所在", "lists": [7], "wordCount": 27},
  {"chapter": 6, "title": "重要片語", "lists": [8, 9, 10], "wordCount": 42},
  {"chapter": 7, "title": "必會名詞", "lists": [11, 12, 13, 14, 15, 16], "wordCount": 93},
  {"chapter": 8, "title": "必會形容詞", "lists": [17, 18, 19, 20], "wordCount": 44},
  {"chapter": 9, "title": "必會動詞", "lists": [21, 22, 23, 24, 25], "wordCount": 74},
];

/** 考試架構參考（出自 TOEIC考試架構.pdf；分數換算表刻意不收錄，見檔頭說明）。 */
export const toeicExamStructure = {
  listening: { minutes: 45, total: 100, parts: [
    { part: "Part 1", name: "看圖辨意", count: 6, note: "看圖片，聽敘述選最符合的一句；題目與選項皆無文字" },
    { part: "Part 2", name: "應答問題", count: 25, note: "聽問句選最適當的回應；每題三個選項，全聆聽" },
    { part: "Part 3", name: "簡短對話", count: 39, note: "二到三人對話，13 組 × 3 題；題目與選項皆為文字" },
    { part: "Part 4", name: "簡短獨白", count: 30, note: "一人獨白，10 組 × 3 題；題目與選項皆為文字" },
  ] },
  reading: { minutes: 75, total: 100, parts: [
    { part: "Part 5", name: "句子填空", count: 30, note: "選出填入句子最適當的選項；本站 Chris 單元即為此題型" },
    { part: "Part 6", name: "段落填空", count: 16, note: "4 組文章 × 4 題" },
    { part: "Part 7", name: "閱讀理解", count: 54, note: "單篇閱讀 29 題；多篇閱讀 25 題（兩篇文 2 組、三篇文 3 組，各 5 題）" },
  ] },
  certificates: [
    { color: "金色", minScore: 860 },
    { color: "藍色", minScore: 730 },
    { color: "綠色", minScore: 470 },
    { color: "棕色", minScore: 220 },
    { color: "橘色", minScore: 10 },
  ],
  note: "本站分數一律只顯示原始答對題數，不換算多益分數；ETS 不公布換算方式，坊間換算表僅供參考。",
};

/** 單元 0：認識多益考試（出自 TOEIC考試架構.pdf 的導覽教材，不計題）。 */
export const toeicUnitZeroGuide = {
  slug: "toeic-unit-0",
  title: "認識多益考試",
  intro: "先認識考試，再開始練：聽力 45 分鐘 100 題（Part 1–4），閱讀 75 分鐘 100 題（Part 5–7），全程約 2 小時。建議順序：單元 0 → 1 時態與語態 → 2 假設語態 → 3 介係詞 → 4 連接副詞 → 5 代名詞 → 6 分詞與動名詞 → 7 詞性 → 8 易混淆詞 → 9 多益精選單字 → 10 文法綜合模擬考。",
  suggestedOrder: ["0 認識多益考試", "1 時態與語態", "2 假設語態", "3 介係詞", "4 連接副詞", "5 代名詞", "6 分詞與動名詞", "7 詞性", "8 易混淆詞", "9 多益精選單字", "10 文法綜合模擬考"],
  structure: toeicExamStructure,
  note: "本站分數一律只顯示原始答對題數，不換算多益分數；ETS 不公布換算方式，坊間換算表僅供參考。",
};

/** 單字學習法：Chris《多益衝刺單字分類整理》前言「黃金四步驟」（原文照錄，單元 9 單字單元的學習指引）。 */
export const chrisVocabStudyGuide = {
  title: "黃金四步驟",
  intro: "記住聲音是最重要的，聲音才是記單字的源頭。能不能「聽到它能在 0.1 秒反應意思」，就是記熟的標準。",
  steps: [
    { step: "記聲音", body: "輸入字典，一直播放字典聲音（嘴巴跟著唸出來），或輸入到 Youglish，連續聽。" },
    { step: "找例句", body: "在字典閱讀三個「有感例句」，找高頻搭配的字串。" },
    { step: "刻意用", body: "刻意練習使用在自己的生活裡。" },
    { step: "看閱讀", body: "把字串輸入在 Google 中，找三個段落閱讀單字、片語、句型在文本裡面如何呈現。" },
  ],
};
