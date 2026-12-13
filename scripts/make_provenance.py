"""Assemble a per-study provenance.yaml from artefacts that already exist on disk.

The runbook (AGENT_RUNBOOK.md line 59) requires, before the first real run, a record of:
  pipeline commit; the accession and exact run list; the run -> (sample,type,replicate) mapping
  and its source; the reference source and how the flanks were obtained; the reading frame and
  its translation check; the published-score file and checksum; every parameter with a reason.

Nothing here is inferred. Every field is either read off a file or emitted as
  UNRECORDED: <what to look for and where>
so a gap stays visible instead of being quietly filled. Run:
  python3 -I scripts/make_provenance.py            # from /mnt/project-files/dms-datasets
"""
import csv
import glob
import hashlib
import io
import os
import re
import sys

ROOT = "/mnt/project-files/dms-datasets"
OUT = os.path.join(ROOT, "provenance")
PIPELINE = dict(repo="nf-core/deepmutscan", branch="dev", commit="382a91a",
                note="bwa-mem3 replaces BWA, Falco replaces FastQC, requires Nextflow >= 26.10.0")

# study id -> (stub basename glob, samplesheet directory). Only studies whose sheets exist.
STUDIES = {
    "D07": ("D07_GCK_*", "D07_GCK"),
    "D09": ("D09_amiE_*", "D09_amiE"),
    "D16": ("D16_TP53*", "D16_TP53"),
    "D17": ("D17_BRCA1*", "D17"),
    "D20": ("D20_VHL*", "D20"),
    "X3": ("X3_MSH2*", "X3"),
    "X9": ("X9_PjDHFR_*", "X9_PjDHFR"),
    "X17": ("X17_blaVIM_2_*", "X17_blaVIM2"),
    "X18": ("X18_PYL1*", "X18"),
    "X22": ("X22_Human_SLC22A1_*", "X22_OCT1"),
    "X25": ("X25_TWO_human_genes*", "X25_UBE2I_SUMO1"),
    "X32": ("X32_APH*", "X32_APH3II"),
    "X33": ("X33_PALB2*", "X33_PALB2_exon10"),
    "X33-main": ("X33_PALB2*", "X33_PALB2"),
    "X39": ("X39_RAD51D*", "X39_RAD51D"),
    "X47": ("X47_BRCA1*", "X47"),
    "X52": ("X52_Human_MET_*", "X52"),
    "D19": ("D19_BRCA2*", "D19_BRCA2"),
    "F06": ("F06_CARD11*", "F06_CARD11"),
    "X35": ("X35_FKS*", "X35_FKS"),
}

# Where each study's run -> role mapping came from. Taken from samplesheets/README.md and
# samplesheets/MANIFESTS_NEEDED.md, which record it per study; quoted, not inferred.
MAPPING_SOURCE = {
    "D07": "ENA filereport sample_title for PRJNA941301, decoded by scripts/build_samplesheets_from_manifest.py spec D07",
    "D09": "the enumerated run table in the study's own params stub (36 runs SRR5184175-5184210, contiguous)",
    "D16": "built before the manifest pass; see samplesheets/README.md. NOTE: the 'replicate' column is a timepoint slot, not a biological replicate",
    "D17": "ENA filereport sample_title for SRP153912, decoder D17; the discarded BRCA1_WT_ arm is dropped",
    "D20": "ENA filereport sample_title for PRJEB75229 plus the BioSample collection date to break duplicate titles, decoder D20",
    "X3": "ENA filereport sample_title for PRJNA680712, decoder X3",
    "X9": "ENA library_name, all 36 runs recorded verbatim in the params stub",
    "X17": "ENA filereport for PRJNA606894, decoder X17",
    "X18": "ENA filereport sample_title for PRJEB89674, decoder X18",
    "X22": "built before the manifest pass; see samplesheets/README.md",
    "X25": "built before the manifest pass; see samplesheets/README.md",
    "X32": "ENA filereport sample_alias for SRP042113, joined to library_file in ref/X32-gku511_library_run_table.tsv (62 of 62 runs accounted for; run_alias carries the same value but one row has a .R1.fastq.gz suffix). ARM SPLIT, Benni 23 Nov 2026: the 24 first-round (S1/S2) sheets are the correlation set because the published scores derive from round 1; the 8 _S3S4_secondselection sheets are a SEPARATE labelled arm, reported separately and never pooled - their input is the survivors of round 1, not the naive library",
    "X33": "the enumerated 6-run deposit in the params stub (PRJNA1073543), less the two plasmid donor pools",
    "X33-main": "the six site-saturation screens under PRJNA1074372",
    "X39": "ENA sample_title, all 36 runs SRR36329806-36329841, contiguous",
    "X47": "ENA library_name for PRJEB95141, decoder X47",
    "X52": "SRA LibraryName for PRJNA1136906, decoder X52",
    "D19": "ENA filereport sample_title for PRJNA1126616; D0 = the `_lib` library, settled from the study's own verification block, not from Benni",
    "F06": "ENA/SRA filereport sample_title for SRP266637. Several runs per library: a 105-library concatenation manifest (39 multi-run) sits beside the sheets and MUST be applied before the pipeline sees the FASTQs",
    "X35": "the authors' config/project_files/layout.csv pulled from raw.githubusercontent.com, joined 125/125 exact on run_alias. The 15 SINGLE rows are a separate Element AVITI FKS1-hotspot-3 experiment, excluded; the main screen is 223 paired NovaSeq NS.2013.002.* runs, 219 usable",
}

