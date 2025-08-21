CSS_UI = function() {
  tags$head(
    tags$style(HTML("
      /* 主色（側邊欄、Header） */
      .skin-blue .main-header .navbar,
      .skin-blue .main-header .logo,
      .skin-blue .main-sidebar {
        background-color: #A16D28 !important;
      }
      /* 主色文字 */
      .skin-blue .main-header .logo,
      .skin-blue .main-header .navbar .sidebar-toggle {
        color: #fff !important;
      }
      /* 側邊欄選取項目背景 */
      .skin-blue .main-sidebar .sidebar .active a {
        background-color: #819067 !important;
        color: #fff !important;
      }
      /* 側邊欄 hover 效果 */
      .skin-blue .main-sidebar .sidebar a:hover {
        background-color: #e9f5ef !important;
        color: #748873 !important;
      }
      /* box 標頭主色條 */
      .box.box-solid.box-primary>.box-header {
        background: #748873 !important;
        color: #fff !important;
      }
      /* box 主色框線 */
      .box.box-solid.box-primary {
        border: 1px solid #E5E0D8 !important;
      }
      /* 主按鈕主色 */
      .btn-primary {
        background-color: #D1A980 !important;
        border-color: #D1A980 !important;
      }
      html { scroll-behavior: smooth; }
      /* 補償固定 header 高度（約 50px），避免錨點被蓋住 */
      .anchor-offset { position: relative; }
      .anchor-offset::before {
        content: '';
        display: block;
        height: 60px;          /* 依實際 header 高度微調 */
        margin-top: -60px;     /* 與上面高度一致的負值 */
        visibility: hidden;
      }
      /* 可選：區段標題風格 */
      .section-title { font-size: 20px; font-weight: 700; margin: 10px 0 6px; }
      /* 浮動返回頂端按鈕 */
      #backToTop {
        position: fixed; right: 20px; bottom: 20px; z-index: 9999;
        display: none; border-radius: 24px;
      }
      /* 區段大標題樣式 */
      .section-header {
        background-color: #f5f5f5;
        padding: 12px 20px;
        margin-bottom: 10px;
        border-left: 6px solid #748873;
        font-size: 20px;
        font-weight: bold;
      }
      /* 區段底部間距 */
      .section-block {
        margin-bottom: 40px;
      }

      .tooltip-inner {
      background-color: #D1A980 !important;
      color: #000 !important;       /* 文字用黑色，對比清楚 */
      font-size: 13px;
    }
    .tooltip.bs-tooltip-top .tooltip-arrow::before,
    .tooltip.bs-tooltip-auto[x-placement^=top] .tooltip-arrow::before {
      border-top-color: #D1A980 !important;
    }
    .tooltip.bs-tooltip-bottom .tooltip-arrow::before,
    .tooltip.bs-tooltip-auto[x-placement^=bottom] .tooltip-arrow::before {
      border-bottom-color: #D1A980 !important;
    }
    .tooltip.bs-tooltip-left .tooltip-arrow::before,
    .tooltip.bs-tooltip-auto[x-placement^=left] .tooltip-arrow::before {
      border-left-color: #D1A980 !important;
    }
    .tooltip.bs-tooltip-right .tooltip-arrow::before,
    .tooltip.bs-tooltip-auto[x-placement^=right] .tooltip-arrow::before {
      border-right-color: #D1A980 !important;
    }
    ")),
    tags$script(HTML("
      // 顯示 / 隱藏返回頂端按鈕
      document.addEventListener('scroll', function() {
        var btn = document.getElementById('backToTop');
        if (!btn) return;
        if (window.scrollY > 300) { btn.style.display = 'block'; }
        else { btn.style.display = 'none'; }
      });
      // 修正同頁錨點跳轉（若需額外控制，可在此攔截）
      document.querySelectorAll('a[href^=\"#\"]').forEach(function(a){
        a.addEventListener('click', function(e){
      // 允許瀏覽器原生平滑滾動，若有特殊需求可自行實作
        });
      });
      Shiny.addCustomMessageHandler('scrollTop', function(_) {
        window.scrollTo({ top: 0, behavior: 'smooth' });
      });
    "))
  )
}

