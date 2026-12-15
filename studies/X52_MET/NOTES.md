# X52_MET - decisions and deviations

Estevam GO et al. "Mapping kinase domain resistance mechanisms for the MET receptor tyrosine kinase via
deep mutational scanning." bioRxiv 2024.07.16.603579. Reads: SRA PRJNA1136906 / SRP520508 (the companion inhibitor study; PRJNA1134928, written here before, is the IL-3 paper and is not what these samplesheets use - checked 15 Dec 2026 against ENA, which puts SRR29860896 and SRR29860903 in PRJNA1136906). Published scores:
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

## 2026-12-15: the MET / Ex14 label question is settled by the deposit

ENA's per-run `experiment_title` names the construct outright: **`MET_*` runs read "full-length MET
kinase"** and **`Ex14_*` runs read "exon 14-skipped MET kinase"** (SRR29861112 MET_R1T0 "Baseline,
replicate 1, timepoint 0, full-length MET kinase"; SRR29860923 Ex14_R2T0 and SRR29861099 Ex14_R1T0 both
"exon 14-skipped MET kinase"; SRR29860896 MET_R3T3_Cabo "cabozantinib, replicate 3, timepoint 3,
full-length MET kinase"). That removes the ambiguity recorded from the authors' repositories: our join of
met -> MET_* and ex14 -> Ex14_* is right, and the labels mean what they say.

Size, measured the same day: the 78 runs total **476 Gbase / 64 GB** (about 6 Gbase a run), so staging
this study alone costs around 44-64 GB of the home quota. Its reads are genuine downloads, not hardlinks
to an existing copy, so they can be deleted once its run records are pushed.
