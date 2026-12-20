# ==============================================================================
# 02_fire_weather_indices_ALL_6_SE_TURKIYE.R
# Stage 2: Canadian Fire Weather Index (FWI) System (1981-2025)
# Provinces (9): Adiyaman, Batman, Diyarbakir, Gaziantep, Kilis, Mardin,
#                Siirt, Sirnak, Sanliurfa
# Components   : FFMC, DMC, DC, ISI, BUI, FWI (plus DSR)
# Outputs      : Dedicated folder under Documents + Excel + 300-DPI English figs
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
  library(openxlsx)
  library(patchwork)
  library(cffdrs)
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
cat("[Stage 2] Using dataset:", rds_path, "\n")
dat <- readRDS(rds_path) %>% mutate(date = as.Date(date))

# Standardize province labels (ASCII-safe for Windows RStudio)
prov_map <- c(
  "Ad??yaman"   = "Adiyaman",   "Adiyaman"   = "Adiyaman",
  "Batman"     = "Batman",
  "Diyarbak??r" = "Diyarbakir", "Diyarbakir" = "Diyarbakir",
  "Gaziantep"  = "Gaziantep",
  "Kilis"      = "Kilis",
  "Mardin"     = "Mardin",
  "Siirt"      = "Siirt",
  "????rnak"     = "Sirnak",     "Sirnak"     = "Sirnak",
  "??anl??urfa"  = "Sanliurfa",  "Sanliurfa"  = "Sanliurfa"
)

prov_order <- c(
  "Adiyaman", "Batman", "Diyarbakir", "Gaziantep",
  "Kilis", "Mardin", "Siirt", "Sirnak", "Sanliurfa"
)

dat <- dat %>%
  mutate(
    province_clean = ifelse(as.character(province) %in% names(prov_map),
                            prov_map[as.character(province)],
                            as.character(province)),
    province = factor(province_clean, levels = prov_order)
  ) %>%
  filter(!is.na(province))

# 2. Dedicated NEW output folder directly in Documents/Belgeler
docs_candidates <- c(
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler"),
  file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Documents"),
  file.path(Sys.getenv("USERPROFILE"), "Documents"),
  path.expand("~")
)
docs_root <- docs_candidates[dir.exists(docs_candidates)][1]

out_dir <- file.path(docs_root, "fire_weather_stage2_fwi_results")
fig_dir <- file.path(out_dir, "figures")
rds_dir <- file.path(out_dir, "rds")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(rds_dir, recursive = TRUE, showWarnings = FALSE)

# 3. Methodology & initial condition log
meta_log <- tibble::tribble(
  ~parameter,        ~value,
  "period",          "1981-01-01 to 2025-12-31",
  "provinces_n",     "9 (Adiyaman, Batman, Diyarbakir, Gaziantep, Kilis, Mardin, Siirt, Sirnak, Sanliurfa)",
  "fwi_package",     "cffdrs::fwi()",
  "ffmc0",           "85",
  "dmc0",            "6",
  "dc0",             "15",
  "temp_input",      "T2M_MAX (deg C)",
  "rh_input",        "RH2M (daily mean %, clamped to [1, 100])",
  "wind_conversion", "WS10M (m/s) * 3.6 -> km/h",
  "prec_input",      "PRECTOTCORR (mm/day, clamped >= 0)",
  "method_caveat",   "Proxy FWI: NASA POWER daily summaries do not strictly replicate 12:00 LST observations."
)

# 4. Compute FWI components per province (continuous multi-year sequence)
fwi_list <- list()
for (pv in prov_order) {
  sub <- dat %>%
    filter(province == pv) %>%
    arrange(date)
  
  if (nrow(sub) == 0) {
    warning("No rows found for province: ", pv)
    next
  }
  
  inp <- data.frame(
    yr   = year(sub$date),
    mon  = month(sub$date),
    day  = day(sub$date),
    temp = as.numeric(sub$T2M_MAX),
    rh   = pmin(pmax(as.numeric(sub$RH2M), 1), 100),
    ws   = pmax(as.numeric(sub$WS10M), 0) * 3.6,
    prec = pmax(as.numeric(sub$PRECTOTCORR), 0)
  )
  
  lat_val <- if ("lat" %in% names(sub)) mean(sub$lat, na.rm = TRUE) else 37.5
  
  fwi_res <- tryCatch({
    cffdrs::fwi(
      input     = inp,
      init      = c(ffmc0 = 85, dmc0 = 6, dc0 = 15),
      lat       = lat_val,
      uppercase = TRUE,
      batch     = TRUE
    )
  }, error = function(e) {
    cffdrs::fwi(
      input     = inp,
      init      = c(ffmc0 = 85, dmc0 = 6, dc0 = 15),
      lat       = lat_val,
      uppercase = FALSE,
      batch     = TRUE
    )
  })
  
  nm_up <- toupper(names(fwi_res))
  get_col <- function(target) {
    idx <- which(nm_up == target)
    if (length(idx) == 0) return(rep(NA_real_, nrow(sub)))
    as.numeric(fwi_res[[idx[1]]])
  }
  
  fwi_list[[pv]] <- sub %>%
    mutate(
      year = year(date),
      month = month(date),
      FFMC = get_col("FFMC"),
      DMC  = get_col("DMC"),
      DC   = get_col("DC"),
      ISI  = get_col("ISI"),
      BUI  = get_col("BUI"),
      FWI  = get_col("FWI"),
      DSR  = get_col("DSR")
    ) %>%
    select(province, date, year, month, FFMC, DMC, DC, ISI, BUI, FWI, DSR)
}

