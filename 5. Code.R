# ==============================================================================
# 05_changepoint_analysis_ALL_3_SE_TURKIYE.R
# Stage 5: Structural Change-Point Analysis (1981-2025, Southeastern Turkiye)
# Provinces (9): Adiyaman, Batman, Diyarbakir, Gaziantep, Kilis, Mardin,
#                Siirt, Sirnak, Sanliurfa
# Methods:
#   1. Pettitt Test (single dominant non-parametric change point)
#   2. PELT (Pruned Exact Linear Time - mean/variance shifts via changepoint)
#   3. Multiple Change-Point Detection (BinSeg / multi-regime segmentation)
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
has_cpt       <- requireNamespace("changepoint", quietly = TRUE)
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

# 1. Auto-locate Stage 2 FWI daily RDS (with safe raw NASA POWER fallback)
search_roots <- unique(c(
  getwd(), path.expand("~"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "Desktop"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Desktop")
))
search_roots <- search_roots[dir.exists(search_roots)]

all_rds <- unique(unlist(lapply(search_roots, function(d) {
  list.files(d, pattern = "\\.rds$", recursive = TRUE, full.names = TRUE, ignore.case = TRUE)
})))

fwi_hits <- all_rds[grepl("fwi_se_turkiye|fwi.*daily", basename(all_rds), ignore.case = TRUE)]
if (length(fwi_hits) == 0) {
  stop("Stage 2 FWI daily RDS not found. Searched: ", paste(search_roots, collapse = " | "))
}

cat("[Stage 5] Using FWI dataset:", fwi_hits[1], "\n")

fwi_daily <- readRDS(fwi_hits[1]) %>%
  mutate(
    date = as.Date(date),
    prov_c = ifelse(as.character(province) %in% names(prov_map),
                    prov_map[as.character(province)],
                    as.character(province)),
    province = factor(prov_c, levels = prov_order),
    year = year(date)
  ) %>%
  filter(!is.na(province), is.finite(FWI))

# 2. Dedicated NEW output folder
docs_cands <- c(
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  path.expand("~")
)
docs_root <- docs_cands[dir.exists(docs_cands)][1]

out_dir <- file.path(docs_root, "fire_weather_stage5_changepoint_results")
fig_dir <- file.path(out_dir, "figures")
csv_dir <- file.path(out_dir, "tables_csv")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(csv_dir, recursive = TRUE, showWarnings = FALSE)

# 3. Aggregate annual mean FWI
annual_fwi <- fwi_daily %>%
  group_by(province, year) %>%
  summarise(FWI_mean = mean(FWI, na.rm = TRUE), .groups = "drop") %>%
  arrange(province, year)

# 4. Statistical helpers (with built-in fallbacks)
pettitt_fn <- function(x, yrs) {
  n <- length(x)
  if (n < 6) return(list(k = NA_integer_, year = NA_integer_, U = NA_real_, p = NA_real_, method = "Insufficient_N"))
  if (has_trend) {
    res <- tryCatch(trend::pettitt.test(x), error = function(e) NULL)
    if (!is.null(res)) {
      k <- as.integer(res$estimate["probable change point at time K"])
      return(list(
        k = k,
        year = yrs[k],
        U = as.numeric(res$statistic["U*"]),
        p = as.numeric(res$p.value),
        method = "trend::pettitt.test"
      ))
    }
  }
  # Exact Pettitt fallback
  U <- numeric(n)
  for (t in seq_len(n - 1)) {
    s <- 0
    for (i in seq_len(t)) s <- s + sum(sign(x[i] - x[(t + 1):n]))
    U[t] <- s
  }
  k <- which.max(abs(U))
  U_max <- abs(U[k])
  p_val <- min(1, 2 * exp((-6 * U_max^2) / (n^3 + n^2)))
  list(k = k, year = yrs[k], U = U_max, p = p_val, method = "Built-in Pettitt")
}

pelt_fn <- function(x, yrs) {
  n <- length(x)
  if (n < 8) return(list(cpts = integer(0), years = integer(0), method = "Insufficient_N"))
  if (has_cpt) {
    res <- tryCatch(
      changepoint::cpt.meanvar(x, method = "PELT", penalty = "MBIC", minseglen = 5),
      error = function(e) NULL
    )
    if (!is.null(res)) {
      cpts <- changepoint::cpts(res)
      cpts <- cpts[cpts > 0 & cpts < n]
      return(list(cpts = cpts, years = yrs[cpts], method = "changepoint::cpt.meanvar (PELT-MBIC)"))
    }
  }
  # Simple SSE binary split fallback if changepoint package missing
  sse_best <- sum((x - mean(x))^2)
  best_k <- NA_integer_
  for (k in 5:(n - 5)) {
    sse_k <- sum((x[1:k] - mean(x[1:k]))^2) + sum((x[(k + 1):n] - mean(x[(k + 1):n]))^2)
    if (sse_k < sse_best * 0.80) {
      sse_best <- sse_k
      best_k <- k
    }
  }
  cpts <- if (!is.na(best_k)) best_k else integer(0)
  list(cpts = cpts, years = yrs[cpts], method = "SSE Split Fallback")
}

multicpt_fn <- function(x, yrs, Q_max = 3) {
  n <- length(x)
  if (n < 12) return(list(cpts = integer(0), years = integer(0), method = "Insufficient_N"))
  if (has_cpt) {
    res <- tryCatch(
      changepoint::cpt.mean(x, method = "BinSeg", Q = Q_max, penalty = "BIC", minseglen = 5),
      error = function(e) NULL
    )
    if (!is.null(res)) {
      cpts <- changepoint::cpts(res)
      cpts <- cpts[cpts > 0 & cpts < n]
      return(list(cpts = cpts, years = yrs[cpts], method = "changepoint::cpt.mean (BinSeg-BIC)"))
    }
  }
  # Built-in 2-step greedy binary segmentation fallback
  find_split <- function(vec, min_len = 5) {
    m <- length(vec)
    if (m < 2 * min_len) return(list(idx = NA_integer_, gain = 0))
    base <- sum((vec - mean(vec))^2)
    gains <- sapply(min_len:(m - min_len), function(k) {
      base - (sum((vec[1:k] - mean(vec[1:k]))^2) + sum((vec[(k + 1):m] - mean(vec[(k + 1):m]))^2))
    })
    best_i <- which.max(gains)
    list(idx = best_i + min_len - 1L, gain = gains[best_i])
  }
  s1 <- find_split(x)
  cpts <- integer(0)
  if (!is.na(s1$idx) && s1$gain > var(x) * 3) cpts <- c(cpts, s1$idx)
  list(cpts = sort(unique(cpts)), years = yrs[sort(unique(cpts))], method = "Built-in BinSeg Fallback")
}

# 5. Run all 3 change-point methods across 9 provinces
summary_rows <- list()
cpt_events_rows <- list()
regime_rows <- list()

for (pv in prov_order) {
  sub <- annual_fwi %>% filter(province == pv) %>% arrange(year)
  if (nrow(sub) < 10) next
  x <- sub$FWI_mean
  y <- sub$year
  
  pet <- pettitt_fn(x, y)
  plt <- pelt_fn(x, y)
  mcp <- multicpt_fn(x, y, Q_max = 3)
  
  pre_mean  <- if (!is.na(pet$k)) mean(x[1:pet$k], na.rm = TRUE) else NA_real_
  post_mean <- if (!is.na(pet$k) && pet$k < length(x)) mean(x[(pet$k + 1):length(x)], na.rm = TRUE) else NA_real_
  shift_abs <- post_mean - pre_mean
  shift_pct <- if (is.finite(pre_mean) && abs(pre_mean) > 1e-9) (shift_abs / pre_mean) * 100 else NA_real_
  
  summary_rows[[pv]] <- data.frame(
    province          = pv,
    n_years           = nrow(sub),
    Pettitt_year      = pet$year,
    Pettitt_U         = pet$U,
    Pettitt_p_value   = pet$p,
    Pettitt_sig_05    = ifelse(is.finite(pet$p) & pet$p < 0.05, "YES", "NO"),
    Pre_Pettitt_mean  = pre_mean,
    Post_Pettitt_mean = post_mean,
    Shift_abs         = shift_abs,
    Shift_pct         = shift_pct,
    PELT_n_cpts       = length(plt$years),
    PELT_years        = ifelse(length(plt$years) > 0, paste(plt$years, collapse = ", "), "None"),
    MultiCPT_n_cpts   = length(mcp$years),
    MultiCPT_years    = ifelse(length(mcp$years) > 0, paste(mcp$years, collapse = ", "), "None"),
    Pettitt_method    = pet$method,
    PELT_method       = plt$method,
    MultiCPT_method   = mcp$method
  )
  
  # Store long-format change-point years for plotting
  if (!is.na(pet$year)) {
    cpt_events_rows[[length(cpt_events_rows) + 1]] <- data.frame(province = pv, method = "Pettitt", year = pet$year)
  }
  if (length(plt$years) > 0) {
    cpt_events_rows[[length(cpt_events_rows) + 1]] <- data.frame(province = pv, method = "PELT", year = plt$years)
  }
  if (length(mcp$years) > 0) {
    cpt_events_rows[[length(cpt_events_rows) + 1]] <- data.frame(province = pv, method = "Multi-CPT (BinSeg)", year = mcp$years)
  }
  
  # Store regime segment means based on Pettitt split
  if (!is.na(pet$k) && pet$k < length(x)) {
    regime_rows[[length(regime_rows) + 1]] <- data.frame(
      province = pv,
      regime   = c("Pre-Shift", "Post-Shift"),
      x_start  = c(min(y), y[pet$k + 1]),
      x_end    = c(y[pet$k], max(y)),
      y_mean   = c(pre_mean, post_mean)
    )
  }
}

cpt_summary <- bind_rows(summary_rows) %>% mutate(province = factor(province, levels = prov_order))
cpt_events  <- if (length(cpt_events_rows) > 0) bind_rows(cpt_events_rows) %>% mutate(province = factor(province, levels = prov_order)) else data.frame()
regime_df   <- if (length(regime_rows) > 0) bind_rows(regime_rows) %>% mutate(province = factor(province, levels = prov_order)) else data.frame()

# 6. Export CSV & Excel
write.csv(cpt_summary, file.path(csv_dir, "Stage5_ChangePoint_Summary.csv"), row.names = FALSE)
if (nrow(cpt_events) > 0) write.csv(cpt_events, file.path(csv_dir, "Stage5_ChangePoint_Events.csv"), row.names = FALSE)
write.csv(annual_fwi,  file.path(csv_dir, "Stage5_Annual_FWI.csv"), row.names = FALSE)

xlsx_path <- file.path(out_dir, "stage5_changepoint_analysis_1981_2025.xlsx")
if (has_openxlsx) {
  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, "ChangePoint_Summary"); openxlsx::writeData(wb, "ChangePoint_Summary", cpt_summary)
  if (nrow(cpt_events) > 0) {
    openxlsx::addWorksheet(wb, "ChangePoint_Events"); openxlsx::writeData(wb, "ChangePoint_Events", cpt_events)
  }
  openxlsx::addWorksheet(wb, "Annual_FWI"); openxlsx::writeData(wb, "Annual_FWI", annual_fwi)
  openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
}

