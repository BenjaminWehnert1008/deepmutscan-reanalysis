# D17 — BRCA1 saturation genome editing (Findlay et al. 2018, Nature; PMC6181777)

Built 23 Nov 2026. **All 13 targets are now resolved.** The stub's standing blocker —
"the reference needed for 10 of the 13 targets is not published anywhere I could find" — is closed.

## What was missing and where it came from

The three published FASTAs (exons 3, 5, 17) are plain **unedited** hg19 genomic sequence, so they could
not be used for the other ten, and they do not carry the fixed HDR/PAM marker edits that every SGE donor
installs. Both gaps are filled by `NIHMS1501643-supplement-4.xlsx` (Findlay 2018 Supplementary Table 2,
fetched from the PMC Open Access S3 mirror). Its `BRCA1` sheet, 304 rows, carries for each target:

* `BRCA1x<n>_SGE` — the donor, with the **fixed HDR/PAM edits in lowercase**;
* `BRCA1x<n>_PU1L_Seq` / `_PU1R_Seq` — the sequencing primer pair, adaptors
  `CTAAATGGCTGTGAGAGAGCTCAG` (L) and `ACTTTATCAATCTCGCTCCAAACC` (R).

The locus-specific 3' parts of PU1L/PU1R define the amplicon; the donor, aligned into it, defines the
edits. Three facts were proved before anything was built:

1. the PU1L/PU1R locus-specific parts land exactly at the two ends of the three published FASTAs
   (x3 1-26 / 196-216 = 216 nt; x5 1-25 / 193-214 = 214 nt; x17 1-23 / 189-211 = 211 nt);
2. each donor aligns forward from its amplicon start with mismatches **only** at its lowercase bases;
3. the published FASTAs carry zero mismatches against hg19 across every position the authors' own CADD
   files cover, i.e. they really are unedited reference.

## Files

| file | what it is |
|---|---|
| `D17_BRCA1x<n>_edited.fa` | 13 amplicon references, **HDR/PAM marker edits applied**, in gene (minus-strand) orientation. Header gives hg19 span, reading frame, BRCA1 codon range, c. range and every edit. |
| `codon_libraries/D17_BRCA1x<n>_codons.csv` | `--custom_codon_library` per target: WT codon + all 9 single-nucleotide neighbours, one row per **mutagenised** codon. Codons in the frame but outside the mutagenised window are deliberately absent, which locks them to wild type. |
| `D17_target_frames.tsv` / `.json` | the per-target run table (same numbers as below, plus the reference peptide). |
| `published/Findlay_et_al_2018_published_scores.csv` | the 3,893 published SNV scores — the correlation target. |
| `tables/Dace_amplicon_coords_hg19.txt` | amplicon start coordinates for the 14 follow-up targets (see "A second BRCA1 study"). |

## Per-target run parameters

`reading_frame` is 1-based inclusive **into that target's FASTA**; `brca1_codons` is the BRCA1 residue
range it spans under **NM_007294.3**.

| target | len | hg19 (chr17) | reading_frame | BRCA1 codons | CDS | fixed edits | published SNVs |
|---|---|---|---|---|---|---|---|
| BRCA1x2  | 224 | 41275980-41276203 | 91-168 | 1-26 | c.1-78 | 2 | 312 |
| BRCA1x3  | 216 | 41267676-41267891 | 97-147 | 28-44 | c.82-132 | 2 | 292 |
| BRCA1x4  | 201 | 41258418-41258618 | 70-144 | 46-70 | c.136-210 | 2 | 293 |
| BRCA1x5  | 214 | 41256820-41257033 | 62-148 | 72-100 | c.214-300 | 2 | 303 |
| BRCA1x15 | 208 | 41222886-41223093 | 3-149 | 1614-1662 | c.4840-4986 | 2 | 306 |
| BRCA1x16 | 203 | 41219573-41219775 | 64-150 | 1663-1691 | c.4987-5073 | 3 | 311 |
| BRCA1x17 | 211 | 41215840-41216050 | 85-159 | 1693-1717 | c.5077-5151 | 2 | 287 |
| BRCA1x18 | 202 | 41215265-41215466 | 79-117 | 1719-1731 | c.5155-5193 | 2 | 294 |
| BRCA1x19 | 208 | 41209012-41209219 | 68-151 | 1732-1759 | c.5194-5277 | 2 | 303 |
| BRCA1x20 | 199 | 41203009-41203207 | 74-127 | 1760-1777 | c.5278-5331 | 2 | 287 |
| BRCA1x21 | 198 | 41201076-41201273 | 65-136 | 1779-1802 | c.5335-5406 | 2 | 305 |
| BRCA1x22 | 192 | 41199586-41199777 | 58-117 | 1803-1822 | c.5407-5466 | 2 | 288 |
| BRCA1x23 | 206 | 41197672-41197877 | 61-180 | 1824-1863 | c.5470-5589 | 2 | 312 |

Total 3,893 published SNVs — the paper's own count.

## How the whole set was verified

Every number above was checked against **the authors' own published score table**, which annotates each
variant with `transcript_ID` = NM_007294.3, `transcript_position` (c.) and `aa_pos`:

* all 3,893 published coding positions fall inside the amplicon claimed for their experiment;
* for every one of them, the c. position derived from the hg19 RefSeq model equals the authors' own;
* translating each **edited** reference over its reading frame reproduces the published reference amino
  acid at every residue the table covers — 334 residues in all.

