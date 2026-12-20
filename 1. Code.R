# ==============================================================================
# 01_fetch_and_qc_nasa_power.R
# Project : Fire Weather Conditions, Persistence & Compound Extremes (1981-2025)
# Region  : Southeastern Turkiye (9 Provinces)
# Source  : NASA POWER Daily API (nasapower)
# Notes   : ASCII-safe labels for Windows RStudio / UTF-8 compatibility
# ==============================================================================

suppressPackageStartupMessages({
  library(nasapower)
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(openxlsx)
})

# ------------------------------------------------------------------------------
# 1. Output directories & parameters
# ------------------------------------------------------------------------------
base_dir <- file.path(getwd(), "fire_weather_se_turkiye_1981_2025")
dir_raw  <- file.path(base_dir, "data_raw")
dir_cln  <- file.path(base_dir, "data_clean")
dir_qc   <- file.path(base_dir, "outputs_qc")

dir.create(base_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_raw,  recursive = TRUE, showWarnings = FALSE)
dir.create(dir_cln,  recursive = TRUE, showWarnings = FALSE)
dir.create(dir_qc,   recursive = TRUE, showWarnings = FALSE)

start_date <- "1981-01-01"
end_date   <- "2025-12-31"

pars <- c(
  "T2M_MAX",
  "T2M_MIN",
  "T2M",
  "RH2M",
  "WS10M",
  "PRECTOTCORR",
  "ALLSKY_SFC_SW_DWN"
)

# Approximate province center coordinates (lon, lat) - ASCII names
provinces <- tibble::tribble(
  ~province_id, ~province,     ~lon,    ~lat,
  "TR-02",      "Adiyaman",    38.2786, 37.7648,
  "TR-72",      "Batman",      41.1322, 37.8812,
  "TR-21",      "Diyarbakir",  40.2306, 37.9144,
  "TR-27",      "Gaziantep",   37.3833, 37.0662,
  "TR-79",      "Kilis",       37.1147, 36.7161,
  "TR-47",      "Mardin",      40.7245, 37.3129,
  "TR-56",      "Siirt",       41.9400, 37.9333,
  "TR-73",      "Sirnak",      42.4564, 37.5164,
  "TR-63",      "Sanliurfa",   38.7969, 37.1591
)

# ------------------------------------------------------------------------------
# 2. Helper: Fetch NASA POWER with retry & 5-year chunking (API stability)
# ------------------------------------------------------------------------------
fetch_province_power <- function(prov_name, lon, lat, start_dt, end_dt, pars,
                                 max_retries = 4) {
  years_seq <- seq(1981, 2025, by = 5)
  chunks <- list()
  
  for (y0 in years_seq) {
    y1 <- min(y0 + 4, 2025)
    c_start <- sprintf("%d-01-01", y0)
    c_end   <- sprintf("%d-12-31", y1)
    
    attempt <- 1
    ok <- FALSE
    res <- NULL
    
    while (!ok && attempt <= max_retries) {
      message(sprintf("[%s] %s to %s (attempt %d/%d)...",
                      prov_name, c_start, c_end, attempt, max_retries))
      res <- tryCatch({
        get_power(
          community   = "AG",
          lonlat      = c(lon, lat),
          pars        = pars,
          dates       = c(c_start, c_end),
          temporal_api = "daily"
        )
      }, error = function(e) {
        message("  Warning: ", conditionMessage(e))
        NULL
      })
      
      if (!is.null(res) && nrow(res) > 0) {
        ok <- TRUE
      } else {
        Sys.sleep(3 * attempt)
        attempt <- attempt + 1
      }
    }
    
    if (!ok) {
      stop(sprintf("Failed to fetch NASA POWER data for %s (%s - %s).",
                   prov_name, c_start, c_end))
    }
    
    df_chunk <- as.data.frame(res) %>%
      mutate(
        province = prov_name,
        lon = lon,
        lat = lat,
        date = as.Date(YYYYMMDD)
      ) %>%
      select(province, lon, lat, date, any_of(pars))
    
    chunks[[length(chunks) + 1]] <- df_chunk
    Sys.sleep(1.2)
  }
  
  bind_rows(chunks) %>%
    arrange(date) %>%
    distinct(date, .keep_all = TRUE)
}

