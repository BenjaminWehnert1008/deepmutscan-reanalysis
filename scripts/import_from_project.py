"""One-off import of the group-1 study inputs from the project folder into studies/.

Usage: python3 -I scripts/import_from_project.py /mnt/project-files/dms-datasets

Kept in the repository as the record of where every imported file came from. It copies, it does
not decide: parameter stubs are imported as stubs (they still hold FILL_ME values and per-tile
notes), and no per-samplesheet params file is invented. Read paths `./fastq/` become `${READS}/`.
"""
import csv, glob, hashlib, io, os, re, shutil, sys

SRC = sys.argv[1]
DST = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "studies")

# id -> (folder name, params stub file, samplesheet dir). The 20 group-1 records that have
# provenance files (dms-datasets/provenance/, 23 Nov 2026). Mapping from make_provenance.py,
# except X33-main, whose stub there resolved to the exon-10 file; the main screens have their own.
STUDIES = {
    "D07": ("D07_GCK", "D07_GCK_human_glucokinase.params.yaml", "D07_GCK"),
    "D09": ("D09_amiE", "D09_amiE_aliphatic_amidase.params.yaml", "D09_amiE"),
    "D16": ("D16_TP53", "D16_TP53.params.yaml", "D16_TP53"),
    "D17": ("D17_BRCA1", "D17_BRCA1.params.yaml", "D17"),
    "D19": ("D19_BRCA2", "D19_BRCA2.params.yaml", "D19_BRCA2"),
    "D20": ("D20_VHL", "D20_VHL.params.yaml", "D20"),
    "F06": ("F06_CARD11", "F06_CARD11.params.yaml", "F06_CARD11"),
    "X3": ("X3_MSH2", "X3_MSH2.params.yaml", "X3"),
    "X9": ("X9_PjDHFR", "X9_PjDHFR_Pneumocystis_jiro.params.yaml", "X9_PjDHFR"),
    "X17": ("X17_blaVIM2", "X17_blaVIM_2_VIM_2_metallo_b.params.yaml", "X17_blaVIM2"),
    "X18": ("X18_PYL1", "X18_PYL1.params.yaml", "X18"),
    "X22": ("X22_SLC22A1", "X22_Human_SLC22A1_OCT1.params.yaml", "X22_OCT1"),
    "X25": ("X25_UBE2I_SUMO1", "X25_TWO_human_genes.params.yaml", "X25_UBE2I_SUMO1"),
    "X32": ("X32_APH3II", "X32_APH.params.yaml", "X32_APH3II"),
    "X33": ("X33_PALB2_exon10", "X33_PALB2.params.yaml", "X33_PALB2_exon10"),
    "X33_main": ("X33_PALB2_main", "X33_PALB2_main_screens.params.yaml", "X33_PALB2"),
    "X35": ("X35_FKS1", "X35_FKS1.params.yaml", "X35_FKS"),
    "X39": ("X39_RAD51D", "X39_RAD51D.params.yaml", "X39_RAD51D"),
    "X47": ("X47_BRCA1", "X47_BRCA1.params.yaml", "X47"),
    "X52": ("X52_MET", "X52_Human_MET_receptor_tyros.params.yaml", "X52"),
}

KEY = re.compile(r"^\s*(fasta|custom_codon_library|pdb)\s*:\s*[\"']?(\./ref/[^\s\"'#]+)")
MAX_REF_BYTES = 5_000_000
# Tables lifted from a paper's supplement or score deposit: redistributed only after a per-study
# licence check (LICENSE-data.md), so they are listed with a checksum and not copied.
THIRD_PARTY = re.compile(r"(/published/|/tables/|published|scores|Supplementary|MOESM|mmc\d|TableS\d|gku511_)", re.I)

