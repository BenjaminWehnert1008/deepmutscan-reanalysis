# X33 PALB2 — the six main-screen references

Built 23 Nov 2026 by the genomic-references thread, on top of the amplicon placement and reference-base
tables already in this folder. **The reference is now complete for four of the six libraries and
usable for all six.**

## What was missing and what closed it

Everything here except the actual nucleotides was already derived from the paper's own tables: the six
Methods primer pairs placed to CDS coordinates, the per-library windows and frames, and 3,090
reference bases recovered from the supplement's HGVS `c.` strings. The one gap was
**NM_024675.4 itself** — a public RefSeq sequence the old container could not reach.

`api.genome.ucsc.edu` is reachable from the environment this project now runs on, so the CDS was
spliced from hg38 chr16 (minus strand, 13 exons, `ncbiRefSeqSelect` NM_024675.4,
CDS 23,603,459–23,641,157) and is on disk as `X33_PALB2_NM_024675.4_CDS.fa`:
**3,561 nt = 1,186 codons + stop**, translating `MDEPPGKPLSCEEKE…IFVYHYS*` with no internal stop —
exactly the length the frames table predicted.

## Verification — three checks, all clean

1. **Reference bases.** `X33_PALB2_main_refbases_enriched.tsv` holds 3,090 single-base reference calls
   recovered independently from the supplement's HGVS strings. The spliced CDS agrees at
   **3,090 of 3,090, zero mismatches.** (`X33_PALB2_known_refbases.tsv` one level up: 3,036 of 3,036.)
   Two sources with no common ancestry — a genome assembly and the authors' variant nomenclature —
   agreeing at every position.
2. **Wild-type residues.** `X33_PALB2_wt_residues.tsv` lists 359 published WT residues. The
   translation matches **359 of 359.**
3. **Primer placement.** Each of the 10 locus-specific primer parts that were claimed to be in the
   CDS has **exactly one zero-mismatch match, at precisely the coordinate claimed** — all 10. And the
   two primers the earlier pass marked `NA` (`CC` Fw, `WD40-5` Rv) have **no match anywhere in the
   CDS**, confirming they really do sit in the pRNA-251-MCS-RMCE vector. The placement that had been
   inferred from partial reference bases is now exact.

## The six references

| file | CDS slice | len | `--reading_frame` | residues | mutagenised window |
|---|---|---|---|---|---|
| `X33_PALB2_CC.fa` | c.1–211 | 211 | 1-210 | p.1–70 | fasta 25–129 (p.9–43) |
| `X33_PALB2_WD40-1.fa` | c.2508–2808 | 301 | 2-301 | p.837–936 | fasta 59–256 (p.856–921) |
| `X33_PALB2_WD40-2.fa` | c.2725–3010 | 286 | 1-285 | p.909–1003 | fasta 40–237 (p.922–987) |
| `X33_PALB2_WD40-3.fa` | c.2912–3230 | 319 | 3-317 | p.972–1076 | fasta 51–248 (p.988–1053) |
| `X33_PALB2_WD40-4.fa` | c.3073–3414 | 342 | 1-342 | p.1025–1138 | fasta 88–285 (p.1054–1119) |
| `X33_PALB2_WD40-5.fa` | c.3310–3561 | 252 | 1-252 | p.1104–1187 | fasta 49–249 (p.1120–1186) |

One run per library — six runs. Every frame length is divisible by 3, every slice translates to the
right stretch of PALB2, and the five WD40 windows **tile p.856–1186 with no gap and no overlap**.
WD40-5's frame ends on the stop codon (p.1187), which is correct for the terminal library.

**Use `--reading_frame` as given, not the window.** The unmutagenised flanks inside each frame are a
free per-run error-rate control: nothing was designed there, so every non-reference call across them
is sequencing or PCR error measured in the same run as the signal. Score only the window when
correlating against published scores.

## Two incomplete ends — read this before running CC or WD40-5

The amplicon runs primer to primer, and for two libraries one primer sits in vector:

* **CC**: its forward primer is the vector MCS (SacI + BamHI + SpeI), so about **23 nt of the real
  amplicon 5' of c.1 is not available**.
* **WD40-5**: its reverse primer lies past the stop codon in vector, so about **22 nt 3' of c.3561 is
  missing**.

A merged read of those two libraries will therefore overhang the reference by ~20 nt at one end.
**That matters**: with `ext.args3 = '--fast -L 100 -O 12,12 -B 3'` an overhang of that size is
force-aligned as mismatches rather than clipped, so reads look like multi-codon mutants and library
filtering can discard them. This is the general failure mode now written up as
**`AGENT_RUNBOOK.md` §3.4c** — follow that section, which also carries the read-start check to run
before either of these references' first job. Two ways out, neither needing anything from outside:

1. **Recover the two flanks from the reads themselves and extend the FASTA** — the primer sequences
   are known, so the first few thousand reads of the matching PRJNA1074372 runs pin the vector bases
   exactly. **This is the preferred route** (§3.4c): trimming discards the only remaining evidence of
   what the missing flank was. It costs nothing once the FASTQs are being downloaded.
2. Failing that, **hard-trim the reads** to the reference span for those two libraries.

The four WD40-1…WD40-4 references are complete primer to primer and need neither step — but §3.4c's
read-start check still applies to them, and to every reference in this set, before first use.

## Still a permissive run, not a `custom` one

These are **designed** libraries (Ranomics for CC, TWIST for WD40 1–5) and their per-position codon
lists are not published, so there is no codon library here and `--mutagenesis_type` stays `nnn`. The
design files remain worth one email to Rick Boonen (Leiden UMC) — with them X33 becomes a clean
`custom` run. Note the consequence recorded elsewhere in this set: a designed library means **no
`false_doubles` demonstration** from this study, and `--fitness`'s synonymous anchor should be
checked after the run as usual.
