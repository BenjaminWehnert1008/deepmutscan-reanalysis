# X35 FKS1 / FKS2 — five hotspot references from sacCer3

Durand et al., *GENETICS* 2026 — echinocandin resistance DMS in *S. cerevisiae*. Companion repos
`github.com/Landrylab/Durand_et_al_2026` (gyōza) and `Durand_et_al_2024` (DiMSum), cloned 23 Nov 2026.

The library is **chromosomal, not plasmid-borne**, so the flank *is* the reference genome and there is
no vector to hunt for. Each reference is 300 nt of native CDS, the mutagenised window, and 300 nt of
native CDS, taken from sacCer3 at the coordinates below.

| file | locus | sacCer3 | nt | `--reading_frame` | codons | first residue (`Pos_start`) |
|---|---|---|---|---|---|---|
| `X35_FKS1_HS1_sacCer3.fa` | FKS1 HS1 | chrXII:811,611-812,237 | 627 | `301-327` | 9 | 639 |
| `X35_FKS1_HS2_sacCer3.fa` | FKS1 HS2 | chrXII:813,753-814,376 | 624 | `301-324` | 8 | 1353 |
| `X35_FKS2_HS1_sacCer3.fa` | FKS2 HS1 | chrVII:549,938-550,561 | 624 | `301-324` | 8 | 659 |
| `X35_FKS2_HS2_sacCer3.fa` | FKS2 HS2 | chrVII:552,077-552,700 | 624 | `301-324` | 8 | 1372 |
| `X35_FKS1_HS3_sacCer3.fa` | FKS1 HS3 | chrXII:811,764-812,396 | 633 | `301-333` | 11 | 690 |

**Paper residue = (codon index within `--reading_frame`) + `Pos_start` − 1.** 300 is divisible by 3,
so the whole construct is in frame; do **not** widen the frame, or the pipeline will score positions
that were never mutagenised.

`--mutagenesis_type nnk` for all five (`codon_mode` NNK in the authors' `wt_seq.csv`, and a literal
`NNK` insertion in their oligo-pool notebook). No `--custom_codon_library` needed.

## Verification run 23 Nov 2026 — ten checks per window, all passed

The sequence came from the UCSC sacCer3 REST API; everything it is checked against came from the
authors' own files, so the agreement is between two sources with no common ancestry:

- window length equals the requested span;
- the 30-nt cutadapt 5′ anchor from `layout.csv` (`N_forward`, before the `...`) sits at **271-300**;
- the `wt_seq.csv` core sits at **301** and runs to the frame end;
- the 30-nt 3′ anchor (`N_forward`, after the `...`) sits immediately after the core;
- `revcomp(N_reverse)` equals that 3′ anchor (all four paired hotspots);
- exactly 300 nt of flank on each side;
- the core translates to the expected peptide — FLVLSLRDP (639), DWVRRYTL (1353), LILSLRDP (659),
  DWVRRYTL (1372), LDTYLWYIIVN (690);
- no internal stop anywhere in the window; core length divisible by 3; `codon_mode` is NNK.

## ⚠ Do not build these from the authors' notebook constants

`pre/notebooks/generate_oPools.ipynb` carries convenient `*_left_300bp` / `*_right_300bp` strings.
**Two of them disagree with the genome.** `FKS1_HS1_left_300bp` differs at two third-codon-position
sites (chrXII:811,850 and 811,886 — notebook G/C, genome A/T) and its last 30 nt read
`TTTGCCGCCAAATAT…` where the cutadapt anchor that actually matched the reads reads
`TTTGCTGCCAAATAT…`, so the genome is right and the constant is wrong. `FKS1_HS2_left_300bp` differs at
four sites, **two of them non-synonymous** (genome …K-T-D-**V**-L-**V**-P-I-G… vs notebook
…K-T-D-**A**-L-**F**-P-I-G…); those residues are not the Fks2 paralog sequence either, so it is an
error in the constant, not a strain difference.

## ⚠ FKS1-HS3 cannot be run

Its 15 deposited runs are Element AVITI **single-end** 150 nt, and paired input is mandatory
(`AGENT_RUNBOOK.md` §3.7b(i)). The reference is kept here so that nothing has to be re-derived if
single-end support ever lands. The other four hotspots are NovaSeq 6000 paired 2×151.

## Two things to carry into the write-up

- **Every sequenced pool is NNK singles *mixed with* ortholog haplotypes** (`pool_type = single_ortho`
  on all 125 layout rows) at Hamming distance 2-7 in the same 24-33 nt window. That violates the
  single-codon assumption behind `--error_correction false_doubles`, so some of what the estimator
  reads as false doubles are real spiked molecules and the inferred error rate may be biased upward.
  Run `false_doubles` for the primary result and `none` as a control, and report both.
- **The authors divide their log ratios by measured mitotic generations per condition**
  (`nbgen.csv`, ~2.3 to ~6.9); deepmutscan does not. The scales differ by a per-condition constant, so
  the correlation must be Spearman **per condition**, never pooled across compounds.
