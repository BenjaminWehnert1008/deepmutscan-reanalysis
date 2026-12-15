#!/usr/bin/env bash
# X18 PYL1 - the Lehner lab's PYL1 dose-response deep mutational scan, MaveDB score sets.
# Licence CC BY 4.0 (every score set's `license.shortName`), so the tables ARE committed.
#
# Twelve GluePCA (binding) conditions of the main (+)-ABA dose series, and two abundancePCA
# (stability) conditions. Each file is the score set's own scores endpoint, unchanged.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
api=https://api.mavedb.org/api/v1/score-sets
for urn in 00001287-a-1 00001288-a-1 00001289-a-1 00001290-a-1 00001291-a-1 00001292-a-1 \
           00001293-a-1 00001294-a-1 00001295-a-1 00001296-a-1 00001297-a-1 00001298-a-1 \
           00001299-a-1 00001300-a-1; do
  curl -sSL -o "$here/urn_mavedb_$urn.csv" "$api/urn:mavedb:$urn/scores"
  echo "$urn $(wc -l < "$here/urn_mavedb_$urn.csv") lines"
done
sha256sum "$here"/urn_mavedb_*.csv > "$here/SHA256SUMS"
