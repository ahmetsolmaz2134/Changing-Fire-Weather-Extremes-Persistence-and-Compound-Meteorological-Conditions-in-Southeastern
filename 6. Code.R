# ==============================================================================
# 06_evt_analysis_ALL_6_SE_TURKIYE.R
# Stage 6: Extreme Value Theory (EVT) Analysis (1981-2025, Southeastern Turkiye)
# Provinces (9): Adiyaman, Batman, Diyarbakir, Gaziantep, Kilis, Mardin,
#                Siirt, Sirnak, Sanliurfa
# Covers:
#   1. Generalized Extreme Value (GEV) - annual maxima MLE (mu, sigma, xi)
#   2. Generalized Pareto Distribution (GPD) - exceedances above u (scale, shape)
#   3. Peaks Over Threshold (POT) - exceedance rate & declustered clusters
#   4. Return Period Analysis (2, 5, 10, 20, 50, 100-yr)
#   5. Return Level Estimation (GEV & POT/GPD return levels)
#   6. Stationary vs. Non-stationary EVT (time-varying location mu(t), AIC/LRT)
# ==============================================================================

options(stringsAsFactors = FALSE)
suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(lubridate)
  library(ggplot2)
})

has_openxlsx  <- requireNamespace("openxlsx", quietly = TRUE)
has_patchwork <- requireNamespace("patchwork", quietly = TRUE)
if (has_openxlsx)  suppressPackageStartupMessages(library(openxlsx))
if (has_patchwork) suppressPackageStartupMessages(library(patchwork))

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

# 1. Locate FWI RDS (or fallback to raw NASA POWER RDS)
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
  cat("[Stage 6] Using FWI RDS:", fwi_hits[1], "\n")
  fwi_daily <- readRDS(fwi_hits[1])
} else if (length(raw_hits) > 0) {
  cat("[Stage 6] Computing FWI fallback from NASA POWER:", raw_hits[1], "\n")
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
  stop("Neither FWI RDS nor NASA POWER daily RDS was found.")
}

