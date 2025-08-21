UI = function() {
  dashboardPage(
    dashboardHeader(title = "石虎在哪兒？"),
    dashboardSidebar(
      collapsed = TRUE,
      sidebarMenu(
        # 以錨點連結取代 tabName
        menuItem("石虎小檔案",                 icon = icon("home"),     href = "#home"),
        menuItem("石虎互動地圖",         icon = icon("globe"),    href = "#map_fuzzy"),
        menuItem("互動任務卡",         icon = icon("map"),      href = "#game"),
        menuItem("資料索引",             icon = icon("table"),    href = "#data_index")
      )
    ),
    dashboardBody(
      # ===================== 單頁各區塊 =====================
      # --- 石虎小檔案 ---
      div(id = "home", class = "anchor-offset section-block",
      div(class = "section-header", "石虎小檔案"),
      fluidRow(
  valueBox("468–669 隻", "估計族群數", icon = icon("paw"), color = "yellow", width = 4),
  valueBox("165+ 起", "2020-2024 路殺", icon = icon("car"), color = "red", width = 4),
  valueBox("苗栗、臺中、南投", "主要分布地區", icon = icon("shield"), color = "aqua", width = 4)
  ),
  fluidRow(
    box(title = "石虎現況", width = 6, solidHeader = TRUE, collapsible = TRUE,
        HTML("
          <ul class='compact'>
            <li><b>分布</b>：以中低海拔淺山丘陵（約 1,500 公尺以下），多見於農地–森林交錯地帶。</li>
            <li><b>地位</b>：淺山生態系<b>頂級消費者</b>與<b>保護傘物種</b>。</li>
          </ul>
        ")
    ),
    box(title = "主要威脅", width = 6, solidHeader = TRUE, collapsible = TRUE,
        HTML("
          <ul class='compact'>
            <li><b>棲地破碎化</b>與開發；<b>道路路殺</b>。</li>
            <li><b>人虎衝突</b>：放養家禽遭掠食，引發陷阱/毒餌；<b>流浪犬貓</b>攻擊與疾病傳播；農藥/滅鼠藥</b>造成二次中毒風險。</li>
          </ul>
        ")
    )
  ),
  fluidRow(
    box(title = "保育行動", width = 6, solidHeader = TRUE, collapsible = TRUE,
        HTML("
          <ul class='compact'>
            <li><b>路殺熱點</b>：熱區圍網/導流/通道。</li>
            <li><b>犬貓管理</b>：繫繩、結紮、移除遊蕩犬貓。</li>
            <li><b>棲地連結</b>：設置/維護生態廊道。</li>
            <li><b>友善農法</b>：減少高風險藥劑，補助代替致死性控制。</li>
          </ul>
        ")
    ),
    box(title = "你我能做什麼", width = 6, solidHeader = TRUE, collapsible = TRUE,
        HTML("
          <ul class='compact'>
            <li>夜晚、清晨於西半部淺山地區駕駛車輛時，<b>降低車速、注意路況</b>。</li>
            <li><b>活體、路殺目擊請通報：<a href='https://ahutw.info/report.php' target='_blank'>https://ahutw.info/report.php</a></b>。</li>
            <li>犬貓飼主<b>繫繩、結紮</b>、不棄養寵物。</li>
            <li>支持<b>環境友善產品</b>，反對毒餌與獸鋏。</li>
          </ul>
        ")
    )
  )
),

      # --- 石虎互動地圖（模糊化資料） ---
      div(id = "map_fuzzy", class = "anchor-offset section-block",
        div(class = "section-header", "石虎互動地圖"),
        fluidRow(
          column(
            width = 10, offset = 1,  # ← 12 欄中的中間 10 欄
            box(
              title = "石虎出現分布(模糊化資料)", width = 12,
              leafletOutput("blur_map", height = 400)
            )
          ),
          box(title = "底圖圖層", width = 3,
            radioButtons(
              inputId = "basemap",
              label = "",
              choices = c("衛星圖", "地形圖 (中)", "Relief map (Eng)"),
              selected = "Relief map (Eng)"
            )
          ),
          box(title = "顯示方式", width = 3,
            radioButtons(
              inputId = "showtype",
              label = "",
              choices = c("原點" = "point", "聚合圓" = "cluster", "熱點圖" = "heatmap"),
              selected = "heatmap"
            )
          ),
          box(title = "縣市", width = 3,
            selectInput(
              inputId = "county_sel",
              label = "",
              choices = c("全部 All", unique(df$county)),
              selected = "全部 All",
              multiple = TRUE
            )
          ),
          box(title = "年份", width = 3, 
            selectInput(
              inputId = "year_sel", 
              label = "", 
              choices = c("全部 All", sort(unique(format(df$date, "%Y"))), "無年份 No record"), 
              selected = "全部 All", 
              multiple = TRUE
            )
          )
        ),
      ),

      # --- 互動任務卡小遊戲） ---
      div(id = "game", class = "anchor-offset section-block",
        div(class = "section-header", "互動任務卡"),
        fluidRow(
          box(
            title = tagList("保育知識小測驗"),
            width = 12, solidHeader = FALSE,
            # 科技感樣式
            tags$head(tags$style(HTML("
:root{
  --bg:#0b1220; --card:#e6eefc; --text:#1a2333; --muted:#9fb0c7;
  --ok:#16a34a;        /* 綠：正確 */
  --err:#dc2626;       /* 紅：錯誤 */
  --idle:#334155;      /* 灰：未作答/停用 */
  --stroke:#1a2333;
  --accent:#8b5cf6;    /* 紫：輔助 */
  --progress:rgba(59,130,246,.65);  /* 藍：進度 */
}
.quiz-wrap{background:linear-gradient(180deg, #e6eefc, #e6f4fc);
  border:1px solid var(--stroke); border-radius:16px; padding:18px; color:var(--text)}
.quiz-title{font-weight:800; font-size:18px; letter-spacing:.3px}
.quiz-img{border-radius:12px; margin:10px 0; width:100%; box-shadow:0 10px 24px rgba(0,0,0,.28)}

#quiz_panel > .chip{
  margin: 0 10px 14px 0;   /* 右側 10px、下方 14px 空隙 */
}
#quiz_panel > .quiz-wrap{
  margin-top: 6px;         /* 與上方晶片再加一點緩衝；可調 0~12 */
}

.chip{display:inline-flex; align-items:center; gap:6px; padding:6px 10px; border-radius:999px;
  background:rgba(255,255,255,.08); color:var(--text); font-size:12px; margin-right:8px}
.chip-ok {background:rgba(22,163,74,.18);  color:#d3ffe4; border:1px solid rgba(22,163,74,.4)}
.chip-err{background:rgba(220,38,38,.18); color:#ffe1e1; border:1px solid rgba(220,38,38,.4)}
.chip-idle{background:rgba(148,163,184,.16); color:#e2e8f0; border:1px solid rgba(148,163,184,.35)}
.chip-q{
  background:linear-gradient(90deg,#60A5FA,#3B82F6);  /* Sky→Blue */
  color:#FFFFFF; border:1px solid rgba(59,130,246,.65);
  text-shadow:0 1px 0 rgba(0,0,0,.22); font-weight:800;
}
.chip-score{
  background:linear-gradient(90deg,#A78BFA,#7C3AED);  /* Violet→Purple */
  color:#FFFFFF; border:1px solid rgba(124,58,237,.65);
  text-shadow:0 1px 0 rgba(0,0,0,.22); font-weight:800;
}

.choice-grid{display:grid; grid-template-columns:repeat(2,1fr); gap:12px}
.choice-btn{border:1px solid var(--stroke); background:rgba(255,255,255,.03); color:var(--text);
  border-radius:12px; padding:14px 16px; font-weight:600; transition:.18s all ease-in-out;
  text-align:left}
.choice-btn:hover{transform:translateY(-1px); box-shadow:0 10px 22px rgba(82,123,255,.24)}
.choice-btn.correct{background:rgba(22,163,74,.14); border-color:var(--ok); color:#334155}
.choice-btn.wrong  {background:rgba(220,38,38,.14); border-color:var(--err); color:#334155}
.choice-btn.disabled{opacity:.55; pointer-events:none}

.explain{
  margin-top:10px; padding:12px 14px; border-left:6px solid; border-radius:10px;
  color:#0f172a !important;           /* 預設深色字，避免過淡 */
}
.explain.ok{
  background:#d1fae5 !important;      /* emerald-100 */
  border-color:#10b981 !important;
}
.explain.err{
  background:#fee2e2 !important;      /* red-100 */
  border-color:#ef4444 !important;
}

/* 只針對『解析內容』的字色做強化（深綠／深紅），對比足夠 */
.explain.ok  .explain-text{ color:#064e3b !important; }  /* emerald-900 */
.explain.err .explain-text{ color:#7f1d1d !important; }  /* red-900  */

/* 『解析：』標籤本身維持深灰，清楚但不搶眼 */
.explain .label{
  color:#334155 !important; font-weight:900; letter-spacing:.3px; margin-right:6px;
}

.progress-wrap{display:grid; grid-template-columns:64px 1fr; gap:8px; align-items:center}
.prog-label{font-size:12px; color:var(--muted)}
.progress{height:10px; background:#141a26; border-radius:6px; overflow:hidden; border:1px solid var(--stroke)}
.bar-done{height:100%; background:var(--progress)}
.bar-correct{height:100%; background:var(--ok); position:relative; mix-blend-mode:screen; opacity:.95}

.legend{margin:6px 0 4px 0}
.legend .chip{margin-bottom:6px}
"))),
            uiOutput("quiz_panel")
          )
        )
      ),

      # --- 保育報告摘錄 ---
      tags$head(
  tags$style(HTML("
    .section-header { font-weight:700; font-size:20px; margin: 6px 0 12px; }
    .anchor-offset { scroll-margin-top: 80px; }
    ul.compact li { margin-bottom: 6px; }
  "))
),


      # --- 資料索引 ---
      div(
        id = "data_index", class = "anchor-offset section-block",
        div(class = "section-header", "資料索引"),
        fluidRow(
        box(
          title = "相關報告",
          width = 12, status = "primary", solidHeader = TRUE,

        # 概覽
        tags$div(
          class = "text-muted",
          HTML(
            paste0(
              "來源：<a href='https://conservation.forest.gov.tw/0002035' target='_blank'>自然保育網</a>",
              "、<a href='https://www.twlcat.org/%E7%A0%94%E7%A9%B6%E5%A0%B1%E5%91%8A/' target='_blank'>台灣石虎保育協會</a>",
              "　｜　最後更新：2025-08-16"
            )
          )
        ),
        tags$hr(),
        
        # 使用說明（可視需求保留或刪除）
        tags$p(class = "small text-muted", "KMZ 檔請以 Google Earth 開啟。"),

        # 資料表輸出
        DT::DTOutput("fnca_files")
      ),
        box(
          title = "專題影片",
          width = 12, status = "primary", solidHeader = TRUE,
          tags$div(
            class = "text-muted",
            HTML(
              paste0(
                "來源：<a href='https://www.youtube.com/@ourislandTAIWAN' target='_blank'>公共電視-我們的島</a>",
                "、<a href='https://www.youtube.com/@g8046000' target='_blank'>許伯&簡芝—倉鼠人</a>",
                "、<a href='https://www.youtube.com/@%E7%8B%A0%E6%84%9B%E6%BC%94-g5h' target='_blank'>狠愛演</a>",
                "、<a href='https://www.youtube.com/@%E8%80%81%E8%82%89%E9%9B%9C%E8%AB%87' target='_blank'>老肉雜談</a>",
                "、<a href='https://www.youtube.com/@FTV_News' target='_blank'>民視新聞網</a>",
                "、<a href='https://www.youtube.com/@1001taiwanstories' target='_blank'>台灣1001個故事</a>",
                "、<a href='https://www.youtube.com/@Ngtaiwan' target='_blank'>國家地理雜誌</a>",
                "　｜　總數：15部"
              )
            )
          ),
            tags$hr(),
            tags$p(class = "small text-muted",
             "點選縮圖或標題可直接開啟影片。"),
            DT::DTOutput("yt_tbl")
          ),
          box(title = "本平臺參考文獻", 
              width = 12, 
              status = "primary", 
              solidHeader = TRUE,
              htmlOutput("reference_list"))
      ),

      # --- 返回頂端按鈕 ---
      actionButton("backToTop", "回到頂端", icon = icon("arrow-up"))
    )
  )
  )
}
