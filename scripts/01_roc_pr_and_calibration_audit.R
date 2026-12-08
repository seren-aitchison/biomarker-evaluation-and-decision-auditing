library(tidyverse)

dir.create("results", showWarnings = FALSE)
set.seed(42)

n_subj <- 300L
true_prob <- plogis(rnorm(n_subj, mean = -0.35, sd = 1.25))
y_bin <- rbinom(n_subj, size = 1L, prob = true_prob)

# Compare a well-calibrated biomarker model vs. an overconfident/uncalibrated model
pred_calibrated <- pmin(pmax(true_prob + rnorm(n_subj, sd = 0.06), 0.01), 0.99)
pred_miscalibrated <- pmin(pmax(plogis(1.85 * qlogis(pmin(pmax(true_prob, 0.01), 0.99)) + 0.45), 0.01), 0.99)

calc_auc_trapezoid <- function(y_true, scores) {
  ord <- order(scores, decreasing = TRUE)
  y_s <- y_true[ord]
  tp <- cumsum(y_s == 1L)
  fp <- cumsum(y_s == 0L)
  n_pos <- sum(y_true == 1L)
  n_neg <- sum(y_true == 0L)
  tpr <- c(0, tp / n_pos, 1)
  fpr <- c(0, fp / n_neg, 1)
  sum(diff(fpr) * (head(tpr, -1L) + tail(tpr, -1L)) / 2)
}

brier_cal <- mean((pred_calibrated - y_bin)^2)
brier_mis <- mean((pred_miscalibrated - y_bin)^2)

eval_tbl <- tibble(
  model = c("Calibrated Biomarker Model", "Miscalibrated / Overconfident Model"),
  roc_auc = round(c(calc_auc_trapezoid(y_bin, pred_calibrated), calc_auc_trapezoid(y_bin, pred_miscalibrated)), 4),
  brier_score = round(c(brier_cal, brier_mis), 4),
  mean_predicted_prob = round(c(mean(pred_calibrated), mean(pred_miscalibrated)), 4),
  observed_event_rate = round(c(mean(y_bin), mean(y_bin)), 4)
)

write_csv(eval_tbl, "results/biomarker_discrimination_and_calibration.csv")
print(eval_tbl)

# Decile calibration table
cal_bins <- bind_rows(
  tibble(model = "Calibrated Biomarker Model", prob = pred_calibrated, y = y_bin),
  tibble(model = "Miscalibrated / Overconfident Model", prob = pred_miscalibrated, y = y_bin)
) %>%
  group_by(model) %>%
  mutate(decile = ntile(prob, 10L)) %>%
  group_by(model, decile) %>%
  summarise(
    mean_pred = mean(prob),
    obs_rate = mean(y),
    n = n(),
    .groups = "drop"
  )

write_csv(cal_bins, "results/biomarker_calibration_deciles.csv")

p_cal <- ggplot(cal_bins, aes(x = mean_pred, y = obs_rate, color = model)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "grey50") +
  geom_line(linewidth = 0.9) +
  geom_point(size = 2.4) +
  scale_x_continuous(limits = c(0, 1)) +
  scale_y_continuous(limits = c(0, 1)) +
  labs(
    title = "Biomarker Probability Calibration Across Risk Deciles",
    subtitle = "Comparing predicted risk deciles against observed event rates (dashed = ideal calibration)",
    x = "Mean Predicted Risk",
    y = "Observed Event Rate",
    color = "Model"
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom")

ggsave("results/biomarker_calibration_curve.png", plot = p_cal, width = 7.8, height = 5.0, dpi = 300)
