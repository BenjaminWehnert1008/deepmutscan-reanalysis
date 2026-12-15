"""Write the final, per-samplesheet params files for a study, one per error-correction arm.

Usage: python3 -I scripts/make_params.py <study folder> [...]

Every value is read from the study's stub (studies/<study>/params/stub.params.yaml) or from a table
named below; the only decisions made here are the SHARED RULES, each stated with its source.
Output: studies/<study>/params/<sheet>__<arm>.yaml, arm in {fd, none}.

SHARED RULES (13 Dec 2026, pipeline pin in pipeline.lock.yaml):
 1. error_correction is the arm: fd -> false_doubles, none -> none. Both arms are run for every
    sheet; the stub's own choice is recorded in NOTES.md and decides which arm is primary.
 2. All false-doubles settings are left at the pinned pipeline's defaults (max_FDdist 40,
    min_FDdist 13, false_doubles_method eb, false_doubles_pooling all). The stubs' window and
    method were set for v1.0.0's estimator, which v1.1.0dev rebuilt; its CHANGELOG reports 40 as
    the best max_FDdist over 15-120 codons on five libraries. `false_doubles_codon_window` is an
    error on the pin (workflows/deepmutscan.nf:51).
 3. input and outdir are filled in at launch by cluster/submit_run.sh.
 4. Every other active key is copied from the stub unchanged, except:
 5. mutscan is set to false for a samplesheet with a single replicate. The pinned pipeline's
    RUN_MUTSCAN fits `~ Replicate + Condition` (modules/local/fitness/run_mutscan/templates/
    fitness_mutscan.R:232), which stops with "contrasts can be applied only to factors with 2 or
    more levels" when there is one replicate, failing the whole run (D09_amiE, 14 Dec 2026: all
    35 runs). The pipeline's own fitness and DiMSum still run.
 6. (14 Dec 2026) Per-sheet fasta / custom_codon_library / reading_frame come from the study's own
    per-target table named in sheet_rules() below; nothing else differs between a study's sheets.
 7. (14 Dec 2026) Arms follow the stub's error_correction and the library category in project memory
    "false_doubles three categories":
      stub false_doubles (codon-level, one variant per clone)  -> fd + none
      stub wildtype (a sequenced unmutated-template library)   -> wt + none; sheets without a
                                                                  wildtype row get none only
      stub none (SNV-only SGE: fd is inert by construction)     -> none, plus wt where the sheet has a
                                                                  wildtype row
    The fd arm is never generated for SNV-only or POPCode libraries (inert or mis-specified there).
    The first arm listed is the primary one.
 8. (15 Dec 2026) A study whose libraries cannot feed DiMSum's error model sets
    `dimsum_error_model: false` for every one of its sheets, with the measured reason in sheet_rules().
    This changes neither the pipeline's own fitness estimator nor mutscan.
"""
import csv, io, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DROP = {"input", "outdir", "error_correction", "false_doubles_codon_window", "false_doubles_method",
        "reading_frame"}
EC = {"fd": "false_doubles", "none": "none", "wt": "wildtype"}

def stub_keys(path):
    out = []
    for line in io.open(path, encoding="utf-8"):
        body = line.split("#", 1)[0].rstrip()
        m = re.match(r"^([a-z_A-Z]+)\s*:\s*(.+)$", body)
        if m: out.append((m.group(1), m.group(2).strip()))
    return out

def sheets_of(sd):
    return sorted(f[:-4] for f in os.listdir(os.path.join(sd, "samplesheets")) if f.endswith(".csv"))

def tsv(path):
    return list(csv.DictReader(io.open(path, encoding="utf-8"), delimiter="\t"))

