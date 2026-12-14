# Open items

Things that must be closed before the paper's runs. Each names where it was found.

- [ ] **Pipeline tag.** `pipeline.lock.yaml` pins `dev` `9046868`; set `tag: 1.1.0` when released and re-run.
- [ ] **Final params for 18 studies.** Only D09 and X3 have per-sheet params (`scripts/make_params.py`); add a reading-frame rule per study there.
- [ ] **Stubs that set the renamed `false_doubles_codon_window`:** D20, X9, X33_main (plus D09, X3, now handled). See `studies.tsv`.
- [ ] **`FILL_ME` on an active line:** X18 and X25 stubs.
- [ ] **`scripts/make_provenance.py`** still hardcodes commit `382a91a` and project-folder paths; port it to read `pipeline.lock.yaml` and `studies/`.
- [ ] **ENA MD5s** for every run accession in `study.yaml` (`filereport` field `fastq_md5`).
- [ ] **Licence check** of the 20 third-party tables listed as "not copied" in `study.yaml` files.
- [ ] **`personal_data`** field: set per study after checking.
- [ ] **Comparison-report code** from 24 Nov (R Markdown) is not in this repository yet.
- [ ] **Container digests** into `pipeline.lock.yaml` from the first captured run.
- [ ] **Author list** in `CITATION.cff` and `.zenodo.json`.
- [ ] **D09 in figure 1.** The Figshare scores (no licence stated) are fetch-only; `analysis/error_correction_figures.R` does not join them yet.
- [ ] **Fitness-error figure (2) reading.** It plots the pipeline's replicate SD against the distance from the published trend; confirm that is the "fitness error correlation" the supervisor means.
- [ ] **Corrected-to-zero counts.** 56 % (D09) and 44 % (X3) of 1-nt sense codons have a corrected count of 0 in input or output (`comparison/tables/error_correction_zero_counts.tsv`); check whether false_doubles over-corrects at these depths.
