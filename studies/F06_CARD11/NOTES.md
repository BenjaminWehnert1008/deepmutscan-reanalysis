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

## 2026-12-15: published mapping

- `published/fetch.sh` copies the two Cell Press workbooks (Table S1 mmc2 = ibrutinib, Table S2 mmc3 =
  DMSO, our `growth` sheets) from the shared project files. **They are not redistributable, so neither
  they nor `comparison/published_mapped/F06_CARD11.tsv` are committed**, and they are not fetchable from
  a cloud session either — **the F06 report has to be rendered where those files are, not on the Mac**
  (or with `F06_TABLES_DIR` pointing at a local copy).
- Two headers are swapped in both workbooks: **`aa change` holds the protein HGVS** (`p.Gly4Arg`, or
  `p.=`) and **`aa_pos` holds the c. HGVS**. The residue is taken from `ref aa` (`Gly4`), which is filled
  in on the synonymous rows too. `log2_score` is the continuous score; the column named `score` is a
  categorical verdict and is not comparable.
- `pos = residue − (that region's first in-frame residue) + 1`, from `F06_CARD11_params.tsv`
  (`aa_in_frame`). Each wild-type residue is checked by **translating** the as-edited reference, not by
  comparing bases: the reference carries that region's PAM edits, so the bases can differ from the
  published `ref codon` while the amino acid must agree.
- **5,363 rows mapped, 0 wild-type mismatches.** Dropped: 96 intronic SNV rows (`aa_pos` like
  `c.8-7C>A (p.=)`, no residue), 303 rows with an empty `log2_score`, 12 rows at residue 120 — one codon
  before region 5.1's reading frame starts — and the four 4.1/4.2 sheets, which are not run.
