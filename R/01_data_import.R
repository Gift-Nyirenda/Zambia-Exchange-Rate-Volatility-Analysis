# ============================================================
# PROJECT: Zambia Exchange Rate Volatility Analysis
# SCRIPT: 01_data_import.R
# PURPOSE: Import and inspect historical USD/ZMW data
# ============================================================

# 1. Load required libraries
library(tidyverse)
library(here)
library(lubridate)
library(readxl)

# 2. Import exchange rate dataset
exchange_rate <- read_excel(
  here("data", "raw", "DAILY_RATES_3.xlsx")
)

# 3. Inspect the first observations
head(exchange_rate)

# 4. Examine dataset structure
str(exchange_rate)

# 5. Generate summary statistics
summary(exchange_rate)

# 6. Check dataset dimensions
dim(exchange_rate)

# 7. Check column names
names(exchange_rate)
# 8. Check for missing values
colSums(is.na(exchange_rate))

# 9. Check for duplicate rows
sum(duplicated(exchange_rate))

# 10. Check the number of unique values
sapply(exchange_rate, n_distinct)
# 11. Display the first 10 observations
head(exchange_rate, 10)

# 12. Display the column names
names(exchange_rate)

# 13. Inspect the data types
str(exchange_rate)
# 14. Display all column names
names(exchange_rate)

# 15. Display the first 15 observations
print(head(exchange_rate, 15), width = Inf)
# ============================================================
# 16. INITIAL DATA QUALITY INVESTIGATION
# ============================================================

# Select the original exchange-rate columns
exchange_raw <- exchange_rate[, 1:6]

# Examine the observation period
range(exchange_raw$DATE, na.rm = TRUE)

# Count unique observation dates
n_distinct(exchange_raw$DATE)

# Count observations per date
table(table(exchange_raw$DATE))

# Examine exchange-rate summary statistics
summary(exchange_raw$`MID RATE`)

# Examine the final 10 observations
tail(exchange_raw, 10)
# 17. Determine the full observation period
print(range(exchange_raw$DATE, na.rm = TRUE))
# 18. Count unique observation dates
n_distinct(exchange_raw$DATE)
n_distinct(exchange_raw$DATE)
# ============================================================
# 19. EXAMINE DAILY OBSERVATION TIMES
# ============================================================

table(format(exchange_raw$TIME, "%H:%M:%S"))
# ============================================================
# 20. CONSTRUCT DAILY EXCHANGE RATE DATASET
# ============================================================

daily_exchange <- exchange_raw %>%
  filter(format(TIME, "%H:%M:%S") == "15:30:00") %>%
  select(DATE, `MID RATE`) %>%
  arrange(DATE)

# Inspect the daily dataset
head(daily_exchange)

# Check dimensions
dim(daily_exchange)

# Check for duplicate dates
sum(duplicated(daily_exchange$DATE))
# ============================================================
# 20. CONSTRUCT AND ADJUST DAILY EXCHANGE RATE DATA
# ============================================================

daily_exchange <- exchange_raw %>%
  mutate(DATE = as.Date(DATE)) %>%
  filter(format(TIME, "%H:%M:%S") == "15:30:00") %>%
  arrange(DATE) %>%
  transmute(
    DATE,
    MID_RATE_RAW = `MID RATE`,
    MID_RATE_ZMW = if_else(
      DATE < as.Date("2013-01-01"),
      `MID RATE` / 1000,
      `MID RATE`
    )
  )

# Inspect the corrected daily dataset
head(daily_exchange)

# Check the number of observations
dim(daily_exchange)

# Check for duplicate dates
sum(duplicated(daily_exchange$DATE))
# ============================================================
# 21. DAILY DATA QUALITY CHECKS
# ============================================================

# Dataset dimensions
dim(daily_exchange)

# Missing values
colSums(is.na(daily_exchange))

# Duplicate dates
sum(duplicated(daily_exchange$DATE))

# Check for zero or negative exchange rates
sum(daily_exchange$MID_RATE_ZMW <= 0, na.rm = TRUE)

# Summary statistics of corrected exchange rates
summary(daily_exchange$MID_RATE_ZMW)

# Confirm observation period
range(daily_exchange$DATE)
# ============================================================
# 22. DEFINE POST-REDENOMINATION RESEARCH SAMPLE
# ============================================================

analysis_data <- daily_exchange %>%
  filter(DATE >= as.Date("2013-01-01"))

# Check research sample
dim(analysis_data)

# Confirm research period
range(analysis_data$DATE)

# Inspect first observations
head(analysis_data)

# ============================================================
# 23. CALCULATE DAILY LOGARITHMIC RETURNS
# ============================================================

exchange_returns <- analysis_data %>%
  arrange(DATE) %>%
  mutate(
    LOG_RETURN = 100 * log(
      MID_RATE_ZMW / lag(MID_RATE_ZMW)
    )
  ) %>%
  filter(!is.na(LOG_RETURN))

# Inspect first observations
head(exchange_returns)

# Summary statistics
summary(exchange_returns$LOG_RETURN)

# Number of valid returns
nrow(exchange_returns)

# Check missing returns
sum(is.na(exchange_returns$LOG_RETURN))

# ============================================================
# 24. VISUALISE DAILY EXCHANGE RATE RETURNS
# ============================================================

ggplot(exchange_returns, aes(x = DATE, y = LOG_RETURN)) +
  geom_line() +
  labs(
    title = "Daily USD/ZMW Exchange Rate Returns",
    subtitle = "Post-redenomination period: January 2013 to March 2023",
    x = "Date",
    y = "Logarithmic Return (%)"
  ) +
  theme_minimal()

# ============================================================
# 25. DESCRIPTIVE STATISTICS OF EXCHANGE RATE RETURNS
# ============================================================