fwi_daily <- bind_rows(fwi_list) %>%
  mutate(province = factor(as.character(province), levels = prov_order))

saveRDS(fwi_daily, file.path(rds_dir, "fwi_se_turkiye_daily_1981_2025.rds"))

# 5. Summary tables (Province overall, Annual, Seasonal)
fwi_comps <- c("FFMC", "DMC", "DC", "ISI", "BUI", "FWI")

prov_summary <- fwi_daily %>%
  pivot_longer(cols = all_of(fwi_comps), names_to = "component", values_to = "value") %>%
  group_by(province, component) %>%
  summarise(
    mean    = mean(value, na.rm = TRUE),
    median  = median(value, na.rm = TRUE),
    sd      = sd(value, na.rm = TRUE),
    p90     = quantile(value, 0.90, na.rm = TRUE),
    p95     = quantile(value, 0.95, na.rm = TRUE),
    max_val = max(value, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(component = factor(component, levels = fwi_comps))

annual_fwi <- fwi_daily %>%
  group_by(province, year) %>%
  summarise(
    FFMC_mean = mean(FFMC, na.rm = TRUE),
    DMC_mean  = mean(DMC, na.rm = TRUE),
    DC_mean   = mean(DC, na.rm = TRUE),
    ISI_mean  = mean(ISI, na.rm = TRUE),
    BUI_mean  = mean(BUI, na.rm = TRUE),
    FWI_mean  = mean(FWI, na.rm = TRUE),
    FWI_p90   = quantile(FWI, 0.90, na.rm = TRUE),
    FWI_max   = max(FWI, na.rm = TRUE),
    .groups   = "drop"
  )

seasonal_fwi <- fwi_daily %>%
  mutate(season = factor(case_when(
    month %in% c(12, 1, 2) ~ "DJF",
    month %in% c(3, 4, 5)  ~ "MAM",
    month %in% c(6, 7, 8)  ~ "JJA",
    TRUE                   ~ "SON"
  ), levels = c("DJF", "MAM", "JJA", "SON"))) %>%
  group_by(province, season) %>%
  summarise(
    FFMC_mean = mean(FFMC, na.rm = TRUE),
    DMC_mean  = mean(DMC, na.rm = TRUE),
    DC_mean   = mean(DC, na.rm = TRUE),
    ISI_mean  = mean(ISI, na.rm = TRUE),
    BUI_mean  = mean(BUI, na.rm = TRUE),
    FWI_mean  = mean(FWI, na.rm = TRUE),
    .groups   = "drop"
  )

# 6. Export Excel workbook
xlsx_path <- file.path(out_dir, "stage2_fwi_components_1981_2025.xlsx")
wb <- createWorkbook()
addWorksheet(wb, "Province_Summary")
writeData(wb, "Province_Summary", prov_summary)
addWorksheet(wb, "Annual_FWI")
writeData(wb, "Annual_FWI", annual_fwi)
addWorksheet(wb, "Seasonal_FWI")
writeData(wb, "Seasonal_FWI", seasonal_fwi)
addWorksheet(wb, "Methodology_Log")
writeData(wb, "Methodology_Log", meta_log)
saveWorkbook(wb, xlsx_path, overwrite = TRUE)

# 7. Publication-grade English figures (300 DPI)
theme_pub <- theme_bw(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    strip.background = element_rect(fill = "grey95", color = "grey40"),
    strip.text = element_text(face = "bold", size = 10),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 9.5, color = "grey30")
  )

# Fig 1: Mean heatmap across all 6 FWI components & 9 provinces
p_heat <- ggplot(prov_summary, aes(x = component, y = province, fill = mean)) +
  geom_tile(color = "white", linewidth = 0.7) +
  geom_text(aes(label = sprintf("%.1f", mean)), size = 3.2, color = "black") +
  scale_fill_gradientn(colors = c("#FFF5EB", "#FDAE6B", "#E6550D", "#7F2704")) +
  labs(
    title = "Mean Canadian FWI System Components Across Southeastern Turkiye (1981-2025)",
    subtitle = "Proxy FWI from NASA POWER daily inputs (FFMC, DMC, DC, ISI, BUI, FWI)",
    x = "FWI Component", y = "Province", fill = "Mean"
  ) +
  theme_pub

ggsave(file.path(fig_dir, "fig1_fwi_components_heatmap.png"), p_heat, width = 10, height = 5.8, dpi = 300)

# Fig 2: Multi-panel annual trends for all 6 components (regional mean across 9 provinces)
reg_annual <- annual_fwi %>%
  group_by(year) %>%
  summarise(across(ends_with("_mean"), ~ mean(.x, na.rm = TRUE)), .groups = "drop") %>%
  pivot_longer(-year, names_to = "metric", values_to = "val") %>%
  mutate(component = sub("_mean$", "", metric)) %>%
  filter(component %in% fwi_comps) %>%
  mutate(component = factor(component, levels = fwi_comps))

p_comp_ts <- ggplot(reg_annual, aes(x = year, y = val)) +
  geom_line(color = "#1F4E78", linewidth = 0.8) +
  geom_smooth(method = "lm", se = FALSE, color = "#C00000", linetype = "dashed", linewidth = 0.75) +
  facet_wrap(~ component, scales = "free_y", ncol = 2) +
  labs(
    title = "Regional Annual Mean Trajectories of All 6 FWI Components (1981-2025)",
    subtitle = "Averaged across 9 provinces of Southeastern Turkiye; dashed line = linear trend",
    x = "Year", y = "Index Value"
  ) +
  theme_pub

ggsave(file.path(fig_dir, "fig2_all6_components_annual_trends.png"), p_comp_ts, width = 11, height = 8.8, dpi = 300)

# Fig 3: Annual FWI trends per province (9-panel grid)
p_prov_fwi <- ggplot(annual_fwi, aes(x = year, y = FWI_mean)) +
  geom_line(color = "#B2182B", linewidth = 0.75) +
  geom_smooth(method = "lm", se = FALSE, color = "black", linetype = "dashed", linewidth = 0.7) +
  facet_wrap(~ province, ncol = 3, scales = "free_y") +
  labs(
    title = "Annual Mean Fire Weather Index (FWI) Across 9 Provinces (1981-2025)",
    subtitle = "Proxy daily FWI aggregated annually; dashed line = OLS trend",
    x = "Year", y = "Mean FWI"
  ) +
  theme_pub

ggsave(file.path(fig_dir, "fig3_annual_fwi_9provinces.png"), p_prov_fwi, width = 11.5, height = 8.2, dpi = 300)

# Fig 4: Seasonal FWI regime across 9 provinces
p_season_fwi <- ggplot(seasonal_fwi, aes(x = season, y = FWI_mean, fill = season)) +
  geom_col(color = "grey25", width = 0.7) +
  facet_wrap(~ province, ncol = 3) +
  scale_fill_manual(values = c("DJF" = "#74ADD1", "MAM" = "#A6D96A", "JJA" = "#D73027", "SON" = "#FDAE61")) +
  labs(
    title = "Seasonal Fire Weather Index (FWI) Regime by Province (1981-2025)",
    subtitle = "Meteorological seasons: DJF, MAM, JJA (peak fire weather), SON",
    x = "Season", y = "Mean FWI"
  ) +
  theme_pub +
  theme(legend.position = "none")

ggsave(file.path(fig_dir, "fig4_seasonal_fwi_9provinces.png"), p_season_fwi, width = 11, height = 7.8, dpi = 300)

# Fig 5: P90 and Peak FWI comparison across 9 provinces
p_ext_fwi <- annual_fwi %>%
  group_by(province) %>%
  summarise(
    mean_fwi = mean(FWI_mean, na.rm = TRUE),
    p90_fwi  = mean(FWI_p90, na.rm = TRUE),
    max_fwi  = max(FWI_max, na.rm = TRUE),
    .groups  = "drop"
  ) %>%
  pivot_longer(-province, names_to = "metric", values_to = "val") %>%
  mutate(metric = factor(metric, levels = c("mean_fwi", "p90_fwi", "max_fwi"),
                         labels = c("Mean FWI", "Mean Annual P90", "Record Max FWI"))) %>%
  ggplot(aes(x = reorder(province, val), y = val, fill = metric)) +
  geom_col(position = "dodge", color = "grey25", width = 0.72) +
  coord_flip() +
  scale_fill_manual(values = c("Mean FWI" = "#4575B4", "Mean Annual P90" = "#FDAE61", "Record Max FWI" = "#D73027")) +
  labs(
    title = "Fire Weather Intensity Benchmarks Across Southeastern Turkiye (1981-2025)",
    subtitle = "Comparison of long-term mean, mean annual 90th percentile, and record maximum FWI",
    x = "Province", y = "FWI Value", fill = "Benchmark"
  ) +
  theme_pub

ggsave(file.path(fig_dir, "fig5_fwi_intensity_benchmarks.png"), p_ext_fwi, width = 10, height = 5.8, dpi = 300)

# 8. Open in RStudio & Windows
View(prov_summary, title = "Stage2_FWI_Province_Summary")
View(annual_fwi,   title = "Stage2_FWI_Annual")
print(p_heat)

if (.Platform$OS.type == "windows") {
  shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(xlsx_path, winslash = "\\", mustWork = FALSE))
}

cat("\n[Stage 2 DONE]\n")
cat("Folder : ", out_dir, "\n")
cat("Figures: ", fig_dir, "\n")
cat("Excel  : ", xlsx_path, "\n")
cat("Daily  : ", file.path(rds_dir, "fwi_se_turkiye_daily_1981_2025.rds"), "\n")