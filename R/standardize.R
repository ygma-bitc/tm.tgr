#' Standardize subject-level dataset (ADSL)
#'
#' Harmonizes subject identifier, treatment arm, and common population flags
#' into the role-based contract expected by `tm.tgr`. Alternate arm column
#' names (`ARM`, `TRT01P`, `ACTARM`) are mapped to `TRT01A` when `TRT01A` is
#' absent. Duplicate `USUBJID` rows are removed, keeping the first record.
#'
#' @param adsl (`data.frame`) Subject-level dataset containing at least
#'   `USUBJID`.
#'
#' @return A standardized `data.frame` with one row per `USUBJID` and
#'   character columns `STUDYID`, `USUBJID`, `TRT01A`, `SAFFL`, and `ITTFL`,
#'   preserving all additional columns from `adsl`.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 6L, seed = 1L)
#' adsl_std <- standardize_adsl(syn$ADSL)
#' head(adsl_std)
standardize_adsl <- function(adsl) {
  checkmate::assert_data_frame(adsl)
  assert_required_cols(adsl, "USUBJID", df_name = "adsl")

  arm_candidates <- c("TRT01A", "ARM", "TRT01P", "ACTARM")
  arm_hit <- arm_candidates[arm_candidates %in% names(adsl)]
  trt01a <- if (length(arm_hit) > 0L) {
    adsl[[arm_hit[[1L]]]]
  } else {
    rep("All Subjects", nrow(adsl))
  }

  out <- as.data.frame(adsl, stringsAsFactors = FALSE)
  out$STUDYID <- as.character(col_or(out, "STUDYID", "MOCK-STUDY"))
  out$USUBJID <- as.character(out$USUBJID)
  out$TRT01A <- as.character(trt01a)
  out$SAFFL <- as.character(col_or(out, "SAFFL", "Y"))
  out$ITTFL <- as.character(col_or(out, "ITTFL", out$SAFFL))

  if ("TRTSDT" %in% names(out)) {
    out$TRTSDT <- to_date(out$TRTSDT)
  }

  out <- out[!duplicated(out$USUBJID), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Standardize longitudinal volumetric dataset (ADTR)
#'
#' Harmonizes a longitudinal tumor-volume dataset into the `tm.tgr` role
#' contract. The name `adtr` is conventional; any long-format volume dataset
#' with `USUBJID`, a numeric volume column, and a time column is accepted.
#'
#' @param adtr (`data.frame`) Longitudinal volume dataset containing `USUBJID`.
#' @param volume_var (`character(1)` or `NULL`) Name of the numeric volume
#'   column. When `NULL`, looks for `VOLUME` then `AVAL`.
#' @param time_var (`character(1)` or `NULL`) Name of the time column. When
#'   `NULL`, checks that at least one of `TIME_MONTHS`, `ADY`, or `ADT` is
#'   present.
#'
#' @return A standardized `data.frame` with character `USUBJID`, numeric
#'   `VOLUME`, and harmonized optional metadata columns when present.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 6L, seed = 1L)
#' adtr_std <- standardize_adtr(syn$ADTR)
#' head(adtr_std)
standardize_adtr <- function(adtr, volume_var = NULL, time_var = NULL) {
  checkmate::assert_data_frame(adtr)
  checkmate::assert_string(volume_var, min.chars = 1L, null.ok = TRUE)
  checkmate::assert_string(time_var, min.chars = 1L, null.ok = TRUE)
  assert_required_cols(adtr, "USUBJID", df_name = "adtr")

  out <- as.data.frame(adtr, stringsAsFactors = FALSE)
  out$STUDYID <- as.character(col_or(out, "STUDYID", "MOCK-STUDY"))
  out$USUBJID <- as.character(out$USUBJID)

  resolved_vol <- if (!is.null(volume_var)) {
    assert_required_cols(out, volume_var, df_name = "adtr")
    volume_var
  } else if ("VOLUME" %in% names(out)) {
    "VOLUME"
  } else if ("AVAL" %in% names(out)) {
    "AVAL"
  } else {
    stop(
      "`adtr` must contain a volume column (`VOLUME`, `AVAL`, or `volume_var`).",
      call. = FALSE
    )
  }
  out$VOLUME <- as.numeric(out[[resolved_vol]])

  if (!is.null(time_var)) {
    assert_required_cols(out, time_var, df_name = "adtr")
  } else if (!any(c("TIME_MONTHS", "ADY", "ADT") %in% names(out))) {
    stop(
      "`adtr` must contain a time column (`TIME_MONTHS`, `ADY`, `ADT`, or `time_var`).",
      call. = FALSE
    )
  }

  if ("TIME_MONTHS" %in% names(out)) {
    out$TIME_MONTHS <- as.numeric(out$TIME_MONTHS)
  }
  if ("ADY" %in% names(out)) {
    out$ADY <- as.numeric(out$ADY)
  }
  if ("ADT" %in% names(out)) {
    out$ADT <- to_date(out$ADT)
  }

  chr_cols <- intersect(
    c("PARAMCD", "PARAM", "AVISIT", "ABLFL", "ASSESSOR", "RATER", "ASESSOR"),
    names(out)
  )
  for (col in chr_cols) {
    out[[col]] <- as.character(out[[col]])
  }
  if ("AVISITN" %in% names(out)) {
    out$AVISITN <- as.numeric(out$AVISITN)
  }

  rownames(out) <- NULL
  out
}
