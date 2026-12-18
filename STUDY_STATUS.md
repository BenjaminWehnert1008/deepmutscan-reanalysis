# Study status and correlation with published scores

State on 18 Dec 2026. Pipeline nf-core/deepmutscan `dev` 9046868 (pin in `pipeline.lock.yaml`). 85 studies (86 records, X33 twice) were screened.

| status | count |
|---|---:|
| Ran, compared with published scores | 8 |
| Runnable, inputs committed, not launched | 8 |
| Runnable in principle, blocked by one item | 4 |
| Excluded for now (D18) | 1 |
| Incompatible for now: FACS only (2a) | 4 |
| Incompatible for now: multi-mutant (2b) | 5 |
| Parts missing, study-specific work (3) | 28 |
| Not usable: no reads, barcodes, single-end, no selection (4) | 28 |

## Ran: Spearman rho against the published scores

Correction method: `wt` = wildtype-template error correction, `fd` = false_doubles. Headline = pooled over all units that pass report QC (stop vs synonymous AUC >= 0.8 and anchor gap >= half the study median). "All runs" = the same, with no QC exclusion. Higher of the two arms in bold.

| ID | Target | with correction | without correction | all runs (with / without) | method | runs | note |
|---|---|---:|---:|---:|---|---:|---|
| X17 | blaVIM-2 (E. coli, beta-lactams) | 0.950 | **0.967** | 0.843 / 0.863 | wt | 124/126 | 62 units; 2 runs failed (G7_amp128_25C, DiMSum error model). Record `runs/20261215T134744` |
| X9 | PjDHFR (yeast, methotrexate) | **0.960** | 0.946 | 0.923 / 0.911 | fd | 18/18 | DiMSum error model off for this study. Record `runs/20261215T081640` |
| D20 | VHL (HAP1 SGE) | 0.890 | **0.899** | 0.772 / 0.784 | wt | 50/52 | 3 conditions, each vs its own published column; 2 runs failed (DiMSum). Record `runs/20261215T000754` |
| X25 | UBE2I (yeast complementation) | **0.896** | 0.835 | same | wt | 10/10 | UBE2I only; SUMO1 held back (no flank). Record `runs/20261215T000754` |
| D17 | BRCA1 (HAP1 SGE) | **0.883** | 0.875 | same | wt | 26/26 | Record `runs/20261215T000754` |
| D07 | GCK abundance (yeast) | **0.882** | 0.855 | same | wt | 28/28 | Record `runs/20261215T000754` |
| D09 | amiE (E. coli) | 0.71 / 0.91 / 0.68 | 0.94 / 0.95 / 0.89 | same | fd | 48/48 | per substrate ACT/IB/PRO; no pooled figure. Record `runs/20261214T002632` |
| X3 | MSH2 (HAP1, 6-TG) | **0.640** | 0.460 | same | fd | 42/42 | pooled over unstitched tiles; median per-tile rho 0.71 in both arms is the fairer figure. Record `runs/20261214T012956` |

## Runnable (prepared, not launched) and blocked

