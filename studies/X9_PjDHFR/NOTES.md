# X9_PjDHFR - decisions and deviations

## 2026-12-15: final params

- Params from `scripts/make_params.py` (SHARED RULES 1-7); per-fragment reading frames F1 28-243, F2 244-459,
  F3 460-642 from the stub, one reference for all three.
- Arms fd + none (stub error_correction false_doubles; no wild-type-only library exists, so no wt arm).
- The stub set the renamed `false_doubles_codon_window`; all false-doubles settings stay at the pinned
  pipeline defaults (rule 2).
- Published scores fetched, not committed: the Landry lab repository has no licence file (published/fetch.sh).
