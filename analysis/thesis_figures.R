# =============================================================================
#  Shared furniture for thesis figures. source() this; do not copy pieces of it
#  into individual scripts, or the figures drift apart.
# =============================================================================

suppressPackageStartupMessages({
  library(ggplot2); library(dplyr); library(scales)
})

# --- non-ASCII, always as escapes so the file parses under any locale --------
MU <- "\u00b5"; TIMES <- "\u00d7"; DASH <- "\u2013"; PLUSMIN <- "\u00b1"

INK <- list(primary = "#0b0b0b", secondary = "#52514e", muted = "#8a8984",
            rule = "#d8d7d2", surface = "#ffffff")

# --- palettes ---------------------------------------------------------------
# Categorical hues in fixed slot order. Assign by slot, never cycle, never
# generate a ramp. Clears the adjacent-pair colour-vision gate across all eight.
PAL_CAT <- c("#2a78d6",  # 1 blue
             "#eb6834",  # 2 orange
             "#1baf7a",  # 3 aqua
             "#eda100",  # 4 yellow
             "#e87ba4",  # 5 magenta
             "#008300",  # 6 green
             "#4a3aa7",  # 7 violet
             "#e34948")  # 8 red

# The first three clear the strict ALL-PAIRS gate on white (worst CVD dE 9.2,
# normal-vision dE 24.0). Safe for any three-series panel without further work.
PAL_3 <- PAL_CAT[1:3]

# Sequential single hue, light to dark, for continuous magnitude.
PAL_SEQ <- c("#cde2fb", "#9ec5f4", "#6da7ec", "#3987e5", "#256abf", "#184f95", "#0d366b")

# Shapes carrying a separate fill and outline, so marks can take a surface ring.
PCH_FILLED <- c(21, 24, 22, 23, 25)

# --- theme ------------------------------------------------------------------
# Bare by default: no title, subtitle or caption. Panel strips and the legend
# carry identification; the caption belongs in the thesis text.
theme_thesis <- function(base_size = 9) {
  theme_minimal(base_size = base_size) +
    theme(
      text = element_text(colour = INK$primary),
      plot.title    = element_text(face = "bold", size = base_size + 2.5, hjust = 0,
                                   margin = margin(b = 2)),
      plot.subtitle = element_text(colour = INK$secondary, size = base_size - 0.5,
                                   hjust = 0, margin = margin(b = 8), lineheight = 1.25),
      plot.caption  = element_text(colour = INK$muted, size = base_size - 1.6, hjust = 0,
                                   margin = margin(t = 10), lineheight = 1.35),
      plot.title.position = "plot", plot.caption.position = "plot",
      axis.title = element_text(colour = INK$secondary, size = base_size - 0.5),
      axis.text  = element_text(colour = INK$secondary, size = base_size - 1),
      axis.line.x  = element_line(colour = INK$rule, linewidth = 0.3),
      axis.ticks.x = element_line(colour = INK$rule, linewidth = 0.3),
      axis.ticks.length = unit(2, "pt"),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = INK$rule, linewidth = 0.25),
      panel.spacing = unit(11, "pt"),
      strip.text = element_text(face = "bold", size = base_size, hjust = 0,
                                colour = INK$primary, margin = margin(b = 3)),
      legend.position = "top", legend.justification = "left",
      legend.title = element_blank(), legend.key.height = unit(10, "pt"),
      legend.margin = margin(t = 0, b = 2), legend.box.spacing = unit(2, "pt"),
      plot.background = element_rect(fill = INK$surface, colour = NA),
      plot.margin = margin(8, 12, 6, 10))
}

# --- text -------------------------------------------------------------------
# Wrap a long string to the figure width at save time. Multipliers are
# approximate characters per cm at each element's default size.
wrap_lab <- function(txt, width_cm, chars_per_cm = 7.6) {
  if (is.null(txt) || !is.character(txt) || !nzchar(txt)) return(txt)
  paste(strwrap(gsub("[ \t]*\n[ \t]*", " ", txt),
                width = floor(width_cm * chars_per_cm)), collapse = "\n")
}

# --- save -------------------------------------------------------------------
save_pdf <- function(plot, path, width, height, png = FALSE, dpi = 400) {
  if (inherits(plot, "ggplot"))
    plot <- plot + labs(title    = wrap_lab(plot$labels$title,    width, 5.0),
                        subtitle = wrap_lab(plot$labels$subtitle, width, 6.6),
                        caption  = wrap_lab(plot$labels$caption,  width, 7.6))
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  ggsave(paste0(path, ".pdf"), plot, width = width, height = height,
         units = "cm", device = cairo_pdf)
  if (png) ggsave(paste0(path, ".png"), plot, width = width, height = height,
                  units = "cm", dpi = dpi, device = ragg::agg_png, bg = "white")
  message("  ", basename(path), if (png) ".pdf + .png" else ".pdf")
  invisible(path)
}

