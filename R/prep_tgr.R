resolve_time_to_months <- function(x, time_var, time_unit = c("auto", "months", "days", "date")) {
  time_unit <- match.arg(time_unit)

  if (identical(time_unit, "auto")) {
    if (inherits(x, c("Date", "POSIXt"))) {
      time_unit <- "date"
    } else if (is.character(x) || is.factor(x)) {
      parsed <- to_date(x)
      if (all(is.na(parsed)) && any(!is.na(x))) {
        stop(
          sprintf("Time column `%s` is character and could not be parsed as Date.", time_var),
          call. = FALSE
        )
      }
      time_unit <- "date"
    } else if (is.numeric(x)) {
      upper_var <- toupper(time_var)
      if (upper_var %in% c("ADY", "DAY", "DAYS", "STUDYDAY")) {
        time_unit <- "days"
      } else {
        time_unit <- "months"
      }
    } else {
      stop(
        sprintf("Unsupported class for time column `%s`: %s.", time_var, paste(class(x), collapse = "/")),
        call. = FALSE
      )
    }
  }

  months <- switch(
    time_unit,
    date = as.numeric(to_date(x)) / DAYS_PER_MONTH,
    days = as.numeric(x) / DAYS_PER_MONTH,
    months = as.numeric(x)
  )

  list(months = months, unit = time_unit)
}

