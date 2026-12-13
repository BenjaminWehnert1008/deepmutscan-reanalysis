# X18 PYL1 — nine block references, built and verified 23 Nov 2026

The stub declared `fasta: ./ref/X18_PYL1.fa`, which **did not exist**: the construct had been worked out
but never written to disk. Built here from the authors' own deposited plasmids.

**Source.** `github.com/lehner-lab/ABA_receptor`, `data/GluePCA_plasmids/` (sparse clone, 23 Nov 2026).
`pMS-GluePCA1.fasta` = `pMS167`, **7,730 bp**; `pMS-PYL1-PYL1.fasta` = `pMS252 - recoded`, **7,367 bp**.
Both lengths match the stub's independent reading of Supplementary Table S1B exactly.

**`pMS252` is recoded** — its own FASTA header says so. That is why the native PYL1 CDS must never be
substituted for it: a recoded ORF differs at many silent sites and would wreck codon calling.

**Recipe, from the stub.** Each block reference is the reverse complement of a 1-based inclusive plasmid
slice (the ORF sits on the minus strand), covering the mutagenised block plus ~150 nt of real flanking
construct on each side. The reading frame is stated in each FASTA header.

| file | plasmid | slice (revcomp) | amplicon | `--reading_frame` |
|---|---|---|---:|---|
| `X18_PYL1_GluePCA_block1.fa` | pMS167 | 3496..3933 | 438 nt | 151-288 |
| `X18_PYL1_GluePCA_block2.fa` | pMS167 | 3358..3795 | 438 nt | 151-288 |
| `X18_PYL1_GluePCA_block3.fa` | pMS167 | 3220..3657 | 438 nt | 151-288 |
| `X18_PYL1_GluePCA_block4.fa` | pMS167 | 3103..3519 | 417 nt | 151-267 |
| `X18_PYL1_GluePCA_block5.fa` | pMS167 | 3283..3678 | 396 nt | 151-246 |
| `X18_PYL1_aPCA_block1.fa` | pMS252 | 3133..3570 | 438 nt | 151-288 |
| `X18_PYL1_aPCA_block2.fa` | pMS252 | 2995..3432 | 438 nt | 151-288 |
| `X18_PYL1_aPCA_block3.fa` | pMS252 | 2857..3294 | 438 nt | 151-288 |
| `X18_PYL1_aPCA_block4.fa` | pMS252 | 2740..3156 | 417 nt | 151-267 |

**Verification, all nine passing.** Every reading frame is divisible by 3, and every frame translates to
the block peptide the stub recorded *before* these files were built — block1 `TQDEFTQLSQSIAEFHTYQLG…`,
block2 `FDRPQIYKHFIKSCNVSEDFEMRVG…`, block3 `LLDDDRRVTGFSITGGEHRLRNYKS…`, block4
`ESYVVDVPEGNSEEDTRLFADTVIRLNLQKLASITEAMN`, block5 `TSRERLDLLDDDRRVTGFSITGGEHRLRNYKS`. The two sources
of that peptide are independent, so a match is a real check rather than a restatement.

GluePCA has five blocks and the homodimer aPCA four; block 5 of GluePCA has no aPCA counterpart. Note
that GluePCA block 5 overlaps blocks 2 and 3 (its peptide is their junction), so do not treat the five
as a disjoint tiling.

**Not built here:** `--custom_codon_library`. The design is tiled NNK over 39-46 positions per block, so
`--mutagenesis_type nnk` is legitimate; a per-position CSV from Table S1D would be tighter.

`pMS-GluePCA2/3` and the pMS190/pMS153 benchmark plasmids (GID1A-GAI, FKBP12-FRB) are **not** PYL1 DMS
constructs — do not use them.
