#!/usr/bin/env bash
# Submit one nf-core/deepmutscan run to Slurm on nightingale.
#
#   ./submit.sh <run_name> <params.yaml>         your own data
#   ./submit.sh <run_name> test                  the pipeline's small built-in test
#   ./submit.sh <run_name> <params.yaml> --cpus-per-task=16 --mem=48gb   (extra args go to sbatch)
#
# Re-submitting with the same run_name resumes that run (same launch dir and work dir).
# Logs: runs/<run_name>/logs/<jobname>_<jobid>.out/.err
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/env.sh"

usage() { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
[[ $# -ge 2 ]] || usage
RUN_NAME="$1"; PARAMS="$2"; shift 2

[[ "${RUN_NAME}" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "run_name may only contain letters, digits, . _ -" >&2; exit 1; }
if [[ "${PARAMS}" != "test" ]]; then
  [[ -s "${PARAMS}" ]] || { echo "MISSING: params file ${PARAMS}" >&2; exit 1; }
  PARAMS="$(readlink -f "${PARAMS}")"
fi
[[ -x "${STATE_DIR}/env/bin/nextflow" ]] || { echo "Run ./setup.sh first." >&2; exit 1; }

# CPUs this job asks for: --cpus-per-task / -c from the extra args, else the sbatch default.
req=$(sed -n 's/^#SBATCH --cpus-per-task=\([0-9]*\).*/\1/p' "${KIT_DIR}/run_deepmutscan.sbatch")
args=("$@")
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    --cpus-per-task=*) req="${args[i]#*=}" ;;
    --cpus-per-task|-c) req="${args[i+1]}" ;;
    -c[0-9]*) req="${args[i]#-c}" ;;
  esac
done

# House rule: never more than 64 CPUs in parallel on nightingale, counting your running AND queued jobs.
used=$(squeue -h -u "${USER}" -t RUNNING,PENDING -o '%C' | awk '{s += $1} END {print s + 0}')
if (( used + req > MAX_CPUS_TOTAL )); then
  echo "REFUSED: you already have ${used} CPUs running/queued; ${req} more would exceed ${MAX_CPUS_TOTAL}." >&2
  echo "         Wait for a job to finish (squeue -u ${USER}) or ask for fewer: --cpus-per-task=N --mem=..." >&2
  exit 1
fi

LOGS="${STATE_DIR}/runs/${RUN_NAME}/logs"
mkdir -p "${LOGS}"   # slurmd opens .out/.err before the script runs, so this must exist now
sbatch --job-name="dms_${RUN_NAME}" \
       --output="${LOGS}/%x_%j.out" \
       --error="${LOGS}/%x_%j.err" \
       --export="ALL,KIT_DIR=${KIT_DIR},RUN_NAME=${RUN_NAME},PARAMS=${PARAMS}" \
       "$@" \
       "${KIT_DIR}/run_deepmutscan.sbatch"
echo "Logs: ${LOGS}"
