#!/usr/bin/env bash
# D16 TP53 - Kotler E et al. "A Systematic p53 Mutation Library Links Differential Functional Impact to
# Cancer Mutation Pattern and Evolutionary Conservation." Molecular Cell 71(1):178-190 (2018),
# doi 10.1016/j.molcel.2018.06.012.
# MaveDB urn:mavedb:00000059-a-1 ("p53 variant effect measured by cell growth"), CC0, committed here.
# Its RFS is "the median of the enrichment/depletion ratio at each time point" after normalising each
# sub-library so that the mean synonymous value matches across sub-libraries (score set methodText).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
curl -sSL -o "$here/urn_mavedb_00000059-a-1.csv" https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000059-a-1/scores
cd "$here" && sha256sum -c SHA256SUMS
