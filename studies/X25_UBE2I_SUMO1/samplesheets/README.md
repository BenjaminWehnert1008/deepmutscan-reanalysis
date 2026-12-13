# X25 UBE2I / SUMO1 — samplesheets

Roth-lab DMS-TileSeq. Each tile has **two** wild-type-only sequencing runs, but
`--error_correction wildtype` accepts **exactly one** (`utils_nfcore_deepmutscan_pipeline/main.nf`:
"Found N 'wildtype' libraries in the samplesheet; exactly one is supported"). The sheets here keep
the authors' **wt1** and leave wt2 out:

| sheet | wildtype kept | wildtype left out |
|---|---|---|
| X25_SUMO1_tile1 | SRR5680631 | SRR5680628 |
| X25_SUMO1_tile2 | SRR5680642 | SRR5680641 |
| X25_SUMO1_tile3 | SRR5680636 | SRR5680645 |
| X25_UBE2I_tile1 | SRR5680701 | SRR5680702 |
| X25_UBE2I_tile2 | SRR5680711 | SRR5680712 |
| X25_UBE2I_tile3 | SRR5680709 | SRR5680714 |
| X25_UBE2I_tile4 | SRR5680729 | SRR5680732 |
| X25_UBE2I_tile5 | SRR5680735 | SRR5680626 |

**Swap to whichever run is deeper once the run table is pulled** — the pipeline's own message says to
keep the deepest-sequenced one, and per-run spot counts were not recorded during profiling (only
SRR5680626 = `tileseq_ube2i_tile5_wt2`, 2,382,345 spots, is known). Depths across the study run
1.45–7.02 M spots (UBE2I) and 1.49–4.35 M (SUMO1), so the two WT runs of a tile can differ several-fold.

**Running both is a free internal check**, and worth doing once: the same tile corrected against wt1
and against wt2 should give the same corrected counts within noise. Any systematic difference is a
property of the wild-type error model itself, which is exactly what the manuscript's error-correction
claim rests on. Do it on one tile, not all eight.

Run order inside a tile is `nonselect1, nonselect2, select1, select2, wt1, wt2` — **but the SRR numbers
are not monotonic** (UBE2I tile 3 is 713/706/707/708/709/714), so the mapping comes from the SRA
`LibraryName` field, not from accession order.
