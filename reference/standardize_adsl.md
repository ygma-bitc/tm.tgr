# Standardize subject-level dataset (ADSL)

Harmonizes subject identifier, treatment arm, and common population
flags into the role-based contract expected by `tm.tgr`. Alternate arm
column names (`ARM`, `TRT01P`, `ACTARM`) are mapped to `TRT01A` when
`TRT01A` is absent. Duplicate `USUBJID` rows are removed, keeping the
first record.

## Usage

``` r
standardize_adsl(adsl)
```

## Arguments

- adsl:

  (`data.frame`) Subject-level dataset containing at least `USUBJID`.

## Value

A standardized `data.frame` with one row per `USUBJID` and character
columns `STUDYID`, `USUBJID`, `TRT01A`, `SAFFL`, and `ITTFL`, preserving
all additional columns from `adsl`.

## Examples

``` r
syn <- make_synthetic_tgr_data(n_per_arm = 6L, seed = 1L)
adsl_std <- standardize_adsl(syn$ADSL)
head(adsl_std)
#>    STUDYID              USUBJID  TRT01A TRT01AN SAFFL ITTFL SEX AGE     TRTSDT
#> 1 MOCK-TGR MOCK-TGR-Placebo-001 Placebo       1     Y     Y   F  48 2024-03-12
#> 2 MOCK-TGR MOCK-TGR-Placebo-002 Placebo       1     Y     Y   M  48 2024-01-19
#> 3 MOCK-TGR MOCK-TGR-Placebo-003 Placebo       1     Y     Y   M  37 2024-02-23
#> 4 MOCK-TGR MOCK-TGR-Placebo-004 Placebo       1     Y     Y   F  34 2024-01-16
#> 5 MOCK-TGR MOCK-TGR-Placebo-005 Placebo       1     Y     Y   F  36 2024-02-18
#> 6 MOCK-TGR MOCK-TGR-Placebo-006 Placebo       1     Y     Y   F  42 2024-02-07
```
