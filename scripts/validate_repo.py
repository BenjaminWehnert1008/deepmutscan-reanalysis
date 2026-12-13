"""Repository checks, run by CI on every pull request and locally before a launch.

Usage: python3 -I scripts/validate_repo.py [--schema nextflow_schema.json]

Without --schema the pinned pipeline's schema is fetched from raw.githubusercontent.com at the
commit in pipeline.lock.yaml. Exit code 1 on any ERROR; WARN lines do not fail.
"""
import csv, glob, io, json, os, re, subprocess, sys, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
errors, warns = [], []
def err(m): errors.append(m)
def warn(m): warns.append(m)

def lock():
    d, sec = {}, None
    for line in io.open(os.path.join(ROOT, "pipeline.lock.yaml")):
        line = line.split("#", 1)[0].rstrip()
        if re.match(r"^[a-z].*:$", line): sec = line[:-1]; continue
        m = re.match(r"^  ([a-z-]+):\s*(\S+)", line)
        if m and sec: d[(sec, m.group(1))] = m.group(2)
    return d

LOCK = lock()
COMMIT = LOCK[("pipeline", "commit")]

def schema_props(path):
    if path:
        s = json.load(open(path))
    else:
        url = "https://raw.githubusercontent.com/%s/%s/nextflow_schema.json" % (LOCK[("pipeline", "repo")], COMMIT)
        s = json.load(urllib.request.urlopen(url, timeout=60))
    props = dict(s.get("properties", {}))
    for g in s.get("$defs", s.get("definitions", {})).values():
        props.update(g.get("properties", {}))
    return props

def scalar(v):
    v = v.strip().strip('"').strip("'")
    if v in ("true", "false"): return v == "true"
    if re.fullmatch(r"-?\d+", v): return int(v)
    if re.fullmatch(r"-?\d*\.\d+", v): return float(v)
    return v

def check_params(path, props, study_dir):
    TYPES = {"string": str, "integer": int, "boolean": bool, "number": (int, float)}
    for n, line in enumerate(io.open(path), 1):
        body = line.split("#", 1)[0].rstrip()
        m = re.match(r"^([A-Za-z_]+)\s*:\s*(.*)$", body)
        if not m: continue
        k, v = m.group(1), scalar(m.group(2))
        rel = os.path.relpath(path, ROOT)
        if k not in props:
            err("%s:%d unknown parameter '%s' for pipeline %s" % (rel, n, k, COMMIT[:7])); continue
        d = props[k]
        t = TYPES.get(d.get("type"))
        if t and not (isinstance(v, t) and not (t is int and isinstance(v, bool))):
            err("%s:%d %s=%r is not %s" % (rel, n, k, v, d.get("type")))
        if "enum" in d and v not in d["enum"]:
            err("%s:%d %s=%r not in %s" % (rel, n, k, v, d["enum"]))
        if "pattern" in d and isinstance(v, str) and not re.search(d["pattern"], v):
            err("%s:%d %s=%r does not match %s" % (rel, n, k, v, d["pattern"]))
        if isinstance(v, str) and v == "FILL_ME":
            err("%s:%d %s is FILL_ME" % (rel, n, k))
        if k in ("fasta", "custom_codon_library", "pdb") and isinstance(v, str):
            if not os.path.isfile(os.path.join(study_dir, v)):
                err("%s:%d %s points to a missing file %s" % (rel, n, k, v))

