# deepmutscan-reanalysis

Re-analysis of public deep mutational scanning (DMS) datasets with
[nf-core/deepmutscan](https://github.com/nf-core/deepmutscan): every input, the exact record of
every run, and the tables and figures that compare the pipeline's fitness scores with the
published ones.

> **Status:** under construction, private. Runs are **provisional** while `pipeline.lock.yaml`
> pins a `dev` commit; the runs used in the paper are re-done on the `1.1.0` release tag.

## Results at a glance

**Start at [`results/README.md`](results/README.md).** Nine studies have been re-analysed so far and
agree with the authors' published scores at Spearman 0.88 to 0.98 in their better arm (X3 MSH2 is lower, see the
status page). The status of all 85 screened studies, with publication links, is in
[`results/STUDY_STATUS.md`](results/STUDY_STATUS.md).

## The studies in `studies/`

`studies/` holds the inputs (samplesheets, params, references, published scores) of every study
the current pipeline release can analyse: 20 folders. Inputs were prepared for all of them before
any was run, so a folder does not mean a study has run. Status as of 18 Dec 2026: 8 ran, 8 are
ready and waiting for cluster time, 4 are blocked by one item each (named in
`results/STUDY_STATUS.md`). The ninth analysed study, RBM20 (FACS read-out), was done from the
authors' bundle outside this folder. The folder name is the internal ID plus the gene; the letter
says where the study came from (D = growth or complementation assay, F = FACS assay, N = added
lead, X = later literature sweep).

