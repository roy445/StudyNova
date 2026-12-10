-- 明倫高中 113-1 期末考 公民與社會（一年級）：50 題選擇題，線上互動練習。
-- Source: Wei's own paper (明倫高中 113 學年度第 1 學期期末考 一年級公民與社會科
-- 試題卷，適用班級 101～115，考試範圍 B1L2、L5、L6、L7，共 6 頁）。題目、選項與題組
-- 文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目；答案取自試卷第 7 頁答案表
-- （已逐題核對：50 題答案字母皆對應其選項，無不符）。解析僅為最簡事實：正確選項的
-- 字母與其選項原文，不做推論、不寫分析。
--
-- MODELING (closest fit to the 0161 precedent): ONE passage, category 'civics',
-- zone 'toeic', sort_order 41 — the reading routes only accept zones ielts | toeic,
-- and the Chris grammar units (0159, category 'grammar', TOEIC sort_order 13-22)
-- already use the TOEIC zone as a carrier for non-TOEIC content. 'civics' is a new
-- category in that same carrier zone; a dedicated 段考 zone would need new backend
-- (zone enum, feature mapping, zone layouts) and is out of scope here. The TOEIC
-- zone disclaimer is overridden in ReadingSection for category 'civics' so students
-- never see '不換算多益分數' on this paper.
--   Single passage, 50 questions, q_index 0-49 (paper Q1-Q50, continuous): the UI
--   renders '第 {qIndex+1} 題', which is exactly the paper number. The four 題組
--   passages (41-43、44-46、47-48、49-50) live in the passage text under
--   【第 X–Y 題】 headers, exactly like 0161 Part 6/7, so each group question sits
--   with its passage in the scrollable passage box.
--   Q31 carries two figures (圖1、圖2，右圖）: the paper's figures are NOT in the repo;
--   src/lib/civics-question-images.ts maps Q31 (q_index 30) to the public paths
--   /civics-q31-fig1.png and /civics-q31-fig2.png (Wei uploads the files to
--   public/; the <img> hides silently until they exist).
--
-- SCORE: raw count only. The paper is 50 x 2 pts = 100; the UI shows the raw
-- correct count and % (correct x 2 = /100). Nothing converts to any other scale,
-- no band / TOEIC / 學測 conversion, no fake content.
-- Idempotent (WHERE NOT EXISTS guards on (zone, sort_order) and
-- (passage_id, q_index); safe to rerun).
--
-- COUNT RECONCILIATION (verified against the scanned paper, page-1.png … page-6.png):
--   Q1-40 單題：40 questions; 題組 41-43：3 / 44-46：3 / 47-48：2 / 49-50：2 = 10.
-- TOTAL: 50 questions, 1 passage.
--
-- ANSWER-KEY COVERAGE: all 50 answers read from the paper's page-7 answer table;
-- none guessed. Cross-check (generator, fail-loud): every answer letter exists in
-- that question's options — 0 mismatches.
-- LOW-CONFIDENCE ANSWERS: none.
-- EXCLUDED QUESTIONS: none.

-- Civics exam (sort_order 41)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$civics$r$, $r$明倫高中 113-1 期末考 公民與社會$r$, $r$明倫高中 113 學年度第 1 學期期末考 一年級公民與社會科試題卷。以下 1～50 題均為單選題，每題 2 分，滿分 100 分，答錯不倒扣。第 1–40 題為單題；第 41–50 題為題組題，請先閱讀各題組文章再作答。

【第 41-43 題】
美國哈佛大學基於《平權法案》設立「種族多元」招生政策，採取「種族配額」、「大學入學的性別配額」等措施，保障各族群都有一定的比例能錄取大學。2014年該政策遭「學生公平入學組織」指控為「反向歧視」(Reverse discrimination)，訴訟案因此展開。2023年6月底，美國最高法院裁定大學在招生政策中考慮種族因素，即「積極性平權措施」(Affirmative Action)，違反了美國憲法第14條修正案的平等保護條款，且此裁定結果將適用於全美各個大學。「反向歧視」是指在資源與機會有限的情況下，政府給予特定群體政策上的優惠勢必將排擠其他群體(尤其是原本的優勢群體)享有同等資源的機會，而反向歧視論者在意的是「為什麼基於某個正當理由就可以排除其他人的平等權？」該如何正當化積極性平權措施所帶來的這種反向歧視難題，受到許多哲學家與法學家的關注。

【第 44-46 題】
國內某新聞台依《衛星廣播電視法》申請換照，因該新聞台違規件數過多，且在新聞製播中經常遭受董事、大股東等介入干擾，主管機關審查後決議否決其換照申請。某在野黨表示譴責，認為此舉將會嚴重限縮言論自由，是政治力干預新聞自由的行為，執政黨應省思關掉一家新聞台將影響民眾接受不同立場的新聞，相當不利於臺灣民主的發展。無國界記者組織(RSF)則表示新聞自由並非無限上綱，須符合民主法治的規範才能有效發揮第四權的效用，權力不該被濫用；由獨立審查機關進行定期審查在民主政體是標準作業流程，並未涉及侵害新聞自由；而臺灣記者在政治高度兩極化、腥羶色、利潤至上的工作環境中掙扎，連帶影響臺灣公眾接受完整不被扭曲資訊的權利，政府必須要為媒體缺乏的新聞倫理與編輯自主負起監督責任。

【第 47-48 題】
教育部YouTube頻道2023年9月推出「0-6歲國家一起養」宣傳廣告片，片中有2名子女的男性拜託媽媽代收訂購的「公仔」包裹，卻被媽媽質疑當爸爸還玩「尪仔」，結果媽媽將費用挪去買「更有用的」育兒用品。許多網友認為此橋段暗示生小孩就必須犧牲自身興趣，且涉及對喜愛動漫公仔族群的歧視。對此，教育部立即下架影片並發表道歉聲明，表示影片本是要鼓勵更多年輕人願意結婚、生育小孩，但因腳本規劃思慮不周使民眾產生疑慮，深表歉意。

【第 49-50 題】
政府為將經濟成長與全民共享，111年7月正式實施「300億元中央擴大租金補貼專案計畫」，全面減輕年輕人、新婚、育兒及弱勢家庭租屋負擔。為擴大照顧，於112年續辦租金補貼2.0，推動多項簡政便民精進措施，如放寬年滿18歲以上的學生族及租屋民眾申請、隨到隨辦、舊戶直接帶入審查不用重新申請、租約無房東身分證號可申請、放寬房屋認定條件等。依據租屋所在地與租客是否有特殊身分等不同條件，提供每戶每月2,000元至8,000元租金補貼，其中單身青年、新婚家庭、育有未成年子女(胎兒)家庭、社會經濟弱勢家庭四類申請人可加碼補助。至113年7月底已受理逾80萬戶，核定補助達60.7萬餘戶，顯示補貼覆蓋率持續擴大，支持民眾減輕租屋負擔的成效顯著。114年起再擴大租金補貼戶數，同時簡化申請流程，由地方政府主責審查，中央負責撥款，落實對全國租屋族的照顧。$r$, $r$hard$r$, 41
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$台灣同志諮詢熱線協會於2024年1月發布《2023台灣跨性別族群生活處境報告》，其中指出「使用公共廁所對許多跨性別者來說，充滿壓力與倍感困擾，32%跨性別者甚至直接選擇憋尿不如廁」。其原因主要是跨性別者無論選擇男廁或女廁，都會遭受社會大眾的質疑或困惑。若要針對前述狀況改善跨性別者的處境，保障跨性別者的多元身分認同，下列措施何者最能發揮效果？$r$, $r$["鼓勵跨性別者使用無障礙廁所，避免遭受他人質疑眼光", "改建部分廁所，設立專門提供跨性別者使用的廁所", "推廣性別平等價值，讓大眾習慣與跨性別者共用廁所", "推動空間去性別化，降低跨性別者選擇廁所的身心壓力"]$r$::jsonb, $r$推動空間去性別化，降低跨性別者選擇廁所的身心壓力$r$, $r$正確答案：(D)推動空間去性別化，降低跨性別者選擇廁所的身心壓力。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$我國媒體對於俄烏戰爭的報導，常見到俄國強勢侵略、烏克蘭奮勇抵抗與多國對其援助、俄羅斯受世界多國制裁等。但臺灣常見之美國CNN與福斯、英國BBC、Sky news等主要媒體的訊息亦有其立場，可能有缺少不同的報導角度，不利於臺灣人研判現勢發展的疑慮。就此反映出現代科技媒體的哪一項問題？$r$, $r$["媒體推播相似報導給閱聽人，部分有價值的公共議題被忽略", "媒體充斥假訊息，讓民眾無法分辨事實以致難以行使近用權", "資訊來源太過侷限，易使主流媒體價值左右公共意見的形成", "有些報導未能被看見，形成數位落差並影響公民參與的機會"]$r$::jsonb, $r$資訊來源太過侷限，易使主流媒體價值左右公共意見的形成$r$, $r$正確答案：(C)資訊來源太過侷限，易使主流媒體價值左右公共意見的形成。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$「多元文化政策」的用意並非只有行為上表示欣賞或尊重群體差異，而是藉由公共政策的資源分配力量，促進不利群體的文化發展與平等參與社會的權利。下列何者最能突顯題文所述的相關政策？$r$, $r$["政府在工業區內興建國際移工宿舍提供移工舒適安全的居住環境", "政府補助社區大學授課鼓勵文史工作者研究社區或部落發展歷史", "政府立法將臺灣各族群自然語言及手語皆納為國家語言並列入中小學課程", "政府透過BOT方式獎勵企業興建具原民風格的渡假村振興觀光產業"]$r$::jsonb, $r$政府立法將臺灣各族群自然語言及手語皆納為國家語言並列入中小學課程$r$, $r$正確答案：(C)政府立法將臺灣各族群自然語言及手語皆納為國家語言並列入中小學課程。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$為了突顯角色特性，在臺灣電影中原住民往往被形塑成愛吃檳榔、愛喝酒、喜歡打赤腳跑步、喜歡彈吉他唱歌，然而並非所有原住民都如電影中所形塑的模樣，有些原住民甚至因為與對原住民的刻板印象不符而被質疑「不像原住民」。下列有關電影劇組對原住民角色設定之敘述，何者正確？$r$, $r$["電影劇組對原住民角色設定帶有種族主義色彩易造成族群衝突", "電影劇組以漢人觀點詮釋原住民角色是對被統治者的文化侵略", "電影中的角色設定可能加深對原住民族的刻板印象造成微歧視", "電影劇組消費原住民族文化以賺取高額報酬刻意製造文化衝突"]$r$::jsonb, $r$電影中的角色設定可能加深對原住民族的刻板印象造成微歧視$r$, $r$正確答案：(C)電影中的角色設定可能加深對原住民族的刻板印象造成微歧視。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$教育部線上辭典因編修年代較早，許多詞條被批評不合時宜，在立委要求下，國教院建立常態性檢修詞條機制，邀集專家學者討論涉及性別平等議題的詞條。例如將外祖父、外祖母、外公、外婆等，加註「今亦稱祖父、祖母、阿公、阿嬤」，不用再有內外之分。但對此稱呼的改變並未能引起共鳴，甚至許多民眾更認為多此一舉。請問造成政府與民眾間的落差，其主要原因可能與下列哪一現象相同？$r$, $r$["原住民族自治法在立院卡關多年遲遲未通過", "民法修正由父母約定從父姓或母姓但仍以父姓居多", "政府積極爭取加入國際組織卻頻頻受到阻礙", "民法設有剩餘財產差額請求權肯定家務勞動"]$r$::jsonb, $r$民法修正由父母約定從父姓或母姓但仍以父姓居多$r$, $r$正確答案：(B)民法修正由父母約定從父姓或母姓但仍以父姓居多。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$大雄為了完成一篇有關社會安全制度的報告，對社區的長者進行訪談，以下是訪談的部分內容：「我已經老了，最近發現走不太動，(甲)幸虧政策提供專業居家與社區照顧、交通接送等措施，真的解決許多問題。而且(乙)政府開辦國民年金制度，讓我不用太擔心未來日常生活的花費。另外，(丙)每月領取低收入戶生活扶助費，日子還算馬馬虎虎過得去！」請問上述(甲)、(乙)、(丙)畫底線處的內容，依序分別是哪一種性質的社會安全制度？$r$, $r$["福利服務、社會保險、社會救助", "社會救助、社會津貼、福利服務", "福利服務、社會保險、社會津貼", "社會救助、福利服務、社會津貼"]$r$::jsonb, $r$福利服務、社會保險、社會救助$r$, $r$正確答案：(A)福利服務、社會保險、社會救助。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$2024年，《華爾街日報》所屬「新聞集團」(News Corp)與人工智慧新創公司OpenAI達成協議，授權OpenAI利用其新聞內容回答用戶的查詢並培訓生成技術，象徵科技和新聞二大領域的歷史性合作，預估5年內交易價值可能超過2.5億美元。新聞集團的執行長表示，與其被無情的科技浪潮推進歷史，新聞業應採取不同做法，此協議代表優質新聞具高價值，當ChatGPT用戶查詢時，將提供資料來源及完整文章連結，OpenAI也可利用專業新聞內容建構大型語言模型。根據題文，下列何者最能說明新聞媒體的所有權及運作特色？$r$, $r$["為求客觀與公正，新聞媒體應避免高度集中化", "傳播媒體是營利事業，在市場競爭中求生存發展", "精進AI的產出技術，可強化媒體再現的不平等", "ChatGPT附有文章連結，置入性行銷影響閱聽人"]$r$::jsonb, $r$傳播媒體是營利事業，在市場競爭中求生存發展$r$, $r$正確答案：(B)傳播媒體是營利事業，在市場競爭中求生存發展。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$為強化職場性騷擾防治機制，我國政府推動《性別工作平等法》修法，修正名稱為《性別平等工作法》。新法於2023年8月公布施行，修法的重點包括：強化雇主防治意識及責任、政府與雇主協力被害人之保護與扶助、處罰性騷擾之負責人、建立公權力介入的外部申訴管道。下列關於此次修法的敘述何者正確？$r$, $r$["雇主需提高性騷擾防治意識，預防公司未來發生類似事件，符合轉型正義", "提供保護扶助管道，讓被害者能有較多資源爭取自身權益，符合分配正義", "最高負責人的權力最大，針對負責人提高罰則符合積極性差別待遇精神", "建立外部申訴管道，以公正程序收集必要資訊，目的在強化程序正義"]$r$::jsonb, $r$建立外部申訴管道，以公正程序收集必要資訊，目的在強化程序正義$r$, $r$正確答案：(D)建立外部申訴管道，以公正程序收集必要資訊，目的在強化程序正義。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$2024年新一屆立法院多了幾位形象近似「網紅」的立委，開直播、拍攝短影音，積極經營社群，將網路上的支持聲量化為選票。立委甲表示：「以前在立法院要搶麥克風，發表意見要靠媒體報導，在可能只有一分鐘的時間內要想辦法發揮得淋漓盡致。現在，我對粉絲有無限話語權，他們對我有信任感、願意花時間聽我完整說出想法，並幫我擴散出去。」立委乙說：「每週固定直播，利用多機拍攝在YT、IG、FB、TikTok共4個平臺放送，比照政論節目開放call-in、接受網友指教，並當場認錯修正，每次約與3,000名網友互動，這是跑攤再用力也很難碰到的選民數。」依據題文資訊，這些利用YT、IG等新型態媒體工具的立委認為其對公共生活參與的影響為何？$r$, $r$["藉由新型媒體工具，讓支持者可突破同溫層效果", "利用使用者的偏好篩選，推播更多元開放的訊息", "數位傳播的即時性，容易出現錯誤與不實的內容", "擴大公共參與人數，強化資訊傳播的速度及範圍"]$r$::jsonb, $r$擴大公共參與人數，強化資訊傳播的速度及範圍$r$, $r$正確答案：(D)擴大公共參與人數，強化資訊傳播的速度及範圍。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$某國舉行地方選舉，其中某縣長候選人認為開票過程有瑕疵，因此提出當選無效之訴，堅持全面驗票，讓真相能水落石出。該縣選委會委任律師表示，若有具體違法事證皆會配合勘驗，不過選務人員皆依照工作手冊辦理選務，縱使有部分人員因便宜行事造成疏失，應不致影響最終選舉結果。下列選項涉及的公平正義議題，何者與題幹不同？$r$, $r$["為減輕家長經濟負擔育兒津貼取消排富條款", "透過非法手段取得的證據在法庭上不得被採納", "入學面試前負責審查的教授與考生私下會面", "評審得知親戚的小孩為考生而申請迴避審查"]$r$::jsonb, $r$為減輕家長經濟負擔育兒津貼取消排富條款$r$, $r$正確答案：(A)為減輕家長經濟負擔育兒津貼取消排富條款。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$2019年，英法等22國大使遞交聯署信函給聯合國人權理事會，呼籲中國停止在新疆以「再教育營」拘押多達上百萬的維吾爾人及其他少數民族穆斯林。中國表示這些機構是「職業技能教育培訓中心」，用來幫助民眾遠離極端主義並重新融入社會，已使新疆人民的幸福感大幅提升。同時中國也表達強烈不滿，反控這些信函枉顧事實，且將人權問題政治化；中國強調新疆事務純屬中國內政，不容任何國家和外部勢力干預。請問中國以主權的何種特點，主張其推動新疆政策的正當性？$r$, $r$["中國主權受國際承認，有權與他國發展平等外交關係", "主權包含了一國對其領土範圍內進行治理的最高權力", "中國依其主權有責任保障新疆民眾的各項公民權利", "中國人民是主權的擁有者，新疆政策應根據中國民意"]$r$::jsonb, $r$主權包含了一國對其領土範圍內進行治理的最高權力$r$, $r$正確答案：(B)主權包含了一國對其領土範圍內進行治理的最高權力。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$為促進原住民族語言保存及發展，財政部關務署擴增「保稅智慧服務平臺」線上申辦作業系統姓名欄位字元數，修正後可容納五十字元，有利於原住民族以傳統名字進行線上申辦。請問該項改變最有助於達成下列何種目的？$r$, $r$["保障不同語言的使用以促進不同群體的文化認同", "使用原住民族傳統名字申辦顯示較高的文化水準", "增加原住民族傳統名字申辦提升原住民自治權利", "即便是不同語言也可以反映相同的社會思維模式"]$r$::jsonb, $r$保障不同語言的使用以促進不同群體的文化認同$r$, $r$正確答案：(A)保障不同語言的使用以促進不同群體的文化認同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$「活女神」(Living Goddess)制度是尼泊爾傳統文化的重要組成部分，由3到7歲的女童經過嚴苛篩選過程脫穎而出，便可成為被眾人景仰的童女神。一旦被選為童女神必須放棄童年生活，不能輕易流露感情，也不能進行教育與同儕相處。人權組織提出此制度可能使兒童與婦女人權遭受侵害，使這項傳統面臨挑戰。若從人權角度詮釋活女神制度是否應該廢除，以下說法何者最正確？$r$, $r$["不應該，我們必須從它者文化脈絡中理解活女神制度，並給予尊重", "不應該，各國文化應受到絕對的保障，儘管是人權組織也不應干涉", "應該，各國文化雖應受到尊重，但活女神制度已侵害基本人權價值", "應該，活女神制度為東方的落後傳統不能與時俱進，因此應該廢除"]$r$::jsonb, $r$應該，各國文化雖應受到尊重，但活女神制度已侵害基本人權價值$r$, $r$正確答案：(C)應該，各國文化雖應受到尊重，但活女神制度已侵害基本人權價值。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$根據健保署統計，臺灣民眾每年平均看病15次，遠高於其他經濟合作暨發展組織(OECD)國家2～3倍。為了避免浪費醫療資源，健保署藉由調整健保部分負擔，讓民眾建立「分級醫療與費用」的意識，呼籲病情穩定的慢性病人前往基層診所就診，讓大型醫院回歸照顧急重症、難治、罕見疾病的角色，使分級醫療得以徹底實施，同時提醒國人珍惜健保資源。對於健保的爭議、政府對健保的改革及民眾責任的說明，下列何者較不適當？$r$, $r$["政府調整健保部分負擔，降低民眾看病次數，是為達到健保公平性", "健保收費雖採量能負擔原則，但對民眾的服務不因繳費多寡而有不同", "健保落實分級醫療制度，可減少醫療資源浪費，符合健保效率性", "政府對健保的改革有助於確保健保的永續性，是政府責任性的展現"]$r$::jsonb, $r$政府調整健保部分負擔，降低民眾看病次數，是為達到健保公平性$r$, $r$正確答案：(A)政府調整健保部分負擔，降低民眾看病次數，是為達到健保公平性。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$一篇文章指出，臺灣雖在2014年通過《身心障礙者權利公約施行法》，但在社會上仍有許多誤解聲浪，認為精神疾病是免死金牌，尤其在新聞事件的推波助瀾，加上精神病患群體鮮少能在媒體上發聲，更出現許多諸如「最好那麼剛好每個殺人犯都精神疾病」「應該在離島建個療養院，把有病的通通送過去治療」等言論。但事實上多數時候媒體誇大了精神疾病患者的暴力行為，從過去資料已知只有3-5%的暴力舉動是由精神疾病所犯下，精神疾病並非重大暴力行為的主要原因，精神疾病患者在外面遊蕩就會發生殺人犯罪可說是微乎其微。下列哪一項陳述最符合以上節錄文章的意旨？$r$, $r$["閱聽人應對於媒體內容的真實性加以檢證", "商業媒體總是以節目的收視率為優先考量", "媒體再現形塑人們對少數群體的刻板印象", "新聞媒體的報導顯示數位落差所造成參與不平等"]$r$::jsonb, $r$媒體再現形塑人們對少數群體的刻板印象$r$, $r$正確答案：(C)媒體再現形塑人們對少數群體的刻板印象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$小倫正在製作關於我國去除不平等與社會安全制度的相關專題報告，發現我國政府為了達成實質平等與分攤風險而採取某些政策。請問下列何項政策不符合？$r$, $r$["各項選舉均設婦女保障名額以維護婦女參政權", "施行全民健康保險強制全體國民皆須納入保險", "提供經費補助促進新住民學習語文或職業技能", "規定須具身心障礙身分才可擔任公益彩券經銷商"]$r$::jsonb, $r$各項選舉均設婦女保障名額以維護婦女參政權$r$, $r$正確答案：(A)各項選舉均設婦女保障名額以維護婦女參政權。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$某國的在野黨召開記者會，檢舉政府用大把經費購買數位廣告時，標案的評選過程有爭議情事發生，同時政府的廣告並沒有誠實揭露是由政府出資，形成將經過濾美化的政策資訊、偏頗的執政成績透過媒體包裝為新聞報導傳遞給人民。針對上述現象，下列何項分析最正確？$r$, $r$["政府購買數位廣告金額年年攀升，可見數位行銷為當前主流", "在野黨聚焦於政府購買數位廣告對象的不公，無關經費高低", "在野黨批評政府的廣告行銷政策效果不佳，無法帶風向", "在野黨質疑政府獨厚特定媒體，並進行政策置入性行銷"]$r$::jsonb, $r$在野黨質疑政府獨厚特定媒體，並進行政策置入性行銷$r$, $r$正確答案：(D)在野黨質疑政府獨厚特定媒體，並進行政策置入性行銷。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$許多縣市因應少子化推出發放「生育津貼」作為獎勵生育的方式，某縣市生育津貼發放以「合法婚姻關係」的存在為限，此規定似有隱藏歧視，引發社會大眾批評。下列相關評論，何者最符合以平等權的角度詮釋？$r$, $r$["有合法婚姻關係存在才發放生育津貼，將使社會資源有效運用", "鼓勵合法婚姻才是合理的差別待遇，此規範的訂定將有助實現公平正義", "發放生育津貼最主要目的是鼓勵生育，與生育者是否結婚並無相關", "處境較不利的原住民更需福利資源，不能以結婚與否作為發放津貼標準"]$r$::jsonb, $r$發放生育津貼最主要目的是鼓勵生育，與生育者是否結婚並無相關$r$, $r$正確答案：(C)發放生育津貼最主要目的是鼓勵生育，與生育者是否結婚並無相關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$在許多國家，社會不鼓勵女孩上學，女孩也缺乏足夠的資源與管道獲得基本的教育。聯合國將10月11日訂為「國際女童日」，盼能幫助全世界女童終止不平等對待、實現應有權利。2014年諾貝爾和平獎得主馬拉拉也表示，他曾遇過許多保守份子質疑「為何女孩需要上學？」但人們更應在意的其實是「為什麼女孩不應該上學？」上述文字強調「各國應如何對待女童」的精神，與以下何者最接近？$r$, $r$["建築法規定學校、車站等場所男女廁比例不得低於一比五", "民事法規定修正允許相同性別二人可比照異性戀者締結婚姻", "原住民族可選擇在身分證件上單列族名不必侷限於中文姓名", "公共建築未依法設置身心障礙設施則不予以核發建築執照"]$r$::jsonb, $r$民事法規定修正允許相同性別二人可比照異性戀者締結婚姻$r$, $r$正確答案：(B)民事法規定修正允許相同性別二人可比照異性戀者締結婚姻。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$文化部宣布，2025年「文化幣」文化禮金向下扎根，除了繼續發給16至22歲青年每人1200點，更推出13至15歲青少年試辦計畫，每人可領取600點，只要是符合出生日期資格的小六生也能領取文化禮金，可用於看表演、看展覽、看國片、買書等藝文消費折抵。請問政府發放文化幣與下列哪一社會安全項目最為相似？$r$, $r$["地方政府為減緩少子化針對新生兒父母發給3萬元生育津貼", "因經濟不景氣被公司資遣的職員向勞工保險局申請失業給付", "地方政府每月發給年長者社福點數用於扣點搭乘大眾交通運輸工具", "因地震導致房屋毀損、不堪居住的民眾向政府申請災害救助金"]$r$::jsonb, $r$地方政府每月發給年長者社福點數用於扣點搭乘大眾交通運輸工具$r$, $r$正確答案：(C)地方政府每月發給年長者社福點數用於扣點搭乘大眾交通運輸工具。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$2021年，美國聯邦參、眾議院外交委員會主動發起連續48小時的社群媒體跨國串聯活動，以主題標籤「#LetTaiwanHelp」籲請世界衛生組織(WHO)邀請臺灣出席世界衛生大會(WHA)。雖有超過50國、250多位國會領袖、議員、跨國議會組織及高階官員等國際友人熱烈響應支持，但我國仍無法出席WHA。針對這個狀況的解讀，何者符合我國國家主權現況及國際處境？$r$, $r$["我國若秉持務實外交放棄國名堅持應可順利參與WHA", "各國的支持代表我國的法理主權和事實主權呈現契合狀態", "國際組織的決策結果常使會員國必須妥協國家主權的退讓", "國際大國間的角力常會影響國際組織的運作與功能"]$r$::jsonb, $r$國際大國間的角力常會影響國際組織的運作與功能$r$, $r$正確答案：(D)國際大國間的角力常會影響國際組織的運作與功能。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$內容農場(content farm)是指為了牟取商業利益或出於控制輿論、帶風向等特殊立場，快速生產大量網路文章來吸引流量的網站。有批評指出，由於內容農場的主要目的在衝流量，而不在於內容的準確性或可讀性，故內容農場中的文章多半素質低劣，不具參考價值，甚至還有許多廣告連結，因為這些都是內容農場的收入來源。這類網站常宣傳保健謠言害人不淺、傳播虛假新聞製造恐慌、隨意盜取他人心血作品……。請問下列關於題文的解釋何者正確？$r$, $r$["內容農場會在標題寫出內文重點以吸引讀者點入連結觀看", "內容農場的文章似假似真並廣為散布容易成為謠言的溫床", "內容農場的文章容易形塑同溫層加深不同群體間的隔閡", "內容農場透過演算法過濾特定立場觀點進而產生資訊濾泡"]$r$::jsonb, $r$內容農場的文章似假似真並廣為散布容易成為謠言的溫床$r$, $r$正確答案：(B)內容農場的文章似假似真並廣為散布容易成為謠言的溫床。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$政府為保障原住民族土地利用，在《原住民族基本法》中規定原住民族的諮商同意權，並訂定《諮商取得原住民族部落同意參與辦法》，但卻在臺東知本光電案、亞泥案等出現許多侵害原住民權利的規定。有立委指出，開發案在許可開發前就應與部落進行諮商的工作，而非定案了才來和族人報告並要求其投票同意，這樣反而是侵害部落決策與自主，原民會應研議修法。題文中立委提出質疑的觀點，若以正義的角度來分析，與下列何者的正義觀相同？$r$, $r$["總統對於早期對原住民族權利的侵害代表政府公開道歉", "政府徵收土地的過程要依法召開聽證會以符合正當程序", "政府調查當年核廢料貯存蘭嶼的決策過程並對居民補償", "政府開徵囤房稅讓有空房卻不住不租的民眾負擔高賦稅"]$r$::jsonb, $r$政府徵收土地的過程要依法召開聽證會以符合正當程序$r$, $r$正確答案：(B)政府徵收土地的過程要依法召開聽證會以符合正當程序。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$有感於「長輩群組」中錯誤資訊氾濫，一名民間工程師開發了一款對話機器人「美玉姨」(「每」當「遇」到謠言的諧音)。民眾只須將機器人加入通訊軟體群組中，機器人便會在民眾收到訊息後，將訊息與資料庫內容進行比對，偵測哪些訊息屬於假訊息，並即時提供相關資訊闢謠，使錯誤資訊得以被即時更正，避免更多民眾接受到錯誤資訊。下列有關「美玉姨」對話機器人之敘述，何者正確？$r$, $r$["政府透過科技資訊改善假訊息氾濫之狀況", "透過公私協力可有效解決假訊息氾濫問題", "該機器人可有效解決城鄉間的數位落差", "該機器人主要在解決假訊息造成的社會問題"]$r$::jsonb, $r$該機器人主要在解決假訊息造成的社會問題$r$, $r$正確答案：(D)該機器人主要在解決假訊息造成的社會問題。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$美國政治哲學家羅爾斯(John Rawls)提出，建立社會基本制度的指導原則是「正義」原則。追求社會的公平正義，是為了促進個人及群體權利的實質平等，而政府存在的目的之一，就是要維護公平正義的社會。下列何項政策符合羅爾斯的「正義論」？$r$, $r$["為防民眾遭拐賣至柬埔寨，警察在機場出境大廳向民眾宣導", "為尊重喪失意思能力的高齡者，依其先前的意願決定未來的監護人", "為照顧長者、孕婦與行動不便者，設置無障礙專用購票窗口", "為鼓勵民眾搭乘大眾運輸，政府提供全時段票價優惠"]$r$::jsonb, $r$為照顧長者、孕婦與行動不便者，設置無障礙專用購票窗口$r$, $r$正確答案：(C)為照顧長者、孕婦與行動不便者，設置無障礙專用購票窗口。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$為了保障勞工生活，政府辦理勞工保險，提供生育、傷病、職災醫療、失能、老年、死亡等給付。據勞保局公布，近幾年來勞工保險基金持續收不抵支、逆差更是持續擴大，估計2025年保費收入達5168億餘元、給付金額卻突破6017億餘元，收不抵支約849億元。依最新勞工保險普通事故精算報告指出，若不啟動年金改革，勞工保險基金則會在2028年破產。勞動部長接受媒體專訪時表示，會用政府負最後支付責任的態度面對勞保問題。關於勞工保險制度的說明和問題，下列何者正確？$r$, $r$["勞工保險制度全部依賴政府的收入來源支應", "此制度是針對65歲以上退休民眾所設計的保險", "此制度透過強制性投保以保障勞工經濟安全", "勞工保險破產原因是因為要支付高額就醫費用"]$r$::jsonb, $r$此制度透過強制性投保以保障勞工經濟安全$r$, $r$正確答案：(C)此制度透過強制性投保以保障勞工經濟安全。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$某新聞學者指出，我國報章媒體在威權時代作為當權者的傳聲筒，受到政府嚴格管制，沒有發表異議的權利。經過公民社會長期努力，政治威權遭到破除，取而代之的卻是「市場的威權」，新聞與廣告之間的界限愈來愈模糊。媒體受到商業力量左右，與特定商業集團的利益為伍，甚至進一步成為政商聯盟的一環。掌握媒體的人操弄了輿論的方向，篩選什麼能被看見或不能被看見。漸漸地，閱聽大眾不再是「公民」，而成為媒體眼中的「消費者」。請問題文中「市場的威權」最可能展現在何種現象上？$r$, $r$["新聞室的社會化", "媒體再現不平等", "同溫層效應", "置入性行銷"]$r$::jsonb, $r$置入性行銷$r$, $r$正確答案：(D)置入性行銷。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$隨著網路普及與社群媒體興起，民眾容易被宣稱神奇療效的誇大廣告所吸引。某公民團體致力於衛生保健方面的倡議，其在政府資料開放平臺(data. gov. tw)進行檢索，查詢到多筆2024年各地方政府衛生局針對食品、藥品、醫療器材及化妝品違規廣告遭受處罰案件的統計資料。請問下列何者最有可能是該平臺對公共生活帶來的影響？$r$, $r$["協助民眾了解商品的實際療效", "阻止廠商以公開資料規避懲罰", "民眾藉此監督公部門執法情形", "避免廠商透過演算法投放廣告"]$r$::jsonb, $r$民眾藉此監督公部門執法情形$r$, $r$正確答案：(C)民眾藉此監督公部門執法情形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$為遏止酒駕，立法院於2022年1月三讀通過《道路交通管理處罰條例》、《刑法》及《陸海空軍刑法》部分條文修正草案，對酒駕者擴增處罰範圍、延長對累犯的處罰期限，也增訂得併科罰金的規定。而在修法前，法務部曾邀集交通部及內政部討論是否針對屢次酒駕者一律入監矯正或提高行政罰並持續加強取締等。有關此次修法及其程序所欲維護的正義目的，下列敘述何者正確？$r$, $r$["以入監矯正方式處罰酒駕累犯是期待以匡正正義來糾正錯誤", "將屢次酒駕者一律入監矯正，是達到預防錯誤的實質平等", "法務部邀請其他部會研擬修法方向是符合分配正義的合理性", "政府擴增處罰範圍、增訂併科罰金是為矯正錯誤維護程序正義"]$r$::jsonb, $r$以入監矯正方式處罰酒駕累犯是期待以匡正正義來糾正錯誤$r$, $r$正確答案：(A)以入監矯正方式處罰酒駕累犯是期待以匡正正義來糾正錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$2021年4月發生太魯閣號列車脫軌事故，很多媒體在事故剛發生那幾天大肆報導罹難者的生前故事，甚至特寫罹難者家屬哀號、痛哭之類的情緒反應，引發許多民眾不滿。下列何者最有可能是民眾對於媒體報導方式不滿的原因？$r$, $r$["媒體報導未呈現避難資訊、物資救援等重要訊息", "媒體報導塑造事故罹難者家屬崩潰痛哭的刻板印象", "媒體為爭搶收視率以煽情的內容渲染大眾情緒", "媒體聚焦報導罹難者故事忽略政府應負的責任"]$r$::jsonb, $r$媒體為爭搶收視率以煽情的內容渲染大眾情緒$r$, $r$正確答案：(C)媒體為爭搶收視率以煽情的內容渲染大眾情緒。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$課堂中老師以右圖解釋權利平等與公平正義的關聯，並請同學舉實例描述公平正義與群體權利的關係。請問下列何項描述最能符合「圖2」所呈現的精神與意涵？$r$, $r$["《身心障礙者權益保障法》規定公家機關與民間企業定額進用身障者，保障其於工作職場享有特權不被歧視", "行政院通過《人工生殖法》修正草案擴大適用同婚伴侶、單身女性及代理孕母，以保障其家庭權", "《原住民族教育法》訂定原住民學生透過母語認證加分優待與名額外加的升學方式，以改善原住民族的平權地位", "《司法院釋字第748號解釋施行法》明定相同性別二人得成立具有親密及排他性之永久結合關係，以保障其婚姻平等權"]$r$::jsonb, $r$《原住民族教育法》訂定原住民學生透過母語認證加分優待與名額外加的升學方式，以改善原住民族的平權地位$r$, $r$正確答案：(C)《原住民族教育法》訂定原住民學生透過母語認證加分優待與名額外加的升學方式，以改善原住民族的平權地位。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$依《紀念日及節日實施辦法》，具法定原住民身分之學生，得就原住民族委員會公告其所屬族群歲時祭儀擇1日放假。然而僅1日的假期長度，遠不能符合真實需求。而許多族群、宗教有重要祭典或活動，學生要參與通常只能請事假。政治大學在2023年首創增訂多元文化假，並增加歲時祭儀假至5天。臺灣大學亦於2024年正式通過請假辦法修正，將歲時祭儀假增為每學期至多4天，另也新增每學期至多2天的多元文化假，不限自身所屬族群。有關「多元文化假」的目的，下列敘述何者正確？$r$, $r$["透過參與特定族群的傳統節慶能有效強化特定族群的優勢地位", "參與自身族群的傳統節慶有助於加強自身文化歸屬感，形塑其文化認同", "參與不同族群的傳統節慶有助於區別我者與他者，形塑不同的身分認同", "參與自身族群的傳統節慶能有效提升國家認同度以降低歧異性"]$r$::jsonb, $r$參與自身族群的傳統節慶有助於加強自身文化歸屬感，形塑其文化認同$r$, $r$正確答案：(B)參與自身族群的傳統節慶有助於加強自身文化歸屬感，形塑其文化認同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$新喀里多尼亞(Nouvelle-Calédonie)位於澳洲和斐濟之間，是法國目前在海外的領土之一。2021年舉辦最後1次獨立公投，反對獨立的票數高達有效票96.5%，但投票率僅43.9%。該地雖然經過三次公投皆表示留在法國、不獨立，然而以當地原住民卡納克族(Kanak)為主的獨立派依舊保有支持勢力。時任法國總統馬克宏表示：「一段變遷時期正要展開，我們不再囿於贊成或反對二選一，而是必須打造共同的計畫，同時也承認和尊重每個人的尊嚴。法國變得更美好，因為新喀里多尼亞已決定留在法國。」從新喀里多尼亞的公投事件，檢視國家主權與人民生活的關係，下列敘述何者最為正確？$r$, $r$["馬克宏的共同計畫並不強調成員須有特定血緣文化身分", "獨立公投未通過代表法國對新喀里多尼亞不具事實主權", "投票率未過半讓法國統治難具正當性但不具合法性", "基於主權在民以民主程序影響政府政策與對外關係"]$r$::jsonb, $r$馬克宏的共同計畫並不強調成員須有特定血緣文化身分$r$, $r$正確答案：(A)馬克宏的共同計畫並不強調成員須有特定血緣文化身分。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$媒體近用權包括「接近權」與「使用權」，是指在人人享有主張和發表意見的自由權利之下，能擁有「接近和使用媒體的權利」。下列何者較符合「媒體近用權」的敘述？$r$, $r$["更正權：電視政論節目提供「當事人澄清專線」給予及時修正的機會", "答辯權：知名藝人訪談言論被新聞媒體畫錯重點要求刊登道歉啟事", "接近權：政府製作外語廣播節目提供資訊或現況，一解在臺移工的鄉愁", "使用權：民眾可自製影片提供給媒體播放或在公民新聞平臺擔任記者"]$r$::jsonb, $r$使用權：民眾可自製影片提供給媒體播放或在公民新聞平臺擔任記者$r$, $r$正確答案：(D)使用權：民眾可自製影片提供給媒體播放或在公民新聞平臺擔任記者。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$「月經貧窮」(Period Poverty)指女性無法負擔生理用品費用且缺乏生理用品，因而身處劣勢的現象。許多低度開發國家的女孩因無法負擔或難以取得生理用品，導致生理疾病及心理健康、減損受教育機會。然而月經貧窮的爭議並非僅發生在低度開發國家，許多歐洲國家將女性生理用品視為「奢侈品」而課徵較高額的稅率，造成部分女性無法負擔生理用品。臺灣有團體呼籲衛生棉等女性生理用品也應與其他民生必需品相同免徵營業稅，而蘇格蘭議會已於2020年11月通過《生理期用品免費供應法》，規定地方政府有法律義務，以方便及有尊嚴的方式免費提供生理用品給任何有需要的人。根據題文，國內呼籲衛生棉免稅的團體所提出之主張與下列何種公平正義的思考最相關？$r$, $r$["分配正義", "程序正義", "形式平等", "實質平等"]$r$::jsonb, $r$形式平等$r$, $r$正確答案：(C)形式平等。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$2018年底我國舉行公民投票，其中有關同性婚姻的提案在社群媒體上引發熱議。許多支持同性婚姻的網友在個人臉書上熱切分享公投相關資訊，但結果出爐後，相關提案卻以懸殊差距未獲通過。不少網友紛紛在社群平臺表示「太不可思議了」、「無法想像反同的人有這麼多」。請問下列何者最可能為支持同婚的網友感到詫異的原因？$r$, $r$["媒體老闆好惡立場影響新聞製播", "假新聞氾濫造成年輕世代之誤解", "同溫層效應使社會全貌難以呈現", "近用科技機會不同造成數位落差"]$r$::jsonb, $r$同溫層效應使社會全貌難以呈現$r$, $r$正確答案：(C)同溫層效應使社會全貌難以呈現。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$2024年6月德國新《國籍法》生效後，入籍程序簡化、讓外國人更易入籍。對於新的《國籍法》，德國總理蕭茲(Olaf Scholz)表明支持態度，他曾發言表態：「長期在德國生活和工作的人，應該成為我們國家的一份子，擁有所有相應的權利和責任。」新法囊括不少吸引移民、促進融合的內容，例如入籍申請者可擁有雙重國籍、取消客工和契約工原本入籍測試中的德語書寫能力筆試。但欲入籍者需承諾遵守德國《基本法》所規定的自由和民主的基本秩序，有種族主義、反猶太主義或仇外心理紀錄的人無法入籍，任何不認真履行及遵守「承諾德國特殊歷史責任」者，其德國護照將會被撤銷。根據題文，下列敘述何者正確？$r$, $r$["外籍人士即使取得德國護照，其不具備國民身分，公民權利保障亦不完備", "新法放寬外籍人士領取德國護照的程序，透過義務履行及遵守條件，有助於強化公民的國家認同", "德國《國籍法》企圖以「承諾德國特殊歷史責任」的條款，實行族群同化", "撤銷有傳播反猶仇恨言論之歸化國民的護照，為主權對外發生效力的展現"]$r$::jsonb, $r$新法放寬外籍人士領取德國護照的程序，透過義務履行及遵守條件，有助於強化公民的國家認同$r$, $r$正確答案：(B)新法放寬外籍人士領取德國護照的程序，透過義務履行及遵守條件，有助於強化公民的國家認同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$一篇文章中提到，「媒體可以改變大眾的消費習慣，為市場帶來龐大的利益；可以改變一場選舉的結果，干預整個國家的政策；更重要的是，它能操控社會群體的思想。」某資深記者在一場演講亦點出媒體的特性：記者的工作其實就在做輿論製造，在輿論製造的時代，從「真相」轉變到「資訊」，中間受到很多角力的影響，網軍只是一部分，還有記者、公關、行銷、政府、黑道、幕僚、企業……等等的參與。所有經過人們篩選、包裝的內容沒有所謂的「絕對客觀」，傳遞資訊的過程頂多只有「相對客觀」，不能期待新聞是絕對的公平與客觀。題文中對媒體問題的描述，下列何項推論不正確？$r$, $r$["資訊產製過程有守門人介入而影響", "新聞室社會化將導致資訊難以中立", "意見領袖會透過帶風向來影響輿論", "媒體再現的內容往往難有監督機制"]$r$::jsonb, $r$媒體再現的內容往往難有監督機制$r$, $r$正確答案：(D)媒體再現的內容往往難有監督機制。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$2025年「臺北最HIGH新年城跨年晚會」在舞台搭建過程中發生重大工安意外，一名工人從15公尺高墜落、不幸身亡，臺北市社會局前往慰問家屬，致贈15萬元急難救助，並提供必要協助。下列何者最接近臺北市社會局作為的立場？$r$, $r$["社會局提供急難救助的財源是由投保人與政府共同分擔", "是針對社會處境不利者提供社會救助，並予以經濟協助", "依據風險分攤原則，由民眾共同負擔死亡工人一家所需", "保障死亡工人財產權，維護其一家人能有尊嚴的生活"]$r$::jsonb, $r$是針對社會處境不利者提供社會救助，並予以經濟協助$r$, $r$正確答案：(B)是針對社會處境不利者提供社會救助，並予以經濟協助。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$因為新冠疫情的緣故，民眾接觸數位應用的頻率提高，也感受到數位應用的優點。政府為了落實防疫，許多服務改為線上，但對不擅長上網的長輩來說是一大挑戰。根據壯世代教科文協會的調查指出，有近4成的長輩認為自身的數位能力因疫情期間有大幅度的進步。不過儘管長輩樂意學習數位化工具，但許多線上平臺的操作複雜、介面字體過小、主視覺顏色過多，造成長者使用上的困難。根據題文內容，請問下列何者與其最相關？$r$, $r$["科技發展帶來便利性卻也帶來數位運用上的落差", "民眾因疫情對數位應用上手並皆已消彌數位落差", "資訊的生產者因立場不同往往都會有不同的觀點", "科技發展民眾運用媒體近用以呈現多元價值觀點"]$r$::jsonb, $r$科技發展帶來便利性卻也帶來數位運用上的落差$r$, $r$正確答案：(A)科技發展帶來便利性卻也帶來數位運用上的落差。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$根據題文，哪一個說法最符合反向歧視論者的觀點？$r$, $r$["積極性平權措施違反程序正義因此不能被正當化", "優勢群體的自我發展機會不因差別待遇而受限制", "公平正義的對待方式應根據不同人的身分而不同", "比起積極性平權措施形式平等的考慮標準更合理"]$r$::jsonb, $r$比起積極性平權措施形式平等的考慮標準更合理$r$, $r$正確答案：(D)比起積極性平權措施形式平等的考慮標準更合理。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$從「反向歧視」的定義推測，下列何者較不會被批判為「反向歧視」的情況？$r$, $r$["身心障礙者定額進用排擠其他求職者機會", "地方民意代表的婦女保障名額使男性落選", "原住民各族語言仍未能加入捷運到站廣播", "大學升學加分制度導致未加分的學生落榜"]$r$::jsonb, $r$原住民各族語言仍未能加入捷運到站廣播$r$, $r$正確答案：(C)原住民各族語言仍未能加入捷運到站廣播。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$若以羅爾斯正義論的角度分析美國最高法院認定違憲的理由，下列何者最適切？$r$, $r$["教育平權措施限制白人的教育權，違反自由平等原則", "該措施降低其他族群入學機會，不符合機會均等原則", "就處境不利之非裔與拉丁裔給予優待，符合差異原則", "大學優待入學的標準前後不一，不符合公平正義原則"]$r$::jsonb, $r$該措施降低其他族群入學機會，不符合機會均等原則$r$, $r$正確答案：(B)該措施降低其他族群入學機會，不符合機會均等原則。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$題文中審查換照的「主管機關」應是指下列何者？$r$, $r$["消費者文教基金會", "公平交易委員會", "數位發展部", "國家通訊傳播委員會"]$r$::jsonb, $r$國家通訊傳播委員會$r$, $r$正確答案：(D)國家通訊傳播委員會。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$題文中無國界記者組織(RSF)對此事件的看法與下列何項說法最為接近？$r$, $r$["秉持新聞自由精神，媒體應為當前的媒體亂象負起全部責任", "某新聞臺換照未通過，代表臺灣第四權應發揮的社會功能不彰", "若媒體報導嚴重損害公共利益，其新聞自由應受到適當限制", "為改善臺灣媒體環境，新聞產製流程應由政府進行最後把關"]$r$::jsonb, $r$若媒體報導嚴重損害公共利益，其新聞自由應受到適當限制$r$, $r$正確答案：(C)若媒體報導嚴重損害公共利益，其新聞自由應受到適當限制。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$關於題文內容所呈現的衝突與權利的關係說明，以下何者最為符合？$r$, $r$["社會民意干預媒體商業活動的程度拿捏", "如何才是保障民眾知的權利之不同看法", "媒體內部中新聞工作者與企業主的對立", "新聞自由權與言論自由保障的孰重孰輕"]$r$::jsonb, $r$如何才是保障民眾知的權利之不同看法$r$, $r$正確答案：(B)如何才是保障民眾知的權利之不同看法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$題文中的宣傳廣告遭批評用輕視的眼光來看待不同族群，此問題與下列何種概念最為相符？$r$, $r$["我族中心主義", "文化相對主義", "多元文化主義", "文化霸權主義"]$r$::jsonb, $r$我族中心主義$r$, $r$正確答案：(A)我族中心主義。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$根據題文內容，下列敘述何者正確？$r$, $r$["影片內容能讓民眾釐清家務輕重緩急，有利文化學習與傳承", "看似沒問題的玩笑或言語可能會形成對他人僵化的刻板印象", "教育部製作該廣告宣傳少子化政策，有助於消除文化位階", "文化歧視是文化接觸會正常發生的現象，接受差異才能共存"]$r$::jsonb, $r$看似沒問題的玩笑或言語可能會形成對他人僵化的刻板印象$r$, $r$正確答案：(B)看似沒問題的玩笑或言語可能會形成對他人僵化的刻板印象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 48, $r$行政院推動「300億元中央擴大租金補貼專案計畫」的理念與下列哪一種社會安全制度最相似？$r$, $r$["提供急難受災者經濟援助", "調高農民保險的給付金額", "增加婦女生育的育兒補助", "針對低收入戶的急難救助"]$r$::jsonb, $r$增加婦女生育的育兒補助$r$, $r$正確答案：(C)增加婦女生育的育兒補助。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 48);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 49, $r$根據題文，租屋補貼依據租屋所在地與租客是否有特殊身分等不同條件，提供不同金額的租金補貼，其中單身青年、新婚家庭、育有未成年子女家庭、社會經濟弱勢家庭可加碼補助。此種差別待遇是為了實現何種平等？$r$, $r$["法律之前的形式平等", "制度層面的特別權利", "生活條件的實質平等", "匡正及程序正義平等"]$r$::jsonb, $r$生活條件的實質平等$r$, $r$正確答案：(C)生活條件的實質平等。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 49);
