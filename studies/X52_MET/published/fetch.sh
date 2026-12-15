#!/usr/bin/env bash
# X52 MET - the MET kinase-domain inhibitor DMS (Estevam et al.), Rosace scores.
# Source repository: github.com/fraser-lab/MET_kinase_Inhibitor_DMS, MIT licence ("Copyright (c) 2024
# Fraser Lab", LICENSE at the repository root), so the tables ARE committed next to this script; this
# script only re-fetches and checks them.
#
#   met_scores_unfiltered.tsv   the authors' MET_* libraries
#   ex14_scores_unfiltered.tsv  the authors' Ex14_* libraries
# Read by Data/MET_rosace_normalized.R (lines 55-64) as the unfiltered Rosace output.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
base=https://raw.githubusercontent.com/fraser-lab/MET_kinase_Inhibitor_DMS/main
for f in met_scores_unfiltered.tsv ex14_scores_unfiltered.tsv; do
  curl -sSL -o "$here/$f" "$base/$f"
done
cd "$here" && sha256sum -c SHA256SUMS
