# ==============================================================================
# 01_descriptive_stats_ALL_7_CHARTS.R
# Stage 1: Descriptive Statistics (1981-2025, Southeastern Turkiye)
# Covers all 7 requested methods with dedicated 300-DPI English publication plots:
#   1. Mean
#   2. Median
#   3. Standard Deviation (SD)
#   4. Coefficient of Variation (CV %)
#   5. Skewness
#   6. Kurtosis (Excess Kurtosis)
#   7. Minimum-Maximum Analysis
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
  library(openxlsx)
  library(patchwork)
})

# 1. Auto-locate NASA POWER daily RDS (no file.choose popup)
search_roots <- unique(c(
  getwd(),
  path.expand("~"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "Desktop"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Desktop")
))
search_roots <- search_roots[dir.exists(search_roots)]

found_files <- unique(unlist(lapply(search_roots, function(d) {
  list.files(
    d,
    pattern = "nasa_power_se_turkiye_.*daily.*\\.rds$",
    recursive = TRUE,
    full.names = TRUE,
    ignore.case = TRUE
  )
})))

if (length(found_files) == 0) {
  stop("NASA POWER daily RDS not found. Searched: ", paste(search_roots, collapse = " | "))
}

rds_path <- found_files[1]
cat("[Stage 1] Using dataset:", rds_path, "\n")
dat <- readRDS(rds_path) %>% mutate(date = as.Date(date))

# 2. Dedicated output folders (figures separated)
docs_candidates <- c(
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  path.expand("~")
)
docs_root <- docs_candidates[dir.exists(docs_candidates)][1]

out_dir <- file.path(docs_root, "fire_weather_stage1_all7_results")
fig_dir <- file.path(out_dir, "figures")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

# 3. Moment helpers (safe against constant/missing vectors)
calc_skew <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  if (n < 3) return(NA_real_)
  m <- mean(x)
  s <- sd(x)
  if (is.na(s) || s == 0) return(NA_real_)
  (sum((x - m)^3) / n) / (s^3)
}

calc_kurt_excess <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  if (n < 4) return(NA_real_)
  m <- mean(x)
  s <- sd(x)
  if (is.na(s) || s == 0) return(NA_real_)
  (sum((x - m)^4) / n) / (s^4) - 3
}

vars_target <- intersect(
  c("T2M_MAX", "T2M_MIN", "T2M", "RH2M", "WS10M", "PRECTOTCORR", "ALLSKY_SFC_SW_DWN"),
  names(dat)
)

# 4. Compute all 7 descriptive statistics per province & variable
desc_tbl <- dat %>%
  pivot_longer(cols = all_of(vars_target), names_to = "variable", values_to = "value") %>%
  group_by(province, variable) %>%
  summarise(
    n_valid      = sum(is.finite(value)),
    n_missing    = sum(!is.finite(value)),
    mean         = mean(value, na.rm = TRUE),
    median       = median(value, na.rm = TRUE),
    sd           = sd(value, na.rm = TRUE),
    cv_pct       = ifelse(abs(mean) > 1e-9, (sd / abs(mean)) * 100, NA_real_),
    skewness     = calc_skew(value),
    kurtosis_ex  = calc_kurt_excess(value),
    min_val      = min(value, na.rm = TRUE),
    max_val      = max(value, na.rm = TRUE),
    range_val    = max_val - min_val,
    .groups      = "drop"
  ) %>%
  mutate(
    variable = factor(variable, levels = vars_target),
    province = factor(province, levels = sort(unique(as.character(province))))
  ) %>%
  arrange(variable, province)

