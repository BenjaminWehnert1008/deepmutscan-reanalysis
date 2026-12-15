# X33_PALB2_main - decisions and deviations

"Site-saturation functional screens identify PALB2 missense variants", Nature Communications 2025,
doi 10.1038/s41467-025-67252-z. Reads: SRA PRJNA1074372. Published scores: MaveDB urn:mavedb:00001278-a-1
(CC0), committed under `published/`.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 5 samplesheets, one per library (CC, WD40-1 to WD40-4), arm `none` only. Reference and reading frame per
  library from the FASTA headers in `ref/X33_PALB2/main_screens/`, built 23 Nov 2026 from the spliced
  NM_024675.4 CDS and verified against 3,090 published reference bases and 359 published wild-type residues.
- **Only `none`**, per the stub's note 5: one variant per clone, so a genuine two-codon allele does not
  exist in these libraries and the false-doubles estimator has nothing to fit. No wild-type-only library
  exists either, so the `wildtype` arm is impossible. X33 therefore supports the agreement claims but
  cannot demonstrate error correction.
- **Normalisation differs from the authors'** (stub note 6): they normalised depletion to wild-type PALB2,
  present in every library, while deepmutscan rescales on each run's own synonymous and stop variants - of
  which there are only about eight synonymous per library. Expect a constant offset; read Spearman first.
  The published table also aggregates every synonymous variant of a library into one `p.=` row, so
  synonymous variants cannot be compared one by one.
- **WD40 library 5 has no samplesheet** in this repository (only a rowlabels file), so it is not run; its
  reference exists.
- Mapping check: 8,202 published rows placed across the five amplicons with **zero** reference-residue
  mismatches.
- Decided before any correlation of these runs was looked at.
