#!/bin/bash
#SBATCH --partition=local                # nightingale's only partition (the node itself)
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=32               # max 64 (house rule); nightingale.config follows this value
#SBATCH --mem=96gb                       # nightingale.config follows this value too
#SBATCH --time=72:00:00                  # safety net only; the partition has no time limit

# Do not sbatch this file directly: use ./submit.sh <run_name> <params.yaml|test>, which sets
# KIT_DIR, RUN_NAME and PARAMS, the log paths, and checks the 64-CPU limit.
set -euo pipefail

: "${KIT_DIR:?submit with ./submit.sh, not sbatch}"
: "${RUN_NAME:?submit with ./submit.sh, not sbatch}"
: "${PARAMS:?submit with ./submit.sh, not sbatch}"
source "${KIT_DIR}/env.sh"

# Write the run record whatever happens below (success, failure, scancel). capture_run.sh
# never fails the job; a run without a record is caught later by CI.
JOB_STARTED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
export JOB_STARTED
trap 'rc=$?; "${KIT_DIR}/capture_run.sh" "${RUN_NAME}" "${rc}" || echo "capture_run.sh failed" >&2' EXIT

RUN_DIR="${STATE_DIR}/runs/${RUN_NAME}"            # launch dir: .nextflow history (for -resume), .nextflow.log
WORKDIR="/tmp/${USER}/nf_work/${RUN_NAME}"       # intermediate files on the node's fast local disk
MIN_TMP_GB="${MIN_TMP_GB:-100}"                  # a full-size GID1A run peaks at ~200 GB; raise for big data

command -v nextflow >/dev/null || { echo "MISSING: nextflow; run ./setup.sh first" >&2; exit 1; }
mkdir -p "${RUN_DIR}" "${WORKDIR}" "${NXF_SINGULARITY_CACHEDIR}"

avail_gb=$(df -BG --output=avail /tmp | tail -1 | tr -dc '0-9')
echo "/tmp free at start: ${avail_gb} GB"
if [[ "${avail_gb}" -lt "${MIN_TMP_GB}" ]]; then
  echo "ABORT: only ${avail_gb} GB free on /tmp (need ${MIN_TMP_GB}). Check: du -sh /tmp/*/nf_work/*" >&2
  exit 1
fi

cd "${RUN_DIR}"
export PROV_FILE="${RUN_DIR}/bco.json"   # nf-prov output (BioCompute Object), read by capture_run.sh
if [[ "${PARAMS}" == "test" ]]; then
  # Built-in small test (GID1A subsample from nf-core/test-datasets); only the outdir comes from us.
  PROFILE="test,singularity"
  PARAMS_FILE="${RUN_DIR}/params_test.yaml"
  printf 'outdir: "%s"\n' "${RUN_DIR}/results" > "${PARAMS_FILE}"
else
  PROFILE="singularity"
  PARAMS_FILE="${PARAMS}"
fi
cp "${PARAMS_FILE}" "${RUN_DIR}/params_used.yaml" 2>/dev/null || true

echo "pipeline: ${PIPELINE} @ ${PIPELINE_REV}"
echo "params:   ${PARAMS_FILE}"
echo "workdir:  ${WORKDIR}"
echo "cpus/mem: ${SLURM_CPUS_PER_TASK:-?} CPUs / $(( ${SLURM_MEM_PER_NODE:-0} / 1024 )) GB"
nextflow -version | grep -i version

nextflow run "${PIPELINE}" \
    -r "${PIPELINE_REV}" \
    -profile "${PROFILE}" \
    -c "${KIT_DIR}/nightingale.config" \
    -c "${KIT_DIR}/provenance.config" \
    -params-file "${PARAMS_FILE}" \
    -work-dir "${WORKDIR}" \
    -resume
