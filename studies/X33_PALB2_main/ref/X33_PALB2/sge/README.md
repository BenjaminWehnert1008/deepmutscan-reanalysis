# X33 PALB2 — the exon-10 SGE reference, rebuilt from the mutagenesis primers

The SGE arm of X33 (BioProject **PRJNA1073543** = GEO **GSE255117**, 6 runs SRR27881815–SRR27881820,
2×151 MiSeq) had one recorded blocker: *"Amplicon / insert length: NOT STATED — neither the paper nor
the SRA metadata gives it"*, and no reference sequence. The region is now reconstructed, from the
primer table alone, and validated against a completely independent source.

## What was done

Supplementary Data 6 (`41467_2025_67252_MOESM8_ESM.xlsx`) lists 48 forward and 48 reverse
site-saturation-mutagenesis primers. Each pair sits one codon further along than the last, so the
forward primers overlap-assemble into a contig and the reverse primers, reverse-complemented,
assemble into another that overlaps it. Joining them gives **194 nt** of contiguous genomic sequence
in sense orientation.

Checks, all passed:

1. **Every one of the 96 primers is present in the joined contig** (forward as written, reverse as
   reverse-complement) — no primer is left over and none had to be forced.
2. **Translation.** In frame, the contig translates to the residues the main screens' own tables name
   at **p.1000 through p.1036 — 37 of 37 residues agree**, including p.G1000, which is where the paper
   says the SGE window starts ("SNVs in exon 10 encoding p.G1000 to p.I1037").
3. **Against the independent cDNA reference-base table.** Of the 111 coding positions, 95 have a
   reference base in `../X33_PALB2_known_refbases.tsv` — which comes from gnomAD, ClinVar and SpliceAI
   tables, nothing to do with these primers. **94 of 95 match. The single difference is c.3030, and it
   is the engineered edit**: the table says `G`, the primers say `a`, and the authors' own lowercase
   convention flags it.

That last check is what makes this trustworthy: two sources with no common ancestry agree everywhere
except at the one position where they are *supposed* to disagree.

## Structure of the 194 nt

| 1-based | what |
|---|---|
| 1–40 | intron 9, ending `…ttacAG` — the canonical 3′ splice acceptor |
| 41–153 | **exon 10**, 113 nt: the last base of codon p.999, then p.1000–p.1036 complete, then the first base of p.1037 |
| 154–194 | intron 10 |
| **74** | **the PAM/protospacer protection edit**: c.3030 G→A, codon p.1010 GAG→GA**A**, **synonymous** |
| **168** | **the HDR intronic marker mutation**, 15 nt into intron 10 |

Both engineered edits were located by the case convention in the primer table (a case-flipped base
inside a run of the opposite case) and then confirmed independently — the exonic one by the
reference-base table above, the intronic one by the `E10 intronic mu F/R` primer pair, which exists
precisely to install it.

Two files are written. **Use the as-built one.**

* `X33_PALB2_exon10_SGE_asbuilt.fa` — carries the PAM-protection edit, i.e. what the edited alleles
  actually are. Every HDR-edited read carries it, so a wild-type reference would score it as a real
  variant in every read and push every single-codon variant into the two-codon class. This is the same
  failure the CARD11 work documents for SGE donors generally.
* `X33_PALB2_exon10_SGE_wildtype.fa` — the same 194 nt with c.3030 reverted. Keep it only to measure
  the editing rate, never as the run reference.

`--reading_frame 42-152` on either file gives codons p.1000–p.1036. Note that **p.1037 is split across
the exon boundary** — only its first base is in exon 10 — so SNVs at p.1037 that the paper scores are
partly outside any single-exon reference. Expect to recover p.1000–p.1036 cleanly and p.1037 only at
its first base.

## What this says about the amplicon, which was the original blocker

The locus-specific 3′ part of the sequencing-adaptor primer **`E10_PU1L` (`TTTAGTGCAAAGTACTGAC`)
anneals at position 1 of this contig**, so the sequenced insert starts here. Its partner `E10_PU1R`
(locus part `ggtatatcctcatactacag`) is *not* inside the 194 nt, so the insert extends past position
194 by an unknown amount, as do the `E10 gDNA amp_F/R` primers used for the first PCR.

Consequences for a run:

* **Read 1 alone covers positions 1–151**, i.e. p.1000 to p.1035, because the custom sequencing primer
  `PU1_SEQ_F_R1` sits on the adaptor immediately 5′ of position 1. The scored window is therefore
  readable even if the mates do not merge.
* **Whether the mates merge is still open** and is the one thing to check first. At 2×151 they overlap
  only if the insert is under ~292 nt. Settle it by merging a few thousand pairs from SRR27881816 and
  reading the merged-length histogram — one minute of work, and it uses read data only, so it is
  legitimate before unblinding. Record the result in `provenance.yaml`.
* A 194 nt reference is shorter than the insert, so reads will overhang at the 3′ end and soft-clip in
  BWA-MEM. That is fine — it is the same situation as X42 MUTYH tile 10 — but it means coverage will
  fall off the end of the reference rather than the reference running out of reads.

## Library parameters this settles

The SGE library is **all SNVs across the window**, not a degenerate-codon library, so
`--mutagenesis_type custom` with a per-position codon set of "WT codon plus every codon reachable by
one base change" is the faithful declaration, and `--error_correction none` follows for the same
reason as X42: an SNV-only library has no genuine two-codon alleles for the `false_doubles` estimator
to fit. The paper reports 68 synonymous and 9 nonsense variants among 276 scored SNVs, so both
`--fitness` anchors exist. **Remember the protection edit is itself synonymous**: with the as-built
reference it is invisible, which is correct, but it means the true synonymous count in the reads is
one higher than the paper's.

Sources: `../supp_main/41467_2025_67252_MOESM8_ESM.xlsx` (Supplementary Data 6, primers) and
`../X33_PALB2_known_refbases.tsv`. No function scores were used.
