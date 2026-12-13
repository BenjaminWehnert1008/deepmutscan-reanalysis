#!/usr/bin/env bash
# Re-launch a recorded run from the exact inputs it used.
#
#   cluster/reproduce.sh runs/<RUN_ID> [sbatch args...]
#
# Checks out the run's inputs_commit in a temporary worktree and submits the same samplesheet and
# params under arm "reproduce". The pipeline revision is the one pinned at that commit.
set -euo pipefail
REC="$1"; shift
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
get() { sed -n "s/^$1: *\"\{0,1\}\([^\"]*\)\"\{0,1\}.*/\1/p" "${REC}/run.yaml" | head -1; }
COMMIT="$(get inputs_commit)"; STUDY="$(get study)"; SHEET="$(get samplesheet)"; PARAMS="$(get params_file)"
[[ -n "${COMMIT}" && -n "${STUDY}" ]] || { echo "run.yaml lacks inputs_commit or study" >&2; exit 1; }
WT="${HOME}/deepmutscan_repro/worktrees/${COMMIT:0:12}"
[[ -d "${WT}" ]] || git -C "${REPO_DIR}" worktree add --detach "${WT}" "${COMMIT}"
exec "${WT}/cluster/submit_run.sh" "${STUDY}" "${SHEET}" "${PARAMS}" reproduce "$@"
