#!/usr/bin/env bash
# Published function scores for X47 BRCA1 (Dace et al. 2026 Nat Genet, doi 10.1038/s41588-026-02832-3):
# phoebedace/BRCA1_SGE_HAP1_HMEC data_for_plots/{HAP1,HMEC}_variants_unfiltered.csv, MIT licence,
# commit 37fc69b72d583f271052f70f340d2b3862420f5a (read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
C=37fc69b72d583f271052f70f340d2b3862420f5a
for f in HAP1_variants_unfiltered.csv HMEC_variants_unfiltered.csv; do
  curl -fsS -o "$f" "https://raw.githubusercontent.com/phoebedace/BRCA1_SGE_HAP1_HMEC/$C/data_for_plots/$f"; done
sha256sum -c SHA256SUMS
