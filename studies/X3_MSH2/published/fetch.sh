#!/usr/bin/env bash
# Published LoF scores for X3 MSH2 (Jia et al. 2021 AJHG), MaveDB urn:mavedb:00000050-a-1, licence CC0
# (MaveDB API /api/v1/score-sets/urn:mavedb:00000050-a-1, field license, read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
curl -fsS -o mavedb_00000050-a-1_scores.csv "https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000050-a-1/scores"
sha256sum -c SHA256SUMS