| ID | Target | status | runs | note |
|---|---|---|---:|---|
| X18 | PYL1 (yeast) | runnable | 0/154 | inputs, published scores and report config committed; not yet launched |
| X52 | MET kinase domain (Ba/F3) | runnable | 0/48 | prepared; accession corrected to PRJNA1136906 |
| X33_main | PALB2 main screens (mES) | runnable | 0/5 | prepared |
| X33 | PALB2 exon 10 (SGE) | runnable | 0/2 | prepared |
| X35 | FKS1/FKS2 (yeast, echinocandin) | runnable | 0/60 | prepared; 18 of 30 sheets have published scores to compare |
| D19 | BRCA2 DBD (HAP1 SGE) | runnable | 0/44 | prepared (MaveDB 00001225-a-1) |
| D16 | TP53 DBD (H1299) | runnable | 0/32 | prepared (MaveDB 00000059-a-1) |
| F06 | CARD11 (TMD8) | runnable | 0/14 | 14 of 18 sheets; regions 4.1/4.2 need ~100 nt of GRCh38 chr7 |
| X32 | APH(3')-II (E. coli) | blocked | - | pipeline refuses a library with no synonymous variant (fix belongs upstream); counts are fine |
| X39 | RAD51D (U2OS) | blocked | - | waits on the paper's Supplementary Data 3 |
| X47 | BRCA1 coding + non-coding (SGE) | blocked | - | sample roles unclear; HAP1 shows no selection in HDR reads; smoke run only |
| X22 | SLC22A1/OCT1 (HEK293T) | blocked | - | cytotoxicity timepoints unstated, reverse selection |
| D18 | BAP1 (HAP1 SGE) | excluded | - | single-end reads; Benni 23 Nov: out until the pipeline supports it |

## Incompatible or parts missing

| ID | Target | group | reason |
|---|---|---|---|
| F01 | GPR161 | 2a | needs FACS sorted-bin support (pipeline v2) |
| F02 | KCNJ2 / Kir2.1 | 2a | needs FACS sorted-bin support (pipeline v2) |
| X42 | MUTYH | 2a | needs FACS sorted-bin support (pipeline v2) |
| X53 | GPR68 / OGR1 | 2a | needs FACS sorted-bin support (pipeline v2) |
| X4 | KRAS 4B | 2b | designed multi-mutant library (deferred) |
| N02 | KRAS 4B (same reads as X4) | 2b | designed multi-mutant library (deferred) |
| D02 | GRB2-SH3 + PSD95-PDZ3 | 2b | designed multi-mutant library (deferred) |
| D03 | TARDBP / TDP-43 (PRD) | 2b | designed multi-mutant library (deferred) |
| X34 | GB1 | 2b | designed multi-mutant library (deferred) |
| D08 | GCK (activity) | 3 | the authors' tileseqMave parameter sheet (or an Addgene login for #14316) |
| D01 | aPCA domainome (pooled, many domains) | 3 | per-domain nucleotide ORFs (rebuildable) or the Lehner DiMSum config |
| D15 | TP53 (full ORF, ASMv1.0) | 3 | Addgene login (#158579 pMT_025 flanks) |
| D21 | RAD51C | 3 | the ENA accession the paper promised but never named |
| D22 | BRCA2 (mESC) | 3 | the amplicon reference / sequenced construct |
| F03 | FKRP + LARGE1 (SMuRF) | 3 | Addgene #205150 / #205151 flanks |
| F04 | ACE2 | 3 | Addgene #141185 (pCEP4-myc-ACE2) flanks |
| N01 | RBM20 | 3 | the whole RBM20 bundle: methods, oligo table, construct, FASTQs |
| N03 | RNU4-2 | 3 | a per-study step, not a file |
| X1 | RBM20 (ICS) | 3 | the RBM20 bundle (same as N01) |
| X5 | APP / Abeta42 | 3 | the 126 nt Abeta42 coding sequence as cloned |
| X7 | ccdB | 3 | the index key for SRR17982061 |
| X8 | FOS / JUN | 3 | a per-study step, not a file |
| X10 | C. albicans ERG11 | 3 | a per-study step, not a file |
| X14 | IAPP / amylin | 3 | the --fasta flanks around the settled 111 nt ORF |
| X15 | BARD1 | 3 | confirmation that the raw reads exist (no accession anywhere) |
| X19 | YAP1 | 3 | the reading frame of the 25-codon window |
| X21 | fabZ + lpxC + murA | 3 | Supplementary Data 1 and 2 (MOESM4/MOESM5) |
| X27 | MYH7 | 3 | a per-study step, not a file |
| X28 | PTEN | 3 | the sequenced construct for any quadrant |
| X36 | dfrB1 | 3 | two decisions: which paper is the record, and sign-off on the reconstructed reference |
| X38 | PTPN11 / SHP2 (full length) | 3 | tile nucleotide sequences, the oligo-pool variant list and per-tile primers |
| X40 | EGFR L858R kinase domain | 3 | the sequenced construct |
| X44 | CALM1 + CALM2 + CALM3 + TPK1 | 3 | pHYCDest flanks for CALM1 and TPK1, or sign-off on the transplant |
| X45 | NPC1 | 3 | a per-study step, not a file |
| X50 | FDX1 | 3 | Addgene login (#158579 pMT_025 flanks) - same one as D15 |
| X56 | RAD51D + XRCC2 | 3 | IGVF portal sign-in for IGVFDS8628CRZA and IGVFDS2228GRCP |
| X57 | anti-fluorescein scFv | 3 | a per-study step, not a file |
| D04 | MTHFR | 4 | scores on MaveDB only; "SRA" does not occur in the full text |
| D05 | HMBS | 4 | scores on MaveDB only (quoted availability statement) |
| D06 | CBS | 4 | raw COUNTS on MaveDB, not raw reads |
| D10 | SRC (CD scan) | 4 | CD scan read-out is barcodes |
| D11 | SRC | 4 | barcodes only |
| D24 | HRAS | 4 | no raw reads anywhere; 48 FASTQ pairs would be needed |
| F05 | CXCR4 + CCR5 | 4 | three overlapping ~800 bp fragments read at 2x250: the mates cannot reach each other |
| X2 | RBM20 CRISPR-KO screen | 4 | a genome-wide pooled CRISPR-KO screen, not a DMS |
| X6 | DDX3X | 4 | no paired-end reads for the selection experiment |
| X11 | CHEK2 | 4 | nothing deposited: "All relevant data are within the paper and its Supplementary" |
| X12 | LDLR | 4 | a 25-mer barcode is the only variant identifier in the reads |
| X13 | AIRE | 4 | scores on MaveDB and in Table S4 only (quoted) |
| X16 | CXCR4 + CCR5 (same as F05) | 4 | same study as F05: the mates cannot overlap |
| X23 | DIMPLE: VatD, TRPV1, OPRM1 | 4 | no selection experiment for the new arms - baseline plasmid libraries only |
| X24 | CRBN + VHL | 4 | 37 of 38 runs are single-end and file2 is required |
| X26 | EfrCD | 4 | reads not deposited - but this negative rests on a check that was never completed; one GEO lookup would settle it |
| X29 | HSP82 / Hsp90 | 4 | barcode-only read-out |
| X30 | yeast ubiquitin | 4 | barcoded |
| X31 | blaTEM-1 | 4 | 1.3 M 454 GS-FLX reads, not deposited |
| X37 | TEM-1 (collateral fitness) | 4 | sequencing counts and fitness values only (quoted) |
| X41 | HIS3 | 4 | no deposited sequencing data of any kind |
| X43 | STK11 / LKB1 | 4 | no deposited raw reads; the preprint has no availability statement at all |
| X46 | SOD1 | 4 | availability statement read: no reads |
| X48 | Tsuboyama mega-scale stability | 4 | no raw reads deposited (the reads that exist are paired-end NovaSeq; the deposit is Zenodo/GitHub processed data only, with no SRA study record) — a whole assay family (cDNA-display proteolysis) stays out of reach |
| X49 | AtSWEET13 | 4 | no deposited reads |
| X51 | ASMv1.0 methods (TP53 arm) | 4 | as a dataset it duplicates D15 on the same reads; as PUBLISHED GROUND TRUTH it may be the best thing in the set - see RUN_ORDER |
| X54 | OPRM1 | 4 | no deposited reads |
| X55 | LMNA | 4 | no deposited reads; two months old, worth re-triaging at journal publication |

Groups and reasons come from the project dataset screen (`STUDY_GROUPS_SHARED.md`, 23 Nov 2026). Per-study reports with the plots are rendered from `analysis/study_report.Rmd`.
