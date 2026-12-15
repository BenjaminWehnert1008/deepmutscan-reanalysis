"""Extract part 2A (Fitness Scores) of eLife 56707 Supplementary file 2 to a TSV.

Usage: python3 -I extract_sf2a.py <xlsx> <out.tsv>
Row 1 of the sheet is a banner spanning the score columns, row 2 the real header; rows whose
`position` is not an integer are footer/legend rows and are dropped (counted on stderr).
"""
import sys, io
import openpyxl

wb = openpyxl.load_workbook(sys.argv[1], read_only=True, data_only=True)
ws = wb["SF2A Fitness Scores"]
rows = list(ws.iter_rows(values_only=True))
hdr = [str(h) for h in rows[1]]
n, bad = 0, 0
with io.open(sys.argv[2], "w", encoding="utf-8") as f:
    f.write("\t".join(hdr) + "\n")
    for r in rows[2:]:
        try:
            int(r[2])
        except (TypeError, ValueError):
            bad += 1
            continue
        f.write("\t".join("" if c is None else str(c) for c in r[:len(hdr)]) + "\n")
        n += 1
print("%d rows, %d non-data rows dropped" % (n, bad), file=sys.stderr)
