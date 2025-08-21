
AI_Bot_UI <- function() {
  tagList(
    CSS_UI_Bot(),
    HTML1_UI_Bot(),
    HTML2_UI_Bot(),
    HTML3_UI_Bot(),
    HTML4_UI_Bot(),
    tags$head(
  # 您原本的 marked.js
  tags$script(src = "https://cdn.jsdelivr.net/npm/marked/marked.min.js"),
  # 啟用 Bootstrap tooltip
  tags$script(HTML("
    // 初次載入時啟用
    $(function () { $('[data-toggle=\"tooltip\"]').tooltip(); });
    // 若面板是動態顯示/隱藏，確保每次顯示後仍可用
    $(document).on('shown.bs.collapse shown.bs.modal', function(){
      $('[data-toggle=\"tooltip\"]').tooltip();
    });
  "))
),
    actionButton(
      inputId = "ai-fab",
      label = NULL,
      icon = icon("comment-dots"),
      style = "position: fixed; right:30px; bottom:60px; z-index:1050; background:#748873;color:white;width:50px;height:50px;border-radius:30%;border:none;font-size:28px;box-shadow:0 4px 10px rgba(0,0,0,0.2);display:flex;align-items:center;justify-content:center;"
    ),
    tags$div(
      id = "ai-chat-panel",
      tags$div(class = "ai-resizer top"),
      tags$div(class = "ai-resizer right"),
      tags$div(class = "ai-resizer bottom"),
      tags$div(class = "ai-resizer left"),
      tags$div(
  id = "ai-chat-header", 
  tags$em("(石)虎哩知"),
  tags$div(
    style = "margin-left:auto; display:flex; align-items:center; gap:4px;", # gap 改小
    tags$button(
      id    = "ai_chat_info",
      class = "btn btn-link",
      `data-toggle`    = "tooltip",
      `data-placement` = "bottom",
      `data-container` = "body",
      title = "本對話機器人之答案由生成式人工智慧(GenAI)搭配向量檢索增強(RAG)產生。目前資料來源，請見：本平臺參考文獻。本服務僅供教育推廣與一般諮詢之用。",
      style = "border:none; background:transparent; color:white; font-size:20px;",
      shiny::icon("circle-info")
    ),
    tags$button(
      id    = "ai-chat-close",
      shiny::icon("circle-xmark"),
      style = "border:none; background:transparent; color:white; font-size:20px;"
    )
  )
)

,
      tags$div(
        id = "ai-chat-messages", 
        tags$span(
          style = "color: #888;", 
          "例如，你可以問：石虎的叫聲是可愛的喵喵叫嗎？或是：石虎是台灣特有種嗎？"
        )
      ),
      tags$div(
        id = "ai_chat_input-row",
        tags$textarea(id = "ai_chat_input", placeholder = "輸入任何問題...", style = "width:100%; border-radius:8px; min-height:40px; resize:vertical;"),
        actionButton("ai_chat_send", "送出", style = "margin-left:8px;")
      )
    )
  )
}
