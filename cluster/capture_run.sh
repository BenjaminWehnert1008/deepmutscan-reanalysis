#!/usr/bin/env bash
# Called by run_deepmutscan.sbatch on exit (success or failure). Writes the run record into
# ${STATE_DIR}/records/<RUN_ID>/, which cluster/sync_runs.sh later copies into runs/ in git.
#
#   cluster/capture_run.sh <RUN_ID> <exit code>
#
# Never edits a record that already exists for a finished run; a resumed run rewrites its own.
set -uo pipefail
source "$(cd "$(dirname "$0")" && pwd)/env.sh"

RUN_ID="$1"; RC="${2:-unknown}"
RUN_DIR="${STATE_DIR}/runs/${RUN_ID}"
REC="${STATE_DIR}/records/${RUN_ID}"
mkdir -p "${REC}"
# shellcheck disable=SC1091
[[ -f "${RUN_DIR}/record_meta.env" ]] && source "${RUN_DIR}/record_meta.env"

if [[ -f "${RUN_DIR}/params_test.yaml" ]]; then OUTDIR="${RUN_DIR}/results"; else OUTDIR="${STATE_DIR}/outputs/${RUN_ID}"; fi
PI="${OUTDIR}/pipeline_info"
newest() { ls -1t $1 2>/dev/null | head -1; }

# 1. The pipeline's own record, verbatim (newest set if the run was resumed).
f=$(newest "${PI}/params_*.json");          [[ -n "$f" ]] && cp "$f" "${REC}/params.json"
f=$(newest "${PI}/execution_trace_*.txt");  [[ -n "$f" ]] && cp "$f" "${REC}/execution_trace.txt"
f=$(newest "${PI}/*software*versions*.yml"); [[ -n "$f" ]] && cp "$f" "${REC}/software_versions.yml"
[[ -s "${RUN_DIR}/bco.json" ]] && cp "${RUN_DIR}/bco.json" "${REC}/"

# 2. Inputs as launched, with local paths turned back into the repository's placeholders.
if [[ -s "${RUN_DIR}/inputs/samplesheet.csv" ]]; then
  sed "s|${READS_DIR:-/nonexistent}|\${READS}|g" "${RUN_DIR}/inputs/samplesheet.csv" > "${REC}/samplesheet.csv"
fi
if [[ -s "${RUN_DIR}/inputs/params.yaml" ]]; then
  sed -e "s|${REPO_DIR}/studies/${STUDY:-_}/ref/|./ref/|g" -e "s|${STATE_DIR}|\${STATE_DIR}|g" \
      "${RUN_DIR}/inputs/params.yaml" > "${REC}/params_launched.yaml"
fi

# 3. Every attempt of this launch folder: command line, session ID, status (newest last).
( cd "${RUN_DIR}" && nextflow log -f 'start,duration,run_name,status,revision_id,session_id,command' -s $'\t' 2>/dev/null ) \
  | sed "s|${STATE_DIR}|\${STATE_DIR}|g" > "${REC}/nextflow_attempts.tsv"
last_cmd="$(tail -1 "${REC}/nextflow_attempts.tsv" | cut -f7)"
last_session="$(tail -1 "${REC}/nextflow_attempts.tsv" | cut -f6)"
last_revid="$(tail -1 "${REC}/nextflow_attempts.tsv" | cut -f5 | tr -d '[:space:]')"

# 4. Resources as Slurm accounted them.
SACCT=""
if [[ -n "${SLURM_JOB_ID:-}" ]]; then
  SACCT="$(sacct -j "${SLURM_JOB_ID}" -X -n -P -o Elapsed,TotalCPU,MaxRSS,AllocCPUS 2>/dev/null | head -1)"
fi

# 5. Checksums of every output file; the files themselves go to Zenodo, not git.
if [[ -d "${OUTDIR}" ]]; then
  ( cd "${OUTDIR}" && find . -type f ! -path './pipeline_info/*' -print0 | sort -z | xargs -0 -r sha256sum ) > "${REC}/outputs.sha256"
  du -sb "${OUTDIR}" | cut -f1 > "${REC}/.outdir_bytes"
fi

# 6. The small tables the paper's figures are built from, gzipped, so analysis/ never needs the
#    full outdir: fitness, raw and corrected counts, error rates, error spectra and signatures.
if [[ -d "${OUTDIR}" ]]; then
  ( cd "${OUTDIR}" && find . -type f \( -path './fitness/default_results/fitness_estimation.tsv' \
        -o -name 'variantCounts_filtered_by_library*.csv' -o -name 'seq_error_rate.csv' \
        -o -name 'fdm_rates*.csv' -o -name 'fdm_evidence_summary.csv' -o -name 'fdm_prior_fit.csv' \
        -o -name 'error_spectra.csv' -o -name 'error_signatures.csv' -o -name 'synonymous_wt.txt' \
        -o -name 'aa_seq.txt' \) -print ) | while read -r f; do
      mkdir -p "${REC}/tables/$(dirname "${f#./}")"
      gzip -c "${OUTDIR}/${f#./}" > "${REC}/tables/${f#./}.gz"
    done
fi

# 7. Last lines of the error log for a failed run (a failure with a reason is a result).
if [[ "${RC}" != "0" ]]; then
  errlog=$(newest "${RUN_DIR}/logs/*.err"); [[ -n "${errlog}" ]] && tail -50 "${errlog}" > "${REC}/error_tail.txt"
fi

q() { printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"; }
{
  echo "# Written by cluster/capture_run.sh. Do not edit; a correction is a new run."
  echo "run_id: $(q "${RUN_ID}")"
  echo "status: $([[ "${RC}" == "0" ]] && echo succeeded || echo failed)"
  echo "exit_code: $(q "${RC}")"
  echo "study: $(q "${STUDY:-}")"
  echo "samplesheet: $(q "${SHEET:-}")"
  echo "params_file: $(q "${PARAMS_REL:-}")"
  echo "arm: $(q "${ARM:-}")"
  echo "inputs_commit: $(q "${INPUTS_COMMIT:-}")"
  echo "pipeline:"
  echo "  repo: $(q "${PIPELINE}")"
  echo "  requested_revision: $(q "${PIPELINE_REV}")"
  echo "  resolved_commit: $(q "${last_revid}")"
  echo "nextflow_version: $(q "$(nextflow -version 2>/dev/null | sed -n 's/.*version \([0-9.]*\).*/\1/p' | head -1)")"
  echo "nextflow_session: $(q "${last_session}")"
  echo "command: $(q "${last_cmd}")"
  echo "submitted: $(q "${SUBMITTED:-}")"
  echo "submitted_by: $(q "${SUBMITTED_BY:-${USER}}")"
  echo "job_started: $(q "${JOB_STARTED:-}")"
  echo "job_ended: $(q "$(date -u +%Y-%m-%dT%H:%M:%SZ)")"
  echo "slurm_job_id: $(q "${SLURM_JOB_ID:-}")"
  echo "host: $(q "$(hostname)")"
  echo "slurm_accounting: $(q "${SACCT}")   # Elapsed|TotalCPU|MaxRSS|AllocCPUS, read inside the job: TotalCPU and MaxRSS are not final yet (per-task use is in execution_trace.txt)"
  echo "outdir_bytes: $(cat "${REC}/.outdir_bytes" 2>/dev/null || echo null)"
  echo "zenodo: null   # filled in when the outputs are archived"
} > "${REC}/run.yaml"
rm -f "${REC}/.outdir_bytes"
echo "Run record: ${REC}"
