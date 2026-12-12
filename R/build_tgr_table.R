#' Default footnotes for volumetric TGR summary tables
#'
#' Generates standardized, transparent footnotes describing the v1 exploratory
#' TGR estimator, time horizon, baseline rule, active filters, and exploratory
#' non-surrogate caveats.
#'
#' @param period_months (`numeric(1)`) Reporting horizon in months (default `6`).
#' @param conf_level (`numeric(1)`) Two-sided confidence level (default `0.95`).
#' @param assessor (`character(1)` or `NULL`) Optional assessor filter label
#'   (e.g. `"BIRC"`, `"INV"`). Included as a footnote line when non-empty.
#' @param param (`character(1)` or `NULL`) Optional volume parameter filter
#'   label. Included as a footnote line when non-empty.
#' @param population (`character(1)` or `NULL`) Optional population flag column
#'   name. Included as a footnote line when non-empty.
#'
#' @return A character vector of footnote strings.
#' @export
#'
#' @examples
#' default_tgr_footnotes(period_months = 6, assessor = "BIRC")
default_tgr_footnotes <- function(
  period_months = 6,
  conf_level = 0.95,
  assessor = NULL,
  param = NULL,
  population = NULL
) {
  checkmate::assert_number(period_months, lower = .Machine$double.eps, finite = TRUE)
  checkmate::assert_number(conf_level, lower = .Machine$double.eps, upper = 1 - .Machine$double.eps, finite = TRUE)
  checkmate::assert_string(assessor, null.ok = TRUE)
  checkmate::assert_string(param, null.ok = TRUE)
  checkmate::assert_string(population, null.ok = TRUE)

  pct_ci <- format(round(conf_level * 100, 2), trim = TRUE)
  h_txt <- format(period_months, trim = TRUE)

  notes <- c(
    sprintf(
      paste0(
        "Subject-level TGR is estimated via OLS on log(volume) vs. time in months ",
        "(subjects with >= 2 positive volumes at distinct times) and reported as ",
        "percent change per %s months: (exp(beta * %s) - 1) * 100."
      ),
      h_txt,
      h_txt
    ),
    sprintf(
      paste0(
        "Arm summary shows the arithmetic mean of subject TGRs with a %s%% ",
        "two-sided t confidence interval (df = n_analyzable - 1); ",
        "not a longitudinal linear mixed-effects model. Non-estimable values are shown as NE."
      ),
      pct_ci
    ),
    paste0(
      "Time 0 is defined as the subject baseline assessment ",
      "(ABLFL == 'Y' when present; otherwise the earliest non-missing volume chronologically)."
    )
  )

  if (is_nonempty_string(assessor)) {
    notes <- c(notes, sprintf("Assessor filter: %s.", assessor))
  }
  if (is_nonempty_string(param)) {
    notes <- c(notes, sprintf("Volume parameter filter: %s.", param))
  }
  if (is_nonempty_string(population)) {
    notes <- c(notes, sprintf("Analysis population filter: %s == 'Y'.", population))
  }

  c(
    notes,
    "Exploratory volumetric endpoint; not a validated clinical surrogate and not multiplicity-controlled."
  )
}

a_tgr_arm_summary <- function(df, period_months = 6, conf_level = 0.95) {
  h_txt <- format(period_months, trim = TRUE)
  pct_ci <- format(round(conf_level * 100, 2), trim = TRUE)

  n_pop <- if (nrow(df) >= 1L) df$n_pop[[1L]] else 0L
  n_anl <- if (nrow(df) >= 1L) df$n_analyzable[[1L]] else 0L
  mean_val <- if (nrow(df) >= 1L) df$mean_tgr[[1L]] else NA_real_
  ci_lo <- if (nrow(df) >= 1L) df$ci_lower[[1L]] else NA_real_
  ci_hi <- if (nrow(df) >= 1L) df$ci_upper[[1L]] else NA_real_

  mean_cell <- if (is.finite(mean_val)) {
    rtables::rcell(mean_val, format = "xx.x")
  } else {
    rtables::rcell("NE")
  }

  ci_cell <- if (is.finite(ci_lo) && is.finite(ci_hi)) {
    rtables::rcell(c(ci_lo, ci_hi), format = "(xx.x, xx.x)")
  } else {
    rtables::rcell("NE")
  }

  rtables::in_rows(
    .list = list(
      n_pop = rtables::rcell(as.integer(n_pop), format = "xx"),
      n_analyzable = rtables::rcell(as.integer(n_anl), format = "xx"),
      mean_tgr = mean_cell,
      ci_tgr = ci_cell
    ),
    .labels = c(
      n_pop = "Subjects in population (N)",
      n_analyzable = "Analyzable for TGR (n)",
      mean_tgr = sprintf("Mean TGR (%% per %s months)", h_txt),
      ci_tgr = sprintf("%s%% CI (t-interval)", pct_ci)
    )
  )
}

