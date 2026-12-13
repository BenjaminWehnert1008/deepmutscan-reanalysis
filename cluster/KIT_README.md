# Running nf-core/deepmutscan on nightingale

A small, self-contained kit for submitting [nf-core/deepmutscan](https://nf-co.re/deepmutscan) runs as
Slurm jobs on the NKI `nightingale` server. It is based on the setup that ran the full-size GID1A test
(`-profile test_full`) successfully on nightingale in November 2026.

**House rule: never more than 64 CPUs in parallel on nightingale**, counting all of your running and
queued jobs together. `submit.sh` refuses a job that would take you past 64, and `nightingale.config`
never lets one run use more than 64 CPUs, whatever you request.

## What is in here

| File | What it does |
| --- | --- |
| `env.sh` | The one place for versions: pipeline revision, Nextflow version, `NXF_HOME`, Singularity cache. |
| `setup.sh` | One-time setup: installs Nextflow into `env/bin` and pulls the pipeline. |
| `nightingale.config` | Site config: local executor inside the Slurm job, the 64-CPU cap, resource labels, Singularity, trace. |
| `run_deepmutscan.sbatch` | The Slurm job script (32 CPUs / 96 GB by default). Not submitted directly. |
| `submit.sh` | Submits one run: `./submit.sh <run_name> <params.yaml>`. |
| `examples/params.yaml`, `examples/samplesheet.csv` | Templates for your own run. |

## 1. Setup (once)

Copy the folder to your home directory on nightingale and run the setup:

```bash
scp -r nightingale_deepmutscan_kit nightingale:~/deepmutscan_kit
ssh nightingale
cd ~/deepmutscan_kit
./setup.sh
```

What the setup relies on and creates:

- **Java and Singularity** are system installs on nightingale (`/usr/bin/java`, OpenJDK 21;
  `/usr/bin/singularity`, SingularityCE 4.1). No `module load` is needed.
- **Nextflow >= 26.10** is required by the current pipeline. The cluster's own Nextflow is 26.04.x and
  too old, so `setup.sh` installs Nextflow 26.10.7 into `~/deepmutscan_kit/env/bin`. The scripts put
  that copy first on `PATH`; you do not need to change your `~/.bashrc`.
- **`NXF_HOME`** = `~/deepmutscan_kit/env/nxf_home`: Nextflow's runtime, plugins and the pulled pipeline code.
- **`NXF_SINGULARITY_CACHEDIR`** = `~/deepmutscan_kit/env/singularity`: container images, downloaded on the
  first run (several GB) and reused by every later run.

If you want the same environment in an interactive shell (e.g. for `nextflow log`), run
`source ~/deepmutscan_kit/env.sh`.

## 2. Check that it works: the built-in test

```bash
./submit.sh smoke_test test
```

This runs the pipeline's own small test (`-profile test`, a GID1A subsample downloaded from
nf-core/test-datasets). The first time it also downloads all containers, so expect 15 to 30 minutes.
Results land in `runs/smoke_test/results/`.

## 3. Your own run

### Samplesheet

Copy `examples/samplesheet.csv` and fill in your FASTQ paths (absolute paths):

```csv
sample,type,replicate,file1,file2
MYGENE,input,1,/home/USERNAME/data/MYGENE_input1_R1.fastq.gz,/home/USERNAME/data/MYGENE_input1_R2.fastq.gz
MYGENE,output,1,/home/USERNAME/data/MYGENE_output1_R1.fastq.gz,/home/USERNAME/data/MYGENE_output1_R2.fastq.gz
```

- **Paired-end only**: every row needs both `file1` (R1) and `file2` (R2).
- **One biological sample per samplesheet**: all rows must have the same `sample`. The pipeline stops
  with an error otherwise. To analyse several genes or conditions, write one samplesheet and one
  params file per sample and submit them as separate runs.
- `type` is `input` (before selection), `output` (after selection) or `wildtype` (deep-sequenced
  unmutated template, only for `error_correction: wildtype`).
- For fitness (`fitness: true`), `input` and `output` are paired by `replicate`, so both need the same
  replicate numbers (1, 2, 3 ...).

### Parameters

Copy `examples/params.yaml` and edit it. Parameters always go in this file (passed with
`-params-file`), never in a `-c` config; `nightingale.config` holds only resources. Use absolute paths
in the params file: `$HOME` and `~` are not expanded there. The required ones are `input`, `outdir`,
`fasta` (one sequence, the wildtype template) and `reading_frame` (ORF start-stop in that FASTA,
1-based). See all parameters at <https://nf-co.re/deepmutscan/dev/parameters>.

