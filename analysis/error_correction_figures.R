# =============================================================================
#  The four priority figures for the error-correction story, built only from the
#  run records in runs/ and the published tables in studies/<study>/published/.
#
#    Rscript analysis/error_correction_figures.R          (from the repository root)
#
#  Figures (PDF, house style from analysis/thesis_figures.R) go to results/figures/, the
#  numbers behind them to results/tables/.
#
#  1. fitness_correlation        pipeline vs published fitness, error correction on and off
#  2. fitness_error_correlation  does the pipeline's replicate SD track its disagreement
#                                with the published score?
#  3. error_correction_impact    codon-level fitness from raw vs corrected counts, same reads,
#                                1-nt (stops marked) vs 2-3-nt variants
#  4. error_spectrum             error rate by the 6 substitution classes and the 96
#                                trinucleotide channels
#
#  Which run is used: for every (samplesheet, arm), the newest record with
#  status: succeeded. Arms: fd = error_correction false_doubles, none = no correction.
# =============================================================================
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(readr); library(ggplot2) })
source("analysis/thesis_figures.R")

dir.create("results/tables", showWarnings = FALSE, recursive = TRUE)
ARM_LAB <- c(fd = "false_doubles correction", none = "no correction")
ARM_COL <- c(fd = PAL_CAT[1], none = PAL_CAT[2])

# ---- run index ---------------------------------------------------------------
yaml_field <- function(txt, key) {
  m <- regmatches(txt, regexpr(paste0("(?m)^", key, ': *"?[^"\n]*'), txt, perl = TRUE))
  if (length(m) == 0) return(NA_character_)
  sub(paste0("^", key, ': *"?'), "", m)
}
runs <- bind_rows(lapply(list.dirs("runs", recursive = FALSE), function(d) {
  y <- file.path(d, "run.yaml"); if (!file.exists(y)) return(NULL)
  t <- paste(readLines(y, warn = FALSE), collapse = "\n")
  tibble(dir = d, run_id = basename(d), status = yaml_field(t, "status"),
         study = yaml_field(t, "study"), sheet = sub("\\.csv$", "", yaml_field(t, "samplesheet")),
         arm = yaml_field(t, "arm"), ended = yaml_field(t, "job_ended"))
}))
# fd-dimsumnoerr differs from fd only in DiMSum's error model (X3 tile6, NOTES.md), which the
# default fitness estimator used here does not touch; it stands in for fd only where fd failed.
use <- runs %>% filter(status == "succeeded", arm %in% c("fd", "none", "fd-dimsumnoerr"),
                       study %in% c("D09_amiE", "X3_MSH2")) %>%
  mutate(primary = arm %in% c("fd", "none"), run_arm = arm, arm = sub("-dimsumnoerr$", "", arm)) %>%
  arrange(desc(primary), desc(ended)) %>% group_by(sheet, arm) %>% slice(1) %>% ungroup()
write_tsv(use %>% select(study, sheet, arm, run_arm, run_id), "results/tables/runs_used_error_correction_figures.tsv")
message(nrow(use), " runs used")

tbl <- function(dir, pattern) {
  f <- list.files(file.path(dir, "tables"), pattern = pattern, recursive = TRUE, full.names = TRUE)
  f
}

# ---- 1. fitness tables + X3 published join ----------------------------------------
fit <- bind_rows(lapply(seq_len(nrow(use)), function(i) {
  f <- tbl(use$dir[i], "^fitness_estimation\\.tsv\\.gz$"); if (!length(f)) return(NULL)
  read_tsv(f, show_col_types = FALSE, col_types = cols(.default = "c")) %>%
    transmute(wt_aa, pos = as.integer(pos), mut_aa, nt_ham = as.integer(nt_ham),
              fitness = as.numeric(`mean fitness`), fitness_sd = as.numeric(`fitness sd`)) %>%
    mutate(study = use$study[i], sheet = use$sheet[i], arm = use$arm[i])
}))

# X3 MSH2: MaveDB urn:mavedb:00000050-a-1 (CC0). Published LoF is not anchored across tiles;
# comparison/recipes.tsv row X3: map as -(LoF - neutral_mode_tile), per-tile Spearman primary.
aa3 <- c(Ala="A",Arg="R",Asn="N",Asp="D",Cys="C",Gln="Q",Glu="E",Gly="G",His="H",Ile="I",
         Leu="L",Lys="K",Met="M",Phe="F",Pro="P",Ser="S",Thr="T",Trp="W",Tyr="Y",Val="V",Ter="*")
