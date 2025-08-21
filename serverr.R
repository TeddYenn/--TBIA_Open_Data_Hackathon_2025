SERVER <- function(input, output, session) {

  # Back to top buttom
  observeEvent(input$backToTop, {
    session$sendCustomMessage("scrollTop", TRUE)
  })

  observeEvent(input$ai_chat_info, {
  showModal(modalDialog(
    title = "關於石虎小幫手",
    "Powered by AI — 本系統協助提升石虎教育與保育素養。",
    easyClose = TRUE,
    footer = NULL
  ))
  })

  # 石虎互動地圖
  df_filtered <- reactive({
    dat <- df
    county_choices <- unique(df$county)
    if (is.null(input$county_sel) || "全部 All" %in% input$county_sel) {
    selected_counties <- county_choices
    } else {
    selected_counties <- input$county_sel
    }
    dat <- dat[dat$county %in% selected_counties, ]
    
    year_choices <- sort(unique(format(df$date, "%Y")))
    if (is.null(input$year_sel) || "全部 All" %in% input$year_sel) {
      selected_years <- year_choices
    } else {
      selected_years <- input$year_sel
    }
    dat <- dat[format(dat$date, "%Y") %in% selected_years, ]
    dat
  })

  # 石虎出現分布(模糊化資料)
  output$blur_map <- renderLeaflet({
    pal <- colorFactor("Set1", df$county)
    leaflet() %>%
      setView(lng = 121, lat = 23.7, zoom = 7) %>%
      addProviderTiles(providers$Esri.WorldImagery, group = "衛星圖") %>%
      addCircleMarkers(
        data = df,
        lng = ~longitude,
        lat = ~latitude,
        radius = 6,
        color = "#FF7700",
        fillOpacity = 0.85,
        popup = ~paste0(
          "<b>縣市：</b>", county, "<br>",
          "<b>鄉鎮：</b>", municipality, "<br>",
          "<b>日期：</b>", date, "<br>",
          "<b>時間：</b>", clock
        ),
        group = "石虎出現點",
        labelOptions = labelOptions(
          style = list("font-weight" = "bold", "font-size" = "14px"),
          direction = "auto"
        )
      ) %>%
      fitBounds(lng1 = 119.3, lat1 = 23, lng2 = 122.1, lat2 = 25)
  })
  # 底圖圖層、顯示方式、縣市、年份
  observe({
    proxy <- leafletProxy("blur_map", data = df_filtered())
    proxy %>% clearMarkers() %>% clearMarkerClusters() %>% clearHeatmap()
    # 根據選擇切換底圖
    if (input$basemap == "衛星圖") {
      proxy %>% addProviderTiles(providers$Esri.WorldImagery, group = "衛星圖")
    } else if (input$basemap == "地形圖 (中)") {
      proxy %>% addProviderTiles(providers$OpenTopoMap, group = "地形圖_中文")
    } else if (input$basemap == "Relief map (Eng)") {
      proxy %>% addProviderTiles(providers$Esri.WorldTopoMap, group = "地形圖_英文")
    }

    if(input$showtype == "point") {
      proxy %>%
        addCircleMarkers(
          lng = ~longitude,
          lat = ~latitude,
          radius = 6,
          color = "#FF7700",
          fillOpacity = 0.85,
          popup = ~paste0(
            "<b>縣市：</b>", county, "<br>",
            "<b>鄉鎮：</b>", municipality, "<br>",
            "<b>日期：</b>", date, "<br>",
            "<b>時間：</b>", clock
          ),
          group = "原點"
        )
    } else if(input$showtype == "cluster") {
      proxy %>%
        addCircleMarkers(
          lng = ~longitude,
          lat = ~latitude,
          radius = 6,
          color = "#FF7700",
          fillOpacity = 0.85,
          popup = ~paste0(
            "<b>縣市：</b>", county, "<br>",
            "<b>鄉鎮：</b>", municipality, "<br>",
            "<b>日期：</b>", date, "<br>",
            "<b>時間：</b>", clock
          ),
          clusterOptions = markerClusterOptions(),
          group = "群組聚合圓"
        )
    } else if(input$showtype == "heatmap") {
      proxy %>%
        addHeatmap(
          lng = ~longitude,
          lat = ~latitude,
          blur = 20,
          max = 0.05,
          radius = 15,
          group = "熱點圖"
        )
    }
  })

  quiz_path <- file.path("data", "QA.xlsx")   # ← Excel 路徑
  qset <- reactiveVal(sample_questions(load_question_bank(quiz_path), n = 5))


  observeEvent(input$quiz_restart, {
    qset(sample_questions(load_question_bank(quiz_path), n = 5))  # 重新從 Excel 抽 5 題
    rv_q$idx <- 1L
    rv_q$selected <- NA_integer_
    rv_q$answered <- FALSE
    rv_q$score <- 0L
  })

rv_q <- reactiveValues(
  idx = 1L,                 # 當前題號
  selected = NA_integer_,   # 使用者選擇
  answered = FALSE,         # 是否已作答
  score = 0L
)

# 產生單一選項按鈕（用原生 <button> 方便套樣式與點擊回傳）
choiceBtn <- function(i, label, state = "normal"){
  cls <- "choice-btn"
  if (state == "correct") cls <- paste(cls, "correct")
  if (state == "wrong")   cls <- paste(cls, "wrong")
  if (state == "disabled")cls <- paste(cls, "disabled")
  # 用 JS 將選項索引回傳到 input$quiz_choice
  tags$button(
    class = cls,
    onclick = sprintf("Shiny.setInputValue('quiz_choice', %d, {priority:'event'})", i),
    label
  )
}

# 主面板
output$quiz_panel <- renderUI({
  n <- nrow(qset())
  if (rv_q$idx > n) {
    # 完成畫面
    return(div(class = "quiz-wrap",
      div(class = "quiz-title", sprintf("完成測驗！總分：%d / %d", rv_q$score, n)),
      div(class = "chip", icon("trophy"), sprintf("正確率 %d%%", round(100*rv_q$score/n))),
      div(class = "next-row",
          actionButton("quiz_restart", "再來一次", class = "btn btn-primary"))
    ))
  }
  q <- qset()[rv_q$idx, ]
  k <- length(q$choices[[1]])

  states <- rep("normal", k)
  if (isTRUE(rv_q$answered)) {
    states <- rep("disabled", k)
    states[q$answer[[1]]] <- "correct"
    if (!is.na(rv_q$selected) && rv_q$selected != q$answer[[1]]) states[rv_q$selected] <- "wrong"
  }

  tagList(
    div(class = "chip chip-q",     icon("list-check"), sprintf("第 %d / %d 題", rv_q$idx, n)),
    div(class = "chip chip-score", icon("star"),       sprintf("分數 %d", rv_q$score)),
    # 題面
    div(class = "quiz-wrap",
      div(class = "quiz-title", q$text[[1]]),
      # 若要顯示 Excel 指定的圖片，請確保沒有把 .quiz-img 設為 display:none
      if (!is.na(q$image[[1]]) && nzchar(q$image[[1]]))
        tags$img(src = q$image[[1]], class = "quiz-img"),

      # 選項
      div(class = "choice-grid",
        lapply(seq_len(k), function(i) choiceBtn(i, q$choices[[1]][i], states[i]))
      ),

      # 解析與下一題
      if (isTRUE(rv_q$answered)) {
        class_exp <- if (!is.na(rv_q$selected) && rv_q$selected == q$answer[[1]]) "explain ok" else "explain err"
        tagList(
          br(),
          div(class = class_exp, span(class="label","解析："), span(class = "explain-text", q$explain[[1]])),
          div(class = "next-row", actionButton("quiz_next", "下一題", class = "btn btn-primary"))
        )
      }
    )
  )
})

# 點選選項：判分與即時回饋
observeEvent(input$quiz_choice, {
  req(!rv_q$answered)
  rv_q$selected <- as.integer(input$quiz_choice)
  ans <- qset()$answer[[rv_q$idx]]
  if (rv_q$selected == ans) {
    rv_q$score <- rv_q$score + 1L
    showNotification("答對了！", type = "message", duration = 1.2)
  } else {
    showNotification("答錯了，再接再厲。", type = "error", duration = 1.2)
  }
  rv_q$answered <- TRUE
})

# 下一題 / 重新開始
observeEvent(input$quiz_next, {
  rv_q$idx <- rv_q$idx + 1L
  rv_q$selected <- NA_integer_
  rv_q$answered <- FALSE
})
observeEvent(input$quiz_restart, {
  rv_q$idx <- 1L
  rv_q$selected <- NA_integer_
  rv_q$answered <- FALSE
  rv_q$score <- 0L
})


  ## 資料索引
  xlsx_path <- file.path("data", "fnca_data.xlsx") 

  raw <- readxl::read_xlsx(xlsx_path, col_types = "text")  # 如需指定工作表可加參數 sheet = 1

  fnca_df <- raw %>%
  transmute(
    標題,
    時間,
    格式,
    取得 = dplyr::case_when(
      !is.na(取得) & str_detect(取得, "^https?://") ~
        sprintf("<a href='%s' target='_blank'>前往下載</a>", 取得),
      TRUE ~ 取得
    ),
    # 新增排序用欄位（不顯示於表格）
    時間排序 = parse_time(時間)
  )

  output$fnca_files <- DT::renderDT({
  # DataTables 為 0-based：找出「時間排序」在前端的欄位索引
  idx <- which(colnames(fnca_df) == "時間排序") - 1

  DT::datatable(
    fnca_df %>% arrange(desc(時間排序)),         # 伺服端先排一次，保險
    rownames   = FALSE,
    escape     = FALSE,                          # 讓 <a> 變成可點連結
    selection  = "none",
    options = list(
      pageLength  = 3,
      lengthMenu  = c(3, 10, 20),
      order       = list(list(idx, "desc")),     # 以「時間排序」為預設排序（新到舊）
      columnDefs  = list(list(visible = FALSE, targets = idx))  # 隱藏排序欄
    ),
    extensions = "Buttons"
  )
})

  api_key <- "AIzaSyBsHXzqHPf8L27b_Ha3WnXgq-HUE-xgZ7Q"
  playlist_url <- "https://www.youtube.com/playlist?list=PLGdVI-6IKx-sMD_qer57zw3nZdx-S6xlv"

  # 從 URL 擷取 playlistId
  get_playlist_id <- function(url){
    sub(".*[?&]list=([^&]+).*", "\\1", url)
  }
  playlist_id <- get_playlist_id(playlist_url)

  # 取得清單內所有項目（分頁）
  fetch_playlist_items <- function(playlist_id, api_key, max_per_page = 50){
    base <- "https://www.googleapis.com/youtube/v3/playlistItems"
    out <- list(); token <- NULL
    repeat{
      res <- GET(base, query = list(
        part = "snippet,contentDetails",
        playlistId = playlist_id,
        maxResults = max_per_page,
        pageToken = token,
        key = api_key
      ))
      stop_for_status(res)
      j <- fromJSON(content(res, "text", encoding = "UTF-8"), flatten = TRUE)
      out <- append(out, list(j$items))
      token <- j$nextPageToken
      if (is.null(token)) break
    }
    bind_rows(out)
  }

  # 以 /videos 端點補齊時長等資訊（一次最多 50 筆 id）
  fetch_videos <- function(video_ids, api_key){
    base <- "https://www.googleapis.com/youtube/v3/videos"
    chunks <- split(video_ids, ceiling(seq_along(video_ids)/50))
    bind_rows(lapply(chunks, function(ids){
      res <- GET(base, query = list(
        id = paste(ids, collapse = ","),
        part = "contentDetails,statistics",
        key = api_key
      ))
      stop_for_status(res)
      fromJSON(content(res, "text", encoding = "UTF-8"), flatten = TRUE)$items
    }))
  }

  # 將 ISO8601 時長轉為 mm:ss / hh:mm:ss
  fmt_duration <- function(x){
    d <- suppressWarnings(lubridate::as.duration(lubridate::as.period(x)))
    secs <- as.integer(d)
    h <- secs %/% 3600; m <- (secs %% 3600) %/% 60; s <- secs %% 60
    ifelse(h > 0, sprintf("%d:%02d:%02d", h, m, s), sprintf("%d:%02d", m, s))
  }

  # 抓資料並整形
  items <- fetch_playlist_items(playlist_id, api_key)

  # 若清單為空，避免後續報錯
  if (nrow(items) == 0) {
    yt_df <- tibble::tibble(
      縮圖 = character(), 標題 = character(),
      時長 = character(), 觀看數 = character()
    )
  } else {
    vids  <- fetch_videos(items$contentDetails.videoId, api_key)

    yt_df <- items %>%
      transmute(
        videoId = contentDetails.videoId,
        title   = snippet.title,
        thumb   = coalesce(snippet.thumbnails.medium.url, snippet.thumbnails.default.url),
        url     = paste0("https://www.youtube.com/watch?v=", contentDetails.videoId)
      ) %>%
      left_join(
        vids %>% transmute(
          videoId = id,
          duration = contentDetails.duration,
          viewCount = suppressWarnings(as.numeric(statistics.viewCount))
        ),
        by = "videoId"
      ) %>%
      mutate(
        縮圖 = glue("<a href='{url}' target='_blank'><img src='{thumb}' height='60'></a>"),
        標題 = glue("<a href='{url}' target='_blank'>{htmltools::htmlEscape(title)}</a>"),
        時長   = fmt_duration(duration),
        觀看數 = ifelse(is.finite(viewCount), format(viewCount, big.mark = ","), NA_character_)
      ) %>%
      select(縮圖, 標題, 時長, 觀看數)
  }

  # DataTable（每頁 5 筆、無 Buttons）
  output$yt_tbl <- DT::renderDT({
    DT::datatable(
      yt_df,
      rownames = FALSE, escape = FALSE, selection = "none",
      options = list(
        pageLength = 3,
        lengthMenu = c(3, 10, 20),
        order = list(list(2, "desc"))  # 依上架日新→舊
      )
    )
  })

  # 本平臺參考文獻
  output$reference_list <- renderUI({
    HTML("
      <ul>
        <li><a href='https://tbiadata.tw/zh-hant/search/occurrence?record_type=occ&name=%E8%B1%B9%E8%B2%93&page=1&from=search&limit=10'>臺灣生物多樣性資訊聯盟：物種出現紀錄查詢</a></li>
        <a href='https://pid.tbiadata.tw/ark:/35232/d1ivfsmp'>ARK: 35232/d1ivfsmp</a>
        <li><a href='https://www.twlcat.org/'>台灣石虎保育協會</a></li>
        <li><a href='https://web3.nmns.edu.tw/exhibits/107/leopardcat/cont1.html'>國立自然科學博物館：認識石虎</a></li>
        <li><a href='https://conservation.forest.gov.tw/0002035'>農業部林業及自然保育署：石虎相關報告</a></li>
      </ul>
    ")
  })
}