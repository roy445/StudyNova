import { createHash, randomBytes } from "node:crypto";

/**
 * StudyNova AI – 統一錯誤代碼系統
 *
 * 每一個錯誤都有專屬代碼，格式：SN-<類別>-<編號>
 *  - 已文件化的錯誤：使用 ERROR_CATALOG 中的固定代碼（可在 docs/ERROR_CODES.md 查詢）
 *  - 其餘動態錯誤：依訊息內容推導出穩定且唯一的代碼（同樣訊息永遠得到同樣代碼）
 *
 * 錯誤永遠不會洩漏 API Key / Token / Cookie / SQL / 伺服器路徑。
 */

export type ErrorCategory =
  | "AUTH"
  | "ACCT"
  | "REQ"
  | "PERM"
  | "QUOTA"
  | "NOVA"
  | "AI"
  | "FILE"
  | "WEEK"
  | "SOCIAL"
  | "CHAL"
  | "PK"
  | "ADMIN"
  | "NOTIF"
  | "LEARN"
  | "VERSION"
  | "RATE"
  | "NF"
  | "CONF"
  | "SYS";

export type ErrorDef = {
  code: string;
  status: number;
  category: ErrorCategory;
  message: string;
  hint: string;
};

function def(code: string, status: number, category: ErrorCategory, message: string, hint: string): ErrorDef {
  return { code, status, category, message, hint };
}

