#!/usr/bin/env bash
# Submit one re-analysis run from a CLEAN checkout of this repository, so the run record can
# name the commit that holds its exact inputs.
#
#   cluster/submit_run.sh <study folder> <sheet.csv> <params.yaml> <arm> [sbatch args...]
#   cluster/submit_run.sh --test                                  (the pipeline's built-in test)
#
#   <study folder>  e.g. X25_UBE2I_SUMO1 (under studies/)
#   <sheet.csv>     file name under studies/<study>/samplesheets/
#   <params.yaml>   file name under studies/<study>/params/ (a final params file, never the stub)
#   <arm>           what distinguishes this run of the sheet: fd, none, sens-mincounts50, negctl-<name>
#
# Reads come from ${READS_DIR:-~/deepmutscan_repro/reads/<study>}, named <RUN>_1/_2.fastq.gz.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/env.sh"

die() { echo "REFUSED: $*" >&2; exit 1; }
cd "${REPO_DIR}"
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || die "uncommitted changes in ${REPO_DIR}; commit them first so the run names its inputs"
INPUTS_COMMIT="$(git rev-parse HEAD)"
PIN="${PIPELINE_REV:0:12}"
TS="$(date -u +%Y%m%dT%H%M%S)"

if [[ "${1:-}" == "--test" ]]; then
  shift
  RUN_ID="selftest__${PIN}__test__${TS}"
  STUDY=""; SHEET=""; PARAMS_REL=""; ARM="test"; PARAMS="test"
else
  [[ $# -ge 4 ]] || { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
  STUDY="$1"; SHEET="$2"; PARAMS_REL="$3"; ARM="$4"; shift 4
  PARAMS=""   # set to the rendered params file below
  [[ "${ARM}" =~ ^[A-Za-z0-9-]+$ ]] || die "arm may only contain letters, digits and -"
  SD="${REPO_DIR}/studies/${STUDY}"
  [[ -s "${SD}/samplesheets/${SHEET}" ]] || die "no samplesheet ${SD}/samplesheets/${SHEET}"
  [[ -s "${SD}/params/${PARAMS_REL}" ]] || die "no params file ${SD}/params/${PARAMS_REL}"
  [[ "${PARAMS_REL}" != "stub.params.yaml" ]] || die "the stub is not a final params file"
  grep -v '^\s*#' "${SD}/params/${PARAMS_REL}" | grep -q 'FILL_ME' && die "FILL_ME left in ${PARAMS_REL}"
  READS_DIR="${READS_DIR:-${HOME}/deepmutscan_repro/reads/${STUDY}}"
  RUN_ID="${SHEET%.csv}__${PIN}__${ARM}__${TS}"
fi

STAGE="${STATE_DIR}/runs/${RUN_ID}/inputs"
mkdir -p "${STAGE}"
cat > "${STATE_DIR}/runs/${RUN_ID}/record_meta.env" <<META
RUN_ID=${RUN_ID}
STUDY=${STUDY}
SHEET=${SHEET}
PARAMS_REL=${PARAMS_REL}
ARM=${ARM}
INPUTS_COMMIT=${INPUTS_COMMIT}
PIPELINE_REV=${PIPELINE_REV}
READS_DIR=${READS_DIR:-}
SUBMITTED=$(date -u +%Y-%m-%dT%H:%M:%SZ)
SUBMITTED_BY=${USER}
META

if [[ "${PARAMS}" != "test" ]]; then
  # Render the committed inputs into absolute paths: ${READS} -> READS_DIR, ./ref/ -> the study's ref/.
  sed "s|\${READS}|${READS_DIR}|g" "${SD}/samplesheets/${SHEET}" > "${STAGE}/samplesheet.csv"
  while IFS=, read -r _ _ _ f1 f2; do
    [[ "${f1}" == "file1" ]] && continue
    for f in "${f1}" "${f2}"; do [[ -s "${f}" ]] || die "read file missing: ${f}"; done
  done < "${STAGE}/samplesheet.csv"
  OUTDIR="${STATE_DIR}/outputs/${RUN_ID}"
  sed -e "s|\./ref/|${SD}/ref/|g" \
      -e "s|^input:.*|input: \"${STAGE}/samplesheet.csv\"|" \
      -e "s|^outdir:.*|outdir: \"${OUTDIR}\"|" "${SD}/params/${PARAMS_REL}" > "${STAGE}/params.yaml"
  grep -q '^input:' "${STAGE}/params.yaml"  || echo "input: \"${STAGE}/samplesheet.csv\"" >> "${STAGE}/params.yaml"
  grep -q '^outdir:' "${STAGE}/params.yaml" || echo "outdir: \"${OUTDIR}\"" >> "${STAGE}/params.yaml"
  PARAMS="${STAGE}/params.yaml"
fi

"${KIT_DIR}/submit.sh" "${RUN_ID}" "${PARAMS}" "$@"
echo "Run ID: ${RUN_ID}"