fwi_daily <- fwi_daily %>%
  mutate(
    date = as.Date(date),
    prov_c = ifelse(as.character(province) %in% names(prov_map), prov_map[as.character(province)], as.character(province)),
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

out_dir <- file.path(docs_root, "fire_weather_stage6_evt_results")
fig_dir <- file.path(out_dir, "figures")
csv_dir <- file.path(out_dir, "tables_csv")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(csv_dir, recursive = TRUE, showWarnings = FALSE)

# 3. EVT helper functions (MLE GEV, GPD/POT, Non-stationary GEV)
gev_nll <- function(par, x) {
  mu <- par[1]; sc <- exp(par[2]); xi <- par[3]
  if (!is.finite(sc) || sc <= 1e-6) return(1e12)
  z <- (x - mu) / sc
  if (abs(xi) < 1e-6) {
    sum(log(sc) + z + exp(-z))
  } else {
    t_val <- 1 + xi * z
    if (any(!is.finite(t_val) | t_val <= 1e-6)) return(1e12)
    sum(log(sc) + (1 / xi + 1) * log(t_val) + t_val^(-1 / xi))
  }
}

fit_gev_stat <- function(x) {
  x <- x[is.finite(x)]
  init <- c(mean(x), log(max(sd(x), 1)), 0.05)
  opt <- optim(init, gev_nll, x = x, method = "BFGS", control = list(maxit = 500))
  mu <- opt$par[1]; sc <- exp(opt$par[2]); xi <- max(min(opt$par[3], 0.6), -0.6)
  list(mu = mu, sigma = sc, xi = xi, nll = opt$value, aic = 2 * 3 + 2 * opt$value)
}

gev_return_level <- function(mu, sigma, xi, rp) {
  p <- 1 - 1 / rp
  yp <- -log(p)
  if (abs(xi) < 1e-6) mu - sigma * log(yp) else mu - (sigma / xi) * (1 - yp^(-xi))
}

fit_gev_nonstat <- function(x, t_norm) {
  # Non-stationary location: mu(t) = mu0 + mu1 * t_norm
  nll_ns <- function(par) {
    mu0 <- par[1]; mu1 <- par[2]; sc <- exp(par[3]); xi <- par[4]
    if (!is.finite(sc) || sc <= 1e-6) return(1e12)
    mu_t <- mu0 + mu1 * t_norm
    z <- (x - mu_t) / sc
    if (abs(xi) < 1e-6) {
      sum(log(sc) + z + exp(-z))
    } else {
      t_val <- 1 + xi * z
      if (any(!is.finite(t_val) | t_val <= 1e-6)) return(1e12)
      sum(log(sc) + (1 / xi + 1) * log(t_val) + t_val^(-1 / xi))
    }
  }
  base <- fit_gev_stat(x)
  init <- c(base$mu, 0, log(base$sigma), base$xi)
  opt <- optim(init, nll_ns, method = "BFGS", control = list(maxit = 600))
  list(
    mu0 = opt$par[1], mu1 = opt$par[2],
    sigma = exp(opt$par[3]), xi = max(min(opt$par[4], 0.6), -0.6),
    nll = opt$value, aic = 2 * 4 + 2 * opt$value
  )
}

gpd_nll <- function(par, exc) {
  sc <- exp(par[1]); xi <- par[2]
  if (!is.finite(sc) || sc <= 1e-6) return(1e12)
  if (abs(xi) < 1e-6) {
    sum(log(sc) + exc / sc)
  } else {
    t_val <- 1 + xi * exc / sc
    if (any(!is.finite(t_val) | t_val <= 1e-6)) return(1e12)
    sum(log(sc) + (1 / xi + 1) * log(t_val))
  }
}

fit_gpd_pot <- function(x_daily, q_prob = 0.95) {
  x_daily <- x_daily[is.finite(x_daily)]
  u <- as.numeric(quantile(x_daily, q_prob, na.rm = TRUE))
  exc <- x_daily[x_daily > u] - u
  if (length(exc) < 20) exc <- pmax(x_daily - u, 0)
  init <- c(log(max(sd(exc), 1)), 0.05)
  opt <- optim(init, gpd_nll, exc = exc, method = "BFGS", control = list(maxit = 500))
  sc <- exp(opt$par[1]); xi <- max(min(opt$par[2], 0.6), -0.6)
  # Annual exceedance rate lambda (events/year)
  n_years <- max(length(x_daily) / 365.25, 1)
  lambda_yr <- length(exc) / n_years
  list(u = u, n_exc = length(exc), lambda_yr = lambda_yr, scale = sc, shape = xi)
}

gpd_return_level <- function(u, lambda_yr, scale, shape, rp) {
  m <- rp * lambda_yr
  if (m <= 1) return(u)
  if (abs(shape) < 1e-6) u + scale * log(m) else u + (scale / shape) * (m^shape - 1)
}

# 4. Run EVT across all 9 provinces
return_periods <- c(2, 5, 10, 20, 50, 100)
n_years_total <- n_distinct(fwi_daily$year)

gev_rows <- list(); gpd_rows <- list(); rl_rows <- list(); ns_rows <- list()

for (pv in prov_order) {
  sub_d <- fwi_daily %>% filter(province == pv) %>% arrange(date)
  if (nrow(sub_d) < 365) next
  
  ann_max <- sub_d %>%
    group_by(year) %>%
    summarise(AMAX = max(FWI, na.rm = TRUE), .groups = "drop") %>%
    arrange(year)
  
  x_am <- ann_max$AMAX
  yrs  <- ann_max$year
  t_norm <- (yrs - mean(yrs)) / max(sd(yrs), 1)
  
  gev_s <- fit_gev_stat(x_am)
  gev_ns <- fit_gev_nonstat(x_am, t_norm)
  lrt_stat <- max(0, 2 * (gev_s$nll - gev_ns$nll))
  lrt_p <- 1 - pchisq(lrt_stat, df = 1)
  
  pot_fit <- fit_gpd_pot(sub_d$FWI, q_prob = 0.95)
  
  gev_rows[[pv]] <- data.frame(
    province = pv, n_years = length(x_am),
    GEV_mu = gev_s$mu, GEV_sigma = gev_s$sigma, GEV_xi = gev_s$xi,
    GEV_AIC = gev_s$aic, max_AMAX = max(x_am)
  )
  
  gpd_rows[[pv]] <- data.frame(
    province = pv, POT_thresh_u = pot_fit$u, POT_n_exc = pot_fit$n_exc,
    POT_lambda_yr = pot_fit$lambda_yr, GPD_scale = pot_fit$scale, GPD_shape = pot_fit$shape
  )
  
  ns_rows[[pv]] <- data.frame(
    province = pv,
    Stat_AIC = gev_s$aic, NonStat_AIC = gev_ns$aic,
    Delta_AIC = gev_ns$aic - gev_s$aic,
    mu0 = gev_ns$mu0, mu1_per_sd = gev_ns$mu1,
    LRT_stat = lrt_stat, LRT_p_value = lrt_p,
    Preferred_Model = ifelse(gev_ns$aic < gev_s$aic - 2, "Non-Stationary", "Stationary")
  )
  
  for (rp in return_periods) {
    rl_gev <- gev_return_level(gev_s$mu, gev_s$sigma, gev_s$xi, rp)
    rl_gpd <- gpd_return_level(pot_fit$u, pot_fit$lambda_yr, pot_fit$scale, pot_fit$shape, rp)
    rl_ns_end <- gev_return_level(gev_ns$mu0 + gev_ns$mu1 * tail(t_norm, 1), gev_ns$sigma, gev_ns$xi, rp)
    rl_rows[[length(rl_rows) + 1]] <- data.frame(
      province = pv, return_period = rp,
      RL_GEV = rl_gev, RL_GPD_POT = rl_gpd, RL_NonStat_2025 = rl_ns_end
    )
  }
}

gev_tbl <- bind_rows(gev_rows) %>% mutate(province = factor(province, levels = prov_order))
gpd_tbl <- bind_rows(gpd_rows) %>% mutate(province = factor(province, levels = prov_order))
ns_tbl  <- bind_rows(ns_rows)  %>% mutate(province = factor(province, levels = prov_order))
rl_tbl  <- bind_rows(rl_rows)  %>% mutate(province = factor(province, levels = prov_order))

# 5. Export CSV & Excel
write.csv(gev_tbl, file.path(csv_dir, "Stage6_GEV_Parameters.csv"), row.names = FALSE)
write.csv(gpd_tbl, file.path(csv_dir, "Stage6_GPD_POT_Summary.csv"), row.names = FALSE)
write.csv(ns_tbl,  file.path(csv_dir, "Stage6_Stat_vs_NonStat_EVT.csv"), row.names = FALSE)
write.csv(rl_tbl,  file.path(csv_dir, "Stage6_Return_Levels.csv"), row.names = FALSE)

xlsx_path <- file.path(out_dir, "stage6_evt_analysis_1981_2025.xlsx")
if (has_openxlsx) {
  wb <- openxlsx::createWorkbook()
  openxlsx::addWorksheet(wb, "GEV_Parameters");    openxlsx::writeData(wb, "GEV_Parameters", gev_tbl)
  openxlsx::addWorksheet(wb, "GPD_POT_Summary");   openxlsx::writeData(wb, "GPD_POT_Summary", gpd_tbl)
  openxlsx::addWorksheet(wb, "Return_Levels");     openxlsx::writeData(wb, "Return_Levels", rl_tbl)
  openxlsx::addWorksheet(wb, "Stat_vs_NonStat");   openxlsx::writeData(wb, "Stat_vs_NonStat", ns_tbl)
  openxlsx::saveWorkbook(wb, xlsx_path, overwrite = TRUE)
}

# 6. Publication-grade English 300-DPI figures
theme_pub <- theme_bw(base_size = 11) +
  theme(
    panel.grid.minor = element_blank(),
    strip.background = element_rect(fill = "grey95", color = "grey40"),
    strip.text = element_text(face = "bold", size = 10),
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(size = 9.5, color = "grey30")
  )

# Fig 1: GEV parameters (Location mu, Scale sigma, Shape xi)
gev_long <- gev_tbl %>%
  select(province, GEV_mu, GEV_sigma, GEV_xi) %>%
  pivot_longer(-province, names_to = "param", values_to = "val") %>%
  mutate(param = recode(param, "GEV_mu" = "Location (mu)", "GEV_sigma" = "Scale (sigma)", "GEV_xi" = "Shape (xi)"))

p1 <- ggplot(gev_long, aes(x = province, y = val, fill = param)) +
  geom_col(color = "grey25", width = 0.7) +
  facet_wrap(~ param, scales = "free_y", ncol = 1) +
  labs(title = "1. GEV Distribution Parameters (Annual Maxima, 1981-2025)",
       x = "Province", y = "Parameter Estimate") +
  theme_pub + theme(legend.position = "none", axis.text.x = element_text(angle = 20, hjust = 1))
ggsave(file.path(fig_dir, "fig1_gev_parameters_9provinces.png"), p1, width = 10, height = 8.4, dpi = 300)

# Fig 2: POT / GPD threshold & exceedance rate
p2 <- ggplot(gpd_tbl, aes(x = reorder(province, POT_thresh_u), y = POT_thresh_u)) +
  geom_col(fill = "#D95F02", color = "grey25", width = 0.68) +
  geom_text(aes(label = sprintf("u=%.1f (%.1f/yr)", POT_thresh_u, POT_lambda_yr)), hjust = -0.08, size = 3.0) +
  coord_flip() +
  expand_limits(y = max(gpd_tbl$POT_thresh_u, na.rm = TRUE) * 1.35) +
  labs(title = "2. POT Threshold (P95) & Annual Exceedance Rate",
       x = "Province", y = "Threshold FWI (u)") +
  theme_pub
ggsave(file.path(fig_dir, "fig2_pot_gpd_thresholds.png"), p2, width = 10.2, height = 5.6, dpi = 300)

# Fig 3: Return level curves (GEV) across 9 provinces
p3 <- ggplot(rl_tbl, aes(x = return_period, y = RL_GEV, color = province)) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.1) +
  scale_x_log10(breaks = return_periods) +
  labs(title = "3. GEV Return Level Curves Across Southeastern Turkiye (1981-2025)",
       x = "Return Period (years, log scale)", y = "Return Level (FWI)", color = "Province") +
  theme_pub