frames  <- read_tsv("studies/X3_MSH2/ref/X3_MSH2_refs/X3_tile_frames.tsv", show_col_types = FALSE)
anchors <- read_tsv("comparison/MSH2_Jia2021_published_per_tile_anchors.tsv", show_col_types = FALSE)
pub <- read_csv("studies/X3_MSH2/published/mavedb_00000050-a-1_scores.csv", show_col_types = FALSE) %>%
  filter(!is.na(score)) %>%
  mutate(m = regmatches(hgvs_pro, regexec("^p\\.([A-Za-z]{3})(\\d+)([A-Za-z]{3})$", hgvs_pro)),
         wt_aa = aa3[sapply(m, `[`, 2)], residue = as.integer(sapply(m, `[`, 3)),
         mut_aa = aa3[sapply(m, `[`, 4)]) %>%
  filter(!is.na(residue)) %>% select(residue, wt_aa_pub = wt_aa, mut_aa, lof = score)

x3 <- fit %>% filter(study == "X3_MSH2", !is.na(fitness)) %>%
  mutate(tile = as.integer(sub(".*_tile(\\d+)_.*", "\\1", sheet))) %>%
  left_join(frames %>% select(tile, codon_offset_to_paper_residue), by = "tile") %>%
  mutate(residue = pos + codon_offset_to_paper_residue) %>%
  inner_join(pub, by = c("residue", "mut_aa")) %>%
  left_join(anchors %>% select(tile, neutral_mode), by = "tile") %>%
  mutate(published = -(lof - neutral_mode))
stopifnot(all(x3$wt_aa == x3$wt_aa_pub))   # the join landed on the right residues
write_tsv(x3 %>% select(tile, residue, wt_aa, mut_aa, arm, fitness, fitness_sd, lof, published),
          "results/tables/X3_MSH2_joined_published.tsv")

rho <- function(a, b) suppressWarnings(cor(a, b, method = "spearman", use = "complete.obs"))
boot_ci <- function(a, b, R = 1000) {
  set.seed(1); n <- length(a)
  r <- replicate(R, { i <- sample.int(n, n, TRUE); rho(a[i], b[i]) })
  quantile(r, c(0.025, 0.975), na.rm = TRUE)
}
per_tile <- x3 %>% group_by(arm, tile) %>%
  summarise(n = n(), rho = rho(fitness, published), .groups = "drop")
pooled <- x3 %>% group_by(arm) %>%
  summarise(n = n(), rho = rho(fitness, published),
            lo = boot_ci(fitness, published)[1], hi = boot_ci(fitness, published)[2],
            median_tile_rho = median(per_tile$rho[per_tile$arm == first(arm)]), .groups = "drop")
write_tsv(per_tile, "results/tables/X3_MSH2_spearman_per_tile.tsv")
write_tsv(pooled,   "results/tables/X3_MSH2_spearman_pooled.tsv")

lab1 <- pooled %>% mutate(label = sprintf("Spearman %.2f [%.2f, %.2f]\nmedian per tile %.2f\nn = %d",
                                          rho, lo, hi, median_tile_rho, n))
p1a <- ggplot(x3, aes(published, fitness)) +
  geom_point(size = 0.35, alpha = 0.25, colour = INK$secondary, stroke = 0) +
  geom_smooth(method = "loess", se = FALSE, linewidth = 0.5, colour = PAL_CAT[1], formula = y ~ x) +
  geom_text(data = lab1, aes(x = -Inf, y = Inf, label = label), hjust = -0.05, vjust = 1.1,
            size = 2.4, colour = INK$primary, lineheight = 0.95) +
  facet_wrap(~arm, labeller = as_labeller(ARM_LAB)) +
  labs(x = "Published score, -(LoF - tile neutral mode)", y = "deepmutscan fitness (rescaled mean)") +
  theme_thesis()
p1b <- ggplot(per_tile %>% select(arm, tile, rho) %>% pivot_wider(names_from = arm, values_from = rho)) +
  geom_segment(aes(x = factor(tile), xend = factor(tile), y = none, yend = fd), colour = INK$rule, linewidth = 0.5) +
  geom_point(data = per_tile, aes(factor(tile), rho, fill = arm), shape = 21, size = 1.8,
             colour = INK$surface, stroke = 0.3) +
  scale_fill_manual(values = ARM_COL, labels = ARM_LAB, name = NULL) +
  geom_hline(yintercept = 0, colour = INK$muted, linewidth = 0.3) +
  labs(x = "MSH2 tile", y = "Spearman vs published") + theme_thesis() + theme(legend.position = "top")
