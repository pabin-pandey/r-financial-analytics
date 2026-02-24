# Statistical Inference & Hypothesis Testing for Financial Data
# Parametric tests applied to equity earnings and price data:
# t-tests, chi-squared variance test, confidence intervals, OLS regression

library(readxl)

# ── 1. Load Data & Descriptive Statistics ────────────────────────────────────
# Equity earnings & price sample (n = 50)
stocks <- read_excel("stock_data.xlsx")
# Variables: earnings (EPS), price (stock price)

summary(stocks)

cat(sprintf("Earnings — Mean: %.4f | SD: %.4f | Var: %.4f\n",
            mean(stocks$earnings),
            sd(stocks$earnings),
            var(stocks$earnings)))

cat(sprintf("Price    — Mean: %.4f | SD: %.4f | Var: %.4f\n",
            mean(stocks$price),
            sd(stocks$price),
            var(stocks$price)))

# Visual distribution check
par(mfrow = c(1, 2))
hist(stocks$earnings, col = "#3b82f6", border = "white",
     main = "Earnings Distribution", xlab = "EPS ($)")
hist(stocks$price,    col = "#8b5cf6", border = "white",
     main = "Price Distribution",    xlab = "Stock Price ($)")
par(mfrow = c(1, 1))

# ── 2. Two-Tailed t-Test: Mean Earnings ≠ $5 ─────────────────────────────────
# H0: μ_earnings = 5   |   HA: μ_earnings ≠ 5   |   α = 0.05
t.test(stocks$earnings, mu = 5, alternative = "two.sided", conf.level = 0.95)

# Results:
#   t-statistic = 1.04  |  p-value = 0.303 > 0.05
# Conclusion: FAIL TO REJECT H0

# ── 3. Confidence Interval Test: Mean Price ≠ $50 ────────────────────────────
# H0: μ_price = 50   |   HA: μ_price ≠ 50   |   α = 0.05
price_ci <- t.test(stocks$price, mu = 50,
                   alternative = "two.sided", conf.level = 0.95)
price_ci

# Results:
#   95% Confidence Interval: [55.64, 78.95]
#   $50 does NOT fall within [55.64, 78.95]
# Conclusion: REJECT H0 — Mean stock price is significantly different from $50

ci_lo <- price_ci$conf.int[1]
ci_hi <- price_ci$conf.int[2]
cat(sprintf("95%% CI: [%.2f, %.2f] — $50 excluded → reject H0\n", ci_lo, ci_hi))

# ── 4. One-Sided t-Test: Mean Earnings > $4 ──────────────────────────────────
# H0: μ_earnings ≤ 4   |   HA: μ_earnings > 4   |   α = 0.05
t.test(stocks$earnings, mu = 4, alternative = "greater", conf.level = 0.95)

# Results:
#   t-statistic = 2.31  |  p-value = 0.012 < 0.05
# Conclusion: REJECT H0 — Strong evidence that mean earnings exceed $4

# ── 5. Chi-Squared Test: Population Variance of Earnings ─────────────────────
# H0: σ²_earnings = 2.5   |   HA: σ²_earnings ≠ 2.5   |   α = 0.05
n       <- length(stocks$earnings)
s2      <- var(stocks$earnings)
chi2    <- (n - 1) * s2 / 2.5   # Test statistic: χ² = (n−1)s²/σ²₀

# Critical values (two-tailed, df = n−1)
chi2_lo <- qchisq(0.025, df = n - 1)
chi2_hi <- qchisq(0.975, df = n - 1)

cat(sprintf("Chi-squared statistic : %.4f\n", chi2))
cat(sprintf("Critical region       : < %.4f  or  > %.4f\n", chi2_lo, chi2_hi))
cat(sprintf("Reject H0             : %s\n",
            ifelse(chi2 < chi2_lo | chi2 > chi2_hi, "YES", "NO")))

# Conclusion: REJECT H0 — earnings variance significantly differs from 2.5

# ── 6. Simple Linear Regression: Performance Analysis ────────────────────────
# Dataset: daily TV-viewing hours vs quiz scores
study  <- read_excel("study_data.xlsx")

lm_fit <- lm(quiz_score ~ tv_hours, data = study)
summary(lm_fit)

# Results:
#   Intercept = 26.249  (baseline score with 0 TV hours)
#   tv_hours  = −4.302  (each additional hour reduces score by ~4.3 pts)
#   R²        = 0.7443  (74.43% of score variance explained by TV hours)

# Scatter plot with fitted line
plot(study$tv_hours, study$quiz_score,
     main = "TV Viewing Hours vs Academic Performance",
     xlab = "Daily TV Hours", ylab = "Quiz Score",
     pch = 19, col = "#7c3aed", cex = 0.9)
abline(lm_fit, col = "#dc2626", lwd = 2.5)
legend("topright",
       legend = sprintf("y = %.3f - %.3f*x | R² = %.4f",
                        coef(lm_fit)[1], abs(coef(lm_fit)[2]),
                        summary(lm_fit)$r.squared),
       bty = "n", col = "#dc2626", lwd = 2)
