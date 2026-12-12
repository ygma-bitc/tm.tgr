# Teal table module for volumetric tumor growth rate (TGR)

Interactive `teal` module displaying an arm-level `rtables` volumetric
TGR summary table with `teal.picks` encodings and reproducible
`Show R code` output. Use
[`tm_g_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_g_tgr.md)
for the companion interactive
[`plotly::plot_ly()`](https://rdrr.io/pkg/plotly/man/plot_ly.html)
volumetric trajectory plot module.

## Usage

``` r
tm_t_tgr(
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

- period_months:

  (`numeric(1)`) Default reporting horizon in months for percent change
  in volume. Defaults to `6`.

- conf_level:

  (`numeric(1)`) Two-sided confidence level strictly between `0` and `1`
  for the arm-level t confidence interval. Defaults to `0.95`.

- pre_output:

  (`shiny.tag` or `NULL`) Optional UI placed before outputs.

- post_output:

  (`shiny.tag` or `NULL`) Optional UI placed after outputs.

## Value

A `teal_module` object created by
[`teal::module()`](https://rdrr.io/pkg/teal/man/teal_modules.html).

## Details

The v1 estimator fits subject-level OLS on `log(VOLUME) ~ TIME_MONTHS`,
reports percent volume change per `period_months` (default `6`), and
summarizes treatment arms by arithmetic mean and two-sided t confidence
interval. This is an exploratory summary and not a longitudinal linear
mixed-effects model.

## See also

[`tm_g_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_g_tgr.md),
[`build_tgr_table()`](https://ygma-bitc.github.io/tm.tgr/reference/build_tgr_table.md)

## Examples

``` r
mod <- tm_t_tgr(
  arm_var = "TRT01A",
  population_var = c("ITTFL", "SAFFL"),
  volume_var = "AVAL",
  time_var = c("ADY", "ADT"),
  param_var = "PARAMCD",
  param_value = "TVOL",
  assessor_var = "ASSESSOR",
  assessor_value = "BIRC",
  period_months = 6
)
mod
#> |- Tumor growth rate table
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
