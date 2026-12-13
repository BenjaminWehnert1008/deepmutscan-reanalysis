# D09 — amiE aliphatic amidase (Wrenbeck et al. 2017, Nat Commun; PFunkel single-site NNN)

**Status 23 Nov 2026: complete and verified.** The reference the stub described but only ever held in a
cleared session scratchpad now exists here, rebuilt from the published source and re-verified.

## Files

| file | contents |
|---|---|
| `D09_amiE_pJK_amiE_ORFpm350.fa` | **the reference to run.** 1,750 nt: the amiE ORF plus 350 nt of vector on each side. The ATG is at FASTA position 351, exactly as the params stub assumes, so every `--reading_frame` the stub lists applies unchanged. |
| `D09_amiE_pJK_amiE_full_recombinant.fa` | the whole 4,605 bp pJK_*_amiE recombinant plasmid, if you prefer to map against the full vector. ORF 3420–4466, stop 4467–4469. |
| `_source_Bienick2014_NoteS1.txt` | the parsed Supporting Information Note S1 text the build came from. |

## How it was built

Bienick et al. 2014 (PLoS ONE 9:e109105, ref 33 of Wrenbeck) Supporting Information **Note S1**
(`pone.0109105.s008`) publishes verbatim: the complete 4,296 bp base plasmid `>pJK_proB_eGFP`, the
1,032 bp `>amiE` cassette with flanking NdeI/XhoI sites, and the expected 349-aa protein
`>amiE (39.0 kDa MW)`. The plasmid was oriented so the gene is on the forward strand, its NdeI–XhoI
eGFP cassette excised and the amiE NdeI–XhoI cassette spliced in → 4,605 bp.

PLOS itself is not reachable from this environment (`CONNECT tunnel failed, 403` on journals.plos.org
and doi.org). The file came from the **PMC Open Access S3 mirror** (`pmc-oa-opendata`, PMCID 4186888),
found via NCBI eutils.

## Verification

* Translating nt 3420–4466 of the recombinant gives **349 aa identical to the published
  `>amiE (39.0 kDa MW)` sequence**, `MRHGDISSSNDTVGVAVVNY…PYEGLEHHHHHH`, **no internal stop**, with an
  in-frame `TGA` immediately after. Frame, both junctions and the His6 tag are confirmed rather than
  assumed.
* Upstream of the ATG the construct reads `…TTTAAGAAGGAGATATACAT|ATG` — the pET T7 gene-10 RBS, as the
  stub predicted.
* The 1,750 nt slice independently re-translates to the same 349 aa with the ATG landing on **position
  351**, which is what makes the stub's tile frames usable verbatim.

## Reading frames (from the stub, now confirmed against the file)

Per-tile, 1-based inclusive in `D09_amiE_pJK_amiE_ORFpm350.fa`:
tile 1 `351-605` (res 1–85), tile 2 `606-860` (86–170), tile 3 `861-1115` (171–255),
tile 4 `1116-1373` (256–341). Paper residue = pipeline codon + (tile_start − 1).
Alternative with zero offset everywhere: `351-1373` for all 12 runs (341 codons), at the cost of ~4×
diluted coverage diagnostics. Do **not** use `351-1397` unless you want codons 342–349 reported —
those are the XhoI Leu-Glu and the vector His6, never mutagenised.

Pipeline codon 1 = Met1 = UniProt P11436 residue 1 = PDB 2UXY chain A residue 1, with no offset.

## Two caveats carried over, neither blocking

1. The 350 nt upstream are **pJK_proB's**, not proK14 (pEDA6) or proK17 (pEDA2). The promoter variants
   sit in the proB −35/−10 region well upstream, and the tile-1 amplicon starts only ~15–20 bp 5' of the
   ATG, so no read reaches the divergent part.
2. **pEDA2 carries the kRBS3 knockdown RBS, which sits exactly in those ~20 bp 5' of the ATG**, and its
   sequence (Wrenbeck Suppl. Table 5, primer `kRBS3`) is not retrievable. If pEDA2 was used for ACT and
   PR, the first ~15 bp of each tile-1 read in those two substrates will mismatch. bwa soft-clips
   mismatching read ends, so expect to drop codon 1 there and check the per-position coverage report.
   The clean fix is the Addgene depositor full sequences (#59839 proK14_amiE, #59837 proK17_amiE), which
   need a login.

## Note on the 3' end of the slice

The plasmid is circular and the ORF sits near the end of the linear 4,605 nt representation, so the
last **214 nt** of this slice wrap around to position 1 of the recombinant. That junction is 136 nt
downstream of the stop codon — far outside any amplicon — and exists only so the file has the ±350 nt
of flank the pipeline's `--min_flank` wants. Before the first run, apply `AGENT_RUNBOOK.md` §3.4c's
read-start check as for every reference in this set.