#' Prepare longitudinal volumetric data for TGR analysis
#'
#' Joins subject-level roles from `adsl` onto `adtr`, applies optional
#' population, parameter, and assessor filters, checks for duplicate time points
#' per subject, and derives `TIME_MONTHS` relative to subject baseline together
#' with `BASELINE_VOLUME`.
#'
#' Subject baseline (time 0) is located using `baseline_var == baseline_value`
#' (default `ABLFL == "Y"`) when present and non-missing for a subject;
#' otherwise the earliest chronological record with a non-missing `VOLUME` is
#' used.
#'
#' @param adsl (`data.frame`) Subject-level dataset.
#' @param adtr (`data.frame`) Longitudinal tumor-volume dataset.
#' @param arm_var (`character(1)`) Treatment arm column in `adsl` (after
#'   [standardize_adsl()]). Defaults to `"TRT01A"`.
#' @param volume_var (`character(1)` or `NULL`) Numeric volume column in `adtr`.
#'   When `NULL`, defaults to `VOLUME` or `AVAL`.
#' @param time_var (`character(1)` or `NULL`) Time column in `adtr`. When
#'   `NULL`, uses the first available of `TIME_MONTHS`, `ADY`, or `ADT`.
#' @param time_unit (`character(1)`) Interpretation of `time_var`: `"auto"`
#'   (default), `"months"`, `"days"`, or `"date"`. Days and dates are converted
#'   to months using `30.4375` days/month.
#' @param population_var (`character(1)` or `NULL`) Optional population flag
#'   column in `adsl` (e.g. `"ITTFL"`, `"SAFFL"`).
#' @param population_value (`character(1)`) Flag value defining the analysis
#'   population when `population_var` is set. Defaults to `"Y"`.
#' @param param_var (`character(1)` or `NULL`) Optional parameter column in
#'   `adtr` (e.g. `"PARAMCD"`).
#' @param param_value (`character(1)` or `NULL`) Optional parameter value to
#'   retain when `param_var` is set.
#' @param assessor_var (`character(1)` or `NULL`) Optional assessor column in
#'   `adtr` (e.g. `"ASSESSOR"`, `"RATER"`).
#' @param assessor_value (`character(1)` or `NULL`) Optional assessor value to
#'   retain when `assessor_var` is set (e.g. `"BIRC"`, `"INV"`).
#' @param baseline_var (`character(1)` or `NULL`) Baseline flag column in `adtr`
#'   used first when present. Defaults to `"ABLFL"`.
#' @param baseline_value (`character(1)`) Flag value indicating baseline.
#'   Defaults to `"Y"`.
#'
#' @return An object of class `"tgr_prep"`, a list containing:
#' * `data`: Prepared longitudinal `data.frame` with `USUBJID`, `TRT01A`,
#'   `VOLUME`, `TIME_MONTHS`, `BASELINE_VOLUME`, and preserved source columns.
#' * `subjects`: One-row-per-subject population `data.frame` with `USUBJID` and
#'   `TRT01A` (used for population denominator `N`).
#' * `meta`: Metadata list recording resolved columns, filters, and time unit.
#' * `empty`: Logical scalar indicating whether `data` has zero rows.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(
#'   adsl = syn$ADSL,
#'   adtr = syn$ADTR,
#'   param_var = "PARAMCD",
#'   param_value = "TVOL",
#'   assessor_var = "ASSESSOR",
#'   assessor_value = "BIRC"
#' )
#' head(prep$data)
prep_tgr_data <- function(
  adsl,
  adtr,
  arm_var = "TRT01A",
  volume_var = NULL,
  time_var = NULL,
  time_unit = c("auto", "months", "days", "date"),
  population_var = NULL,
  population_value = "Y",
  param_var = NULL,
  param_value = NULL,
  assessor_var = NULL,
  assessor_value = NULL,
  baseline_var = "ABLFL",
  baseline_value = "Y"
) {
  checkmate::assert_data_frame(adsl)
  checkmate::assert_data_frame(adtr)
  checkmate::assert_string(arm_var, min.chars = 1L)
  checkmate::assert_string(volume_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(time_var, min.chars = 1L, null.ok = TRUE)
  time_unit <- match.arg(time_unit)
  checkmate::assert_string(population_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(population_value, min.chars = 1L)
  checkmate::assert_string(param_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(param_value, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(assessor_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(assessor_value, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(baseline_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(baseline_value, min.chars = 1L)

  orig_arm_col <- if (arm_var %in% names(adsl)) adsl[[arm_var]] else NULL
  adsl_std <- standardize_adsl(adsl)
  assert_required_cols(adsl_std, arm_var, df_name = "adsl")

  adtr_std <- standardize_adtr(adtr, volume_var = volume_var, time_var = time_var)

  resolved_time_var <- if (!is.null(time_var)) {
    time_var
  } else {
    candidates <- c("TIME_MONTHS", "ADY", "ADT")
    candidates[candidates %in% names(adtr_std)][[1L]]
  }
  resolved_vol_var <- volume_var %||% if ("VOLUME" %in% names(adtr)) "VOLUME" else "AVAL"

  if (is_nonempty_string(population_var)) {
    assert_required_cols(adsl_std, population_var, df_name = "adsl")
    pop_keep <- !is.na(adsl_std[[population_var]]) &
      as.character(adsl_std[[population_var]]) == population_value
    adsl_std <- adsl_std[pop_keep, , drop = FALSE]
  }

  arm_vals <- adsl_std[[arm_var]]
  valid_arm <- !is.na(arm_vals) & nzchar(as.character(arm_vals))
  adsl_std <- adsl_std[valid_arm, , drop = FALSE]

  subjects <- data.frame(
    USUBJID = adsl_std$USUBJID,
    TRT01A = as_arm_factor(adsl_std[[arm_var]], orig = orig_arm_col),
    stringsAsFactors = FALSE
  )
  rownames(subjects) <- NULL

  # Filter longitudinal records to population subjects and attach canonical arm
  idx <- match(adtr_std$USUBJID, subjects$USUBJID)
  keep_subj <- !is.na(idx)
  anl <- adtr_std[keep_subj, , drop = FALSE]
  anl$TRT01A <- subjects$TRT01A[idx[keep_subj]]

  if (is_nonempty_string(param_var)) {
    assert_required_cols(anl, param_var, df_name = "adtr")
    if (is_nonempty_string(param_value)) {
      keep_p <- !is.na(anl[[param_var]]) & as.character(anl[[param_var]]) == param_value
      anl <- anl[keep_p, , drop = FALSE]
    }
  }

  if (is_nonempty_string(assessor_var)) {
    assert_required_cols(anl, assessor_var, df_name = "adtr")
    if (is_nonempty_string(assessor_value)) {
      keep_a <- !is.na(anl[[assessor_var]]) & as.character(anl[[assessor_var]]) == assessor_value
      anl <- anl[keep_a, , drop = FALSE]
    }
  }

  time_res <- resolve_time_to_months(
    anl[[resolved_time_var]],
    time_var = resolved_time_var,
    time_unit = time_unit
  )
  raw_months <- time_res$months

  finite_time <- is.finite(raw_months)
  anl <- anl[finite_time, , drop = FALSE]
  raw_months <- raw_months[finite_time]

  if (nrow(anl) == 0L) {
    anl$TIME_MONTHS <- numeric(0)
    anl$BASELINE_VOLUME <- numeric(0)
    rownames(anl) <- NULL
    return(structure(
      list(
        data = anl,
        subjects = subjects,
        meta = list(
          arm_var = arm_var,
          volume_var = resolved_vol_var,
          time_var = resolved_time_var,
          time_unit = time_res$unit,
          population_var = population_var,
          population_value = if (is_nonempty_string(population_var)) population_value else NULL,
          param_var = param_var,
          param_value = param_value,
          assessor_var = assessor_var,
          assessor_value = assessor_value,
          baseline_method = "ABLFL == 'Y' when present; otherwise earliest non-missing volume"
        ),
        empty = TRUE
      ),
      class = "tgr_prep"
    ))
  }

  anl$.raw_months <- raw_months
  split_idx <- split(seq_len(nrow(anl)), anl$USUBJID)

  dup_subjects <- names(split_idx)[vapply(split_idx, function(ii) {
    anyDuplicated(anl$.raw_months[ii]) > 0L
  }, logical(1L))]

  if (length(dup_subjects) > 0L) {
    shown <- dup_subjects[seq_len(min(length(dup_subjects), 5L))]
    suffix <- if (length(dup_subjects) > 5L) " ..." else ""
    stop(
      sprintf(
        "Duplicate time values detected for subject(s): %s%s. Filter by parameter/assessor or deduplicate records before calling prep_tgr_data().",
        paste(shown, collapse = ", "),
        suffix
      ),
      call. = FALSE
    )
  }

  has_bl_col <- is_nonempty_string(baseline_var) && baseline_var %in% names(anl)

  per_subj <- lapply(split_idx, function(ii) {
    sub <- anl[ii, , drop = FALSE]
    ord <- order(sub$.raw_months)
    sub <- sub[ord, , drop = FALSE]

    bl_idx <- NA_integer_
    if (has_bl_col) {
      bl_flag <- !is.na(sub[[baseline_var]]) &
        as.character(sub[[baseline_var]]) == baseline_value &
        !is.na(sub$VOLUME)
      if (any(bl_flag)) {
        bl_idx <- which(bl_flag)[[1L]]
      }
    }
    if (is.na(bl_idx)) {
      non_na_vol <- which(!is.na(sub$VOLUME))
      bl_idx <- if (length(non_na_vol) > 0L) non_na_vol[[1L]] else 1L
    }

    sub$TIME_MONTHS <- sub$.raw_months - sub$.raw_months[[bl_idx]]
    sub$BASELINE_VOLUME <- rep(sub$VOLUME[[bl_idx]], nrow(sub))
    sub$.raw_months <- NULL
    sub
  })

  out_data <- do.call(rbind, per_subj)
  # Order deterministically by arm level, USUBJID, TIME_MONTHS
  out_ord <- order(out_data$TRT01A, out_data$USUBJID, out_data$TIME_MONTHS)
  out_data <- out_data[out_ord, , drop = FALSE]
  rownames(out_data) <- NULL

  structure(
    list(
      data = out_data,
      subjects = subjects,
      meta = list(
        arm_var = arm_var,
        volume_var = resolved_vol_var,
        time_var = resolved_time_var,
        time_unit = time_res$unit,
        population_var = population_var,
        population_value = if (is_nonempty_string(population_var)) population_value else NULL,
        param_var = param_var,
        param_value = param_value,
        assessor_var = assessor_var,
        assessor_value = assessor_value,
        baseline_method = "ABLFL == 'Y' when present; otherwise earliest non-missing volume"
      ),
      empty = nrow(out_data) == 0L
    ),
    class = "tgr_prep"
  )
}
