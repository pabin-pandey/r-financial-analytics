# r-financial-analytics

Statistical and econometric analysis of financial data in R. Three self-contained projects covering time series forecasting, asset pricing, and statistical inference — the core toolkit for quantitative research in fixed income, equity, and risk management.

**Live demos:** [prabin-portfolio-4i4v.vercel.app](https://prabin-portfolio-4i4v.vercel.app)

---

## Projects

### 1. AR(1) Time Series Modeling & Commodity Price Forecasting
**File:** [`src/ar1-commodity-forecasting.R`](src/ar1-commodity-forecasting.R)

Applies the Box-Jenkins methodology to 98 months of commodity price data (Jan 2015 – Feb 2023) to produce an 8-month forward forecast with confidence intervals.

| Metric | Value |
|--------|-------|
| AR(1) coefficient φ₁ | 0.6588 |
| Series mean μ | 19.68 |
| Ljung-Box p-value | 0.9668 (white noise ✓) |
| Forecast horizon | 8 months |

**Methods:** ADF unit root test · ACF/PACF identification · conditional MLE · Ljung-Box diagnostic

---

### 2. CAPM Beta Estimation via OLS in R
**File:** [`src/capm-beta-estimation.R`](src/capm-beta-estimation.R)

Estimates systematic risk (beta) of an equity by regressing excess stock returns against S&P 500 excess returns. Quantifies Jensen's alpha as an abnormal return measure.

| Metric | Value |
|--------|-------|
| Jensen's Alpha (α) | 0.005506 |
| Market Beta (β) | 0.6487 (defensive) |
| R-squared | 19.16% |
| Risk classification | Defensive (β < 1) |

**Methods:** OLS market model · heteroskedasticity-robust SE · full regression diagnostics

---

### 3. Statistical Inference & Hypothesis Testing for Financial Data
**File:** [`src/hypothesis-testing-finance.R`](src/hypothesis-testing-finance.R)

Applies parametric statistical tests to equity earnings and price data: t-tests, chi-squared variance tests, confidence intervals, and simple linear regression.

| Metric | Value |
|--------|-------|
| Tests conducted | 5 formal tests |
| OLS R-squared | 74.43% |
| CI coverage | [55.64, 78.95] |
| Significant results | 4 of 5 tests |

**Methods:** Two-tailed and one-sided t-tests · chi-squared variance test · 95% confidence intervals · OLS regression

---

## Stack

R · `forecast` · `urca` · `readxl` · `lmtest` · `ggplot2` · base stats

---

## How to Run

```r
# Install required packages
install.packages(c("readxl", "urca", "forecast", "lmtest", "ggplot2"))

# Run any script
source("src/ar1-commodity-forecasting.R")
source("src/capm-beta-estimation.R")
source("src/hypothesis-testing-finance.R")
```

Data inputs are Excel files (`.xlsx`). Each script includes `read_excel()` calls at the top — update file paths as needed.
