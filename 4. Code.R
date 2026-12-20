# ==============================================================================
# 04_trend_analysis_SAFE_RUN_SE_TURKIYE.R
# Stage 4: Trend Analysis (1981-2025) - Zero-stop, self-healing run
# ==============================================================================

options(stringsAsFactors = FALSE)
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
})

has_openxlsx  <- requireNamespace("openxlsx", quietly = TRUE)
has_trend     <- requireNamespace("trend", quietly = TRUE)
has_modmk     <- requireNamespace("modifiedmk", quietly = TRUE)
has_patchwork <- requireNamespace("patchwork", quietly = TRUE)
if (has_openxlsx)  suppressPackageStartupMessages(library(openxlsx))
if (has_patchwork) suppressPackageStartupMessages(library(patchwork))

prov_map <- c(
  "Ad??yaman" = "Adiyaman", "Adiyaman" = "Adiyaman",
  "Batman" = "Batman",
  "Diyarbak??r" = "Diyarbakir", "Diyarbakir" = "Diyarbakir",
  "Gaziantep" = "Gaziantep", "Kilis" = "Kilis", "Mardin" = "Mardin", "Siirt" = "Siirt",
  "????rnak" = "Sirnak", "Sirnak" = "Sirnak",
  "??anl??urfa" = "Sanliurfa", "Sanliurfa" = "Sanliurfa"
)
prov_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis", "Mardin", "Siirt", "Sirnak", "Sanliurfa")