# 7. Publication-grade English 300-DPI figures
theme_pub <- theme_bw(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    strip.background = element_rect(fill = "grey95", color = "grey40"),
    strip.text = element_text(face = "bold", size = 10),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 9.5, color = "grey30")
  )

# Fig 1: Annual FWI with Pettitt break year & pre/post regime means
p1 <- ggplot(annual_fwi, aes(x = year, y = FWI_mean)) +
  geom_line(color = "#2B5C8F", linewidth = 0.7) +
  geom_point(color = "#2B5C8F", size = 1.2, alpha = 0.75) +
  {if (nrow(regime_df) > 0) geom_segment(data = regime_df,
                                         aes(x = x_start, xend = x_end, y = y_mean, yend = y_mean, color = regime),
                                         linewidth = 1.0, inherit.aes = FALSE)} +
  geom_vline(data = cpt_summary %>% filter(is.finite(Pettitt_year)),
             aes(xintercept = Pettitt_year), linetype = "dashed", color = "#B2182B", linewidth = 0.75) +
  facet_wrap(~ province, ncol = 3, scales = "free_y") +
  scale_color_manual(values = c("Pre-Shift" = "#1B7837", "Post-Shift" = "#D73027")) +
  labs(
    title = "1. Pettitt Change-Point Test on Annual Mean FWI (1981-2025)",
    subtitle = "Vertical dashed line = dominant Pettitt break year; horizontal lines = pre/post-shift mean FWI",
    x = "Year", y = "Annual Mean FWI", color = "Regime"
  ) +
  theme_pub
