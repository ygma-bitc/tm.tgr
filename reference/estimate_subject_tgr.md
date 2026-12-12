# Estimate subject-level volumetric tumor growth rate (TGR)

Fits an exploratory subject-level ordinary least squares model
`log(VOLUME) ~ TIME_MONTHS` for every subject with at least two finite
positive volume observations (`VOLUME > 0`) at distinct time points, and
converts the monthly log-slope `beta` into percent volume change over
`period_months`: `(exp(beta * period_months) - 1) * 100`.

## Usage

``` r
estimate_subject_tgr(prep, period_months = 6)
```

## Arguments

- prep:

  (`tgr_prep` or `data.frame`) Prepared longitudinal dataset from
  [`prep_tgr_data()`](https://ygma-bitc.github.io/tm.tgr/reference/prep_tgr_data.md)
  (or a `data.frame` containing `USUBJID`, `TRT01A`, `VOLUME`, and
  `TIME_MONTHS`).

- period_months:

  (`numeric(1)`) Reporting horizon in months for percent volume change.
  Defaults to `6`.

## Value

A `data.frame` of class `c("tgr_subject", "data.frame")` with one row
per subject in `prep$subjects` and columns:

- `USUBJID`: Subject identifier.

- `TRT01A`: Treatment arm factor.

- `n_obs`: Number of finite positive volume observations used.

- `analyzable`: Logical flag (`TRUE` when `n_obs >= 2` with distinct
  times).

- `slope_log_per_month`: Estimated OLS slope on `log(VOLUME)` per month.

- `tgr_pct`: Estimated percent change in tumor volume per
  `period_months`.

## Details

Non-positive or missing volume rows are excluded prior to the log-linear
fit. Subjects with fewer than two remaining positive observations at
distinct times are retained in the output with `analyzable = FALSE` and
`NA` TGR so they remain counted in the population denominator `N` while
excluded from the arm mean.

Note: This v1 estimator is a transparent, dependency-light exploratory
summary and is **not** a longitudinal linear mixed-effects model
(reserved for a future extension such as `estimate_arm_tgr_lmm()`).

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
subj <- estimate_subject_tgr(prep, period_months = 6)
head(subj)
#>                USUBJID  TRT01A n_obs analyzable slope_log_per_month   tgr_pct
#> 1 MOCK-TGR-Placebo-001 Placebo     4       TRUE         0.036095925 24.181690
#> 2 MOCK-TGR-Placebo-002 Placebo     6       TRUE         0.010395464  6.435904
#> 3 MOCK-TGR-Placebo-003 Placebo     3       TRUE         0.036289101 24.325707
#> 4 MOCK-TGR-Placebo-004 Placebo     4       TRUE         0.003539491  2.146405
#> 5 MOCK-TGR-Placebo-005 Placebo     4       TRUE         0.043082556 29.498011
#> 6 MOCK-TGR-Placebo-006 Placebo     7       TRUE         0.012988992  8.105126
```
