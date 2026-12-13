# Sourced by every script in cluster/. The pipeline pin is read from ../pipeline.lock.yaml, never
# written here. Do not run this file directly; `source cluster/env.sh` for the same environment.

KIT_DIR="${KIT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"   # this cluster/ folder
REPO_DIR="$(cd "${KIT_DIR}/.." && pwd)"                                # the repository clone
export KIT_DIR REPO_DIR

# Large, per-user state lives OUTSIDE the repository: Nextflow, containers, launch folders.
export STATE_DIR="${STATE_DIR:-${HOME}/deepmutscan_repro/state}"

_lock() { sed -n "/^$1:/,/^[a-z]/p" "${REPO_DIR}/pipeline.lock.yaml" | sed -n "s/^  $2: *\([^ #]*\).*/\1/p" | head -1; }
export PIPELINE="$(_lock pipeline repo)"
_tag="$(_lock pipeline tag)"
# A released tag wins over the commit; until then the dev commit is used (runs are provisional).
if [[ -n "${_tag}" && "${_tag}" != "null" ]]; then export PIPELINE_REV="${_tag}"; else export PIPELINE_REV="$(_lock pipeline commit)"; fi
export NXF_VER="$(_lock nextflow version)"
export NFPROV_VER="$(_lock plugins nf-prov)"
export NFSCHEMA_VER="$(_lock plugins nf-schema)"        # the pipeline's own plugins: see pipeline.lock.yaml
export NFCO2_VER="$(_lock plugins nf-co2footprint)"

export NXF_HOME="${STATE_DIR}/env/nxf_home"                    # Nextflow runtime, plugins, pulled pipelines
export NXF_SINGULARITY_CACHEDIR="${STATE_DIR}/env/singularity"  # container images, reused by every run
export NXF_OPTS='-Xms1g -Xmx4g'
export NXF_ANSI_LOG=false
export PATH="${STATE_DIR}/env/bin:${PATH}"

# Hard house rule: never more than 64 CPUs in parallel on nightingale (all your jobs together).
export MAX_CPUS_TOTAL=64
