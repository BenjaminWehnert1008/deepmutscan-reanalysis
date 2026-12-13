# X3 — MSH2 (Jia et al. 2021, Am J Hum Genet 108:163-175)

Built 23 Nov 2026. Everything here is derived from the authors' own published design tables plus the
hg38 reference; **no function score was looked at while building it**, so the reference is fixed before
unblinding (runbook §2).

## What was blocking this study, and what unblocked it

The earlier profiling pass could not open the supplement (cell.com, ars.els-cdn.com and the bioRxiv
supplementary pages are all refused from the cloud container), so the 21 tile spans, the tile-seq
primers and the construct sequence were all unknown and the stub carried a whole-ORF fallback.

The supplement is in the **PMC Open Access S3 mirror**, which *is* reachable:

```
curl -s "https://pmc-oa-opendata.s3.amazonaws.com/?list-type=2&prefix=PMC7820803"
curl -s -o mmc2.xlsx "https://pmc-oa-opendata.s3.amazonaws.com/PMC7820803.1/mmc2.xlsx"
```

`mmc2.xlsx` holds Tables S1-S5. Copies as TSV are in `tables/`.

## Files

| file | what it is |
|---|---|
| `X3_MSH2_construct.fa` | the sequenced construct, 2,848 nt, single sequence, used by all 21 runs |
| `X3_tile_frames.tsv` | per tile: `--reading_frame`, amplicon span, margins, codon offset |
| `tables/TableS1_tile_ranges.tsv` | the 21 tiles, codon ranges (authors' own) |
| `tables/TableS2_primers.tsv` | 934 mutagenesis primers + 42 tile-seq primers + other primers |
| `tables/TableS4_validation_set.tsv` | 185-variant validation set with predictors |
| `tables/TableS5_all_variants_LOFscores.tsv` | **17,746 variants, 16,749 with an LOF score — the published values to correlate against** |

## How the construct was reconstructed

`X3_MSH2_construct.fa` = `[25 nt vector/Kozak] + [2,802 nt ORF, codons 1-934, NO stop] + [21 nt BamHI-GSG-P2A]`

1. **ORF** — NM_000251.3 CDS spliced from hg38 chr2 across all 16 exons (`ncbiRefSeqSelect`;
   cdsStart 47403191, cdsEnd 47482949, UCSC REST `getData/sequence`). 2,805 nt including TGA.
2. **Flanks and independent verification** — the 934 mutagenesis primers of Table S2 are 45-mers of the
   form `[21 nt] nnn [21 nt]` in antisense orientation, one per residue, so reverse-complementing them and
   anchoring each `nnn` at its codon **overlap-assembles the whole construct**. Result: 934 primers placed,
   **0 conflicts, 0 gaps**, covering ORF positions -25 to +2818.
3. **The construct has no stop codon.** The assembly disagrees with the RefSeq CDS at exactly one base —
   position 2803, the first base of the native TGA — and four independent primers (residues 931-934) all
   read `…GTTACTACG` + `GGATCC…`. `GGATCC` is BamHI and the next codons translate `GSGATN…`, i.e. the
   GSG-P2A linker the Methods describe ahead of the blasticidin cassette. So the ORF is a translational
   fusion and the native stop is gone. **Do not add TGA back**: a reference carrying it would make every
   read over the C-terminal junction mismatch.
4. **5' flank** `CCTGGAGAATTGGCTAGCCGCCGCC` — carries the NheI site (`GCTAGC`) named in the Methods and a
   `GCCGCC` Kozak immediately before the ATG.
5. **3' flank** `GGATCCGGCGCAACAAACTTC` — 17 nt from the mutagenesis primers, extended by 4 nt from the
   locus-specific part of `R_tile_21`, which overlaps it by 16 nt.

## How the tile frames were recovered

The 42 tile-seq primers carry TruSeq adapters (`ACACTCTTTCCCTACACGACGCTCTTCCGATCT` forward,
`GTGACTGGAGTTCAGACGTGTGCTCTTCCGATCT` reverse); stripping those leaves 18-24 nt locus-specific parts, each
of which occurs **exactly once** in the construct. Locating all 42 gives the amplicon of every tile.

**All 21 amplicons contain their declared Table S1 codon range, with 20-36 nt of margin at the 5' end and
18-29 nt at the 3' end.** Table S1's ranges are contiguous and sum to 934. That is three independent
sources (S1 ranges, S2 primers, hg38 CDS) agreeing, plus a fourth: the Table S2 residue labels (`1M`,
`2A`, `3V`, …) match the spliced translation at all 934 positions, and Table S5 holds 934 x 19 = 17,746
missense variants, the same count as the MaveDB score set.

71 of 71 build checks passed.

## Using it

One pipeline run per tile, per the runbook's §3.7b rule 2 (one `sample` per samplesheet). Take
`--reading_frame` for tile *n* from `X3_tile_frames.tsv`; the FASTA is the same for all of them.
Pipeline codon 1 = paper residue `codon_start`, so **paper residue = pipeline codon + codon_offset**
(column `codon_offset_to_paper_residue`). The whole-ORF frame `26-2827` is no longer needed and should
not be used — it was only ever the fallback for not having Table S1.

Coordinates in `X3_MSH2_construct.fa` are 1-based; `GCTAGC` is at 15-20, the ATG at 26-28, codon 934 at
2825-2827, `GGATCC` at 2828-2833.
