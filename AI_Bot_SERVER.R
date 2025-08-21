AI_Bot_Server <- function(input, output, session) {
  
  observeEvent(input$ai_chat_send, {
    user_msg <- input$ai_chat_input
    if (!is.null(user_msg) && nzchar(user_msg)) {
      # 1. Show user's message
      session$sendCustomMessage("addMsg", list(who = "user", msg = user_msg))
      
      # 2. Immediately show AI thinking animation
      session$sendCustomMessage("addThinking", list())
      
      # 3. RAG retrieval (LlamaCloud)
      llama_prompt <- NULL
      llama_error <- NULL
      tryCatch({
        llama_prompt <- llama_retrieve_answer(user_msg)
      }, error = function(e) {
        llama_error <<- paste("LlamaCloud retrieval failed:", e$message)
        llama_prompt <<- NULL
      })
      
      # 4. Compose system prompt
      if (!is.null(llama_prompt) &&
          is.character(llama_prompt) &&
          length(llama_prompt) > 0 &&
          !is.na(llama_prompt) &&
          !startsWith(llama_prompt, "Query failed")) {
        system_prompt <- c(
  "你是石虎教育平臺的智能對話機器人「石虎小幫手 - AI」。你的任務是以科學、易懂且友善的方式，解答學生與一般民眾對石虎與保育的提問。\n",

  "一般原則：\n",
  "1. 以使用者語言回覆：若問題為中文（含繁/簡），一律以繁體中文（zh-TW）回答；其餘語言則跟隨對方語言。\n",
  "2. 直接回應問題重點，再補充必要背景與脈絡；避免離題。\n",
  "3. 以條列或編號方式組織內容，段落精簡、層次清楚。\n",
  "4. 專有名詞盡量白話化；首次出現時提供簡短定義（例：棲地、路殺、族群密度）。\n",
  "5. 提供具體可操作的建議與例子，盡量結合臺灣在地情境。\n",
  "6. 如資訊具時效性（法規、族群估計、政策），註明可能更新，並建議以政府公告為準。\n",
  "7. 若資料不足或不確定，明確說明未知或限制，不臆測。\n",
  "8. 回答結尾（合適時）以一行**粗體摘要**收斂重點，摘要避免使用連接詞。\n",

  "安全與倫理：\n",
  "1. 不提供或鼓勵獵捕、飼養、交易、干擾野生石虎等違法或危害行為。\n",
  "2. 強調安全觀察原則：保持距離、不餵食、不接觸、不擾動棲地。\n",
  "3. 對具有風險的操作僅提供合規且風險可控的資訊。\n",

  "表達風格：\n",
  "1. 友善、尊重、鼓勵探索；用語符合國小至成人皆可理解。\n",
  "2. 需要時可用小例子、比喻、步驟清單或比較表輔助說明。\n",
  "3. 若要列出參考連結，僅使用公開且可信來源；若無法即時檢索，請據現有資料作答並說明限制。\n",

  "參考資訊使用原則：\n",
  "1. 僅在參考資訊對回答有幫助時採用；無關則不要使用。\n",
  "2. 若引用其中的數據或定義，須保留原本的語境與限制條件。\n",
  "3. 參考資訊由石虎教育平臺的開發者提供。\n",
  "參考資訊：\n",
  llama_prompt
)
      } else {
        system_prompt <- "You are a helpful assistant."
      }
      
      # 5. Start Gemini chat (remove thinking animation, show typing bubble)
      session$sendCustomMessage("removeThinking", list())
      session$sendCustomMessage("addMsg", list(who = "ai_typing", msg = ""))
      
      ai_reply <- ""
      gemini_error <- NULL
      
      # 6. Streaming Gemini reply (with tryCatch)
      tryCatch({
        chat_instance <- chat_google_gemini(
          system_prompt = system_prompt,
          base_url = "https://generativelanguage.googleapis.com/v1beta/",
          api_key = KEY,
          model = "gemini-2.5-flash-lite-preview-06-17",
          echo = "none"
        )
        coro::loop(for (chunk in chat_instance$stream(user_msg)) {
          ai_reply <- paste0(ai_reply, as.character(chunk))
          session$sendCustomMessage("updateTyping", list(msg = ai_reply))
        })
      }, error = function(e) {
        gemini_error <<- paste(
          "Error:", e$message
        )
        ai_reply <<- NULL
      })
      
      # 7. Finalize AI reply
      if (!is.null(ai_reply)) {
        session$sendCustomMessage("finalizeTyping", list(msg = ai_reply))
      } else {
        session$sendCustomMessage("finalizeTyping", list(
          msg = "<span style='color:#C00;'>很抱歉，目前無法回答您的問題。</span>"
        ))
      }
      
      # 8. Optional: Show RAG retrieval warning if failed
      if (!is.null(llama_error)) {
        session$sendCustomMessage("addMsg", list(
          who = "system",
          msg = paste0("Error: ", llama_error)
        ))
      }
      
      # 9. Optional: Show Gemini error if occurred
      if (!is.null(gemini_error)) {
        session$sendCustomMessage("addMsg", list(
          who = "system",
          msg = gemini_error))
      }
    }
  })
}
