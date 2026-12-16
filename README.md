
# Changing Fire Weather Extremes, Persistence and Compound Meteorological Conditions in Southeastern Türkiye (1981–2025)

**Prepared by: Ahmet Solmaz**

## 1. Research Overview

This research investigates long-term changes in fire-conducive meteorological conditions across Southeastern Türkiye during the period 1981–2025.

The study focuses on the temporal variability, frequency, intensity, persistence, and statistical characteristics of meteorological conditions associated with elevated fire weather potential.

Rather than examining observed wildfire occurrence or burned area, the research evaluates atmospheric conditions that may favor fire development and spread.

The study integrates the Canadian Fire Weather Index (FWI) framework with extreme value theory, non-parametric trend analysis, change-point detection, persistence analysis, and multivariate dependence modelling.

The primary objective is to identify whether fire-conducive meteorological conditions have become more frequent, intense, persistent, or statistically different over time.

## 2. Study Area

The research covers nine provinces in Southeastern Türkiye:

- Adıyaman
- Batman
- Diyarbakır
- Gaziantep
- Kilis
- Mardin
- Siirt
- Şırnak
- Şanlıurfa

The regional approach enables a comparative assessment of fire weather characteristics across different climatic conditions within southeastern Türkiye.

## 3. Study Period and Data Source

The study covers the period **1981–2025**, using daily meteorological data obtained from the NASA POWER database.

**Data source:** NASA Prediction of Worldwide Energy Resources (POWER)

https://power.larc.nasa.gov/

### Meteorological Variables

| Variable | NASA POWER Parameter | Unit |
|---|---|---|
| Maximum Air Temperature | T2M_MAX | °C |
| Minimum Air Temperature | T2M_MIN | °C |
| Mean Air Temperature | T2M | °C |
| Relative Humidity | RH2M | % |
| Wind Speed at 10 m | WS10M | m/s |
| Corrected Precipitation | PRECTOTCORR | mm/day |
| Downward Shortwave Radiation | ALLSKY_SFC_SW_DWN | MJ/m²/day |

The core meteorological variables are temperature, relative humidity, wind speed, and precipitation. Additional variables are included for supporting atmospheric analyses.

## 4. Research Objectives

The study addresses the following research questions:

1. Have fire-conducive meteorological conditions changed significantly between 1981 and 2025?
2. Are extreme fire weather conditions becoming more frequent or intense?
3. Have the duration and persistence of extreme fire weather events changed?
4. Are there statistically significant temporal breakpoints in fire weather indicators?
5. Do the nine provinces exhibit distinct fire weather characteristics?
6. How do high temperature, low humidity, low precipitation, and strong winds interact?
7. Are the statistical properties of extreme fire weather conditions stationary over time?

## 5. Methodological Framework

### 5.1. Canadian Fire Weather Index (FWI) System

The Canadian Fire Weather Index system will provide the principal framework for assessing meteorological fire weather conditions.

The following components will be investigated:

- Fine Fuel Moisture Code (FFMC)
- Duff Moisture Code (DMC)
- Drought Code (DC)
- Initial Spread Index (ISI)
- Buildup Index (BUI)
- Fire Weather Index (FWI)

These components represent different aspects of fuel moisture, fire spread potential, and overall fire weather conditions.

**Methodological consideration:** The standard FWI system requires daily observations representative of noon conditions, including temperature, relative humidity, wind speed, and 24-hour precipitation. NASA POWER daily aggregates do not necessarily reproduce these observation conditions. Therefore, the suitability of the available data, initialization procedures, and any required approximations will be explicitly evaluated. Results will not be presented as fully observation-equivalent FWI estimates without appropriate validation.

### 5.2. Extreme Fire Weather Analysis

Extreme fire weather conditions will be examined using:

- Percentile-based thresholds (P90, P95, P99)
- Annual frequency of extreme events
- Seasonal distribution of extreme conditions
- Event intensity and duration
- Consecutive extreme-day analysis
- Run Theory

This framework will help identify changes in the frequency, magnitude, and temporal persistence of extreme meteorological conditions.

### 5.3. Trend Analysis

Long-term temporal changes will be evaluated through:

- Mann–Kendall Trend Test
- Sen's Slope Estimator
- Autocorrelation-adjusted trend assessment
- Seasonal trend analysis
- Comparative provincial trend analysis

These methods will be used to determine the direction, magnitude, and statistical significance of observed changes.

### 5.4. Change-Point Detection

Potential structural changes in fire weather indicators will be investigated using:

- Pettitt Test
- PELT (Pruned Exact Linear Time)
- Multiple change-point detection

