# Changing Fire Weather Extremes, Persistence and Compound Meteorological Conditions in Southeastern Türkiye (1981–2025)

**Researcher:** Ahmet Solmaz  
**Study period:** 1981–2025  
**Spatial coverage:** Nine provinces in Southeastern Türkiye  
**Data source:** NASA POWER  
**Analysis environment:** R

---

## Abstract

This research investigates the climatological characteristics of fire-conducive weather conditions across Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Siirt, Şırnak and Şanlıurfa during 1981–2025. The analysis examines the distribution and threshold exceedance of a derived Fire Weather Index (FWI) indicator, the temporal persistence and duration of extreme episodes, inter-provincial differences, extreme-value behaviour, and the co-occurrence of hot, dry and windy conditions.

The analytical workflow combines descriptive statistics, percentile-based event identification, non-parametric group comparisons, bootstrap confidence intervals, extreme-value models (GEV and GPD/POT), dependence diagnostics, copula-based joint-event analysis, principal component analysis (PCA) and hierarchical clustering. The repository contains ten stages of R scripts and associated Excel/CSV outputs, together with 61 PNG figures.

**Scope:** this is a climatological analysis of meteorological conditions that may be conducive to fire. It does not analyse observed wildfire ignition, fire counts, burned area, fire perimeters or fire impacts. Its results must not be interpreted as observed wildfire risk or as a prediction of wildfire occurrence.

## Research rationale and objectives

Fire-conducive weather emerges from the interaction of several atmospheric conditions rather than temperature alone. Elevated temperature, low relative humidity, limited precipitation and wind can combine to favour atmospheric and fuel drying and conditions conducive to fire spread. The frequency, intensity, persistence and seasonal timing of these combinations may differ across neighbouring provinces.

The study was designed to:

1. Characterise the spatial distribution of the derived fire-weather indicator across nine provinces.
2. Quantify extreme indicator values using P90, P95 and P99 thresholds and describe event frequency, intensity and duration.
3. Examine temporal dependence and persistence in annual indicator series.
4. Evaluate distributional differences between provinces using non-parametric tests and multivariate methods.
5. Characterise rare extremes using GEV and GPD/POT approaches and compare stationary and non-stationary specifications.
6. Quantify the empirical co-occurrence of hot–dry and hot–dry–windy annual conditions and examine dependence using copula models.

The regional focus provides a consistent framework for comparing climatological patterns within Southeastern Türkiye. The study does not, by itself, attribute any detected pattern to anthropogenic climate change or establish a causal relationship between weather and wildfire occurrence.

## Study area and data

The study covers nine provinces: Adıyaman, Batman, Diyarbakır, Gaziantep, Kilis, Mardin, Siirt, Şırnak and Şanlıurfa.

