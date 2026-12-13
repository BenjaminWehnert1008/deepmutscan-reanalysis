"""Usage: python3 -I scripts/check_samplesheets.py [samplesheets_dir]

Replicate the pipeline's own samplesheet validation (dev 382a91a) over every sheet on disk.

Checks, each with its source:
  A schema_input.json  "required": [...,"file1","file2"]            -> file2 must be present
  B utils_...:323      file1 and file2 are the same file            -> error
  C utils_...:313-331  a FASTQ used by more than one library        -> error   (id = sample_type_replicate_pe)
  D utils_...:282-285  input and output replicate numbers must match (sorted lists equal) under --fitness
  E utils_...:289-299  --error_correction wildtype needs exactly one wildtype row
  F validateSamplesheet one biological sample per run
  G schema_input.json  uniqueEntries ["sample","type","replicate"]
"""
import csv, io, os, glob, collections

import sys
ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "samplesheets")
sheets = sorted([s for s in glob.glob(os.path.join(ROOT,"**","*.csv"),recursive=True) if "_pre_" not in s])
print("samplesheets found:", len(sheets))

bad = 0
for path in sheets:
    rows = []
    with io.open(path, encoding="utf-8", errors="replace") as fh:
        rdr = csv.DictReader(fh)
        cols = rdr.fieldnames or []
        for r in rdr:
            rows.append(r)
    rel = os.path.relpath(path, ROOT)
    problems = []
    need = {"sample", "type", "replicate", "file1", "file2"}
    missing = need - set(c.strip() for c in cols if c)
    if missing:
        problems.append("A missing column(s): %s  (cols=%s)" % (",".join(sorted(missing)), cols))
    else:
        per_file = collections.defaultdict(list)
        ids = []
        for r in rows:
            mid = "%s_%s_%s_pe" % (r["sample"], r["type"], r["replicate"])
            ids.append((r["sample"], r["type"], r["replicate"]))
            f1, f2 = (r["file1"] or "").strip(), (r["file2"] or "").strip()
            if not f2:
                problems.append("A row %s has no file2" % mid)
            if f1 and f1 == f2:
                problems.append("B row %s: file1 == file2 (%s)" % (mid, os.path.basename(f1)))
            for f in (f1, f2):
                if f:
                    per_file[os.path.basename(f)].append(mid)
        for f, who in sorted(per_file.items()):
            u = sorted(set(who))
            if len(u) > 1:
                problems.append("C %s is used by %d libraries (%s)" % (f, len(u), ", ".join(u)))
        samples = sorted(set(r["sample"] for r in rows))
        if len(samples) > 1:
            problems.append("F %d biological samples in one sheet (%s)" % (len(samples), ", ".join(samples)))
        dup = [k for k, v in collections.Counter(ids).items() if v > 1]
        if dup:
            problems.append("G duplicate sample/type/replicate: %s" % dup)
        inr = sorted(r["replicate"] for r in rows if r["type"] == "input")
        outr = sorted(r["replicate"] for r in rows if r["type"] == "output")
        if inr != outr:
            problems.append("D --fitness: input reps %s != output reps %s" % (inr, outr))
        nwt = sum(1 for r in rows if r["type"] == "wildtype")
        if nwt > 1:
            problems.append("E %d wildtype rows (max 1)" % nwt)
    if problems:
        bad += 1
        print("\n--- %s  (%d rows) ---" % (rel, len(rows)))
        for p in problems:
            print("    " + p)

print("\n%d of %d sheets would be rejected by the pipeline as written." % (bad, len(sheets)))
