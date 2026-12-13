# Biomarker Evaluation & Decision Auditing in R

[![Reproduce pipeline](https://github.com/seren-aitchison/biomarker-evaluation-and-decision-auditing/actions/workflows/reproduce.yml/badge.svg)](https://github.com/seren-aitchison/biomarker-evaluation-and-decision-auditing/actions/workflows/reproduce.yml)

Reproducible R pipeline auditing **biomarker discrimination (`ROC-AUC`)**, **probability calibration (`Brier score` and risk deciles)**, and **decision-threshold trade-offs (`sensitivity`, `specificity`, `precision`, and `net benefit`)**.

## Scientific Focus & Key Takeaways

* **Discrimination vs. Calibration:** Shows why strong rank discrimination alone does not guarantee well-calibrated risk probabilities—a key distinction for translational biomarkers and clinical decision support.
* **Threshold & Net-Benefit Auditing:** Evaluates classification metrics and decision net benefit across probability thresholds (`0.20` to `0.80`) so cutoffs reflect asymmetric false-positive vs. false-negative costs.

## Pipeline Modules

* `scripts/run_all.R` — Runs all evaluation scripts sequentially with timing and non-zero exit checks.
* `scripts/01_roc_pr_and_calibration_audit.R` — Compares calibrated vs. miscalibrated biomarker probabilities via ROC-AUC, Brier score, and decile calibration (`results/biomarker_discrimination_and_calibration.csv`, `results/biomarker_calibration_deciles.csv`, `results/biomarker_calibration_curve.png`).
* `scripts/02_decision_threshold_and_cost_audit.R` — Sweeps decision thresholds and computes net benefit (`results/biomarker_threshold_decision_audit.csv`, `results/biomarker_net_benefit_curve.png`).

## Methodological Safeguards & Caveats

* Separates rank-order discrimination (`AUC`) from probability accuracy (`Brier` and calibration) and threshold-dependent utility (`net benefit`).
* Uses a controlled probabilistic simulation to test calibration and threshold auditing reproducibly.

## Reproducibility

    Rscript scripts/run_all.R

## Tests

`tests/testthat/` checks the claims in this README against the regenerated `results/`: models beat their baselines, error-rate and uncertainty summaries are valid, and summary tables agree with the detailed tables they come from. CI runs these tests after every full pipeline run.

    Rscript tests/run_tests.R

## Licence

Code is released under the [MIT Licence](LICENSE). To cite this repository, use [`CITATION.cff`](CITATION.cff).

Third-party datasets used or bundled by this project (for example R package datasets such as survival::lung or ISLR2::NCI60) remain under their original licences and are not covered by this licence.
