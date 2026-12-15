# F06_CARD11 - decisions and deviations

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 14 of the 18 samplesheets, arm `none` only (the stub: false_doubles would need an HDR pre-filter that
  does not exist, and there is no wild-type-only library).
- One as-edited reference per SGE region, from `ref/F06_CARD11_refs/F06_CARD11_params.tsv`, each carrying
  **its own PAM-protection edits** - 2 to 3 synonymous substitutions per donor, differing per region.
  This is the same requirement VHL taught us: one genomic reference for a whole exon would make every
  read in four of the five exon-3 libraries carry spurious synonymous variants and push real
  single-codon variants into the multi-codon class. Sheets 31a and 31b are two libraries of region 3.1.
- **Regions 4.1 and 4.2 are not run.** Their amplicon could not be closed from the donor table alone -
  the internal reverse primers fall outside the donor-derived 275 nt window - so their references are
  still PROVISIONAL and their PAM edits unidentified (README, "What is still open"). Closing it needs
  about 100 nt of GRCh38 chr7 either side of chr7:2,945,749-2,946,023.
- Codons 74 and 120 are unscorable by construction and the authors say so (their oligo table labels those
  slots "74/intron" and "120/intron"); 142 of 144 targeted codons are scorable.
- Published scores: Table S1 is the **ibrutinib** arm and Table S2 the **DMSO** arm (our `growth` sheets).
  Expect no stop-to-synonymous gap in region 3.1 or in the ibrutinib arm, so those runs will be exempt
  from the stop-based run QC and read on synonymous-centred fitness.
- Decided before any correlation of these runs was looked at.
