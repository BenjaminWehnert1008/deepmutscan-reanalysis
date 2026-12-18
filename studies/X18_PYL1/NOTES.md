# X18_PYL1 - decisions and deviations

"The genetic architecture of an allosteric hormone receptor", Nature Communications 2026,
doi 10.1038/s41467-026-70341-2 (Lehner lab). Reads: ENA PRJEB87631. Published scores: MaveDB
urn:mavedb:00001287-a-1 .. 00001300-a-1, all CC BY 4.0.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 77 samplesheets x arms `false_doubles` (primary, from the stub) and `none` = 154 runs.
- Per-sheet reference and reading frame from the nine block references built 23 Nov 2026 from the
  authors' own deposited plasmids (`ref/X18_PYL1_refs/README.md`); each FASTA header carries its frame.
  The samplesheets say `abundancePCA` where the reference files say `aPCA`; `scripts/make_params.py`
  maps between them.
- **Published scores committed** (CC BY 4.0, each score set's own `license.shortName`):
  `published/fetch.sh` pulls the fourteen score sets from the MaveDB API - twelve GluePCA conditions of
  the main (+)-ABA dose series and the two abundancePCA conditions - with SHA256SUMS.
- **Block offsets, derived not assumed.** Each block's translated reading frame was located in the
  authors' own 221-aa target sequence from MaveDB, and each match is unique: pipeline codon 1 is PYL1
  residue 33 (block1), 79 (block2), 125 (block3), 171 (block4), 118 (GluePCA block5). The mapping then
  re-checks every published wild-type residue against the reference codon and refuses on a mismatch;
  all 91,430 mapped rows pass.
- **One unit per samplesheet, not per condition.** Blocks are not pooled inside a unit: two blocks give
  the same residue different codon indices, so a (position, wild type, mutant) key could collide between
  blocks and silently average two different variants.
- **GluePCA block 5 is compared at two concentrations only.** It has its own, finer dose series (0 pM to
  2500 uM in 21 steps) and its peptide is the junction of blocks 2 and 3, so it is not part of the
  deposited main series; only its 0 pM and 2500 uM points are the same conditions as deposited sets.
  The other nineteen block-5 runs are reported but not compared.
- The abundancePCA plasmid pMS252 is recoded (its own FASTA header says so), which is why its own
  sequence is used and the native PYL1 CDS never substituted.
- Decided before any correlation of these runs was looked at.
