# Standardize longitudinal volumetric dataset (ADTR)

Harmonizes a longitudinal tumor-volume dataset into the `tm.tgr` role
contract. The name `adtr` is conventional; any long-format volume
dataset with `USUBJID`, a numeric volume column, and a time column is
accepted.

## Usage

``` r
standardize_adtr(adtr, volume_var = NULL, time_var = NULL)
```

## Arguments

- adtr:

  (`data.frame`) Longitudinal volume dataset containing `USUBJID`.

- volume_var:

  (`character(1)` or `NULL`) Name of the numeric volume column. When
  `NULL`, looks for `VOLUME` then `AVAL`.

- time_var:

  (`character(1)` or `NULL`) Name of the time column. When `NULL`,
  checks that at least one of `TIME_MONTHS`, `ADY`, or `ADT` is present.

## Value

A standardized `data.frame` with character `USUBJID`, numeric `VOLUME`,
and harmonized optional metadata columns when present.

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 6L, seed = 1L)
adtr_std <- standardize_adtr(syn$ADTR)
head(adtr_std)
#>    STUDYID              USUBJID PARAMCD              PARAM AVALU ASSESSOR
#> 1 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 2 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 3 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 4 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 5 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 6 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#>     AVISIT AVISITN ABLFL ADY        ADT  AVAL VOLUME
#> 1 Baseline       0     Y   1 2024-03-12 25.52  25.52
#> 2  Month 3       1        89 2024-06-08 28.08  28.08
#> 3  Month 6       2       187 2024-09-14 29.41  29.41
#> 4  Month 9       3       280 2024-12-16 34.37  34.37
#> 5 Month 12       4       368 2025-03-14 39.74  39.74
#> 6 Month 15       5       458 2025-06-12 46.16  46.16
```
