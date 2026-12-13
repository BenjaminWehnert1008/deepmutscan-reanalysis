# X47 BRCA1 — PAM-patched references, reading frames and SNV codon libraries

Dace et al., BRCA1 SGE in HAP1 and HMEC. Companion repo:
`github.com/phoebedace/BRCA1_SGE_HAP1_HMEC` (cloned 23 Nov 2026).

## The headline: the authors' published FASTAs are the UNEDITED genome

`input_files/fasta/*.fa` holds 14 amplicon references. **They do not carry the PAM-blocking edits**,
but every read does — each SGE repair template installs 2–3 of them. Against the published FASTA every
read would therefore carry 2–3 extra mismatches, pushing every real single-codon variant into the
multi-codon class and collapsing the library annotation. This is the same trap recorded for X15 BARD1
and already handled for D19 BRCA2 (`_PPE_patched`).

The files here are the published FASTAs **with the edits applied**, one per region:
`X47_BRCA1_<amplicon>_PPEpatched.fa`. Use these, not the repo's.

The edits come from Supplementary Table 6 ("Oligonucleotides used in this study", sheet ST6 of
`data_for_plots/SUPPLEMENTARY_TABLES_1-8.xlsx`), which gives each SGE region's sequence with the edits
in lower case **and** their `c.` coordinates.

## One pipeline run per region. 11 are runnable; 3 are not.

`--fasta ./ref/X47_BRCA1_refs/X47_BRCA1_<amplicon>_PPEpatched.fa`

| region | amplicon | nt | `--reading_frame` | codons | BRCA1 residues | pipeline codon + N = residue |
|---|---|---|---|---|---|---|
| exon 3          | BRCA1x3    | 216 | `97-147`  | 17 | 28–44       | +27   |
| exon 5          | BRCA1x5    | 214 | `62-148`  | 29 | 72–100      | +71   |
| exon 6          | BRCA1x6a   | 243 | `93-206`  | 38 | 102–139     | +101  |
| exon 10 (5')    | BRCA1x10a  | 243 | `82-198`  | 39 | 225–263     | +224  |
| exon 10 (mid 1) | BRCA1x10h2 | 241 | `62-196`  | 45 | 367–411     | +366  |
| exon 10 (mid 2) | BRCA1x10h  | 215 | `40-171`  | 44 | 838–881     | +837  |
| exon 10 (3')    | BRCA1x10d  | 249 | `67-153`  | 29 | 1337–1365   | +1336 |
| exon 11         | BRCA1x11   | 237 | `65-151`  | 29 | 1367–1395   | +1366 |
| exon 12 (5')    | BRCA1x12a  | 248 | `95-247`  | 51 | 1396–1446   | +1395 |
| exon 12 (3')    | BRCA1x12b  | 248 | `2-166`   | 55 | 1398–1452   | +1397 |
| exon 17         | BRCA1x17   | 211 | `85-159`  | 25 | 1693–1717   | +1692 |
| ~~promoter~~    | ~~BRCA1u1~~  | ~~212~~ | — | — | — | **NOT RUNNABLE** |
| ~~5' UTR~~      | ~~BRCA1x1~~  | ~~215~~ | — | — | — | **NOT RUNNABLE** |
| ~~intron 11~~   | ~~BRCA1i11~~ | ~~249~~ | — | — | — | **NOT RUNNABLE** |

**The promoter, 5' UTR and deep-intronic regions have no coding block at all**, so there is no reading
frame for deepmutscan to score. Their edits are annotated in `c.-99`/`c.-87` and `c.4185+4083`
numbering, which has no anchor in a coding reference. Their published variants are out of scope — the
same structural limitation as D19 BRCA2's intronic SNVs and D20 VHL's promoter amplicon, and it should
be stated once in the manuscript rather than per study.

**exon 12 (5') and exon 12 (3') overlap** (residues 1398–1446) — two amplicons of the same exon. Their
translations are identical over all 49 shared residues. De-duplicate before joining (runbook §3.11).

## How the frames were derived, and the three independent checks

The amplicons are genomic, so only part of each is coding. Each ST6 region was located inside its
amplicon by exact-substring anchoring; the `c.` coordinates of its PAM edits then fix the mapping
`CDS position = cds0 + (amplicon index − offset)`, and where a region carries both a coding and an
intronic edit the two agree on that mapping independently. Exon boundaries were then refined to the
nearest `AG` acceptor and `GT` donor, and the frame snapped to whole codons.

1. **The authors' own wild-type amino acids.** Supplementary Table 1's `protPos`/`oAA` columns were
   compared with the translation of every frame: **378 residues checked, 0 mismatches.**
2. **The authors' own reference bases.** Supplementary Table 1's `cHGVS` column yields the reference
   base at 1,000 distinct CDS positions; compared against the amplicon sequence over each exonic
   block: **1,142 positions checked, 0 disagreements.**
3. **A different paper entirely.** `data_for_plots/Findlay_et_al_2018_data.csv` (Findlay et al. 2018,
   a separate BRCA1 SGE library) overlaps exons 3, 5 and 17: **215 reference bases and 71 amino acids
   agree, 0 disagreements.** Two sources with no common ancestry is the strongest check available.

Additionally, **all 25 PAM edits applied with their stated reference base matching the FASTA**,
including two (`c.4357+15C>A`, `c.5152+22C>G`) that fall outside ST6's quoted excerpt and whose
positions were computed purely from the `c.` mapping — which confirms the mapping holds across the
whole amplicon, not only at the anchors. **Every edit is synonymous**, as PAM-blocking edits should be:
the translation of each patched reference is identical to the unpatched one.

Adjacent regions abut cleanly with no overlap and no gap: exon 5 ends c.300 / exon 6 starts c.304;
exon 10 (3') ends c.4095 / exon 11 starts c.4099; exon 11 ends c.4185 / exon 12 (5') starts c.4186.

## Codon libraries — `codon_libraries/X47_BRCA1_<amplicon>_codons.csv`

SGE is SNV-level, so `--mutagenesis_type custom` with the matching per-region CSV. Built from the
**patched** reference: at each codon, the reference codon plus the 9 codons one nucleotide away, ten
per row (asserted at build time). Building them from the patched reference is what makes the allowed
set match what the reads actually carry at the edited positions.

## Error correction

`none`. SNV-only library, so `false_doubles` has nothing to fit (runbook §3.8), and the no-editing
negative control is not usable as a `wildtype` sample for the same reason as X15 BARD1: those reads
come from the unedited genome and lack the PAM edits, so against a patched reference they would be
2–3 mismatches each and would poison the error model. Run the negative control separately against the
**unpatched** repo FASTA as a background/QC run.
