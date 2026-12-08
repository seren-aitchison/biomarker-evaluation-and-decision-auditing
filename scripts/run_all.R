pipeline_scripts <- c(
  "scripts/01_roc_pr_and_calibration_audit.R",
  "scripts/02_decision_threshold_and_cost_audit.R"
)

for (scr in pipeline_scripts) {
  message("=== Running: ", scr, " ===")
  t0 <- proc.time()
  status <- system2("Rscript", args = scr)
  elapsed <- (proc.time() - t0)[["elapsed"]]
  if (!identical(status, 0L)) {
    stop("Pipeline failed on script: ", scr, " (exit status ", status, ")", call. = FALSE)
  }
  message(sprintf("Completed %s in %.2fs\n", scr, elapsed))
}

message("All biomarker evaluation and decision auditing scripts completed successfully.")