The objective is to identify possible shifts in the temporal behavior of fire weather conditions.

### 5.5. Extreme Value Theory (EVT)

Extreme value modelling will be applied to investigate the statistical behavior of unusually severe fire weather conditions.

The following approaches will be considered:

- Generalized Extreme Value (GEV) Distribution
- Generalized Pareto Distribution (GPD)
- Peaks Over Threshold (POT)
- Return Level Estimation
- 10-, 20-, and 50-year return periods
- Stationary and non-stationary extreme value models

Model adequacy will be assessed through diagnostic procedures, parameter uncertainty, and goodness-of-fit evaluation.

### 5.6. Persistence and Temporal Dependence

The temporal persistence and clustering of extreme fire weather conditions will be examined using:

- Autocorrelation Function (ACF)
- Partial Autocorrelation Function (PACF)
- Run Theory
- Extremal Index
- Event Declustering
- Extreme event duration analysis

This section will investigate whether extreme fire weather conditions occur independently or form persistent clusters.

### 5.7. Compound Meteorological Extremes

The study will also examine the simultaneous occurrence of meteorological conditions that may favor fire development and spread.

The compound-event framework will include:

- High temperature
- Low relative humidity
- Low precipitation
- Strong wind conditions
- Compound hot-dry-windy events

Copula-based dependence modelling will be considered to quantify relationships between selected meteorological variables and estimate joint probabilities.

## 6. Data Processing and Quality Control

The data-processing workflow will include:

1. Automated retrieval of daily NASA POWER data.
2. Organization of data by province and date.
3. Missing-value identification.
4. Temporal consistency checks.
5. Unit verification.
6. Detection and examination of anomalous values.
7. Construction of a unified regional dataset.
8. Preparation of daily and annual analytical datasets.

All data-processing and statistical analyses will be conducted in R.

## 7. Expected Research Outputs

The research is designed to produce the following scientific outputs:

- Long-term fire weather indicator time series.
- Provincial comparisons of fire weather conditions.
- Annual and seasonal extreme-event frequency analyses.
- Extreme-event duration and persistence statistics.
- Trend and change-point assessment.
- GEV and GPD model diagnostics.
- Return-level estimates.
- Compound meteorological event probabilities.
- Comparative assessment of temporal changes across nine provinces.

## 8. Planned Figures

The following visual outputs are planned:

1. Long-term FWI time series.
2. Annual and seasonal FWI variability.
3. Provincial comparisons of fire weather indicators.
4. Extreme fire weather frequency trends.
5. Extreme-event duration and persistence plots.
6. Mann–Kendall and Sen's slope results.
7. Pettitt and PELT change-point visualizations.
8. GEV and GPD distribution diagnostics.
9. Return-level plots.
10. Copula-based dependence visualizations.
11. Compound hot-dry-windy event frequency plots.

Figures will be added to this repository as the analytical stages are completed.

## 9. Software and Reproducibility

The analytical workflow will be developed using R.

The project emphasizes:

- Reproducible data processing.
- Transparent statistical procedures.
- Explicit documentation of methodological assumptions.
- Model diagnostics and uncertainty assessment.
- Consistent comparisons across the nine provinces.

## 10. Scientific Scope and Limitations

This research focuses on meteorological fire weather conditions rather than observed wildfire behavior.

Fire weather indicators describe atmospheric conditions that may favor fire ignition and spread. They do not independently measure actual wildfire occurrence, burned area, ecological damage, or overall wildfire risk.

Vegetation characteristics, fuel availability, topography, land use, human ignition sources, and observed wildfire records are outside the primary scope of this study.

NASA POWER data are gridded estimates and should not be treated as direct substitutes for local meteorological station observations. The limitations of spatial resolution, temporal aggregation, and data representativeness will be considered throughout the analysis.

## 11. Research Significance

By integrating fire weather climatology, extreme value theory, temporal persistence analysis, and compound-event modelling, this research aims to provide a comprehensive assessment of changing meteorological conditions associated with fire weather across Southeastern Türkiye.

The study contributes to the understanding of regional climate variability and the statistical characteristics of extreme fire-conducive atmospheric conditions.

## 12. Author

**Ahmet Solmaz**

Geography | Climatology | Climate Variability and Change | Environmental Research

Research interests include climate extremes, fire weather climatology, hydroclimatic variability, extreme value statistics, and advanced time-series analysis.

---

**Data Source:** NASA POWER  
**Study Period:** 1981–2025  
**Study Region:** Southeastern Türkiye  
**Software:** R  
**Research Type:** Regional Climatological and Statistical Analysis

