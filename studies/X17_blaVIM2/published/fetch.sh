#!/usr/bin/env bash
# X17 blaVIM-2 - Chen JZ, Fowler DM, Tokuriki N. "Comprehensive exploration of the translocation,
# stability and substrate recognition requirements in VIM-2 metallo-beta-lactamase." eLife 2020;9:e56707,
# doi 10.7554/eLife.56707.
#
# Licence: CC BY 4.0 (PMC7308095 <permissions><license xlink:href="http://creativecommons.org/licenses/by/4.0/">,
# "permits unrestricted use and redistribution provided that the original author and source are credited"),
# so the extracted table IS committed, with this attribution.
#
# Source: Supplementary file 2, part 2A "Fitness Scores".
#   https://cdn.elifesciences.org/articles/56707/elife-56707-supp2-v2.xlsx
#   sha256 93643adf351bed52905e2c953dde29020978ca34f2197bb9784a495031344dcc
# This script re-derives published/X17_SF2A_fitness_scores.tsv from it (needs python3 + openpyxl).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
url=https://cdn.elifesciences.org/articles/56707/elife-56707-supp2-v2.xlsx
curl -sSL -o "$here/elife-56707-supp2-v2.xlsx" "$url"
got=$(sha256sum "$here/elife-56707-supp2-v2.xlsx" | cut -d' ' -f1)
[ "$got" = 93643adf351bed52905e2c953dde29020978ca34f2197bb9784a495031344dcc ] || echo "WARNING: xlsx sha256 is $got, not the recorded one" >&2
python3 -I "$here/extract_sf2a.py" "$here/elife-56707-supp2-v2.xlsx" "$here/X17_SF2A_fitness_scores.tsv"