regional_tbl <- dat %>%
  pivot_longer(cols = all_of(vars_target), names_to = "variable", values_to = "value") %>%
  group_by(variable) %>%
  summarise(
    n_valid     = sum(is.finite(value)),
    mean        = mean(value, na.rm = TRUE),
    median      = median(value, na.rm = TRUE),
    sd          = sd(value, na.rm = TRUE),
    cv_pct      = ifelse(abs(mean) > 1e-9, (sd / abs(mean)) * 100, NA_real_),
    skewness    = calc_skew(value),
    kurtosis_ex = calc_kurt_excess(value),
    min_val     = min(value, na.rm = TRUE),
    max_val     = max(value, na.rm = TRUE),
    range_val   = max_val - min_val,
    .groups     = "drop"
  ) %>%
  mutate(variable = factor(variable, levels = vars_target))

# 5. Export Excel workbook
xlsx_path <- file.path(out_dir, "stage1_descriptive_statistics_all7_1981_2025.xlsx")
wb <- createWorkbook()
addWorksheet(wb, "Province_Stats")
writeData(wb, "Province_Stats", desc_tbl)
addWorksheet(wb, "Regional_Stats")
writeData(wb, "Regional_Stats", regional_tbl)
saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# 6. Publication theme & heatmap helper
theme_pub <- theme_bw(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    strip.background = element_rect(fill = "grey95", color = "grey40"),
    strip.text = element_text(face = "bold", size = 10),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 9.5, color = "grey30"),
    axis.text.x = element_text(angle = 25, hjust = 1)
  )

make_metric_heatmap <- function(df, metric_col, title_txt, sub_txt, legend_txt, fmt = "%.1f",
                                pal = c("#EFF3FF", "#6BAED6", "#2171B5"), midpoint = NULL) {
  p <- ggplot(df, aes(x = variable, y = province, fill = .data[[metric_col]])) +
    geom_tile(color = "white", linewidth = 0.65) +
    geom_text(aes(label = ifelse(is.finite(.data[[metric_col]]), sprintf(fmt, .data[[metric_col]]), "NA")),
              size = 3.1, color = "black") +
    labs(title = title_txt, subtitle = sub_txt, x = "Meteorological Variable", y = "Province", fill = legend_txt) +
    theme_pub
  
  if (!is.null(midpoint)) {
    p <- p + scale_fill_gradient2(
      low = pal[1], mid = pal[2], high = pal[3],
      midpoint = midpoint, na.value = "grey90"
    )
  } else {
    p <- p + scale_fill_gradientn(colors = pal, na.value = "grey90")
  }
  p
}

# (1) Mean
p_mean <- make_metric_heatmap(
  desc_tbl, "mean",
  "1. Mean Across Southeastern Turkiye (1981-2025)",
  "NASA POWER daily series by province and variable",
  "Mean", fmt = "%.1f",
  pal = c("#FEF0D9", "#FD8D3C", "#B30000")
)
ggsave(file.path(fig_dir, "fig1_mean_heatmap.png"), p_mean, width = 10.2, height = 5.6, dpi = 300)

# (2) Median
p_median <- make_metric_heatmap(
  desc_tbl, "median",
  "2. Median Across Southeastern Turkiye (1981-2025)",
  "Non-parametric central tendency robust to skewed daily extremes",
  "Median", fmt = "%.1f",
  pal = c("#EDF8FB", "#41B6C4", "#225EA8")
)
ggsave(file.path(fig_dir, "fig2_median_heatmap.png"), p_median, width = 10.2, height = 5.6, dpi = 300)

# (3) Standard Deviation
p_sd <- make_metric_heatmap(
  desc_tbl, "sd",
  "3. Standard Deviation (SD) Across Southeastern Turkiye (1981-2025)",
  "Absolute dispersion of daily meteorological series",
  "SD", fmt = "%.2f",
  pal = c("#F7FCF5", "#74C476", "#005A32")
)
ggsave(file.path(fig_dir, "fig3_sd_heatmap.png"), p_sd, width = 10.2, height = 5.6, dpi = 300)

