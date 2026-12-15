# X39_RAD51D - decisions and deviations

## 2026-12-15: params written, run held

- Params from `scripts/make_params.py`: per-tile frames from `ref/X39_RAD51D_refs/X39_RAD51D_tile_frames.tsv`
  and the built per-tile NNN codon libraries wired in (`mutagenesis_type: custom`), which closes the
  outstanding "codon library not wired in" item for this study.
- **Not run yet: no published scores in hand.** Darrah 2026 ships them as Nature Communications
  Supplementary Data 3 (sheet "Sup. Data 3 MAVE Scores - All"), which is not reachable from this
  container. MaveDB urn:mavedb:00001260-a-2 holds RAD51D SGE scores (CC0) but names no publication and is a
  different assay, so it is not a substitute.
- The frames table flags tiles 1 and 6 as needing vector flank: their reads run past the ends of the CDS
  reference. Smoke-test tile 1 before the rest, and consider `--sequencing tiled` if the overhang hurts.
