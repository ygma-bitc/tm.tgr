# Generate synthetic ADSL and longitudinal volumetric ADTR datasets

Creates fully synthetic subject-level (`ADSL`) and longitudinal
tumor-volume (`ADTR`) datasets for examples, interactive app demos, and
unit tests. No clinical study data or sponsor-specific parameter codes
are used.

## Usage

``` r
make_synthetic_tgr_data(
  design = c("two_arm", "multi_arm"),
  n_per_arm = 20L,
  assessors = c("BIRC", "INV"),
  seed = 20261206L
)
```

## Arguments

- design:

  (`character(1)`) Study design: `"two_arm"` (`Placebo`,
  `Investigational`) or `"multi_arm"` (`Arm A`, `Arm B`, `Arm C`).

- n_per_arm:

  (`integer(1)`) Number of synthetic subjects per arm (minimum `3L`).
  Defaults to `20L`.

- assessors:

  (`character`) Assessor levels to simulate per subject and visit (e.g.
  `c("BIRC", "INV")`). Defaults to `c("BIRC", "INV")`.

- seed:

  (`integer(1)`) Random seed for reproducibility.

## Value

A named list with two `data.frame` elements:

- `ADSL`: Subject-level data (`STUDYID`, `USUBJID`, `TRT01A`, `SAFFL`,
  `ITTFL`, `SEX`, `AGE`, `TRTSDT`).

- `ADTR`: Longitudinal volumetric records (`STUDYID`, `USUBJID`,
  `PARAMCD`, `PARAM`, `AVALU`, `ASSESSOR`, `AVISIT`, `AVISITN`, `ABLFL`,
  `ADY`, `ADT`, `AVAL`).

## Examples

``` r
syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, seed = 42L)
names(syn)
#> [1] "ADSL" "ADTR"
head(syn$ADTR)
#>    STUDYID              USUBJID PARAMCD              PARAM AVALU ASSESSOR
#> 1 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 2 MOCK-TGR MOCK-TGR-Placebo-001    TVOL Tumor Volume (cm3)   cm3      INV
#> 3 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 4 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 5 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#> 6 MOCK-TGR MOCK-TGR-Placebo-002    TVOL Tumor Volume (cm3)   cm3     BIRC
#>     AVISIT AVISITN ABLFL ADY        ADT  AVAL
#> 1 Baseline       0     Y   1 2024-03-04  7.99
#> 2 Baseline       0     Y   1 2024-03-04  7.12
#> 3 Baseline       0     Y   1 2024-02-21 19.04
#> 4  Month 3       1        94 2024-05-24 19.75
#> 5  Month 6       2       190 2024-08-28 23.19
#> 6  Month 9       3       280 2024-11-26 23.28
```
