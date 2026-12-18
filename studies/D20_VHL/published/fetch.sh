#!/usr/bin/env bash
# Published scores for D20 VHL SGE (Buckley et al. 2024 Nat Genet), MaveDB urn:mavedb:00000675-a-1, licence CC BY 4.0
# (MaveDB API /api/v1/score-sets/urn:mavedb:00000675-a-1, field license, read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
curl -fsS -o mavedb_00000675-a-1_scores.csv "https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000675-a-1/scores"
sha256sum -c SHA256SUMS
