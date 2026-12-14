#!/usr/bin/env bash
# Published D09_amiE fitness scores (Wrenbeck et al.), Figshare doi:10.6084/m9.figshare.3505901.v2,
# one file per substrate. The Figshare API (https://api.figshare.com/v2/articles/3505901, checked
# 14 Dec 2026) states no licence (license: null), so the files are NOT committed; run this script
# from studies/D09_amiE/published/ to fetch them, then check them with `shasum -a 256 -c SHA256SUMS`.
set -euo pipefail
cd "$(dirname "$0")"
curl -fsSL -o amiESelectionFitnessData_Acetamide.txt      https://ndownloader.figshare.com/files/7337543
curl -fsSL -o amiESelectionFitnessData_Isobutyramide.txt  https://ndownloader.figshare.com/files/7337546
curl -fsSL -o amiESelectionFitnessData_Propionamide.txt   https://ndownloader.figshare.com/files/7337549
shasum -a 256 -c SHA256SUMS