ACTIVE_KEY = re.compile(r"^([a-z_]+):\s*(.+?)\s*(?:#\s*(.*))?$")


def sha256(path, cap=64 << 20):
    h = hashlib.sha256()
    n = 0
    with open(path, "rb") as fh:
        while True:
            b = fh.read(1 << 20)
            if not b:
                break
            n += len(b)
            if n > cap:
                return "NOT_HASHED: file larger than %d bytes" % cap
            h.update(b)
    return h.hexdigest()


def stub_for(pattern):
    hits = sorted(glob.glob(os.path.join(ROOT, "params_stubs", pattern + ".params.yaml")))
    return hits[0] if hits else None


def parse_params(stub_path):
    """Active (uncommented) key: value lines, with the trailing comment kept as the reason."""
    out = []
    for line in io.open(stub_path, encoding="utf-8").read().splitlines():
        if not line or line.lstrip().startswith("#") or line.startswith(" "):
            continue
        m = ACTIVE_KEY.match(line)
        if not m:
            continue
        key, val, reason = m.group(1), m.group(2).strip(), (m.group(3) or "").strip()
        val = val.split("  #")[0].strip()
        if len(val) > 1 and val[0] == val[-1] and val[0] in "\"'":
            val = val[1:-1]
        out.append((key, val, reason))
    return out


def runs_and_roles(sheet_dir):
    """Every run accession used, and the run -> (sheet, type, replicate) mapping."""
    runs, mapping, sheets = set(), [], []
    for csv_path in sorted(glob.glob(os.path.join(ROOT, "samplesheets", sheet_dir, "*.csv"))):
        name = os.path.basename(csv_path)
        sheets.append(name)
        labels = {}
        rl = csv_path[:-4] + ".rowlabels.tsv"
        if os.path.exists(rl):
            for r in csv.DictReader(io.open(rl, encoding="utf-8"), delimiter="\t"):
                acc = re.search(r"([A-Z]RR\d+|ERR\d+|SRR\d+)", r.get("file1", "") or "")
                if acc:
                    labels[acc.group(1)] = r.get("original_sample_label", "")
        for row in csv.DictReader(io.open(csv_path, encoding="utf-8")):
            accs = [re.search(r"([A-Z]RR\d+)", row[k] or "") for k in ("file1", "file2")]
            acc = accs[0].group(1) if accs[0] else None
            if acc:
                runs.add(acc)
            mapping.append(dict(run=acc or row["file1"], sheet=name, sample=row["sample"],
                                type=row["type"], replicate=row["replicate"],
                                deposit_label=labels.get(acc, "")))
    return sorted(runs), mapping, sheets


def find_fasta(stub_path):
    for line in io.open(stub_path, encoding="utf-8").read().splitlines():
        if line.lstrip().startswith("#"):
            continue
        m = re.match(r"\s*fasta:\s*(\S+)", line)
        if m:
            return m.group(1)
    return None


CAVEAT = ("these are UNVETTED keyword matches from the stub's prose, quoted verbatim and in file "
          "order - a line may state the OPPOSITE of what this field is called (e.g. that no score "
          "set exists). Read the stub section they point at; do not treat them as the answer.")


def grep_once(stub_path, pattern, label):
    """Quote the stub lines matching a keyword, verbatim. NOT an answer - see CAVEAT."""
    hits = []
    for line in io.open(stub_path, encoding="utf-8").read().splitlines():
        if re.search(pattern, line, re.I):
            hits.append(line.lstrip("# ").strip())
    return hits[:4] or ["UNRECORDED: no line matching %s in the params stub" % label]


def yq(s):
    s = str(s).replace("\\", "\\\\").replace('"', '\\"')
    return '"%s"' % s