/** 已文件化的錯誤代碼（docs/ERROR_CODES.md 會完整列出） */
export const ERROR_CATALOG = {
  /* ---------------------------------------------------------- AUTH 1xxx */
  AUTH_REQUIRED: def("SN-AUTH-1001", 401, "AUTH", "請先登入", "你的登入狀態已失效，請重新登入後再試一次。"),
  AUTH_INVALID_CREDENTIALS: def("SN-AUTH-1002", 401, "AUTH", "NOVA ID／Email 或密碼不正確", "請確認大小寫是否正確；忘記密碼可使用「忘記密碼」重設。"),
  AUTH_ACCOUNT_BLOCKED: def("SN-AUTH-1003", 401, "AUTH", "此帳號已被停用", "請透過「回報問題」聯絡管理員了解原因。"),
  AUTH_SESSION_EXPIRED: def("SN-AUTH-1004", 401, "AUTH", "登入階段已過期", "為了保護你的資料，登入超過 14 天會自動失效，請重新登入。"),
  AUTH_EMAIL_TAKEN: def("SN-AUTH-1005", 409, "AUTH", "此 Email 已註冊", "請直接登入，或使用「忘記密碼」重設密碼。"),
  AUTH_NOVAID_GENERATE_FAILED: def("SN-AUTH-1006", 409, "AUTH", "NOVA ID 產生失敗", "這是極少見的情況，請重新送出註冊。"),
  AUTH_RESET_TOKEN_INVALID: def("SN-AUTH-1007", 400, "AUTH", "重設連結無效或已過期", "重設連結 30 分鐘內有效且只能使用一次，請重新寄送重設郵件。"),
  AUTH_RESET_TOKEN_USED: def("SN-AUTH-1008", 400, "AUTH", "重設連結已被使用", "請重新寄送一組新的重設郵件。"),
  AUTH_PASSWORD_WRONG: def("SN-AUTH-1009", 400, "AUTH", "目前密碼不正確", "請重新輸入目前的密碼；若已忘記請登出後使用忘記密碼。"),
  AUTH_OWNER_PROTECTED: def("SN-AUTH-1010", 400, "AUTH", "擁有者帳號不可自行刪除", "請先將擁有者權限轉移給其他管理員。"),
  AUTH_ACCOUNT_DELETED: def("SN-AUTH-1011", 401, "AUTH", "此帳號已遭到刪除", "此帳號不可申訴；如需使用 StudyNova，請重新註冊新的帳號。"),
  AUTH_USAGE_RULES_REQUIRED: def("SN-AUTH-1012", 403, "AUTH", "請先閱讀並同意最新使用規章", "完成閱讀與同意後即可繼續使用 StudyNova。"),
  AUTH_TERMS_UPDATE_REQUIRED: def("SN-AUTH-1013", 409, "AUTH", "條款版本已更新", "請重新載入最新條款並完成同意。"),
  AUTH_REGISTRATION_CLOSED: def("SN-AUTH-1014", 403, "AUTH", "目前暫停新會員註冊", "StudyNova 暫時沒有開放新的會員註冊，請稍後再回來看看。"),
  AUTH_REGISTRATION_INVALID_TERMS: def("SN-AUTH-1015", 400, "AUTH", "註冊條款確認資料無效", "請重新閱讀目前版本的註冊條款並勾選同意後再送出。"),
  AUTH_REGISTRATION_NAME_INVALID: def("SN-AUTH-1016", 400, "AUTH", "顯示名稱不符合規範", "請移除不雅文字、聯絡方式或過長內容後再試。"),
  AUTH_REGISTRATION_CREATE_FAILED: def("SN-AUTH-1017", 500, "AUTH", "建立帳號失敗", "請稍後再試；若重試仍失敗，請提供錯誤代碼與追蹤編號。"),
  AUTH_LOGIN_LOCKED: def("SN-AUTH-1018", 429, "AUTH", "登入失敗次數過多，帳號已暫時鎖定", "請稍後再試；若忘記密碼，請使用「忘記密碼」重設。"),
  AUTH_EMAIL_INVALID: def("SN-AUTH-1019", 400, "AUTH", "Email 格式不正確", "請確認 Email 沒有空格、連續的點或缺少網域後綴。"),
  AUTH_EMAIL_DOMAIN_TYPO: def("SN-AUTH-1020", 400, "AUTH", "Email 網域可能打錯了", "請確認建議的網域；如果你確定原地址能收到信，也可以選擇使用原地址繼續。"),
  AUTH_EMAIL_DISPOSABLE: def("SN-AUTH-1021", 400, "AUTH", "不接受一次性／臨時 Email", "請改用你長期使用、能正常收信的 Email 註冊。"),
  AUTH_EMAIL_UNDELIVERABLE: def("SN-AUTH-1022", 400, "AUTH", "這個 Email 網域看起來無法收信", "請確認網域拼字，或改用其他能正常收信的 Email。"),
  AUTH_EMAIL_VERIFICATION_REQUIRED: def("SN-AUTH-1023", 403, "AUTH", "請先完成 Email 驗證", "請回到註冊頁輸入寄到你信箱的 6 位數驗證碼；沒看到信也請檢查垃圾郵件／促銷內容。"),
  AUTH_EMAIL_CODE_INVALID: def("SN-AUTH-1024", 400, "AUTH", "驗證碼不正確", "請確認是最新一封驗證信裡的 6 位數驗證碼。"),
  AUTH_EMAIL_CODE_EXPIRED: def("SN-AUTH-1025", 400, "AUTH", "驗證碼已過期", "驗證碼 10 分鐘內有效，請重新寄送一組新的驗證碼。"),
  AUTH_EMAIL_CODE_ATTEMPTS: def("SN-AUTH-1026", 429, "AUTH", "驗證碼錯誤次數太多", "這組驗證碼已失效，請重新寄送一組新的驗證碼。"),
  AUTH_EMAIL_RESEND_COOLDOWN: def("SN-AUTH-1027", 429, "AUTH", "驗證信寄送太頻繁", "請稍等一下再重新寄送，也請先檢查垃圾郵件／促銷內容。"),
  AUTH_EMAIL_SEND_FAILED: def("SN-AUTH-1028", 503, "AUTH", "驗證信寄送失敗", "系統目前無法寄出驗證信，請稍後再試；帳號尚未建立。"),
  AUTH_EMAIL_PENDING_EXPIRED: def("SN-AUTH-1029", 400, "AUTH", "註冊驗證已過期", "請重新填寫註冊資料，系統會再寄一組新的驗證碼。"),
  AUTH_RESET_CODE_INVALID: def("SN-AUTH-1030", 400, "AUTH", "重設驗證碼無效或已過期", "請確認是最新一封重設郵件裡的 6 位數驗證碼（10 分鐘內有效），或重新寄送重設郵件。"),
  AUTH_RESET_CODE_UNAVAILABLE: def("SN-AUTH-1031", 503, "AUTH", "驗證碼重設尚未啟用", "請先使用重設郵件裡的連結設定新密碼。"),

  /* ---------------------------------------------------------- ACCT 12xx */
  ACCT_NOT_FOUND: def("SN-ACCT-1201", 404, "ACCT", "找不到這個 NOVA ID", "請確認 NOVA ID 是否輸入正確（格式：NV-XXXX-XXXX）。"),
  ACCT_SELF_ACTION: def("SN-ACCT-1202", 400, "ACCT", "不能對自己執行這個操作", "請選擇其他使用者。"),

  /* ----------------------------------------------------------- REQ 2xxx */
  REQ_INVALID_JSON: def("SN-REQ-2001", 400, "REQ", "請求格式錯誤", "請重新整理頁面後再試一次。"),
  REQ_VALIDATION: def("SN-REQ-2002", 400, "REQ", "輸入資料未通過驗證", "請依照欄位提示修正後再送出。"),
  REQ_ROUTE_NOT_FOUND: def("SN-REQ-2003", 404, "REQ", "找不到這個 API 端點", "請重新整理頁面；若持續發生請回報問題。"),
  REQ_SCORE_OVER_FULL: def("SN-REQ-2004", 400, "REQ", "得分不可超過滿分", "請確認滿分與實得分數是否填反。"),
  REQ_CONTENT_TOO_SHORT: def("SN-REQ-2005", 400, "REQ", "內容太短，無法進行 AI 分析", "請提供至少 20 個字的教材內容。"),
  REQ_NO_FILE: def("SN-REQ-2006", 400, "REQ", "請至少選擇一個檔案", "點擊上傳按鈕選擇圖片或 PDF。"),
  REQ_UNSUPPORTED_ACTION: def("SN-REQ-2007", 400, "REQ", "不支援的操作類型", "請重新整理頁面後再試一次。"),
  REQ_NOTHING_TO_REVIEW: def("SN-REQ-2008", 400, "REQ", "目前沒有需要複習的錯題", "先完成一份測驗，答錯的題目會自動進入錯題本。"),
  REQ_NO_GRADE_DATA: def("SN-REQ-2009", 400, "REQ", "目前還沒有任何成績資料", "請先在「成績」頁新增至少一筆成績。"),
  REQ_CSRF_ORIGIN: def("SN-REQ-2010", 403, "REQ", "請求來源未通過安全驗證", "請從 StudyNova 官方網站重新開啟頁面後再試。"),
  REQ_CONTENT_POLICY_VIOLATION: def("SN-REQ-2011", 422, "REQ", "內容違反 StudyNova 社群規範", "請修改訊息後再送出；累計三次警告將停權，若有誤判可提出申訴。"),

  /* ---------------------------------------------------------- PERM 3xxx */
  PERM_DENIED: def("SN-PERM-3001", 403, "PERM", "沒有權限執行此操作", "這筆資料不屬於你，或你的角色沒有這個權限。"),
  PERM_NOT_OWNER: def("SN-PERM-3002", 403, "PERM", "這不是你的資料", "所有學習資料都只有本人能存取。"),
  PERM_ADMIN_REQUIRED: def("SN-PERM-3003", 403, "PERM", "需要管理員權限", "請使用管理員帳號登入後再操作。"),
  PERM_FILE_DENIED: def("SN-PERM-3004", 403, "PERM", "沒有權限存取這個檔案", "檔案連結可能已過期，請回到原頁面重新開啟。"),

  /* --------------------------------------------------------- QUOTA 4xxx */
  QUOTA_EXHAUSTED: def("SN-QUOTA-4001", 429, "QUOTA", "今日使用額度已用完", "明天 00:00 會自動重置，或升級 Nova Pro 取得更高額度。"),
  QUOTA_FEATURE_DISABLED: def("SN-QUOTA-4002", 403, "QUOTA", "此功能目前已停用", "管理員暫時關閉了這個功能，請稍後再試。"),
  QUOTA_PRO_REQUIRED: def("SN-QUOTA-4003", 403, "QUOTA", "這是 Nova Pro 專屬功能", "Nova Pro 由管理員授予，可透過「回報問題」向管理員申請。"),
  QUOTA_NOT_IN_PLAN: def("SN-QUOTA-4004", 403, "QUOTA", "你的方案未開放此功能", "升級 Nova Pro 即可使用。"),
  COMMERCE_SHOP_DISABLED: def("SN-COMMERCE-4101", 403, "QUOTA", "Novi 商店目前暫停開放", "商店正在更新中，請稍後再試。"),
  COMMERCE_PRO_DISABLED: def("SN-COMMERCE-4102", 403, "QUOTA", "Nova Pro 自行購買目前暫停開放", "目前仍可使用管理員授予或優惠碼取得 Nova Pro。"),

  /* ---------------------------------------------------------- NOVA 5xxx */
  NOVA_INSUFFICIENT: def("SN-NOVA-5001", 400, "NOVA", "Nova 餘額不足", "完成每日任務、專注學習或測驗都能獲得 Nova。"),
  NOVA_INVALID_AMOUNT: def("SN-NOVA-5002", 400, "NOVA", "Nova 數量不正確", "數量必須是不為零的整數。"),
  NOVA_XP_INVALID: def("SN-NOVA-5003", 400, "NOVA", "XP 數量不正確", "XP 必須是大於 0 的整數。"),
  NOVA_TASK_NOT_CLAIMABLE: def("SN-NOVA-5004", 409, "NOVA", "這個任務尚未完成或已領取過獎勵", "同一個任務的獎勵每天只能領取一次。"),
  NOVA_ITEM_OWNED: def("SN-NOVA-5005", 409, "NOVA", "你已經擁有這個商品", "可直接到 Novi 養成頁切換裝備。"),
  NOVA_ITEM_LEVEL: def("SN-NOVA-5006", 400, "NOVA", "Novi 等級不足", "繼續學習累積 XP 就能升級 Novi。"),
  NOVA_MAX_LEVEL: def("SN-NOVA-5007", 400, "NOVA", "Novi 已經是最高等級", "你已達成 Lv.5 AI 核心，恭喜！"),
  NOVA_XP_NOT_ENOUGH: def("SN-NOVA-5008", 400, "NOVA", "XP 不足以升級", "再累積一些學習時數就能升級。"),
  NOVA_UPGRADE_CONFLICT: def("SN-NOVA-5009", 409, "NOVA", "升級失敗，請重試", "可能是同時送出了兩次升級請求。"),
  COUPON_INVALID: def("SN-NOVA-5010", 400, "NOVA", "優惠碼無效、已過期或已被使用", "請確認代碼是否正確，或向管理員索取新的優惠碼。"),
  COUPON_ALREADY_USED: def("SN-NOVA-5011", 409, "NOVA", "你已經使用過這個優惠碼", "每個帳號只能使用同一組優惠碼一次。"),
  COUPON_LIMIT_REACHED: def("SN-NOVA-5012", 400, "NOVA", "這個優惠碼的使用次數已用完", "請向管理員索取新的優惠碼。"),

  /* ------------------------------------------------------------ AI 6xxx */
  AI_NOT_CONFIGURED: def("SN-AI-6001", 503, "AI", "AI 服務尚未設定", "請聯絡管理員確認 AI 服務設定。"),
  AI_PROVIDER_ERROR: def("SN-AI-6002", 502, "AI", "AI 服務暫時無法使用", "請稍後再試一次；若持續發生，請透過回報問題聯絡管理員。"),
  AI_ALL_UNAVAILABLE: def("SN-AI-6003", 503, "AI", "AI 服務暫時無法使用", "請稍後再試一次；若持續發生，請透過回報問題聯絡管理員。"),
  AI_EMPTY_RESULT: def("SN-AI-6004", 502, "AI", "AI 沒有回傳有效內容", "請補充更多內容或重新送出。"),
  AI_NO_VALID_QUESTIONS: def("SN-AI-6005", 400, "AI", "AI 沒有產生有效題目", "請提供更完整的教材內容後重試。"),
  AI_OCR_EMPTY: def("SN-AI-6006", 400, "AI", "OCR 沒有取得任何文字", "請確認照片清晰、光線充足且文字未被裁切。"),
  IMAGE_INVALID: def("SN-AI-6010", 400, "AI", "圖片檔案無法讀取", "請改用有效的 JPG、PNG 或 WebP 圖片後重試。"),
  IMAGE_TOO_LARGE: def("SN-AI-6011", 413, "AI", "圖片檔案過大", "請壓縮圖片後再上傳，單張圖片不可超過 12MB。"),
  IMAGE_UNCLEAR: def("SN-AI-6012", 422, "AI", "圖片清晰度不足", "請重新拍攝，讓文字完整、水平且避免反光。"),
  AI_INVALID_RESPONSE: def("SN-AI-6013", 502, "AI", "AI 回傳格式無法驗證", "請重新分析；若持續發生，請回報錯誤代碼與追蹤編號。"),
  AI_ACTION_INVALID: def("SN-AI-6007", 400, "AI", "這個 AI 建議已處理過或沒有可執行動作", "請重新整理對話後再試。"),
  AI_ACTION_UNSUPPORTED: def("SN-AI-6008", 400, "AI", "不支援的 AI 動作", "Novi 只能建立任務／筆記／教材／測驗或修改今日計畫。"),
  AI_NOTE_PAYLOAD_INVALID: def("SN-AI-6014", 400, "AI", "AI 筆記內容格式不完整", "請重新要求 Novi 整理重點，並確認回覆中有實際重點內容。"),
  AI_NOTE_WRITE_FAILED: def("SN-AI-6015", 503, "AI", "AI 筆記儲存失敗", "請附上錯誤代碼與追蹤編號回報，管理員可依 stage 檢查 notes 資料表。"),
  AI_MATERIAL_PAYLOAD_INVALID: def("SN-AI-6016", 400, "AI", "AI 教材內容格式不完整", "請重新要求 Novi 加入教材，並確認回覆中有教材正文。"),
  AI_MATERIAL_WRITE_FAILED: def("SN-AI-6017", 503, "AI", "AI 教材儲存失敗", "請附上錯誤代碼與追蹤編號回報，管理員可依 stage 檢查 study_materials 資料表。"),
  AI_ACTION_DIAGNOSTIC: def("SN-AI-6018", 500, "AI", "AI 動作執行失敗", "請稍後再試一次；若持續發生，請提供錯誤代碼與追蹤編號回報問題。"),
  AI_ACTION_SCOPE_REQUIRED: def("SN-AI-6021", 400, "AI", "這個動作需要先授權對應的站內資料", "請先在對話上方開啟相關資料來源，再請 Novi 執行。"),
  AI_ARTIFACT_WRITE_FAILED: def("SN-AI-6020", 503, "AI", "AI 產物建立失敗", "請稍後再試一次；若持續發生，請提供錯誤代碼與追蹤編號回報問題。"),
  AI_ARTIFACT_CHOICE_REQUIRED: def("SN-AI-6022", 409, "AI", "內容比較多，請先選擇排版方式", "請選擇同意分成比較多張，或維持原本張數用長圖排版。"),
  AI_VOICE_REQUIRED: def("SN-AI-6009", 400, "AI", "語音分析需要 AI 服務", "請先請管理員確認 AI 服務設定。"),
  TTS_BROWSER_SPEECH_ONLY: def("SN-AI-6019", 410, "AI", "伺服器音檔朗讀已停用", "請使用教材或單字旁的裝置內建朗讀；不需要 API key，也不會上傳或保存音檔。"),

  /* -------------------------------------------------------- LEARN 61xx */
  LEARN_SUBJECT_NOT_FOUND: def("SN-LEARN-6101", 404, "LEARN", "找不到學習科目", "請從學習專區重新選擇目前已開放的科目。"),
  LEARN_CHAPTER_NOT_FOUND: def("SN-LEARN-6102", 404, "LEARN", "找不到學習章節", "章節可能尚未發布或網址已過期，請返回課程總覽。"),
  LEARN_LESSON_NOT_FOUND: def("SN-LEARN-6103", 404, "LEARN", "找不到學習小節", "請返回章節頁重新選擇小節。"),
  LEARN_CONTENT_UNAVAILABLE: def("SN-LEARN-6104", 503, "LEARN", "學習內容暫時無法載入", "請重新整理；若持續發生，請提供課程路徑與錯誤代碼。"),
  LEARN_AI_CONTEXT_INVALID: def("SN-LEARN-6105", 400, "LEARN", "學習 AI 內容範圍無效", "請重新從目前小節開啟 AI 問答，不要使用過期的課程頁面。"),
  LEARN_COMPLETION_SAVE_FAILED: def("SN-LEARN-6106", 503, "LEARN", "學習完成記號儲存失敗", "請重新點擊完成按鈕；若持續發生，請提供錯誤代碼與追蹤編號。"),
  LEARN_PDF_GENERATION_FAILED: def("SN-LEARN-6107", 502, "LEARN", "章節重點 PDF 產生失敗", "請稍後重新產生，並確認瀏覽器允許下載或列印。"),

  /* ---------------------------------------------------------- FILE 7xxx */
  FILE_EMPTY: def("SN-FILE-7001", 400, "FILE", "檔案是空的", "請重新選擇檔案。"),
  FILE_TOO_LARGE: def("SN-FILE-7002", 400, "FILE", "檔案太大", "請壓縮後再上傳，單檔上限預設為 50MB。"),
  FILE_MIME_UNSUPPORTED: def("SN-FILE-7003", 400, "FILE", "不支援的檔案類型", "支援 PNG / JPG / WEBP / HEIC / PDF / TXT / 音訊檔。"),
  FILE_EXT_UNSUPPORTED: def("SN-FILE-7004", 400, "FILE", "不支援的副檔名", "請確認檔名結尾是否為允許的格式。"),
  FILE_NOT_FOUND: def("SN-FILE-7005", 404, "FILE", "找不到檔案", "檔案可能已被刪除。"),
  FILE_READ_FAILED: def("SN-FILE-7006", 502, "FILE", "檔案讀取失敗", "儲存服務可能暫時異常，請稍後再試。"),
  FILE_STORAGE_MISCONFIG: def("SN-FILE-7007", 500, "FILE", "檔案服務設定不完整", "請管理員確認 SESSION_SECRET 與 S3 設定。"),
  FILE_UPLOAD_INCOMPLETE: def("SN-FILE-7008", 400, "FILE", "檔案尚未完成上傳", "請等待檔案上傳完成後再試。"),
  FILE_TYPE_MISMATCH: def("SN-FILE-7009", 400, "FILE", "檔案內容與宣稱的類型不符", "檔案實際內容與副檔名／類型不一致，請重新選擇正確的檔案。"),

  /* ---------------------------------------------------------- WEEK 8xxx */
  WEEK_NOT_FOUND: def("SN-WEEK-8001", 404, "WEEK", "找不到這個週次", "週次可能尚未發布或已被封存。"),
  WEEK_NOT_OPEN: def("SN-WEEK-8002", 403, "WEEK", "這個週次目前未開放", "請於管理員設定的開放時間內進入。"),
  WEEK_PRO_ONLY: def("SN-WEEK-8003", 403, "WEEK", "這個週次僅開放 Nova Pro 會員", "可向管理員申請 Nova Pro。"),
  WEEK_NOT_ALLOWED: def("SN-WEEK-8004", 403, "WEEK", "你不在這個週次的開放名單中", "請確認你是否已加入對應班級。"),
  WEEK_ALREADY_DONE: def("SN-WEEK-8005", 409, "WEEK", "你已經完成這個週次的小考", "可到成績統計查看你的排名。"),
  WEEK_ALREADY_SUBMITTED: def("SN-WEEK-8006", 409, "WEEK", "這份測驗已經交卷", "請重新整理頁面查看成績。"),
  WEEK_CODE_EXISTS: def("SN-WEEK-8007", 409, "WEEK", "這個週次已存在", "請改用其他週次代碼，或直接編輯既有週次。"),
  WEEK_DRAFT_HANDLED: def("SN-WEEK-8008", 409, "WEEK", "這份草稿已處理過", "同一份 AI 草稿只能確認或捨棄一次。"),
  WEEK_DRAFT_NOT_FOUND: def("SN-WEEK-8009", 404, "WEEK", "找不到 AI 草稿", "請重新執行 AI OCR 分析。"),
  WEEK_NO_FILES: def("SN-WEEK-8010", 400, "WEEK", "請先上傳考卷／答案／雜誌圖片", "考卷與答案需要分開上傳。"),

  /* -------------------------------------------------------- SOCIAL 9xxx */
  SOCIAL_SELF_FRIEND: def("SN-SOCIAL-9001", 400, "SOCIAL", "不能加自己為好友", "把你的 NOVA ID 分享給同學吧！"),
  SOCIAL_ALREADY_FRIEND: def("SN-SOCIAL-9002", 409, "SOCIAL", "你們已經是好友了", "可直接發起挑戰或邀請進讀書房。"),
  SOCIAL_BLOCKED: def("SN-SOCIAL-9003", 403, "SOCIAL", "無法傳送好友邀請", "其中一方已封鎖對方。"),
  SOCIAL_REQUEST_NOT_FOUND: def("SN-SOCIAL-9004", 404, "SOCIAL", "找不到好友邀請", "邀請可能已被取消。"),
  SOCIAL_REQUEST_HANDLED: def("SN-SOCIAL-9005", 409, "SOCIAL", "這個邀請已處理過", "請重新整理頁面。"),
  SOCIAL_CHALLENGE_ENDED: def("SN-SOCIAL-9006", 409, "SOCIAL", "挑戰已結束", "可以發起一場新的挑戰。"),
  SOCIAL_ROOM_NOT_FOUND: def("SN-SOCIAL-9007", 404, "SOCIAL", "找不到讀書房代碼", "請向房主確認 6 碼邀請碼。"),
  SOCIAL_SHARE_NOT_FOUND: def("SN-SOCIAL-9008", 404, "SOCIAL", "這個分享連結不存在或已被移除", "請向分享者索取新的連結。"),
  SOCIAL_QUIZ_NOT_OWNED: def("SN-SOCIAL-9009", 403, "SOCIAL", "只能用自己的測驗建立挑戰", "請先建立一份屬於你的測驗。"),

  /* ------------------------------------------------------- CHAL / PK 97xx */
  CHAL_BANK_NOT_FOUND: def("SN-CHAL-9701", 404, "CHAL", "找不到挑戰題庫", "請重新整理挑戰中心，或請管理員確認題庫是否仍開放。"),
  CHAL_BANK_NOT_OPEN: def("SN-CHAL-9702", 403, "CHAL", "這個挑戰題庫目前未開放", "請改選其他已開放的挑戰題庫。"),
  CHAL_BANK_EMPTY: def("SN-CHAL-9703", 409, "CHAL", "挑戰題庫目前沒有足夠題目", "請選擇至少有 5 題的題庫，或請管理員先完成匯入。"),
  CHAL_MATCH_NOT_FOUND: def("SN-CHAL-9704", 404, "CHAL", "找不到挑戰賽事", "請重新整理挑戰中心後再試一次。"),
  CHAL_MATCH_ENDED: def("SN-CHAL-9705", 409, "CHAL", "這場挑戰已結束", "請建立新的挑戰。"),
  PK_BANK_NOT_FOUND: def("SN-PK-9711", 404, "PK", "找不到 PK 題庫", "請重新整理 PK 專區，或請管理員確認開放題庫設定。"),
  PK_BANK_NOT_OPEN: def("SN-PK-9712", 403, "PK", "這個 PK 題庫目前未開放", "請改選其他已開放的 PK 題庫。"),
  PK_BANK_EMPTY: def("SN-PK-9713", 409, "PK", "PK 題庫目前沒有足夠題目", "題庫至少需要 5 題可用題目才能開始 PK。"),
  PK_MATCH_NOT_FOUND: def("SN-PK-9714", 404, "PK", "找不到 PK 賽場", "請重新整理 PK 專區後再試一次。"),
  PK_MATCH_ENDED: def("SN-PK-9715", 409, "PK", "PK 賽場已結束", "請建立新的 PK 賽場。"),
  PK_MATCHMAKING_STORAGE_ERROR: def("SN-PK-9716", 503, "PK", "真人配對暫時無法使用", "請稍後重新搜尋；若持續發生，請提供錯誤代碼與追蹤編號，管理員可在系統紀錄查看資料庫診斷。"),

  /* --------------------------------------------------------- ADMIN 95xx */
  ADMIN_TARGET_PROTECTED: def("SN-ADMIN-9501", 400, "ADMIN", "不能對擁有者執行此操作", "擁有者帳號受到保護。"),
  ADMIN_MISSING_PARAM: def("SN-ADMIN-9502", 400, "ADMIN", "缺少必要參數", "請填寫操作所需的數量／天數／功能／角色。"),
  ADMIN_COUPON_EXISTS: def("SN-ADMIN-9503", 409, "ADMIN", "這個優惠碼已存在", "請改用其他代碼。"),
  ADMIN_ITEM_EXISTS: def("SN-ADMIN-9504", 409, "ADMIN", "這個商品代碼已存在", "請改用其他 code。"),
  ADMIN_EXPORT_UNSUPPORTED: def("SN-ADMIN-9505", 400, "ADMIN", "不支援的匯出類型", "請使用後台提供的匯出按鈕。"),
  ADMIN_CRON_SECRET_MISSING: def("SN-ADMIN-9506", 400, "ADMIN", "尚未設定 CRON_SECRET", "請在環境變數設定 CRON_SECRET 後重新啟動。"),
  ADMIN_CRON_SECRET_INVALID: def("SN-ADMIN-9507", 400, "ADMIN", "CRON secret 不正確", "請確認排程服務帶上正確的 x-cron-secret 標頭。"),
  ADMIN_CRON_TASK_UNKNOWN: def("SN-ADMIN-9508", 400, "ADMIN", "不支援的排程任務", "請從後台 Cron 分頁選擇任務。"),
  ADMIN_PUSH_NOT_CONFIGURED: def("SN-ADMIN-9509", 400, "ADMIN", "伺服器推播設定還沒完成，請通知管理員", "管理員：確認 VAPID_PUBLIC_KEY、VAPID_PRIVATE_KEY、VAPID_SUBJECT 已設在 Vercel Production 環境、公私鑰為同一對且無多餘引號，改完要重新部署。"),
  ADMIN_TEXTBOOK_REQUEST_INVALID: def("SN-ADMIN-9510", 400, "ADMIN", "教材資料格式不正確", "請確認教育階段、科目、出版社與教材欄位後再試。"),
  ADMIN_TEXTBOOK_DB_ERROR: def("SN-ADMIN-9511", 500, "ADMIN", "教材資料儲存失敗", "請稍後再試；若持續發生，請提供錯誤代碼與追蹤編號。"),
  ADMIN_TEXTBOOK_STORAGE_ERROR: def("SN-ADMIN-9512", 502, "ADMIN", "教材檔案儲存失敗", "請重新上傳檔案；若持續發生，請提供錯誤代碼與追蹤編號。"),
  ADMIN_TEXTBOOK_PERMISSION: def("SN-ADMIN-9513", 403, "ADMIN", "沒有管理教材的權限", "請使用管理員帳號重新登入。"),
  ADMIN_TEXTBOOK_PROCESSING_ERROR: def("SN-ADMIN-9514", 500, "ADMIN", "教材處理失敗", "請稍後再試；若持續發生，請提供錯誤代碼與追蹤編號。"),

  /* ------------------------------------------------------- NOTIF 98xx */
  NOTIF_CREATE_FAILED: def("SN-NOTIF-9801", 503, "NOTIF", "站內通知建立失敗", "主要操作已完成，但通知未建立；請稍後查看通知中心。"),
  NOTIF_RECIPIENT_NOT_FOUND: def("SN-NOTIF-9802", 404, "NOTIF", "找不到通知接收者", "請確認接收者帳號仍為啟用狀態。"),
  NOTIF_DELIVERY_FAILED: def("SN-NOTIF-9803", 502, "NOTIF", "通知傳送失敗", "站內通知可能稍後重試；請提供錯誤代碼與追蹤編號。"),

  /* ------------------------------------------------------- VERSION 96xx */
  APP_VERSION_REQUIRED: def("SN-VER-9601", 426, "VERSION", "無法識別目前 StudyNova 版本", "請重新整理以載入目前版本；若仍發生，請清除此網站的舊快取後再試。"),
  APP_VERSION_UPDATE_REQUIRED: def("SN-VER-9602", 426, "VERSION", "目前版本已停止支援，請先更新 StudyNova", "重新載入頁面並套用最新版後即可繼續使用。"),
  FEATURE_VERSION_REQUIRED: def("SN-VER-9603", 426, "VERSION", "此功能需要更新版 StudyNova", "請先更新應用程式至支援版本，再重新使用此功能。"),

  /* ---------------------------------------------------------- RATE 97xx */
  RATE_LIMITED: def("SN-RATE-9701", 429, "RATE", "操作太頻繁，請稍後再試", "為了保護系統，短時間內的重複請求會被暫時限制。"),

  /* ----------------------------------------------------------- SYS 99xx */
  SYS_INTERNAL: def("SN-SYS-9901", 500, "SYS", "系統發生錯誤，請稍後再試", "我們已自動記錄這個錯誤，你可以附上錯誤代碼回報問題。"),
  SYS_DB_UNAVAILABLE: def("SN-SYS-9902", 503, "SYS", "資料庫暫時無法連線", "請稍後再試；若持續發生請通知管理員。"),
  SYS_DB_SCHEMA_MISMATCH: def("SN-SYS-9906", 503, "SYS", "系統資料結構正在同步，這項功能暫時無法使用", "請稍後再試；若持續發生，請提供錯誤代碼與追蹤編號，管理員可依系統紀錄補齊資料庫 migration。"),
  SERVICE_MAINTENANCE: def("SN-SYS-9905", 503, "SYS", "服務目前暫停中", "請稍後再試。"),
  SYS_NOT_FOUND: def("SN-SYS-9903", 404, "SYS", "找不到資料", "資料可能已被刪除。"),
  SYS_CONFLICT: def("SN-SYS-9904", 409, "SYS", "資料狀態衝突", "請重新整理頁面後再試一次。"),
} as const satisfies Record<string, ErrorDef>;

