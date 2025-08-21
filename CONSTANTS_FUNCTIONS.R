llama_retrieve_answer <- function(query_text) {
  api_key <- "llx-He8NGNKtO1ASA1ObE2yDOsWX2CB2J7x0ArJxEPVQCDFNUG1C"
  endpoint_url <- "https://api.cloud.llamaindex.ai/api/v1/pipelines/0fa0a070-a3c4-4ffa-9f93-9859ba5ceabe/retrieve"
  
  response <- POST(
    url = endpoint_url,
    add_headers(
      Authorization = paste("Bearer", api_key),
      "Content-Type" = "application/json"
    ),
    body = list(query = query_text),
    encode = "json"
  )
  
  if (status_code(response) == 200) {
    result <- content(response, as = "parsed", encoding = "UTF-8")
    answer <- paste(
      vapply(result$retrieval_nodes[1:5], function(x) x$node$text, character(1)),
      collapse = "\n\n"
    )
    return(answer)
  } else {
    return(status_code(response))
  }
}

KEY = "AIzaSyBaTHJTqCXAdaU_11L01CWTjIYe-mHYaEQ"


parse_time <- function(x){
  x <- str_squish(as.character(x))

  # 1) 完整日期（YYYY-MM-DD）
  d_ymd <- suppressWarnings(as.Date(x, format = "%Y-%m-%d"))

  # 2) 抽出「民國年」數字（2~3 位），轉西元
  roc_str <- str_match(x, "(\\d{2,3})年")[,2]
  roc_ad  <- suppressWarnings(as.integer(roc_str))
  ad_from_roc <- ifelse(!is.na(roc_ad), roc_ad + 1911L, NA_integer_)

  # 3) 抽出西元四位年
  y4_str <- str_match(x, "(19|20)\\d{2}")[,1]
  y4_int <- suppressWarnings(as.integer(y4_str))

  # 4) 決定年份
  yr <- ifelse(!is.na(d_ymd), as.integer(format(d_ymd, "%Y")),
               ifelse(!is.na(ad_from_roc), ad_from_roc, y4_int))

  # 若只有年份，設為當年 1/1；否則用完整日期
  out <- ifelse(!is.na(d_ymd), d_ymd,
                ifelse(!is.na(yr), as.Date(sprintf("%04d-01-01", yr)), NA))
  as.Date(out, origin = "1970-01-01")
}

# 將 A/B/C/D 或 1/2/3/4 轉為 1..4 的整數索引
.parse_answer_index <- function(x){
  v <- tolower(trimws(as.character(x)))
  v <- ifelse(v %in% c("a","b","c","d"),
              match(v, c("a","b","c","d")),
              suppressWarnings(as.integer(v)))
  ifelse(is.na(v) | v < 1 | v > 4, NA_integer_, v)
}

# 從 Excel 讀入並轉為題庫資料框（每列一題；choices 為 list-column）
load_question_bank <- function(path, sheet = 1){
  raw <- readxl::read_xlsx(path, sheet = sheet, col_types = "text")

  # 若有啟用欄，僅取啟用題目
  if ("啟用" %in% names(raw)) {
    enabled <- tolower(trimws(raw$啟用))
    raw <- raw[enabled %in% c("true","1","y","yes","是","啟用","t"), , drop = FALSE]
  }

  # 組合選項（自動忽略空白）
  choices_list <- pmap(raw[, intersect(c("選項A","選項B","選項C","選項D"), names(raw)), drop = FALSE],
                       ~ c(...)[nzchar(c(...))])

  tibble::tibble(
    id      = if ("題號" %in% names(raw)) raw$題號 else seq_len(nrow(raw)),
    text    = raw$題目,
    image   = if ("圖片" %in% names(raw)) raw$圖片 else NA_character_,
    choices = choices_list,
    answer  = .parse_answer_index(raw$正解),
    explain = if ("解析" %in% names(raw)) raw$解析 else NA_character_
  ) %>%
    # 基本驗證：至少 2 個選項、正解在範圍內
    rowwise() %>%
    filter(length(choices) >= 2, !is.na(answer), answer <= length(choices)) %>%
    ungroup()
}

# 從題庫中抽 n 題（不足時全取）
sample_questions <- function(bank, n = 4){
  if (nrow(bank) == 0) stop("題庫為空，請檢查 Excel 內容。")
  bank[sample(seq_len(nrow(bank)), size = min(n, nrow(bank))), , drop = FALSE]
}
