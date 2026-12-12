# Build an rtables volumetric TGR summary table

Creates a compact arm-level `rtables` summary table from the output of
[`summarize_arm_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/summarize_arm_tgr.md).
Can be called directly without Shiny.

## Usage

``` r
build_tgr_table(
  arm_summary,
  title = NULL,
  footnotes = NULL,
  period_months = NULL,
  conf_level = NULL,
  assessor = NULL
)
```

## Arguments

- arm_summary:

  (`tgr_arm_summary` or `data.frame`) Arm-level summary returned by
  [`summarize_arm_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/summarize_arm_tgr.md).

- title:

  (`character(1)` or `NULL`) Table title. Defaults to a title naming the
  reporting horizon in months.

- footnotes:

  (`character` or `NULL`) Table footer lines. When `NULL`, generated
  automatically via
  [`default_tgr_footnotes()`](https://ygma-bitc.github.io/tm.tgr/reference/default_tgr_footnotes.md).

- period_months:

  (`numeric(1)` or `NULL`) Reporting horizon in months; defaults to
  `attr(arm_summary, "period_months")` or `6`.

- conf_level:

  (`numeric(1)` or `NULL`) Two-sided confidence level; defaults to
  `attr(arm_summary, "conf_level")` or `0.95`.

- assessor:

  (`character(1)` or `NULL`) Optional assessor filter label for
  footnotes; defaults to `attr(arm_summary, "meta")$assessor_value`.

## Value

An `rtables` `VTableTree` object.

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
subj <- estimate_subject_tgr(prep, period_months = 6)
arm_sum <- summarize_arm_tgr(subj)
build_tgr_table(arm_sum)
#> Volumetric Tumor Growth Rate (% Change per 6 Months)
#> 
#> ——————————————————————————————————————————————————————————
#>                                Placebo     Investigational
#> ——————————————————————————————————————————————————————————
#> Subjects in population (N)        8               8       
#> Analyzable for TGR (n)            8               8       
#> Mean TGR (% per 6 months)       13.8            -3.8      
#> 95% CI (t-interval)          (4.8, 22.7)     (-9.6, 2.0)  
#> ——————————————————————————————————————————————————————————
#> 
#> Subject-level TGR is estimated via OLS on log(volume) vs. time in months (subjects with >= 2 positive volumes at distinct times) and reported as percent change per 6 months: (exp(beta * 6) - 1) * 100.
#> Arm summary shows the arithmetic mean of subject TGRs with a 95% two-sided t confidence interval (df = n_analyzable - 1); not a longitudinal linear mixed-effects model. Non-estimable values are shown as NE.
#> Time 0 is defined as the subject baseline assessment (ABLFL == 'Y' when present; otherwise the earliest non-missing volume chronologically).
#> Assessor filter: BIRC.
#> Exploratory volumetric endpoint; not a validated clinical surrogate and not multiplicity-controlled.
```
