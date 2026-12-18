# deepmutscan-reanalysis

Re-analysis of public deep mutational scanning (DMS) datasets with
[nf-core/deepmutscan](https://github.com/nf-core/deepmutscan): every input, the exact record of
every run, and the tables and figures that compare the pipeline's fitness scores with the
published ones.

> **Status:** under construction, private. Runs are **provisional** while `pipeline.lock.yaml`
> pins a `dev` commit; the runs used in the paper are re-done on the `1.1.0` release tag.

## Layout

| Path | What it holds | Who writes it |
| --- | --- | --- |
| `pipeline.lock.yaml` | The one pipeline pin (tag, commit, Nextflow, nf-prov, container digests) | By hand, reviewed |
| `STUDY_STATUS.md` | All 85 screened studies: ran / runnable / blocked / incompatible, and Spearman vs published with and without error correction (`results/study_status.tsv`) | By hand |
| `studies.tsv` | One row per study: status, sheet count, final params, the run the paper uses | By hand / scripts |
| `studies/<study>/` | `study.yaml`, `samplesheets/`, `params/`, `ref/`, `provenance.yaml`, `NOTES.md` | By hand / scripts |
| `runs/<run ID>/` | One immutable record per executed run, success or failure | `cluster/capture_run.sh` only |
| `results/`, `comparison/` | Derived tables: fitness per run, joins to published scores, statistics | `analysis/` |
| `analysis/`, `figures/` | Figure code and the paper's PDF figures | `analysis/` |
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
error-correction figures in `figures/` and their numbers in `comparison/tables/`, reading only run
records and `studies/*/published/`. `comparison/tables/runs_used_error_correction_figures.tsv`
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
