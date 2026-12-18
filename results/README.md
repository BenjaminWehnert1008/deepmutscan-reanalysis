# Results

Everything produced so far by re-analysing published DMS studies with nf-core/deepmutscan.
All numbers come from the provisional `dev` 9046868 pipeline pin; the paper's numbers will be
re-done on the 1.1.0 release.

| Path | What it is |
| --- | --- |
| [`STUDY_STATUS.md`](STUDY_STATUS.md) | **Start here.** All 85 screened studies, with gene names and paper links: which ran, which are ready, which cannot run and why, and the correlation with the published scores with and without error correction |
| `study_status.tsv` | The same as a table |
| `reports/<study>.html` | One HTML report per study run on the current pipeline (D07 GCK, D17 BRCA1, D20 VHL, X9 PjDHFR, X17 blaVIM-2, X25 UBE2I): agreement with the published scores per condition, scatter plots, run QC, with vs without error correction. Download and open in a browser. D09 amiE and X3 MSH2 are covered by `figures/` and the preliminary reports |
| `figures/studies/<study>/` | The scatter plot of each report as PDF |
| `reports/preliminary_2026-11-24_with_heatmaps/` | First comparison reports (24 Nov 2026, earlier pipeline version, commit not recorded) for D07 GCK, D09 amiE, D17 BRCA1, X3 MSH2, X25 UBE2I. These hold the **fitness heatmaps** (ours vs published) and the deepmutscan pipeline reports. Numbers here are superseded by `STUDY_STATUS.md` |
| `reports/N01_RBM20_localisation/` | RBM20 (Fenzl 2026, FACS localisation): heatmaps, clinical ROC curves, correlation per domain |
| `figures/` | Cross-study figures for the paper (X3 MSH2 and D09 amiE so far): fig1 fitness correlation, fig2 fitness error correlation, fig3 effect of error correction, fig4 sequencing error spectrum |
| `tables/` | The numbers behind every figure; `tables/<study>/` holds each report's agreement, QC and runs-used tables |

## How to read the correlations

- **Spearman rho** ranks our fitness scores and the authors' published scores for the same
  variants and compares the ranks. 1 = identical order. Around 0.9 means the pipeline reproduces
  the study from the raw reads. Rank correlation is used because the two scales differ.
- **With / without error correction.** Each study was run twice: once with the pipeline's
  sequencing-error correction (`wt` = subtract the error seen in the unmutated wildtype library,
  `fd` = false_doubles, which estimates errors from double mutants) and once with none.
- **Pooled vs all runs.** The headline pools the conditions in which stop variants separate cleanly
  from synonymous ones. Conditions that barely select (e.g. a low drug dose or an untreated control)
  are left out of the headline, because rescaling them distorts them; the "all runs" figure keeps
  them.
- **What it shows so far.** Reproduction works across bacteria, yeast and human genome editing.
  Error correction helps most on tiled oligo libraries (X25, D07, X3), changes little for
  saturation genome editing (D17, D20), and lowers agreement on some deeply sequenced libraries
  (D09, X17), so it should not be switched on blindly.
- **X3 MSH2** is lower (0.64 / 0.46) because its 21 tiles are not stitched to one scale in the
  published data; the median per-tile rho is 0.71.

## Rebuilding

`Rscript analysis/render_reports.R <study>` (reports, `tables/<study>/`, `figures/studies/<study>/`)
and `Rscript analysis/error_correction_figures.R` (cross-study figures) read only `runs/` and
`studies/*/published/`. Fitness outputs themselves are on the cluster and will go to Zenodo.