#' Build an rtables volumetric TGR summary table
#'
#' Creates a compact arm-level `rtables` summary table from the output of
#' [summarize_arm_tgr()]. Can be called directly without Shiny.
#'
#' @param arm_summary (`tgr_arm_summary` or `data.frame`) Arm-level summary
#'   returned by [summarize_arm_tgr()].
#' @param title (`character(1)` or `NULL`) Table title. Defaults to a title
#'   naming the reporting horizon in months.
#' @param footnotes (`character` or `NULL`) Table footer lines. When `NULL`,
#'   generated automatically via [default_tgr_footnotes()].
#' @param period_months (`numeric(1)` or `NULL`) Reporting horizon in months;
#'   defaults to `attr(arm_summary, "period_months")` or `6`.
#' @param conf_level (`numeric(1)` or `NULL`) Two-sided confidence level;
#'   defaults to `attr(arm_summary, "conf_level")` or `0.95`.
#' @param assessor (`character(1)` or `NULL`) Optional assessor filter label
#'   for footnotes; defaults to `attr(arm_summary, "meta")$assessor_value`.
#'
#' @return An `rtables` `VTableTree` object.
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
#' subj <- estimate_subject_tgr(prep, period_months = 6)
#' arm_sum <- summarize_arm_tgr(subj)
#' build_tgr_table(arm_sum)
build_tgr_table <- function(
  arm_summary,
  title = NULL,
  footnotes = NULL,
  period_months = NULL,
  conf_level = NULL,
  assessor = NULL
) {
  assert_required_cols(
    arm_summary,
    c("TRT01A", "n_pop", "n_analyzable", "mean_tgr", "ci_lower", "ci_upper"),
    df_name = "arm_summary"
  )
  checkmate::assert_string(title, null.ok = TRUE)
  checkmate::assert_character(footnotes, null.ok = TRUE)

  meta <- attr(arm_summary, "meta") %||% list()
  period_months <- period_months %||% attr(arm_summary, "period_months") %||% 6
  conf_level <- conf_level %||% attr(arm_summary, "conf_level") %||% 0.95
  assessor <- assessor %||% meta$assessor_value
  checkmate::assert_number(period_months, lower = .Machine$double.eps, finite = TRUE)
  checkmate::assert_number(conf_level, lower = .Machine$double.eps, upper = 1 - .Machine$double.eps, finite = TRUE)

  resolved_title <- title %||% sprintf(
    "Volumetric Tumor Growth Rate (%% Change per %s Months)",
    format(period_months, trim = TRUE)
  )
  resolved_footnotes <- footnotes %||% default_tgr_footnotes(
    period_months = period_months,
    conf_level = conf_level,
    assessor = assessor,
    param = meta$param_value,
    population = meta$population_var
  )

  if (nrow(arm_summary) == 0L) {
    empty_df <- data.frame(
      STATUS = factor("Summary"),
      MSG = "No analyzable data available after filtering.",
      stringsAsFactors = FALSE
    )
    lyt <- rtables::basic_table(
      title = resolved_title,
      main_footer = resolved_footnotes
    )
    lyt <- rtables::split_cols_by(lyt, "STATUS")
    lyt <- rtables::analyze(
      lyt,
      vars = "MSG",
      afun = function(x) {
        rtables::in_rows("Status" = rtables::rcell(as.character(x[[1L]])))
      }
    )
    return(rtables::build_table(lyt, empty_df))
  }

  df <- as.data.frame(arm_summary, stringsAsFactors = FALSE)
  df$TRT01A <- as_arm_factor(df$TRT01A, orig = arm_summary$TRT01A)

  lyt <- rtables::basic_table(
    title = resolved_title,
    main_footer = resolved_footnotes
  )
  lyt <- rtables::split_cols_by(lyt, "TRT01A")
  lyt <- rtables::analyze(
    lyt,
    vars = "TRT01A",
    afun = a_tgr_arm_summary,
    extra_args = list(
      period_months = period_months,
      conf_level = conf_level
    )
  )
  rtables::build_table(lyt, df)
}
