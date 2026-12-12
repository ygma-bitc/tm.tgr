# Prepare longitudinal volumetric data for TGR analysis

Joins subject-level roles from `adsl` onto `adtr`, applies optional
population, parameter, and assessor filters, checks for duplicate time
points per subject, and derives `TIME_MONTHS` relative to subject
baseline together with `BASELINE_VOLUME`.

## Usage

``` r
prep_tgr_data(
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
)
```

## Arguments

- adsl:

  (`data.frame`) Subject-level dataset.

- adtr:

  (`data.frame`) Longitudinal tumor-volume dataset.

- arm_var:

  (`character(1)`) Treatment arm column in `adsl` (after
  [`standardize_adsl()`](https://ygma-bitc.github.io/tm.tgr/reference/standardize_adsl.md)).
  Defaults to `"TRT01A"`.

- volume_var:

  (`character(1)` or `NULL`) Numeric volume column in `adtr`. When
  `NULL`, defaults to `VOLUME` or `AVAL`.

- time_var:

  (`character(1)` or `NULL`) Time column in `adtr`. When `NULL`, uses
  the first available of `TIME_MONTHS`, `ADY`, or `ADT`.

- time_unit:

  (`character(1)`) Interpretation of `time_var`: `"auto"` (default),
  `"months"`, `"days"`, or `"date"`. Days and dates are converted to
  months using `30.4375` days/month.

- population_var:

  (`character(1)` or `NULL`) Optional population flag column in `adsl`
  (e.g. `"ITTFL"`, `"SAFFL"`).

- population_value:

  (`character(1)`) Flag value defining the analysis population when
  `population_var` is set. Defaults to `"Y"`.

- param_var:

  (`character(1)` or `NULL`) Optional parameter column in `adtr` (e.g.
  `"PARAMCD"`).

- param_value:

  (`character(1)` or `NULL`) Optional parameter value to retain when
  `param_var` is set.

- assessor_var:

  (`character(1)` or `NULL`) Optional assessor column in `adtr` (e.g.
  `"ASSESSOR"`, `"RATER"`).

- assessor_value:

  (`character(1)` or `NULL`) Optional assessor value to retain when
  `assessor_var` is set (e.g. `"BIRC"`, `"INV"`).

- baseline_var:

  (`character(1)` or `NULL`) Baseline flag column in `adtr` used first
  when present. Defaults to `"ABLFL"`.

- baseline_value:

  (`character(1)`) Flag value indicating baseline. Defaults to `"Y"`.

## Value

An object of class `"tgr_prep"`, a list containing:

- `data`: Prepared longitudinal `data.frame` with `USUBJID`, `TRT01A`,
  `VOLUME`, `TIME_MONTHS`, `BASELINE_VOLUME`, and preserved source
  columns.

- `subjects`: One-row-per-subject population `data.frame` with `USUBJID`
  and `TRT01A` (used for population denominator `N`).

- `meta`: Metadata list recording resolved columns, filters, and time
  unit.

- `empty`: Logical scalar indicating whether `data` has zero rows.

## Details

Subject baseline (time 0) is located using
`baseline_var == baseline_value` (default `ABLFL == "Y"`) when present
and non-missing for a subject; otherwise the earliest chronological
record with a non-missing `VOLUME` is used.

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
prep <- prep_tgr_data(
  adsl = syn$ADSL,
  adtr = syn$ADTR,
  param_var = "PARAMCD",
  param_value = "TVOL",
  assessor_var = "ASSESSOR",
  assessor_value = "BIRC"
)
head(prep$data)
#>    STUDYID              USUBJID PARAMCD              PARAM AVALU ASSESSOR
#> 1 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 2 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 3 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 4 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 5 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 6 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#>     AVISIT AVISITN ABLFL ADY        ADT  AVAL VOLUME  TRT01A TIME_MONTHS
#> 1 Baseline       0     Y   1 2024-03-12 32.49  32.49 Placebo    0.000000
#> 2  Month 3       1        98 2024-06-17 35.54  35.54 Placebo    3.186858
#> 3  Month 6       2       179 2024-09-06 38.92  38.92 Placebo    5.848049
#> 4  Month 9       3       274 2024-12-10 44.99  44.99 Placebo    8.969199
#> 5 Baseline       0     Y   1 2024-01-19 13.27  13.27 Placebo    0.000000
#> 6  Month 3       1        92 2024-04-19 13.30  13.30 Placebo    2.989733
#>   BASELINE_VOLUME
#> 1           32.49
#> 2           32.49
#> 3           32.49
#> 4           32.49
#> 5           13.27
#> 6           13.27
```