ggsave(file.path(fig_dir, "fig3_gev_return_level_curves.png"), p3, width = 10.8, height = 6.2, dpi = 300)

# Fig 4: GEV vs GPD/POT 50-year return levels
rl_50 <- rl_tbl %>% filter(return_period == 50) %>%
  select(province, RL_GEV, RL_GPD_POT) %>%
  pivot_longer(-province, names_to = "model", values_to = "rl50") %>%
  mutate(model = recode(model, "RL_GEV" = "GEV (Block Maxima)", "RL_GPD_POT" = "GPD (POT)"))

p4 <- ggplot(rl_50, aes(x = reorder(province, rl50), y = rl50, fill = model)) +
  geom_col(position = "dodge", color = "grey25", width = 0.7) + coord_flip() +
  scale_fill_manual(values = c("GEV (Block Maxima)" = "#1B7837", "GPD (POT)" = "#762A83")) +
  labs(title = "4. 50-Year Return Level Comparison: GEV vs. GPD (POT)",
       x = "Province", y = "50-Year Return Level (FWI)", fill = "EVT Model") +
  theme_pub
ggsave(file.path(fig_dir, "fig4_rl50_gev_vs_gpd.png"), p4, width = 10, height = 5.6, dpi = 300)

# Fig 5: Stationary vs Non-stationary 100-yr return levels
rl_100 <- rl_tbl %>% filter(return_period == 100) %>%
  select(province, RL_GEV, RL_NonStat_2025) %>%
  pivot_longer(-province, names_to = "model", values_to = "rl100") %>%
  mutate(model = recode(model, "RL_GEV" = "Stationary GEV", "RL_NonStat_2025" = "Non-Stationary (2025)"))