**Base quality.** `base_qual` (default `40`) is the minimum Phred quality for a mismatch to be counted.
Quality-binned instruments cap their scores (a NovaSeq 6000 tops out at Q37), so on their own the
bases do not reach Q40: only the overlapping part of the merged mate pair, where qualities are
recomputed, can pass 40. With the default you therefore count only the overlap of each read, and the
pipeline prints a warning at start-up for libraries whose reads never reach `base_qual`. On such data
set `base_qual: 30` (as in the example) to count the full read length.

### Submit

```bash
./submit.sh mygene_run1 /home/USERNAME/deepmutscan_kit/mygene_params.yaml
```

`run_name` is your label for this run (letters, digits, `.`, `_`, `-`). It names the job (`dms_<run_name>`),
the launch folder `runs/<run_name>/` and the work folder `/tmp/<user>/nf_work/<run_name>/`.

The default job is 32 CPUs and 96 GB of memory. For a smaller job, add sbatch options:

```bash
./submit.sh mygene_run1 mygene_params.yaml --cpus-per-task=16 --mem=48gb
```

You can run two 32-CPU jobs at the same time; a third is refused until one finishes (64-CPU rule).

## 4. Monitor

```bash
squeue -u $USER                                      # your jobs (R = running, PD = waiting)
tail -f runs/mygene_run1/logs/dms_mygene_run1_*.out  # Nextflow's progress, one line per task
less runs/mygene_run1/logs/dms_mygene_run1_*.err     # errors
sacct -j <jobid> -o JobID,State,Elapsed,MaxRSS       # finished job state
scancel <jobid>                                      # stop a run (it can be resumed)
```

After the run, `<outdir>/pipeline_info/` has an execution report, a timeline and a trace of every
task's CPU and memory use. `<outdir>/multiqc/` has the QC summary.

## 5. Resume

Submit again with the **same run name** and params file:

```bash
./submit.sh mygene_run1 mygene_params.yaml
```

Every run is started with `-resume`, so finished tasks are reused from the work folder and only the
failed or changed ones run again. Resume only works while the work folder still exists: it is deleted
automatically after a **successful** run (`cleanup = true` in `nightingale.config`), and a reboot can clear
`/tmp`. A new run name always starts from scratch.

## 6. Where things go

| What | Where |
| --- | --- |
| Results | `outdir` from your params file (put it in your home, which is backed by the large `/home` disk) |
| Slurm logs | `~/deepmutscan_kit/runs/<run_name>/logs/` |
| Nextflow log and history (`.nextflow.log`, `.nextflow/`) | `~/deepmutscan_kit/runs/<run_name>/` |
| Work folders (intermediate files) | `/tmp/<user>/nf_work/<run_name>/` on the node's local SSD |
| Containers | `~/deepmutscan_kit/env/singularity/` |

`/tmp` is fast but shared by everyone (about 800 GB). A full-size run of one gene with about 6 x 80 M
read pairs peaked at about 200 GB of work files. The job checks free space at the start and stops if
less than 100 GB is free (set `MIN_TMP_GB=250 ./submit.sh ...` to demand more). If a run failed and you
will not resume it, delete its work folder yourself: `rm -rf /tmp/$USER/nf_work/<run_name>`.

## Changing the pipeline version

`env.sh` pins `PIPELINE_REV` to a commit of the `dev` branch (2026-12-10), so a run never changes code
underneath itself. To use another version (e.g. the next release tag), change `PIPELINE_REV` in
`env.sh` and run `./setup.sh` again. Use a new run name for runs on the new version.

## Troubleshooting

- **`Nextflow version ... does not match ... >=26.10.0`**: the old cluster Nextflow was used. Run
  `./setup.sh` and always submit through `./submit.sh`.
- **A task fails with exit code 137**: out of memory. It is retried once with twice the memory. If it
  fails again, give the job more memory (`--mem=...`).
- **`REFUSED: ... would exceed 64`**: you already have jobs using CPUs; wait or request fewer.
- **The samplesheet is rejected**: the error message names the row and the problem (missing file,
  duplicated `sample`/`type`/`replicate`, more than one `sample`, unmatched replicates).
