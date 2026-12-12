# Teal plot module for volumetric tumor trajectories

Interactive `teal` module displaying subject-level volumetric tumor
trajectories (`VOLUME` vs. `TIME_MONTHS`, colored by treatment arm)
using
[`plot_tgr_interactive()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr_interactive.md)
([`plotly::plot_ly()`](https://rdrr.io/pkg/plotly/man/plot_ly.html))
with point-level visit hover details, `teal.picks` encodings, and
reproducible `Show R code` output. Use
[`tm_t_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_t_tgr.md)
for the companion arm-level TGR summary table module.

## Usage

``` r
tm_g_tgr(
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
)
```

## Arguments

- label:

  (`character(1)`) Module label in the teal navigation bar.

- adsl_name:

  (`character(1)`) Name of the subject-level dataset in `teal_data`.
  Defaults to `"ADSL"`.

- adtr_name:

  (`character(1)`) Name of the longitudinal tumor-volume dataset in
  `teal_data`. Defaults to `"ADTR"`.

- arm_var:

  (`character` or `picks`) Arm column name(s) on `adsl_name` or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification. Defaults to `"TRT01A"`.

- population_var:

  (`character`, `picks`, or `NULL`) Optional population flag column
  name(s) on `adsl_name` (filtered to `"Y"` when selected) or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification.

- volume_var:

  (`character` or `picks`) Numeric volume column name(s) on `adtr_name`
  or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification. Defaults to `"AVAL"`.

- time_var:

  (`character` or `picks`) Time column name(s) on `adtr_name` (e.g.
  `"ADY"`, `"ADT"`, `"TIME_MONTHS"`) or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification. Defaults to `"ADY"`.

- param_var:

  (`character`, `picks`, or `NULL`) Optional volume parameter column
  name(s) on `adtr_name` (e.g. `"PARAMCD"`) or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification.

- param_value:

  (`character(1)` or `NULL`) Optional default value selected when
  `param_var` is a character column name.

- assessor_var:

  (`character`, `picks`, or `NULL`) Optional assessor column name(s) on
  `adtr_name` (e.g. `"ASSESSOR"`, `"RATER"`) or a
  [`teal.picks::picks()`](https://rdrr.io/pkg/teal.picks/man/picks.html)
  specification.

- assessor_value:

  (`character(1)` or `NULL`) Optional default assessor level (e.g.
  `"BIRC"`, `"INV"`) when `assessor_var` is a character column name.

- pre_output:

  (`shiny.tag` or `NULL`) Optional UI placed before outputs.

- post_output:

  (`shiny.tag` or `NULL`) Optional UI placed after outputs.

## Value

A `teal_module` object created by
[`teal::module()`](https://rdrr.io/pkg/teal/man/teal_modules.html).

## See also

[`tm_t_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_t_tgr.md),
[`plot_tgr_interactive()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr_interactive.md),
[`plot_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr.md)

## Examples

``` r
mod <- tm_g_tgr(
  arm_var = "TRT01A",
  population_var = c("ITTFL", "SAFFL"),
  volume_var = "AVAL",
  time_var = c("ADY", "ADT"),
  param_var = "PARAMCD",
  param_value = "TVOL",
  assessor_var = "ASSESSOR",
  assessor_value = "BIRC"
)
mod
#> |- Tumor growth trajectories
#> |  |- Datasets: ADSL, ADTR
#> |  |- Properties:
#> |  |  |- Bookmarkable: FALSE
#> |  |  L- Reportable: FALSE
#> |  L- Arguments:
#> |     |- kind (character)
#> |     |- picks_list (list)
#> |     |- period_months (numeric)
#> |     |- adsl_name (character)
#> |     |- adtr_name (character)
#> |     L- conf_level (numeric)
```