# 1. Locate files
roots <- unique(c(
  getwd(), path.expand("~"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "Desktop"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Desktop")
))
roots <- roots[dir.exists(roots)]

all_rds <- unique(unlist(lapply(roots, function(d) {
  list.files(d, pattern = "\\.rds$", recursive = TRUE, full.names = TRUE, ignore.case = TRUE)
})))

fwi_hits <- all_rds[grepl("fwi_se_turkiye|fwi.*daily", basename(all_rds), ignore.case = TRUE)]
raw_hits <- all_rds[grepl("nasa_power_se_turkiye.*daily", basename(all_rds), ignore.case = TRUE)]

compute_fwi_builtin <- function(temp, rh, ws_kmh, prec, mon, ffmc0 = 85, dmc0 = 6, dc0 = 15) {
  n <- length(temp); FWI <- numeric(n)
  ffmc_prev <- ffmc0; dmc_prev <- dmc0; dc_prev <- dc0
  el <- c(6.5, 7.5, 9.0, 12.8, 13.9, 13.9, 12.4, 10.9, 9.4, 8.0, 7.0, 6.0)
  fl <- c(-1.6, -1.6, -1.6, 0.9, 3.8, 5.8, 6.4, 5.0, 2.4, 0.4, -1.6, -1.6)
  for (i in seq_len(n)) {
    t <- if (is.finite(temp[i])) temp[i] else 20
    h <- min(max(if (is.finite(rh[i])) rh[i] else 50, 1), 100)
    w <- max(if (is.finite(ws_kmh[i])) ws_kmh[i] else 0, 0)
    r <- max(if (is.finite(prec[i])) prec[i] else 0, 0)
    m <- min(max(as.integer(mon[i]), 1L), 12L)
    mo <- 147.2 * (101.0 - ffmc_prev) / (59.5 + ffmc_prev)
    if (r > 0.5) {
      rf <- r - 0.5
      mo <- min(mo + 42.5 * rf * exp(-100.0 / (251.0 - mo)) * (1.0 - exp(-6.93 / rf)), 250.0)
    }
    ed <- 0.942 * (h^0.679) + 11.0 * exp((h - 100.0) / 10.0) + 0.18 * (21.1 - t) * (1.0 - exp(-0.115 * h))
    ew <- 0.618 * (h^0.753) + 10.0 * exp((h - 100.0) / 10.0) + 0.18 * (21.1 - t) * (1.0 - exp(-0.115 * h))
    kl <- 0.424 * (1.0 - (h / 100.0)^1.7) + 0.0694 * sqrt(w) * (1.0 - (h / 100.0)^8)
    kw <- kl * (0.581 * exp(0.0365 * t))
    m_cur <- if (mo > ed) ed + (mo - ed) * 10.0^(-kw) else if (mo < ew) ew - (ew - mo) * 10.0^(-kw) else mo
    ffmc_cur <- min(max(59.5 * (250.0 - m_cur) / (147.2 + m_cur), 0), 101)
    mr <- 20.0 + exp(5.6348 - dmc_prev / 43.43)
    b <- if (dmc_prev <= 33.0) 100.0 / (0.5 + 0.3 * dmc_prev) else if (dmc_prev <= 65.0) 14.0 - 1.3 * log(dmc_prev) else 6.2 * log(dmc_prev) - 17.2
    dmc_r <- if (r > 1.5) max(dmc_prev + 1000.0 * (0.92 * r - 1.27) / (48.77 + b * (0.92 * r - 1.27)), 0) else dmc_prev
    dmc_cur <- dmc_r + if (t > -1.1) max((t + 1.1) * (100.0 - h) * el[m] * 0.000001, 0) else 0
    q0 <- 800.0 * exp(-dc_prev / 400.0)
    dc_r <- if (r > 2.8) max(400.0 * log(800.0 / (q0 + 3.937 * (0.83 * r - 1.27))), 0) else dc_prev
    dc_cur <- dc_r + 0.5 * if (t > -2.8) max((t + 2.8) * 0.36 + fl[m], 0) else 0
    m_f <- 147.2 * (101.0 - ffmc_cur) / (59.5 + ffmc_cur)
    isi_cur <- 0.208 * exp(0.05039 * w) * 91.9 * exp(-0.1386 * m_f) * (1.0 + (m_f^5.31) / 4.93e7)
    bui_cur <- if (dc_cur == 0) 0 else if (dmc_cur <= 0.4 * dc_cur) 0.8 * dmc_cur * dc_cur / (dmc_cur + 0.4 * dc_cur) else max(dmc_cur - (1.0 - 0.8 * dc_cur / (dmc_cur + 0.4 * dc_cur)) * (0.92 + (0.0114 * dmc_cur)^1.7), 0)
    f_d <- if (bui_cur <= 80.0) 0.626 * (bui_cur^0.809) + 2.0 else 1000.0 / (25.0 + 108.64 * exp(-0.023 * bui_cur))
    b_val <- 0.1 * isi_cur * f_d
    FWI[i] <- if (b_val > 1.0) exp(2.72 * (0.434 * log(b_val))^0.647) else b_val
    ffmc_prev <- ffmc_cur; dmc_prev <- dmc_cur; dc_prev <- dc_cur
  }
  FWI
}

if (length(fwi_hits) > 0) {
  cat("[Stage 4] Using FWI RDS:", fwi_hits[1], "\n")
  fwi_daily <- readRDS(fwi_hits[1])
} else if (length(raw_hits) > 0) {
  cat("[Stage 4] Computing FWI fallback from NASA POWER RDS:", raw_hits[1], "\n")
  raw_dat <- readRDS(raw_hits[1]) %>%
    mutate(date = as.Date(date),
           prov_c = ifelse(as.character(province) %in% names(prov_map), prov_map[as.character(province)], as.character(province))) %>%
    filter(prov_c %in% prov_order)
  fwi_daily <- bind_rows(lapply(prov_order, function(pv) {
    sub <- raw_dat %>% filter(prov_c == pv) %>% arrange(date)
    if (nrow(sub) == 0) return(NULL)
    data.frame(province = pv, date = sub$date,
               FWI = compute_fwi_builtin(sub$T2M_MAX, sub$RH2M, sub$WS10M * 3.6, sub$PRECTOTCORR, month(sub$date)))
  }))
} else {
  cat("[ERROR] No RDS found. Available RDS files:\n")
  print(all_rds)
  fwi_daily <- NULL
}

if (!is.null(fwi_daily)) {
  fwi_daily <- fwi_daily %>%
    mutate(
      date = as.Date(date),
      prov_c = ifelse(as.character(province) %in% names(prov_map), prov_map[as.character(province)], as.character(province)),
      province = factor(prov_c, levels = prov_order),
      year = year(date), month = month(date)
    ) %>%
    filter(!is.na(province), is.finite(FWI))
  
  docs_cands <- c(
    file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
    file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
    file.path(Sys.getenv("USERPROFILE"), "Documents"),
    path.expand("~")
  )
  docs_root <- docs_cands[dir.exists(docs_cands)][1]
  out_dir <- file.path(docs_root, "fire_weather_stage4_trends_results")
  fig_dir <- file.path(out_dir, "figures")
  csv_dir <- file.path(out_dir, "tables_csv")
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create(csv_dir, recursive = TRUE, showWarnings = FALSE)
  
  annual_fwi  <- fwi_daily %>% group_by(province, year) %>% summarise(FWI_mean = mean(FWI, na.rm = TRUE), .groups = "drop")
  monthly_fwi <- fwi_daily %>% group_by(province, year, month) %>% summarise(FWI_mean = mean(FWI, na.rm = TRUE), .groups = "drop")
  
  mk_fn <- function(x) {
    x <- x[is.finite(x)]; n <- length(x)
    if (n < 4) return(list(tau = NA_real_, S = NA_real_, p = NA_real_))
    if (has_trend) {
      r <- tryCatch(trend::mk.test(x), error = function(e) NULL)
      if (!is.null(r)) return(list(tau = as.numeric(r$estimates["tau"]), S = as.numeric(r$estimates["S"]), p = as.numeric(r$p.value)))
    }
    s_val <- sum(sapply(seq_len(n - 1), function(i) sum(sign(x[(i + 1):n] - x[i]))))
    var_s <- n * (n - 1) * (2 * n + 5) / 18
    z <- if (s_val > 0) (s_val - 1) / sqrt(var_s) else if (s_val < 0) (s_val + 1) / sqrt(var_s) else 0
    list(tau = s_val / (n * (n - 1) / 2), S = s_val, p = 2 * (1 - pnorm(abs(z))))
  }
  
  sen_fn <- function(x, yrs) {
    ok <- is.finite(x) & is.finite(yrs); x <- x[ok]; yrs <- yrs[ok]
    if (length(x) < 3) return(NA_real_)
    if (has_trend) {
      r <- tryCatch(trend::sens.slope(x), error = function(e) NULL)
      if (!is.null(r)) return(as.numeric(r$estimates))
    }
    slopes <- unlist(lapply(seq_len(length(x) - 1), function(i) {
      dy <- yrs[(i + 1):length(x)] - yrs[i]
      (x[(i + 1):length(x)][dy != 0] - x[i]) / dy[dy != 0]
    }))
    median(slopes, na.rm = TRUE)
  }
  
  mmk_fn <- function(x) {
    x <- x[is.finite(x)]
    if (length(x) < 5) return(list(z = NA_real_, p = NA_real_))
    if (has_modmk) {
      r <- tryCatch(modifiedmk::mmkh(x), error = function(e) NULL)
      if (!is.null(r)) return(list(z = as.numeric(r["New Z"]), p = as.numeric(r["New P-value"])))
    }
    n <- length(x)
    r1 <- suppressWarnings(cor(head(x, -1), tail(x, -1), use = "complete.obs"))
    r1 <- if (is.finite(r1)) max(min(r1, 0.9), -0.5) else 0
    mk_b <- mk_fn(x)
    var_s <- n * (n - 1) * (2 * n + 5) / 18 * ((1 + r1) / (1 - r1))
    z_c <- if (mk_b$S > 0) (mk_b$S - 1) / sqrt(var_s) else if (mk_b$S < 0) (mk_b$S + 1) / sqrt(var_s) else 0
    list(z = z_c, p = 2 * (1 - pnorm(abs(z_c))))
  }
  
  smk_fn <- function(df_m) {
    if (has_trend) {
      ts_obj <- ts(df_m %>% arrange(year, month) %>% pull(FWI_mean), start = c(min(df_m$year), 1), frequency = 12)
      r <- tryCatch(trend::smk.test(ts_obj), error = function(e) NULL)
      if (!is.null(r)) return(list(S = as.numeric(r$estimates["S"]), p = as.numeric(r$p.value)))
    }
    S_tot <- 0; V_tot <- 0
    for (m in 1:12) {
      xm <- df_m %>% filter(month == m) %>% arrange(year) %>% pull(FWI_mean)
      xm <- xm[is.finite(xm)]; nm <- length(xm)
      if (nm >= 4) {
        S_tot <- S_tot + sum(sapply(seq_len(nm - 1), function(i) sum(sign(xm[(i + 1):nm] - xm[i]))))
        V_tot <- V_tot + nm * (nm - 1) * (2 * nm + 5) / 18
      }
    }
    z <- if (V_tot > 0) S_tot / sqrt(V_tot) else 0
    list(S = S_tot, p = 2 * (1 - pnorm(abs(z))))
  }
  
  trend_tbl <- bind_rows(lapply(prov_order, function(pv) {
    sa <- annual_fwi %>% filter(province == pv) %>% arrange(year)
    sm <- monthly_fwi %>% filter(province == pv) %>% arrange(year, month)
    if (nrow(sa) < 5) return(NULL)
    mk_r <- mk_fn(sa$FWI_mean); sen_s <- sen_fn(sa$FWI_mean, sa$year)
    mmk_r <- mmk_fn(sa$FWI_mean); smk_r <- smk_fn(sm)
    fit <- lm(FWI_mean ~ year, data = sa); fsum <- summary(fit)
    data.frame(
      province = pv, n_years = nrow(sa), mean_FWI = mean(sa$FWI_mean),
      MK_tau = mk_r$tau, MK_p = mk_r$p,
      Sen_per_yr = sen_s, Sen_per_dec = sen_s * 10,
      Sen_pct_dec = (sen_s * 10 / mean(sa$FWI_mean)) * 100,
      ModMK_Z = mmk_r$z, ModMK_p = mmk_r$p,
      SeasonalMK_S = smk_r$S, SeasonalMK_p = smk_r$p,
      OLS_per_yr = coef(fit)[2], OLS_per_dec = coef(fit)[2] * 10,
      OLS_R2 = fsum$r.squared, OLS_p = fsum$coefficients[2, 4]
    )
  })) %>% mutate(province = factor(province, levels = prov_order))
  
  write.csv(trend_tbl,  file.path(csv_dir, "Stage4_Trend_Summary.csv"), row.names = FALSE)
  write.csv(annual_fwi, file.path(csv_dir, "Stage4_Annual_FWI.csv"), row.names = FALSE)
  
  xlsx_path <- file.path(out_dir, "stage4_trend_analysis_1981_2025.xlsx")
  if (has_openxlsx) {
    try({
      wb <- openxlsx::createWorkbook()
      openxlsx::addWorksheet(wb, "Trend_Summary"); openxlsx::writeData(wb, "Trend_Summary", trend_tbl)
      openxlsx::addWorksheet(wb, "Annual_FWI");    openxlsx::writeData(wb, "Annual_FWI", annual_fwi)
      openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
    }, silent = TRUE)
  }
  
  theme_pub <- theme_bw(base_size = 11) + theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold"))
  
  p1 <- ggplot(annual_fwi, aes(x = year, y = FWI_mean)) +
    geom_line(color = "#2B5C8F", linewidth = 0.7) +
    geom_smooth(method = "lm", se = TRUE, color = "#B2182B", fill = "#F4A582", alpha = 0.25) +
    facet_wrap(~ province, ncol = 3, scales = "free_y") + theme_pub +
    labs(title = "1. Annual Mean FWI Trends & OLS Regression (1981-2025)", x = "Year", y = "Mean FWI")
  ggsave(file.path(fig_dir, "fig1_annual_fwi_ols.png"), p1, width = 11.5, height = 8.2, dpi = 300)
  
  p2 <- trend_tbl %>% select(province, Sen_per_dec, OLS_per_dec) %>%
    pivot_longer(-province, names_to = "est", values_to = "val") %>%
    ggplot(aes(x = reorder(province, val), y = val, fill = est)) +
    geom_hline(yintercept = 0, linetype = "dashed") + geom_col(position = "dodge", color = "grey25") +
    coord_flip() + theme_pub +
    labs(title = "2. Sen's Slope vs. OLS Slope (per decade)", x = "Province", y = "FWI / decade")
  ggsave(file.path(fig_dir, "fig2_sen_vs_ols.png"), p2, width = 10, height = 5.6, dpi = 300)
  
  p3 <- trend_tbl %>% select(province, MK_p, ModMK_p, SeasonalMK_p, OLS_p) %>%
    pivot_longer(-province, names_to = "test", values_to = "p") %>%
    ggplot(aes(x = test, y = province, fill = p)) +
    geom_tile(color = "white") + geom_text(aes(label = sprintf("%.3f", p)), size = 3) +
    scale_fill_gradientn(colors = c("#A50026", "#F46D43", "#FEE090", "#E0F3F8"), limits = c(0, 1)) +
    theme_pub + labs(title = "3. Trend Test p-values Heatmap", x = "Test", y = "Province")
  ggsave(file.path(fig_dir, "fig3_pvalues_heatmap.png"), p3, width = 10, height = 5.6, dpi = 300)
  
  p4 <- ggplot(trend_tbl, aes(x = Sen_pct_dec, y = MK_tau, label = province)) +
    geom_hline(yintercept = 0, linetype = "dashed") + geom_vline(xintercept = 0, linetype = "dashed") +
    geom_point(size = 3.5, color = "#B2182B") + geom_text(vjust = -0.9, size = 3.2) + theme_pub +
    labs(title = "4. Mann-Kendall Tau vs. Sen's Slope (%/decade)", x = "% / decade", y = "Tau")
  ggsave(file.path(fig_dir, "fig4_tau_vs_sen_pct.png"), p4, width = 9.5, height = 5.6, dpi = 300)
  
  p5 <- ggplot(trend_tbl, aes(x = reorder(province, OLS_R2), y = OLS_R2)) +
    geom_col(fill = "#3B528B", color = "grey25") + coord_flip() + theme_pub +
    labs(title = "5. Linear Regression R^2", x = "Province", y = "R^2")
  ggsave(file.path(fig_dir, "fig5_ols_r2.png"), p5, width = 9.2, height = 5.4, dpi = 300)
  
  if (interactive()) View(trend_tbl, title = "Stage4_Trends")
  if (.Platform$OS.type == "windows") {
    shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
    shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
  }
  cat("[DONE] Stage 4 outputs in:", out_dir, "\n")
}