p5 <- ggplot(rl_100, aes(x = reorder(province, rl100), y = rl100, fill = model)) +
  geom_col(position = "dodge", color = "grey25", width = 0.7) + coord_flip() +
  scale_fill_manual(values = c("Stationary GEV" = "#2B5C8F", "Non-Stationary (2025)" = "#B2182B")) +
  labs(title = "5. Stationary vs. Non-Stationary 100-Year Return Levels",
       x = "Province", y = "100-Year Return Level (FWI)", fill = "Model") +
  theme_pub
ggsave(file.path(fig_dir, "fig5_stat_vs_nonstat_rl100.png"), p5, width = 10, height = 5.6, dpi = 300)

# Fig 6: Delta AIC heatmap for Stationary vs Non-Stationary EVT
p6 <- ggplot(ns_tbl, aes(x = "Delta AIC (NS - S)", y = province, fill = Delta_AIC)) +
  geom_tile(color = "white", width = 0.65) +
  geom_text(aes(label = sprintf("%.1f (%s)", Delta_AIC, Preferred_Model)), size = 3.1) +
  scale_fill_gradient2(low = "#B2182B", mid = "#F7F7F7", high = "#2166AC", midpoint = 0) +
  labs(title = "6. Model Selection: Stationary vs. Non-Stationary EVT",
       subtitle = "Negative Delta AIC favors Non-Stationary GEV (time-varying location mu(t))",
       x = "", y = "Province", fill = "Delta AIC") +
  theme_pub
ggsave(file.path(fig_dir, "fig6_delta_aic_model_selection.png"), p6, width = 9.5, height = 5.6, dpi = 300)

# 7. Open in RStudio & Windows
if (interactive()) View(rl_tbl %>% filter(return_period %in% c(10, 50, 100)), title = "Stage6_Return_Levels")
print(p3)

if (.Platform$OS.type == "windows") {
  shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
  shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
  if (has_openxlsx && file.exists(xlsx_path)) {
    shell.exec(normalizePath(xlsx_path, winslash = "\\", mustWork = FALSE))
  }
}

cat("\n[Stage 6 DONE]\n")
cat("Folder : ", out_dir, "\n")
cat("Figures: ", fig_dir, "\n")