def sheet_rules(study):
    """sheet base name -> {reading_frame, [fasta], [custom_codon_library]}, from the per-study source
    named in each branch. Paths are relative to the study folder, as in the stubs (./ref/...)."""
    sd = os.path.join(ROOT, "studies", study)
    sheets = sheets_of(sd)
    if study == "D09_amiE":
        # stub line 13: "per tile: 1=351-605 2=606-860 3=861-1115 4=1116-1373"
        t = {"1": "351-605", "2": "606-860", "3": "861-1115", "4": "1116-1373"}
        return {s: {"reading_frame": t[re.search(r"_tile(\d)_", s).group(1)]} for s in sheets}
    if study == "X3_MSH2":
        # ref/X3_MSH2_refs/X3_tile_frames.tsv, column reading_frame
        t = {r["tile"]: r["reading_frame"] for r in tsv(os.path.join(sd, "ref/X3_MSH2_refs/X3_tile_frames.tsv"))}
        return {s: {"reading_frame": t[re.search(r"_tile(\d+)_", s).group(1)]} for s in sheets}
    if study == "D17_BRCA1":
        # ref/D17_BRCA1_refs/D17_target_frames.tsv (one row per amplicon BRCA1x<n>; sheet D17_BRCA1_exon<n>)
        t = {r["target"]: r for r in tsv(os.path.join(sd, "ref/D17_BRCA1_refs/D17_target_frames.tsv"))}
        out = {}
        for s in sheets:
            tg = "BRCA1x" + re.search(r"_exon(\d+)$", s).group(1)
            out[s] = {"fasta": "./ref/D17_BRCA1_refs/" + t[tg]["fasta"], "reading_frame": t[tg]["reading_frame"],
                      "custom_codon_library": "./ref/D17_BRCA1_refs/codon_libraries/D17_%s_codons.csv" % tg}
        return out
    if study == "D20_VHL":
        # ref/D20_VHL_refs/D20_VHL_amplicons.json (amplicon -> reading_frame); sheet <amplicon>_<date>_...
        t = {r["amplicon"]: r for r in json.load(io.open(os.path.join(sd, "ref/D20_VHL_refs/D20_VHL_amplicons.json")))}
        out = {}
        for s in sheets:
            a = s.split("_")[0]
            if a in ("VHLx1a2", "VHLx1c2"):
                continue   # mixed donor pools, ~half the SNV reads carry a different fixed edit (NOTES.md 15 Dec)
            out[s] = {"fasta": "./ref/D20_VHL_refs/D20_VHL_%s.fa" % a, "reading_frame": t[a]["reading_frame"],
                      "custom_codon_library": "./ref/D20_VHL_refs/codon_libraries/D20_VHL_%s_codons.csv" % a}
        return out
    if study == "X47_BRCA1":
        sys.exit("X47_BRCA1 is held back (NOTES.md 15 Dec): sample roles and fixed edits unverified")
        # ref/X47_BRCA1_refs/X47_BRCA1_regions.json (amplicon -> fasta, reading_frame); sheet X47_<amplicon>_...
        t = {r["amplicon"]: r for r in json.load(io.open(os.path.join(sd, "ref/X47_BRCA1_refs/X47_BRCA1_regions.json")))}
        out = {}
        for s in sheets:
            a = s.split("_")[1]
            if a not in t:
                continue   # no reference built for this target (non-coding or unresolved); see NOTES.md
            out[s] = {"fasta": "./ref/X47_BRCA1_refs/" + t[a]["fasta"], "reading_frame": t[a]["reading_frame"],
                      "custom_codon_library": "./ref/X47_BRCA1_refs/codon_libraries/X47_BRCA1_%s_codons.csv" % a}
        return out
    if study == "X9_PjDHFR":
        # stub line 13: F1 = 28-243, F2 = 244-459, F3 = 460-642 (one run per fragment, one reference)
        t = {"F1": "28-243", "F2": "244-459", "F3": "460-642"}
        # rule 8: DiMSum's error model is off for this study. It needs 30 variants per replicate
        # (90 for X9's three) that pass --min_counts in every library; the IC90 smoke run had 82,
        # because the harshest selection arm wipes most variants out, and the run died in RUN_DIMSUM
        # (15 Dec 2026). The pipeline's own fitness estimator and mutscan are unaffected; DiMSum then
        # uses count-based errors. Set for every sheet of the study so the nine runs stay comparable.
        return {s: {"reading_frame": t[re.search(r"_(F\d)_", s).group(1)], "dimsum_error_model": "false"}
                for s in sheets}
    if study == "X39_RAD51D":
        # ref/X39_RAD51D_refs/X39_RAD51D_tile_frames.tsv + the per-tile NNN codon libraries built from it
        t = {r["tile"]: r for r in tsv(os.path.join(sd, "ref/X39_RAD51D_refs/X39_RAD51D_tile_frames.tsv"))}
        out = {}
        for s in sheets:
            k = "tile%02d" % int(re.search(r"_tile(\d+)$", s).group(1))
            out[s] = {"reading_frame": t[k]["reading_frame_in_CDS_fasta"], "mutagenesis_type": "custom",
                      "custom_codon_library": "./ref/X39_RAD51D_refs/codon_libraries/X39_RAD51D_codons_NNN_%s.csv" % k}
        return out
    if study == "X32_APH3II":
        # ONE reference and ONE library for every sheet. The stub's "run one tile at a time" note was
        # written before the samplesheets: the six single-tile plasmid libraries were "pooled in
        # equimolar amounts" (NAR gku511 Methods, library design) and the sequenced molecule is a
        # tagmented self-concatemer of the whole ORF, so every run covers all six tiles at once. The
        # sheets carry no tile dimension either (one per drug x MIC dilution, two replicates L1/L2).
        # So: whole ORF as --fasta, reading_frame 1-795 (codon index = ORF codon number, no offset),
        # and the union codon library ref/.../X32_APH3II_wholeORF_codons.csv (263 positions x 19
        # designed codons + each wild-type codon; stub, RESOLVED 23 Nov).
        return {s: {"fasta": "./ref/X32_APH3II_refs/X32_APH3II_ORF.fa", "reading_frame": "1-795",
                    "mutagenesis_type": "custom",
                    "custom_codon_library": "./ref/X32_APH3II_refs/codon_libraries/X32_APH3II_wholeORF_codons.csv"}
                for s in sheets}
    if study == "X17_blaVIM2":
        # Seven library groups tiling the 804 nt ORF with no gap and no overlap, from sheet `trim_info`
        # of sample_reference.xlsx in the authors' own repo (github.com/johnchen93/DMS-FastQ-processing)
        # and matching the seven string literals of vim_wt_dna exactly (stub, RESOLVED 23 Nov 2026).
        # One reference (the whole ORF) for every run, so the primers of groups 2-7 align and only G1's
        # 5' and G7's 3' overhang soft-clips.
        t = {"G1": "1-117", "G2": "118-234", "G3": "235-351", "G4": "352-468", "G5": "469-585",
             "G6": "586-702", "G7": "703-804"}
        return {s: {"reading_frame": t[re.search(r"_(G\d)_", s).group(1)]} for s in sheets}
    if study == "X18_PYL1":
        # Nine block references built 23 Nov 2026 from the authors' own deposited plasmids
        # (ref/X18_PYL1_refs/README.md); each FASTA header carries its reading frame. The samplesheets
        # name the assay as GluePCA or abundancePCA and the reference files as GluePCA or aPCA.
        import glob
        refs = {}
        for f in sorted(glob.glob(os.path.join(sd, "ref/X18_PYL1_refs/*.fa"))):
            h = io.open(f).readline()
            refs[os.path.basename(f)[:-3]] = re.search(r"reading_frame=(\d+-\d+)", h).group(1)
        out = {}
        for sh in sheets:
            m = re.match(r"^X18_PYL1_(GluePCA|abundancePCA)_(block\d)_", sh)
            if not m: sys.exit("X18: cannot read arm/block from " + sh)
            key = "X18_PYL1_%s_%s" % ("GluePCA" if m.group(1) == "GluePCA" else "aPCA", m.group(2))
            if key not in refs: sys.exit("X18: no reference %s for %s" % (key, sh))
            out[sh] = {"fasta": "./ref/X18_PYL1_refs/%s.fa" % key, "reading_frame": refs[key]}
        return out
    if study == "X52_MET":
        # One reference and one frame for every sheet: the 1,190 nt construct, frame 122-982 (287 codons
        # = MET 1059-1345), from the stub. The 24 sheets are two backgrounds x twelve drugs.
        return {s: {} for s in sheets}
    if study in ("X33_PALB2_main", "X33_PALB2_exon10"):
        # Main screens: one amplicon per library, reference and frame from each FASTA header
        # (ref/X33_PALB2/main_screens/, built 23 Nov 2026 from the spliced NM_024675.4 CDS and verified
        # against 3,090 published reference bases and 359 published wild-type residues).
        # Exon 10 is a single SGE amplicon with one frame, taken from the stub.
        if study == "X33_PALB2_exon10":
            return {s: {} for s in sheets}
        out = {}
        for sh in sheets:
            lib = re.sub(r"^X33_PALB2_", "", sh).replace("-library-", "-").replace("-library", "")
            f = "ref/X33_PALB2/main_screens/X33_PALB2_%s.fa" % lib
            path = os.path.join(sd, f)
            if not os.path.exists(path): sys.exit("X33: no reference %s for %s" % (f, sh))
            h = io.open(path).readline()
            out[sh] = {"fasta": "./" + f, "reading_frame": re.search(r"reading_frame=(\d+-\d+)", h).group(1)}
        return out
    if study == "X35_FKS1":
        # ref/X35_FKS_refs/README.md table: one reference per locus x hotspot window, each 300 nt of
        # native CDS + the mutagenised window + 300 nt, so every frame starts at 301. The per-window
        # codon library (NNK at each position of the window) is wired in here, which was the open item
        # recorded for this study. FKS1-HS3 cannot be run (README) and has no samplesheet.
        W = {"FKS1_HS1": "301-327", "FKS1_HS2": "301-324", "FKS2_HS1": "301-324", "FKS2_HS2": "301-324",
             "FKS1_HS3": "301-333"}
        out = {}
        for sh in sheets:
            m = re.search(r"_(FKS[12]_HS\d)_", sh)
            if not m: sys.exit("X35: cannot read locus/window from " + sh)
            w = m.group(1)
            out[sh] = {"fasta": "./ref/X35_FKS_refs/X35_%s_sacCer3.fa" % w, "reading_frame": W[w],
                       "mutagenesis_type": "custom",
                       "custom_codon_library": "./ref/X35_FKS_refs/codon_libraries/X35_%s_codons.csv" % w}
        return out
    if study == "F06_CARD11":
        # ref/F06_CARD11_refs/F06_CARD11_params.tsv: one as-edited reference per SGE region, carrying
        # that region's own PAM-protection edits, with its verified reading frame. Sheets 31a and 31b are
        # two libraries of region 3.1. Regions 4.1 and 4.2 are NOT run: their amplicon could not be closed
        # from the donor table and their references are still PROVISIONAL (README, "What is still open").
        t = {r["region"]: r for r in tsv(os.path.join(sd, "ref/F06_CARD11_refs/F06_CARD11_params.tsv"))}
        out = {}
        for sh in sheets:
            code = re.search(r"^F06_CARD11_(\d+)[ab]?_", sh).group(1)
            reg = "%s.%s" % (code[0], code[1])
            if reg.startswith("4."):
                continue
            r = t[reg]
            lib = "F06_CARD11_region%s_codons.csv" % reg.replace(".", "_")
            out[sh] = {"fasta": "./ref/F06_CARD11_refs/" + r["fasta"], "reading_frame": r["reading_frame"],
                       "mutagenesis_type": "custom",
                       "custom_codon_library": "./ref/F06_CARD11_refs/codon_libraries/" + lib}
        return out
    if study == "D19_BRCA2":
        # One run per sequenced region. Reference, reading frame and codon library per region from
        # ref/D19_BRCA2_refs/per_region/ (split from the single PPE-patched multi-FASTA) and
        # ref/D19-per_region_fasta_and_reading_frame.tsv. The frame is read from each FASTA header, which
        # is authoritative: the per_region README still carries a "DO NOT RUN" note for E26 from before
        # that region was rebuilt, while the file itself is the full 231 nt amplicon with all three of its
        # PAM-protection edits applied (header state=PPE_PATCHED, frame 33-179, 49 codons), matching the
        # TSV and its 49-position codon library. The references DO carry their fixed edits: every region's
        # file differs from the unpatched reference at exactly the PPE positions the TSV names.
        out = {}
        for sh in sheets:
            m = re.match(r"^D19_(E\d+[NC]?)(?:NEW|_NEW|_Cas9)", sh)
            if not m: sys.exit("D19: cannot read region from " + sh)
            reg = m.group(1)
            f = "ref/D19_BRCA2_refs/per_region/D19_BRCA2_%s.fa" % reg
            h = io.open(os.path.join(sd, f)).readline()
            out[sh] = {"fasta": "./" + f, "reading_frame": re.search(r"reading_frame=(\d+-\d+)", h).group(1),
                       "custom_codon_library": "./ref/D19_BRCA2_refs/codon_libraries/D19_BRCA2_%s_codons.csv" % reg}
        return out
    if study == "D16_TP53":
        # One run per DBD sub-library. The stub's table: A ref/refs_padded/TP53_DBD_A_padded.fa frame
        # 57-200 (p53 102-149), B 54-197 (150-197), C 56-199 (198-245), D 57-197 (246-292). The PADDED
        # references are the right ones: the step-2 primers carry a 5-nt 5' randomer, so a merged read is
        # 10 nt longer than the bare amplicon. The stub's path points at samplesheets/, where the files
        # are not; they are under ref/refs_padded/.
        t = {"A": "57-200", "B": "54-197", "C": "56-199", "D": "57-197"}
        out = {}
        for sh in sheets:
            k = re.search(r"_DBD([ABCD])_", sh).group(1)
            out[sh] = {"fasta": "./ref/refs_padded/TP53_DBD_%s_padded.fa" % k, "reading_frame": t[k]}
        return out
    if study == "D07_GCK":
        # stub: one reference (whole yeast-optimised ORF + attB), reading_frame 16-1410, for every tile
        return {s: {} for s in sheets}
    if study == "X25_UBE2I_SUMO1":
        # stub ARM 1: UBE2I template (rothlab UBE2I_seq.txt), reading_frame 182-658 (fasta header).
        # SUMO1 sheets are left out: their vector flank is unpublished (stub ARM 2).
        return {s: {"reading_frame": "182-658"} for s in sheets if "_UBE2I_" in s}
    sys.exit("no per-sheet rule for %s yet; add one here with its source" % study)