# --- replicate honesty ------------------------------------------------------
# Mean and SD, never SEM. n is returned so the caller can refuse to draw a bar
# at n = 1; lo/hi are NA there rather than a zero-width bar implying precision.
summarise_sd <- function(d, value, ...) {
  d %>% group_by(...) %>%
    summarise(mean = mean({{ value }}), sd = sd({{ value }}), n = dplyr::n(),
              .groups = "drop") %>%
    mutate(lo = ifelse(n > 1, mean - sd, NA_real_),
           hi = ifelse(n > 1, mean + sd, NA_real_))
}

# --- concentration axes -----------------------------------------------------
fmt_conc <- function(x) {
  ifelse(is.na(x), NA_character_,
    ifelse(x >= 1e-6, paste0(signif(x * 1e6, 3), " ", MU, "M"),
    ifelse(x >= 1e-9, paste0(signif(x * 1e9, 3), " nM"),
                      paste0(signif(x * 1e12, 3), " pM"))))
}

# Decade breaks on a molar log axis. sparse = TRUE for narrow facets.
log_dose_scale <- function(from = -10, to = -5, sparse = FALSE) {
  breaks <- 10^seq(from, to, by = if (sparse) 2 else 1)
  list(scale_x_log10(breaks = breaks, labels = fmt_conc(breaks),
                     guide = guide_axis(check.overlap = TRUE)),
       annotation_logticks(sides = "b", colour = INK$rule, linewidth = 0.25,
                           short = unit(1, "pt"), mid = unit(1.6, "pt"),
                           long = unit(2.4, "pt")))
}

# --- dose-response ----------------------------------------------------------
# Four-parameter log-logistic with the TOP FIXED at `top` (100 for normalised
# data: normalisation already defines 100%, and at zero dose the response is
# 100% by definition). Returns NULL where the series shows no dose-dependent
# decline, so the caller can draw a line through the means instead of inventing
# a curve. Needs `drc`.
#
#   d         data frame with one row per observation
#   response  bare column name of the normalised response
#   dose      bare column name of the dose, in the units you want the IC50 in
#   min_drop  percentage points the response must FALL from the low to the high
#             end before a curve is fitted (directional, not a range)
fit_dose_response <- function(d, response, dose, top = 100, min_drop = 20,
                              free_top = FALSE) {
  stopifnot(requireNamespace("drc", quietly = TRUE))
  rv <- dplyr::pull(d, {{ response }}); dv <- dplyr::pull(d, {{ dose }})
  m  <- tapply(rv, dv, mean); m <- m[order(as.numeric(names(m)))]
  k  <- length(m)
  if (k < 4 || (mean(m[1:2]) - mean(m[(k - 1):k])) < min_drop)
    return(list(fit = NULL, model = "not fitted (no dose-dependent decline)"))

  df <- data.frame(.resp = rv, .dose = dv)
  specs <- if (free_top)
    list(list(f = drc::LL.4(names = c("hill", "bottom", "top", "ec50")), nm = "LL.4, free top"))
  else
    list(list(f = drc::LL.4(fixed = c(NA, NA, top, NA),
                            names = c("hill", "bottom", "top", "ec50")),
              nm = sprintf("LL.4, top fixed at %g", top)),
         list(f = drc::LL.3(fixed = c(NA, top, NA),
                            names = c("hill", "top", "ec50")),
              nm = sprintf("LL.3, top fixed at %g, bottom fixed at 0", top)))

  for (sp in specs) {
    # self-starter warnings are routine here and must not count as failure
    fit <- suppressWarnings(tryCatch(drc::drm(.resp ~ .dose, data = df, fct = sp$f),
                                     error = function(e) NULL))
    if (!is.null(fit)) return(list(fit = fit, model = sp$nm))
  }
  list(fit = NULL, model = "fit did not converge")
}

# Absolute IC50: the dose at `level` of the response scale (50 = half the
# reference). Censored to NA outside the tested range - never extrapolated.
ic50_absolute <- function(fit, dose_range, level = 50) {
  if (is.null(fit)) return(NA_real_)
  v <- suppressWarnings(tryCatch(
    unname(drc::ED(fit, level, type = "absolute", display = FALSE)[1, 1]),
    error = function(e) NA_real_))
  if (is.na(v) || !is.finite(v) || v < min(dose_range) || v > max(dose_range))
    NA_real_ else v
}

# Curve for plotting, evaluated only inside the measured range.
predict_curve <- function(fit, dose_range, n = 300) {
  if (is.null(fit)) return(NULL)
  grid <- 10^seq(log10(min(dose_range)), log10(max(dose_range)), length.out = n)
  data.frame(.dose = grid,
             .resp = suppressWarnings(
               as.numeric(predict(fit, newdata = data.frame(.dose = grid)))))
}
