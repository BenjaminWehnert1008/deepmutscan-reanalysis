# =============================================================================
#  Per-study configuration for analysis/study_report.Rmd.
#  One entry per study; every statement here names where it comes from.
#  unit_of(sheet)    -> the published comparison unit a samplesheet is scored against, or NA if the
#                       sheet is run but not compared (named in `not_compared`)
#  The published table is comparison/published_mapped/<folder>.tsv (scripts/map_published.py).
# =============================================================================

ARM_LABEL <- c(fd = "false_doubles", wt = "wildtype template", none = "no correction")

STUDIES <- list(

  D17_BRCA1 = list(
    title = "BRCA1 saturation genome editing (Findlay et al. 2018)",
    citation = "Findlay GM et al. Accurate classification of BRCA1 variants with saturation genome editing. Nature 562, 217-222 (2018).",
    doi = "10.1038/s41586-018-0461-z",
    data = "GEO GSE117159 / SRA SRP153912 (paired-end NextSeq/MiSeq)",
    assay = "Saturation genome editing (SGE) of 13 BRCA1 exons in HAP1 cells, where BRCA1 is essential. Every possible SNV of an exon is installed by HDR from a donor library that also carries fixed synonymous marker edits; cells are sampled at day 5 and day 11 and the genomic amplicon is sequenced. A variant's function score is the log2 change of its frequency between the two days.",
    roles = "input = day 5 gDNA, output = day 11 gDNA, two replicate libraries per exon; wildtype = the negative-control sgRNA library of that exon (unedited genomic template), used by the wildtype error-correction arm.",
    published = "MaveDB urn:mavedb:00000097-0-2 ('BRCA1 SGE Normalized Scores', CC0): the authors' scores, LOESS-corrected and rescaled across all exons so synonymous median = 0 and nonsense median = -1.",
    published_note = "Published scores are SNV-level; they are averaged per amino-acid change before comparison, since deepmutscan scores amino-acid variants.",
    unit_of = function(s) sub("^D17_BRCA1_exon(\\d+)$", "BRCA1x\\1", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one amplicon per exon, with the donor's fixed HDR/PAM marker edits applied (D17_BRCA1x<n>_edited.fa)",
                "per exon, the complete codons of the exon inside the amplicon (ref/D17_BRCA1_refs/D17_target_frames.tsv)",
                "custom: the WT codon plus its 9 single-nucleotide neighbours at every in-frame position",
                "wildtype (primary) and none",
                "10 (pipeline default)", "shotgun (default): the reference is the whole sequenced amplicon"),
      source = c("Findlay 2018 Supplementary Table 2 (donor and sequencing-primer sequences, NIHMS1501643-supplement-4.xlsx); verified: translating each edited reference reproduces the published reference residue at all 334 covered positions",
                 "derived from the same table and NM_007294.3; identical to the November 2026 runs",
                 "the library is SNV saturation by design (Findlay 2018 Methods, 'Saturation genome editing'); 9 x codons programmed SNVs per exon checked against the table",
                 "a sequenced unedited-template library exists for every exon (negative-control sgRNA, GEO sample titles '*_negControl_sgRNA'); false_doubles is inert on SNV-only libraries (no 2+1/3+1 codon pairs), so it is not run",
                 "the authors filtered on pre-selection frequency instead; an absolute count is the pipeline's equivalent",
                 "")),
    deviations = c("The authors correct a positional (distance-to-cut-site) bias with a LOESS term and normalise across all 13 exons together; deepmutscan anchors each exon on its own synonymous and nonsense variants.",
                   "Variants at the two fixed marker positions are absent by construction; the up to two codons split by exon boundaries cannot be scored.",
                   "Published day-11 scores were computed from day 5 vs day 11 like ours, but with a +1 pseudocount on frequencies; deepmutscan uses its own output pseudocount (1 count) for dropouts."),
    not_compared = character(0)),

  D16_TP53 = list(
    title = "p53 DNA-binding domain mutation library (Kotler et al. 2018)",
    citation = "Kotler E, Shani O, Goldfeld G, Lotan-Pompan M, Tarcic O, Gershoni A, Hopf TA, Marks DS, Oren M, Segal E. A systematic p53 mutation library links differential functional impact to cancer mutation pattern and evolutionary conservation. Molecular Cell 71(1), 178-190 (2018).",
    doi = "10.1016/j.molcel.2018.06.012",
    data = "SRA (paired-end; four DBD sub-libraries, H1299 time course plus HCT116 2D, 3D, time-course and in-vivo arms)",
    assay = "A designed library of about 10,000 variants of the p53 DNA-binding domain (residues 102-292) expressed in p53-null H1299 cells, where functional p53 suppresses growth, so loss-of-function variants enrich. The library is sequenced as four sub-libraries of 47-48 codons.",
    roles = "input = the earlier time point, output = the later one; one sub-library per run.",
    published = "MaveDB urn:mavedb:00000059-a-1 (CC0): the authors' RFS, the median of the enrichment/depletion ratio over the time points, each sub-library normalised so that the mean synonymous value matches across sub-libraries.",
    published_note = "Protein-level scores; hgvs_pro numbers the DNA-binding domain from 1, so the p53 residue is the published position plus 101, verified against the four padded references with no mismatch in 6,518 placements. Only the H1299 time-course runs are compared.",
    unit_of = function(s) ifelse(grepl("_H1299_TC_", s), sub("^D16_", "", s), NA_character_),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("the padded reference of the sub-library (A 262 nt, B 255, C 249, D 249)",
                "A 57-200, B 54-197, C 56-199, D 57-197 (48, 48, 48 and 47 codons = p53 102-149, 150-197, 198-245, 246-292)",
                "nnn", "none", "10 (default)", "shotgun"),
      source = c("the padded references, not the bare amplicons: the step-2 primers carry a 5-nt 5' randomer, so each merged read is 10 nt longer than the amplicon (stub)",
                 "verified 23 Nov 2026 by translating each frame - no internal stop in any of the four, and twelve named residues land correctly (102 T, 149 S, 150 T, 175 R, 197 V, 198 E, 245 G, 248 R, 249 R, 273 R, 282 R, 292 K)",
                 "the library is designed but its per-variant codons were not published, so nnn is the permissive superset (stub)",
                 "one variant per clone and no wild-type-only library", "", "")),
    deviations = c("The published RFS is the median over the three H1299 time points; the samplesheets are one per time point, so each run is compared with that median rather than with a per-time-point score.",
                   "The HCT116 2D, 3D, time-course and in-vivo arms are run and reported but not compared: the stub's rule is to keep them as their own runs and never mix them with the H1299 series the published RFS measures.",
                   "The published table has several rows per protein variant with no nucleotide annotation to tell them apart, so the report averages them per amino-acid change.",
                   "Most sheets have a single replicate, so mutscan is off in those runs and section 6 has little to show."),
    not_compared = c("HCT116 2D, 3D, time-course and in-vivo runs")),

  D19_BRCA2 = list(
    title = "BRCA2 exons 15-26 saturation genome editing (Huang et al. 2025)",
    citation = "Huang H, Hu C, et al.; Couch FJ. Functional evaluation and clinical classification of BRCA2 variants. Nature 638(8050), 528-537 (2025).",
    doi = "10.1038/s41586-024-08388-8",
    data = "GEO GSE270424 / SRA PRJNA1126616 (144 paired-end runs)",
    assay = "Saturation genome editing of BRCA2 exons 15-26 in HAP1 cells, where loss of BRCA2 function is selected against; each region is an edited genomic amplicon, read as the library against day 14 or day 5 against day 14.",
    roles = "input = the plasmid library or day 5, output = day 14; several samplesheets per region (different guides and both comparisons).",
    published = "MaveDB urn:mavedb:00001225-a-1 (CC0): the paper's own scores, nucleotide-level, on silent +0.15 / nonsense -0.85. The same study was deposited again as 00001279-a-1 on a different scale; 00001225 is the published one - classified against our references it gives synonymous +0.149 and nonsense -0.849, against 00001279's +0.226 and -1.252.",
    published_note = "SNV-level scores, averaged per amino-acid change by the report. The published table carries c. coordinates and no protein annotation, so each coding SNV is translated against its region's own reference; the amplicon position is the reading-frame start plus (c.pos - c.start), each frame beginning exactly at its region's first coding base.",
    unit_of = function(s) sub("^D19_", "", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one PPE-patched amplicon per region (14 regions)", "per region, from each reference's FASTA header",
                "custom: the region's designed SNV codon library", "none", "10 (default)", "shotgun"),
      source = c("ref/D19_BRCA2_refs/per_region/, split from the single PPE-patched multi-FASTA; each file differs from the unpatched reference at exactly the PAM-protection positions the per-region TSV names",
                 "verified 23 Nov 2026: every frame divisible by 3, no internal stop in any region, codon count equal to the stated residue count, and the only missing residues across 2480-3186 are the five exon-junction codons",
                 "an SNV-only SGE library", "false_doubles is inert on SNV libraries and no wild-type-only library exists", "", "")),
    deviations = c("The published score is the authors' VarCall model output on silent +0.15 / nonsense -0.85; deepmutscan rescales each run on its own synonymous and stop variants, so the two scales are affine-related and Spearman is the statistic to read.",
                   "Fifteen published SNVs sit on a PAM-protection position of exon 18C or exon 21, where the published reference base is the genome base and ours is the edit the reads carry; those variants cannot be called in this data and are left out.",
                   "Intronic variants (689 of the deposited rows) carry no codon and are not compared.",
                   "Exon 26's reference was rebuilt on 23 Nov 2026 after the publisher's supplementary cell was found truncated; the per-region README still carries the older do-not-run note, while the file itself is the full 231 nt amplicon with all three edits applied."),
    not_compared = c("intronic variants")),

  X33_PALB2_main = list(
    title = "PALB2 site-saturation functional screens (Nature Communications 2025)",
    citation = "Site-saturation functional screens identify PALB2 missense variants. Nature Communications (2025).",
    doi = "10.1038/s41467-025-67252-z",
    data = "SRA PRJNA1074372 (paired-end; one amplicon per library)",
    assay = "Site-saturation screens of PALB2 missense variants in mouse embryonic stem cells, where loss of PALB2 function is selected against; each library covers one window of the coding sequence and is sequenced as its own amplicon.",
    roles = "input = pre-selection, output = post-selection; no wild-type-only library.",
    published = "MaveDB urn:mavedb:00001278-a-1 (CC0): depletion scores normalised to wild-type PALB2.",
    published_note = "Protein-level scores joined per library. The pipeline's codon 1 in each amplicon is the residue named in that reference's own FASTA header (PALB2_residues=...), and every published wild-type residue is re-checked against the reference codon. The published table aggregates all synonymous variants of a library into one p.= row, so synonymous variants are not compared one by one.",
    unit_of = function(s) sub("^X33_PALB2_", "", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "aimed_cov"),
      value = c("one amplicon per library, built from the spliced NM_024675.4 CDS", "from each reference's FASTA header",
                "nnn", "none only", "10 (default)", "100"),
      source = c("ref/X33_PALB2/main_screens/README.md; verified against 3,090 published reference bases and 359 published wild-type residues",
                 "the library's own window; each frame is divisible by 3 and its residues match the authors' tables",
                 "a designed library whose codons were never published, so nnn is the permissive superset (stub note 4)",
                 "one variant per clone, so a genuine two-codon allele does not exist and the false-doubles estimator has nothing to fit (stub note 5); no wild-type-only library exists either",
                 "", "the libraries are shallow; coverage flags are expected (stub note 7)")),
    deviations = c("The authors normalised depletion to wild-type PALB2, which is present in every library; deepmutscan rescales on that run's own synonymous and stop variants, of which there are only about eight synonymous per library. Expect a constant offset and read Spearman first (stub note 6).",
                   "WD40 library 5 has no samplesheet in this repository and is not run."),
    not_compared = character(0)),

  X33_PALB2_exon10 = list(
    title = "PALB2 exon 10 saturation genome editing (Nature Communications 2025)",
    citation = "Site-saturation functional screens identify PALB2 missense variants. Nature Communications (2025).",
    doi = "10.1038/s41467-025-67252-z",
    data = "SRA PRJNA1073543 / GEO GSE255117 (paired-end 2x151 MiSeq, 6 runs)",
    assay = "Saturation genome editing of PALB2 exon 10 (p.G1000 to p.I1037) at the endogenous locus, untreated and under cisplatin.",
    roles = "input = pre-selection, output = the treated or untreated endpoint.",
    published = "MaveDB urn:mavedb:00001278-b-1 (CC0): 179 SGE functional scores for exon 10.",
    published_note = "Protein-level scores; the pipeline's codon 1 of the frame 42-152 is PALB2 residue 1000. All 179 published variants map and every wild-type residue matches the reference codon.",
    unit_of = function(s) sub("^X33_PALB2_", "", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("the as-built SGE amplicon, 194 nt, carrying the engineered edit", "42-152 (37 codons, p.1000-p.1036)",
                "custom: wild-type codon plus every single-base-change codon", "none", "10 (default)", "shotgun"),
      source = c("rebuilt from the 96 site-saturation primers of Supplementary Data 6 and checked three ways (ref/X33_PALB2/sge/README.md): every primer present in the contig, translation agreeing with the authors' own p.1000-p.1036 residues, and 94 of 95 independent cDNA reference bases matching - the single difference, c.3030, being the engineered edit itself",
                 "the window the paper names", "an SNV-only SGE library", "false_doubles is inert on SNV libraries and no wild-type-only library exists", "", "")),
    deviations = c("The reference carries the one fixed edit the edited reads carry (position 74, c.3030 G>A, synonymous); without it every real SNV would be read as a two-codon variant, as happened in VHL. That it is synonymous is confirmed by all 179 published wild-type residues matching the reference translation.",
                   "Only 179 variants were published for 37 codons, so the comparison is small; read the per-unit numbers rather than the pooled one."),
    not_compared = character(0)),

  X52_MET = list(
    title = "MET kinase domain inhibitor resistance (Estevam et al.)",
    citation = "Estevam GO, Linossi EM, Rao J, Macdonald CB, Ravikumar A, Chrispens KM, Capra JA, Coyote-Maestas W, Pimentel H, Collisson EA, Jura N, Fraser JS. Mapping kinase domain resistance mechanisms for the MET receptor tyrosine kinase via deep mutational scanning. bioRxiv 2024.07.16.603579.",
    doi = "10.1101/2024.07.16.603579",
    data = "SRA PRJNA1136906 / SRP520508 (paired-end NovaSeq 6000; two MET backgrounds x twelve conditions x three replicates, T0 and T3)",
    assay = "Growth selection of Ba/F3 cells expressing a MET intracellular-domain variant library under eleven clinical MET inhibitors and DMSO; variants are scored by their change in frequency between day 0 and day 3 of selection.",
    roles = "input = T0 of that background, output = T3 under that drug, three replicates; no wild-type-only library.",
    published = "The authors' own unfiltered Rosace scores from github.com/fraser-lab/MET_kinase_Inhibitor_DMS (MIT): met_scores_unfiltered.tsv and ex14_scores_unfiltered.tsv, one row per variant per drug with mean, sd and p-values.",
    published_note = "Each samplesheet is compared with its own background and drug. The published position runs 1-287 and is the pipeline's codon index directly: the authors add 1058 to it to get the MET residue and the pipeline's reading frame 122-982 begins at MET 1059. Checked by translation - all 3,246 synonymous rows name the reference residue at their codon.",
    unit_of = function(s) sub("^X52_", "", sub("_T0_vs_T3", "", s)),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("the 1,190 nt construct around the kinase domain (X52_MET_construct.fa)",
                "122-982, i.e. 287 codons = MET 1059-1345",
                "custom: X52_MET_codons.csv, 287 positions", "false_doubles (primary) and none", "10 (default)", "shotgun"),
      source = c("built 23 Nov 2026 from the authors' construct (stub, MINED block)",
                 "the kinase-domain window the library covers; confirmed independently by the authors' own pos + 1058",
                 "the library's designed codons (provenance caveat in the stub)",
                 "measured informative on this reference (stub, 23 Nov 2026); no wild-type-only library exists, so the wildtype arm is not possible",
                 "", "")),
    deviations = c("The authors score with Rosace (a Bayesian model over the timepoint series) and normalise each drug to DMSO; deepmutscan computes a T0-to-T3 fitness per condition and rescales on that run's own synonymous and stop variants. Spearman is therefore the fair statistic, and the DMSO arm is the one where the two definitions are closest.",
                   "Which construct the authors' MET_ and Ex14_ labels denote is documented inconsistently in their own repositories, but the deposit settles it: every run's experiment title names it, 'full-length MET kinase' on the MET_ runs and 'exon 14-skipped MET kinase' on the Ex14_ runs (checked 15 Dec 2026 on SRR29860896, SRR29860903, SRR29861112, SRR29860923, SRR29861099). The join follows their labels on both sides, as before."),
    not_compared = character(0)),

  X18_PYL1 = list(
    title = "PYL1 (+)-ABA dose-response and abundance (Lehner lab)",
    citation = "The genetic architecture of an allosteric hormone receptor. Nature Communications (2026). Score sets MaveDB urn:mavedb:00001287 to 00001300; data also at Zenodo 10.5281/ZENODO.18473908.",
    doi = "10.1038/s41467-026-70341-2",
    data = "ENA PRJEB87631 (paired-end; GluePCA five blocks x a 12-point (+)-ABA dose series, abundancePCA four blocks x two conditions)",
    assay = "Glueable protein-fragment complementation in yeast: PYL1 variants are scored for (+)-ABA-dependent interaction with ABI1 at twelve hormone concentrations, and separately for abundance by abundancePCA at 0 and 250 uM. The ORF is mutagenised and sequenced as blocks of 39-46 codons.",
    roles = "input = the block's pre-selection library, output = that condition's selected library, three replicates for abundancePCA and one per concentration for GluePCA.",
    published = "MaveDB score sets 00001287-a-1 to 00001298-a-1 (the twelve GluePCA conditions) and 00001299/00001300-a-1 (abundancePCA 0 and 250 uM), all CC BY 4.0.",
    published_note = "Protein-level scores joined per samplesheet: assay x block x concentration. The pipeline's codon 1 in a block frame is PYL1 residue 33 (block1), 79 (block2), 125 (block3), 171 (block4) or 118 (GluePCA block5); every block's translated frame was located uniquely in the authors' own 221-aa target sequence, and each published wild-type residue is re-checked against the reference codon.",
    unit_of = function(s) {
      u <- sub("^X18_PYL1_", "", s)
      ok <- grepl("^GluePCA_block[1-4]_", u) | grepl("^abundancePCA_block[1-4]_", u) |
        u %in% c("GluePCA_block5_0pM", "GluePCA_block5_2500uM")
      ifelse(ok, u, NA_character_)
    },
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("one reference per assay and block, built from the authors' deposited plasmids (nine files)",
                "from each reference's FASTA header: 151-288 (blocks 1-3), 151-267 (block 4), 151-246 (GluePCA block 5)",
                "nnk", "false_doubles (primary) and none", "10 (default)", "shotgun"),
      source = c("github.com/lehner-lab/ABA_receptor data/GluePCA_plasmids: pMS167 (GluePCA, 7,730 bp) and pMS252 recoded (abundancePCA, 7,367 bp); each block reference is the reverse complement of a plasmid slice with ~150 nt of real construct flank, verified by translation against the block peptides",
                 "the mutagenised block plus flank; every frame is divisible by 3 and translates to the recorded block peptide",
                 "tiled NNK over 39-46 positions per block (the authors' design); a per-position library from their Table S1D would be tighter",
                 "a codon-level library with one variant per clone, so the false-doubles estimator is valid",
                 "", "")),
    deviations = c("The authors fit a dose-response curve per variant across the twelve concentrations; this comparison takes each concentration on its own, which is the like-for-like test of the pipeline's per-condition fitness.",
                   "GluePCA block 5 has its own, finer dose series and overlaps blocks 2 and 3; only its 0 pM and 2500 uM points are conditions of the deposited main series, so the other nineteen block-5 runs are reported but not compared.",
                   "The abundancePCA plasmid pMS252 is recoded, which is why its own sequence is used and never the native PYL1 CDS."),
    not_compared = c("GluePCA block 5 at every concentration except 0 pM and 2500 uM")),

  X17_blaVIM2 = list(
    title = "VIM-2 metallo-beta-lactamase (Chen et al. 2020)",
    citation = "Chen JZ, Fowler DM, Tokuriki N. Comprehensive exploration of the translocation, stability and substrate recognition requirements in VIM-2 metallo-beta-lactamase. eLife 9, e56707 (2020).",
    doi = "10.7554/eLife.56707",
    data = "SRA PRJNA607444 (paired-end 2x150; seven library groups x nine selection conditions, two replicates)",
    assay = "Growth selection of E. coli carrying a VIM-2 NNN library on three beta-lactams at nine condition combinations: ampicillin at 2, 16 and 128 ug/mL at 25 and 37 degC, cefotaxime at 0.5 and 4 ug/mL and meropenem at 0.031 ug/mL at 37 degC. The 804 nt ORF is sequenced as seven groups of 39 codons.",
    roles = "input = the group's unselected library, output = that condition's selected library, two replicates; wildtype = the group's wild-type control library.",
    published = "eLife 56707 Supplementary file 2, part 2A 'Fitness Scores' (CC BY 4.0, PMC7308095): one fitness score and standard deviation per amino-acid change per condition, with synonymous variants marked.",
    published_note = "Each samplesheet is compared with its own group and condition. The published table numbers residues by canonical VIM-2 (UniProt Q9K2N0, MFKLL...) while the authors' construct carries an extra Gly after the start Met, so published position p is reference residue p + 1 for p >= 2; verified for all 5,528 rows against the reference translation.",
    unit_of = function(s) sub("^X17_blaVIM2_", "", s),
    # Ampicillin at 2 ug/mL is at or below the wild type's own requirement, so it barely selects and its
    # stop variants are not depleted; those runs are reported per unit and kept out of the pooled number.
    qc_exempt = function(s) grepl("_amp2_", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("the authors' own wild-type ORF, 804 nt (268 codons)",
                "per group: G1 1-117, G2 118-234, G3 235-351, G4 352-468, G5 469-585, G6 586-702, G7 703-804",
                "nnn", "wildtype (primary) and none", "10 (default)", "shotgun"),
      source = c("vim_wt_dna in identify_variants.py of the authors' own repo github.com/johnchen93/DMS-FastQ-processing - the exact string their variant caller compared every read against; verified 23 Nov 2026 by translation (268 codons, no internal stop, B1 motifs STHFHDDRVGG and YGGCAIYELSRT)",
                 "sheet trim_info of the repo's sample_reference.xlsx; the seven frames tile all 804 nt with no gap and no overlap",
                 "the paper's library is NNN mutagenesis, one codon per clone",
                 "a wild-type control library exists for every group, which is what the authors subtract; a codon-level library with one variant per clone also makes false_doubles valid, but the wild-type arm is the publication's own method",
                 "", "the primers of groups 2-7 lie inside the ORF and align; only G1's 5' and G7's 3' overhang soft-clips")),
    deviations = c("The authors' amplicons overlap by a codon at each junction and they assigned each residue to one group (their groups are residues 1-38, 39-77, ... 234-266); this comparison assigns a published residue to the group whose pipeline reading frame contains it, so a junction codon is compared in the neighbouring group's run.",
                   "The construct carries Ile where UniProt Q5U7L7 has Val at residue 185; the authors' sequence is used as published.",
                   "The paper prints antibiotic concentrations as mg/mL where it means ug/mL (the supplementary table's own column names).",
                   "Reference residue 2 (Gly, the construct's extra residue after the start Met) has no published score and is not compared."),
    not_compared = character(0)),

  X32_APH3II = list(
    title = "APH(3')-II aminoglycoside resistance (Melnikov et al. 2014)",
    citation = "Melnikov A, Rogov P, Wang L, Gnirke A, Mikkelsen TS. Comprehensive mutational scanning of a kinase in vivo reveals substrate-dependent fitness landscapes. Nucleic Acids Research 42(14), e112 (2014).",
    doi = "10.1093/nar/gku511",
    data = "SRA SRP042113 / PRJNA196551 (paired-end 2x150 MiSeq, 62 runs: 2 input libraries and 60 selected libraries)",
    assay = "Growth selection of E. coli carrying a designed APH(3')-II substitution library on six aminoglycosides (kanamycin, neomycin, paromomycin, ribostamycin, G418, amikacin), each at four dilutions of the wild-type MIC. The ORF is cut out of the plasmid pool with SacI, ligated into concatemers, Nextera-tagmented and sequenced, so there is no vector flank and no amplicon: variants are read straight off the ORF.",
    roles = "input = the unselected plasmid library (KKA2_Bkg1 for replicate 1, Bkg2 for replicate 2), output = that drug and dilution selected from the same library (selection round S1 on L1 and S2 on L2; S3/S4 for the second amikacin and kanamycin series). No wild-type-only library exists anywhere in SRP042113.",
    published = "Supplementary Data 2 of the paper, one *.aadiff.txt per sequenced library: Delta-AA, 'the observed change in the frequency of each non-WT amino acid at each position after one selection' relative to its matched input library (00README.txt). CC BY-NC 3.0, so the tables are fetched and not committed (published/fetch.sh).",
    published_note = "Score compared here is log10(Delta-AA), the authors' own transform. Each samplesheet is compared with its own drug and dilution, replicate 1 = library L1 and replicate 2 = L2; positions are ORF codon numbers, which with reading_frame 1-795 are the pipeline's own.",
    published_axis = "Published score, log10(Delta-AA)",
    no_anchor_note = "This library contains no synonymous and no stop variants by design: 263 positions x 19 designed non-wild-type amino acids are the authors' own 4,997 possible substitutions, with no 20th class, and the words synonymous, silent, stop and nonsense appear nowhere in the paper.",
    anchors = FALSE,
    unit_of = function(s) sub("^X32_APH3II_", "", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("the whole synthetic neo ORF, 795 nt (X32_APH3II_ORF.fa)", "1-795, so the pipeline's codon index is the ORF codon number",
                "custom: X32_APH3II_wholeORF_codons.csv, 263 positions x 19 designed codons plus each wild-type codon",
                "none (primary) and false_doubles", "10 (default)", "shotgun"),
      source = c("Supplementary Data 1 (the authors' own construct); the six tile libraries were 'pooled in equimolar amounts', so one reference serves every run",
                 "the whole ORF translates to 264 aa and a stop with no internal stop",
                 "built from the authors' published oligo order (4,997 rows); all 263 wild-type codons match the ORF exactly, which is the check that table and reference describe the same construct",
                 "measured, not assumed: 14.0% of the designed codons sit 1 nt from wild type, 41.1% at 2 nt, 44.8% at 3 nt, so the false-doubles estimator has a pool to fit on; none stays primary because 7.8% of clones carry two REAL substitutions by design, which violates its assumption",
                 "the authors instead counted bases at phred >= 30", "no amplicon: tagmented fragments of a concatemer of the ORF")),
    deviations = c("The published score is a ratio of ratios per amino acid (mutant frequency after selection over the same in the input), normalised by each drug's measured MIC rather than by any variant class; deepmutscan computes a fitness from the same two libraries and can only centre it, so Spearman is the only fair statistic (section 4).",
                   "The authors counted amino acids at phred >= 30; the pipeline's --base_qual is left at 40 for cross-study comparability, so counts here are lower than theirs.",
                   "Most read pairs cannot overlap (200-800 nt Nextera inserts, 2x150 reads), so the merge step discards the majority of pairs by construction; depth is ~120,000-fold in the input, so this costs coverage rather than variants. The measured merge rate is in section 3.",
                   "Amikacin rounds S1 and S2 were run against an MIC the authors later found too low: 'Analysis of the aminkacin results showed no sign of negative selection at the three lowest concentrations after using 2.5 ug/mL as the estimated WT MIC. Accordingly, we revised our estimate upwards to 10 ug/mL and performed two new rounds of selection (S3 and S4)' (Supplementary Data 2 00README.txt). Low agreement on the S1/S2 amikacin sheets is in the published data too; the _S3S4_secondselection sheets are the authors' repeat and are never pooled with them.",
                   "KKA2_S2_Ami132_L2 (SRA spots_with_mates 0) and KKA2_S2_Kan18_L2 (2,995 spots) are defective in the archive; those two sheets effectively have one replicate."),
    not_compared = character(0)),

  F06_CARD11 = list(
    title = "CARD11 exons 3-5 saturation genome editing (Meitlis et al. 2020)",
    citation = "Meitlis I, Allenspach EJ, Bauman BM, et al.; Snow AL, James RG. Multiplexed functional assessment of genetic variants in CARD11. American Journal of Human Genetics 107(6), 1029-1043 (2020).",
    doi = "10.1016/j.ajhg.2020.10.015",
    data = "GEO GSE152129 / SRA PRJNA638386 (paired-end; nine regions x two arms, several transfections per region)",
    assay = "Saturation genome editing of CARD11 exons 3-5 (the CARD, LATCH and N-terminal coiled-coil domains, residues 4-146) in Jurkat cells: each region is edited with one gRNA and a saturating donor pool, then read out in two arms - unselected outgrowth, which depletes loss-of-function variants, and ibrutinib selection, which enriches gain-of-function variants.",
    roles = "input = the region's day-2 library, output = the arm's endpoint; three transfections per region serve as replicates. No wild-type-only library exists, so the wildtype arm is not possible.",
    published = "The paper's supplementary tables: Table S1 (mmc2) is the ibrutinib arm and Table S2 (mmc3) the DMSO arm, column log2_score. Cell Press supplementary files are not redistributable, so they are fetched by published/fetch.sh from the project's own download and never committed.",
    published_note = "Each samplesheet is compared with its own region and arm; sheets 31a and 31b are two libraries of region 3.1 and both are compared with that region. Two column headers are swapped in the workbooks - 'aa change' holds the protein HGVS and 'aa_pos' the c. HGVS - and 'score' is a categorical verdict, so log2_score is the comparable column. pos = residue - (that region's first in-frame residue) + 1; every wild-type residue is checked by translating the as-edited reference, which carries the region's PAM edits, so its bases may differ from the published 'ref codon' while the amino acid must agree. 5,363 placements, 0 mismatches. Dropped: 96 intronic single-nucleotide rows (no residue), 303 rows with no log2_score, and 12 rows at residue 120, one codon before region 5.1's reading frame begins.",
    unit_of = function(s) sub("^F06_CARD11_", "", s),
    # The ibrutinib arm is positive selection for gain of function, so its stop variants are not depleted,
    # and region 3.1 has no stop-to-synonymous gap in either arm (measured, PUBLISHED_SCORE_NORMALISATION.md;
    # comparison/recipes.tsv records stop_rescale_safe: NO for region 3.1 and the whole ibrutinib arm).
    qc_exempt = function(s) grepl("_ibrutinib$", s) | grepl("^31[ab]_", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one as-edited reference per region, each carrying that region's own 2-3 synonymous PAM-protection edits (ref/F06_CARD11_refs/F06_CARD11_params.tsv)",
                "per region, from the same table (e.g. 32-121 for region 3.1, 31-144 for region 5.1)",
                "custom: one codon library per region, the donor pool's own targeted codons",
                "none", "10 (default)", "shotgun"),
      source = c("built from the authors' donor table and checked by translation (translation_check PASS for every region run); the same requirement the VHL study taught us, where a reference without its fixed edits pushes every real variant into the multi-codon class",
                 "the region's verified frame in that table",
                 "the targeted codons of that region's donor pool",
                 "false_doubles would need an HDR pre-filter that does not exist, and there is no wild-type-only library",
                 "", "")),
    deviations = c("The authors score with a per-region, per-replicate wild-type normaliser and report log2 of the min-max-scaled fold change; deepmutscan rescales on each run's own synonymous and stop variants. Spearman per region is the fair statistic, and in the ibrutinib arm and region 3.1 the published scores are re-centred on their own synonymous median rather than rescaled on stops.",
                   "Codons 74 and 120 cannot be scored by construction and the authors say so (their oligo table labels those slots 74/intron and 120/intron); 142 of the 144 targeted codons are scorable.",
                   "39 of the 105 libraries these samplesheets reference span several SRA runs and must be concatenated before the pipeline sees them (samplesheets/F06_CARD11/F06_fastq_concatenation.tsv); the cluster kit's stage_reads.sh does not do this on its own."),
    not_compared = c("regions 4.1 and 4.2 (4 samplesheets): not run, because their amplicon could not be closed from the donor table and their PAM edits are unidentified",
                     "region 3.5: published, but no samplesheet exists for it",
                     "the RNA-abundance arm (day-2 cDNA vs gDNA): not a fitness read-out")),

  X35_FKS1 = list(
    title = "Fks1 / Fks2 echinocandin-resistance hotspots (Durand et al. 2026)",
    citation = "Durand R, Torbey AG, Giguere M, Pageau A, Dube AK, Lague P, Landry CR. Mutational landscape and molecular bases of echinocandin resistance in Saccharomyces cerevisiae. GENETICS 233(1), iyag055 (2026).",
    doi = "10.1093/genetics/iyag055",
    data = "SRA PRJNA1126009 (paired-end NovaSeq 6000 2x151; the single-end Element AVITI runs are hotspot 3 and are not used)",
    assay = "Pooled liquid growth competition in yeast whose FKS1 or FKS2 hotspot is NNK-mutagenised at the native chromosomal locus by CRISPR-Cas9. Two rounds of selection in SC at 30 C under caspofungin 0.022 ug/mL, micafungin 0.15 ug/mL or anidulafungin 0.22 ug/mL (about 82 % inhibition of the wild type) or sterile water; in the R1158 tet-off background doxycycline represses the other paralog and is present in every R1158 drug condition.",
    roles = "input = the condition's T0 preculture, output = its T2 pool, two or three replicates (the authors sequence no T1); no wild-type-only library exists, so the wildtype arm is not possible.",
    published = "The authors' own selection coefficients from github.com/Landrylab/Durand_et_al_2026, post/classified/<STRAIN>_<LOCUS>/refined_classification.csv, column `s` (gyoza's fitness_T2, renamed in post/scripts/classify_variants.py). The repository's MIT licence covers its code, so the tables are fetched, not committed (published/fetch.sh).",
    published_note = "Only four strain x locus combinations were deposited classified - BY4741 FKS1-HS1 and FKS1-HS2, R1158 FKS2-HS1 and FKS2-HS2, which are the ones the authors' own driver.ipynb classifies - so 18 of the 30 samplesheets have a published counterpart. Each is compared with its own strain, hotspot and compound. Paper residue = codon index in the reading frame + Pos_start - 1 (639, 1353, 659, 1372); all 2,377 placements re-check the published wild-type residue against the reference codon, with 0 mismatches.",
    unit_of = function(s) sub("^X35_", "", s),
    # Stop variants only deplete where the mutated paralog is the only one being expressed. In BY4741 both
    # paralogs are wild type, so an FKS1 nonsense variant is tolerated (fks1 null is viable in a FKS2+
    # background), and in R1158 without doxycycline the other paralog is still on. The drug arms are
    # positive selection for resistance, not selection for function. comparison/recipes.tsv already
    # records stop_rescale_safe: NO in the drug arms.
    qc_exempt = function(s) grepl("^BY4741_", s) | grepl("_none$", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one reference per locus and hotspot: 300 nt of native CDS, the mutagenised window, 300 nt of native CDS, taken from sacCer3",
                "301-327 (FKS1-HS1, 9 codons), 301-324 (FKS1-HS2, FKS2-HS1, FKS2-HS2, 8 codons each)",
                "custom: codon_libraries/X35_<locus>_<HS>_codons.csv, NNK at every position of the window",
                "false_doubles (primary) and none", "10 (default)", "shotgun"),
      source = c("built 23 Nov 2026 from the UCSC sacCer3 REST API and verified against the authors' own layout.csv anchors and wt_seq.csv cores (ref/X35_FKS_refs/README.md, ten checks per window); the authors' notebook constants disagree with the genome at six sites and were not used",
                 "the authors' own Pos_start and window length; 300 is divisible by 3, so the construct is in frame and the flanks, being native CDS, must not be scored",
                 "wt_seq.csv declares codon_mode NNK for all five hotspots and the oligo notebook inserts a literal NNK at exactly one codon per oligo",
                 "a single-codon NNK library, so the false-doubles estimator is in its valid regime; no unmutated template library was sequenced",
                 "", "")),
    deviations = c("The authors divide each variant's log2 fold change by that condition's number of mitotic generations (2.3 to 6.9, config/project_files/nbgen.csv) and centre it on the median of the silent variants with the wild-type sequence itself excluded, because the wild-type oligo is over-represented by design. deepmutscan rescales on each run's own synonymous and stop variants. Spearman is therefore the fair statistic.",
                   "NNK reaches a synonymous codon only where the wild-type amino acid has a second codon ending in G or T, so the silent class is sparse, and the authors say so for hotspot 2 in particular. Expect agreement in rank with an offset in scale there.",
                   "Every sequenced pool is the NNK singles mixed with ortholog hotspot haplotypes at Hamming distance 2-7 in the same window (pool_type single_ortho on all 125 layout rows). Those are genuine multi-codon variants in the same amplicon; the pipeline scores single-codon variants and leaves them aside, while the authors' 2024 DiMSum run had to admit them explicitly.",
                   "The mutagenised window is 24-33 nt, by far the smallest target in the set, so per-position depth is very high and the run QC is driven by the anchors rather than by coverage."),
    not_compared = c("R1158 FKS1-HS1 and FKS1-HS2 (10 samplesheets) and BY4741 FKS2-HS1 and FKS2-HS2 (2): run, but the authors deposited no classified score table for those strain x locus combinations",
                     "FKS1-HS3: single-end reads only, not run")),

  X9_PjDHFR = list(
    title = "PjDHFR deep mutational scan (Rouleau et al. 2024)",
    citation = "Rouleau FD et al. Deep mutational scanning of Pneumocystis jirovecii dihydrofolate reductase reveals allosteric mechanisms of resistance. PLOS Genetics 20(4), e1011252 (2024).",
    doi = "10.1371/journal.pgen.1011252",
    data = "SRA PRJNA1013557 (paired-end; three fragments x three conditions x three replicates)",
    assay = "Growth competition in yeast expressing a codon-optimised P. jirovecii DHFR from pAG416-GPD, in DMSO and under methotrexate at IC75 (4 ug/mL) and IC90 (20 ug/mL). The NNK library is sequenced as three fragments of the ORF; a variant's score is its change in frequency between time zero and the end of the competition.",
    roles = "input = the fragment's T0 library, output = that condition's endpoint, three replicates; no wild-type-only library.",
    published = "The authors' long-form per-codon tables (Longform_dataframes/total_{DMSO,MTX4,MTX20}_longform_CoS_t15.csv, github.com/Landrylab/Rouleau_et_al_2024 at cd3d70b): median selection coefficient over the three replicates. MTX4 = IC75 and MTX20 = IC90 (Read_processing_analysis/Read_processing_PjDHFR-DMS.py:268). The repository states no licence, so the tables are fetched, not committed (published/fetch.sh).",
    published_note = "Codon-level scores averaged per amino-acid change. Each samplesheet is compared with its own fragment and condition. The published position is the ORF residue; the pipeline's codon 1 is residue 2 (F1), 74 (F2) or 146 (F3).",
    unit_of = function(s) sub("^X9_PjDHFR_", "", s),
    # The DMSO arm selects for nothing: PjDHFR function is not required without methotrexate, so its stop
    # variants are not depleted (measured: raw stop median +0.16 to +0.54 against synonymous -0.06 to +0.17,
    # AUC 0.005-0.249 in all six runs). comparison/recipes.tsv already records stop_rescale_safe: NO in DMSO.
    qc_exempt = function(s) grepl("_DMSO$", s),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("pAG416-GPD-PjDHFR, 669 nt (24 nt + the 621 nt ORF + 24 nt)",
                "F1 28-243, F2 244-459, F3 460-642 (one run per fragment)", "nnk",
                "false_doubles (primary) and none", "10 (default)", "shotgun"),
      source = c("reference built and verified 23 Nov 2026 by translation against UniProt A0EPZ9 (whole ORF = 206 aa, starts MDWQKS, ends WIRDI*)",
                 "the three fragments of the paper's Fig. 1; verified: each translates without an internal stop and the paper's F199 lands on F3 codon 54, a Phe",
                 "Rouleau 2024 Methods: NNK oligo mutagenesis, one codon per oligo",
                 "a codon-level library with one variant per clone, so the false-doubles estimator is valid here (project note on its three regimes); no wild-type-only library exists, so the wildtype arm is not possible",
                 "", "")),
    deviations = c("The authors convert log2 fold change into a selection coefficient per generation and keep variants above a read threshold (t15); deepmutscan rescales each run on its own synonymous and stop variants. Spearman is therefore the fair statistic.",
                   "DiMSum's error model is off for this study (make_params.py rule 8): with three replicates it needs 90 variants present above --min_counts in all six libraries, and the IC90 arm has 82. The pipeline's own fitness estimator, which this report uses, is unaffected.",
                   "The DMSO arm is a control for the drug arms rather than a strong selection, so its anchors are weak; the run QC flags that where it happens."),
    not_compared = character(0)),

  D07_GCK = list(
    title = "GCK abundance (Gersing et al. 2024)",
    citation = "Gersing S et al. Characterizing glucokinase variant mechanisms using a multiplexed abundance assay. Genome Biology 25 (2024).",
    doi = "10.1186/s13059-024-03238-2",
    data = "GEO GSE226732 / SRA (paired-end NextSeq 550, 14 tiles)",
    assay = "Variant abundance by DHFR protein-fragment complementation (DHFR-PCA) in yeast: a POPCode-mutagenised GCK library (one NNK codon per oligo) is selected on methotrexate; stable, abundant variants grow. Sequenced as 14 tiles of the ORF (TileSeq), each with a wild-type control library.",
    roles = "input = pre-selection, output = post-selection, two replicates per tile; wildtype = the pre-selection wild-type GCK control library of the same tile.",
    published = "MaveDB urn:mavedb:00000096-b-1 (CC0): abundance scores from tileseqMave, synonymous ~1 and nonsense ~0.",
    published_note = "Published scores are protein-level; the 14 tile runs are combined by averaging a variant over every tile that scored it.",
    unit_of = function(s) "GCK",
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("yeast-codon-optimised GCK ORF with its attB flanks (1,449 nt)", "16-1410 (465 codons), the same for every tile",
                "nnk", "wildtype (primary) and none", "10 (default)", "shotgun: tiles lie inside the full-ORF reference"),
      source = c("built and verified 23 Nov 2026 from the authors' construct (study NOTES / stub)", "whole ORF, so pipeline codon = GCK residue; identical to the November runs",
                 "Gersing 2024 Methods: 'oligos containing a central degenerate NNK codon were designed for each codon in the GCK sequence'",
                 "the authors subtract the wild-type control (tileseqMave); POPCode clones carry several codon changes, which makes false_doubles mis-specified here, so it is not run",
                 "", "")),
    deviations = c("tileseqMave regresses scores on pre-selection depth and normalises per regional library; deepmutscan rescales per tile run on that tile's synonymous and stop variants.",
                   "Published scores sit on synonymous = 1, nonsense = 0; for plotting they are shifted to synonymous = 0, nonsense = -1 (Spearman is unaffected)."),
    not_compared = character(0)),

  X25_UBE2I_SUMO1 = list(
    title = "UBE2I yeast complementation (Weile et al. 2017)",
    citation = "Weile J et al. A framework for exhaustively mapping functional missense variants. Molecular Systems Biology 13, 957 (2017).",
    doi = "10.15252/msb.20177908",
    data = "SRA SRP109119 / PRJNA390305 (paired-end NextSeq 500)",
    assay = "Functional complementation of a temperature-sensitive yeast ubc9 allele by human UBE2I at 36 degC. The POPCode library is sequenced as five tiles (DMS-TileSeq), each with non-selected, selected and wild-type control libraries.",
    roles = "input = nonselect1/2, output = select1/2, wildtype = wt1 of the tile (the pipeline takes exactly one; wt2 is left out, samplesheets/README.md).",
    published = "MaveDB urn:mavedb:00000001-a-3 (CC0): TileSeq-only scores, regressed onto the BarSeq scale; measured anchors synonymous 0.876, nonsense 0.100.",
    published_note = "Protein-level scores; the five tiles are combined by averaging a variant over every tile that scored it. SUMO1 (three tiles) was not run: its vector flank is unpublished.",
    unit_of = function(s) "UBE2I",
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type", "error_correction", "min_counts", "sequencing"),
      value = c("UBE2I in its pHYCDest template, 1,147 nt", "182-658", "nnn", "wildtype (primary) and none", "10 (default)", "shotgun"),
      source = c("rothlab/tileseq_package UBE2I_seq.txt (the authors' own template)", "the UBE2I ORF in that template (FASTA header); identical to the November runs",
                 "the paper says NNK, but the authors' own counts put only ~71% of library weight in NNK codons; nnn opens every codon the library demonstrably contains (stub notes)",
                 "TileSeq subtracts the wild-type control library; POPCode makes false_doubles mis-specified, so it is not run", "", "")),
    deviations = c("The authors fit a regression onto the BarSeq scale and impute missing variants in a separate score set; this comparison uses the TileSeq-only set.",
                   "Published anchors (0.876 / 0.100) are mapped to 0 / -1 for plotting."),
    not_compared = character(0)),

  D20_VHL = list(
    title = "VHL saturation genome editing (Buckley et al. 2024)",
    citation = "Buckley M et al. Saturation genome editing maps the functional spectrum of pathogenic VHL alleles. Nature Genetics 56, 1446-1455 (2024).",
    doi = "10.1038/s41588-024-01800-z",
    data = "ENA PRJEB75229 (paired-end 2x151 NextSeq 500)",
    assay = "SGE of VHL in HAP1 cells, where VHL loss is selected against; cells sampled at day 6, 13 and 20; the edited genomic amplicon is sequenced.",
    roles = "input = day 6, output = day 13 or day 20 (separate runs), two replicate libraries; wildtype = the region's negative-control library (unedited template). Three conditions, read from the ENA sample titles and the authors' 230415_VHL_all_no_plots.Rmd ('rLD ... enriched with DAB', 'rL4 ... without DAB', 'rLH ... + HIF1A KO') and the BioSample descriptions: the 2021 r1/r2 libraries are the initial experiments without DAB; rL43/44 (2022-05-11) and x1b rL43/44 (2022-08-22) are the DAB-treated published arm; rL4H1/H2 (2022-08-22) are HAP1-HIF1A-KO cells.",
    published = "MaveDB urn:mavedb:00000675-a-1 (CC BY 4.0): 'Complete VHL SGE data'. Function score = log2(day 20 / day 6), synonymous median 0, for DAB-treated cells (column score), without DAB (score_no_DAB) and in HIF1A-KO cells (score_HAP1-HIF1A-KO; VHL loss is not selected against there, so this condition is a negative control).",
    published_note = "SNV-level scores averaged per amino-acid change. Each day 6 vs day 20 run is compared with the published score of its own condition; day 13 runs are reported but not compared. Runs of the same amplicon and condition from different dates are averaged.",
    unit_of = function(s) {
      amp <- sub("_.*$", "", s); date <- sub("^[^_]+_([0-9]+)_.*$", "\\1", s)
      cond <- ifelse(grepl("^2021", date), "noDAB:", ifelse(date == "20220822" & amp %in% c("VHLx2", "VHLx3a"), "HIF1AKO:", ""))
      ifelse(grepl("_D6_vs_D20$", s), paste0(cond, amp), NA)
    },
    # Two kinds of run cannot deplete stops, by biology rather than by any fault of the run, and are
    # exempt from the stop-based QC: the HAP1-HIF1A-KO libraries (VHL loss is not selected against there -
    # the authors' own negative control) and the exon-1 amplicons, whose codons 1-53 lie upstream of the
    # internal start M54, so a stop there is near-neutral.
    qc_exempt = function(s) grepl("^VHLx1", s) | (grepl("_20220822_", s) & grepl("^VHLx(2|3a)", s)),
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one amplicon per region with the donor's PAM/HDR edits (D20_VHL_<amplicon>.fa)", "per amplicon (D20_VHL_amplicons.json)",
                "custom: WT codon + its single-nucleotide neighbours", "wildtype (primary) and none; sheets without a negative control get none only", "10 (default)", "shotgun"),
      source = c("the authors' published donor sequences (VHL-SGE code, Mutagenize/*_sge_order.txt), stub notes", "derived from NM_000551 / ENST00000256474",
                 "SNV-level SGE library by design", "a genuine unedited-template library exists per region; false_doubles is inert on SNV libraries",
                 "the authors keep variants with pre-selection frequency >= 1e-5 instead", "")),
    deviations = c("The authors rescale every region to a global synonymous-nonsense span using stops at p.54-194 only; deepmutscan anchors each run on its own stops.",
                   "The fixed HDR edits were missing from the 23 Nov references; they were measured from the reads and patched in before these runs (studies/D20_VHL/ref/observed_fixed_edits.tsv, NOTES.md).",
                   "VHLx1a2 and VHLx1c2 (the DAB-arm libraries for exon 1's 5' half) are not run: their fixed edits are carried by only 25-47% of edited reads (mixed donor pools). The DAB comparison therefore covers x1b, x2, x3a and x3b only.",
                   "VHL codons 1-53 lie upstream of the internal start codon M54, so variants there are expected to be near-neutral; low agreement in x1c/x1b's 5' part is expected."),
    not_compared = c("D6 vs D13 runs (the published score is D20/D6)")),

  X47_BRCA1 = list(
    title = "BRCA1 SGE across cell types (Dace et al. 2026)",
    citation = "Dace P et al. Saturation genome editing of BRCA1 across cell types accurately resolves cancer risk. Nature Genetics (2026).",
    doi = "10.1038/s41588-026-02832-3",
    data = "ENA PRJEB95141 (paired-end 2x151)",
    assay = "SGE of BRCA1 coding regions in HAP1 (day 5 vs day 14) and in non-transformed HMEC cells (day 7 vs day 14 / day 21, untreated and olaparib).",
    roles = "HAP1: input = D5, output = D14; HMEC: input = D7, output = D14 or D21; replicate = library index. Wildtype = the target's negative-control library where one exists.",
    published = "phoebedace/BRCA1_SGE_HAP1_HMEC data_for_plots/{HAP1,HMEC}_variants_unfiltered.csv (MIT), commit 37fc69b; replicate function scores r1/r2, synonymous centred at 0 per region.",
    published_note = "SNV-level scores (mean of r1 and r2) averaged per amino-acid change. HAP1 runs are compared with the HAP1 table; HMEC untreated D7 vs D21 runs with the HMEC table, whose score combines D7-D14 and D14-D21 (HMEC_global.R line 422). Positions are placed on hg38 by matching each amplicon to chr17 (UCSC hg38).",
    unit_of = function(s) {
      tg <- sapply(strsplit(s, "_"), `[`, 2)
      ifelse(grepl("_HAP1_D5_vs_D14$", s), paste0("HAP1:", tg),
             ifelse(grepl("_HMEC_untreated_D7_vs_D21$", s), paste0("HMEC:", tg), NA))
    },
    params = data.frame(
      parameter = c("fasta", "reading_frame", "mutagenesis_type / custom_codon_library", "error_correction", "min_counts", "sequencing"),
      value = c("one amplicon per region, with the donor's PPE edits applied (X47_BRCA1_<amplicon>_PPEpatched.fa)", "per region (X47_BRCA1_regions.json)",
                "custom: WT codon + single-nucleotide neighbours", "none (primary); wildtype where the sheet has a negative control", "10 (default)", "shotgun"),
      source = c("the authors' input_files/fasta with the lower-case edits and their c. coordinates (stub notes)", "derived from NM_007294",
                 "SNV saturation HDR donor libraries (Dace 2026 Methods)", "the authors apply no error correction; false_doubles is inert on SNV libraries", "", "")),
    deviations = c("Non-coding targets (BRCA1u1, x1, i11) and x11alt/x17q are not run: no coding reading frame or no built reference.",
                   "The authors centre synonymous at 0 per region but do not equalise nonsense; published scores are rescaled per region to nonsense median -1 for plotting.",
                   "HMEC olaparib and D7 vs D14 runs are reported but not compared (the published HMEC table is the untreated combined score)."),
    not_compared = c("HMEC olaparib runs", "HMEC D7 vs D14 runs"))
)
