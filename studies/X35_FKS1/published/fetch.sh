#!/usr/bin/env bash
# X35 FKS1/FKS2 - the Landry lab's echinocandin-resistance deep mutational scan.
# Source: github.com/Landrylab/Durand_et_al_2026, post/classified/<STRAIN>_<LOCUS>/refined_classification.csv.
# The repository carries an MIT LICENSE ("Copyright (c) 2021, AUTHORS"), which covers code; the score
# tables are therefore fetched and checksummed rather than committed here, as for the other Landry-lab
# study in this repository (X9).
#
# Only four strain x locus combinations were deposited - BY4741 FKS1-HS1 and FKS1-HS2, R1158 FKS2-HS1 and
# FKS2-HS2 - plus BY4741 FKS1-HS3, which cannot be run (its layout rows collide). So the R1158 FKS1 and
# BY4741 FKS2 samplesheets have no published counterpart and are reported without a comparison.
#
# Column `s` is gyoza's fitness_T2, renamed in post/scripts/classify_variants.py: a selection coefficient
# from a standard log-ratio method. `aa_pos` is the Fks residue.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
base=https://raw.githubusercontent.com/Landrylab/Durand_et_al_2026/main/post/classified
for d in BY4741_FKS1-HS1 BY4741_FKS1-HS2 R1158_FKS2-HS1 R1158_FKS2-HS2; do
  curl -sSL -o "$here/${d}_refined_classification.csv" "$base/$d/refined_classification.csv"
done
sha256sum "$here"/*_refined_classification.csv
