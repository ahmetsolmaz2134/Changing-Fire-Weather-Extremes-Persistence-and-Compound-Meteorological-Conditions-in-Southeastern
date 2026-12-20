# Changing Fire Weather Extremes, Persistence and Compound Meteorological Conditions in Southeastern Türkiye (1981–2025)

**Researcher:** Ahmet Solmaz  
**Study area:** Southeastern Türkiye (nine provinces)  
**Study period:** 1981–2025  
**Primary data source:** NASA POWER  
**Analysis environment:** R

---

## Abstract

This study examines the temporal behaviour, intensity, persistence and multivariate structure of meteorological conditions that may favour fire development and spread across nine provinces in Southeastern Türkiye. Daily meteorological inputs from NASA POWER are used to construct fire-weather indicators and investigate extreme conditions, temporal changes, inter-provincial contrasts and compound hot–dry–windy conditions. The analytical framework combines descriptive statistics, percentile thresholds, non-parametric comparisons, trend and change-point methods, extreme value modelling, temporal-dependence diagnostics, copula models, principal component analysis and hierarchical clustering.

The study is an assessment of **fire-conducive meteorological conditions**. It does not model observed wildfire ignition, burned area, fire perimeters or fire impacts, and therefore should not be interpreted as a wildfire-occurrence prediction model.

## Why was this study conducted?

Fire weather is not determined by temperature alone. High temperatures, low atmospheric humidity, precipitation deficits and wind can occur together, potentially creating meteorological conditions favourable to fuel drying and fire spread. Their frequency and persistence may also vary substantially between neighbouring provinces.

The study was designed to address four connected research needs:

1. Determine how fire-weather indicators and their extreme values vary across Southeastern Türkiye.
2. quantify the frequency, intensity, duration and seasonal concentration of extreme fire-weather conditions.
3. Examine temporal dependence, structural changes and the statistical behaviour of rare extremes.
4. Evaluate whether compound hot–dry and hot–dry–windy conditions differ among provinces and how the meteorological variables co-vary.

The regional, multi-method design is intended to provide a reproducible climatological assessment that can inform further research on climate-related fire-weather exposure. It does not attribute changes to anthropogenic climate change and does not establish ecological or fire-risk outcomes without independent fire and fuel data.

## Study area

The analysis covers Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Siirt, Şırnak and Şanlıurfa. Each province is treated as a separate analytical unit to support inter-provincial comparison over the common 1981–2025 period.

## Data

