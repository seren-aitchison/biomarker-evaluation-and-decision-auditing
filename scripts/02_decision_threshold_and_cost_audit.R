library(tidyverse)

dir.create("results", showWarnings = FALSE)
set.seed(42)

n_subj <- 300L
true_prob <- plogis(rnorm(n_subj, mean = -0.35, sd = 1.25))
y_bin <- rbinom(n_subj, size = 1L, prob = true_prob)
pred_prob <- pmin(pmax(true_prob + rnorm(n_subj, sd = 0.06), 0.01), 0.99)

thresholds <- seq(from = 0.20, to = 0.80, by = 0.05)

thresh_df <- map_dfr(thresholds, function(pt) {
  pred_cls <- as.integer(pred_prob >= pt)
  tp <- sum(pred_cls == 1L & y_bin == 1L)
  fp <- sum(pred_cls == 1L & y_bin == 0L)
  tn <- sum(pred_cls == 0L & y_bin == 0L)
  fn <- sum(pred_cls == 0L & y_bin == 1L)

  sens <- if ((tp + fn) > 0) tp / (tp + fn) else NA_real_
  spec <- if ((tn + fp) > 0) tn / (tn + fp) else NA_real_
  prec <- if ((tp + fp) > 0) tp / (tp + fp) else NA_real_
  net_benefit <- (tp / n_subj) - (fp / n_subj) * (pt / (1 - pt))

  tibble(
    threshold = pt,
    sensitivity = round(sens, 3),
    specificity = round(spec, 3),
    precision = round(prec, 3),
    net_benefit = round(net_benefit, 4),
    flagged_rate = round(mean(pred_cls == 1L), 3)
  )
})

write_csv(thresh_df, "results/biomarker_threshold_decision_audit.csv")
print(thresh_df)

p_nb <- ggplot(thresh_df, aes(x = threshold, y = net_benefit)) +
  geom_line(linewidth = 1.0, color = "#2b5c8f") +
  geom_point(size = 2.2, color = "#d95f02") +
  labs(
    title = "Decision-Curve Net Benefit Across Probability Thresholds",
    subtitle = "Evaluates clinical/screening utility trade-offs from threshold 0.20 to 0.80",
    x = "Decision Probability Threshold",
    y = "Net Benefit"
  ) +
  theme_minimal(base_size = 11)

ggsave("results/biomarker_net_benefit_curve.png", plot = p_nb, width = 7.8, height = 4.8, dpi = 300)
