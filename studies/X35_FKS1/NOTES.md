# X35_FKS1 - decisions and deviations

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 30 samplesheets x arms `false_doubles` (primary, from the stub) and `none` = 60 runs.
- One reference per locus and hotspot window from `ref/X35_FKS_refs/README.md`: 300 nt of native CDS,
  the mutagenised window, 300 nt again, so every frame begins at 301 (FKS1-HS1 301-327, FKS1-HS2 /
  FKS2-HS1 / FKS2-HS2 301-324). Paper residue = codon index + Pos_start - 1 (639, 1353, 659, 1372).
  Do not widen a frame: the flanks are native CDS and the pipeline would score positions the library
  never touched.
- **The per-window codon library is now wired in** (the open item recorded for this study):
  `mutagenesis_type: custom` with `codon_libraries/X35_<locus>_<HS>_codons.csv`. Those CSVs are NNK at
  every position of the window, so this is equivalent to `nnk` but states the window explicitly.
- **FKS1-HS3 is not run** (README: its layout rows collide at Hamming distance 2-7 in the same window);
  no samplesheet exists for it either.
- Decided before any correlation of these runs was looked at.

## 2026-12-15: published scores and what can be compared

- Source: `github.com/Landrylab/Durand_et_al_2026`,
  `post/classified/<STRAIN>_<LOCUS>/refined_classification.csv`, column `s` — gyoza's `fitness_T2`,
  renamed in `post/scripts/classify_variants.py`. `min_s`/`max_s` are its bounds across replicates, not
  per-replicate scores, so the mapped file leaves the per-replicate columns `NA`.
- **Licence: the repository is MIT ("Copyright (c) 2021, AUTHORS"), which covers its code.** The score
  tables are therefore treated like X9's: fetched by `published/fetch.sh`, never committed, and
  `comparison/published_mapped/X35_FKS1.tsv` is gitignored. SHA-256 of the four files is printed by
  `fetch.sh` so the fetch can be checked.
- **Only four strain × locus combinations were deposited classified**: `BY4741_FKS1-HS1`,
  `BY4741_FKS1-HS2`, `R1158_FKS2-HS1`, `R1158_FKS2-HS2` (HTTP 200); `BY4741_FKS2-*` and `R1158_FKS1-*`
  return 404. Those four are exactly the ones the authors' own `driver.ipynb` classifies. So 18 of the
  30 samplesheets have a published counterpart and 12 are run but not compared (R1158 FKS1-HS1/HS2 ×5
  compounds, BY4741 FKS2-HS1/HS2 control only).
- Mapping: `pos = aa_pos − (Pos_start − 1)`, every published `wt_aa` re-checked against the reference
  codon. **2,377 rows mapped, 0 wild-type mismatches, 0 outside a window**; the 18 dropped rows are the
  wild-type rows themselves (`Nham_aa 0`, `aa_pos not-applicable`).
- Report QC: stop variants only deplete where the mutated paralog is the only one expressed. In BY4741
  both paralogs are wild type and in R1158 without doxycycline the other paralog is still on, so
  `qc_exempt` covers every BY4741 sheet and every `_none` sheet. The drug arms are positive selection
  for resistance, which `comparison/recipes.tsv` already records as `stop_rescale_safe: NO`.