save_pdf(p1a, "results/figures/fig1a_fitness_correlation_X3_MSH2", width = 16, height = 8)
save_pdf(p1b, "results/figures/fig1b_fitness_correlation_per_tile_X3_MSH2", width = 16, height = 7)

# ---- 1c. D09 amiE vs published (Figshare 10.6084/m9.figshare.3505901.v2) -------------
# No licence is stated for these files, so they are fetch-only (studies/D09_amiE/published/
# fetch.sh) and the joined table is written outside git (comparison/private/). Recipe row D09:
# Spearman on normalized_fitness (zeta), per substrate; zeta is curved, so no Pearson on it.
# Tile offsets from the reading frames in scripts/make_params.py: codons 1-85, 86-170, 171-255,
# 256-341. Our per-replicate sheets are averaged per variant before comparing.
d09_files <- c(ACT = "Acetamide", IB = "Isobutyramide", PRO = "Propionamide")
d09_paths <- file.path("studies/D09_amiE/published", paste0("amiESelectionFitnessData_", d09_files, ".txt"))
if (all(file.exists(d09_paths))) {
  read_cr <- function(f) {
    txt <- gsub("\r\n?", "\n", readChar(f, file.size(f), useBytes = TRUE))
    read_tsv(I(txt), na = c("NS", "None"), show_col_types = FALSE)
  }
  pub09 <- bind_rows(lapply(names(d09_files), function(k)
    read_cr(d09_paths[match(k, names(d09_files))]) %>% mutate(substrate = k)))
  wt09 <- pub09 %>% filter(normalized_fitness == 0, is.na(unsel_reads)) %>% distinct(location, wt = mutation)
  d09 <- fit %>% filter(study == "D09_amiE", !is.na(fitness), mut_aa != "") %>%
    mutate(substrate = sub("^D09_amiE_([A-Z]+)_tile.*", "\\1", sheet),
           tile = as.integer(sub(".*_tile(\\d)_.*", "\\1", sheet)),
           location = pos + c(0L, 85L, 170L, 255L)[tile]) %>%
    group_by(arm, substrate, location, wt_aa, mut_aa) %>% summarise(fitness = mean(fitness), .groups = "drop") %>%
    left_join(wt09, by = "location")
  stopifnot(mean(d09$wt_aa == d09$wt, na.rm = TRUE) > 0.99)   # the join landed on the right residues
  d09 <- d09 %>% inner_join(pub09 %>% select(substrate, location, mut_aa = mutation, published = normalized_fitness),
                            by = c("substrate", "location", "mut_aa")) %>% filter(!is.na(published))
  dir.create("comparison/private", showWarnings = FALSE)
  write_tsv(d09, "comparison/private/D09_amiE_joined_published.tsv")
  st09 <- d09 %>% group_by(arm, substrate) %>%
    summarise(n = n(), rho = rho(fitness, published), lo = boot_ci(fitness, published)[1],
              hi = boot_ci(fitness, published)[2], .groups = "drop") %>%
    mutate(substrate = d09_files[substrate])
  write_tsv(st09, "results/tables/D09_amiE_spearman_per_substrate.tsv")
  lab09 <- st09 %>% mutate(label = sprintf("Spearman %.2f [%.2f, %.2f]\nn = %d", rho, lo, hi, n))
  p1c <- ggplot(d09 %>% mutate(substrate = d09_files[substrate]), aes(published, fitness)) +
    geom_point(size = 0.4, alpha = 0.3, colour = INK$secondary, stroke = 0) +
    geom_smooth(method = "loess", se = FALSE, linewidth = 0.5, colour = PAL_CAT[1], formula = y ~ x) +
    geom_text(data = lab09, aes(x = -Inf, y = Inf, label = label), hjust = -0.05, vjust = 1.1, size = 2.3) +
    facet_grid(arm ~ substrate, labeller = labeller(arm = ARM_LAB)) +
    labs(x = "Published normalised fitness (zeta)", y = "deepmutscan fitness (rescaled, mean of 2 sheets)") +
    theme_thesis()
  save_pdf(p1c, "results/figures/fig1c_fitness_correlation_D09_amiE", width = 17, height = 11)
} else message("D09 published files not present: run studies/D09_amiE/published/fetch.sh for figure 1c")

# ---- 2. fitness error correlation ------------------------------------------------
# Reading of "fitness error correlation": per variant, does the pipeline's own error
# (SD across the 3 replicates) correlate with how far it lands from the published score?
# Distance = |residual| from a per-tile loess of pipeline on published (scales differ).
x3r <- x3 %>% filter(!is.na(fitness_sd)) %>% group_by(arm, tile) %>%
  mutate(resid = abs(fitness - predict(loess(fitness ~ published, span = 0.75), published))) %>%
  ungroup() %>% filter(!is.na(resid))