Daily meteorological variables are obtained from the [NASA POWER project](https://power.larc.nasa.gov/).

| Variable | NASA POWER parameter | Unit |
|---|---|---|
| Maximum air temperature | `T2M_MAX` | °C |
| Minimum air temperature | `T2M_MIN` | °C |
| Mean air temperature | `T2M` | °C |
| Relative humidity | `RH2M` | % |
| Wind speed at 10 m | `WS10M` | m s⁻¹ |
| Corrected precipitation | `PRECTOTCORR` | mm day⁻¹ |
| All-sky surface shortwave radiation | `ALLSKY_SFC_SW_DWN` | MJ m⁻² day⁻¹ |

NASA POWER is a gridded/reanalysis-supported data product. These data are not equivalent to quality-controlled in-situ station observations. Spatial representativeness, temporal aggregation, missing values and parameter definitions should be considered when interpreting results.

## Analytical workflow

The repository contains ten analytical stages, with R scripts, tabular outputs and figure files.

1. **Descriptive climatology:** summary statistics and provincial distributions.
2. **Fire-weather index calculations:** moisture and spread-related components, with an explicit distinction between standard FWI and a data-derived proxy.
3. **Extreme-event identification:** P90, P95 and P99 thresholds; annual frequency, seasonal occurrence, intensity and duration.
4. **Trend analysis:** Mann–Kendall, Sen-type slope estimates, regression-based summaries and supporting diagnostics.
5. **Change-point analysis:** Pettitt, PELT and multiple segmentation outputs.
6. **Extreme Value Theory:** annual maxima/GEV, peaks-over-threshold/GPD, return levels and stationary versus non-stationary model comparison.
7. **Persistence and temporal dependence:** ACF, PACF, runs, event spells, declustering and extremal-index estimates.
8. **Compound extremes:** hot–dry and hot–dry–windy event frequencies, conditional probabilities and copula-based dependence.
9. **Inter-provincial comparison:** Kruskal–Wallis, pairwise post-hoc comparisons, Spearman association, PCA and Ward hierarchical clustering.
10. **Statistical validation:** bootstrap confidence intervals, goodness-of-fit summaries, residual diagnostics and false-discovery-rate (FDR) adjustment.

## Selected quantitative findings

The values below are transcribed from the repository's committed CSV outputs. They are descriptive summaries of the current analysis files, not independent validation of the underlying data or code.

### 1. Inter-provincial differences

The Kruskal–Wallis tests indicate differences among the nine provincial groups for all five reported variables:

| Variable | H statistic | p-value | Epsilon-squared |
|---|---:|---:|---:|
| FWI indicator | 183.25 | 2.14 × 10⁻³⁵ | 0.443 |
| Maximum temperature | 300.48 | 3.26 × 10⁻⁶⁰ | 0.739 |
| Relative humidity | 288.11 | 1.39 × 10⁻⁵⁷ | 0.707 |
| Wind speed | 380.57 | 2.67 × 10⁻⁷⁷ | 0.941 |
| Precipitation | 73.57 | 9.53 × 10⁻¹³ | 0.166 |

These results indicate substantial between-province heterogeneity in the analysed distributions. They do not, by themselves, identify which pairs of provinces differ; the Holm-adjusted post-hoc output should be consulted for pairwise interpretation.

### 2. Provincial mean FWI-indicator estimates

The bootstrap summary (45 annual observations per province) reports the following mean values and 95% confidence intervals:

| Province | Mean | 95% CI |
|---|---:|---:|
| Adıyaman | 39.17 | 37.94–40.39 |
| Batman | 32.53 | 31.58–33.57 |
| Diyarbakır | 35.55 | 34.40–36.71 |
| Gaziantep | 42.31 | 40.91–43.69 |
| Kilis | 37.06 | 35.83–38.36 |
| Mardin | 37.36 | 36.35–38.37 |
| Siirt | 33.78 | 32.74–34.87 |
| Şırnak | 37.73 | 36.78–38.74 |
| Şanlıurfa | 47.01 | 45.42–48.54 |

Within this output, Şanlıurfa has the highest reported mean (47.01), while Batman has the lowest (32.53). These are model-derived indicator summaries and should not be read as observed fire incidence or direct measures of actual fire danger.

### 3. Extreme thresholds and event duration

The provincial P95 thresholds range from 50.39 in Kilis to 73.94 in Şanlıurfa. The P99 thresholds range from 59.46 in Kilis to 86.34 in Şanlıurfa.

At the P90 threshold, the event-summary table reports the highest mean event duration in Şırnak (4.10 days), closely followed by Kilis (4.01 days). The longest single P90 spell recorded in that table is 41 days in Siirt. These values describe threshold-defined indicator spells, not the duration of actual wildfires.

### 4. Seasonal concentration

The seasonal extreme-frequency output shows a strong concentration in **June–August (JJA)** across all nine provinces. The reported P90 seasonal rates for JJA range from approximately 31.59% in Kilis to 35.94% in Şanlıurfa. Winter (DJF) P90, P95 and P99 rates are reported as zero for all provinces in this table.

### 5. Extreme value modelling

The GEV annual-maximum output reports the largest observed annual maximum indicator value in Adıyaman (123.00), followed by Şanlıurfa (116.41) and Gaziantep (112.38).

The stationary versus non-stationary comparison selects a non-stationary specification for four provinces at the nominal 0.05 level:

| Province | Likelihood-ratio p-value | Selected model |
|---|---:|---|
| Diyarbakır | 0.0393 | Non-stationary |
| Gaziantep | 0.0454 | Non-stationary |
| Kilis | 0.0284 | Non-stationary |
| Mardin | 0.0108 | Non-stationary |

The remaining five provinces are labelled stationary in the current comparison table. These are nominal model-comparison results; the repository output does not show a multiplicity-adjusted p-value for this specific set of nine likelihood-ratio tests. Return-level estimates, especially 50- and 100-year values based on a 45-year record, carry substantial extrapolation uncertainty and must be interpreted cautiously.

### 6. Compound hot–dry and hot–dry–windy conditions

Across the 45 annual observations per province, the compound summary reports:

- Hot–dry years: 4–7 years per province (8.89%–15.56%).
- Hot–dry–windy years: 1–3 years per province (2.22%–6.67%).
- The highest reported empirical hot–dry–windy proportion is in Adıyaman (6.67%).
- The highest empirical hot–dry proportion is shared by Adıyaman and Diyarbakır (15.56%).

The Gaussian copula is listed as the preferred copula for all nine provinces in the current summary. Copula selection and joint probabilities remain conditional on the event definitions, sample size, fitting procedure and goodness-of-fit diagnostics.

### 7. PCA and provincial grouping

The first principal component explains 61.50% of the variance and the second explains 20.67%; together they explain **82.16%**. Ward hierarchical clustering divides the nine provincial profiles into three groups in the committed output:

- Cluster 1: Adıyaman, Gaziantep, Kilis
- Cluster 2: Batman, Diyarbakır, Mardin, Siirt, Şırnak
- Cluster 3: Şanlıurfa

These clusters summarize similarity in the variables used to construct the provincial profiles; they are not fire-risk classes.

## Figures

All 61 PNG figure files currently present in the repository are embedded below. They are grouped by their figure-number prefixes to make the visual record navigable. Figure filenames are retained so that each image can be matched to its source file.

### Overview and initial diagnostics

![Descriptive overview](fig8_descriptive_overview_panel.png)

![Figure: descriptive distribution](fig1_ (1).png)

![FWI components heatmap](fig1_fwi_components_heatmap.png)

![Mean heatmap](fig1_mean_heatmap.png)

![Median heatmap](fig2_median_heatmap.png)

![Annual FWI OLS](fig1_annual_fwi_ols.png)

![Annual FWI by province](fig3_annual_fwi_9provinces.png)

![Seasonal FWI by province](fig4_seasonal_fwi_9provinces.png)

![Minimum and maximum range](fig7_minmax_range.png)

![Standard deviation heatmap](fig3_sd_heatmap.png)

![Coefficient of variation heatmap](fig4_cv_heatmap.png)

![Skewness heatmap](fig5_skewness_heatmap.png)

![Kurtosis heatmap](fig6_kurtosis_heatmap.png)

### Thresholds, extreme-event frequency and duration

![Threshold overview](fig1_thresholds.png)

![P90 threshold](fig1_threshold_p90.png)

![P95 threshold](fig2_threshold_p95.png)

![P99 threshold](fig3_threshold_p99.png)

![Extreme event frequency](fig4_extreme_event_frequency.png)

![Seasonal extremes](fig7_seasonal_extremes.png)

![Extreme event intensity](fig5_extreme_event_intensity.png)

![Event duration](fig6_event_duration.png)

![Extreme event duration](fig6_extreme_event_duration.png)

![Run theory](fig3_run_theory.png)

![Event declustering](fig4_event_declustering.png)

![FWI intensity benchmarks](fig5_fwi_intensity_benchmarks.png)

### Trend and change-point analysis

![All component annual trends](fig2_all6_components_annual_trends.png)

![Sen slope versus OLS](fig2_sen_vs_ols.png)

![Tau versus Sen percentage](fig4_tau_vs_sen_pct.png)

![Pettitt regimes](fig1_pettitt_regimes_9provinces.png)

![Pettitt shift magnitude](fig2_pettitt_shift_magnitude.png)

![Change-point timeline](fig3_changepoint_timeline_all_methods.png)

![Multiple change-point counts](fig4_multiple_cpt_counts.png)

### Extreme Value Theory and model diagnostics

![GEV parameters](fig1_gev_parameters_9provinces.png)

![POT GPD thresholds](fig2_pot_gpd_thresholds.png)

![GEV return-level curves](fig3_gev_return_level_curves.png)

![50-year return-level comparison](fig4_rl50_gev_vs_gpd.png)

![Stationary versus non-stationary 100-year return levels](fig5_stat_vs_nonstat_rl100.png)

![Delta AIC model selection](fig6_delta_aic_model_selection.png)

![Goodness-of-fit AIC](fig2_goodness_of_fit_aic.png)

![Kolmogorov–Smirnov diagnostics](fig3_kolmogorov_smirnov.png)

![Anderson–Darling diagnostics](fig4_anderson_darling.png)

![Residual diagnostics](fig5_residual_diagnostics.png)

![OLS R-squared](fig5_ols_r2.png)

![FDR correction](fig6_fdr_correction.png)

![Bootstrap confidence intervals](fig1_bootstrap_ci95.png)

### Persistence and temporal dependence

![ACF](fig1_acf.png)

![PACF](fig2_pacf.png)

![Extremal index](fig5_extremal_index.png)

![Event duration distribution](fig6_event_duration.png)

![Additional duration distribution](fig6_extreme_event_duration.png)

### Compound events and dependence

![Compound hot-dry conditions](fig1_compound_hot_dry.png)

![Compound hot-dry-windy conditions](fig2_compound_hot_dry_windy.png)

![Joint probability](fig3_joint_probability.png)

![Conditional probability](fig4_conditional_probability.png)

![Gaussian copula](fig5_gaussian_copula.png)

![Student-t copula](fig6_t_copula.png)

![FWI component heatmap](fig1_fwi_components_heatmap.png)

![Correlation matrix](fig3_spearman_correlation.png)

### Inter-provincial structure and multivariate analysis

![Kruskal–Wallis comparison](fig1_kruskal_wallis.png)

![Dunn post-hoc heatmap](fig2_dunn_posthoc_heatmap.png)

![P-values heatmap](fig3_pvalues_heatmap.png)

![PCA biplot](fig4_pca_biplot.png)

![Hierarchical clustering](fig5_hierarchical_clustering.png)

![Bootstrap confidence intervals](fig1_bootstrap_ci95.png)

### Additional repository figures

![Annual FWI overview](fig1_annual_fwi_ols.png)

![Threshold distribution](fig1_thresholds.png)

![Pettitt regime comparison](fig1_pettitt_regimes_9provinces.png)

![GEV parameter comparison](fig1_gev_parameters_9provinces.png)

![Gaussian copula joint structure](fig5_gaussian_copula.png)

![Extremal index comparison](fig5_extremal_index.png)

![PCA and provincial profiles](fig4_pca_biplot.png)

![Inter-provincial cluster structure](fig5_hierarchical_clustering.png)

![Residual series overview](fd.png)

## Excel workbooks and downloadable tables

The repository contains the following Excel workbooks. Select a file to open or download it from GitHub.

| Analytical stage | Excel workbook |
|---|---|
| Stage 1 — Descriptive statistics | [stage1_descriptive_statistics_all7_1981_2025.xlsx](./stage1_descriptive_statistics_all7_1981_2025.xlsx) |
| Stage 2 — Fire-weather index components | [stage2_fwi_components_1981_2025.xlsx](./stage2_fwi_components_1981_2025.xlsx) |
| Stage 3 — Extreme-event analysis | [stage3_extreme_events_1981_2025.xlsx](./stage3_extreme_events_1981_2025.xlsx) · [stage3_extreme_events_all7_1981_2025.xlsx](./stage3_extreme_events_all7_1981_2025.xlsx) |
| Stage 4 — Trend analysis | [stage4_trend_analysis_1981_2025.xlsx](./stage4_trend_analysis_1981_2025.xlsx) |
| Stage 5 — Change-point analysis | [stage5_changepoint_analysis_1981_2025.xlsx](./stage5_changepoint_analysis_1981_2025.xlsx) |
| Stage 6 — Extreme Value Theory | [stage6_evt_analysis_1981_2025.xlsx](./stage6_evt_analysis_1981_2025.xlsx) |
| Stage 7 — Persistence and dependence | [stage7_persistence_dependence_1981_2025.xlsx](./stage7_persistence_dependence_1981_2025.xlsx) · [Stage7_Persistence_Dependence_ALL6.xlsx](./Stage7_Persistence_Dependence_ALL6.xlsx) |
| Stage 8 — Compound extremes | [Stage8_Compound_Extremes_ALL6.xlsx](./Stage8_Compound_Extremes_ALL6.xlsx) |
| Stage 9 — Inter-province comparison | [Stage9_InterProvince_Comparison_ALL5.xlsx](./Stage9_InterProvince_Comparison_ALL5.xlsx) |
| Stage 10 — Statistical validation | [Stage10_Statistical_Validation_ALL6.xlsx](./Stage10_Statistical_Validation_ALL6.xlsx) |


Additional CSV tables include annual extreme-event frequencies, seasonal extremes, event intensity and duration, P90/P95/P99 thresholds, GEV parameters, GPD/POT summaries, return levels, persistence summaries, compound-event summaries, provincial correlations, PCA variance and hierarchical-cluster assignments. They can be accessed from the [repository file list](.).

## Interpretation and limitations

Several methodological qualifications are essential for a defensible interpretation:

1. **FWI input compatibility.** The standard Canadian FWI System is conventionally driven by observations near local noon and 24-hour accumulated precipitation. NASA POWER daily aggregates do not automatically satisfy those observation conventions. The repository's FWI-related series should therefore be described as a NASA POWER-derived FWI estimate/proxy unless input timing, initialization, unit conversion and validation against suitable station observations are documented. The index is not an observed fire-danger record.
2. **Input and code provenance.** The R scripts include fallback pathways and automated file discovery. Before publication, each stage should be rerun from a single documented source dataset, and the exact input file, transformations, missing-data handling, initial moisture-code values and package versions should be recorded. Any fallback or imputed meteorological inputs must be disclosed; they must not be mistaken for measured or downloaded values.
3. **Trend inference.** Annual series contain only 45 observations per province. Serial dependence, multiple testing and the distinction between a trend in a derived indicator and a trend in actual fire occurrence need to be considered. Report effect sizes and uncertainty alongside p-values.
4. **Extreme-value extrapolation.** Return periods longer than the observational record are extrapolations, not empirical recurrence intervals. Diagnostics, threshold sensitivity, declustering and confidence intervals are required.
5. **Compound-event interpretation.** Joint probabilities depend on operational definitions of hot, dry and windy conditions and on the selected copula. They describe meteorological co-occurrence, not the probability of a wildfire.
6. **No fire observations or fuel data.** The analysis does not include ignition records, burned area, vegetation/fuel moisture, land cover, topography or human activity. It cannot establish wildfire risk, fire impacts or causal drivers.

## Reproducibility and research transparency

The repository includes numbered R scripts (`1. Code.R`–`10. Code.R`), Excel workbooks, CSV tables and PNG figures. For a reproducible research release, the next version should also provide: a single end-to-end execution order; a package/version file; a data dictionary; a clear description of all thresholds and event definitions; a validation section for the FWI calculation; and a provenance record linking every table and figure to its generating script.

## Researcher

**This research was conducted and prepared by Ahmet Solmaz.**

The repository is presented as an independent research portfolio project in climatology and environmental geography.

## Citation

Solmaz, A. (2026). *Changing Fire Weather Extremes, Persistence and Compound Meteorological Conditions in Southeastern Türkiye (1981–2025).* GitHub repository.

---

*Keywords:* Fire weather; fire-conducive meteorological conditions; climate extremes; NASA POWER; extreme value theory; GEV; GPD; POT; Mann–Kendall; Sen's slope; Pettitt test; PELT; persistence; run theory; extremal index; compound extremes; copula; principal component analysis; Southeastern Türkiye.
