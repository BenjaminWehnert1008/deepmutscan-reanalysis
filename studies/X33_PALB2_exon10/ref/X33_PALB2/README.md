# X33 PALB2 — the six site-saturation screens are deposited after all

**Status change, 23 Nov 2026.** The X33 dossier says that for the six PALB2 cDNA site-saturation
screens "none found — no second BioProject, GEO series, ENA study, Zenodo or figshare deposit is
linked to this paper". That is wrong, and the paper says so itself. From the Data availability
statement, verbatim:

> The raw NGS data from the site-saturation functional screens and SGE have been deposited in the
> Sequence Read Archive (SRA, https://www.ncbi.nlm.nih.gov/sra/, accession nr. PRJNA1074372) and in
> the Gene Expression Omnibus (GEO, https://www.ncbi.nlm.nih.gov/geo/, accession nr. GSE255117),
> respectively.

So **PRJNA1074372 is the main screens** and GSE255117 (= PRJNA1073543, already in the record) is the
exon-10 SGE validation. The two accessions are different experiments, not duplicates.

Both arms of this paper are now runnable: this note covers the six main screens, and `sge/` covers the
exon-10 SGE validation, whose reference was rebuilt from its mutagenesis primers on the same day.

Paper: "Site-saturation functional screens identify PALB2 missense variants associated with increased
breast cancer risk", Nature Communications 2026;17(1):775, doi 10.1038/s41467-025-67252-z, PMC12824253.
Submitting centre Leids Universitair Medisch Centrum; BioProject contact Rick Boonen; grant KWF 12754
"Cancer Risk Assessment through Functional Testing". The BioProject record itself links no publication,
which is why an accession-first search did not connect the two.

## Why the deposit looks like a mouse study

Every run is registered under **Mus musculus (TaxID 10090)** with `LibraryName` "mESC genomic DNA
isolation-N". That is correct and is not a species mix-up. The assay re-introduces **human** PALB2 cDNA
by RMCE into Trp53-KO/Palb2-KO **mouse** ES cells, and the sequenced material is mouse genomic DNA
carrying the human transgene. The reference for the pipeline is therefore the **human PALB2 cDNA**, and
human ClinVar labels do apply to the scored variants — which matters for the clinical-classification
claim.

## The design, and the full run census

Three nested levels, all legible in the SRA sample names
(`<library>_integration-<i>_replicate-<r>_<min|plus>-PARPi_S<n>`):

* **library** — six designed libraries. CC from Ranomics; the five WD40 libraries from TWIST, each
  supplied as a 1,071 bp double-stranded fragment carrying the entire WD40 region with common flanks,
  cloned into the RMCE vector by Gibson assembly.
* **integration** — an independent integration of the library into 100 × 10⁶ mES cells. The paper calls
  these the biological replicates: "six times the CC library and three times each WD40 library".
* **replicate** — "3 technical replicates" of the PARPi sensitivity assay per integration.
* **arm** — `min-PARPi` is the non-treated control, `plus-PARPi` is the PARP-inhibitor arm. The
  published score is "the ratio of variant frequencies before and after PARPi treatment", so
  **min = input, plus = output**.

| library | aa window | cDNA window | runs in deposit | enumerated here | complete input/output pairs |
|---|---|---|---|---|---|
| CC-library     | p.L9–p.K43      | c.25–129    | 36 | 36 | 18 |
| WD40-library-1 | p.Q856–p.Q921   | c.2566–2763 | 18 | 18 | 9 |
| WD40-library-2 | p.I922–p.Q987   | c.2764–2961 | 16 | 16 | 8 |
| WD40-library-3 | p.Q988–p.D1053  | c.2962–3159 | 18 | 18 | 9 |
| WD40-library-4 | p.S1054–p.L1119 | c.3160–3357 | 18 | 11 | 4 |
| WD40-library-5 | p.E1120–p.S1186 | c.3358–3558 | 18 | 2  | 0 |
| plasmid pools  | one per library | —           | 6  | 6  | — |

**130 runs in total, SRR27913682–SRR27913811**, matching the record's 130 SRA experiments and 130
BioSamples (SRX23573245–SRX23573374, SAMN39858039–SAMN39858168). That census is arithmetically closed:
36 + 18 + 16 + 18 + 18 + 18 + 6 = 130, and WD40-library-2 really does hold 16 rather than 18 (one
integration is missing a technical-replicate pair). 107 runs are enumerated in
`PRJNA1074372_run_table.tsv`; the 23 still unread are listed in `PRJNA1074372_runs_not_yet_read.txt`
and are all WD40-library-4 or -5. They were not read because this container is rate-limited by SRA, not
because they are absent. On the cluster, one command closes the gap:

```
pysradb metadata SRP488900 --detailed        # or: esearch -db sra -query PRJNA1074372 | efetch -format runinfo
```

Re-run `samplesheets/X33_PALB2/` afterwards so libraries 4 and 5 get their full 9 replicate pairs.

Read layout for all runs: PAIRED, AMPLICON, GENOMIC (the six plasmid runs are LibrarySource OTHER),
Illumina MiSeq, `avgLength` 456–597 — i.e. roughly 2×230 to 2×300, so mates overlap comfortably for a
~200 nt mutagenised window plus primers. Released 2024-12-31; the BioProject was registered 2024-02-07.
(The earlier note in `RUN_ORDER.md` saying "public since 2025-01-03, roughly 97 runs" was wrong on both
counts.)

## Files here

| file | what it is |
|---|---|
| `PRJNA1074372_run_table.tsv` | 107 runs: Run, LibraryName, SampleName, avgLength, spots |
| `PRJNA1074372_runs_not_yet_read.txt` | the 23 accessions still to enumerate |
| `X33_PALB2_libraries.tsv` / `.json` | the six libraries with their aa and cDNA windows and sample counts |
| `X33_PALB2_known_refbases.tsv` | **3,036 of the 3,558 CDS positions with their reference base**, derived from HGVS `c.` notations in four independent supplementary tables, zero conflicts |
| `X33_PALB2_wt_residues.tsv` | 359 wild-type residues named by the paper's own variant tables |
| `X33_PALB2_library_composition.tsv` | per position × per substitution abundance in the plasmid library (Supplementary Fig. 1b) |
| `X33_PALB2_library_validation_notes.txt` | the paper's own coverage statements per library, verbatim |
| `X33_PALB2_published_scores.tsv` | 7,118 scored variants: depletion score, s.e.m., functional classification |
| `X33_PALB2_per_integration_scores_CC.tsv` / `_WD40.tsv` | the same scores **per integration** (6 for CC, 3 per WD40 library) |
| `supp_main/` | the retrieved supplementary files and the JATS full text |
| `sge/` | the **other arm**: the exon-10 SGE reference (194 nt, as-built and wild-type), its codon library and its own README |

## The reference: what exists and what has to be fetched

**No reference FASTA is written here, deliberately.** The construct sequence is not published —
pRNA-251-MCS-RMCE (TaconicArtemis) carrying human PALB2 cDNA under an Ef1α promoter — and the screen
amplicon primers are not given either (Supplementary Data 6 holds only the SGE primers). What the
reference needs is the human PALB2 cDNA, which is simply **NM_024675.4**, a public RefSeq sequence this
container cannot reach (api.genome.ucsc.edu, rest.ensembl.org, rest.uniprot.org and the NCBI E-utilities
are all blocked here; only the PMC S3 mirror is open).

So instead of guessing, the reconstruction was carried as far as the supplement allows and turned into a
**verification gate**. On the cluster, fetch NM_024675.4 and check it before use:

1. every one of the 3,036 positions in `X33_PALB2_known_refbases.tsv` must match — these came from four
   independent tables (gnomAD, ClinVar, SpliceAI, the screen table) with **zero conflicts** between them;
2. every one of the 359 residues in `X33_PALB2_wt_residues.tsv` must match the translation. Of the 359,
   214 codons are fully determined by the known bases alone and **all 214 translate to exactly the
   residue the paper names**, which is what makes the gate meaningful rather than circular.

Only after both pass should the CDS be cut into the six per-library references. This matters: the X25
UBE2I trap in `AGENT_RUNBOOK.md` §3.4 is precisely a reference that was right everywhere except at one
base inside a scored window, and the run finished normally and silently.

Two further points for whoever builds the references:

* **The CC amplicon may run off the 5′ end of the CDS.** Its window is c.25–129, and an amplicon of
  ~450–590 nt centred there reaches into the vector's 5′ sequence, which is not public. A CDS-only
  reference still works because BWA-MEM soft-clips the overhang — the same resolution used for X42
  MUTYH — but the amplicon ends must be read off the pileup rather than assumed.
* **Each WD40 construct carries the entire WD40 region**, not just its own window, so all five WD40
  libraries share sequence. The amplicons are what separate them. Do not merge them into one run.

## Mutagenesis type: why `nnn`, and what to ask the authors for

These are **designed** libraries, not degenerate-codon libraries, so none of deepmutscan's
`--mutagenesis_type` options describes them exactly. The per-position codon identities are not
published anywhere: the `Nucleotide variant` column of the source data reads `n/a` for every screened
variant, and the 789 `c.` notations that do appear in the supplement are gnomAD/ClinVar nucleotide
variants matched to the protein change, not the library's own codons.

`--mutagenesis_type nnn` is therefore the honest declaration, and the cost is bounded: the libraries are
near-complete at amino-acid level (95.3% for CC, 90.9–99.9% per WD40 library), so a per-position codon
set built from "all codons encoding the amino acids actually present" would still be ~55–60 of 64
codons. The tightening is not worth the extra assumption. **Record this as a limitation of the X33
comparison**: the in-library denominator is wider than the true designed library, which inflates the
apparent off-library fraction and weakens the `false_doubles` estimator for this study specifically.

Worth asking the authors for: the Ranomics and TWIST design files (the per-position codon lists), and
the screen amplicon primers. Both would turn this into a clean `custom` run.

`X33_PALB2_library_composition.tsv` is the next best thing and is useful on its own: it says which
substitutions the plasmid library actually contained, so the re-analysis is not expected to recover
variants that were never there. Its blank-cell tally reproduces the paper's own arithmetic exactly for
CC (33), WD40-1 (1), WD40-3 (120) and WD40-4 (1), and differs by two cells for WD40-2 (24 vs 22) and
WD40-5 (5 vs 3), so treat it as indicative of completeness rather than as an exact inventory. One
source typo was corrected: the column labelled `Ala99` sits between `Phe994` and `Glu996` and is
`Ala995`.

## Blinding

Everything used to fix parameters here — the library windows, the run census, the composition matrix,
the reference bases — comes from Methods text, design tables and repository metadata. The two score
files are written out for the later correlation step and their values were not inspected while choosing
parameters, in line with the provenance rule in `AGENT_RUNBOOK.md`.

Source of the supplementary files: `https://pmc-oa-opendata.s3.amazonaws.com/PMC12824253.1/`.
`41467_2025_67252_MOESM11_ESM.xlsx` (the 101 MB Source Data workbook) was deleted after extraction to
keep the shared folder small; re-fetch it from that prefix if the other sheets are ever needed.