# (4) Coefficient of Variation (CV %)
p_cv <- make_metric_heatmap(
  desc_tbl, "cv_pct",
  "4. Coefficient of Variation (CV %) Across Southeastern Turkiye (1981-2025)",
  "Relative dispersion (SD / |Mean| * 100); highest for episodic precipitation",
  "CV (%)", fmt = "%.1f",
  pal = c("#F7FBFF", "#6BAED6", "#FD8D3C", "#A63603")
)
ggsave(file.path(fig_dir, "fig4_cv_heatmap.png"), p_cv, width = 10.2, height = 5.6, dpi = 300)

# (5) Skewness
p_skew <- make_metric_heatmap(
  desc_tbl, "skewness",
  "5. Skewness Across Southeastern Turkiye (1981-2025)",
  "Diverging scale centered at 0: positive = right-skewed tails, negative = left-skewed",
  "Skewness", fmt = "%.2f",
  pal = c("#2166AC", "#F7F7F7", "#B2182B"), midpoint = 0
)
ggsave(file.path(fig_dir, "fig5_skewness_heatmap.png"), p_skew, width = 10.2, height = 5.6, dpi = 300)

# (6) Excess Kurtosis
p_kurt <- make_metric_heatmap(
  desc_tbl, "kurtosis_ex",
  "6. Excess Kurtosis Across Southeastern Turkiye (1981-2025)",
  "Diverging scale centered at 0: positive = heavy-tailed / peaked daily distributions",
  "Kurtosis", fmt = "%.2f",
  pal = c("#542788", "#F7F7F7", "#E08214"), midpoint = 0
)
ggsave(file.path(fig_dir, "fig6_kurtosis_heatmap.png"), p_kurt, width = 10.2, height = 5.6, dpi = 300)

# (7) Minimum-Maximum Analysis (faceted dumbbell/range plot across all variables)
p_minmax <- desc_tbl %>%
  filter(is.finite(min_val), is.finite(max_val), is.finite(mean)) %>%
  ggplot(aes(y = province)) +
  geom_segment(aes(x = min_val, xend = max_val, yend = province), color = "grey60", linewidth = 1.1) +
  geom_point(aes(x = min_val, color = "Minimum"), size = 2.5) +
  geom_point(aes(x = max_val, color = "Maximum"), size = 2.5) +
  geom_point(aes(x = mean, color = "Mean"), size = 2.2, shape = 18) +
  facet_wrap(~ variable, scales = "free_x", ncol = 3) +
  scale_color_manual(values = c("Minimum" = "#2171B5", "Mean" = "#1B7837", "Maximum" = "#CB181D")) +
  labs(
    title = "7. Minimum-Maximum Analysis Across Southeastern Turkiye (1981-2025)",
    subtitle = "Range bars span daily Min to Max with Mean markers for each meteorological parameter",
    x = "Observed Value", y = "Province", color = "Metric"
  ) +
  theme_pub +
  theme(legend.position = "bottom", axis.text.x = element_text(angle = 0, hjust = 0.5))

ggsave(file.path(fig_dir, "fig7_minmax_range.png"), p_minmax, width = 12, height = 8.2, dpi = 300)

# Bonus multi-panel overview for journal submission
p_overview <- (p_mean + p_median) / (p_sd + p_cv) / (p_skew + p_kurt) +
  plot_annotation(
    title = "Stage 1 Descriptive Statistics Synthesis (1981-2025, 9 Provinces)",
    theme = theme(plot.title = element_text(face = "bold", size = 14))
  )
ggsave(file.path(fig_dir, "fig8_descriptive_overview_panel.png"), p_overview, width = 16, height = 14, dpi = 300)

# 7. Open in RStudio & Windows
View(desc_tbl,     title = "Stage1_Province_Stats_All7")
View(regional_tbl, title = "Stage1_Regional_Stats_All7")
print(p_minmax)

if (.Platform$OS.type == "windows") {
  shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(xlsx_path, winslash = "\\", mustWork = FALSE))
}

cat("\n[DONE] Folder :", out_dir, "\n")
cat("[DONE] Figures:", fig_dir, "\n")
cat("[DONE] Excel  :", xlsx_path, "\n")