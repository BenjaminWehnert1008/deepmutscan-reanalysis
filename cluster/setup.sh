#!/usr/bin/env bash
# One-time setup on nightingale: installs Nextflow ${NXF_VER} into ./env/bin and pulls the pipeline.
# Safe to re-run (e.g. after changing PIPELINE_REV in env.sh). Runs on the login shell; it is light.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/env.sh"

mkdir -p "${STATE_DIR}/env/bin" "${NXF_HOME}" "${NXF_SINGULARITY_CACHEDIR}" "${STATE_DIR}/runs"

# Java and Singularity are system installs on nightingale (no `module load` needed).
command -v java        >/dev/null || { echo "MISSING: java not on PATH" >&2; exit 1; }
command -v singularity >/dev/null || { echo "MISSING: singularity not on PATH" >&2; exit 1; }
echo "java:        $(java -version 2>&1 | head -1)"
echo "singularity: $(singularity --version)"

if [[ ! -x "${STATE_DIR}/env/bin/nextflow" ]]; then
  echo "Installing Nextflow ${NXF_VER} into ${STATE_DIR}/env/bin ..."
  ( cd "${STATE_DIR}/env/bin" && curl -fsSL https://get.nextflow.io | bash )
fi
nextflow -version | grep -i version

echo "Pulling ${PIPELINE} @ ${PIPELINE_REV} ..."
nextflow pull "${PIPELINE}" -r "${PIPELINE_REV}"

# provenance.config replaces the pipeline's plugin list, so the lock file must repeat it exactly.
want="$(nextflow config "${PIPELINE}" -r "${PIPELINE_REV}" 2>/dev/null | sed -n "s/^plugins = \[\(.*\)\]/\1/p" | tr -d "' " | tr ',' '\n' | sort)"
have="$(printf 'nf-schema@%s\nnf-co2footprint@%s\n' "${NFSCHEMA_VER}" "${NFCO2_VER}" | sort)"
if [[ "${want}" != "${have}" ]]; then
  echo "MISMATCH: the pipeline declares plugins [${want//$'\n'/ }] but pipeline.lock.yaml pins [${have//$'\n'/ }]." >&2
  echo "          Copy the pipeline's versions into pipeline.lock.yaml (plugins:) and commit." >&2
  exit 1
fi
echo "Plugins match the pipeline: ${want//$'\n'/ } (+ nf-prov@${NFPROV_VER})"

echo
echo "Setup done. Next: cluster/submit_run.sh --test   (small built-in test, also proves run capture)"
