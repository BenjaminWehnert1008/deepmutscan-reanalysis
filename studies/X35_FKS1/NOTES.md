# X35_FKS1 - decisions and deviations

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 30 samplesheets x arms `false_doubles` (primary, from the stub) and `none` = 60 runs.
- One reference per locus and hotspot window from `ref/X35_FKS_refs/README.md`: 300 nt of native CDS,
  the mutagenised window, 300 nt again, so every frame begins at 301 (FKS1-HS1 301-327, FKS1-HS2 /
  FKS2-HS1 / FKS2-HS2 301-324). Paper residue = codon index + Pos_start - 1 (639, 1353, 659, 1372).
  Do not widen a frame: the flanks are native CDS and the pipeline would score positions the library
  never touched.
- **The per-window codon library is now wired in** (the open item recorded for this study):
  `mutagenesis_type: custom` with `codon_libraries/X35_<locus>_<HS>_codons.csv`. Those CSVs are NNK at
  every position of the window, so this is equivalent to `nnk` but states the window explicitly.
- **FKS1-HS3 is not run** (README: its layout rows collide at Hamming distance 2-7 in the same window);
  no samplesheet exists for it either.
- Decided before any correlation of these runs was looked at.