def build(sid):
    pat, sheet_dir = STUDIES[sid]
    stub = stub_for(pat)
    if not stub:
        return None, "no params stub matching %s" % pat
    runs, mapping, sheets = runs_and_roles(sheet_dir)
    if not sheets:
        return None, "no samplesheets in samplesheets/%s" % sheet_dir

    fasta = find_fasta(stub)
    fasta_abs = os.path.join(ROOT, (fasta or "").lstrip("./")) if fasta else None
    W = []
    w = W.append
    w("# provenance for %s - GENERATED by scripts/make_provenance.py, do not hand-edit." % sid)
    w("# Parameters below are FIXED as of the generation date. Per AGENT_RUNBOOK.md rule 3, changing")
    w("# any of them after a correlation against published scores has been looked at invalidates the")
    w("# benchmark unless the change and its reason are recorded here and BOTH results are kept.")
    w("study_id: %s" % yq(sid))
    w("generated: \"2026-11-23\"")
    w("params_stub: %s" % yq(os.path.relpath(stub, ROOT)))
    w("")
    w("pipeline:")
    for k, v in PIPELINE.items():
        w("  %s: %s" % (k, yq(v)))
    w("")
    w("raw_data:")
    w("  run_count: %d" % len(runs))
    w("  runs:")
    for r in runs:
        w("    - %s" % r)
    w("  accession_evidence:")
    for line in grep_once(stub, r"PRJ[EN][AB]\d+|SRP\d+|GSE\d+", "an accession"):
        w("    - %s" % yq(line))
    w("")
    w("run_to_role_mapping:")
    w("  source: %s" % yq(MAPPING_SOURCE.get(sid, "UNRECORDED: not listed in samplesheets/README.md")))
    w("  samplesheets:")
    for s in sheets:
        w("    - %s" % s)
    w("  rows:")
    for m in mapping:
        w("    - {run: %s, sheet: %s, sample: %s, type: %s, replicate: %s, deposit_label: %s}"
          % (yq(m["run"]), yq(m["sheet"]), yq(m["sample"]), yq(m["type"]),
             yq(m["replicate"]), yq(m["deposit_label"] or "UNRECORDED")))
    w("")
    w("reference:")
    if not fasta:
        w("  declared_path: UNRECORDED: the params stub has no active fasta: key")
    else:
        w("  declared_path: %s" % yq(fasta))
        if "<" in fasta:
            d = os.path.dirname(fasta_abs)
            found = sorted(os.path.basename(p) for p in glob.glob(os.path.join(d, "*.fa")))
            w("  kind: \"per-arm template; one reference per arm\"")
            w("  resolves: %s" % ("true" if found else "false"))
            w("  files:")
            for f in found:
                p = os.path.join(d, f)
                w("    - {name: %s, bytes: %d, sha256: %s}" % (yq(f), os.path.getsize(p), yq(sha256(p))))
        elif os.path.exists(fasta_abs):
            w("  resolves: true")
            w("  bytes: %d" % os.path.getsize(fasta_abs))
            w("  sha256: %s" % yq(sha256(fasta_abs)))
        else:
            w("  resolves: false")
            w("  blocker: \"declared path does not exist on disk; this study CANNOT run until it does\"")
        rd = os.path.dirname(fasta_abs or "")
        readme = os.path.join(rd, "README.md")
        w("  ref_dir_readme: %s" % (yq(os.path.relpath(readme, ROOT)) if os.path.exists(readme)
                                    else "\"UNRECORDED: no README.md beside the reference\""))
    w("  source_lines_to_read:")
    w("    caveat: %s" % yq(CAVEAT))
    w("    lines:")
    for line in grep_once(stub, r"addgene|mavedb|genbank|zenodo|supplement|plasmid|flank", "a reference source"):
        w("      - %s" % yq(line))
    w("")
    w("reading_frame:")
    rf = [v for k, v, _ in parse_params(stub) if k == "reading_frame"]
    w("  declared: %s" % (yq(rf[0]) if rf else "\"UNRECORDED: no reading_frame key\""))
    w("  translation_check:")
    w("    status: \"NOT VERIFIED HERE - no translation was computed by this generator\"")
    w("    caveat: %s" % yq(CAVEAT))
    w("    lines:")
    for line in grep_once(stub, r"uniprot|translat|\bframe\b", "a translation check"):
        w("      - %s" % yq(line))
    w("")
    w("published_scores:")
    w("  status: \"NOT ESTABLISHED HERE - the lines below are keyword matches, not a located file\"")
    w("  caveat: %s" % yq(CAVEAT))
    w("  lines_to_read:")
    for line in grep_once(stub, r"mavedb|score|supplementary table|doi", "a published-score file"):
        w("    - %s" % yq(line))
    w("  checksum: \"UNRECORDED: hash the score file when it is downloaded, per AGENT_RUNBOOK.md line 59\"")
    w("")
    w("parameters:")
    for k, v, reason in parse_params(stub):
        w("  %s:" % k)
        w("    value: %s" % yq(v))
        w("    reason: %s" % (yq(reason) if reason else "\"UNRECORDED: no reason recorded beside this key in the stub\""))
    w("")
    return "\n".join(W) + "\n", None


def main():
    if not os.path.isdir(OUT):
        os.makedirs(OUT)
    ok, bad = [], []
    for sid in STUDIES:
        text, err = build(sid)
        if err:
            bad.append((sid, err))
            continue
        path = os.path.join(OUT, "%s.provenance.yaml" % sid.replace("-", "_"))
        io.open(path, "w", encoding="utf-8").write(text)
        ok.append((sid, len(text)))
    for sid, n in ok:
        print("  %-10s %6d bytes" % (sid, n))
    for sid, err in bad:
        print("  %-10s SKIPPED: %s" % (sid, err))
    print("wrote %d provenance files to %s" % (len(ok), OUT))
    return 0 if not bad else 0


if __name__ == "__main__":
    sys.exit(main())
