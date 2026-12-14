#!/usr/bin/env bash
# Published scores for X25 UBE2I DMS-TileSeq (Weile et al. 2017 Mol Syst Biol), MaveDB urn:mavedb:00000001-a-3, licence CC0
# (MaveDB API /api/v1/score-sets/urn:mavedb:00000001-a-3, field license, read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
curl -fsS -o mavedb_00000001-a-3_scores.csv "https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000001-a-3/scores"
sha256sum -c SHA256SUMS