export type ErrorKey = keyof typeof ERROR_CATALOG;

export const CATALOG_LIST: ErrorDef[] = Object.values(ERROR_CATALOG);

const CODE_INDEX = new Map<string, ErrorDef>(CATALOG_LIST.map((d) => [d.code, d]));
export const lookupErrorCode = (code: string) => CODE_INDEX.get(code) ?? null;

/** 依訊息推導穩定的錯誤代碼（同一段訊息永遠得到同一組代碼） */
export function deriveErrorCode(category: ErrorCategory, message: string): string {
  const digest = createHash("sha256").update(`${category}:${message}`).digest("hex").slice(0, 4).toUpperCase();
  return `SN-${category}-${digest}`;
}

export const newRequestId = () => `REQ-${randomBytes(5).toString("hex").toUpperCase()}`;

/* --------------------------------------------------------------- error */

export class AppError extends Error {
  readonly status: number;
  readonly code: string;
  readonly hint: string;
  readonly category: ErrorCategory;
  readonly details?: unknown;
  readonly requestId: string;

  constructor(params: { status: number; code: string; message: string; hint?: string; category?: ErrorCategory; details?: unknown; requestId?: string }) {
    super(params.message);
    this.name = "AppError";
    this.status = params.status;
    this.code = params.code;
    this.hint = params.hint ?? "";
    this.category = params.category ?? "SYS";
    this.details = params.details;
    this.requestId = params.requestId ?? newRequestId();
  }

