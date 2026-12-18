#!/usr/bin/env bash
# X32 APH(3')-II — Melnikov et al. 2014, Nucleic Acids Research 42(14):e112, doi 10.1093/nar/gku511.
#
# NOT COMMITTED, deliberately. The article and its Supplementary Data are CC BY-NC 3.0 (PMC4132701
# <permissions><license xlink:href="http://creativecommons.org/licenses/by-nc/3.0/">), and this
# repository publishes its results under CC BY 4.0, which an NC table cannot be folded into. So the
# published scores are fetched, checksummed and used, and never redistributed from here.
#
# Source: one zip, "Supplementary Data", linked from the article page
#   https://academic.oup.com/nar/article/42/14/e112/1282567   (file gku511_Supplementary_Data.zip)
# OUP serves it behind a signed query string, so it cannot be curl'd: download it in a browser once,
# then point this script at it.
#
#   X32_SUPP_ZIP=/path/to/gku511_Supplementary_Data.zip bash studies/X32_APH3II/published/fetch.sh
#
# In the cloud container the dossier copy is the default:
#   /mnt/project-files/dms-datasets/ref/X32-gku511_Supplementary_Data.zip
#   sha256 7035162b6ef2d597014d22da90b7c1963c517d2a80ebf5c2d7cd7b9bbd01a182
#
# What it extracts: the 60 "Supplementary Data 2 - Unpacked/*.aadiff.txt" files, one per sequenced
# library, plus 00README.txt. Per that README, each holds "the observed change in the frequency of each
# non-WT amino acid at each position after one selection", Delta-[AA], with its BHY-corrected p-value.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
zip="${X32_SUPP_ZIP:-/mnt/project-files/dms-datasets/ref/X32-gku511_Supplementary_Data.zip}"
[ -f "$zip" ] || { echo "supplementary zip not found: $zip  (set X32_SUPP_ZIP)" >&2; exit 1; }
sha=$(sha256sum "$zip" | cut -d' ' -f1)
[ "$sha" = 7035162b6ef2d597014d22da90b7c1963c517d2a80ebf5c2d7cd7b9bbd01a182 ] \
  || echo "WARNING: zip sha256 is $sha, not the recorded one" >&2
mkdir -p "$here/aadiff"
unzip -o -j -q "$zip" "Supplementary Data 2 - Unpacked/*.aadiff.txt" "Supplementary Data 2 - Unpacked/00README.txt" -d "$here/aadiff"
ls "$here/aadiff" | grep -c aadiff.txt | xargs echo "aadiff files:"
