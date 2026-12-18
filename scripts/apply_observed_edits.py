"""Apply fixed SGE edits measured from the reads to a study's references and codon libraries.

Usage: python3 -I scripts/apply_observed_edits.py studies/<study>/ref/observed_fixed_edits.tsv

Each row sets base `pos` (1-based) of `fasta` from ref_before to ref_after; the script refuses a row whose
current base is not ref_before (so it is idempotent only by refusing, never by guessing). Every change
inside the reading frame must be synonymous, unless its decision says it "restores genome" (an earlier
patch that changed the amino acid and that no read carries); the codon library row of that codon is rebuilt as the new
wild-type codon plus its 9 single-nucleotide neighbours (the SNV design of these libraries).
Measurement: 15 Dec 2026 probes on nightingale (_probe/fixed_edits.py): frac_other = among input reads
carrying another change in the frame, the share carrying this one.
"""
import csv, io, json, os, sys
B = "TCAG"; AA = "FFLLSSSSYY**CC*WLLLLPPPPHHQQRRRRIIIMTTTTNNKKSSRRVVVVAAAADDEEGGGG"
CODE = {x + y + z: AA[16 * i + 4 * j + k] for i, x in enumerate(B) for j, y in enumerate(B) for k, z in enumerate(B)}
tsv = sys.argv[1]; sd = os.path.dirname(os.path.dirname(os.path.abspath(tsv)))
rows = list(csv.DictReader(io.open(tsv), delimiter="\t"))
def frame_and_lib(study, amp):
    if study == "D20_VHL":
        a = {r["amplicon"]: r for r in json.load(io.open(os.path.join(sd, "ref/D20_VHL_refs/D20_VHL_amplicons.json")))}[amp]
        return a["reading_frame"], "ref/D20_VHL_refs/codon_libraries/D20_VHL_%s_codons.csv" % amp
    a = {r["amplicon"]: r for r in json.load(io.open(os.path.join(sd, "ref/X47_BRCA1_refs/X47_BRCA1_regions.json")))}[amp]
    return a["reading_frame"], "ref/X47_BRCA1_refs/codon_libraries/X47_BRCA1_%s_codons.csv" % amp
for r in rows:
    fp = os.path.join(sd, r["fasta"]); lines = io.open(fp).read().split("\n")
    head, seq = lines[0], "".join(lines[1:]).strip()
    p = int(r["pos"])
    if seq[p - 1] != r["ref_before"]:
        sys.exit("%s pos %d is %s, expected %s" % (fp, p, seq[p - 1], r["ref_before"]))
    new = seq[:p - 1] + r["ref_after"] + seq[p:]
    rf, lib = frame_and_lib(r["study"], r["amplicon"]); a, z = map(int, rf.split("-"))
    if a <= p <= z:
        c = (p - a) // 3; cs = a - 1 + 3 * c
        old_c, new_c = seq[cs:cs + 3], new[cs:cs + 3]
        if CODE[old_c] != CODE[new_c] and "restores genome" not in r["decision"]:
            sys.exit("%s pos %d: %s>%s is not synonymous" % (fp, p, old_c, new_c))
        lp = os.path.join(sd, lib); L = list(csv.reader(io.open(lp)))
        nb = sorted({new_c} | {new_c[:i] + b + new_c[i + 1:] for i in range(3) for b in "ACGT"})
        for row in L[1:]:
            if int(row[0]) == c + 1:
                row[1:] = nb
        with io.open(lp, "w", newline="") as f: csv.writer(f, lineterminator="\n").writerows(L)
        print("%s codon %d %s>%s (%s), library row rebuilt" % (r["amplicon"], c + 1, old_c, new_c, CODE[new_c]))
    else:
        print("%s pos %d outside frame" % (r["amplicon"], p))
    io.open(fp, "w").write(head + " | observed_fixed_edits.tsv applied\n" + "\n".join(new[i:i + 60] for i in range(0, len(new), 60)) + "\n")
