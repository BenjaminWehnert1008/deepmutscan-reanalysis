# D20 VHL — amplicon references, reading frames and SNV codon libraries

Buckley DL / Francis Crick Institute VHL SGE. Companion code:
`github.com/FrancisCrickInstitute/VHL-SGE` (cloned 23 Nov 2026).

## Where these come from

The repo ships the authors' own alignment references at
`SGE_main_analysis/sh_input_files/fasta/*.fa` — nine amplicons, used unchanged here (one file per
amplicon, renamed with a `D20_VHL_` prefix and an informative header). The full VHL CDS
(`D20_VHL_CDS_NM_000551.fa`, 642 nt, 213 aa + stop, 0 internal stops) is the longest DNA literal in
`SGE_main_analysis/VHL_global_20240419.Rmd`. These are genomic amplicons, so each carries intronic
flanks and only part of it is coding.

## One pipeline run per amplicon. Eight are runnable; VHLx1p is not.

`--fasta ./ref/D20_VHL_refs/D20_VHL_<amplicon>.fa`

| amplicon | FASTA nt | `--reading_frame` | nt | codons | VHL residues | pipeline codon + N = residue |
|---|---|---|---|---|---|---|
| VHLx1c  | 253 | `98-253` | 156 | 52 | 1–52    | +0   |
| VHLx1c2 | 258 | `98-256` | 159 | 53 | 1–53    | +0   |
| VHLx1b  | 214 | `1-213`  | 213 | 71 | 22–92   | +21  |
| VHLx1a  | 206 | `3-155`  | 153 | 51 | 64–114  | +63  |
| VHLx1a2 | 206 | `3-155`  | 153 | 51 | 64–114  | +63  |
| VHLx2   | 254 | `69-191` | 123 | 41 | 114–154 | +113 |
| VHLx3a  | 237 | `70-237` | 168 | 56 | 154–209 | +153 |
| VHLx3b  | 225 | `3-140`  | 138 | 46 | 169–214 | +168 |
| ~~VHLx1p~~ | ~~211~~ | — | — | — | — | **NOT RUNNABLE** |

**VHLx1p is the promoter / 5' amplicon.** It contains no coding block at all — a search for any 25-nt
window of it in the VHL CDS finds nothing. deepmutscan scores codons inside a reading frame, so this
amplicon has nothing for it to score. Exclude it, and note in the manuscript that the published
promoter variants are outside the pipeline's scope (the same structural limitation as D19 BRCA2's
intronic SNVs).

**VHLx3b's last codon (pipeline codon 46, residue 214) is the stop codon.**
**VHLx1a and VHLx1a2 are byte-identical** in the authors' repo; they are separate sequencing
libraries against the same reference. **VHLx1c2 is VHLx1c extended by 5 nt**, reaching one extra
residue.

## Verification run 23 Nov 2026

For each of the eight coding amplicons, the exonic block was located by exact-substring search
against the CDS, the frame snapped to the first and last complete codon, and the amplicon's
translation compared residue-for-residue with the CDS translation over the same residue range.
**All eight match exactly, with no internal stops.** Together they cover **every one of VHL's 213
residues** plus the stop codon, with no gap. The nine amplicon lengths (206, 206, 214, 253, 258,
211, 254, 237, 225) reproduce the lengths an earlier independent pass recorded in the params stub.

## Codon libraries — `codon_libraries/D20_VHL_<amplicon>_codons.csv`

The library is SNV-level: at each codon only the 9 codons one nucleotide away from the reference
codon are present, never all 63. `--mutagenesis_type custom` with the matching per-amplicon CSV, so
the pipeline does not expect ~20× more codons than exist. 10 codons per row (asserted at build
time), 421 rows over the eight amplicons. Because these are derived from the authors' own alignment
references, the **PAM-protection edits are already baked in** — the allowed set is built around the
edited codon, which is what the reads actually carry.

## Error correction: `wildtype`, not `false_doubles`

See `params_stubs/D20_VHL.params.yaml`. In short: `false_doubles` fits the error rate from reads
carrying one multi-nucleotide codon change plus one single-nucleotide change, and an SNV-only library
contains no multi-nucleotide changes, so the estimator has nothing to fit. D20 is one of the few SGE
studies that can still be corrected, because it has a genuine wildtype-only library — the per-region
`_neg` samples, cells co-transfected with the HDR library and a gRNA targeting *HPRT1*, so VHL is
never cut and the amplicon is pure wild-type read on the same flowcell chemistry.
