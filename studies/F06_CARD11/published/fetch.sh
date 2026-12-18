#!/usr/bin/env bash
# F06 CARD11 - Meitlis et al., the saturation genome editing screen of CARD11 in Jurkat cells.
# Published scores: Cell Press supplementary tables, "Table S1" (mmc2, ibrutinib arm) and "Table S2"
# (mmc3, DMSO arm). Cell Press supplementary files carry the publisher's own terms, so they are NOT
# redistributable here and NOT committed; both the workbooks and comparison/published_mapped/F06_CARD11.tsv
# are gitignored.
#
# They are also not fetchable from a cloud session (the Cell Press host is not reachable), so this script
# copies the two workbooks that were downloaded for this project on 22 Nov 2026 and live in the shared
# project files. The F06 report therefore has to be rendered where those files are, not on the Mac.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
src="${F06_TABLES_DIR:-/mnt/project-files/dms-datasets/ref}"
for f in F06-TableS1_mmc2.xlsx F06-TableS2_mmc3.xlsx; do
  if [ ! -f "$src/$f" ]; then
    echo "missing $src/$f - download it from the paper's supplementary files, or set F06_TABLES_DIR" >&2
    exit 1
  fi
  cp "$src/$f" "$here/$f"
done
sha256sum "$here"/F06-TableS*.xlsx