# ------------------------------------------------------------------------------
# 3. Download all 9 provinces & save raw RDS
# ------------------------------------------------------------------------------
raw_list <- vector("list", nrow(provinces))
names(raw_list) <- provinces$province

for (i in seq_len(nrow(provinces))) {
  p <- provinces[i, ]
  raw_list[[i]] <- fetch_province_power(
    prov_name = p$province,
    lon       = p$lon,
    lat       = p$lat,
    start_dt  = start_date,
    end_dt    = end_date,
    pars      = pars
  )
}

raw_all <- bind_rows(raw_list) %>%
  left_join(provinces %>% select(province_id, province), by = "province") %>%
  select(province_id, province, lon, lat, date, all_of(pars))

saveRDS(raw_all, file.path(dir_raw, "nasa_power_se_turkiye_raw_1981_2025.rds"))

# ------------------------------------------------------------------------------
# 4. Calendar completeness & Quality Control (QC)
# ------------------------------------------------------------------------------
expected_dates <- tibble(date = seq.Date(as.Date(start_date), as.Date(end_date), by = "day"))

qc_panel <- provinces %>%
  crossing(expected_dates) %>%
  left_join(raw_all, by = c("province_id", "province", "lon", "lat", "date")) %>%
  mutate(
    year  = year(date),
    month = month(date),
    doy   = yday(date),
    # NASA POWER missing sentinel is typically -999
    across(all_of(pars), ~ ifelse(is.na(.x) | .x <= -900, NA_real_, .x)),
    # Physical plausibility flags
    flag_temp_range   = !is.na(T2M_MAX) & !is.na(T2M_MIN) & (T2M_MAX < T2M_MIN),
    flag_t2m_bounds   = !is.na(T2M) & (T2M < -40 | T2M > 55),
    flag_rh_bounds    = !is.na(RH2M) & (RH2M < 0 | RH2M > 100),
    flag_ws_bounds    = !is.na(WS10M) & (WS10M < 0 | WS10M > 40),
    flag_precip_neg   = !is.na(PRECTOTCORR) & (PRECTOTCORR < 0),
    flag_rad_bounds   = !is.na(ALLSKY_SFC_SW_DWN) & (ALLSKY_SFC_SW_DWN < 0 | ALLSKY_SFC_SW_DWN > 45),
    # Clamp tiny floating-point negatives on precipitation/radiation if needed
    PRECTOTCORR_qc = ifelse(!is.na(PRECTOTCORR) & PRECTOTCORR < 0 & PRECTOTCORR > -0.05, 0, PRECTOTCORR),
    RH2M_qc        = pmin(pmax(RH2M, 0), 100)
  )

# Summary QC table per province
qc_summary <- qc_panel %>%
  group_by(province_id, province, lon, lat) %>%
  summarise(
    n_days_expected = n(),
    na_T2M_MAX      = sum(is.na(T2M_MAX)),
    na_T2M_MIN      = sum(is.na(T2M_MIN)),
    na_T2M          = sum(is.na(T2M)),
    na_RH2M         = sum(is.na(RH2M)),
    na_WS10M        = sum(is.na(WS10M)),
    na_PRECTOTCORR  = sum(is.na(PRECTOTCORR)),
    na_SW_DWN       = sum(is.na(ALLSKY_SFC_SW_DWN)),
    flag_temp_inv   = sum(flag_temp_range, na.rm = TRUE),
    flag_t2m_ext    = sum(flag_t2m_bounds, na.rm = TRUE),
    flag_rh_ext     = sum(flag_rh_bounds, na.rm = TRUE),
    flag_ws_ext     = sum(flag_ws_bounds, na.rm = TRUE),
    flag_pr_neg     = sum(flag_precip_neg, na.rm = TRUE),
    flag_rad_ext    = sum(flag_rad_bounds, na.rm = TRUE),
    t2m_max_record  = max(T2M_MAX, na.rm = TRUE),
    t2m_min_record  = min(T2M_MIN, na.rm = TRUE),
    ws10m_max_rec   = max(WS10M, na.rm = TRUE),
    pr_max_record   = max(PRECTOTCORR_qc, na.rm = TRUE),
    .groups = "drop"
  )

