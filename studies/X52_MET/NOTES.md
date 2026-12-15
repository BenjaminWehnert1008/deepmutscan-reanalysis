# X52_MET - decisions and deviations

Estevam GO et al. "Mapping kinase domain resistance mechanisms for the MET receptor tyrosine kinase via
deep mutational scanning." bioRxiv 2024.07.16.603579. Reads: SRA PRJNA1134928. Published scores:
`github.com/fraser-lab/MET_kinase_Inhibitor_DMS` (MIT), committed under `published/`.

## 2026-12-15: final params for the reproduction (thread "Reproduce compatible published studies overnight")

- 24 samplesheets (two backgrounds x twelve conditions) x arms `false_doubles` (primary, from the stub)
  and `none` = 48 runs. One reference and one frame for every sheet: the 1,190 nt construct, frame
  122-982 (287 codons = MET 1059-1345), with the study's own 287-position codon library.
- **Published position = pipeline codon index, confirmed twice.** The authors add 1058 to their position
  to get the MET residue (`Data/Met_Inhibitor_V1.Rmd:182`) and our frame begins at MET 1059; independently,
  all 3,246 synonymous rows name exactly the reference residue at their codon, 0 mismatches.
- **These sheets are the companion inhibitor study, not the IL-3 study**, so the comparison target is the
  inhibitor repository's Rosace scores and not the kinase-domain paper's tables.

### The MET / Ex14 label ambiguity, and why it does not affect the join

The authors' own documentation is inconsistent about which construct each label denotes.
`Data/MET_inhibitor_DMS_replicates_corr.R:14-15` marks `ex14_inhib_scores` as "+Ex14" and
`met_inhib_scores` as "-Ex14", `Data/MET_rosace_normalized.R:55-64` says "met means MET delta Ex14" and
"ex14 means MET+Ex14", and the other repository's README crosses its own two file names. What is not
ambiguous is the labelling of the data on both sides: the SRA samples are named `MET_R1T0` and
`Ex14_R1T0` by the same authors, and the score tables are named `met_scores` and `ex14_scores`. The
mapping therefore joins met_scores to the MET_* samplesheets and ex14_scores to the Ex14_* ones. Which of
the two is the exon-14-skipped construct is a question for the manuscript text, not for this join, and the
report says so rather than asserting one reading.

- Decided before any correlation of these runs was looked at.
