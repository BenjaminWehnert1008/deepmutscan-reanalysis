#!/usr/bin/env bash
# Run on a machine that can `ssh nightingale` and push to GitHub (Benni's Mac). Copies new run
# records from nightingale into runs/ on a new branch and pushes it, ready for a pull request.
#
#   cluster/sync_runs.sh [remote state dir, default ~/deepmutscan_repro/state]
set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE_STATE="${1:-deepmutscan_repro/state}"
cd "${REPO_DIR}"
git fetch -q origin main && git checkout -q -B "runs/$(date -u +%Y%m%dT%H%M%S)" origin/main
rsync -a --ignore-existing "nightingale:${REMOTE_STATE}/records/" runs/
if [[ -z "$(git status --porcelain runs/)" ]]; then echo "No new run records."; exit 0; fi
git add runs/
git commit -q -m "Add run records synced from nightingale"
git push -q -u origin HEAD
echo "Pushed $(git rev-parse --abbrev-ref HEAD); open a pull request for it."