  toJSON() {
    return { code: this.code, message: this.message, hint: this.hint, requestId: this.requestId, details: this.details };
  }
}

/** 由代碼目錄建立錯誤 */
export function fail(key: ErrorKey, override?: { message?: string; hint?: string; details?: unknown; requestId?: string }): AppError {
  const d = ERROR_CATALOG[key];
  return new AppError({
    status: d.status,
    code: d.code,
    category: d.category,
    message: override?.message ?? d.message,
    hint: override?.hint ?? d.hint,
    details: override?.details,
    requestId: override?.requestId,
  });
}

function dynamic(category: ErrorCategory, status: number, message: string, hint: string, details?: unknown) {
  return new AppError({ status, code: deriveErrorCode(category, message), category, message, hint, details });
}

/* ------------------------------------------------- 相容用的簡易建構子 */

export const badRequest = (message: string, details?: unknown) =>
  dynamic("REQ", 400, message, "請依照提示修正輸入內容後再送出。", details);

export const unauthorized = (message = ERROR_CATALOG.AUTH_REQUIRED.message) =>
  message === ERROR_CATALOG.AUTH_REQUIRED.message ? fail("AUTH_REQUIRED") : dynamic("AUTH", 401, message, "請重新登入後再試一次。");

export const forbidden = (message = ERROR_CATALOG.PERM_DENIED.message) =>
  message === ERROR_CATALOG.PERM_DENIED.message ? fail("PERM_DENIED") : dynamic("PERM", 403, message, "這項操作需要更高的權限或資料擁有權。");

export const notFound = (message = ERROR_CATALOG.SYS_NOT_FOUND.message) =>
  message === ERROR_CATALOG.SYS_NOT_FOUND.message ? fail("SYS_NOT_FOUND") : dynamic("NF", 404, message, "請重新整理頁面確認資料是否仍存在。");

export const conflict = (message: string) => dynamic("CONF", 409, message, "資料狀態已改變，請重新整理後再操作。");

export const tooMany = (message = ERROR_CATALOG.RATE_LIMITED.message) =>
  message === ERROR_CATALOG.RATE_LIMITED.message ? fail("RATE_LIMITED") : dynamic("RATE", 429, message, "請稍等一下再重試。");

/** 對外顯示前過濾任何可能的機密內容 */
export function safeErrorMessage(err: unknown): string {
  if (err instanceof AppError) return err.message;
  const raw = err instanceof Error ? err.message : String(err ?? "");
  if (/key|token|secret|password|authorization|bearer|postgres:\/\/|redis:\/\/|https?:\/\//i.test(raw)) {
    return ERROR_CATALOG.SYS_INTERNAL.message;
  }
  return raw.slice(0, 200) || ERROR_CATALOG.SYS_INTERNAL.message;
}
