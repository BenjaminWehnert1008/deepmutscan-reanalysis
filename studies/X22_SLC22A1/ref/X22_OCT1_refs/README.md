# X22 SLC22A1 (OCT1) — reference, ORF and DIMPLE tiles

Yee SW / Coyote-Maestas lab OCT1 DMS. Companion repo `github.com/odcambc/OCT1_DMS` (cloned 23 Nov 2026).

## Where it comes from

The reference is the `OCT1_ref` record of the repo's `refs.fasta` (1,789 nt). That file also
holds `TRPV1_ref`, `Kir21_ref`, `VatD_ref`, `MOR_ref` and `Met_ref` — the same construct family as X23,
F02 and X52, all sharing a C-terminal tag that ends `…SLRWWMHVSWS*`. Tiles and per-position codons come
from `designed_variants/oct1_variants.csv` (`pos`, `chunk`, `mutation_type`, `codon`).

## Verification run 23 Nov 2026

- **The construct ORF is nt 39–1781**, 580 codons + stop, 0 internal stops. Note this is LONGER
  than OCT1: residues 1–554 are OCT1, then a linker and the shared C-terminal tag. Using the whole
  construct ORF keeps pipeline codon number = construct residue number, and the mutagenised range is 2–554.
- The repo's own protein file `data/sequences/OCT1_ref.fasta` (551 aa) matches the ORF translation over
  **all 551 residues with 0 mismatches**.
- **11,029 designed substitutions; the wild-type residue implied by every variant name matches the ORF
  translation — 0 mismatches.**
- The 11 chunk boundaries reproduce `config_files/oct1.yaml`'s `chunk_starts`/`chunk_ends` exactly.
- 543 further designs are indels and are out of scope (deepmutscan drops indels).

## One pipeline run per tile

`--fasta ./ref/X22_OCT1_refs/X22_OCT1_ref.fa` for every tile — the whole construct, so the codon index inside
each tile's frame plus the offset below gives the residue number.

| tile | `--reading_frame` | residues | positions | pipeline codon + N = residue |
|---|---|---|---|---|
| 1 | `42-191` | 2–51 | 50 | +1 |
| 2 | `192-344` | 52–102 | 51 | +51 |
| 3 | `345-497` | 103–153 | 51 | +102 |
| 4 | `498-650` | 154–204 | 51 | +153 |
| 5 | `651-797` | 205–253 | 49 | +204 |
| 6 | `798-950` | 254–304 | 51 | +253 |
| 7 | `951-1100` | 305–354 | 50 | +304 |
| 8 | `1101-1250` | 355–404 | 50 | +354 |
| 9 | `1251-1400` | 405–454 | 50 | +404 |
| 10 | `1401-1550` | 455–504 | 50 | +454 |
| 11 | `1551-1700` | 505–554 | 50 | +504 |

`--custom_codon_library ./ref/X22_OCT1_refs/codon_libraries/X22_OCT1_tile<N>_codons.csv`, one per tile, holding
exactly the codons the authors designed at each position. `X22_OCT1_wholeORF_codons.csv` is the union over
all tiles (plus the wild-type codon at every unmutagenised position), for a single whole-ORF run.

## Error correction: `false_doubles`, and this library is an unusually good substrate for it

Measured here from the designed codons themselves: **84.2% of the 10,992 designed codons differ from
wild type at 2 or 3 nucleotides** (1 nt: ~15%, 2 nt: ~42%, 3 nt: ~42%). The false-doubles estimator
fits on reads carrying one multi-nucleotide codon change plus one single-nucleotide change, so a DIMPLE
library gives it far more to work with than a degenerate NNK library does — and far more than any
SNV-only SGE study, which gives it nothing (runbook §3.8).

Do **not** reason from "designed, not degenerate" to "`false_doubles` cannot engage". What the
estimator needs is multi-nucleotide codon changes, and DIMPLE's codon-optimised design produces them
at ~84%. Set `--false_doubles_codon_window` to the tile's codon count rather than leaving it at the
default 40.
