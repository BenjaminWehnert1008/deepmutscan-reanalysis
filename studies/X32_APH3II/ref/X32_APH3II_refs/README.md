# X32 APH(3')-II — reference and codon libraries, wired up 23 Nov 2026

Nothing new was retrieved for this study. Everything here was already on disk, in
`ref/X32-APH3II_neo_ORF_KKA2_KLEPN_opt.fa` and `ref/X32-gku511_programmed_codon_table.tsv`, and had
never been turned into run parameters — the stub still read `fasta: FILL_ME`. This directory closes
that gap.

Melnikov et al., *Nucleic Acids Research* 2014, gku511. ORF `KKA2_KLEPN_opt`, 795 nt = 264 aa + stop.

## What makes this study unusually clean

**The authors published their oligo order, so the codon library is exact rather than inferred.**
`X32-gku511_programmed_codon_table.tsv` has 4,997 rows, one per designed oligo variant, each with its
ORF codon index, wild-type codon, mutant codon and tile. Reading it gives:

* **263 positions, codons 2–264** — position 1 (the start Met) and 265 (the stop) were not mutagenised.
* **exactly 19 mutant codons at every position**, min = median = max. This is a designed
  one-codon-per-substitution library covering the 19 non-wild-type amino acids, not a degenerate one.
* **all 263 wild-type codons match the ORF exactly, zero mismatches** — which is the check that the
  table and the FASTA describe the same construct.

So `--mutagenesis_type custom` is not an approximation here, unlike X33 PALB2 where the designed codons
were never published.

## Tiles

Six oligo tiles, abutting and covering codons 2–264 with no gap or overlap:

| tile | codons | ORF nt | positions |
|---|---|---|---|
| A1 | 2–47 | 4–141 | 46 |
| B1 | 48–93 | 142–279 | 46 |
| A2 | 94–139 | 280–417 | 46 |
| B2 | 140–185 | 418–555 | 46 |
| A3 | 186–231 | 556–693 | 46 |
| B3 | 232–264 | 694–792 | 33 |

## How to run it

**Use the whole ORF as the reference for every tile**, not a cut-down amplicon:

```
fasta:                ref/X32_APH3II_refs/X32_APH3II_ORF.fa
reading_frame:        1-795
mutagenesis_type:     custom
custom_codon_library: ref/X32_APH3II_refs/codon_libraries/X32_APH3II_tile<T>_codons.csv
```

This deliberately avoids the frame-local indexing trap documented in X42's stub: because the reference
is the whole ORF and the reading frame starts at nucleotide 1, **the codon index the pipeline computes
is the ORF codon number**, so the `Position` column needs no offset. Cutting per-tile references would
reintroduce the offset for no benefit.

The cost is that four fifths of the reference has no coverage in any one tile's run, so expect
`--aimed_cov` warnings outside the tile's own window. That is cosmetic. Read coverage inside the tile's
codon range as the real number.

`X32_APH3II_wholeORF_codons.csv` is the union of all six, for a single run over pooled tile libraries
if that is ever wanted. Prefer the per-tile files: they make a variant observed outside its own tile
count as off-library, which is the correct and more informative behaviour.

Note from the FASTA header, worth keeping: the authors aligned to **concatenated copies** of this ORF
with BWA 0.5.9 and used no vector flank. We do not need to imitate that — a single copy plus BWA-MEM
soft-clipping handles the tile amplicons — but it means any primer-side overhang will clip rather than
mismatch, so do not read a low alignment-identity warning at the tile edges as a reference error.
