# D16_TP53 - decisions and deviations

Kotler E et al. "A systematic p53 mutation library links differential functional impact to cancer
mutation pattern and evolutionary conservation." Molecular Cell 71(1):178-190 (2018),
doi 10.1016/j.molcel.2018.06.012. Published scores: MaveDB urn:mavedb:00000059-a-1 (CC0), committed
under `published/`.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 32 samplesheets, arm `none` only (one variant per clone, no wild-type-only library). One reference and
  frame per DBD sub-library: A 57-200, B 54-197, C 56-199, D 57-197 (48, 48, 48 and 47 codons = p53
  residues 102-149, 150-197, 198-245, 246-292).
- **The padded references are the right ones**, not the bare amplicons: the step-2 primers carry a 5-nt
  5' randomer, so each merged read is 10 nt longer than the amplicon. The stub's `fasta` path pointed at
  `samplesheets/D16_TP53/refs_padded/`, where the files are not; they are under `ref/refs_padded/`, and
  `scripts/make_params.py` uses that.
- **Published numbering**: hgvs_pro numbers the DNA-binding domain from 1, so the p53 residue is the
  published position plus 101. Checked against all four padded references: 6,518 placements, zero
  wild-type-residue mismatches.
- **Only the twelve H1299 time-course runs are compared.** The stub's own rule is to keep the HCT116 2D,
  3D, time-course and in-vivo arms as their own runs and never mix them with the H1299 time course, which
  is what the published RFS measures. Those twenty runs are reported but not compared.
- The published RFS is the median over the three H1299 time points while the samplesheets are one per time
  point, so each run is compared with that median. The published table also has several rows per protein
  variant with no nucleotide annotation to separate them, so the report averages them per amino-acid change.
- This is a designed plasmid library in human cells, not saturation genome editing, so there are no fixed
  HDR or PAM edits to carry in the reference.
- Decided before any correlation of these runs was looked at.
