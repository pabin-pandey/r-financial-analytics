# CAPM Beta Estimation & Systematic Risk Analysis via OLS
# Estimates market beta of an equity using the CAPM single-factor market regression
# Quantifies Jensen's alpha as an abnormal return measure

library(readxl)

# ── 1. Load Data & Exploratory Analysis ──────────────────────────────────────
# Monthly excess returns: Stock ABC and S&P 500
capm_data <- read_excel("stock_returns.xlsx")
# Variables:
#   ABC_ExcessReturn   — monthly excess return of stock ABC
#   SP500_ExcessReturn — monthly excess return of S&P 500 (market proxy)

summary(capm_data)

# Scatter plot: Stock vs Market returns
plot(capm_data$SP500_ExcessReturn,
     capm_data$ABC_ExcessReturn,
     main = "CAPM: Stock ABC vs S&P 500 Excess Returns",
     xlab = "Market Excess Return (S&P 500)",
     ylab = "Stock ABC Excess Return",
     pch = 19, col = "#3b82f6", cex = 0.85)
abline(h = 0, v = 0, col = "gray70", lty = 2)

# ── 2. OLS Market Model Regression ───────────────────────────────────────────
# CAPM Single-Factor Market Model:
# (R_ABC − R_f) = α + β × (R_SP500 − R_f) + ε

capm_model <- lm(ABC_ExcessReturn ~ SP500_ExcessReturn,
                 data = capm_data)
summary(capm_model)

# Results:
#   (Intercept)        = 0.005506   → Jensen's alpha  (α)
#   SP500_ExcessReturn = 0.648669   → Market beta     (β)
#   R-squared: 0.1916  (19.16% of variance explained by market factor)

# Add regression line to scatter plot
abline(capm_model, col = "#dc2626", lwd = 2.5)
legend("topleft",
       legend = sprintf("β = %.4f | α = %.4f | R² = %.4f",
                        coef(capm_model)[2],
                        coef(capm_model)[1],
                        summary(capm_model)$r.squared),
       bty = "n", col = "#dc2626", lwd = 2)

# ── 3. Extract & Interpret Key Metrics ───────────────────────────────────────
alpha <- coef(capm_model)["(Intercept)"]
beta  <- coef(capm_model)["SP500_ExcessReturn"]
r2    <- summary(capm_model)$r.squared

cat(sprintf("Jensen's Alpha (α) : %+.6f\n", alpha))
cat(sprintf("Market Beta    (β) : %.6f\n",  beta))
cat(sprintf("R-squared          : %.4f (%.2f%%)\n", r2, r2 * 100))

# Risk Classification
if (beta < 1) {
  cat("Risk profile: DEFENSIVE equity (β < 1) — less volatile than market\n")
} else if (beta > 1) {
  cat("Risk profile: AGGRESSIVE equity (β > 1) — amplifies market moves\n")
} else {
  cat("Risk profile: Moves in line with market (β ≈ 1)\n")
}

# 95% confidence intervals for α and β
cat("\n95% Confidence Intervals:\n")
print(confint(capm_model, level = 0.95))

# ── 4. OLS Regression Diagnostics ────────────────────────────────────────────
# Full diagnostic plots (2×2 panel)
par(mfrow = c(2, 2))
plot(capm_model,
     col     = "#3b82f6",
     pch     = 19,
     caption = c("Residuals vs Fitted",
                 "Normal Q-Q",
                 "Scale-Location",
                 "Residuals vs Leverage"))
par(mfrow = c(1, 1))

# Individual residual series plot
plot(residuals(capm_model),
     type = "l",
     main = "Regression Residuals Over Time",
     ylab = "Residual",
     col  = "#6366f1", lwd = 1.2)
abline(h = 0, col = "gray50", lty = 2)

# Durbin-Watson test for serial correlation in residuals
if (requireNamespace("lmtest", quietly = TRUE)) {
  lmtest::dwtest(capm_model)
}