That last check is what proves the marker edits are harmless: **all 16 coding fixed edits are
synonymous** (the other 11 fall outside the reading frame). If any edit had changed a residue, the
reference peptide would have disagreed with the published `aa_ref` at that codon. Spot checks against
three independently famous BRCA1 positions also land correctly: C61 and C64 (RING, in x4), R1699 (BRCT,
in x17, and the edited codon there is still CGC = R), and M1775 (x20).

## Three marker edits live in the donor ARMS, not in the oligo

The `BRCA1x<n>_SGE` oligo spans only the mutagenised window, so a marker outside that window is carried
by the flanking linker/array primer instead. Scanning `LIN5`, `LIN3`, `Array_F` and `Array_R` for
lowercase found exactly three such edits, all outside their reading frames and so with no protein
consequence: **x4 amp 159 G>A** (Array_R), **x16 amp 165 C>G** (Array_R) and **x17 amp 182 C>G**
(in LIN3 *and* Array_R independently — and the same edit appears as `BRCA1x17 HDR_3_SNV = 182-X-G` in
the lab's own `BRCA1_editing_data.txt`). All three are applied. 27 fixed edits in total.

## The published score table independently confirms every marker position

A position carrying a fixed marker cannot be mutagenised, so it should be depleted of scored variants.
It is, and sharply:

| | 0 alts scored | 1 | 2 | 3 |
|---|---|---|---|---|
| the 24 marker positions inside a mutagenised window | 14 | 1 | 9 | **0** |
| the other 1,321 positions in those windows | 5 | 10 | 54 | **1,252** |

No marker position has a complete set of three alternatives, while 95% of ordinary positions do. And at
all **9 of 9** marker positions that do carry two alternatives, the one missing alternative is exactly
the marker base — a read carrying it is wild type for the construct, so it cannot be a variant. Neither
the oligo lowercase nor this depletion pattern depends on the other, which makes this an independent
confirmation of all 24 in-window markers.

The mutagenised window recovered from the published variant positions also matches each SGE oligo's
footprint exactly (x3 73-172, x5 51-159, x17 73-170) and, for x3 and x17, the lab's own
`mut_start`/`mut_end`.

## Numbering: do not use the CADD annotation

The authors' CADD input files (`input_files/CADD/BRCA1x<n>.cadd.1.6` in the companion repository) are
annotated against **ENST00000471181 / CCDS11456.2**, a 1,884-residue BRCA1 isoform carrying 63 extra CDS
nucleotides relative to NM_007294.3. Downstream of exon 10 its numbering therefore runs **21 codons
higher**: for x17 CADD reports protPos 1713-1739 where the published score table says 1692-1718. An
earlier note in the params stub ("Exon 17: pipeline codon 1 = residue 1714, add 1713") came from that
annotation and is **wrong for correlating against the published scores**. The correct offsets are the
`brca1_codons` column above; for x17, pipeline codon 1 = BRCA1 residue 1693.

## Two recorded quirks

* **x2**: the PU1L primer starts 11 nt above the `seq_start` the 2018 analysis code hardcodes
  (41276203 vs 41276192). The primer-defined amplicon is the physical one and contains every published
  variant for X2, so it is what is used here; the 11 nt are extra 5' flank and cost nothing.
* **x23**: the amplicon's in-frame span runs to codon **1864**, which is BRCA1's own terminator.
  `reading_frame` is set to 61-180 (codons 1824-1863) so the reference peptide holds no stop; the
  published scores only reach residue 1855, so nothing is lost. 61-183 would also run.

## Library type and error correction

All 3,893 published variants are single-nucleotide substitutions — this is an **SNV-only library**.
Per `error_correction_false_doubles.R` on dev `382a91a`, `false_doubles` fits only 2+1 and 3+1
codon/base cases and is therefore **inert** here (corrected == raw). Use `--error_correction wildtype`,
which this study supports directly: each amplicon has its own `X<n>_neg` wild-type-only library.

## A second BRCA1 study worth adding

The companion repository `phoebedace/BRCA1_SGE_HAP1_HMEC` is a **later, separate** BRCA1 SGE paper
(HAP1 and HMEC) covering 14 further amplicons — u1, x1, x3, x5, x6a, x10a, x10d, x10h, x10h2, x11,
x12a, x12b, i11, x17 — i.e. the promoter, 5'UTR and the whole exon 10/11 region that 2018 did not
touch. It ships its own amplicon FASTAs, amplicon start coordinates and unfiltered variant tables.
Only x3, x5 and x17 overlap the 2018 set, so it is largely new material. It is **already in the set as
X47**, with its own references under `ref/X47_BRCA1_refs/`.

**Cross-check against X47, and one real design difference.** X47's references were built from the
Dace repo's `BRCA1_editing_data.txt`; D17's from the 2018 supplement's lowercase donors. The two
routes share no inputs, and for the three common amplicons they agree exactly on amplicon length,
reading frame and residue range — including x17 = 1693-1717, so X47 did not fall into the CADD trap
either. Sequence-wise, x3 is identical and x17 now matches after the LIN3 edit was applied. **x5
genuinely differs**: the 2018 distal marker is at amp 145, Dace's at amp 76. The 2018 score table
settles it for D17 — amp 145 (hg19 41256889) has no scored variant at all, while amp 76 is scored.
Do not swap the two studies' x5 references.