def check_sheet(path):
    rel = os.path.relpath(path, ROOT)
    rows = list(csv.DictReader(io.open(path)))
    if not rows: err("%s: empty" % rel); return
    if set(rows[0]) != {"sample", "type", "replicate", "file1", "file2"}:
        err("%s: columns %s" % (rel, list(rows[0]))); return
    if len({r["sample"] for r in rows}) != 1: err("%s: more than one sample" % rel)
    files = [r["file1"] for r in rows] + [r["file2"] for r in rows]
    for f in files:
        if not f.startswith("${READS}/"): err("%s: read path not under ${READS}: %s" % (rel, f))
    if len(files) != len(set(files)): err("%s: a FASTQ is used twice" % rel)
    keys = [(r["type"], r["replicate"]) for r in rows]
    if len(keys) != len(set(keys)): err("%s: duplicate type+replicate" % rel)
    ins = sorted(r["replicate"] for r in rows if r["type"] == "input")
    outs = sorted(r["replicate"] for r in rows if r["type"] == "output")
    if outs and ins != outs: err("%s: input replicates %s != output replicates %s" % (rel, ins, outs))
    if sum(r["type"] == "wildtype" for r in rows) > 1: err("%s: more than one wildtype row" % rel)

def git(*a):
    return subprocess.run(["git", "-C", ROOT] + list(a), capture_output=True, text=True).stdout.strip()

def check_run(d):
    rel = os.path.relpath(d, ROOT)
    y = os.path.join(d, "run.yaml")
    if not os.path.isfile(y): err("%s: no run.yaml" % rel); return
    t = io.open(y).read()
    get = lambda k: (re.search(r'^\s*%s:\s*"?([^"\n]*)"?' % k, t, re.M) or [None, ""])[1]
    status = get("status")
    if status not in ("succeeded", "failed"): err("%s: status %r" % (rel, status))
    if status == "succeeded":
        for f in ("params.json", "execution_trace.txt", "software_versions.yml", "outputs.sha256", "nextflow_attempts.tsv"):
            if not os.path.isfile(os.path.join(d, f)): err("%s: succeeded but %s is missing" % (rel, f))
    study, sheet, pfile, commit = get("study"), get("samplesheet"), get("params_file"), get("inputs_commit")
    if study and commit:
        if git("cat-file", "-t", commit) != "commit":
            warn("%s: inputs_commit %s not in this clone's history (shallow clone?)" % (rel, commit[:7]))
        else:
            for name, src in (("samplesheet.csv", "studies/%s/samplesheets/%s" % (study, sheet)),):
                then = git("show", "%s:%s" % (commit, src))
                if os.path.isfile(os.path.join(d, name)) and io.open(os.path.join(d, name)).read().strip() != then.strip():
                    err("%s: %s differs from %s at %s" % (rel, name, src, commit[:7]))
    if get("resolved_commit") and not COMMIT.startswith(get("resolved_commit")[:7]):
        warn("%s: pipeline %s is not the pinned %s, so this run is provisional" % (rel, get("resolved_commit")[:7], COMMIT[:7]))

def check_sizes():
    for root, dirs, files in os.walk(ROOT):
        if ".git" in root.split(os.sep): continue
        for f in files:
            p = os.path.join(root, f)
            if os.path.getsize(p) > 50_000_000: err("%s is over 50 MB" % os.path.relpath(p, ROOT))
            if re.search(r"\.(fastq|fq)(\.gz)?$|\.(bam|cram)$", f): err("%s: reads or alignments do not belong in git" % os.path.relpath(p, ROOT))

if __name__ == "__main__":
    schema = sys.argv[sys.argv.index("--schema") + 1] if "--schema" in sys.argv else None
    props = schema_props(schema)
    for sd in sorted(glob.glob(os.path.join(ROOT, "studies", "*"))):
        for p in sorted(glob.glob(os.path.join(sd, "params", "*.yaml"))):
            if os.path.basename(p) != "stub.params.yaml":
                check_params(p, props, sd)
        for s in sorted(glob.glob(os.path.join(sd, "samplesheets", "*.csv"))):
            check_sheet(s)
    for d in sorted(glob.glob(os.path.join(ROOT, "runs", "*"))):
        if os.path.isdir(d): check_run(d)
    check_sizes()
    for m in warns: print("WARN ", m)
    for m in errors: print("ERROR", m)
    print("%d errors, %d warnings" % (len(errors), len(warns)))
    sys.exit(1 if errors else 0)