def sha256(p):
    h = hashlib.sha256()
    with open(p, "rb") as fh:
        for b in iter(lambda: fh.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()

def q(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'

def runs_from_provenance(path):
    runs, on = [], False
    for line in io.open(path, encoding="utf-8"):
        if line.startswith("  runs:"):
            on = True; continue
        if on:
            m = re.match(r"^    - (\S+)\s*$", line)
            if m: runs.append(m.group(1))
            else: break
    return runs

for sid, (folder, stub, sheetdir) in STUDIES.items():
    out = os.path.join(DST, folder)
    for sub in ("samplesheets", "params", "ref"):
        os.makedirs(os.path.join(out, sub), exist_ok=True)

    # samplesheets: copy, ./fastq/ -> ${READS}/
    sheets = sorted(glob.glob(os.path.join(SRC, "samplesheets", sheetdir, "*.csv")))
    for s in sheets:
        txt = io.open(s, encoding="utf-8").read().replace("./fastq/", "${READS}/")
        io.open(os.path.join(out, "samplesheets", os.path.basename(s)), "w", encoding="utf-8").write(txt)
    for s in glob.glob(os.path.join(SRC, "samplesheets", sheetdir, "*.rowlabels.tsv")):
        shutil.copy2(s, os.path.join(out, "samplesheets", os.path.basename(s)))
    readme = os.path.join(SRC, "samplesheets", sheetdir, "README.md")
    if os.path.exists(readme):
        shutil.copy2(readme, os.path.join(out, "samplesheets", "README.md"))

    # params stub, verbatim
    stub_src = os.path.join(SRC, "params_stubs", stub)
    shutil.copy2(stub_src, os.path.join(out, "params", "stub.params.yaml"))
    stub_txt = io.open(stub_src, encoding="utf-8").read()

    # References: (a) every file the stub declares on a fasta / custom_codon_library / pdb line
    # (a <PLACEHOLDER> path is one file per arm and is expanded by glob), (b) the study's own
    # ref/<ID>_*refs/ folder (or ref/X33_PALB2/), (c) loose ref/<ID>-* and ref/<ID>_* files, and
    # (d) a refs folder kept beside the samplesheets (D16). Journal supplements (.pdf, .xlsx,
    # supp_*/) and files over 5 MB are listed with their checksum but never copied: their
    # licence follows the article and is checked per study.
    base = sid.split("_")[0]
    cands = []
    for line in stub_txt.splitlines():
        m = KEY.match(line)
        if m:
            rel = m.group(2)
            hits = sorted(glob.glob(os.path.join(SRC, re.sub(r"<[^>]+>", "*", rel)))) if "<" in rel else [os.path.join(SRC, rel)]
            cands += [(h, "declared") for h in hits]
    for pat in ("ref/%s_*refs" % base, "ref/%s_PALB2" % base if base == "X33" else None,
                "samplesheets/%s/refs*" % sheetdir):
        if pat:
            for d in glob.glob(os.path.join(SRC, pat)):
                for root, _, files in os.walk(d):
                    cands += [(os.path.join(root, f), "study folder") for f in sorted(files)]
    for pat in ("ref/%s-*" % base, "ref/%s_*" % base):
        cands += [(f, "study file") for f in sorted(glob.glob(os.path.join(SRC, pat))) if os.path.isfile(f)]
    refs, seen = [], set()
    for p, how in cands:
        p = os.path.normpath(p)
        if p in seen or "/supp_" in p:
            continue
        seen.add(p)
        rel = os.path.relpath(p, SRC)
        entry = {"path_in_project": rel, "role": how}
        if not os.path.isfile(p):
            entry["status"] = "MISSING in project folder"
        elif p.lower().endswith((".pdf", ".xlsx", ".xls", ".docx", ".zip")) or os.path.getsize(p) > MAX_REF_BYTES:
            entry.update(status="not copied (supplement or over 5 MB)", sha256=sha256(p), bytes=os.path.getsize(p))
        elif how != "declared" and not p.lower().endswith((".fa", ".fasta")) and THIRD_PARTY.search(rel):
            entry.update(status="not copied (third-party table; licence not yet checked)", sha256=sha256(p), bytes=os.path.getsize(p))
        else:
            sub = os.path.relpath(p, os.path.join(SRC, "ref")) if rel.startswith("ref/") else os.path.relpath(p, os.path.join(SRC, "samplesheets", sheetdir))
            dst = os.path.join(out, "ref", sub)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(p, dst)
            entry.update(status="copied", repo_path="ref/" + sub, sha256=sha256(p), bytes=os.path.getsize(p))
        refs.append(entry)

    # provenance, verbatim (to be regenerated against pipeline.lock.yaml)
    prov = os.path.join(SRC, "provenance", sid + ".provenance.yaml")
    shutil.copy2(prov, os.path.join(out, "provenance.yaml"))
    runs = runs_from_provenance(prov)

    stub_flags = []
    active = "\n".join(l.split("#", 1)[0] for l in stub_txt.splitlines())
    if "FILL_ME" in active: stub_flags.append("FILL_ME on an active parameter line")
    if re.search(r"^\s*false_doubles_codon_window\s*:", active, re.M):
        stub_flags.append("sets false_doubles_codon_window, renamed to max_FDdist on dev (error at launch)")

    y = ["# GENERATED by scripts/import_from_project.py on import; edit by hand from here on.",
         "id: " + q(sid), "folder: " + q(folder), "group: 1",
         "status: inputs_incomplete   # becomes ready once every sheet has a final params file",
         "params_stub: params/stub.params.yaml",
         "params_stub_flags:"] + (["  - " + q(f) for f in stub_flags] or ["  []"])
    y += ["samplesheets: %d" % len(sheets), "raw_runs:   # accession; archive MD5 to be added from ENA filereport fastq_md5"]
    y += ["  - " + r for r in runs] or ["  []"]
    y += ["references:"]
    for e in refs:
        y.append("  - path_in_project: " + q(e["path_in_project"]))
        for k in ("role", "status", "repo_path", "bytes", "sha256"):
            if k in e: y.append("    %s: %s" % (k, q(e[k]) if k != "bytes" else e[k]))
    if not refs: y.append("  []")
    y += ["published_scores:", "  source: null   # see comparison/recipes.tsv", "  sha256: null",
          "  licence: null", "personal_data: unchecked   # set to none after checking the study",
          "paper_run: null   # run ID in runs/ that the paper uses"]
    io.open(os.path.join(out, "study.yaml"), "w", encoding="utf-8").write("\n".join(y) + "\n")
    print("%-9s %-18s sheets=%3d refs=%d flags=%s" % (sid, folder, len(sheets), len(refs), "; ".join(stub_flags) or "-"))
