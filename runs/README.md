# Run records

One folder per executed run, written by `cluster/capture_run.sh` at the end of the Slurm job and
copied here by `cluster/sync_runs.sh`. **Never edit a record**: a correction is a new run.

Run ID: `<samplesheet>__<pipeline revision, 12 chars>__<arm>__<UTC timestamp>`.
Arms: `fd` (error_correction false_doubles), `none`, `wildtype`, `sens-<what>`, `negctl-<name>`,
`reproduce`, `test`.

| File | Source |
| --- | --- |
| `run.yaml` | Status, exit code, inputs commit, pipeline revision and resolved commit, Nextflow version and session, the exact `nextflow run` command, Slurm accounting, output size |
| `params.json` | `pipeline_info/params_<timestamp>.json`, verbatim |
| `params_launched.yaml` | The params file as launched, local paths turned back into placeholders |
| `samplesheet.csv` | As launched, read paths turned back into `${READS}` |
| `software_versions.yml` | `pipeline_info/nf_core_deepmutscan_software_mqc_versions.yml` |
| `execution_trace.txt` | Nextflow trace: per-task CPU, memory, time |
| `bco.json` | BioCompute Object from nf-prov (a Workflow Run RO-Crate once nf-prov can render one for this pipeline; see `cluster/provenance.config`) |
| `nextflow_attempts.tsv` | Every launch attempt in this run's folder (resumes included) |
| `outputs.sha256` | SHA-256 of every output file; the files themselves are archived on Zenodo |
| `tables/` | Gzipped copies of the tables the figures use: fitness_estimation.tsv, raw and corrected filtered counts, seq_error_rate.csv, fdm_rates*.csv, error spectra and signatures |
| `error_tail.txt` | Last 50 lines of the error log, failed runs only |