def arms_for(stub_ec, has_wt):
    if stub_ec == "false_doubles":
        return ["fd", "none"]
    if stub_ec == "wildtype":
        return ["wt", "none"] if has_wt else ["none"]
    return ["none", "wt"] if has_wt else ["none"]

for study in sys.argv[1:]:
    sd = os.path.join(ROOT, "studies", study)
    allkeys = stub_keys(os.path.join(sd, "params", "stub.params.yaml"))
    stub_ec = dict(allkeys).get("error_correction", "false_doubles")
    keys = [(k, v) for k, v in allkeys if k not in DROP]
    rules = sheet_rules(study)
    stub_rf = dict(allkeys).get("reading_frame", "").strip('"')
    for ov in rules.values():   # a study with one frame for every sheet takes it from the stub
        ov.setdefault("reading_frame", stub_rf)
        if "FILL_ME" in ov["reading_frame"] or "<" in ov["reading_frame"]:
            sys.exit("%s: no usable reading_frame" % study)
    n = 0
    for sheet, ov in rules.items():
        rows = list(csv.DictReader(io.open(os.path.join(sd, "samplesheets", sheet + ".csv"))))
        reps = {r["replicate"] for r in rows if r["type"] != "wildtype"}
        has_wt = any(r["type"] == "wildtype" for r in rows)
        if study in ("D09_amiE", "X3_MSH2"):
            arms = ["fd", "none"]   # the 13 Dec rule, unchanged for the runs already recorded
        elif study == "X32_APH3II":
            # Rule 7 would give `none` alone (no wildtype row anywhere in SRP042113). The stub overrides
            # it with a measurement: scripts/false_doubles_feasibility.py on the published oligo order
            # found 14.0% of the 4,997 designed codons 1 nt from wild type, 41.1% at 2 nt, 44.8% at 3 nt,
            # so error_correction_false_doubles.R (which fits on 2+1 and 3+1 codon pairs) has a real pool
            # here. The stub keeps `none` primary because 7.8% of clones carry two REAL substitutions by
            # design; the fd arm is run beside it as the set's stress test of that option.
            arms = ["none", "fd"]
        else:
            arms = arms_for(stub_ec, has_wt)
        for arm in arms:
            lines = ["# GENERATED by scripts/make_params.py from params/stub.params.yaml; see its SHARED RULES.",
                     "# input and outdir are filled in by cluster/submit_run.sh at launch.",
                     'reading_frame: "%s"' % ov["reading_frame"] if "reading_frame" in ov else None,
                     "error_correction: %s" % EC[arm]]
            lines = [l for l in lines if l]
            for k, v in keys:
                if k == "reading_frame" and "reading_frame" in ov:
                    continue
                if k in ov:
                    lines.append("%s: %s" % (k, ov[k]))
                elif k == "mutscan" and len(reps) < 2 and v.lower() == "true":
                    lines.append("mutscan: false   # rule 5: one replicate in this sheet")
                else:
                    lines.append("%s: %s" % (k, v))
            for k, v in ov.items():   # overrides the stub does not carry at all (e.g. a built codon library)
                if k != "reading_frame" and k not in dict(keys):
                    lines.append("%s: %s" % (k, v))
            io.open(os.path.join(sd, "params", "%s__%s.yaml" % (sheet, arm)), "w").write("\n".join(lines) + "\n")
            n += 1
    print(study, len(rules), "sheets,", n, "params files")
