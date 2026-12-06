#' Teal plot module for volumetric tumor trajectories
#'
#' Interactive `teal` module displaying subject-level volumetric tumor
#' trajectories (`VOLUME` vs. `TIME_MONTHS`, colored by treatment arm) using
#' [plot_tgr_interactive()] (`plotly::plot_ly()`) with point-level visit hover
#' details, `teal.picks` encodings (dataset prefix omitted from collapsed
#' badges), and reproducible `Show R code` output. Use [tm_t_tgr()] for the
#' companion arm-level TGR summary table module.
#'
#' @param label (`character(1)`) Module label in the teal navigation bar.
#' @param adsl_name (`character(1)`) Name of the subject-level dataset in
#'   `teal_data`. Defaults to `"ADSL"`.
#' @param adtr_name (`character(1)`) Name of the longitudinal tumor-volume
#'   dataset in `teal_data`. Defaults to `"ADTR"`.
#' @param arm_var (`character` or `picks`) Arm column name(s) on `adsl_name` or
#'   a [teal.picks::picks()] specification. Defaults to `"TRT01A"`.
#' @param population_var (`character`, `picks`, or `NULL`) Optional population
#'   flag column name(s) on `adsl_name` (filtered to `"Y"` when selected) or a
#'   [teal.picks::picks()] specification.
#' @param volume_var (`character` or `picks`) Numeric volume column name(s) on
#'   `adtr_name` or a [teal.picks::picks()] specification. Defaults to `"AVAL"`.
#' @param time_var (`character` or `picks`) Time column name(s) on `adtr_name`
#'   (e.g. `"ADY"`, `"ADT"`, `"TIME_MONTHS"`) or a [teal.picks::picks()]
#'   specification. Defaults to `"ADY"`.
#' @param param_var (`character`, `picks`, or `NULL`) Optional volume parameter
#'   column name(s) on `adtr_name` (e.g. `"PARAMCD"`) or a [teal.picks::picks()]
#'   specification.
#' @param param_value (`character(1)` or `NULL`) Optional default value selected
#'   when `param_var` is a character column name.
#' @param assessor_var (`character`, `picks`, or `NULL`) Optional assessor
#'   column name(s) on `adtr_name` (e.g. `"ASSESSOR"`, `"RATER"`) or a
#'   [teal.picks::picks()] specification.
#' @param assessor_value (`character(1)` or `NULL`) Optional default assessor
#'   level (e.g. `"BIRC"`, `"INV"`) when `assessor_var` is a character column
#'   name.
#' @param pre_output (`shiny.tag` or `NULL`) Optional UI placed before outputs.
#' @param post_output (`shiny.tag` or `NULL`) Optional UI placed after outputs.
#'
#' @return A `teal_module` object created by [teal::module()].
#' @seealso [tm_t_tgr()], [plot_tgr_interactive()], [plot_tgr()]
#' @export
#'
#' @examples
#' mod <- tm_g_tgr(
#'   arm_var = "TRT01A",
#'   population_var = c("ITTFL", "SAFFL"),
#'   volume_var = "AVAL",
#'   time_var = c("ADY", "ADT"),
#'   param_var = "PARAMCD",
#'   param_value = "TVOL",
#'   assessor_var = "ASSESSOR",
#'   assessor_value = "BIRC"
#' )
#' mod
tm_g_tgr <- function(
  label = "Tumor growth trajectories",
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
  pre_output = NULL,
  post_output = NULL
) {
  new_tgr_module(
    kind = "plot",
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
    pre_output = pre_output,
    post_output = post_output
  )
}
