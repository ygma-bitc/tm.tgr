normalize_tgr_input <- function(prep) {
  if (inherits(prep, "tgr_prep")) {
    return(prep)
  }
  if (is.data.frame(prep)) {
    assert_required_cols(prep, c("USUBJID", "TRT01A", "VOLUME", "TIME_MONTHS"), df_name = "prep")
    df <- as.data.frame(prep, stringsAsFactors = FALSE)
    df$USUBJID <- as.character(df$USUBJID)
    df$TRT01A <- as_arm_factor(df$TRT01A)
    df$VOLUME <- as.numeric(df$VOLUME)
    df$TIME_MONTHS <- as.numeric(df$TIME_MONTHS)

    sub_idx <- !duplicated(df$USUBJID)
    subjects <- df[sub_idx, c("USUBJID", "TRT01A"), drop = FALSE]
    rownames(subjects) <- NULL

    return(structure(
      list(
        data = df,
        subjects = subjects,
        meta = list(),
        empty = nrow(df) == 0L
      ),
      class = "tgr_prep"
    ))
  }
  stop("`prep` must be a `tgr_prep` object (from `prep_tgr_data()`) or a data.frame.", call. = FALSE)
}

#' Estimate subject-level volumetric tumor growth rate (TGR)
#'
#' Fits an exploratory subject-level ordinary least squares model
#' `log(VOLUME) ~ TIME_MONTHS` for every subject with at least two finite
#' positive volume observations (`VOLUME > 0`) at distinct time points, and
#' converts the monthly log-slope `beta` into percent volume change over
#' `period_months`: `(exp(beta * period_months) - 1) * 100`.
#'
#' Non-positive or missing volume rows are excluded prior to the log-linear
#' fit. Subjects with fewer than two remaining positive observations at distinct
#' times are retained in the output with `analyzable = FALSE` and `NA` TGR so
#' they remain counted in the population denominator `N` while excluded from the
#' arm mean.
#'
#' Note: This v1 estimator is a transparent, dependency-light exploratory
#' summary and is **not** a longitudinal linear mixed-effects model (reserved
#' for a future extension such as `estimate_arm_tgr_lmm()`).
#'
#' @param prep (`tgr_prep` or `data.frame`) Prepared longitudinal dataset from
#'   [prep_tgr_data()] (or a `data.frame` containing `USUBJID`, `TRT01A`,
#'   `VOLUME`, and `TIME_MONTHS`).
#' @param period_months (`numeric(1)`) Reporting horizon in months for percent
#'   volume change. Defaults to `6`.
#'
#' @return A `data.frame` of class `c("tgr_subject", "data.frame")` with one
#'   row per subject in `prep$subjects` and columns:
#' * `USUBJID`: Subject identifier.
#' * `TRT01A`: Treatment arm factor.
#' * `n_obs`: Number of finite positive volume observations used.
#' * `analyzable`: Logical flag (`TRUE` when `n_obs >= 2` with distinct times).
#' * `slope_log_per_month`: Estimated OLS slope on `log(VOLUME)` per month.
#' * `tgr_pct`: Estimated percent change in tumor volume per `period_months`.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
#' subj <- estimate_subject_tgr(prep, period_months = 6)
#' head(subj)
estimate_subject_tgr <- function(prep, period_months = 6) {
  prep <- normalize_tgr_input(prep)
  checkmate::assert_number(period_months, lower = .Machine$double.eps, finite = TRUE)

  subjects <- prep$subjects
  data <- prep$data

  if (nrow(subjects) == 0L) {
    out <- data.frame(
      USUBJID = character(0),
      TRT01A = factor(character(0), levels = levels(subjects$TRT01A)),
      n_obs = integer(0),
      analyzable = logical(0),
      slope_log_per_month = numeric(0),
      tgr_pct = numeric(0),
      stringsAsFactors = FALSE
    )
    class(out) <- c("tgr_subject", "data.frame")
    attr(out, "period_months") <- period_months
    attr(out, "meta") <- prep$meta
    return(out)
  }

  valid_rows <- is.finite(data$VOLUME) & data$VOLUME > 0 & is.finite(data$TIME_MONTHS)
  valid_data <- data[valid_rows, c("USUBJID", "VOLUME", "TIME_MONTHS"), drop = FALSE]
  by_subj <- split(valid_data, valid_data$USUBJID)

  n_subj <- nrow(subjects)
  n_obs <- integer(n_subj)
  analyzable <- logical(n_subj)
  slope <- rep(NA_real_, n_subj)
  tgr_pct <- rep(NA_real_, n_subj)

  for (i in seq_len(n_subj)) {
    sub_df <- by_subj[[subjects$USUBJID[[i]]]]
    if (is.null(sub_df) || nrow(sub_df) == 0L) {
      next
    }
    n_obs[[i]] <- nrow(sub_df)
    if (nrow(sub_df) >= 2L && length(unique(sub_df$TIME_MONTHS)) >= 2L) {
      fit <- stats::lm(log(VOLUME) ~ TIME_MONTHS, data = sub_df)
      beta <- unname(stats::coef(fit)[["TIME_MONTHS"]])
      if (is.finite(beta)) {
        analyzable[[i]] <- TRUE
        slope[[i]] <- beta
        tgr_pct[[i]] <- (exp(beta * period_months) - 1) * 100
      }
    }
  }

  out <- data.frame(
    USUBJID = subjects$USUBJID,
    TRT01A = subjects$TRT01A,
    n_obs = n_obs,
    analyzable = analyzable,
    slope_log_per_month = slope,
    tgr_pct = tgr_pct,
    stringsAsFactors = FALSE
  )
  rownames(out) <- NULL
  class(out) <- c("tgr_subject", "data.frame")
  attr(out, "period_months") <- period_months
  attr(out, "meta") <- prep$meta
  out
}

