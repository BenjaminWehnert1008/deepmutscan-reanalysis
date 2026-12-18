#!/usr/bin/env bash
# Published X9 PjDHFR scores (Rouleau et al. 2024 PLOS Genet, doi:10.1371/journal.pgen.1011252):
# the authors' per-codon long-form dataframes from github.com/Landrylab/Rouleau_et_al_2024, commit
# cd3d70b4768eae8cc0e80584b0c827520c953f2f. The repository carries NO licence file (checked 15 Dec 2026), so the files are
# NOT committed; run this script from studies/X9_PjDHFR/published/, then check SHA256SUMS.
# MTX4 = IC75 and MTX20 = IC90 (Read_processing_analysis/Read_processing_PjDHFR-DMS.py:268).
set -euo pipefail
cd "$(dirname "$0")"
C=cd3d70b4768eae8cc0e80584b0c827520c953f2f
for f in total_DMSO_longform_CoS_t15.csv total_MTX4_longform_CoS_t15.csv total_MTX20_longform_CoS_t15.csv; do
  curl -fsSL -o "$f" "https://raw.githubusercontent.com/Landrylab/Rouleau_et_al_2024/$C/Longform_dataframes/$f"
done
shasum -a 256 -c SHA256SUMS 2>/dev/null || sha256sum -c SHA256SUMS
