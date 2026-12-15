#!/usr/bin/env bash
# D19 BRCA2 - Huang H, Hu C, et al., last author Couch FJ. "Functional evaluation and clinical
# classification of BRCA2 variants." Nature 638(8050):528-537, doi 10.1038/s41586-024-08388-8.
# MaveDB urn:mavedb:00001225-a-1, licence CC0, so the table is committed next to this script.
#
# Why this score set and not urn:mavedb:00001279-a-1, which is the same study deposited again: 00001225's
# scale is the one the paper reports. Classified against our own references, its synonymous median is
# +0.149 and its nonsense median -0.849, i.e. the published silent +0.15 / nonsense -0.85 anchors;
# 00001279 gives +0.226 and -1.252 on the same variants.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
curl -sSL -o "$here/urn_mavedb_00001225-a-1.csv" https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00001225-a-1/scores
cd "$here" && sha256sum -c SHA256SUMS
