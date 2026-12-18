#!/usr/bin/env bash
# Published scores for D17 BRCA1 (Findlay et al. 2018 Nature), normalised SGE scores across all 13 exons, MaveDB urn:mavedb:00000097-0-2, licence CC0
# (MaveDB API /api/v1/score-sets/urn:mavedb:00000097-0-2, field license, read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
curl -fsS -o mavedb_00000097-0-2_scores.csv "https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000097-0-2/scores"
sha256sum -c SHA256SUMS
