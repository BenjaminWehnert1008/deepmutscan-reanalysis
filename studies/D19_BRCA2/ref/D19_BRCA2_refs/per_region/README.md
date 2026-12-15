# D19 BRCA2 (Huang et al., SGE of BRCA2 exons 15-26) — per-region references

Split 23 Nov 2026 from the single authoritative multi-FASTA
`ref/D19-amplicon_refs_hg19_PPE_patched.fa` into one file per sequenced region, because
nf-core/deepmutscan takes exactly one `--fasta` and one `--reading_frame` per run. Nothing was
edited: each file is the byte-identical record for its region, only separated.

**One pipeline run per region. 13 of the 14 are runnable; E26 is not — see below.**

| region | file | FASTA nt | `--reading_frame` | nt | codons | BRCA2 residues | pipeline codon + N = residue |
|---|---|---|---|---|---|---|---|
| E15  | `D19_BRCA2_E15.fa`  | 248 | `41-220` | 180 | 60 | 2480–2539 | +2479 |
| E16  | `D19_BRCA2_E16.fa`  | 259 | `35-220` | 186 | 62 | 2540–2601 | +2539 |
| E17  | `D19_BRCA2_E17.fa`  | 254 | `49-216` | 168 | 56 | 2603–2658 | +2602 |
| E18N | `D19_BRCA2_E18N.fa` | 236 | `39-215` | 177 | 59 | 2660–2718 | +2659 |
| E18C | `D19_BRCA2_E18C.fa` | 245 | `35-211` | 177 | 59 | 2719–2777 | +2718 |
| E19  | `D19_BRCA2_E19.fa`  | 246 | `53-208` | 156 | 52 | 2778–2829 | +2777 |
| E20  | `D19_BRCA2_E20.fa`  | 212 | `31-174` | 144 | 48 | 2830–2877 | +2829 |
| E21  | `D19_BRCA2_E21.fa`  | 189 | `40-159` | 120 | 40 | 2879–2918 | +2878 |
| E22  | `D19_BRCA2_E22.fa`  | 261 | `33-230` | 198 | 66 | 2919–2984 | +2918 |
| E23  | `D19_BRCA2_E23.fa`  | 228 | `33-194` | 162 | 54 | 2986–3039 | +2985 |
| E24  | `D19_BRCA2_E24.fa`  | 234 | `47-184` | 138 | 46 | 3040–3085 | +3039 |
| E25N | `D19_BRCA2_E25N.fa` | 211 | `64-183` | 120 | 40 | 3087–3126 | +3086 |
| E25C | `D19_BRCA2_E25C.fa` | 218 | `27-149` | 123 | 41 | 3127–3167 | +3126 |
| ~~E26~~ | ~~`D19_BRCA2_E26.fa`~~ | ~~131~~ | ~~`33-89`~~ | ~~57~~ | ~~19~~ | ~~3168–3186~~ | **DO NOT RUN** |

Full per-region metadata (amplicon coordinates in GRCh37 and GRCh38, primer and linker lengths,
`c.` ranges, PAM-protection positions, HDR intronic markers) is in
`ref/D19-per_region_fasta_and_reading_frame.tsv`, one row per region in the same order.

## Verification run 23 Nov 2026

- Every file's length equals the `amp_len` column of the TSV: 14/14.
- Every reading frame is divisible by 3, codon-boundary aligned, and translates with **0 internal
  stop codons** in all 14 regions.
- Codon count equals the stated residue count in all 14 regions.
- Translated residues 2480–3186 are contiguous apart from exactly five positions — **2602, 2659,
  2878, 2985, 3086** — each of which is a codon split across an exon boundary and therefore not
  assayable from any single amplicon. That the missing positions are precisely the exon junctions,
  and nothing else, is the strongest available check that all 14 frames are anchored correctly.
- Three independently known BRCA2 residues land where they should: **W2626** (E17 pipeline codon 24),
  **D2723** (E18C codon 5), **G2748** (E18C codon 30).

## E26 was excluded, and was then rebuilt — this section is superseded

**Superseded 15 Dec 2026.** `D19_BRCA2_E26.fa` is now the full 231 nt amplicon
(`state=PPE_PATCHED applied=32971109C>G;32971151A>G;32971154C>A`, `reading_frame=33-179`, 49 codons),
matching `ref/D19-per_region_fasta_and_reading_frame.tsv` and its 49-position codon library, and the
header records the fix (`FIXED_23Nov2026_TableS1_target_cell_was_truncated_67nt_of_167`). **E26 is run
like the other thirteen regions.** The table above still shows the old struck-through row; the FASTA
headers and the TSV are authoritative. What follows is the original finding, kept for the record.

## E26 was excluded, and the fault is the publisher's

Table S1 states a 167 bp target region for exon 26 but its sequence cell holds only **67 nt**. Both
the earlier reference set and this one inherit that truncation, so `D19_BRCA2_E26.fa` covers 19
codons where it should cover roughly 52, and E26's PAM-protection edit could not be applied either
(the TSV records two of its three PPE positions as `OUTSIDE_AMPLICON`). **Do not run E26 until it is
rebuilt from GRCh37 chr13 around 32,971,003–32,971,133. The other 13 regions are unaffected.**

## Per-region PAM-protection edits

Each region carries its own synonymous protection edit(s) at and near its guide's PAM, differing per
region — they are listed in the TSV's `PPE_positions_GRCh37` column and are already patched into
these sequences (that is what `_PPE_patched` in the source filename means). Use the region's own
file; never pool regions against one shared reference, or every other region's edits read as
variants. Expect those positions to appear in the library annotation as designed synonymous changes.
