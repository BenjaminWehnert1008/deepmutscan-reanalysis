#!/usr/bin/env bash
# X33 PALB2 exon 10 SGE - same publication (doi 10.1038/s41467-025-67252-z).
# MaveDB urn:mavedb:00001278-b-1, licence CC0, so the table is committed next to this script.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
curl -sSL -o "$here/urn_mavedb_00001278-b-1.csv" https://api.mavedb.org/api/v1/score-sets/urn:mavedb:00001278-b-1/scores
cd "$here" && sha256sum urn_mavedb_00001278-b-1.csv > SHA256SUMS && cat SHA256SUMS
