# X9_PjDHFR - decisions and deviations

## 2026-12-15: final params

- Params from `scripts/make_params.py` (SHARED RULES 1-7); per-fragment reading frames F1 28-243, F2 244-459,
  F3 460-642 from the stub, one reference for all three.
- Arms fd + none (stub error_correction false_doubles; no wild-type-only library exists, so no wt arm).
- The stub set the renamed `false_doubles_codon_window`; all false-doubles settings stay at the pinned
  pipeline defaults (rule 2).
- Published scores fetched, not committed: the Landry lab repository has no licence file (published/fetch.sh).

## 2026-12-15: DiMSum's error model off for this study

- The smoke run `X9_PjDHFR_F1_IC90__fd` (15 Dec) succeeded in every step except `RUN_DIMSUM`, which stops
  with "insufficent number of variants satisfying full fitness range": with three replicates DiMSum needs
  90 variants above `--min_counts` in all six libraries, and this run has 82 (957 pass on the input side,
  106 on the output side - IC90 is the harshest arm and wipes most variants out).
- The run's own numbers are good: single-codon share 88-89% in the inputs, merge rate 85-87%, stop median
  -1.000 (n=30) against synonymous +0.068 (n=34), AUC syn > stop 0.908.
- Decision: `dimsum_error_model: false` for **every** X9 sheet (make_params.py rule 8), so the nine runs stay
  comparable. `--min_counts` stays at 10, the value every other study uses; lowering it for X9 alone would
  weaken every number in its report. DiMSum then reports count-based errors; the pipeline's own fitness
  estimator, which the report uses, is untouched.
