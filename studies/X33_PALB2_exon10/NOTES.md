# X33_PALB2_exon10 - decisions and deviations

Same publication as X33_PALB2_main (doi 10.1038/s41467-025-67252-z). Reads: SRA PRJNA1073543 /
GEO GSE255117, 6 runs. Published scores: MaveDB urn:mavedb:00001278-b-1 (CC0), committed under
`published/`.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 2 samplesheets (untreated and cisplatin), arm `none` only: an SNV-only SGE library, where false_doubles
  is inert, and there is no wild-type-only library.
- Reference `X33_PALB2_exon10_SGE_asbuilt.fa`, 194 nt, frame 42-152 (37 codons, p.1000-p.1036).
- **The SGE fixed-edit check that VHL taught us: this reference already passes.** It differs from the
  wild-type sequence at exactly one base, position 74 (c.3030 G>A), the engineered edit the edited reads
  carry, flagged by the authors' own lowercase convention in Supplementary Data 6. The reference was
  rebuilt from the 96 site-saturation primers and checked three ways (`ref/X33_PALB2/sge/README.md`):
  every primer present in the assembled contig, the translation agreeing with the authors' own p.1000 to
  p.1036 residues, and 94 of 95 independent cDNA reference bases matching - the one difference being
  that edit. All 179 published variants then map onto it with zero wild-type-residue mismatches, which
  also confirms the edit is synonymous.
- The comparison is small (179 variants over 37 codons); read the per-unit numbers, not the pooled one.
- Decided before any correlation of these runs was looked at.
- The deposit has six runs; four are used. `SRR27881815` ("E10NEW_pUCSSMmu_lib") and `SRR27881818`
  ("E10NEW_Cis_pUCSSMmu_lib") are the pUC HDR donor plasmid pool, not a sequenced unmutated template, so
  they cannot serve the `wildtype` role and are not mixed into a fitness run (stub ROLE MAPPING).
- One replicate per arm, so `mutscan` is off in both runs (make_params rule 5) and there is no
  between-replicate agreement to report in section 6.
