"""Map each study's published variant scores onto the pipeline's coordinates.

Usage: python3 -I scripts/map_published.py <study folder> [...]
Output: comparison/published_mapped/<study>.tsv with one row per published variant that falls inside a
reading frame the pipeline scores:
    unit  pos  wt_aa  mut_aa  variant  score  score_rep1  score_rep2
unit = the samplesheet target (amplicon / tile set) the pipeline scores it in; pos = codon index in that
run's --reading_frame (1-based), exactly the `pos` column of fitness_estimation.tsv. SNV-level published
scores keep one row per SNV; the report aggregates them per amino-acid change.
Every mapping translates the variant against the study's own --fasta and drops it (counted on stderr)
if the published reference base does not match the reference, so a wrong offset cannot pass silently.
"""
import csv, io, json, math, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CODE = {}
b = "TCAG"
aas = "FFLLSSSSYY**CC*WLLLLPPPPHHQQRRRRIIIMTTTTNNKKSSRRVVVVAAAADDEEGGGG"
for i, x in enumerate(b):
    for j, y in enumerate(b):
        for k, z in enumerate(b):
            CODE[x + y + z] = aas[16 * i + 4 * j + k]
AA3 = {"Ala": "A", "Arg": "R", "Asn": "N", "Asp": "D", "Cys": "C", "Gln": "Q", "Glu": "E", "Gly": "G", "His": "H",
       "Ile": "I", "Leu": "L", "Lys": "K", "Met": "M", "Phe": "F", "Pro": "P", "Ser": "S", "Thr": "T", "Trp": "W",
       "Tyr": "Y", "Val": "V", "Ter": "*"}
COMP = str.maketrans("ACGT", "TGCA")

def fasta(p):
    return "".join(l.strip() for l in io.open(p) if not l.startswith(">")).upper()

def tsv(p):
    return list(csv.DictReader(io.open(p, encoding="utf-8"), delimiter="\t"))

def mavedb(p):
    return list(csv.DictReader(io.open(p, encoding="utf-8")))

def snv_to_aa(ref, rf_start, amp_pos, ref_base, alt_base):
    """amp_pos 1-based in ref (transcript orientation). Returns (pos, wt_aa, mut_aa) or None."""
    if ref[amp_pos - 1] != ref_base:
        return "mismatch"
    off = amp_pos - rf_start
    cod = off // 3 + 1
    cs = rf_start - 1 + 3 * (cod - 1)
    c = ref[cs:cs + 3]
    m = c[:off % 3] + alt_base + c[off % 3 + 1:]
    return cod, CODE[c], CODE[m]

def write(study, rows, dropped):
    out = os.path.join(ROOT, "comparison", "published_mapped", study + ".tsv")
    with io.open(out, "w") as f:
        f.write("unit\tpos\twt_aa\tmut_aa\tvariant\tscore\tscore_rep1\tscore_rep2\n")
        for r in rows:
            f.write("\t".join(str(x) for x in r) + "\n")
    print(study, len(rows), "mapped;", dropped, file=sys.stderr)

def protein_level(study, table, unit, n_codons):
    rows, drop = [], {"no_protein": 0, "outside": 0, "other": 0}
    for r in mavedb(table):
        m = re.match(r"^p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2}|=)$", r["hgvs_pro"] or "")
        if not m:
            drop["no_protein" if r["hgvs_pro"] in ("", "NA") else "other"] += 1; continue
        wt, pos, mut = AA3[m.group(1)], int(m.group(2)), m.group(3)
        mut = wt if mut == "=" else AA3[mut]
        if pos > n_codons: drop["outside"] += 1; continue
        rows.append((unit, pos, wt, mut, r["hgvs_pro"], r["score"], "NA", "NA"))
    return rows, drop

def check_wt(study, rows, ref, rf):
    a = int(rf.split("-")[0])
    bad = sum(1 for u, pos, wt, *_ in rows if CODE[ref[a - 1 + 3 * (pos - 1):a + 2 + 3 * (pos - 1)]] != wt)
    if bad: sys.exit("%s: %d published wild-type residues disagree with the reference" % (study, bad))