Daily meteorological inputs are obtained from [NASA POWER](https://power.larc.nasa.gov/).

| Variable | NASA POWER parameter | Unit |
|---|---|---|
| Maximum air temperature | `T2M_MAX` | °C |
| Minimum air temperature | `T2M_MIN` | °C |
| Mean air temperature | `T2M` | °C |
| Relative humidity | `RH2M` | % |
| Wind speed at 10 m | `WS10M` | m s⁻¹ |
| Corrected precipitation | `PRECTOTCORR` | mm day⁻¹ |
| All-sky surface shortwave radiation | `ALLSKY_SFC_SW_DWN` | MJ m⁻² day⁻¹ |

NASA POWER provides gridded meteorological estimates rather than conventional point-station observations. Spatial representativeness and differences between gridded daily products and station observations should therefore be considered when interpreting the results.

## Methods

The repository is organised into ten analytical stages:

1. **Descriptive statistics:** provincial summaries and distributional visualisation.
2. **Fire-weather indicator components:** calculation and visual assessment of the FWI-related components.
3. **Extreme-event analysis:** P90, P95 and P99 thresholds; event frequency, intensity and duration; seasonal distribution.
4. **Trend analysis:** annual and component-level trend assessment, including Mann–Kendall/Sen and regression-related outputs.
5. **Change-point analysis:** Pettitt, PELT and multiple change-point segmentation.
6. **Extreme Value Theory:** GEV annual maxima and GPD/POT threshold exceedances; return-level estimates; stationary/non-stationary comparison.
7. **Persistence and dependence:** ACF, PACF, run-based summaries, event spells and extremal-index estimates.
8. **Compound extremes:** hot–dry and hot–dry–windy event summaries, conditional/joint probabilities and Gaussian/Student-t copula outputs.
9. **Inter-provincial comparison:** Kruskal–Wallis, Holm-adjusted pairwise comparisons, Spearman correlation, PCA and Ward hierarchical clustering.
10. **Statistical validation:** bootstrap confidence intervals, distributional goodness-of-fit, residual diagnostics and FDR-adjusted results.

## Results

All numerical results in this section are taken from the committed CSV output files in this repository. Values are reported as stored in those files; they have not been independently recomputed from the underlying daily NASA POWER input data.

### 1. Inter-provincial differences: Kruskal–Wallis tests

The Kruskal–Wallis output indicates statistically significant differences among the nine provincial groups for each of the five variables tested.

| Variable | H statistic | df | p-value | Epsilon-squared |
|---|---:|---:|---:|---:|
| FWI indicator | 183.246 | 8 | 2.14 × 10⁻³⁵ | 0.443 |
| Maximum temperature | 300.476 | 8 | 3.26 × 10⁻⁶⁰ | 0.739 |
| Relative humidity | 288.115 | 8 | 1.39 × 10⁻⁵⁷ | 0.707 |
| Wind speed | 380.572 | 8 | 2.67 × 10⁻⁷⁷ | 0.941 |
| Precipitation | 73.571 | 8 | 9.53 × 10⁻¹³ | 0.166 |

The largest reported epsilon-squared value is for wind speed (0.941), followed by maximum temperature (0.739) and relative humidity (0.707). These statistics indicate strong between-group separation in the analysed data. The omnibus test does not identify which specific province pairs differ; pairwise interpretation requires the Holm-adjusted post-hoc results.

### 2. Provincial mean FWI indicator and bootstrap confidence intervals

The bootstrap output contains 45 annual observations for each province.

| Province | Mean FWI indicator | 95% bootstrap CI |
|---|---:|---:|
| Adıyaman | 39.168 | 37.942–40.386 |
| Batman | 32.528 | 31.581–33.566 |
| Diyarbakır | 35.549 | 34.397–36.709 |
| Gaziantep | 42.312 | 40.915–43.692 |
| Kilis | 37.059 | 35.825–38.357 |
| Mardin | 37.363 | 36.346–38.371 |
| Siirt | 33.781 | 32.741–34.872 |
| Şırnak | 37.729 | 36.776–38.742 |
| Şanlıurfa | 47.007 | 45.417–48.537 |

Şanlıurfa has the highest mean in this table (47.007), while Batman has the lowest (32.528). Gaziantep has the second-highest mean (42.312). These are summaries of the derived indicator and not measurements of wildfire frequency, burned area or ecological fire danger.

### 3. Extreme thresholds

The province-specific thresholds show substantial spatial variation.

| Province | P90 | P95 | P99 | Maximum |
|---|---:|---:|---:|---:|
| Adıyaman | 53.451 | 60.102 | 75.740 | 123.001 |
| Batman | 55.332 | 59.051 | 64.805 | 86.420 |
| Diyarbakır | 59.385 | 63.559 | 70.635 | 91.731 |
| Gaziantep | 60.179 | 65.903 | 76.478 | 112.377 |
| Kilis | 45.204 | 50.386 | 59.461 | 83.707 |
| Mardin | 58.686 | 62.804 | 69.753 | 87.864 |
| Siirt | 55.252 | 58.745 | 64.306 | 76.492 |
| Şırnak | 61.528 | 65.125 | 70.380 | 86.225 |
| Şanlıurfa | 67.878 | 73.940 | 86.338 | 116.413 |

Şanlıurfa records the highest P90, P95 and P99 thresholds in the committed table. Kilis records the lowest P90, P95 and P99 thresholds. The largest maximum indicator value is reported for Adıyaman (123.001), followed by Şanlıurfa (116.413) and Gaziantep (112.377). Because thresholds are calculated separately by province, they describe within-province upper-tail behaviour and should not be treated as a common absolute danger classification across all provinces.

### 4. Event frequency, intensity and duration

The event summary reports the following P90 characteristics:

| Province | P90 events | Events per year | Mean duration (days) | Maximum duration (days) |
|---|---:|---:|---:|---:|
| Adıyaman | 557 | 12.38 | 2.95 | 24 |
| Batman | 538 | 11.96 | 3.06 | 27 |
| Diyarbakır | 609 | 13.53 | 2.70 | 21 |
| Gaziantep | 477 | 10.60 | 3.45 | 22 |
| Kilis | 410 | 9.11 | 4.01 | 28 |
| Mardin | 548 | 12.18 | 3.00 | 35 |
| Siirt | 466 | 10.36 | 3.53 | 41 |
| Şırnak | 401 | 8.91 | 4.10 | 39 |
| Şanlıurfa | 586 | 13.02 | 2.81 | 23 |

Diyarbakır has the largest number of P90 events (609) and the highest reported annual event rate (13.53). Şırnak has the longest mean P90 event duration (4.10 days), while Siirt has the longest individual P90 event duration (41 days). The distinction between event frequency and event persistence is important: a province may experience fewer events but have longer threshold-exceedance episodes.

The event table also reports 4,592 P90 events in total across the nine provinces (sum of the provincial counts). This is the sum of province-specific event records, not a count of unique regional events.


### 4A. Threshold-specific event structure and annual concentration

The event-duration output allows the P90 results to be examined alongside more restrictive P95 and P99 thresholds. Across the nine provinces, the event table records **3,267 P95 episodes** and **987 P99 episodes**, summing the province-level event counts. These totals are distinct from the daily exceedance-day counts reported in the annual-frequency file.

At P95, Diyarbakır records the largest number of episodes (423; 9.40 per year), closely followed by Batman (421; 9.36 per year). Kilis records the fewest P95 episodes (259; 5.76 per year). Mean P95 duration is longest in Kilis (3.17 days), while Şırnak has the longest single P95 episode (22 days). At P99, Batman has the largest episode count (125; 2.78 per year), whereas Kilis has the smallest (84; 1.87 per year). Mean P99 duration ranges from 1.32 days in Batman to 1.96 days in Kilis. The longest single P99 episode is reported for Şırnak (9 days).

Mean exceedance intensity also differs among provinces and thresholds. For P90 episodes, the largest mean exceedance above the threshold is reported for Adıyaman (7.69 indicator units), followed by Şanlıurfa (6.23) and Gaziantep (5.33). At P95, Adıyaman again has the largest mean exceedance (8.00), while at P99 it has the largest mean exceedance (7.61). These values describe the mean amount by which the indicator exceeds the relevant province-specific threshold; they are not physical fire-intensity measurements.

The annual-frequency file contains daily exceedance-day counts, rather than event counts. Summed across all nine provinces and all 45 years, it records 14,796 P90 exceedance days, 7,398 P95 exceedance days and 1,485 P99 exceedance days. The largest annual P90 and P95 counts occur in Şırnak in 2017 (75 and 52 days, respectively). The largest annual P99 count occurs in Kilis in 1985 (19 days). These isolated high-count years demonstrate substantial interannual variability, but do not by themselves establish a long-term trend.


### 5. Seasonal distribution

The seasonal output indicates that the largest P90, P95 and P99 rates occur in June–August (JJA) for every province. The reported JJA P90 rate ranges from 31.594 in Kilis to 35.942 in Şanlıurfa. The corresponding P95 rates range from 15.628 in Kilis to 18.527 in Gaziantep, while P99 rates range from 2.899 in Kilis to 3.865 in Gaziantep.

The output reports zero DJF rates for all provinces at all three thresholds. These seasonal rates are interpreted according to the definitions and denominators used in the repository's seasonal summary table; they should not be interpreted as percentages of annual days unless that denominator is explicitly confirmed.

### 5A. Trend and change-point evidence

The trend-analysis outputs provide an important qualification to the spatial and event-based findings above. The annual Mann–Kendall assessment does not identify a statistically significant monotonic trend in the annual FWI-indicator series for any of the nine provinces at the 0.05 significance level. This result means that a consistent year-on-year monotonic increase or decrease was not detected in the annual series; it does not demonstrate that the series is temporally invariant or that seasonal behaviour is unchanged.

In contrast, the Seasonal Mann–Kendall results identify statistically significant seasonal trend signals for two provinces:

| Province | Seasonal Mann–Kendall p-value | Interpretation at α = 0.05 |
|---|---:|---|
| Diyarbakır | 0.0119 | Statistically significant seasonal trend signal |
| Mardin | 0.0160 | Statistically significant seasonal trend signal |

These seasonal results indicate that trend behaviour can depend on temporal aggregation. The absence of a significant annual monotonic trend is therefore not inconsistent with the detection of a seasonal trend signal. The direction and magnitude of each seasonal trend should be reported from the corresponding Sen-slope estimates and seasonal test output; p-values alone do not establish whether the indicator increased or decreased.

The Pettitt change-point results do not identify a statistically significant single change point at α = 0.05 in the nine provincial annual series. For example, the reported Diyarbakır Pettitt p-value is 0.7193. Accordingly, the available outputs do not support a claim of a statistically confirmed abrupt annual regime shift. Change-point algorithms such as PELT may still identify candidate segment boundaries, but these should be distinguished from statistically significant and independently validated breakpoints.

Taken together, the trend and change-point outputs suggest that the most defensible interpretation is spatial and seasonal heterogeneity rather than a uniform annual increase across the entire study region. This distinction is central to the study: changes in seasonal behaviour, event frequency, event duration and compound-condition occurrence can be relevant even when an annual monotonic trend is not statistically significant.

### 6. Extreme Value Theory: GEV and GPD/POT

The GEV parameter table contains 45 annual maxima per province. The largest reported annual maximum is 123.001 for Adıyaman, followed by 116.413 for Şanlıurfa and 112.377 for Gaziantep. The smallest is 76.492 for Siirt.

The GPD/POT summary reports a province-specific threshold ranging from 50.386 in Kilis to 73.940 in Şanlıurfa. The table records 822 exceedances and an annual exceedance rate of 18.267 for each province. Because this same exceedance count and rate are repeated across provinces, the POT event definition, data extraction and calculation should be checked before these values are interpreted as province-specific exceedance rates.

The stationary versus non-stationary comparison selects a non-stationary model at the nominal 0.05 level for four provinces:

| Province | LRT p-value | Selected specification |
|---|---:|---|
| Diyarbakır | 0.0393 | Non-stationary |
| Gaziantep | 0.0454 | Non-stationary |
| Kilis | 0.0284 | Non-stationary |
| Mardin | 0.0108 | Non-stationary |
| Adıyaman | 0.7629 | Stationary |
| Batman | 0.3441 | Stationary |
| Siirt | 0.2885 | Stationary |
| Şırnak | 0.2439 | Stationary |
| Şanlıurfa | 0.6991 | Stationary |

These are nominal p-values; the table does not provide a multiple-testing correction for the nine likelihood-ratio tests. Therefore, the four non-stationary selections should be treated as model-comparison signals requiring diagnostic review, rather than definitive evidence of temporal non-stationarity.

The return-level table provides GEV, GPD/POT and non-stationary 2025 estimates for 2-, 5-, 10-, 20-, 50- and 100-year return periods. For the 100-year GEV return level, the reported values range from 78.837 in Siirt to 122.890 in Adıyaman. Such long return periods extrapolate beyond the 45-year annual-maxima record and should be presented with substantial caution, especially in the absence of confidence intervals and sensitivity diagnostics.

### 7. Persistence and temporal dependence

The annual persistence summary reports lag-1 autocorrelation values from 0.049 in Diyarbakır to 0.340 in Şanlıurfa. The largest lag-1 values are Şanlıurfa (0.340), Siirt (0.256), Gaziantep (0.249) and Adıyaman (0.238). The smallest are Diyarbakır (0.049) and Mardin (0.062).

The P80 positive-run summary reports a maximum positive run of two years for every province. Mean positive-run lengths range from 1.125 to 1.286 years. The Ferro–Segers extremal-index column is 1.000 for all provinces, whereas the five-year block estimates range from approximately 0.287 to 0.402. The difference between these estimators should be examined in relation to the event definition, sample size and clustering procedure; the two columns should not be treated as interchangeable estimates.


### 7A. Persistence diagnostics and distributional validation

The annual lag-1 autocorrelation estimates are positive in all nine provinces, but their magnitudes are modest and spatially variable. Şanlıurfa has the largest lag-1 ACF (0.340), followed by Siirt (0.256) and Gaziantep (0.249); Diyarbakır (0.049) and Mardin (0.062) have the smallest values. The corresponding lag-1 PACF values are effectively the same as the ACF values in the committed summary. These coefficients indicate limited year-to-year persistence in the annual indicator series rather than strong multi-year memory.

The P80 run summary identifies seven to eight positive runs per province, with mean positive-run duration between 1.125 and 1.286 years and a maximum run of two years in every province. The five-year block extremal-index estimates range from 0.287 (Batman and Siirt) to 0.402 (Adıyaman, Gaziantep, Mardin and Şanlıurfa). By contrast, the Ferro–Segers estimates equal 1.000 for every province. This estimator disagreement is material: it indicates that conclusions about clustering of extremes depend on the estimator and event definition. Accordingly, the block estimates should be treated as sensitivity diagnostics, not as definitive evidence of a single regional clustering structure.

The distributional goodness-of-fit output selects Gamma distributions for Adıyaman, Gaziantep, Kilis, Siirt and Şanlıurfa, and Log-Normal distributions for Batman, Diyarbakır, Mardin and Şırnak, according to the reported AIC-based selection. The KS p-values for both candidate distributions exceed 0.30 in all provinces. The FDR-adjusted KS values are also non-significant (0.9895 for the Log-Normal tests). Residual Shapiro–Wilk p-values range from 0.1178 to 0.7766, and none is significant after FDR correction. These diagnostics do not provide evidence to reject the tested distributions or residual-normality assumptions at the 0.05 level; however, non-significance should not be interpreted as proof that a model is correct, particularly with only 45 annual observations per province.


### 8. Compound hot–dry and hot–dry–windy conditions

The compound-event summary is based on 45 annual observations per province.

| Province | Hot–dry years | Hot–dry (%) | Hot–dry–windy years | Hot–dry–windy (%) |
|---|---:|---:|---:|---:|
| Adıyaman | 7 | 15.56 | 3 | 6.67 |
| Batman | 6 | 13.33 | 1 | 2.22 |
| Diyarbakır | 7 | 15.56 | 2 | 4.44 |
| Gaziantep | 6 | 13.33 | 2 | 4.44 |
| Kilis | 4 | 8.89 | 2 | 4.44 |
| Mardin | 6 | 13.33 | 2 | 4.44 |
| Siirt | 6 | 13.33 | 2 | 4.44 |
| Şırnak | 6 | 13.33 | 2 | 4.44 |
| Şanlıurfa | 6 | 13.33 | 1 | 2.22 |

Adıyaman and Diyarbakır have the highest empirical hot–dry proportion (15.56%). Adıyaman has the highest empirical hot–dry–windy proportion (6.67%). Kilis has the lowest hot–dry proportion (8.89%). The Gaussian copula is listed as the preferred copula for all nine provinces in the committed summary. This selection should be interpreted alongside the copula diagnostics and the relatively small annual sample (n = 45).


### 8A. Empirical and copula-based joint-probability curves

The copula output provides empirical joint probabilities alongside fitted Gaussian- and Student-t-copula curves over quantiles from 0.50 to 0.90. At the 0.90 quantile, the empirical joint probability is 0.0222 for most provinces; Batman and Siirt report 0.0444. The fitted Gaussian values at this quantile range from 0.0207 in Şırnak to 0.0338 in Diyarbakır, while the Student-t estimates are very similar (0.0204–0.0337). At the median quantile, empirical joint probabilities range from 0.3111 in Siirt to 0.3556 in Diyarbakır and Mardin.

The close numerical agreement between the two fitted copula families across much of the reported quantile range is consistent with the repository summary selecting the Gaussian copula for all nine provinces. Nevertheless, the empirical probabilities are based on 45 annual observations, so the upper-quantile estimates are supported by very few observations. The fitted curves should therefore be treated as exploratory dependence summaries, not as precise estimates of rare-event probabilities. The copula results concern the co-occurrence structure of the variables used in the model; they do not quantify observed wildfire occurrence.


### 9. PCA and hierarchical clustering

The PCA variance table reports that PC1 explains 61.497% of total variance and PC2 explains 20.666%. Together, the first two components account for **82.163%** of the variance.

Ward hierarchical clustering with three groups produces the following provincial allocation:

- **Cluster 1:** Adıyaman, Gaziantep and Kilis.
- **Cluster 2:** Batman, Diyarbakır, Mardin, Siirt and Şırnak.
- **Cluster 3:** Şanlıurfa.

These groups describe similarity in the multivariate provincial profiles used in the PCA/clustering workflow. They are not validated fire-danger categories or wildfire-risk zones.

The PCA loading matrix provides additional information about the structure of the first two components. PC1 has its largest absolute loadings for the P90 FWI indicator (−0.470), mean FWI indicator (−0.468), FWI standard deviation (−0.454) and mean wind speed (−0.447). This suggests that the first axis primarily separates provinces according to the overall level and variability of the derived fire-weather indicator, together with wind conditions. PC2 is dominated by mean relative humidity (−0.757) and mean precipitation (−0.482), indicating a secondary contrast associated with atmospheric moisture conditions. The sign of a principal component is mathematically arbitrary; interpretation should therefore focus on the relative magnitude and grouping of loadings rather than whether a loading is positive or negative.

### 10. Inter-provincial synchrony: Spearman correlation

The committed Spearman matrix shows positive rank associations between all pairs of provincial annual FWI-indicator series. The strongest coefficients are Siirt–Şırnak (ρ = 0.949), Batman–Siirt (ρ = 0.928), Gaziantep–Kilis (ρ = 0.916), Diyarbakır–Mardin (ρ = 0.903) and Adıyaman–Şanlıurfa (ρ = 0.887). The weakest reported association is Adıyaman–Şırnak (ρ = 0.527), followed by Adıyaman–Siirt (ρ = 0.543).

These coefficients describe the degree to which annual rankings vary together across province pairs. They may indicate shared regional-scale variability, but they do not establish a causal connection, a common physical driver or statistically significant association. The correlation output provided in the repository contains coefficients but does not include the corresponding p-values or confidence intervals; inferential claims should therefore be withheld until those quantities are calculated and reported.

### 11. Pairwise comparisons and a data-validation issue

The repository includes a Dunn post-hoc table with Holm-adjusted p-values following the Kruskal–Wallis analysis. However, the reported approximate z-statistics and adjusted p-values appear internally inconsistent. For example, a z-statistic close to −1.18 would not ordinarily correspond to a two-sided p-value on the order of 10⁻⁸. The pairwise table should therefore not be used to identify specific significant province pairs until the test has been rerun and the z-statistics, raw p-values and Holm-adjusted p-values have been checked against one another. The significant omnibus Kruskal–Wallis results remain a separate result, but they do not resolve this pairwise-output issue.

### 12. Integrated interpretation of the main findings

Taken together, the committed outputs point to several distinct dimensions of fire-conducive meteorological variability across Southeastern Türkiye:

- **Indicator level:** Şanlıurfa has the highest reported mean annual indicator (47.007; 95% bootstrap CI: 45.417–48.537), while Batman has the lowest (32.528; CI: 31.581–33.566). Gaziantep is also relatively high (42.312; CI: 40.915–43.692). These comparisons concern the derived indicator and should not be translated into observed wildfire risk.
- **Upper-tail behaviour:** Şanlıurfa has the highest province-specific P90, P95 and P99 thresholds, whereas Kilis has the lowest. Adıyaman has the largest reported maximum (123.001), demonstrating that the province with the highest mean or percentile threshold does not necessarily have the single largest observed extreme.
- **Event frequency versus persistence:** Diyarbakır has the highest reported P90 event count and annual event rate, but Şırnak has the longest mean P90 event duration and Siirt has the longest individual event. Frequency and duration therefore provide different information and should not be collapsed into one ranking.
- **Seasonality:** JJA dominates the threshold exceedance rates in all nine provinces. This identifies a strong warm-season concentration in the derived meteorological indicator, although the seasonal-rate denominator must be clarified before the rates are described as percentages or probabilities.
- **Compound conditions:** Hot–dry years account for 15.56% of the 45-year record in both Adıyaman and Diyarbakır. Adıyaman has the largest hot–dry–windy proportion (6.67%). These annual frequencies are based on the operational event definitions in the analysis and are not estimates of wildfire occurrence.
- **Regional structure:** The first two PCA axes explain 82.163% of the reported variance, while the Spearman matrix indicates positive co-variation across all province pairs. The clustering output groups provinces into three multivariate profiles, with Şanlıurfa forming a single-province cluster in the selected three-cluster solution. These are statistical groupings, not fire-danger classes.
- **Persistence and extremes:** Lag-1 autocorrelation is highest in Şanlıurfa (0.340), while the EVT outputs identify several province-specific model-comparison signals. The 50- and 100-year return levels, however, are extrapolations from a 45-year record and require uncertainty quantification before substantive interpretation.

The most defensible overall conclusion is that the nine provinces do not exhibit one uniform fire-weather profile. The results distinguish between relatively high average indicator levels, high event frequency, prolonged threshold exceedances, upper-tail extremes and compound-condition frequency. This multidimensional pattern is a useful basis for further climatological investigation, but the current dataset does not support claims about actual wildfire probability, burned area or causal fire drivers.

### 13. Goodness-of-fit and statistical validation

The distribution-comparison table selects the Gamma distribution by AIC for Adıyaman, Gaziantep, Kilis, Siirt and Şanlıurfa, and the Log-Normal distribution for Batman, Diyarbakır, Mardin and Şırnak. The FDR output reports no significant residual Shapiro-test result at the 0.05 level after Benjamini–Hochberg adjustment; the adjusted p-values range from 0.561 to 0.777.

These diagnostics relate to the specific distributions and residual series evaluated in the committed validation output. They do not constitute a complete validation of every model in the project.

## Figure gallery

The following gallery embeds all **61 PNG files** currently present in the repository. Images are linked by their exact repository filenames.

![fd.png](./fd.png)

![fig1_ (1).png](./fig1_%20%281%29.png)

![fig1_acf.png](./fig1_acf.png)

![fig1_annual_fwi_ols.png](./fig1_annual_fwi_ols.png)

![fig1_bootstrap_ci95.png](./fig1_bootstrap_ci95.png)

![fig1_compound_hot_dry.png](./fig1_compound_hot_dry.png)

![fig1_fwi_components_heatmap.png](./fig1_fwi_components_heatmap.png)

![fig1_gev_parameters_9provinces.png](./fig1_gev_parameters_9provinces.png)

![fig1_kruskal_wallis.png](./fig1_kruskal_wallis.png)

![fig1_mean_heatmap.png](./fig1_mean_heatmap.png)

![fig1_pettitt_regimes_9provinces.png](./fig1_pettitt_regimes_9provinces.png)

![fig1_threshold_p90.png](./fig1_threshold_p90.png)

![fig1_thresholds.png](./fig1_thresholds.png)

![fig2_all6_components_annual_trends.png](./fig2_all6_components_annual_trends.png)

![fig2_compound_hot_dry_windy.png](./fig2_compound_hot_dry_windy.png)

![fig2_dunn_posthoc_heatmap.png](./fig2_dunn_posthoc_heatmap.png)

![fig2_goodness_of_fit_aic.png](./fig2_goodness_of_fit_aic.png)

![fig2_median_heatmap.png](./fig2_median_heatmap.png)

![fig2_pacf.png](./fig2_pacf.png)

![fig2_pettitt_shift_magnitude.png](./fig2_pettitt_shift_magnitude.png)

![fig2_pot_gpd_thresholds.png](./fig2_pot_gpd_thresholds.png)

![fig2_sen_vs_ols.png](./fig2_sen_vs_ols.png)

![fig2_threshold_p95.png](./fig2_threshold_p95.png)

![fig3_annual_fwi_9provinces.png](./fig3_annual_fwi_9provinces.png)

![fig3_changepoint_timeline_all_methods.png](./fig3_changepoint_timeline_all_methods.png)

![fig3_gev_return_level_curves.png](./fig3_gev_return_level_curves.png)

![fig3_joint_probability.png](./fig3_joint_probability.png)

![fig3_kolmogorov_smirnov.png](./fig3_kolmogorov_smirnov.png)

![fig3_pvalues_heatmap.png](./fig3_pvalues_heatmap.png)

![fig3_run_theory.png](./fig3_run_theory.png)

![fig3_sd_heatmap.png](./fig3_sd_heatmap.png)

![fig3_spearman_correlation.png](./fig3_spearman_correlation.png)

![fig3_threshold_p99.png](./fig3_threshold_p99.png)

![fig4_anderson_darling.png](./fig4_anderson_darling.png)

![fig4_conditional_probability.png](./fig4_conditional_probability.png)

![fig4_cv_heatmap.png](./fig4_cv_heatmap.png)

![fig4_event_declustering.png](./fig4_event_declustering.png)

![fig4_extreme_event_frequency.png](./fig4_extreme_event_frequency.png)

![fig4_multiple_cpt_counts.png](./fig4_multiple_cpt_counts.png)

![fig4_pca_biplot.png](./fig4_pca_biplot.png)

![fig4_rl50_gev_vs_gpd.png](./fig4_rl50_gev_vs_gpd.png)

![fig4_seasonal_fwi_9provinces.png](./fig4_seasonal_fwi_9provinces.png)

![fig4_tau_vs_sen_pct.png](./fig4_tau_vs_sen_pct.png)

![fig5_extremal_index.png](./fig5_extremal_index.png)

![fig5_extreme_event_intensity.png](./fig5_extreme_event_intensity.png)

![fig5_fwi_intensity_benchmarks.png](./fig5_fwi_intensity_benchmarks.png)

![fig5_gaussian_copula.png](./fig5_gaussian_copula.png)

![fig5_hierarchical_clustering.png](./fig5_hierarchical_clustering.png)

![fig5_ols_r2.png](./fig5_ols_r2.png)

![fig5_residual_diagnostics.png](./fig5_residual_diagnostics.png)

![fig5_skewness_heatmap.png](./fig5_skewness_heatmap.png)

![fig5_stat_vs_nonstat_rl100.png](./fig5_stat_vs_nonstat_rl100.png)

![fig6_delta_aic_model_selection.png](./fig6_delta_aic_model_selection.png)

![fig6_event_duration.png](./fig6_event_duration.png)

![fig6_extreme_event_duration.png](./fig6_extreme_event_duration.png)

![fig6_fdr_correction.png](./fig6_fdr_correction.png)

![fig6_kurtosis_heatmap.png](./fig6_kurtosis_heatmap.png)

![fig6_t_copula.png](./fig6_t_copula.png)

![fig7_minmax_range.png](./fig7_minmax_range.png)

![fig7_seasonal_extremes.png](./fig7_seasonal_extremes.png)

![fig8_descriptive_overview_panel.png](./fig8_descriptive_overview_panel.png)

## Excel workbooks and tabular outputs

The following Excel workbooks are present in the repository:

| Stage | Workbook |
|---|---|
| Stage 1 — Descriptive statistics | [stage1_descriptive_statistics_all7_1981_2025.xlsx](./stage1_descriptive_statistics_all7_1981_2025.xlsx) |
| Stage 2 — FWI components | [stage2_fwi_components_1981_2025.xlsx](./stage2_fwi_components_1981_2025.xlsx) |
| Stage 3 — Extreme events | [stage3_extreme_events_1981_2025.xlsx](./stage3_extreme_events_1981_2025.xlsx) · [stage3_extreme_events_all7_1981_2025.xlsx](./stage3_extreme_events_all7_1981_2025.xlsx) |
| Stage 4 — Trend analysis | [stage4_trend_analysis_1981_2025.xlsx](./stage4_trend_analysis_1981_2025.xlsx) |
| Stage 5 — Change-point analysis | [stage5_changepoint_analysis_1981_2025.xlsx](./stage5_changepoint_analysis_1981_2025.xlsx) |
| Stage 6 — Extreme Value Theory | [stage6_evt_analysis_1981_2025.xlsx](./stage6_evt_analysis_1981_2025.xlsx) |
| Stage 7 — Persistence and dependence | [stage7_persistence_dependence_1981_2025.xlsx](./stage7_persistence_dependence_1981_2025.xlsx) · [Stage7_Persistence_Dependence_ALL6.xlsx](./Stage7_Persistence_Dependence_ALL6.xlsx) |
| Stage 8 — Compound extremes | [Stage8_Compound_Extremes_ALL6.xlsx](./Stage8_Compound_Extremes_ALL6.xlsx) |
| Stage 9 — Inter-provincial comparison | [Stage9_InterProvince_Comparison_ALL5.xlsx](./Stage9_InterProvince_Comparison_ALL5.xlsx) |
| Stage 10 — Statistical validation | [Stage10_Statistical_Validation_ALL6.xlsx](./Stage10_Statistical_Validation_ALL6.xlsx) |


Key CSV result tables are also available directly:

- [Kruskal–Wallis results](./01_Kruskal_Wallis.csv)
- [Dunn post-hoc comparisons with Holm adjustment — requires validation before interpretation](./02_Dunn_PostHoc_Holm.csv)
- [Spearman inter-provincial correlation matrix](./03_Spearman_Cor_Matrix.csv)
- [PCA loadings](./04_PCA_Loadings.csv)
- [PCA scores](./04_PCA_Scores.csv)
- [Bootstrap confidence intervals](./01_Bootstrap_CI95.csv)
- [P90/P95/P99 thresholds](./Thresholds_P90_P95_P99.csv)
- [Annual threshold-exceedance frequency](./Annual_Frequency.csv)
- [Event intensity and duration](./Event_Summary_Intensity_Duration.csv)
- [Seasonal extremes](./Seasonal_Extremes.csv)
- [GEV parameters](./Stage6_GEV_Parameters.csv)
- [GPD/POT summary](./Stage6_GPD_POT_Summary.csv)
- [Return levels](./Stage6_Return_Levels.csv)
- [Stationary/non-stationary EVT comparison](./Stage6_Stat_vs_NonStat_EVT.csv)
- [Persistence summary](./Stage7_Persistence_Summary.csv)
- [Compound-event summary](./00_Stage8_Compound_Summary.csv)
- [PCA variance](./04_PCA_Variance.csv)
- [Hierarchical clusters](./05_Hierarchical_Clusters.csv)
- [Goodness-of-fit diagnostics](./02_GOF_KS_AD_Residuals.csv)
- [FDR correction](./06_FDR_Correction.csv)

## Interpretation and limitations

Several limitations are material to the scientific interpretation of this work:

1. **FWI input compatibility.** The standard Canadian Fire Weather Index System is conventionally calculated using weather observations representative of local noon and 24-hour precipitation. NASA POWER daily aggregates do not automatically meet those input conventions. Unless the timing, initial moisture-code values, unit conversions and validation against suitable station observations are documented, the calculated series should be described as a NASA POWER-derived FWI estimate or proxy, not as an observation-equivalent standard FWI record.
2. **Data and code provenance.** Some R scripts contain fallback logic for locating input files or assigning substitute values when expected columns are unavailable. Before publication, every stage should be rerun from a single documented input dataset, and any fallback, imputation or substitute value must be identified and justified. This is particularly important for the inter-provincial and statistical-validation stages.
3. **Trend interpretation.** The annual summaries contain 45 observations per province. Serial dependence, multiple testing, estimator assumptions and uncertainty should be considered when interpreting trend and change-point outputs. A trend in a derived indicator is not equivalent to a trend in wildfire occurrence. The trend-analysis workbook is linked above, but the corresponding detailed trend-summary CSV is not currently included among the committed CSV outputs; numerical trend claims should not be added until the workbook results are checked and the summary table is made directly inspectable.
4. **Pairwise post-hoc output.** The committed Dunn table contains apparent inconsistencies between its approximate z-statistics and Holm-adjusted p-values. Pairwise significance claims have therefore been withheld pending recalculation and verification.
5. **Extreme-value extrapolation.** Fifty- and 100-year return levels extend beyond the 45-year annual-maxima record. They are model-based extrapolations and require uncertainty intervals, threshold sensitivity analysis and goodness-of-fit checks.
6. **Compound-event definitions.** Joint and conditional probabilities depend on the operational definitions of hot, dry and windy conditions, the annual aggregation and the fitted copula. They represent meteorological co-occurrence, not the probability of a wildfire.
7. **No observed fire or fuel data.** The analysis does not include ignition records, burned area, vegetation/fuel moisture, land cover, topography or human activity. It cannot establish actual wildfire risk, fire impacts or causal drivers.

## Reproducibility

The repository provides ten numbered R analysis stages, Excel workbooks, CSV result tables and PNG figures. For a publication-ready reproducibility package, the full workflow should additionally document the exact NASA POWER request coordinates or grid-cell extraction method, downloaded data files, package versions, FWI initialization and calculation conventions, event-threshold definitions, missing-data handling and the script-to-output mapping for each table and figure.

## Researcher

**This research was conducted and prepared by Ahmet Solmaz.**

## Suggested citation

Solmaz, A. (2026). *Changing Fire Weather Extremes, Persistence and Compound Meteorological Conditions in Southeastern Türkiye (1981–2025).* GitHub repository.

---

**Keywords:** Fire weather; meteorological extremes; NASA POWER; Southeastern Türkiye; extreme value theory; GEV; GPD; peaks over threshold; Mann–Kendall; Sen's slope; Pettitt test; PELT; persistence; run theory; extremal index; compound extremes; copula; principal component analysis; hierarchical clustering.
