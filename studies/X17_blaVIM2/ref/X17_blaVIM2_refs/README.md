# X17 blaVIM-2 — reference and tiling, recovered from the authors' own analysis code

Chen J et al., *eLife* 2020;9:e56707, "Comprehensive exploration of the translocation, stability and
substrate recognition requirements in VIM-2 lactamase". Companion code:
`github.com/johnchen93/DMS-FastQ-processing` (cloned 23 Nov 2026).

## Where the sequence comes from

`identify_variants.py` (also `filter_nosel_library.py`, `count_wt_errors.py`) hard-codes the
wild-type VIM-2 ORF as `vim_wt_dna`, a Python list of **seven string literals that are exactly the
seven library groups**. Concatenated: **804 nt**. Written out here as
`X17_blaVIM2_ORF.fa`. This is the authors' own reference, not a reconstruction — the same string
their variant caller compared every read against.

## Verification run 23 Nov 2026

- 804 nt, divisible by 3, **268 codons**, **0 internal stop codons**, terminal codon is a stop.
- Protein begins `MGFKLLSKLLVYLTASIMAIASPLAFS` — the periplasmic signal peptide the paper's
  translocation analysis is about.
- Carries the subclass-B1 metallo-β-lactamase zinc motifs: `…STHFHDDRVGG…` (the H-x-H-x-D motif) and
  `…YGGCAIYELSRT…` (the C221 cysteine). Unmistakably a VIM-type MBL.
- The seven literal segments are 117 ×6 then 102, and they match the `offset`/`length` columns of
  `sample_reference.xlsx` sheet `trim_info` exactly: offsets 0, 117, 234, 351, 468, 585, 702.
  **The seven tiles cover all 804 nt with no gap and no overlap.**

## One pipeline run per library group

`--fasta ./ref/X17_blaVIM2_refs/X17_blaVIM2_ORF.fa` for all seven.

| group | `--reading_frame` | nt | codons | VIM-2 residues | pipeline codon + N = residue |
|---|---|---|---|---|---|
| 1 | `1-117`   | 117 | 39 | 1–39    | +0   |
| 2 | `118-234` | 117 | 39 | 40–78   | +39  |
| 3 | `235-351` | 117 | 39 | 79–117  | +78  |
| 4 | `352-468` | 117 | 39 | 118–156 | +117 |
| 5 | `469-585` | 117 | 39 | 157–195 | +156 |
| 6 | `586-702` | 117 | 39 | 196–234 | +195 |
| 7 | `703-804` | 102 | 34 | 235–268 | +234 |

Group 7's last codon is the stop codon; expect deepmutscan to report it as such.

## Two things the whole-ORF reference handles for you

1. **Primer overhangs soft-clip.** `trim_info` also carries `fwd trim` / `rev trim` — the lengths of
   the locus-specific primers the authors cut off before counting (group 1: 24/20; 2: 23/23;
   3: 20/14; 4: 21/19; 5: 19/22; 6: 16/17; 7: 18/18). Do **not** trim for deepmutscan. For groups
   2–7 the forward primer sits inside the ORF upstream of the tile, so it aligns; only group 1's 5'
   end and group 7's 3' end run into vector, and BWA-MEM soft-clips those overhangs.
2. **`--min_flank 2` is satisfied at every tile boundary** precisely because the reference is the
   whole ORF and the tiles are contiguous: each tile's terminal codons have real wild-type codons
   on both sides in the reference, and the reads reach into them.

## Mutagenesis scheme

Single-codon NNN by design — the paper mutagenises one codon at a time across each group. Confirm
against the stub's MUTAGENESIS TYPE note before running; `nnn` is the safe default and needs no
unpublished file.

See `ref/X17_blaVIM2_refs/X17_blaVIM2_ORF.fa` and `params_stubs/X17_blaVIM_2_VIM_2_metallo_b.params.yaml`.
