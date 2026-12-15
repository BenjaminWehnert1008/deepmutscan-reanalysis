# D19_BRCA2 - decisions and deviations

Huang H, Hu C, et al.; Couch FJ. "Functional evaluation and clinical classification of BRCA2 variants."
Nature 638(8050):528-537 (2025), doi 10.1038/s41586-024-08388-8. Reads: GEO GSE270424 / SRA
PRJNA1126616. Published scores: MaveDB urn:mavedb:00001225-a-1 (CC0), committed under `published/`.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 44 samplesheets, arm `none` only (SNV-only SGE, so false_doubles is inert, and there is no
  wild-type-only library). Reference, reading frame and codon library per region, the frame read from
  each FASTA header.
- **The SGE fixed-edit check passes.** Each per-region reference differs from the unpatched amplicon
  reference at exactly the PAM-protection positions its TSV row names - one to three per region, nothing
  else - so the references carry the edits the edited reads carry. This was verified here by comparing
  `ref/D19-amplicon_refs_hg19_reference.fa` with `ref/D19-amplicon_refs_hg19_PPE_patched.fa`, from which
  the per-region files were split.
- **Exon 26 is run.** Its per-region README still carried a "DO NOT RUN" note from before the region was
  rebuilt; the file itself is the full 231 nt amplicon with all three edits applied, frame 33-179, 49
  codons, matching the TSV and the 49-position codon library. The stale section is now marked superseded.
- **Which published score set.** The same study is on MaveDB twice. 00001225-a-1 is the published scale:
  classified against our own references it gives synonymous median +0.149 and nonsense -0.849, the
  paper's silent +0.15 / nonsense -0.85, while 00001279-a-1 gives +0.226 and -1.252 on the same variants.
- Mapping: 18,912 rows across the 44 units. Dropped and counted: 689 intronic rows (no codon), 51 variants
  outside every region's coding range, and **15 variants at a PAM-protection position** - three alleles
  each at exon 18C c.8187, c.8277, c.8292 and exon 21 c.8688, c.8739, where the published reference base
  is the genome base and ours is the edit. Those variants cannot be called in this data at all.
- Decided before any correlation of these runs was looked at.
