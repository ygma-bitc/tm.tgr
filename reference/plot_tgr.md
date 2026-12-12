# Plot subject-level volumetric tumor trajectories

Creates a static `ggplot2` spaghetti plot of raw tumor `VOLUME` against
`TIME_MONTHS` from subject baseline, colored by treatment arm
(`TRT01A`). Subjects with two or more finite volume records are drawn as
polylines with points; subjects with a single finite record are drawn as
points only. Can be called directly without Shiny. Use
[`plot_tgr_interactive()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr_interactive.md)
for an interactive `plotly` version with point-level visit hover
details.

## Usage

``` r
plot_tgr(
  prep,
  title = NULL,
  subtitle = NULL,
  x_label = "Time from baseline (months)",
  y_label = "Tumor volume"
)
```

## Arguments

- prep:

  (`tgr_prep` or `data.frame`) Prepared volumetric dataset from
  [`prep_tgr_data()`](https://ygma-bitc.github.io/tm.tgr/reference/prep_tgr_data.md)
  (or a `data.frame` with `USUBJID`, `TRT01A`, `VOLUME`, and
  `TIME_MONTHS`).

- title:

  (`character(1)` or `NULL`) Plot title. Defaults to
  `"Volumetric Tumor Trajectories"`.

- subtitle:

  (`character(1)` or `NULL`) Optional plot subtitle. When `NULL`,
  summarizes active parameter/assessor filters if present in
  `prep$meta`.

- x_label:

  (`character(1)`) X-axis label. Defaults to
  `"Time from baseline (months)"`.

- y_label:

  (`character(1)`) Y-axis label. Defaults to `"Tumor volume"`.

## Value

A
[`ggplot2::ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)
object.

## See also

[`plot_tgr_interactive()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr_interactive.md)

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
plot_tgr(prep)
```