| Folder | Gene / target | System | Assay | Publication | Status |
|---|---|---|---|---|---|
| `D07_GCK` | GCK (abundance) | S. cerevisiae BY4741 | growth competition (abundance) | [Gersing 2024](https://doi.org/10.1186/s13059-024-03238-2) | ran |
| `D09_amiE` | amiE | E. coli | growth competition, amide as sole N | [Wrenbeck 2017](https://doi.org/10.1038/ncomms15695) | ran |
| `D16_TP53` | TP53 (DBD) | human H1299 | pooled proliferation, p53-null | [Kotler 2018](https://doi.org/10.1016/j.molcel.2018.06.012) | ready to run |
| `D17_BRCA1` | BRCA1 | human HAP1-Lig4KO | SGE, essentiality depletion | [Findlay 2018](https://doi.org/10.1038/s41586-018-0461-z) | ran |
| `D19_BRCA2` | BRCA2 DBD | human HAP1 | SGE, endogenous locus | [Huang et al. 2025](https://doi.org/10.1038/s41586-024-08388-8) | ready to run |
| `D20_VHL` | VHL | human HAP1 | SGE | [Buckley 2024](https://doi.org/10.1038/s41588-024-01800-z) | ran |
| `F06_CARD11` | CARD11 | human TMD8 (ABC-DLBCL) | growth competition, two arms | [Meitlis et al.](https://doi.org/10.1016/j.ajhg.2020.10.015) | ready to run |
| `X17_blaVIM2` | blaVIM-2 | E. coli | survival/growth, beta-lactam | [Chen 2020](https://doi.org/10.7554/eLife.56707) | ran |
| `X18_PYL1` | PYL1 | S. cerevisiae BY4741 | growth competition, MTX (binding) | [Stammnitz 2026](https://doi.org/10.1038/s41467-026-70341-2) | ready to run |
| `X22_SLC22A1` | SLC22A1 / OCT1 | HEK293T landing pad | cytotoxicity (growth) + abundance (FACS) | [Yee 2024](https://doi.org/10.1016/j.molcel.2024.04.008) | blocked |
| `X25_UBE2I_SUMO1` | UBE2I + SUMO1 | S. cerevisiae | complementation of a ts allele | [Weile 2017](https://doi.org/10.15252/msb.20177908) | ran |
| `X32_APH3II` | APH(3')-II | E. coli | growth under aminoglycoside | [Melnikov 2014](https://doi.org/10.1093/nar/gku511) | blocked |
| `X33_PALB2_exon10` | PALB2, exon 10 | human | SGE, exon 10 | [Nat Commun 2026](https://doi.org/10.1038/s41467-025-67252-z) | ready to run |
| `X33_PALB2_main` | PALB2, six main screens | mouse ES (human transgene) | proliferation + PARP-inhibitor selection | [Nat Commun 2026](https://doi.org/10.1038/s41467-025-67252-z) | ready to run |
| `X35_FKS1` | FKS1 + FKS2 | S. cerevisiae | growth competition, echinocandin | [Durand 2026](https://doi.org/10.1093/genetics/iyag055) | ready to run |
| `X39_RAD51D` | RAD51D (cDNA) | human U2OS RAD51D-null | small-molecule response selection | [Darrah et al.](https://doi.org/10.64898/2026.01.11.698865) | blocked |
| `X3_MSH2` | MSH2 | human HAP1 MSH2-KO | pooled drug-resistance survival | [Jia 2021](https://doi.org/10.1016/j.ajhg.2020.12.003) | ran |
| `X47_BRCA1` | BRCA1 (coding + non-coding) | two cell systems | SGE, endogenous locus | [Dace 2026](https://doi.org/10.1038/s41588-026-02832-3) | blocked |
| `X52_MET` | MET kinase domain | murine Ba/F3 | Ba/F3 proliferation, 3 reps x 4 T | [Estevam 2024](https://doi.org/10.7554/eLife.91619) | ready to run |
| `X9_PjDHFR` | PjDHFR | S. cerevisiae | growth competition, methotrexate | [Rouleau 2024](https://doi.org/10.1371/journal.pgen.1011252) | ran |

## Layout

| Path | What it holds | Who writes it |
| --- | --- | --- |
| `pipeline.lock.yaml` | The one pipeline pin (tag, commit, Nextflow, nf-prov, container digests) | By hand, reviewed |
| `studies.tsv` | One row per study: status, sheet count, final params, the run the paper uses | By hand / scripts |
| `studies/<study>/` | `study.yaml`, `samplesheets/`, `params/`, `ref/`, `provenance.yaml`, `NOTES.md` | By hand / scripts |
| `runs/<run ID>/` | One immutable record per executed run, success or failure | `cluster/capture_run.sh` only |
| `results/` | **Everything to look at**: status of all 85 studies, correlation figures and tables, per-study HTML reports. Start at `results/README.md` | `analysis/` |
| `comparison/` | Published scores mapped onto our variant naming, and the per-study comparison recipes (inputs to `analysis/`) | `scripts/`, `analysis/` |
| `analysis/` | Report and figure code | By hand |
| `cluster/` | nightingale job kit plus the submit, capture, sync and reproduce scripts | By hand |
| `scripts/` | Import, params generation, provenance, validation | By hand |

Read paths in samplesheets are written as `${READS}/<run>_1.fastq.gz`; the launcher fills in the
local folder. Reads are never stored here: each study lists its SRA/ENA run accessions.

## Running a study on nightingale

```bash
git clone <this repo> ~/deepmutscan_repro/deepmutscan-reanalysis && cd $_
cluster/setup.sh                                   # once: Nextflow + pipeline at the pinned revision
cluster/submit_run.sh --test                       # pipeline self-test, also proves run capture
cluster/submit_run.sh D09_amiE D09_amiE_ACT_tile1_rep1.csv D09_amiE_ACT_tile1_rep1__fd.yaml fd --cpus-per-task=8 --mem=24gb
```

`submit_run.sh` refuses to start from a checkout with uncommitted changes, so every run names the
commit holding its inputs. When the job ends, `capture_run.sh` writes its record to
`~/deepmutscan_repro/state/records/<run ID>/`; `cluster/sync_runs.sh`, run from a machine that can
reach both nightingale and GitHub, turns new records into a branch for a pull request.
**House rule: never more than 64 CPUs in parallel**; `submit.sh` refuses a job that would exceed it.

Re-running any recorded run: `cluster/reproduce.sh runs/<run ID>`.

## Figures

`Rscript analysis/error_correction_figures.R` (from the repository root) rebuilds the four
error-correction figures in `results/figures/` and their numbers in `results/tables/`, reading only run
records and `studies/*/published/`. `results/tables/runs_used_error_correction_figures.tsv`
names every run it used.

## Checks

`python3 -I scripts/validate_repo.py` (also in CI) validates every final params file against the
pinned pipeline's `nextflow_schema.json`, checks every samplesheet against the pipeline's own input
rules, checks each run record against the commit it names, and rejects reads, alignments and files
over 50 MB.

## Licences

Code: MIT (`LICENSE`). Our results: CC BY 4.0. Third-party material: see `LICENSE-data.md`.

## Citation

See `CITATION.cff`. A Zenodo DOI is minted per release once the repository is public.