ggsave(file.path(fig_dir, "fig1_pettitt_regimes_9provinces.png"), p1, width = 11.8, height = 8.4, dpi = 300)

# Fig 2: Pre- vs Post-Pettitt FWI percentage shift
p2 <- cpt_summary %>%
  filter(is.finite(Shift_pct)) %>%
  ggplot(aes(x = reorder(province, Shift_pct), y = Shift_pct, fill = Pettitt_sig_05)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey45") +
  geom_col(color = "grey25", width = 0.7) +
  geom_text(aes(label = sprintf("%+.1f%% (%d)", Shift_pct, Pettitt_year)),
            hjust = ifelse(cpt_summary$Shift_pct >= 0, -0.1, 1.1), size = 3.1) +
  coord_flip() +
  scale_fill_manual(values = c("YES" = "#B2182B", "NO" = "#74ADD1"),
                    labels = c("YES" = "p < 0.05", "NO" = "p >= 0.05")) +
  expand_limits(y = range(cpt_summary$Shift_pct, na.rm = TRUE) * 1.28) +
  labs(
    title = "2. Regime Shift Magnitude After Pettitt Break Year (% Change)",
    subtitle = "Post-shift vs. pre-shift mean FWI with detected change year in parentheses",
    x = "Province", y = "Relative Shift (%)", fill = "Pettitt Sig."
  ) +
  theme_pub
ggsave(file.path(fig_dir, "fig2_pettitt_shift_magnitude.png"), p2, width = 10.2, height = 5.8, dpi = 300)

# Fig 3: Timeline comparing Pettitt, PELT, and Multiple Change-Point Detection
if (nrow(cpt_events) > 0) {
  p3 <- ggplot(cpt_events, aes(x = year, y = province, color = method, shape = method)) +
    geom_point(size = 3.6, position = position_dodge(width = 0.35)) +
    scale_x_continuous(breaks = seq(1980, 2025, by = 5), limits = c(1980, 2026)) +
    scale_color_manual(values = c("Pettitt" = "#B2182B", "PELT" = "#1B7837", "Multi-CPT (BinSeg)" = "#2166AC")) +
    labs(
      title = "3. Detected Change-Point Timeline: Pettitt vs. PELT vs. Multi-CPT",
      subtitle = "Cross-method agreement of structural breaks in annual mean FWI (1981-2025)",
      x = "Detected Break Year", y = "Province", color = "Method", shape = "Method"
    ) +
    theme_pub
  ggsave(file.path(fig_dir, "fig3_changepoint_timeline_all_methods.png"), p3, width = 10.8, height = 6.0, dpi = 300)
}

# Fig 4: Number of detected change points by PELT vs Multi-CPT
p4 <- cpt_summary %>%
  select(province, PELT_n_cpts, MultiCPT_n_cpts) %>%
  pivot_longer(-province, names_to = "method", values_to = "n_cpts") %>%
  mutate(method = recode(method, "PELT_n_cpts" = "PELT", "MultiCPT_n_cpts" = "Multi-CPT (BinSeg)")) %>%
  ggplot(aes(x = province, y = n_cpts, fill = method)) +
  geom_col(position = "dodge", color = "grey25", width = 0.68) +
  scale_fill_manual(values = c("PELT" = "#1B7837", "Multi-CPT (BinSeg)" = "#2166AC")) +
  labs(
    title = "4. Multiple Change-Point Counts by Province (PELT vs. BinSeg)",
    subtitle = "Number of structural breaks identified in each province's 1981-2025 FWI series",
    x = "Province", y = "Detected Change Points (n)", fill = "Method"
  ) +
  theme_pub +
  theme(axis.text.x = element_text(angle = 25, hjust = 1))
ggsave(file.path(fig_dir, "fig4_multiple_cpt_counts.png"), p4, width = 10, height = 5.5, dpi = 300)

# 8. Open in RStudio & Windows
if (interactive()) View(cpt_summary, title = "Stage5_ChangePoint_Summary")
print(p1)

if (.Platform$OS.type == "windows") {
  shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
  if (has_openxlsx && file.exists(xlsx_path)) {
    shell.exec(normalizePath(xlsx_path, winslash = "\\", mustWork = FALSE))
  }
}

cat("\n[Stage 5 DONE]\n")
cat("Folder : ", out_dir, "\n")
cat("Figures: ", fig_dir, "\n")