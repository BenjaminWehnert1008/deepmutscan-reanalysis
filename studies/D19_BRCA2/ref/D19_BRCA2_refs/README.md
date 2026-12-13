# D19 BRCA2 DBD — use ../D19-amplicon_refs_hg19_PPE_patched.fa

> **Update 23 Nov 2026.** `per_region/` has been repopulated with the 14 PPE-patched amplicons (same
> content as the top-level file, one file each, headers intact), and **E26 was corrected**: Table S1's
> target-region cell holds only 67 of the 167 nt it declares, so E26's reference was 131 nt with a
> 19-codon frame and no PPEs applied. It is now 231 nt, frame 33-179, 49 codons, aa 3168-3216, all
> three PPEs applied and all three confirmed synonymous. See the D19 params stub for the full note.

This directory holds only `D19_BRCA2_design.json`: Supplementary Table S1 ("Target region design")
as structured data — per region the exon, target length, sgRNA(s), homology-arm length, the two
sequencing adaptors, both linkers, the target-region sequence, the PPE position/change/amino-acid
position, and the 3-nucleotide HDR marker position and change.

The reference FASTAs live one level up and were built earlier in this thread from the genome:
`D19-amplicon_refs_hg19_PPE_patched.fa` (use this one) and
`D19-amplicon_refs_hg19_reference.fa`, with `D19-per_region_fasta_and_reading_frame.tsv` giving the
reading frames, hg19/hg38 coordinates, CDS ranges and amino-acid ranges.

## Why this directory no longer holds FASTAs

I rebuilt the 14 amplicons independently from Table S1 on 23 Nov 2026 and compared them to that
earlier set. All 14 are byte-identical to `D19-amplicon_refs_hg19_reference.fa` — same lengths
(131–261 nt) and same sequence throughout, from a published design table rather than from the
genome. That is a clean independent confirmation of the earlier set, so a second copy without
reading frames is only a hazard. It was deleted.

## The two things that comparison corrected

1. **Table S1's "SGE target region sequence" is the WILD-TYPE sequence, not the as-edited donor.**
   The only positions where my table-derived amplicons differ from `PPE_patched` are the PAM/
   protospacer protection edits themselves — one per region, three for E18C, two for E21 and E23.
   So the PPE must be patched in; do not use the table's sequence as the reference. Lower case in
   that column does mark where the PPE sits (E15's lower-case g at target offset 177 is the PPE
   position) but the base printed there is the reference base. Lower case is used for other things
   too (11 lower-case bases in E16, 14 in E22, 10 in E23), so read the PPE from the coordinate
   columns, never from the case.

2. **E26's reference is 100 nt short in BOTH sets, and the error comes from the publisher's table.**
   Table S1 states a target length of 167 bp for E26 but its sequence cell holds only 67 nt. The
   earlier pass took its coordinates from that same truncated cell, so `D19_E26` is a 131 nt
   amplicon covering 19 codons (c.9502–c.9558) when it should be ~231 nt covering ~52. Its PPE could
   not be applied either (the amplicon carries T where the table expects C, and two of its three
   PPEs fall outside the window) — an independent sign that the published row is corrupt. E26 needs
   GRCh37 chr13 sequence, or the authors, before it is run. The other 13 regions are unaffected.

## Genome verification, 23 Nov 2026 — the references are now checked against the genome itself

`api.genome.ucsc.edu` is reachable from the environment this project now runs on, so the check the
earlier pass had to defer to the run machine was done here. Fetched: hg19 chr13:32,890,000–32,975,000,
hg38 chr13:32,315,000–32,400,000, and the MANE transcript ENST00000380152.8 (27 exons,
CDS 10,257 nt = 3,418 aa + stop, translating cleanly from M to the terminator with no internal stop).

Three checks, over all 14 regions:

1. **Coordinates and sequence.** Each `D19-amplicon_refs_hg19_reference.fa` entry was compared with
   the genome at **both** its stated GRCh37 and GRCh38 spans. **13 of 14 match base for base in both
   builds** — so the amplicon coordinates, the lengths and the build labelling in
   `D19-per_region_fasta_and_reading_frame.tsv` are all correct. **E26 is among the 13**, which
   independently confirms the 231-nt correction described above; the corrupt Table S1 cell was the
   only problem and it is fixed.
2. **The PPE patch.** `PPE_patched` differs from the reference set at exactly the positions the
   design table names, and nowhere else: one position in nine regions, two in E21 and E23, three in
   E18C and E26. 19 patched positions in all.
3. **Reading frames.** Translating each **patched** amplicon over its stated `--reading_frame`
   reproduces the MANE BRCA2 protein across its stated residue range — **14 of 14, zero
   disagreements**. That pins the frame, the strand, the codon numbering and the fact that every PPE
   inside a frame is synonymous, all at once.

### The one mismatch, and it is not an error

**E17 differs from the genome at exactly one base**: FASTA position 34, hg19 chr13:32,936,646 /
hg38 chr13:32,362,509 — the reference has **T**, the authors' design has **C**. It is **outside the
reading frame** (49–216), i.e. intronic, which is why check 3 still passes.

That position is **rs9534262**, and UCSC flags it `refIsMinor`, `diffMajor`, `commonAll` — the
genome's own reference base is the *minor* allele worldwide and `C` is the major one. So the design
carries the common allele, which is almost certainly simply the genotype of the cells that were
edited. **Use the authors' reference, not a fresh hg38 slice, for E17** — a plain genomic slice
would put a spurious mismatch in every single read of that amplicon.
