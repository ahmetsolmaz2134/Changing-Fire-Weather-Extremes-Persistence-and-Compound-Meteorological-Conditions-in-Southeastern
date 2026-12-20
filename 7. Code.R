base_dir <- file.path(Sys.getenv("USERPROFILE"), "OneDrive", "Belgeler")
src_xlsx <- file.path(base_dir, "fire_weather_stage7_CLEAN_EXPORT", "Stage7_Persistence_Dependence_ALL6.xlsx")
src_csv  <- file.path(base_dir, "fire_weather_stage7_COMPLETE_FINAL", "tables_csv")

out_dir  <- file.path(base_dir, "fire_weather_stage7_FINAL_READY")
fig_dir  <- file.path(out_dir, "figures")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)

sum_df <- read.csv(file.path(src_csv, "Stage7_Persistence_Summary.csv"))
acf_df <- read.csv(file.path(src_csv, "Stage7_ACF.csv"))
pacf_df <- read.csv(file.path(src_csv, "Stage7_PACF.csv"))
dur_df <- read.csv(file.path(src_csv, "Stage7_Duration_Distribution.csv"))

prov_order <- c("Adiyaman", "Batman", "Diyarbakir", "Gaziantep", "Kilis", "Mardin", "Siirt", "Sirnak", "Sanliurfa")

save_p <- function(name, w, h, expr) {
  png(file.path(fig_dir, name), width = w, height = h, res = 300)
  on.exit(dev.off(), add = TRUE)
  expr
}

save_p("fig1_acf.png", 2400, 1800, {
  par(mfrow = c(3, 3), mar = c(3.6, 3.6, 2.2, 1))
  for (pv in prov_order) {
    d <- acf_df[acf_df$province == pv, ]
    plot(d$lag, d$acf, type = "h", lwd = 2, col = "#2B5C8F", ylim = c(-0.5, 1), main = paste("1. ACF -", pv), xlab = "Lag (years)", ylab = "ACF")
    abline(h = c(-1, 0, 1) * d$ci_95[1], col = c("#B2182B", "grey40", "#B2182B"), lty = c(2, 1, 2))
  }
})

save_p("fig2_pacf.png", 2400, 1800, {
  par(mfrow = c(3, 3), mar = c(3.6, 3.6, 2.2, 1))
  for (pv in prov_order) {
    d <- pacf_df[pacf_df$province == pv, ]
    plot(d$lag, d$pacf, type = "h", lwd = 2, col = "#762A83", ylim = c(-0.5, 1), main = paste("2. PACF -", pv), xlab = "Lag (years)", ylab = "PACF")
    abline(h = c(-1, 0, 1) * d$ci_95[1], col = c("#1B7837", "grey40", "#1B7837"), lty = c(2, 1, 2))
  }
})

save_p("fig3_run_theory.png", 2200, 1300, {
  par(mar = c(5, 8.5, 3, 2))
  mat <- t(as.matrix(sum_df[, c("mean_pos_run", "max_pos_run")]))
  barplot(mat, beside = TRUE, horiz = TRUE, names.arg = sum_df$province, las = 1,
          col = c("#FDAE61", "#B2182B"), main = "3. Run Theory: Mean vs Max Positive Runs", xlab = "Run length (years)")
  legend("bottomright", legend = c("Mean Run", "Max Run"), fill = c("#FDAE61", "#B2182B"), bty = "n")
})

save_p("fig4_event_declustering.png", 2200, 1300, {
  par(mar = c(7, 4.5, 3, 2))
  mat <- t(as.matrix(sum_df[, c("n_exceedances", "n_clusters")]))
  barplot(mat, beside = TRUE, names.arg = sum_df$province, las = 2,
          col = c("#92C5DE", "#0571B0"), main = "4. Event Declustering: Exceedances vs Clusters", ylab = "Count")
  legend("topright", legend = c("Exceedances", "Clusters"), fill = c("#92C5DE", "#0571B0"), bty = "n")
})

save_p("fig5_extremal_index.png", 2200, 1300, {
  par(mar = c(5, 8.5, 3, 2))
  ord <- order(sum_df$theta_FerroSegers, na.last = TRUE)
  barplot(sum_df$theta_FerroSegers[ord], names.arg = sum_df$province[ord], horiz = TRUE, las = 1,
          xlim = c(0, 1.05), col = "#D95F02", main = "5. Extremal Index (Ferro-Segers)", xlab = "theta")
})

save_p("fig6_event_duration.png", 2400, 1800, {
  par(mfrow = c(3, 3), mar = c(3.6, 3.6, 2.2, 1))
  for (pv in prov_order) {
    d <- dur_df[dur_df$province == pv, ]
    barplot(d$pct, names.arg = d$duration_class, col = "#4393C3", ylim = c(0, 100), main = paste("6. Duration -", pv), ylab = "Share (%)")
  }
})

out_xlsx <- file.path(out_dir, "Stage7_Persistence_Dependence_ALL6.xlsx")
if (file.exists(src_xlsx)) file.copy(src_xlsx, out_xlsx, overwrite = TRUE)

shell.exec(normalizePath(out_dir, winslash = "\\", mustWork = FALSE))
shell.exec(normalizePath(fig_dir, winslash = "\\", mustWork = FALSE))
if (file.exists(out_xlsx)) shell.exec(normalizePath(out_xlsx, winslash = "\\", mustWork = FALSE))
print(list.files(out_dir, recursive = TRUE))