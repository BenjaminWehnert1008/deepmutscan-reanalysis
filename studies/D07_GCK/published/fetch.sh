#!/usr/bin/env bash
# Published scores for D07 GCK abundance (Gersing et al. 2024 Genome Biol), MaveDB urn:mavedb:00000096-b-1, licence CC0
# (MaveDB API /api/v1/score-sets/urn:mavedb:00000096-b-1, field license, read 2026-12-14).
set -euo pipefail
cd "$(dirname "$0")"
curl -fsS -o mavedb_00000096-b-1_scores.csv "https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00000096-b-1/scores"
sha256sum -c SHA256SUMS