# Flagged rows log (for manual inspection)
qc_flags_log <- qc_panel %>%
  filter(
    flag_temp_range | flag_t2m_bounds | flag_rh_bounds |
      flag_ws_bounds | flag_precip_neg | flag_rad_bounds
  ) %>%
  select(
    province, date, T2M_MAX, T2M_MIN, T2M, RH2M, WS10M, PRECTOTCORR, ALLSKY_SFC_SW_DWN,
    starts_with("flag_")
  )

# Clean analytical daily dataset
clean_daily <- qc_panel %>%
  mutate(
    T2M_MAX_qc = ifelse(flag_temp_range, NA_real_, T2M_MAX),
    T2M_MIN_qc = ifelse(flag_temp_range, NA_real_, T2M_MIN),
    T2M_qc     = ifelse(flag_t2m_bounds, NA_real_, T2M),
    WS10M_qc   = ifelse(flag_ws_bounds, NA_real_, WS10M),
    SW_DWN_qc  = ifelse(flag_rad_bounds, NA_real_, ALLSKY_SFC_SW_DWN)
  ) %>%
  select(
    province_id, province, lon, lat, date, year, month, doy,
    T2M_MAX = T2M_MAX_qc,
    T2M_MIN = T2M_MIN_qc,
    T2M     = T2M_qc,
    RH2M    = RH2M_qc,
    WS10M   = WS10M_qc,
    PRECTOTCORR = PRECTOTCORR_qc,
    ALLSKY_SFC_SW_DWN = SW_DWN_qc
  )

# Annual summary dataset (for quick checks & downstream tables)
annual_summary <- clean_daily %>%
  group_by(province_id, province, year) %>%
  summarise(
    n_days        = n(),
    t2m_mean      = mean(T2M, na.rm = TRUE),
    t2m_max_mean  = mean(T2M_MAX, na.rm = TRUE),
    t2m_min_mean  = mean(T2M_MIN, na.rm = TRUE),
    rh2m_mean     = mean(RH2M, na.rm = TRUE),
    ws10m_mean    = mean(WS10M, na.rm = TRUE),
    precip_total  = sum(PRECTOTCORR, na.rm = TRUE),
    sw_dwn_mean   = mean(ALLSKY_SFC_SW_DWN, na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------------------------
# 5. Save outputs (.rds, .xlsx)
# ------------------------------------------------------------------------------
saveRDS(clean_daily,    file.path(dir_cln, "nasa_power_se_turkiye_daily_1981_2025.rds"))
saveRDS(annual_summary, file.path(dir_cln, "nasa_power_se_turkiye_annual_1981_2025.rds"))

wb <- createWorkbook()
addWorksheet(wb, "QC_Summary")
writeData(wb, "QC_Summary", qc_summary)

addWorksheet(wb, "QC_Flags_Log")
writeData(wb, "QC_Flags_Log", qc_flags_log)

addWorksheet(wb, "Annual_Summary")
writeData(wb, "Annual_Summary", annual_summary)

saveWorkbook(wb, file.path(dir_qc, "nasa_power_qc_report_1981_2025.xlsx"), overwrite = TRUE)

message("Done. Clean daily RDS and QC Excel workbook saved under: ", base_dir)