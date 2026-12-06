#' Teal table module for volumetric tumor growth rate (TGR)
#'
#' Interactive `teal` module displaying an arm-level `rtables` volumetric TGR
#' summary table with `teal.picks` encodings (dataset prefix omitted from
#' collapsed badges) and reproducible `Show R code` output. Use [tm_g_tgr()]
#' for the companion interactive `plotly::plot_ly()` volumetric trajectory plot
#' module.
#'
#' The v1 estimator fits subject-level OLS on `log(VOLUME) ~ TIME_MONTHS`,
#' reports percent volume change per `period_months` (default `6`), and
#' summarizes treatment arms by arithmetic mean and two-sided t confidence
#' interval. This is an exploratory summary and not the published INDIGO linear
#' mixed model.
#'
#' @inheritParams tm_g_tgr
#' @param label (`character(1)`) Module label in the teal navigation bar.
#' @param period_months (`numeric(1)`) Default reporting horizon in months for
#'   percent change in volume. Defaults to `6`.
#' @param conf_level (`numeric(1)`) Two-sided confidence level strictly between
#'   `0` and `1` for the arm-level t confidence interval. Defaults to `0.95`.
#'
#' @return A `teal_module` object created by [teal::module()].
#' @seealso [tm_g_tgr()], [build_tgr_table()]
#' @export
#'
#' @examples
#' mod <- tm_t_tgr(
#'   arm_var = "TRT01A",
#'   population_var = c("ITTFL", "SAFFL"),
#'   volume_var = "AVAL",
#'   time_var = c("ADY", "ADT"),
#'   param_var = "PARAMCD",
#'   param_value = "TVOL",
#'   assessor_var = "ASSESSOR",
#'   assessor_value = "BIRC",
#'   period_months = 6
#' )
#' mod
tm_t_tgr <- function(
  label = "Tumor growth rate table",
  adsl_name = "ADSL",
  adtr_name = "ADTR",
  arm_var = "TRT01A",
  population_var = NULL,
  volume_var = "AVAL",
  time_var = "ADY",
  param_var = NULL,
  param_value = NULL,
  assessor_var = NULL,
  assessor_value = NULL,
  period_months = 6,
  conf_level = 0.95,
  pre_output = NULL,
  post_output = NULL
) {
  new_tgr_module(
    kind = "table",
    label = label,
    adsl_name = adsl_name,
    adtr_name = adtr_name,
    arm_var = arm_var,
    population_var = population_var,
    volume_var = volume_var,
    time_var = time_var,
    param_var = param_var,
    param_value = param_value,
    assessor_var = assessor_var,
    assessor_value = assessor_value,
    period_months = period_months,
    conf_level = conf_level,
    pre_output = pre_output,
    post_output = post_output
  )
}
