test_that("near-equal discrimination, worse calibration: the point of the audit", {
  d <- read_result("biomarker_discrimination_and_calibration.csv")
  cal <- row_where(d, "model", "Calibrated Biomarker")
  mis <- row_where(d, "model", "Miscalibrated")
  expect_true(all(d$roc_auc > 0.5 & d$roc_auc <= 1))
  expect_lt(abs(cal$roc_auc - mis$roc_auc), 0.05)
  expect_lt(cal$brier_score, mis$brier_score)
  expect_lt(abs(cal$mean_predicted_prob - cal$observed_event_rate),
            abs(mis$mean_predicted_prob - mis$observed_event_rate))
})

test_that("raising the decision threshold never flags more patients", {
  d <- read_result("biomarker_threshold_decision_audit.csv")
  d <- d[order(d$threshold), ]
  expect_true(all(diff(d$sensitivity) <= 1e-9))
  expect_true(all(diff(d$flagged_rate) <= 1e-9))
  expect_true(all(diff(d$specificity) >= -1e-9))
})

test_that("calibration deciles are valid for both models", {
  d <- read_result("biomarker_calibration_deciles.csv")
  expect_equal(length(unique(d$model)), 2)
  expect_unit_interval(d$mean_pred)
  expect_unit_interval(d$obs_rate)
})