# Standard deviation
sd(exchange_returns$LOG_RETURN)

# Variance
var(exchange_returns$LOG_RETURN)

# Skewness
library(moments)
skewness(exchange_returns$LOG_RETURN)

# Kurtosis
kurtosis(exchange_returns$LOG_RETURN)
# ============================================================
# 26. STATIONARITY TESTS
# ============================================================

# Augmented Dickey-Fuller (ADF) test
adf.test(exchange_returns$LOG_RETURN)

# KPSS test
kpss.test(exchange_returns$LOG_RETURN)
# ============================================================
# 27. TEST FOR ARCH EFFECTS
# ============================================================

# ARCH-LM test with 12 lags
ArchTest(exchange_returns$LOG_RETURN, lags = 12)
# ============================================================
# 28. PREPARE DATA FOR GARCH MODELLING
# ============================================================

# Extract daily logarithmic returns
garch_returns <- exchange_returns$LOG_RETURN

# Check number of observations
length(garch_returns)

# Check missing values
sum(is.na(garch_returns))

# Check infinite values
sum(is.infinite(garch_returns))

# Summary statistics
summary(garch_returns)
# ============================================================
# 29. ESTIMATE GARCH(1,1) MODEL
# ============================================================

# Specify standard GARCH(1,1)
garch_spec <- ugarchspec(
  variance.model = list(
    model = "sGARCH",
    garchOrder = c(1, 1)
  ),
  mean.model = list(
    armaOrder = c(0, 0),
    include.mean = TRUE
  ),
  distribution.model = "norm"
)
# Estimate GARCH(1,1)
garch_fit <- ugarchfit(
  spec = garch_spec,
  data = garch_returns
)

# Display estimation results
show(garch_fit)
# ============================================================
# 30. DIAGNOSTIC ANALYSIS OF GARCH RESIDUALS
# ============================================================

# Extract standardized residuals
garch_std_resid <- residuals(
  garch_fit,
  standardize = TRUE
)

# Plot autocorrelation function
acf(
  garch_std_resid,
  main = "ACF of Standardized GARCH Residuals"
)

# Plot partial autocorrelation function
pacf(
  garch_std_resid,
  main = "PACF of Standardized GARCH Residuals"
)
# ============================================================
# 31. ACF AND PACF ANALYSIS OF DAILY RETURNS
# ============================================================

# ACF of original daily returns
acf(
  garch_returns,
  main = "ACF of Daily USD/ZMW Exchange Rate Returns"
)

# PACF of original daily returns
pacf(
  garch_returns,
  main = "PACF of Daily USD/ZMW Exchange Rate Returns"
)
# ============================================================
# 32. SELECTION OF ARMA MEAN EQUATION
# ============================================================

# 32.1 Specify AR(1)-GARCH(1,1) model

ar1_spec <- ugarchspec(
  variance.model = list(
    model = "sGARCH",
    garchOrder = c(1, 1)
  ),
  mean.model = list(
    armaOrder = c(1, 0),
    include.mean = TRUE
  ),
  distribution.model = "norm"
)

# Estimate AR(1)-GARCH(1,1)
ar1_fit <- ugarchfit(
  spec = ar1_spec,
  data = garch_returns
)

# Display estimation results
show(ar1_fit)
# ============================================================
# 33. COMPARISON OF ARMA-GARCH CANDIDATE MODELS
# ============================================================

model_comparison <- data.frame(
  Model = c(
    "GARCH(1,1)",
    "AR(1)-GARCH(1,1)",
    "AR(2)-GARCH(1,1)"
  ),
  AIC = c(
    infocriteria(garch_fit)[1],
    infocriteria(ar1_fit)[1],
    infocriteria(ar2_fit)[1]
  ),
  BIC = c(
    infocriteria(garch_fit)[2],
    infocriteria(ar1_fit)[2],
    infocriteria(ar2_fit)[2]
  )
)

print(model_comparison)
# ============================================================
# 34. ARMA(1,1)-GARCH(1,1) SPECIFICATION
# ============================================================

arma11_spec <- ugarchspec(
  variance.model = list(
    model = "sGARCH",
    garchOrder = c(1, 1)
  ),
  mean.model = list(
    armaOrder = c(1, 1),
    include.mean = TRUE
  ),
  distribution.model = "norm"
)
exists("arma11_spec")
# ============================================================
# 35. AR(1)-GARCH(1,1) WITH STUDENT'S t-DISTRIBUTION
# ============================================================

ar1_t_spec <- ugarchspec(
  variance.model = list(
    model = "sGARCH",
    garchOrder = c(1, 1)
  ),
  mean.model = list(
    armaOrder = c(1, 0),
    include.mean = TRUE
  ),
  distribution.model = "std"
)
exists("ar1_t_spec")
# ============================================================
# 36. AR(2)-GARCH(1,1) WITH STUDENT'S t-DISTRIBUTION
# ============================================================

ar2_t_spec <- ugarchspec(
  variance.model = list(
    model = "sGARCH",
    garchOrder = c(1, 1)
  ),
  mean.model = list(
    armaOrder = c(2, 0),
    include.mean = TRUE
  ),
  distribution.model = "std"
)
# ============================================================
# 37. DIAGNOSTICS OF AR(2)-GARCH-t RESIDUALS
# ============================================================

ar2_t_resid <- residuals(
  ar2_t_fit,
  standardize = TRUE
)

# ACF of standardized residuals
acf(
  ar2_t_resid,
  main = "ACF of Standardized Residuals: AR(2)-GARCH-t"
)

# PACF of standardized residuals
pacf(
  ar2_t_resid,
  main = "PACF of Standardized Residuals: AR(2)-GARCH-t"
)

