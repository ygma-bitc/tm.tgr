# Summarize subject-level TGR by treatment arm

Computes arm-level population count (`n_pop`), analyzable subject count
(`n_analyzable`), arithmetic mean of subject TGRs (`mean_tgr`), and a
two-sided t confidence interval (`ci_lower`, `ci_upper`) with
`df = n_analyzable - 1`.

## Usage

``` r
summarize_arm_tgr(
  subject_tgr,
  conf_level = 0.95,
  period_months = attr(subject_tgr, "period_months") %||% 6
)
```

## Arguments

- subject_tgr:

  (`tgr_subject` or `data.frame`) Output of
  [`estimate_subject_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/estimate_subject_tgr.md).

- conf_level:

  (`numeric(1)`) Two-sided confidence level strictly between `0` and
  `1`. Defaults to `0.95`.

- period_months:

  (`numeric(1)` or `NULL`) Reporting horizon in months; defaults to
  `attr(subject_tgr, "period_months")` or `6`.

## Value

A `data.frame` of class `c("tgr_arm_summary", "data.frame")` with one
row per treatment arm and columns `TRT01A`, `n_pop`, `n_analyzable`,
`mean_tgr`, `sd_tgr`, `se_tgr`, `df`, `ci_lower`, and `ci_upper`.

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
subj <- estimate_subject_tgr(prep, period_months = 6)
summarize_arm_tgr(subj)
#>            TRT01A n_pop n_analyzable  mean_tgr    sd_tgr   se_tgr df  ci_lower
#> 1         Placebo     8            8 13.769843 10.680864 3.776256  7  4.840417
#> 2 Investigational     8            8 -3.782024  6.903699 2.440826  7 -9.553661
#>    ci_upper
#> 1 22.699269
#> 2  1.989613
```
