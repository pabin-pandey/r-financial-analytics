# AR(1) Time Series Modeling & Commodity Price Forecasting
# Box-Jenkins methodology applied to 98 months of commodity price data (Jan 2015 – Feb 2023)
# Produces 8-month forward forecast with 80% and 95% confidence intervals

library(readxl)
library(urca)
library(forecast)

# ── 1. Load Data ─────────────────────────────────────────────────────────────
mydata  <- read_excel("commodity_prices.xlsx", skip = 2)

# Convert to time series object (monthly frequency)
pricets <- ts(mydata$z, frequency = 12, start = c(2015, 1))

# Initial visual inspection
plot(pricets,
     main = "Monthly Commodity Price Series (2015–2023)",
     ylab = "Price", xlab = "Year",
     col  = "#2563eb", lwd = 1.5)

# ── 2. Stationarity Testing (ADF) ────────────────────────────────────────────
# Informal: ACF inspection
acf(mydata$z, lag.max = 10,
    main = "ACF — Commodity Price Series")
# ACF decays gradually (not all ≈ 1) → suggests stationarity

# Formal: ADF Unit Root Test
# H0: unit-root (non-stationary)   HA: stationary
urtest <- ur.df(pricets, type = "drift", lag = 10, selectlags = "BIC")
summary(urtest)

# BIC selects 1 lag
# τ (t-stat) = −3.804   |  5% critical value = −2.89
# −3.804 < −2.89  →  REJECT H0  →  Series is STATIONARY

# ── 3. Model Identification via ACF & PACF ───────────────────────────────────
par(mfrow = c(1, 2))
acf(mydata$z,  lag.max = 10, main = "ACF")
pacf(mydata$z, lag.max = 10, main = "PACF")
par(mfrow = c(1, 1))

# Interpretation:
#   ACF  → gradual exponential decay  (MA order = 0)
#   PACF → sharp cutoff after lag 1   (AR order = 1)
#   → Identified model: AR(1)

# ── 4. Fit AR(1) Model & Extract Coefficients ────────────────────────────────
AR1price <- arima(pricets, order = c(1, 0, 0))
AR1price

# Coefficients reported by R:
#   ar1       =  0.6588   (φ₁ — autoregressive parameter)
#   intercept = 19.6842   (R reports μ, NOT φ₀)

# Recover true intercept: φ₀ = μ × (1 − φ₁)
coeff         <- coefficients(AR1price)
trueintercept <- coeff["intercept"] * (1 - coeff["ar1"])
cat("True AR intercept φ₀ =", round(trueintercept, 6), "\n")
# φ₀ = 6.716494

# Full model: z_t = 6.7165 + 0.6588 × z_{t−1} + u_t

# ── 5. Diagnostic Testing (Residuals & Ljung-Box) ────────────────────────────
ut <- AR1price$residuals

# Method A: ACF of residuals — should be near zero for all lags > 0
acf(ut, lag.max = 10, main = "ACF of Residuals — AR(1) Model")

# Method B: Ljung-Box portmanteau test
# H0: residuals are white noise (no autocorrelation)
Box.test(ut, lag = 10, type = "Ljung-Box")

# Result: X² = 3.5142, df = 10, p-value = 0.9668
# p = 0.9668 >> 0.05  →  FAIL TO REJECT H0
# Residuals are white noise  →  Model is adequate

# ── 6. 8-Month Forecast with Confidence Intervals ───────────────────────────
# Point Forecast (Mar–Oct 2023)
pointfore <- predict(AR1price, n.ahead = 8)
cat("Point forecasts:\n")
print(round(pointfore$pred, 5))
# Mar-2023: 20.199  Apr-2023: 20.024 ... Oct-2023: 19.712

# Manual verification (1-step and 2-step)
y_T <- mydata$z[length(mydata$z)]          # Last observed value
h1  <- trueintercept + coeff["ar1"] * y_T  # ŷ(1)
h2  <- trueintercept + coeff["ar1"] * h1   # ŷ(2)
cat(sprintf("Manual h=1: %.5f | h=2: %.5f\n", h1, h2))

# Interval Forecast (80% & 95% bands)
intervalfore <- forecast(AR1price, h = 8)
print(intervalfore)

plot(intervalfore,
     main = "8-Month Commodity Price Forecast (Mar–Oct 2023)",
     ylab = "Price (USD)", xlab = "Year",
     fcol = "#2563eb", flcol = "#93c5fd")