for study in sys.argv[1:]:
    sd = os.path.join(ROOT, "studies", study)
    if study == "D07_GCK":
        ref = fasta(os.path.join(sd, "ref/D07_GCK_refs/D07_GCK_yeastopt_attB.fa"))
        rows, drop = protein_level(study, os.path.join(sd, "published/mavedb_00000096-b-1_scores.csv"), "GCK", 465)
        check_wt(study, rows, ref, "16-1410"); write(study, rows, drop)
    elif study == "X25_UBE2I_SUMO1":
        ref = fasta(os.path.join(sd, "ref/X44_Four_proteins_refs/X44_UBE2I_template_published.fa"))
        rows, drop = protein_level(study, os.path.join(sd, "published/mavedb_00000001-a-3_scores.csv"), "UBE2I", 159)
        check_wt(study, rows, ref, "182-658"); write(study, rows, drop)
    elif study in ("D17_BRCA1", "D20_VHL"):
        if study == "D17_BRCA1":
            tg = list(csv.DictReader(io.open(os.path.join(sd, "ref/D17_BRCA1_refs/D17_target_frames.tsv")), delimiter="\t"))
            units = []
            for t in tg:
                c0 = int(re.match(r"c\.(\d+)", t["cds_c"]).group(1))
                units.append((t["target"], fasta(os.path.join(sd, "ref/D17_BRCA1_refs", t["fasta"])), t["reading_frame"], c0))
            table = os.path.join(sd, "published/mavedb_00000097-0-2_scores.csv"); reps = ("score_rep1", "score_rep2")
        else:
            am = json.load(io.open(os.path.join(sd, "ref/D20_VHL_refs/D20_VHL_amplicons.json")))
            units = [(a["amplicon"], fasta(os.path.join(sd, "ref/D20_VHL_refs/D20_VHL_%s.fa" % a["amplicon"])),
                      a["reading_frame"], 3 * (a["res_start"] - 1) + 1) for a in am if a.get("coding")]
            table = os.path.join(sd, "published/mavedb_00000675-a-1_scores.csv"); reps = (None, None)
            # three published conditions (MaveDB methodText): score = DAB-treated HAP1 (the main score),
            # score_no_DAB, score_HAP1-HIF1A-KO; one unit per (condition, amplicon)
            CONDS = (("", "score"), ("noDAB:", "score_no_DAB"), ("HIF1AKO:", "score_HAP1-HIF1A-KO"))
        rows, drop = [], {"not_snv_or_noncoding": 0, "outside_frames": 0, "mismatch": 0}
        for r in mavedb(table):
            m = re.match(r"^(?:[\w.]+:)?c\.(\d+)([ACGT])>([ACGT])$", r["hgvs_nt"] or "")
            if not m: drop["not_snv_or_noncoding"] += 1; continue
            c, rb, ab = int(m.group(1)), m.group(2), m.group(3)
            hit = False
            for name, ref, rf, c0 in units:
                a, z = map(int, rf.split("-"))
                ap = a + (c - c0)
                if a <= ap <= z:
                    res = snv_to_aa(ref, a, ap, rb, ab)
                    if res == "mismatch": drop["mismatch"] += 1; hit = True; continue
                    pos, wt, mu = res
                    for pre, col in (CONDS if study == "D20_VHL" else (("", "score"),)):
                        if r.get(col, "NA") in ("NA", ""): continue
                        rows.append((pre + name, pos, wt, mu, r["hgvs_nt"], r[col],
                                     r.get(reps[0], "NA") if reps[0] else "NA", r.get(reps[1], "NA") if reps[1] else "NA"))
                    hit = True
            if not hit: drop["outside_frames"] += 1
        write(study, rows, drop)
    elif study == "X47_BRCA1":
        gpath = os.path.join(sd, "published", "hg38_chr17_43040001-43130000.txt")
        g = io.open(gpath).read().strip(); g0 = 43040001
        am = json.load(io.open(os.path.join(sd, "ref/X47_BRCA1_refs/X47_BRCA1_regions.json")))
        units = []
        for a in am:
            ref = fasta(os.path.join(sd, "ref/X47_BRCA1_refs", a["fasta"]))
            rc = ref.translate(COMP)[::-1]          # genomic + strand
            # locate by 30-mers along the amplicon (a patched PPE base can break one); the offsets
            # implied by the unique hits must all agree, and at most 5 bases may differ overall
            offs = set()
            for k in range(0, len(rc) - 30, 15):
                h = [m.start() for m in re.finditer("(?=%s)" % rc[k:k + 30], g)]
                if len(h) == 1: offs.add(h[0] - k)
            if len(offs) != 1:
                sys.exit("X47: cannot place %s on hg38 (%s)" % (a["amplicon"], offs))
            hits = [offs.pop()]
            if sum(x != y for x, y in zip(rc, g[hits[0]:hits[0] + len(rc)])) > 5:
                sys.exit("X47: %s differs from hg38 at more than 5 bases" % a["amplicon"])
            gstart = g0 + hits[0]                     # hg38 coordinate of rc[0] = ref[-1]
            units.append((a["amplicon"], ref, a["reading_frame"], gstart, len(ref), a["region"]))
        rows, drop = [], {"outside_frames": 0, "mismatch": 0, "no_score": 0}
        for cell, fname in (("HAP1", "HAP1_variants_unfiltered.csv"), ("HMEC", "HMEC_variants_unfiltered.csv")):
            for r in csv.DictReader(io.open(os.path.join(sd, "published", fname))):
                gp = int(r["hg38"]); hit = False
                for name, ref, rf, gs, L, region in units:
                    ap = L - (gp - gs)                # transcript-orientation position in ref
                    a, z = map(int, rf.split("-"))
                    if a <= ap <= z and 1 <= gp - gs + 1 <= L:
                        res = snv_to_aa(ref, a, ap, r["Ref"].translate(COMP), r["Alt"].translate(COMP))
                        hit = True
                        if res == "mismatch": drop["mismatch"] += 1; continue
                        pos, wt, mu = res
                        s1, s2 = r["r1_function_score"], r["r2_function_score"]
                        try: sc = (float(s1) + float(s2)) / 2
                        except ValueError: drop["no_score"] += 1; continue
                        rows.append((cell + ":" + name, pos, wt, mu, "hg38:%d%s>%s" % (gp, r["Ref"], r["Alt"]), sc, s1, s2))
                if not hit: drop["outside_frames"] += 1
        write(study, rows, drop)
    elif study == "X9_PjDHFR":
        # The authors' long-form per-codon tables, one per condition (fetch.sh). `position` is the paper
        # residue (ORF M = 1); the pipeline's codon 1 of a fragment is residue 2 / 74 / 146, so
        # pos = position - offset. Unit = fragment x condition, matching one samplesheet each.
        ref = fasta(os.path.join(sd, "ref/X9-ref_pAG416-GPD-PjDHFR.fa"))
        off = {"F1": 1, "F2": 73, "F3": 145}; frame = {"F1": 28, "F2": 244, "F3": 460}
        rows, drop = [], {"outside_fragment": 0, "no_score": 0}
        for cond, f in (("DMSO", "total_DMSO_longform_CoS_t15.csv"), ("IC75", "total_MTX4_longform_CoS_t15.csv"),
                        ("IC90", "total_MTX20_longform_CoS_t15.csv")):
            path = os.path.join(sd, "published", f)
            if not os.path.exists(path): sys.exit("run studies/X9_PjDHFR/published/fetch.sh first")
            for r in csv.DictReader(io.open(path, encoding="utf-8")):
                fr = r["fragment"]; pos = int(r["position"]) - off[fr]
                if pos < 1 or 3 * pos > (643 if fr == "F3" else 460 if fr == "F2" else 244) - frame[fr] + 2:
                    drop["outside_fragment"] += 1; continue
                if r["median_CoS"] in ("", "NA"): drop["no_score"] += 1; continue
                wt = CODE[ref[frame[fr] - 1 + 3 * (pos - 1):frame[fr] + 2 + 3 * (pos - 1)]]
                if wt != r["aa_WT"]: sys.exit("X9 %s residue %s: reference %s, published %s" % (fr, r["position"], wt, r["aa_WT"]))
                rows.append(("%s_%s" % (fr, cond), pos, wt, r["aa_mut"], "%s%s%s" % (r["aa_WT"], r["position"], r["aa_mut"]),
                             r["median_CoS"], "NA", "NA"))
        write(study, rows, drop)
    elif study in ("X33_PALB2_main", "X33_PALB2_exon10"):
        # MaveDB CC0 score sets of doi 10.1038/s41467-025-67252-z: 00001278-a-1 for the six main
        # site-saturation libraries and 00001278-b-1 for the exon-10 SGE. hgvs_pro positions are PALB2
        # residues of the 1,186-aa protein.
        # Unit = one samplesheet (one library / one treatment). The pipeline's codon 1 in each amplicon
        # is the residue named in that reference's own FASTA header (PALB2_residues=...), and every
        # published wild-type residue is re-checked against the reference codon.
        # The published table aggregates all synonymous variants of a library into one `p.=` row with no
        # position (stub note 6), so synonymous variants cannot be compared one by one here; those rows
        # are counted as no_position.
        if study == "X33_PALB2_exon10":
            table = os.path.join(sd, "published", "urn_mavedb_00001278-b-1.csv")
            refs = {s: (fasta(os.path.join(sd, "ref/X33_PALB2/sge/X33_PALB2_exon10_SGE_asbuilt.fa")), 42, 999)
                    for s in sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv"))}
        else:
            table = os.path.join(sd, "published", "urn_mavedb_00001278-a-1.csv")
            refs = {}
            for sh in sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv")):
                lib = re.sub(r"^X33_PALB2_", "", sh).replace("-library-", "-").replace("-library", "")
                path = os.path.join(sd, "ref/X33_PALB2/main_screens/X33_PALB2_%s.fa" % lib)
                h = io.open(path).readline()
                rf = int(re.search(r"reading_frame=(\d+)-", h).group(1))
                first = int(re.search(r"PALB2_residues=(\d+)-", h).group(1))
                refs[sh] = (fasta(path), rf, first - 1)
        if not os.path.exists(table): sys.exit("run %s/published/fetch.sh first" % study)
        rows, drop = [], {"no_position": 0, "outside_amplicon": 0, "no_score": 0, "other": 0}
        pub = mavedb(table)
        for sh, (ref, rf, off) in refs.items():
            unit = re.sub(r"^X33_PALB2_", "", sh)
            for r in pub:
                m = re.match(r"^p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2})$", r["hgvs_pro"] or "")
                if not m:
                    if sh == list(refs)[0]:
                        drop["no_position" if (r["hgvs_pro"] or "").strip() in ("p.=", "", "NA") else "other"] += 1
                    continue
                wt, res, mut = AA3[m.group(1)], int(m.group(2)), AA3[m.group(3)]
                pos = res - off
                if pos < 1 or rf + 2 + 3 * (pos - 1) > len(ref):
                    if sh == list(refs)[0]: drop["outside_amplicon"] += 1
                    continue
                cod = ref[rf - 1 + 3 * (pos - 1):rf + 2 + 3 * (pos - 1)]
                if CODE[cod] != wt:
                    sys.exit("%s %s residue %d: reference %s, published %s" % (study, sh, res, CODE[cod], wt))
                if r["score"] in ("", "NA"):
                    if sh == list(refs)[0]: drop["no_score"] += 1
                    continue
                rows.append((unit, pos, wt, mut, r["hgvs_pro"], r["score"], "NA", "NA"))
        write(study, rows, drop)
    elif study == "D16_TP53":
        # MaveDB urn:mavedb:00000059-a-1 (CC0), published/fetch.sh: the authors' RFS, "the median of the
        # enrichment/depletion ratio at each time point" after normalising each sub-library so the mean
        # synonymous value matches across sub-libraries (score set methodText).
        # hgvs_pro numbers the DNA-binding domain from 1, so p53 residue = published position + 101;
        # verified against the four padded references with 0 mismatches in 6,518 placements.
        # Only the H1299 time-course sheets are compared: the stub's own rule is to keep the HCT116 2D,
        # 3D, time-course and in-vivo arms as their own runs and never mix them with the H1299 series,
        # which is what the published RFS measures.
        OFF = {"A": 101, "B": 149, "C": 197, "D": 245}
        FR = {"A": 57, "B": 54, "C": 56, "D": 57}
        refs = {k: fasta(os.path.join(sd, "ref/refs_padded/TP53_DBD_%s_padded.fa" % k)) for k in OFF}
        sheets = sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv"))
        units = []
        for sh in sheets:
            if "_H1299_TC_" not in sh:
                continue
            units.append((re.sub(r"^D16_", "", sh), re.search(r"_DBD([ABCD])_", sh).group(1)))
        path = os.path.join(sd, "published", "urn_mavedb_00000059-a-1.csv")
        if not os.path.exists(path): sys.exit("run studies/D16_TP53/published/fetch.sh first")
        rows, drop = [], {"not_a_substitution": 0, "outside_sub_library": 0, "no_score": 0}
        pub = mavedb(path)
        for unit, k in units:
            ref, rf, off = refs[k], FR[k], OFF[k]
            for r in pub:
                m = re.match(r"^p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2}|=)$", r["hgvs_pro"] or "")
                if not m:
                    if unit == units[0][0]: drop["not_a_substitution"] += 1
                    continue
                wt, res = AA3[m.group(1)], int(m.group(2)) + 101
                mut = wt if m.group(3) == "=" else AA3[m.group(3)]
                pos = res - off
                if pos < 1 or rf + 2 + 3 * (pos - 1) > len(ref):
                    continue
                cod = ref[rf - 1 + 3 * (pos - 1):rf + 2 + 3 * (pos - 1)]
                if CODE[cod] != wt:
                    sys.exit("D16 %s residue %d: reference %s, published %s" % (k, res, CODE[cod], wt))
                if r["score"] in ("", "NA"):
                    if unit == units[0][0]: drop["no_score"] += 1
                    continue
                rows.append((unit, pos, wt, mut, "p.%s%d%s" % (wt, res, mut), r["score"], "NA", "NA"))
        write(study, rows, drop)
    elif study == "D19_BRCA2":
        # MaveDB urn:mavedb:00001225-a-1 (CC0), published/fetch.sh. hgvs_nt holds ENST00000380152.8 `c.`
        # coordinates, one row per nucleotide variant, with no protein annotation - so each coding SNV is
        # translated here against the region's own reference.
        # A variant's region is the one whose CDS_range_ENST00000380152 contains its c. position
        # (ref/D19-per_region_fasta_and_reading_frame.tsv); the amplicon position is then
        # reading_frame_start + (c.pos - c.start), the reading frame beginning exactly at c.start.
        # Unit = one samplesheet. Several samplesheets target the same region (different guides, and the
        # library-to-D14 and D5-to-D14 comparisons), and each is compared with that region's scores.
        # Intronic rows (c.####+n / -n) carry no codon and are dropped; so are the few SNVs at a
        # PAM-protection position, where the published reference base is the genome base and ours is the
        # edit the reads carry - those variants cannot be called in this data at all.
        regs = tsv(os.path.join(sd, "ref/D19-per_region_fasta_and_reading_frame.tsv"))
        reg = {}
        for r in regs:
            a, b2 = [int(x) for x in r["CDS_range_ENST00000380152"].replace("c.", "").split("-")]
            f = os.path.join(sd, "ref/D19_BRCA2_refs/per_region/D19_BRCA2_%s.fa" % r["region"])
            rf = int(re.search(r"reading_frame=(\d+)-", io.open(f).readline()).group(1))
            reg[r["region"]] = (a, b2, fasta(f), rf)
        sheets = sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv"))
        by_region = {}
        for sh in sheets:
            k = re.match(r"^D19_(E\d+[NC]?)(?:NEW|_NEW|_Cas9)", sh).group(1)
            by_region.setdefault(k, []).append(re.sub(r"^D19_", "", sh))
        path = os.path.join(sd, "published", "urn_mavedb_00001225-a-1.csv")
        if not os.path.exists(path): sys.exit("run studies/D19_BRCA2/published/fetch.sh first")
        rows, drop = [], {"intronic_or_not_snv": 0, "outside_every_region": 0, "pam_protection_site": 0, "no_score": 0}
        for r in mavedb(path):
            m = re.search(r"c\.(\d+)([ACGT])>([ACGT])$", r["hgvs_nt"] or "")
            if not m: drop["intronic_or_not_snv"] += 1; continue
            cpos, rb, ab = int(m.group(1)), m.group(2), m.group(3)
            hit = [(k, v) for k, v in reg.items() if v[0] <= cpos <= v[1]]
            if not hit: drop["outside_every_region"] += 1; continue
            k, (a, b2, ref, rf) = hit[0]
            res = snv_to_aa(ref, rf, rf + (cpos - a), rb, ab)
            if res == "mismatch": drop["pam_protection_site"] += 1; continue
            if r["score"] in ("", "NA"): drop["no_score"] += 1; continue
            pos, wt, mut = res
            for unit in by_region.get(k, []):
                rows.append((unit, pos, wt, mut, "c.%d%s>%s" % (cpos, rb, ab), r["score"], "NA", "NA"))
        write(study, rows, drop)
    elif study == "X52_MET":
        # The authors' unfiltered Rosace scores, published/fetch.sh (MIT). One row per variant per drug:
        # `key` is the drug (DMSO, Crizo, Camp, Tepo, Savo, Glu, NVP, Mere, Cabo, Gle, A458, Tiv),
        # `position` runs 1-287 and is the pipeline's codon index directly - the authors add 1058 to it
        # to get the MET residue (Data/Met_Inhibitor_V1.Rmd:182) and the pipeline's frame 122-982 starts
        # at MET 1059. Verified here: all 3,246 synonymous rows' `mutation` equals the reference residue
        # at that codon, 0 mismatches. `type` nonsense is written as mutation X.
        #
        # The two tables are joined to the samplesheets by the authors' own labels - met_scores to the
        # MET_* libraries and ex14_scores to the Ex14_* libraries, the same names they used on the SRA
        # samples. Which construct each label denotes is documented inconsistently in their repositories
        # (Data/MET_inhibitor_DMS_replicates_corr.R:14-15 marks ex14 as "+Ex14" and met as "-Ex14", while
        # the other repository's README crosses its own file names), but that ambiguity is about naming
        # the construct, not about which table belongs to which library. See NOTES.md.
        rows, drop = [], {"no_score": 0}
        ref = fasta(os.path.join(sd, "ref/X52_MET_refs/X52_MET_construct.fa"))
        for bg, f in (("MET", "met_scores_unfiltered.tsv"), ("Ex14", "ex14_scores_unfiltered.tsv")):
            path = os.path.join(sd, "published", f)
            if not os.path.exists(path): sys.exit("run studies/X52_MET/published/fetch.sh first")
            for r in csv.DictReader(io.open(path, encoding="utf-8"), delimiter="\t"):
                pos = int(r["position"]); wt = CODE[ref[121 + 3 * (pos - 1):124 + 3 * (pos - 1)]]
                mut = "*" if r["mutation"] == "X" else r["mutation"]
                if r["type"] == "synonymous":
                    if mut != wt: sys.exit("X52 %s codon %d: reference %s, published synonymous %s" % (bg, pos, wt, mut))
                if r["mean"] in ("", "NA"): drop["no_score"] += 1; continue
                rows.append(("%s_%s" % (bg, r["key"]), pos, wt, mut, "%s%d%s" % (wt, pos + 1058, mut),
                             r["mean"], "NA", "NA"))
        write(study, rows, drop)
    elif study == "X18_PYL1":
        # MaveDB score sets (CC BY 4.0), published/fetch.sh: twelve GluePCA (binding) conditions of the
        # main (+)-ABA dose series and two abundancePCA (stability) conditions. hgvs_pro positions are
        # PYL1 residues of the authors' own target sequence (221 aa, MANSESSSS...).
        # Unit = assay x concentration, so a unit's blocks are averaged by the report. The pipeline's
        # codon 1 in a block's frame is the residue below: every block's translated frame was located in
        # that target protein and each match is unique (blocks cover residues 33-78, 79-124, 125-170,
        # 171-209; GluePCA block 5 covers 118-149 and overlaps blocks 2 and 3).
        OFF = {"block1": 32, "block2": 78, "block3": 124, "block4": 170, "block5": 117}
        GLUE = {"0.000uM": "00001287-a-1", "0.009uM": "00001298-a-1", "0.032uM": "00001293-a-1",
                "0.111uM": "00001288-a-1", "0.389uM": "00001294-a-1", "1.360uM": "00001289-a-1",
                "4.760uM": "00001295-a-1", "16.660uM": "00001290-a-1", "58.309uM": "00001296-a-1",
                "204.082uM": "00001291-a-1", "714.286uM": "00001297-a-1", "2500uM": "00001292-a-1"}
        APCA = {"0uM": "00001299-a-1", "250uM": "00001300-a-1"}
        refs = {}
        for bl, off in OFF.items():
            f = os.path.join(sd, "ref/X18_PYL1_refs/X18_PYL1_GluePCA_%s.fa" % bl)
            h = io.open(f).readline(); rf = re.search(r"reading_frame=(\d+)-(\d+)", h)
            refs[bl] = (fasta(f), int(rf.group(1)), off)
        # A unit is one samplesheet: assay x block x concentration. It is NOT pooled over blocks,
        # because two blocks give the same residue different codon indices and a (pos, wt, mut) key could
        # then collide between blocks within one unit.
        # GluePCA block 5 has its own, finer dose series; only its 0 pM and 2500 uM points are also
        # conditions of the deposited main series, so only those two are compared (NOTES.md).
        BLOCKS = {"GluePCA": ["block1", "block2", "block3", "block4"],
                  "abundancePCA": ["block1", "block2", "block3", "block4"]}
        B5 = {"0.000uM": "0pM", "2500uM": "2500uM"}
        rows, drop = [], {"no_protein": 0, "no_score": 0, "outside_every_block": 0}
        for arm, table in (("GluePCA", GLUE), ("abundancePCA", APCA)):
            for conc, urn in sorted(table.items()):
                path = os.path.join(sd, "published", "urn_mavedb_%s.csv" % urn)
                if not os.path.exists(path): sys.exit("run studies/X18_PYL1/published/fetch.sh first")
                targets = [(bl, "%s_%s_%s" % (arm, bl, conc)) for bl in BLOCKS[arm]]
                if arm == "GluePCA" and conc in B5:
                    targets.append(("block5", "GluePCA_block5_%s" % B5[conc]))
                for r in csv.DictReader(io.open(path, encoding="utf-8")):
                    m = re.match(r"^p\.([A-Z][a-z]{2})(\d+)([A-Z][a-z]{2}|=)$", r["hgvs_pro"] or "")
                    if not m: drop["no_protein"] += 1; continue
                    wt, res = AA3[m.group(1)], int(m.group(2))
                    mut = wt if m.group(3) == "=" else AA3[m.group(3)]
                    if r["score"] in ("", "NA"): drop["no_score"] += 1; continue
                    hit = False
                    for bl, unit in targets:
                        ref, rf, off = refs[bl]
                        pos = res - off
                        if pos < 1 or rf + 2 + 3 * (pos - 1) > len(ref): continue
                        cod = ref[rf - 1 + 3 * (pos - 1):rf + 2 + 3 * (pos - 1)]
                        if CODE[cod] != wt:
                            sys.exit("X18 %s residue %d: reference %s, published %s" % (bl, res, CODE[cod], wt))
                        rows.append((unit, pos, wt, mut, "p.%s%d%s" % (wt, res, mut), r["score"], "NA", "NA"))
                        hit = True
                    if not hit: drop["outside_every_block"] += 1
        out = rows
        write(study, out, drop)
    elif study == "X17_blaVIM2":
        # published/X17_SF2A_fitness_scores.tsv, part 2A of eLife 56707 Supplementary file 2 (CC BY 4.0;
        # published/fetch.sh re-derives it). One row per amino-acid change, `position` = VIM-2 residue
        # (ORF codon number, the start Met = 1), one score column per condition and a _SD beside it.
        # `identity` is var or syn; a syn row carries variant residue == wild-type residue.
        #
        # Unit = one samplesheet, group x condition. A published row is assigned to the group whose
        # PIPELINE reading frame contains its residue, not to the authors' own `group` column: the two
        # differ by exactly one codon at every junction (the authors' groups are residues 1-38, 39-77,
        # 78-116, 117-155, 156-194, 195-233, 234-266, while the frames tile codons 1-39, 40-78, ...),
        # because their amplicons overlap at the boundary and they assigned each residue to one group.
        # Mapping by frame keeps every comparison within the run that actually scored the codon; the
        # junction codons are simply compared in the neighbouring group's run.
        COND = {"amp128_25C": "128ug/mL_AMP_25C", "amp16_25C": "16ug/mL_AMP_25C", "amp2_25C": "2ug/mL_AMP_25C",
                "amp128_37C": "128ug/mL_AMP_37C", "amp16_37C": "16ug/mL_AMP_37C", "amp2_37C": "2ug/mL_AMP_37C",
                "ctx4_37C": "4ug/mL_CTX_37C", "ctx0.5_37C": "0.5ug/mL_CTX_37C", "mem0.031_37C": "0.031ug/mL_MEM_37C"}
        FRAME = {"G1": 1, "G2": 118, "G3": 235, "G4": 352, "G5": 469, "G6": 586, "G7": 703}
        LAST = {"G1": 117, "G2": 234, "G3": 351, "G4": 468, "G5": 585, "G6": 702, "G7": 804}
        path = os.path.join(sd, "published", "X17_SF2A_fitness_scores.tsv")
        if not os.path.exists(path): sys.exit("run studies/X17_blaVIM2/published/fetch.sh first")
        ref = fasta(os.path.join(sd, "ref/X17_blaVIM2_refs/X17_blaVIM2_ORF.fa"))
        rows, drop = [], {"no_score": 0, "outside_every_frame": 0}
        # The published table numbers residues by canonical VIM-2 (UniProt Q9K2N0, which begins MFKLL)
        # while the authors' construct carries an extra Gly after the start Met (MGFKLL), so published
        # position p is reference residue p + 1 for p >= 2 and the start Met is 1 in both. Checked for
        # every row against the reference translation below; reference residue 2 has no published score.
        for r in csv.DictReader(io.open(path, encoding="utf-8"), delimiter="\t"):
            p0 = int(r["position"]); res = 1 if p0 == 1 else p0 + 1
            wt = r["wt residue"]; mut = r["variant residue"]
            if CODE[ref[3 * (res - 1):3 * res]] != wt:
                sys.exit("X17 residue %d: reference %s, published %s" % (res, CODE[ref[3 * (res - 1):3 * res]], wt))
            g = [k for k in FRAME if FRAME[k] <= 3 * res - 2 and 3 * res <= LAST[k]]
            if not g: drop["outside_every_frame"] += 1; continue
            g = g[0]; pos = res - (FRAME[g] - 1) // 3
            for cond, col in COND.items():
                v = r[col].strip()
                if v == "": drop["no_score"] += 1; continue
                rows.append(("%s_%s" % (g, cond), pos, wt, mut, "%s%d%s" % (wt, p0, mut), "%.4f" % float(v), "NA", "NA"))
        write(study, rows, drop)
    elif study == "X32_APH3II":
        # Supplementary Data 2, one `<library>.aadiff.txt` per sequenced library (published/fetch.sh).
        # Its 00README.txt, verbatim: "*.aadiff.txt: Tab-delimited text files containing the observed
        # change in the frequency of each non-WT amino acid at each position after one selection:
        # Delta-[AA]: (# of [AA])/(# of all amino acids)". The matched input library is the denominator,
        # so Delta-AA = 1 means unchanged. Layout: line 1 the library name, then a `Position` row
        # (1..264, the ORF codon number, which with --reading_frame 1-795 IS the pipeline's pos), a
        # `Wild-type` row, 20 `Delta-<AA>` rows and 20 `P(...)` rows.
        # Score written here is log10(Delta-AA): the authors themselves correlate "log10-transformed dAA
        # values" (Results, Figure 2), and the scale is a ratio of ratios, asymmetric about 1.
        # Unit = one samplesheet. Replicate 1 is library L1 (input KKA2_Bkg1), replicate 2 is L2 (Bkg2);
        # for the primary sheets those come from selection rounds S1/S2 and for the
        # `_S3S4_secondselection` sheets from S3/S4 (00README: the amikacin WT MIC was revised from
        # 2.5 to 10 ug/mL and the selection repeated). S3 kanamycin has no L2 counterpart.
        # Position 1 (the start Met) was not mutagenised and its row is all 1.0000 placeholders.
        d = os.path.join(sd, "published", "aadiff")
        if not os.path.isdir(d): sys.exit("run studies/X32_APH3II/published/fetch.sh first")
        def aadiff(lib):
            path = os.path.join(d, lib + ".aadiff.txt")
            if not os.path.exists(path): return None
            tab = [l.rstrip("\n").split("\t") for l in io.open(path, encoding="utf-8")]
            head = {r[0]: r[1:] for r in tab[1:]}
            return head
        DIL = {"1to1": "11", "1to2": "12", "1to4": "14", "1to8": "18", "1to16": "116", "1to32": "132"}
        ref = fasta(os.path.join(sd, "ref/X32_APH3II_refs/X32_APH3II_ORF.fa"))
        rows, drop = [], {"placeholder": 0, "wild_type_row": 0, "position_1": 0, "no_library": 0}
        for sheet in sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv")):
            m = re.match(r"^X32_APH3II_([A-Za-z0-9]+)_(1to\d+)(_S3S4_secondselection)?$", sheet)
            if not m: sys.exit("X32: cannot read drug/dilution from " + sheet)
            drug, dil, second = m.group(1), DIL[m.group(2)], bool(m.group(3))
            unit = sheet[len("X32_APH3II_"):]
            libs = [("KKA2_S%d_%s%s_L1" % (3 if second else 1, drug, dil), 0),
                    ("KKA2_S%d_%s%s_L2" % (4 if second else 2, drug, dil), 1)]
            tabs = [(aadiff(l), i) for l, i in libs]
            if all(t is None for t, _ in tabs): drop["no_library"] += 1; continue
            t0 = next(t for t, _ in tabs if t is not None)
            wtrow = t0["Wild-type"]
            for col in range(len(t0["Position"])):
                pos = int(t0["Position"][col])
                if pos == 1: drop["position_1"] += 1; continue
                wt = wtrow[col]
                if CODE[ref[3 * (pos - 1):3 * pos]] != wt:
                    sys.exit("X32 position %d: reference %s, published %s" % (pos, CODE[ref[3 * (pos - 1):3 * pos]], wt))
                for mut in "ACDEFGHIKLMNPQRSTVWY":
                    if mut == wt: drop["wild_type_row"] += 1; continue
                    vals = ["NA", "NA"]
                    for t, i in tabs:
                        if t is None: continue
                        v = t["Delta-" + mut][col].strip()
                        if v == "1.0000" or float(v) <= 0: continue   # not measured / placeholder
                        vals[i] = "%.4f" % math.log10(float(v))
                    got = [float(v) for v in vals if v != "NA"]
                    if not got: drop["placeholder"] += 1; continue
                    rows.append((unit, pos, wt, mut, "%s%d%s" % (wt, pos, mut),
                                 "%.4f" % (sum(got) / len(got)), vals[0], vals[1]))
        write(study, rows, drop)
    elif study == "X35_FKS1":
        # github.com/Landrylab/Durand_et_al_2026, post/classified/<STRAIN>_<LOCUS>/refined_classification.csv
        # (published/fetch.sh; repo licence is MIT and covers the code, so the tables are fetch-only and
        # the mapped file is gitignored). Column `s` is gyoza's selection coefficient, renamed from
        # fitness_T2 in post/scripts/classify_variants.py; min_s/max_s are its bounds across replicates,
        # not per-replicate scores, so the per-replicate columns stay NA.
        # Only four of the five hotspots were deposited classified: BY4741 FKS1-HS1 / FKS1-HS2 and
        # R1158 FKS2-HS1 / FKS2-HS2 return 200, the other four strain x locus combinations 404. So the
        # R1158_FKS1_* (10 sheets) and BY4741_FKS2_* (2) runs have no published counterpart and are run
        # but not compared; FKS1-HS3 cannot be run at all (single-end reads).
        # Paper residue = codon index in --reading_frame + Pos_start - 1 (ref/X35_FKS_refs/README.md),
        # so pos = aa_pos - (Pos_start - 1). Every wt_aa is checked against the reference translation.
        # Nham_aa == 0 rows are the wild type itself (aa_pos "not-applicable") and are dropped.
        POS0 = {("BY4741", "FKS1_HS1"): 639, ("BY4741", "FKS1_HS2"): 1353,
                ("R1158", "FKS2_HS1"): 659, ("R1158", "FKS2_HS2"): 1372}
        rows, drop = [], {"wild_type_row": 0, "outside_window": 0, "no_score": 0}
        for (strain, locus), p0 in sorted(POS0.items()):
            path = os.path.join(sd, "published", "%s_%s_refined_classification.csv"
                                % (strain, locus.replace("_", "-")))
            if not os.path.exists(path):
                sys.exit("run studies/X35_FKS1/published/fetch.sh first")
            ref = fasta(os.path.join(sd, "ref/X35_FKS_refs/X35_%s_sacCer3.fa" % locus))
            rf = int(io.open(os.path.join(sd, "params",
                     "X35_%s_%s_none__none.yaml" % (strain, locus))).read()
                     .split('reading_frame: "')[1].split("-")[0])
            for r in mavedb(path):
                if r["Nham_aa"] == "0" or r["aa_pos"] == "not-applicable":
                    drop["wild_type_row"] += 1
                    continue
                pos = int(r["aa_pos"]) - (p0 - 1)
                cs = rf - 1 + 3 * (pos - 1)
                if pos < 1 or cs + 3 > len(ref):
                    drop["outside_window"] += 1
                    continue
                wt = CODE[ref[cs:cs + 3]]
                if wt != r["wt_aa"]:
                    sys.exit("X35 %s %s residue %s: reference %s, published %s"
                             % (strain, locus, r["aa_pos"], wt, r["wt_aa"]))
                if r["s"] in ("", "NA", "NaN"):
                    drop["no_score"] += 1
                    continue
                unit = "%s_%s_%s" % (strain, locus, r["compound"])
                rows.append((unit, pos, wt, r["alt_aa"],
                             "%s%s%s" % (wt, r["aa_pos"], r["alt_aa"]), "%.4f" % float(r["s"]), "NA", "NA"))
        write(study, rows, drop)
    elif study == "F06_CARD11":
        # Cell Press supplementary tables, fetched by published/fetch.sh and never committed: "Table S1"
        # (mmc2) is the IBRUTINIB arm and "Table S2" (mmc3) the DMSO arm - the project's own normalisation
        # note corrects the dossier, which had them the other way round. Our `_ibrutinib` samplesheets are
        # compared with S1 and the `_growth` sheets with S2.
        # Two column headers are swapped in the workbooks: "aa change" holds the protein HGVS (p.Gly4Arg,
        # or p.= for a synonymous codon replacement) and "aa_pos" holds the c. HGVS of the bases changed.
        # The residue is read from "ref aa" ("Gly4"), which is present on the synonymous rows too.
        # `log2_score` is the continuous score (the mean over replicates of the log2 of the wild-type-
        # normalised, min-max-scaled fold change); the column called `score` is a categorical verdict
        # ("likely functional", "not definitive", ...) and is not comparable.
        # Position: pos = residue - (first residue of that region's reading frame) + 1, from
        # ref/F06_CARD11_refs/F06_CARD11_params.tsv (aa_in_frame). Each wild-type residue is checked
        # against the as-edited reference by translation, not by base: the reference carries that region's
        # PAM-protection edits, so its codon bases can differ from the published "ref codon" while the
        # amino acid must agree.
        # Regions 4.1 and 4.2 are in the tables but are not run (their amplicon could not be closed), and
        # region 3.5 has no samplesheet; sheets 31a and 31b are two libraries of region 3.1 and both get
        # that region's scores.
        import openpyxl
        t = {r["region"]: r for r in tsv(os.path.join(sd, "ref/F06_CARD11_refs/F06_CARD11_params.tsv"))}
        tabs = {}
        for cond, f in (("ibrutinib", "F06-TableS1_mmc2.xlsx"), ("growth", "F06-TableS2_mmc3.xlsx")):
            path = os.path.join(sd, "published", f)
            if not os.path.exists(path):
                sys.exit("run studies/F06_CARD11/published/fetch.sh first")
            ws = openpyxl.load_workbook(path, read_only=True).worksheets[0]
            it = ws.iter_rows(values_only=True)
            next(it)
            hdr = [str(h).strip() if h is not None else h for h in next(it)]
            ix = {h: i for i, h in enumerate(hdr)}
            by_reg = {}
            for r in it:
                if r[ix["gene"]] != "CARD11":
                    continue
                by_reg.setdefault(str(r[ix["region"]]), []).append(r)
            tabs[cond] = (ix, by_reg)
        sheets = sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv"))
        rows, drop = [], {"no_score": 0, "outside_frame": 0, "region_not_run": 0, "non_coding": 0}
        for sh in sheets:
            m = re.match(r"^F06_CARD11_(\d)(\d)[ab]?_(ibrutinib|growth)$", sh)
            if not m:
                sys.exit("F06: cannot read region and condition from " + sh)
            reg, cond = "%s.%s" % (m.group(1), m.group(2)), m.group(3)
            if reg not in t:
                drop["region_not_run"] += 1
                continue
            ref = fasta(os.path.join(sd, "ref/F06_CARD11_refs", t[reg]["fasta"]))
            rf = int(t[reg]["reading_frame"].split("-")[0])
            res0 = int(t[reg]["aa_in_frame"].split("-")[0])
            n_cod = (int(t[reg]["reading_frame"].split("-")[1]) - rf + 1) // 3
            ix, by_reg = tabs[cond]
            for r in by_reg.get(reg, []):
                if not r[ix["ref aa"]]:
                    # 70 rows are intronic single-nucleotide variants (aa_pos "c.8-7C>A (p.=)", no
                    # residue, variant_SeqID_AA "NA"); the pipeline scores codons only.
                    drop["non_coding"] += 1
                    continue
                mm = re.match(r"^([A-Z][a-z]{2})(\d+)$", str(r[ix["ref aa"]]).strip())
                if not mm:
                    sys.exit("F06 %s: cannot read residue from %r" % (sh, r[ix["ref aa"]]))
                wt, res = AA3[mm.group(1)], int(mm.group(2))
                chg = str(r[ix["aa change"]]).strip()
                if chg == "p.=":
                    mut = wt
                else:
                    cm = re.match(r"^p\.[A-Z][a-z]{2}\d+([A-Z][a-z]{2})$", chg)
                    if not cm:
                        sys.exit("F06 %s: cannot read %r" % (sh, chg))
                    mut = AA3[cm.group(1)]
                pos = res - res0 + 1
                if pos < 1 or pos > n_cod:
                    drop["outside_frame"] += 1
                    continue
                cod = ref[rf - 1 + 3 * (pos - 1):rf + 2 + 3 * (pos - 1)]
                if CODE[cod] != wt:
                    sys.exit("F06 %s residue %d: reference %s, published %s" % (sh, res, CODE[cod], wt))
                v = r[ix["log2_score"]]
                if v in (None, "", "NA"):
                    drop["no_score"] += 1
                    continue
                rows.append((sh.replace("F06_CARD11_", ""), pos, wt, mut,
                             "p.%s%d%s" % (wt, res, mut), "%.4f" % float(v), "NA", "NA"))
        write(study, rows, drop)
    else:
        sys.exit("no mapping rule for " + study)
