# Zambia Exchange Rate Volatility Analysis

### A Time-Series Econometric Investigation of the Zambian Kwacha

## 1. Project Overview

This project investigates the behaviour and volatility of the Zambian Kwacha against the United States Dollar (USD/ZMW) using time-series econometric techniques in R.

The study examines historical exchange-rate movements, evaluates the statistical properties of daily exchange-rate returns, investigates volatility clustering and applies Generalised Autoregressive Conditional Heteroskedasticity (GARCH) models to understand and model exchange-rate volatility.

The broader objective is to identify an appropriate econometric model for describing the conditional volatility of the Zambian Kwacha and to develop a foundation for exchange-rate volatility forecasting.

## 2. Research Objectives

The project aims to:

- Examine the historical behaviour of the USD/ZMW exchange rate.
- Construct and analyse daily logarithmic exchange-rate returns.
- Investigate the stationarity properties of the return series.
- Test for the presence of ARCH effects and volatility clustering.
- Estimate and evaluate alternative GARCH-family models.
- Identify an appropriate model for capturing exchange-rate volatility.
- Develop conditional volatility forecasts and assess model performance.

## 3. Dataset Description

The analysis uses historical USD/ZMW exchange-rate observations covering:

**22 September 2011 – 24 March 2023.**

The original Excel dataset contains three daily observations recorded at 09:30, 12:30 and 15:30. To construct a consistent daily time series, the 15:30 observation is used as the daily reference rate.

The dataset includes buying rates, middle rates, selling rates and associated volatility information.

### Data preparation

The analysis involves:

- Importing the original Excel workbook into R.
- Inspecting missing observations, duplicate dates and invalid exchange rates.
- Extracting the 15:30 daily observations.
- Adjusting historical observations for the January 2013 Kwacha redenomination.
- Restricting the principal analytical sample to the post-redenomination period.
- Computing daily logarithmic returns.

The main analytical sample covers **2 January 2013 – 24 March 2023**, consisting of 2,533 daily exchange-rate observations and 2,532 daily logarithmic returns.

The original Excel dataset is not included in this public repository. It should be placed in `data/raw/` before reproducing the data-import procedure.

## 4. Statistical Methodology

The project applies several time-series and econometric techniques.

### Descriptive statistics

Descriptive measures include:

- Mean and median
- Standard deviation and variance
- Skewness
- Kurtosis

### Stationarity testing

The Augmented Dickey-Fuller (ADF) and Kwiatkowski-Phillips-Schmidt-Shin (KPSS) tests are used to investigate the stationarity properties of the daily return series.

### ARCH effects

The ARCH-LM test is applied to determine whether conditional heteroskedasticity is present in the exchange-rate returns.

### GARCH modelling

The modelling framework includes:

- Standard GARCH models
- Alternative autoregressive mean specifications
- Student-t innovation distributions
- Exponential GARCH (EGARCH)
- Glosten-Jagannathan-Runkle GARCH (GJR-GARCH)

Model evaluation considers information criteria, residual diagnostics, parameter stability and remaining ARCH effects.

## 5. Preliminary Findings

The initial statistical analysis produced the following results:

| Statistic | Result |
|---|---:|
| Number of daily returns | 2,532 |
| Mean return (%) | 0.05502 |
| Standard deviation (%) | 0.89629 |
| Variance | 0.80333 |
| Skewness | -0.03245 |
| Kurtosis | 46.04193 |

The return series exhibits substantial excess kurtosis, indicating heavy tails and the presence of unusually large exchange-rate movements.

The ADF and KPSS tests provide evidence consistent with stationarity of the daily return series.

The ARCH-LM test also provides strong evidence of conditional heteroskedasticity, supporting the use of GARCH-family models.

An initial standard GARCH(1,1) model was estimated. Its diagnostic results indicated remaining serial dependence, residual ARCH effects and departures from normality. Consequently, further model specifications and diagnostic evaluations are necessary before selecting a final model.

**Model selection and volatility forecasting are ongoing.**

## 6. Software and Tools

The project uses:

- R
- RStudio
- Quarto
- Git and GitHub

Key R packages include:

- `tidyverse`
- `readxl`
- `here`
- `lubridate`
- `rugarch`
- `tseries`
- `FinTS`
- `moments`

The `renv.lock` file records the project's R package environment to support reproducibility.

## 7. Project Structure

```text
Zambia-Exchange-Rate-Volatility-Analysis/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── R/
│   └── 01_data_import.R
│
├── notebooks/
│   ├── 01_introduction.qmd
│   └── 01_introduction.html
│
├── outputs/
│   ├── figures/
│   └── tables/
│
├── reports/
│
├── renv.lock
├── .gitignore
└── Zambia Exchange Rate Volatility Analysis.Rproj
```

Some folders may remain empty until the corresponding analysis outputs are generated.

## 8. Reproducibility

To reproduce the analysis:

1. Clone this repository.
2. Open the `.Rproj` file in RStudio.
3. Place the original Excel dataset in `data/raw/`.
4. Restore the project environment using `renv::restore()`.
5. Run the relevant R scripts in sequence.

The original dataset is excluded from the repository and must be obtained separately.

## 9. Project Status

**Current stage:** Econometric modelling and diagnostic evaluation.

Completed work includes data preparation, descriptive analysis, stationarity testing, ARCH-effect testing, initial GARCH estimation and preliminary residual analysis.

Further work includes model refinement, comparison of alternative volatility specifications, diagnostic validation, volatility forecasting and final research reporting.

## 10. Author

**Gift Nyirenda**

Research area: Time-Series Econometrics, Financial Statistics and Exchange-Rate Volatility Analysis.

GitHub: [Gift-Nyirenda](https://github.com/Gift-Nyirenda)

---

*This project is an ongoing independent statistical and econometric research project. Findings and model specifications will be updated as the analysis progresses.*