# Default footnotes for volumetric TGR summary tables

Generates standardized, transparent footnotes describing the v1
exploratory TGR estimator, time horizon, baseline rule, active filters,
and exploratory non-surrogate caveats.

## Usage

``` r
default_tgr_footnotes(
  period_months = 6,
  conf_level = 0.95,
  assessor = NULL,
  param = NULL,
  population = NULL
)
```

## Arguments

- period_months:

  (`numeric(1)`) Reporting horizon in months (default `6`).

- conf_level:

  (`numeric(1)`) Two-sided confidence level (default `0.95`).

- assessor:

  (`character(1)` or `NULL`) Optional assessor filter label (e.g.
  `"BIRC"`, `"INV"`). Included as a footnote line when non-empty.

- param:

  (`character(1)` or `NULL`) Optional volume parameter filter label.
  Included as a footnote line when non-empty.

- population:

  (`character(1)` or `NULL`) Optional population flag column name.
  Included as a footnote line when non-empty.

## Value

A character vector of footnote strings.

## Examples

``` r
default_tgr_footnotes(period_months = 6, assessor = "BIRC")
#> [1] "Subject-level TGR is estimated via OLS on log(volume) vs. time in months (subjects with >= 2 positive volumes at distinct times) and reported as percent change per 6 months: (exp(beta * 6) - 1) * 100."      
#> [2] "Arm summary shows the arithmetic mean of subject TGRs with a 95% two-sided t confidence interval (df = n_analyzable - 1); not a longitudinal linear mixed-effects model. Non-estimable values are shown as NE."
#> [3] "Time 0 is defined as the subject baseline assessment (ABLFL == 'Y' when present; otherwise the earliest non-missing volume chronologically)."                                                                  
#> [4] "Assessor filter: BIRC."                                                                                                                                                                                        
#> [5] "Exploratory volumetric endpoint; not a validated clinical surrogate and not multiplicity-controlled."                                                                                                          
```