#' Summarize subject-level TGR by treatment arm
#'
#' Computes arm-level population count (`n_pop`), analyzable subject count
#' (`n_analyzable`), arithmetic mean of subject TGRs (`mean_tgr`), and a
#' two-sided t confidence interval (`ci_lower`, `ci_upper`) with
#' `df = n_analyzable - 1`.
#'
#' @param subject_tgr (`tgr_subject` or `data.frame`) Output of
#'   [estimate_subject_tgr()].
#' @param conf_level (`numeric(1)`) Two-sided confidence level strictly between
#'   `0` and `1`. Defaults to `0.95`.
#' @param period_months (`numeric(1)` or `NULL`) Reporting horizon in months;
#'   defaults to `attr(subject_tgr, "period_months")` or `6`.
#'
#' @return A `data.frame` of class `c("tgr_arm_summary", "data.frame")` with
#'   one row per treatment arm and columns `TRT01A`, `n_pop`, `n_analyzable`,
#'   `mean_tgr`, `sd_tgr`, `se_tgr`, `df`, `ci_lower`, and `ci_upper`.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
#' subj <- estimate_subject_tgr(prep, period_months = 6)
#' summarize_arm_tgr(subj)
summarize_arm_tgr <- function(
  subject_tgr,
  conf_level = 0.95,
  period_months = attr(subject_tgr, "period_months") %||% 6
) {
  assert_required_cols(
    subject_tgr,
    c("USUBJID", "TRT01A", "analyzable", "tgr_pct"),
    df_name = "subject_tgr"
  )
  checkmate::assert_number(conf_level, lower = .Machine$double.eps, upper = 1 - .Machine$double.eps, finite = TRUE)
  checkmate::assert_number(period_months, lower = .Machine$double.eps, finite = TRUE)

  arm_fac <- as_arm_factor(subject_tgr$TRT01A)
  arms <- levels(arm_fac)

  if (length(arms) == 0L) {
    out <- data.frame(
      TRT01A = factor(character(0)),
      n_pop = integer(0),
      n_analyzable = integer(0),
      mean_tgr = numeric(0),
      sd_tgr = numeric(0),
      se_tgr = numeric(0),
      df = integer(0),
      ci_lower = numeric(0),
      ci_upper = numeric(0),
      stringsAsFactors = FALSE
    )
    class(out) <- c("tgr_arm_summary", "data.frame")
    attr(out, "period_months") <- period_months
    attr(out, "conf_level") <- conf_level
    attr(out, "meta") <- attr(subject_tgr, "meta") %||% list()
    return(out)
  }

  rows <- lapply(arms, function(arm) {
    in_arm <- as.character(arm_fac) == arm
    sub <- subject_tgr[in_arm, , drop = FALSE]
    n_pop <- nrow(sub)
    vals <- sub$tgr_pct[isTRUE_vec(sub$analyzable) & is.finite(sub$tgr_pct)]
    n_anl <- length(vals)

    mean_val <- if (n_anl >= 1L) mean(vals) else NA_real_
    if (n_anl >= 2L) {
      sd_val <- stats::sd(vals)
      se_val <- sd_val / sqrt(n_anl)
      df_val <- as.integer(n_anl - 1L)
      t_crit <- stats::qt(1 - (1 - conf_level) / 2, df = df_val)
      ci_lo <- mean_val - t_crit * se_val
      ci_hi <- mean_val + t_crit * se_val
    } else {
      sd_val <- NA_real_
      se_val <- NA_real_
      df_val <- NA_integer_
      ci_lo <- NA_real_
      ci_hi <- NA_real_
    }

    data.frame(
      TRT01A = arm,
      n_pop = as.integer(n_pop),
      n_analyzable = as.integer(n_anl),
      mean_tgr = mean_val,
      sd_tgr = sd_val,
      se_tgr = se_val,
      df = df_val,
      ci_lower = ci_lo,
      ci_upper = ci_hi,
      stringsAsFactors = FALSE
    )
  })

  out <- do.call(rbind, rows)
  out$TRT01A <- factor(out$TRT01A, levels = arms)
  rownames(out) <- NULL
  class(out) <- c("tgr_arm_summary", "data.frame")
  attr(out, "period_months") <- period_months
  attr(out, "conf_level") <- conf_level
  attr(out, "meta") <- attr(subject_tgr, "meta") %||% list()
  out
}

isTRUE_vec <- function(x) {
  !is.na(x) & as.logical(x)
}
