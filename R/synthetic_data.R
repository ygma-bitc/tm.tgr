#' Generate synthetic ADSL and longitudinal volumetric ADTR datasets
#'
#' Creates fully synthetic subject-level (`ADSL`) and longitudinal tumor-volume
#' (`ADTR`) datasets for examples, interactive app demos, and unit tests. No
#' clinical study data or sponsor-specific parameter codes are used.
#'
#' @param design (`character(1)`) Study design: `"two_arm"` (`Placebo`,
#'   `Investigational`) or `"multi_arm"` (`Arm A`, `Arm B`, `Arm C`).
#' @param n_per_arm (`integer(1)`) Number of synthetic subjects per arm
#'   (minimum `3L`). Defaults to `20L`.
#' @param assessors (`character`) Assessor levels to simulate per subject and
#'   visit (e.g. `c("BIRC", "INV")`). Defaults to `c("BIRC", "INV")`.
#' @param seed (`integer(1)`) Random seed for reproducibility.
#'
#' @return A named list with two `data.frame` elements:
#' * `ADSL`: Subject-level data (`STUDYID`, `USUBJID`, `TRT01A`, `SAFFL`,
#'   `ITTFL`, `SEX`, `AGE`, `TRTSDT`).
#' * `ADTR`: Longitudinal volumetric records (`STUDYID`, `USUBJID`, `PARAMCD`,
#'   `PARAM`, `AVALU`, `ASSESSOR`, `AVISIT`, `AVISITN`, `ABLFL`, `ADY`, `ADT`,
#'   `AVAL`).
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, seed = 42L)
#' names(syn)
#' head(syn$ADTR)
make_synthetic_tgr_data <- function(
  design = c("two_arm", "multi_arm"),
  n_per_arm = 20L,
  assessors = c("BIRC", "INV"),
  seed = 20261206L
) {
  design <- match.arg(design)
  checkmate::assert_integerish(n_per_arm, len = 1L, lower = 3L)
  checkmate::assert_character(assessors, min.len = 1L, any.missing = FALSE, min.chars = 1L)
  checkmate::assert_integerish(seed, len = 1L)

  n_per_arm <- as.integer(n_per_arm)
  assessors <- unique(assessors)
  set.seed(as.integer(seed))

  if (identical(design, "two_arm")) {
    arms <- c("Placebo", "Investigational")
    # Mean 6-month TGR (%) on log-linear scale -> monthly log-slope
    arm_tgr6_mean <- c(Placebo = 14, Investigational = -3)
    arm_tgr6_sd <- c(Placebo = 10, Investigational = 8)
  } else {
    arms <- c("Arm A", "Arm B", "Arm C")
    arm_tgr6_mean <- c(`Arm A` = 12, `Arm B` = 2, `Arm C` = -5)
    arm_tgr6_sd <- c(`Arm A` = 9, `Arm B` = 8, `Arm C` = 8)
  }

  adsl_list <- lapply(seq_along(arms), function(i) {
    arm <- arms[[i]]
    arm_tag <- gsub("[^A-Za-z0-9]+", "", arm)
    trtsdt <- as.Date("2024-01-15") + sample.int(60L, n_per_arm, replace = TRUE)
    saffl <- rep("Y", n_per_arm)
    if (n_per_arm >= 10L) {
      saffl[[n_per_arm]] <- "N"
    }
    data.frame(
      STUDYID = "MOCK-TGR",
      USUBJID = sprintf("MOCK-TGR-%s-%03d", arm_tag, seq_len(n_per_arm)),
      TRT01A = arm,
      TRT01AN = i,
      SAFFL = saffl,
      ITTFL = rep("Y", n_per_arm),
      SEX = sample(c("F", "M"), n_per_arm, replace = TRUE),
      AGE = sample(28:68, n_per_arm, replace = TRUE),
      TRTSDT = trtsdt,
      stringsAsFactors = FALSE
    )
  })
  adsl <- do.call(rbind, adsl_list)
  adsl$TRT01A <- factor(adsl$TRT01A, levels = arms)
  rownames(adsl) <- NULL

  visit_months <- c(0, 3, 6, 9, 12, 15, 18)
  visit_labels <- c("Baseline", paste("Month", visit_months[-1L]))
  visit_days <- c(1L, as.integer(round(visit_months[-1L] * DAYS_PER_MONTH)) + 1L)

  adtr_rows <- vector("list", nrow(adsl))
  for (i in seq_len(nrow(adsl))) {
    arm <- as.character(adsl$TRT01A[[i]])
    subj_tgr6 <- stats::rnorm(1L, mean = arm_tgr6_mean[[arm]], sd = arm_tgr6_sd[[arm]])
    subj_tgr6 <- max(subj_tgr6, -65)
    beta <- log1p(subj_tgr6 / 100) / 6
    base_vol <- stats::rlnorm(1L, meanlog = log(18), sdlog = 0.45)

    # First subject in each arm (when n_per_arm >= 10) gets a single baseline visit
    # so exploratory displays illustrate N vs n_analyzable.
    is_single_visit <- (n_per_arm >= 10L) && (i %% n_per_arm == 1L)
    n_vis <- if (is_single_visit) 1L else sample(3:length(visit_months), 1L)
    vis_idx <- seq_len(n_vis)

    jitter_days <- c(0L, sample(-6:6, max(n_vis - 1L, 0L), replace = TRUE))
    ady <- visit_days[vis_idx] + jitter_days
    t_mo <- (ady - ady[[1L]]) / DAYS_PER_MONTH
    adt <- adsl$TRTSDT[[i]] + (ady - 1L)

    assessor_dfs <- lapply(seq_along(assessors), function(a_idx) {
      assessor_name <- assessors[[a_idx]]
      assessor_shift <- if (a_idx == 1L) 0 else stats::rnorm(1L, mean = 0, sd = 0.04)
      noise <- stats::rnorm(n_vis, mean = 0, sd = 0.05)
      vol <- base_vol * exp(assessor_shift + beta * t_mo + noise)
      vol <- round(pmax(vol, 0.2), 2)

      data.frame(
        STUDYID = adsl$STUDYID[[i]],
        USUBJID = adsl$USUBJID[[i]],
        PARAMCD = "TVOL",
        PARAM = "Tumor Volume (cm3)",
        AVALU = "cm3",
        ASSESSOR = assessor_name,
        AVISIT = visit_labels[vis_idx],
        AVISITN = vis_idx - 1L,
        ABLFL = ifelse(vis_idx == 1L, "Y", ""),
        ADY = ady,
        ADT = adt,
        AVAL = vol,
        stringsAsFactors = FALSE
      )
    })
    adtr_rows[[i]] <- do.call(rbind, assessor_dfs)
  }

  adtr <- do.call(rbind, adtr_rows)
  rownames(adtr) <- NULL

  list(ADSL = adsl, ADTR = adtr)
}
