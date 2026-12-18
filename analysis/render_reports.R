# Render one HTML report per study from the run records in runs/ and the mapped published scores.
#   Rscript analysis/render_reports.R D17_BRCA1 [D07_GCK ...]      (from the repository root)
# Output: results/reports/<study>.html, plus results/tables/<study>/ and results/figures/studies/<study>/.
args <- commandArgs(trailingOnly = TRUE)
dir.create("results/reports", showWarnings = FALSE)
source("analysis/report_config.R")
for (s in args) {
  rmarkdown::render("analysis/study_report.Rmd", params = list(study = s), output_file = paste0(s, ".html"),
                    output_dir = "results/reports", knit_root_dir = getwd(), intermediates_dir = tempdir(), envir = new.env(), quiet = TRUE,
                    output_options = list(pandoc_args = c("--metadata", paste0("title=", STUDIES[[s]]$title))))
  message("results/reports/", s, ".html")
}