lab2 <- x3r %>% group_by(arm) %>%
  summarise(label = sprintf("Spearman %.2f\nn = %d", rho(fitness_sd, resid), n()), .groups = "drop")
write_tsv(x3r %>% group_by(arm) %>% summarise(n = n(), rho_sd_vs_absresid = rho(fitness_sd, resid)),
          "results/tables/X3_MSH2_fitness_error_correlation.tsv")
p2 <- ggplot(x3r, aes(fitness_sd, resid)) +
  geom_point(size = 0.35, alpha = 0.25, colour = INK$secondary, stroke = 0) +
  geom_smooth(method = "loess", se = FALSE, linewidth = 0.5, colour = PAL_CAT[1], formula = y ~ x) +
  geom_text(data = lab2, aes(x = Inf, y = Inf, label = label), hjust = 1.05, vjust = 1.1, size = 2.4) +
  scale_x_log10() + scale_y_log10() +
  facet_wrap(~arm, labeller = as_labeller(ARM_LAB)) +
  labs(x = "Fitness SD across 3 replicates (log)", y = "|deviation from published trend| (log)") +
  theme_thesis()
save_pdf(p2, "results/figures/fig2_fitness_error_correlation_X3_MSH2", width = 16, height = 8)

# ---- 3. impact of error correction, codon level, same reads -----------------------
# Per sheet and replicate: f = counts / coverage in input and output; codon enrichment =
# log2(f_out / f_in), NOT re-centred, so the 2-3-nt codons (which the false-doubles correction
# does not touch) are an internal control that must sit on the diagonal. Raw = counts_raw,
# corrected = counts_corrected, both from the fd run, so the reads are identical and only the
# correction differs. Pseudocount 0.5; raw input count >= 10 (the run's min_counts).
# Variant class from the first letter of aa_mut: S synonymous, M missense, N nonsense.
fd <- use %>% filter(arm == "fd")
cod <- bind_rows(lapply(seq_len(nrow(fd)), function(i) {
  fs <- tbl(fd$dir[i], "^variantCounts_filtered_by_library_error_corrected\\.csv\\.gz$")
  bind_rows(lapply(fs, function(f) {
    lib <- basename(dirname(f))
    m <- regmatches(lib, regexec("_(input|output)_(\\d+)_pe$", lib))[[1]]
    read_csv(f, show_col_types = FALSE) %>%
      transmute(codon_mut, aa_mut, nt = varying_bases, cov, raw = counts_raw, corr = counts_corrected) %>%
      mutate(type = m[2], rep = m[3])
  })) %>% mutate(study = fd$study[i], sheet = fd$sheet[i])
}))
cod_w <- cod %>%
  pivot_wider(id_cols = c(study, sheet, rep, codon_mut, aa_mut, nt),
              names_from = type, values_from = c(raw, corr, cov)) %>%
  filter(!is.na(raw_input), raw_input >= 10, !is.na(cov_output)) %>%
  mutate(across(c(raw_output, corr_output), ~ replace_na(.x, 0)),
         class = c(S = "synonymous", M = "missense", N = "stop")[substr(aa_mut, 1, 1)],
         fit_raw  = log2(((raw_output  + 0.5) / cov_output) / ((raw_input  + 0.5) / cov_input)),
         fit_corr = log2(((corr_output + 0.5) / cov_output) / ((corr_input + 0.5) / cov_input))) %>%
  mutate(nt_class = ifelse(nt == 1, "1 nt", "2-3 nt"),
         stop = ifelse(class == "stop", "stop", "other"))
shift <- cod_w %>% group_by(study, nt_class, stop) %>%
  summarise(n = n(), median_shift = median(fit_corr - fit_raw),
            frac_changed = mean(abs(fit_corr - fit_raw) > 0.1), .groups = "drop")
write_tsv(shift, "results/tables/error_correction_impact_codon_level.tsv")
CAT_LEV <- c("2-3 nt", "1 nt, sense", "1 nt, stop")
cod_w <- cod_w %>% mutate(cat = factor(case_when(nt_class == "2-3 nt" ~ "2-3 nt",
                                                 stop == "stop" ~ "1 nt, stop", TRUE ~ "1 nt, sense"), CAT_LEV),
                          zero_corr = corr_input == 0 | corr_output == 0)
write_tsv(cod_w %>% group_by(study, cat) %>% summarise(n = n(), corrected_to_zero = mean(zero_corr), .groups = "drop"),
          "results/tables/error_correction_zero_counts.tsv")
