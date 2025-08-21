# app.R
library(shiny)
library(shinydashboard)
library(leaflet)
library(leaflet.extras)
library(DT)
library(plotly)
library(tidyverse)
library(httr)
library(jsonlite)
library(dplyr)
library(purrr)
library(tidyr)
library(stringr)
library(lubridate)
library(glue)
library(readxl)
library(tibble)

library(ellmer)  # 若非必要，先註解；若必要，請確保能在 shinyapps.io 安裝（見下文）

# 不要使用 setwd()；shinyapps.io 的工作目錄就是 app 根目錄
#setwd("C:/Users/teddy/Desktop/TBIA/Platform/Shiny")
# Shihu_v0

# 嚴格用相對路徑與 UTF-8 編碼
source("uii.R",                 local = TRUE, encoding = "UTF-8")
source("serverr.R",             local = TRUE, encoding = "UTF-8")
source("CSS.R",                local = TRUE, encoding = "UTF-8")
source("AI_Bot_CSS_HTML.R",    local = TRUE, encoding = "UTF-8")
source("AI_Bot_UI.R",          local = TRUE, encoding = "UTF-8")
source("AI_Bot_SERVER.R",      local = TRUE, encoding = "UTF-8")
source("CONSTANTS_FUNCTIONS.R", local = TRUE, encoding = "UTF-8")

# 資料讀取（相對路徑 + UTF-8）
df <- readr::read_tsv(
  file.path("data", "cat_points_blur_clean.txt"),
  show_col_types = FALSE,
  locale = readr::locale(encoding = "UTF-8")
)
df$date <- as.Date(df$date, format = "%Y-%m-%d")

# 組裝 ui/server 並回傳 shinyApp
ui <- tagList(
  AI_Bot_UI(),
  UI(),
  CSS_UI()
)

server <- function(input, output, session) {
  AI_Bot_Server(input, output, session)
  SERVER(input, output, session)
}

shinyApp(ui = ui, server = server)

  