# F06 CARD11 — as-edited per-region references, built from Table S7

Source: `../F06-TableS7_gRNAs_repairTemplates_primers_mmc8.xlsx` (already on disk; also split into
`../F06-TableS7_sheets/`). That table had never been mined — the study's `--fasta` and its insert
size were both still open before this pass.

## Files
`F06_CARD11_region{3_1,3_2,3_3,3_4,3_5,5_1,5_2}.fa` — one as-edited reference per SGE region, in
mRNA sense (CARD11 is on the chr7 minus strand, so each FASTA is the reverse complement of the
genomic interval named in its header). `F06_CARD11_params.tsv` and `F06_params.json` carry the
per-region parameters.

## How they were built
The `SGE ssODN` sheet holds all 159 donor oligos as HA_Left / Editing Region / HA_Right with a
genomic coordinate range per oligo. For each of the 9 guides the wild-type editing region was
recovered as the consensus over the non-degenerate positions of that guide's oligos (159 oligos,
zero position conflicts), giving a donor whose length equals its stated genomic span to the
nucleotide in all 9 cases. Overlap-assembling the donors onto chr7 then gives contiguous, gap-free
reference for each target exon: 376 nt for exon 3 (chr7:2,947,501–2,947,876), 275 nt for exon 4
(chr7:2,945,749–2,946,023), 227 nt for exon 5 (chr7:2,944,389–2,944,615).

Orientation was not assumed: both orientations of every donor were scored against its neighbours'
overlap, and the assignment came out unambiguous — donors labelled `non-target` need reverse
complementing to sit on the plus strand, donors labelled `target` do not.

## The PAM-protection edits, and why the reference must carry them
Every HDR donor also carries 2–3 synonymous substitutions at and near its PAM site, and they differ
per region. Using one genomic reference for a whole exon would make every read in 4 of the 5 exon-3
libraries carry 2–3 spurious synonymous variants, pushing real single-codon variants into the
multi-codon class and corrupting both the library annotation and the `false_doubles` estimator.

The positions where overlapping donors disagree are exactly those edits, and every one sits inside
or within 3 nt of its own guide — an independent check that the assembly is right:

| donor | PAM-protection edits (GRCh38 chr7) |
|---|---|
| 3.1 | 2,947,780 C>T; 2,947,783 T>G |
| 3.2 | 2,947,738 C>T; 2,947,741 T>C |
| 3.3 | 2,947,690 G>A; 2,947,693 G>A |
| 3.4 | 2,947,654 A>T; 2,947,657 C>G; 2,947,660 G>A |
| 3.5 | 2,947,588 C>T; 2,947,591 G>C |
| 5.1 | 2,944,521 T>C (second edit lies outside any donor overlap) |
| 5.2 | 2,944,461 C>T; 2,944,464 G>A |

4.1 and 4.2 show none because their mutual overlap is clean, so both of their edit pairs sit in
single-donor territory. Those three missing edits need GRCh38.

## The insert size, which was the study's stated run-stopper
Table S7 lists "Outside Primers" (the 700–980 bp first round) and a separate set of Nextera-tailed
"Internal Primers". All six distinct internal gDNA pairs land inside the reconstructed window and
none of the outside primers do, so the second PCR is **nested**, not an adaptor-tailing PCR:

| amplicon | regions | GRCh38 | insert | at 2×150 |
|---|---|---|---|---|
| A | 3.1, 3.2 | chr7:2,947,698–2,947,819 | 122 bp | merges, ~178 bp overlap |
| B | 3.3, 3.4 | chr7:2,947,599–2,947,755 | 157 bp | merges, ~143 bp overlap |
| C | 3.5 | chr7:2,947,514–2,947,702 | 189 bp | merges, ~111 bp overlap |
| E | 5.1, 5.2 | chr7:2,944,420–2,944,565 | 146 bp | merges, ~154 bp overlap |

Regions sharing an amplicon were edited in separate transfections, so each library still needs its
own reference — the interval is shared, the PAM edits are not.

## Reading frames, and how they were checked
| region | `--reading_frame` | aa in frame | targeted codons |
|---|---|---|---|
| 3.1 | 32-121 | 3–32 | 3–10 |
| 3.2 | 32-121 | 3–32 | 10–27 |
| 3.3 | 1-156 | 14–65 | 27–40 |
| 3.4 | 1-156 | 14–65 | 40–57 |
| 3.5 | 2-127 | 32–73 | 57–73 |
| 5.1 | 31-144 | 121–158 | 121–135 |
| 5.2 | 31-144 | 121–158 | 135–146 |

Each frame was verified by translating its reference and comparing against CARD11 residues
assembled independently from the overlapping donors (aa 3–74 from amplicons A, B and C; aa 121–158
from amplicon E, where region 5.1's and 5.2's translations agree residue for residue). All seven
PASS. No external protein sequence was needed and none was used.

## What is still open
- **Regions 4.1 and 4.2** (codons 75–119, 45 codons). Their internal reverse primers fall outside the
  donor-derived 275 nt window, so the amplicon cannot be closed here. ~100 nt of GRCh38 chr7 either
  side of chr7:2,945,749–2,946,023 fixes it; one `samtools faidx` on the cluster.
- **Codons 74 and 120 are unscorable by construction**, and the authors say so: the oligo table labels
  slots "74/intron" and "120/intron". Confirmed independently — amplicon C translates codon 74 as G
  from exon-3 bases alone, because its first two bases are GG and the third is intronic. 142 of 144
  targeted codons are scorable.
- **A region-count discrepancy to settle before downloading.** The oligo table has nine editing
  regions (3.1–3.5, 4.1, 4.2, 5.1, 5.2) but the SRA sample titles carry only eight region codes plus
  an a/b split: 31a, 31b, 32, 33, 34, 41, 42, 51, 52. There is no "35". Either 31a/31b are two
  attempts at region 3.1 and region 3.5 (codons 57–73) was never deposited, or the labelling differs
  from the oligo IDs. Check the GSE152129 sample table. The gRNAs sheet also lists a guide 4.3 with
  no SGE oligos at all.
- **Two errors in Table S7 itself.** The cDNA internal-primer rows for 3.4 and 3.5 give the same
  sequence in the forward and the reverse column, and 3.5's gDNA reverse primer overlaps the 3.4/3.5
  cDNA forward primer. Do not use the cDNA primer rows without an in-silico PCR check; this affects
  only the optional RNA-abundance arm.