CAT_COL <- setNames(PAL_3[c(1, 3, 2)], CAT_LEV)   # PAL_3 is all-pairs safe for three series
p3 <- ggplot(cod_w %>% arrange(cat), aes(fit_raw, fit_corr, colour = cat)) +
  geom_abline(slope = 1, intercept = 0, colour = INK$rule, linewidth = 0.4) +
  geom_point(aes(size = cat), alpha = 0.5, stroke = 0) +
  scale_colour_manual(values = CAT_COL, name = "Codon change") +
  scale_size_manual(values = c(`2-3 nt` = 0.35, `1 nt, sense` = 0.35, `1 nt, stop` = 0.9), guide = "none") +
  facet_wrap(~study) + coord_equal() +
  labs(x = "Codon enrichment from raw counts, log2(output / input frequency)",
       y = "From corrected counts") +
  theme_thesis() + theme(legend.position = "top") +
  guides(colour = guide_legend(override.aes = list(size = 2, alpha = 1)))
save_pdf(p3, "results/figures/fig3_error_correction_impact", width = 17, height = 9.5)

# ---- 4. error spectrum ------------------------------------------------------------
# (a) per pool (= samplesheet), mean estimated error rate e per substitution class, from
#     fdm_rates.csv; (b) the 96-channel false-double spectrum (fdm_observed) from
#     error_spectra.csv, mean over a study's pools. Classes in COSMIC order; colour = class
#     (six hues from PAL_CAT slots 1-6, adjacent-pair validated, a deliberate step past three).
CLASSES <- c("C>A", "C>G", "C>T", "T>A", "T>C", "T>G")
rates <- bind_rows(lapply(seq_len(nrow(fd)), function(i) {
  f <- tbl(fd$dir[i], "^fdm_rates\\.csv\\.gz$"); if (!length(f)) return(NULL)
  read_csv(f[1], show_col_types = FALSE) %>% mutate(study = fd$study[i], sheet = fd$sheet[i])
}))
cls <- rates %>% filter(type %in% CLASSES) %>% group_by(study, sheet, type) %>%
  summarise(rate = mean(e, na.rm = TRUE), .groups = "drop")
write_tsv(cls, "results/tables/error_rate_by_class.tsv")
p4a <- ggplot(cls, aes(type, rate, colour = type)) +
  geom_point(size = 0.9, alpha = 0.7, position = position_jitter(width = 0.15, seed = 1)) +
  stat_summary(fun = median, fun.min = median, fun.max = median, geom = "crossbar",
               width = 0.55, linewidth = 0.35, colour = INK$primary) +
  scale_colour_manual(values = setNames(PAL_CAT[1:6], CLASSES), guide = "none") +
  scale_y_log10(labels = scales::label_log()) + facet_wrap(~study) +
  labs(x = NULL, y = "Error rate per base") + theme_thesis()
save_pdf(p4a, "results/figures/fig4a_error_rate_by_class", width = 16, height = 7)

spec <- bind_rows(lapply(seq_len(nrow(fd)), function(i) {
  f <- tbl(fd$dir[i], "^error_spectra\\.csv\\.gz$"); if (!length(f)) return(NULL)
  read_csv(f[1], show_col_types = FALSE) %>% select(channel, fdm_observed) %>%
    mutate(study = fd$study[i], sheet = fd$sheet[i])
}))
spec96 <- spec %>% group_by(study, channel) %>% summarise(value = mean(fdm_observed), .groups = "drop") %>%
  mutate(type = sub("^.\\[(.>.)\\].$", "\\1", channel),
         context = sub("^(.)\\[.>.\\](.)$", "\\1-\\2", channel)) %>%
  arrange(factor(type, CLASSES), context) %>% mutate(channel = factor(channel, unique(channel)))
write_tsv(spec96, "results/tables/error_spectrum_96.tsv")
p4b <- ggplot(spec96, aes(channel, value, fill = type)) + geom_col(width = 0.8) +
  scale_fill_manual(values = setNames(PAL_CAT[1:6], CLASSES), name = NULL) +
  facet_grid(study ~ type, scales = "free_x", space = "free_x") +
  scale_x_discrete(labels = function(x) sub("^(.)\\[.>.\\](.)$", "\\1\u00b7\\2", x)) +
  labs(x = "Trinucleotide context (5'\u00b73')", y = "False-double spectrum (share)") +
  theme_thesis() + theme(axis.text.x = element_text(angle = 90, vjust = 0.5, size = 4.2),
                         legend.position = "none")
save_pdf(p4b, "results/figures/fig4b_error_spectrum_96", width = 24, height = 10)
message("done")
