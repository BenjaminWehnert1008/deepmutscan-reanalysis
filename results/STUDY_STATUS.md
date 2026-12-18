# Study status and agreement with the published scores

State on 18 Dec 2026, pipeline nf-core/deepmutscan `dev` 9046868 (see `pipeline.lock.yaml`). 85 published DMS studies (86 records; X33 has two) were screened. IDs are internal labels: D = growth/complementation assay, F = FACS assay, N = added lead, X = later literature sweep. Every row names the gene and links the paper.

| status | studies |
|---|---:|
| Ran and compared with published scores | 9 |
| Ready to run: inputs committed, not launched yet | 8 |
| Ready in principle, blocked by one item | 4 |
| Excluded for now | 1 |
| Needs FACS sorted-bin support (pipeline v2) | 4 |
| Designed multi-mutant library (later pipeline version) | 5 |
| Parts missing: needs study-specific work | 27 |
| Not usable: no raw reads, barcode read-out, single-end reads or no selection | 28 |

## Ran: Spearman correlation with the published scores

Correction: `wt` = wildtype-template error correction, `fd` = false_doubles. Values pool every condition that passes QC (stop variants separate from synonymous ones, AUC >= 0.8, with a usable gap). "All runs" includes every condition. The higher arm is in bold.

| ID | Gene / target | Publication | with correction | without correction | all runs (with / without) | method | runs | note |
|---|---|---|---:|---:|---:|---|---:|---|
| X17 | blaVIM-2 (E. coli, beta-lactams) | [Chen 2020](https://doi.org/10.7554/eLife.56707) | 0.950 | **0.967** | 0.843 / 0.863 | wt | 124/126 | 62 units; 2 runs failed (G7_amp128_25C, DiMSum error model); record `runs/20261215T134744` |
| X9 | PjDHFR (yeast, methotrexate) | [Rouleau 2024](https://doi.org/10.1371/journal.pgen.1011252) | **0.960** | 0.946 | 0.923 / 0.911 | fd | 18/18 | DiMSum error model off for this study; record `runs/20261215T081640` |
| D20 | VHL (HAP1 SGE) | [Buckley 2024](https://doi.org/10.1038/s41588-024-01800-z) | 0.890 | **0.899** | 0.772 / 0.784 | wt | 50/52 | 3 conditions, each vs its own published column; 2 runs failed (DiMSum); record `runs/20261215T000754` |
| X25 | UBE2I (yeast complementation) | [Weile 2017](https://doi.org/10.15252/msb.20177908) | **0.896** | 0.835 | same | wt | 10/10 | UBE2I only; SUMO1 held back (no flank); record `runs/20261215T000754` |
| D17 | BRCA1 (HAP1 SGE) | [Findlay 2018](https://doi.org/10.1038/s41586-018-0461-z) | **0.883** | 0.875 | same | wt | 26/26 | record `runs/20261215T000754` |
| D07 | GCK abundance (yeast) | [Gersing 2024](https://doi.org/10.1186/s13059-024-03238-2) | **0.882** | 0.855 | same | wt | 28/28 | record `runs/20261215T000754` |
| D09 | amiE (E. coli) | [Wrenbeck 2017](https://doi.org/10.1038/ncomms15695) | 0.71 / 0.91 / 0.68 | 0.94 / 0.95 / 0.89 | same | fd | 48/48 | per substrate ACT/IB/PRO; no pooled figure; record `runs/20261214T002632` |
| X3 | MSH2 (HAP1, 6-TG) | [Jia 2021](https://doi.org/10.1016/j.ajhg.2020.12.003) | **0.640** | 0.460 | same | fd | 42/42 | pooled over unstitched tiles; median per-tile rho 0.71 in both arms is the fairer figure; record `runs/20261214T012956` |
| N01 | RBM20 localisation (HeLa, FACS sort) | [Fenzl 2026](https://doi.org/10.64898/2026.06.10.730167) | 0.975 / 0.917 / 0.948 | 0.984 / 0.964 / 0.968 | same | fd | 3 domains | separate analysis of the authors' bundle; per domain RRM / RS / Erich; FACS read-out, so analysed outside the growth-competition fitness model |

## Ready to run, blocked, excluded

| ID | Gene / target | Publication | status | runs prepared | note |
|---|---|---|---|---:|---|
| X18 | PYL1 (yeast) | [Stammnitz 2026](https://doi.org/10.1038/s41467-026-70341-2) | ready to run | 154 | inputs, published scores and report config committed; not yet launched |
| X52 | MET kinase domain (Ba/F3) | [Estevam 2024](https://doi.org/10.7554/eLife.91619) | ready to run | 48 | prepared; accession corrected to PRJNA1136906 |
| X33_main | PALB2 main screens (mES) | [Nat Commun 2026](https://doi.org/10.1038/s41467-025-67252-z) | ready to run | 5 | prepared |
| X33 | PALB2 exon 10 (SGE) | [Nat Commun 2026](https://doi.org/10.1038/s41467-025-67252-z) | ready to run | 2 | prepared |
| X35 | FKS1/FKS2 (yeast, echinocandin) | [Durand 2026](https://doi.org/10.1093/genetics/iyag055) | ready to run | 60 | prepared; 18 of 30 sheets have published scores to compare |
| D19 | BRCA2 DBD (HAP1 SGE) | [Huang et al. 2025](https://doi.org/10.1038/s41586-024-08388-8) | ready to run | 44 | prepared (MaveDB 00001225-a-1) |
| D16 | TP53 DBD (H1299) | [Kotler 2018](https://doi.org/10.1016/j.molcel.2018.06.012) | ready to run | 32 | prepared (MaveDB 00000059-a-1) |
| F06 | CARD11 (TMD8) | [Meitlis et al.](https://doi.org/10.1016/j.ajhg.2020.10.015) | ready to run | 14 | 14 of 18 sheets; regions 4.1/4.2 need ~100 nt of GRCh38 chr7 |
| X32 | APH(3')-II (E. coli) | [Melnikov 2014](https://doi.org/10.1093/nar/gku511) | blocked | - | pipeline refuses a library with no synonymous variant (fix belongs upstream); counts are fine |
| X39 | RAD51D (U2OS) | [Darrah et al.](https://doi.org/10.64898/2026.01.11.698865) | blocked | - | waits on the paper's Supplementary Data 3 |
| X47 | BRCA1 coding + non-coding (SGE) | [Dace 2026](https://doi.org/10.1038/s41588-026-02832-3) | blocked | - | sample roles unclear; HAP1 shows no selection in HDR reads; smoke run only |
| X22 | SLC22A1/OCT1 (HEK293T) | [Yee 2024](https://doi.org/10.1016/j.molcel.2024.04.008) | blocked | - | cytotoxicity timepoints unstated, reverse selection |
| D18 | BAP1 (HAP1 SGE) | [Waters 2024](https://doi.org/10.1038/s41588-024-01799-3) | excluded | - | single-end reads; Benni 23 Nov: out until the pipeline supports it |

## Not runnable with the current pipeline

| ID | Gene / target | Publication | reason |
|---|---|---|---|
| F01 | GPR161 | [Howard 2026](https://doi.org/10.64898/2026.10.30.762644) | needs FACS sorted-bin support (pipeline v2) |
| F02 | KCNJ2 / Kir2.1 | [Coyote-Maestas 2022](https://doi.org/10.7554/eLife.76903) | needs FACS sorted-bin support (pipeline v2) |
| X42 | MUTYH | [Hemker 2025](https://doi.org/10.1016/j.ajhg.2025.07.005) | needs FACS sorted-bin support (pipeline v2) |
| X53 | GPR68 / OGR1 | [Howard 2025](https://doi.org/10.1016/j.cell.2024.11.036) | needs FACS sorted-bin support (pipeline v2) |
| X4 | KRAS 4B | [Weng 2024](https://doi.org/10.1038/s41586-023-06954-0) | designed multi-mutant library (deferred) |
| N02 | KRAS 4B (same reads as X4) | [Weng et al. 2024](https://doi.org/10.1038/s41586-023-06954-0) | designed multi-mutant library (deferred) |
| D02 | GRB2-SH3 + PSD95-PDZ3 | [Faure 2022](https://doi.org/10.1038/s41586-022-04586-4) | designed multi-mutant library (deferred) |
| D03 | TARDBP / TDP-43 (PRD) | [Bolognesi 2019](https://doi.org/10.1038/s41467-019-12101-z) | designed multi-mutant library (deferred) |
| X34 | GB1 | [Olson 2014](https://doi.org/10.1016/j.cub.2014.09.072) | designed multi-mutant library (deferred) |
| D08 | GCK (activity) | [Gersing 2023](https://doi.org/10.1186/s13059-023-02935-8) | the authors' tileseqMave parameter sheet (or an Addgene login for #14316) |
| D01 | aPCA domainome (pooled, many domains) | [Beltran 2025](https://doi.org/10.1038/s41586-024-08370-4) | per-domain nucleotide ORFs (rebuildable) or the Lehner DiMSum config |
| D15 | TP53 (full ORF, ASMv1.0) | [Giacomelli et al. 2018](https://doi.org/10.1038/s41588-018-0204-y) | Addgene login (#158579 pMT_025 flanks) |
| D21 | RAD51C | [Olvera-León 2024](https://doi.org/10.1016/j.cell.2024.08.039) | the ENA accession the paper promised but never named |
| D22 | BRCA2 (mESC) | [Sahu 2023](https://doi.org/10.1371/journal.pgen.1010940) | the amplicon reference / sequenced construct |
| F03 | FKRP + LARGE1 (SMuRF) | [Ma 2024](https://doi.org/10.1016/j.cell.2024.08.047) | Addgene #205150 / #205151 flanks |
| F04 | ACE2 | [Chan 2020](https://doi.org/10.1126/science.abc0870) | Addgene #141185 (pCEP4-myc-ACE2) flanks |
| N03 | RNU4-2 | [De Jonghe 2025](https://doi.org/10.1101/2025.04.08.25325442) | a per-study step, not a file |
| X1 | RBM20 (ICS) | [Fenzl 2026](https://doi.org/10.64898/2026.06.10.730167) | the RBM20 bundle (same as N01) |
| X5 | APP / Abeta42 | [Seuma 2021](https://doi.org/10.7554/eLife.63364) | the 126 nt Abeta42 coding sequence as cloned |
| X7 | ccdB | [Bajaj et al. 2022](https://doi.org/10.1002/pro.4357) | the index key for SRR17982061 |
| X8 | FOS / JUN | [Diss 2018](https://doi.org/10.7554/eLife.32472) | a per-study step, not a file |
| X10 | C. albicans ERG11 | [Bedard 2024](https://doi.org/10.1038/s41564-024-01819-2) | a per-study step, not a file |
| X14 | IAPP / amylin | [Badia et al.](https://doi.org/10.1038/s41467-026-70611-z) | the --fasta flanks around the settled 111 nt ORF |
| X15 | BARD1 | [Woo et al.](https://doi.org/10.1101/2025.11.03.25339440) | confirmation that the raw reads exist (no accession anywhere) |
| X19 | YAP1 | [Fowler et al. 2010](https://doi.org/10.1038/nmeth.1492) | the reading frame of the 25-codon window |
| X21 | fabZ + lpxC + murA | [Dewachter 2023](https://doi.org/10.1038/s41467-023-35940-3) | Supplementary Data 1 and 2 (MOESM4/MOESM5) |
| X27 | MYH7 | [Friedman 2024](https://doi.org/10.1161/CIRCGEN.123.004377) | a per-study step, not a file |
| X28 | PTEN | [Mighell 2018](https://doi.org/10.1016/j.ajhg.2018.03.018) | the sequenced construct for any quadrant |
| X36 | dfrB1 | [Cisneros 2025](https://doi.org/10.1126/sciadv.add9109) | two decisions: which paper is the record, and sign-off on the reconstructed reference |
| X38 | PTPN11 / SHP2 (full length) | [Jiang 2025](https://doi.org/10.1038/s41467-025-60641-4) | tile nucleotide sequences, the oligo-pool variant list and per-tile primers |
| X40 | EGFR L858R kinase domain | [Wang 2025](https://doi.org/10.1038/s41698-025-01086-2) | the sequenced construct |
| X44 | CALM1 + CALM2 + CALM3 + TPK1 | [Weile et al. 2017](https://doi.org/10.15252/msb.20177908) | pHYCDest flanks for CALM1 and TPK1, or sign-off on the transplant |
| X45 | NPC1 | [Erwood 2022](https://doi.org/10.1038/s41587-021-01201-1) | a per-study step, not a file |
| X50 | FDX1 | [Hsiao 2026](https://doi.org/10.1038/s41467-025-67869-0) | Addgene login (#158579 pMT_025 flanks) - same one as D15 |
| X56 | RAD51D + XRCC2 | [Casadei 2026](https://doi.org/10.64898/2026.06.12.731983) | IGVF portal sign-in for IGVFDS8628CRZA and IGVFDS2228GRCP |
| X57 | anti-fluorescein scFv | [Adams et al. 2016](https://doi.org/10.7554/eLife.23156) | a per-study step, not a file |
| D04 | MTHFR | [Weile 2021](https://doi.org/10.1016/j.ajhg.2021.05.009) | scores on MaveDB only; "SRA" does not occur in the full text |
| D05 | HMBS | [van Loggerenberg et al. 2023](https://doi.org/10.1016/j.ajhg.2023.08.012) | scores on MaveDB only (quoted availability statement) |
| D06 | CBS | [Sun 2020](https://doi.org/10.1186/s13073-020-0711-1) | raw COUNTS on MaveDB, not raw reads |
| D10 | SRC (CD scan) | [Ahler 2019](https://doi.org/10.1016/j.molcel.2019.02.003) | CD scan read-out is barcodes |
| D11 | SRC | [Nguyen 2023](https://doi.org/10.1002/pro.4656) | barcodes only |
| D24 | HRAS | [Bandaru 2017](https://doi.org/10.7554/eLife.27810) | no raw reads anywhere; 48 FASTQ pairs would be needed |
| F05 | CXCR4 + CCR5 | [Heredia 2018](https://doi.org/10.4049/jimmunol.1800343) | three overlapping ~800 bp fragments read at 2x250: the mates cannot reach each other |
| X2 | RBM20 CRISPR-KO screen | [Kornienko 2023](https://doi.org/10.1038/s41467-023-39965-6) | a genome-wide pooled CRISPR-KO screen, not a DMS |
| X6 | DDX3X | [Radford 2023](https://doi.org/10.1038/s41467-023-43041-4) | no paired-end reads for the selection experiment |
| X11 | CHEK2 | [McCarthy-Leo 2024](https://doi.org/10.1371/journal.pgen.1011375) | nothing deposited: "All relevant data are within the paper and its Supplementary" |
| X12 | LDLR | [Tabet et al.](https://doi.org/10.1126/science.ady7186) | a 25-mer barcode is the only variant identifier in the reads |
| X13 | AIRE | [Axakova 2026](https://doi.org/10.1016/j.ajhg.2026.07.008) | scores on MaveDB and in Table S4 only (quoted) |
| X16 | CXCR4 + CCR5 (same as F05) | [Gill 2023](https://doi.org/10.1016/j.jbc.2023.105229) | same study as F05: the mates cannot overlap |
| X23 | DIMPLE: VatD, TRPV1, OPRM1 | [Macdonald 2023](https://doi.org/10.1186/s13059-023-02880-6) | no selection experiment for the new arms - baseline plasmid libraries only |
| X24 | CRBN + VHL | [Hanzl 2023](https://doi.org/10.1038/s41589-022-01177-2) | 37 of 38 runs are single-end and file2 is required |
| X26 | EfrCD | [Meier 2023](https://doi.org/10.1038/s41589-022-01205-1) | reads not deposited - but this negative rests on a check that was never completed; one GEO lookup would settle it |
| X29 | HSP82 / Hsp90 | [Flynn 2020](https://doi.org/10.7554/eLife.53810) | barcode-only read-out |
| X30 | yeast ubiquitin | [Roscoe et al. 2013](https://doi.org/10.1016/j.jmb.2013.01.032) | barcoded |
| X31 | blaTEM-1 | [Firnberg 2014](https://doi.org/10.1093/molbev/msu081) | 1.3 M 454 GS-FLX reads, not deposited |
| X37 | TEM-1 (collateral fitness) | [Goff 2026](https://doi.org/10.1093/molbev/msag106) | sequencing counts and fitness values only (quoted) |
| X41 | HIS3 | [Jiang et al. 2025](https://doi.org/10.1101/2025.01.11.631697) | no deposited sequencing data of any kind |
| X43 | STK11 / LKB1 | [Zimmerman 2025](https://doi.org/10.1101/2025.07.14.664734) | no deposited raw reads; the preprint has no availability statement at all |
| X46 | SOD1 | [Axakova 2025](https://doi.org/10.1016/j.ajhg.2025.08.019) | availability statement read: no reads |
| X48 | Tsuboyama mega-scale stability | [Tsuboyama 2023](https://doi.org/10.1038/s41586-023-06328-6) | no raw reads deposited (the reads that exist are paired-end NovaSeq; the deposit is Zenodo/GitHub processed data only, with no SRA study record) — a whole assay family (cDNA-display proteolysis) stays out of reach |
| X49 | AtSWEET13 | [Narayanan 2024](https://doi.org/10.1101/2024.06.28.601307) | no deposited reads |
| X51 | ASMv1.0 methods (TP53 arm) | [Yang 2021](https://doi.org/10.1101/2021.06.16.448102) | as a dataset it duplicates D15 on the same reads; as PUBLISHED GROUND TRUTH it may be the best thing in the set - see RUN_ORDER |
| X54 | OPRM1 | [Howard 2026](https://doi.org/10.64898/2026.10.12.758633) | no deposited reads |
| X55 | LMNA | [Mella 2026](https://doi.org/10.64898/2026.09.17.752442) | no deposited reads; two months old, worth re-triaging at journal publication |

Source of the groups and reasons: the project dataset screen of 23 Nov 2026.
