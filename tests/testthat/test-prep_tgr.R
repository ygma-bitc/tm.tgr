test_that("prep_tgr_data() derives TIME_MONTHS from ABLFL == 'Y' and falls back to earliest non-missing volume", {
  adsl <- data.frame(
    USUBJID = c("S1", "S2"),
    TRT01A = c("Arm A", "Arm A"),
    stringsAsFactors = FALSE
  )

  # S1 has ABLFL == 'Y' at day 10 (after a screening scan at day -5)
  # S2 has no ABLFL == 'Y', and day 1 has NA volume -> baseline falls back to day 31.4375
  adtr <- data.frame(
    USUBJID = c("S1", "S1", "S1", "S2", "S2", "S2"),
    ABLFL = c("", "Y", "", "", "", ""),
    ADY = c(-5, 10, 10 + 3 * 30.4375, 1, 31.4375, 31.4375 + 6 * 30.4375),
    AVAL = c(9, 10, 12, NA, 20, 24),
    stringsAsFactors = FALSE
  )

  prep <- prep_tgr_data(adsl, adtr, time_var = "ADY")
  expect_s3_class(prep, "tgr_prep")
  expect_false(prep$empty)

  s1 <- prep$data[prep$data$USUBJID == "S1", ]
  expect_equal(s1$TIME_MONTHS[s1$ABLFL == "Y"], 0)
  expect_equal(s1$TIME_MONTHS[[3L]], 3, tolerance = 1e-8)
  expect_equal(unique(s1$BASELINE_VOLUME), 10)

  s2 <- prep$data[prep$data$USUBJID == "S2", ]
  expect_equal(s2$TIME_MONTHS[[2L]], 0, tolerance = 1e-8)
  expect_equal(s2$TIME_MONTHS[[3L]], 6, tolerance = 1e-8)
  expect_equal(unique(s2$BASELINE_VOLUME), 20)
})

test_that("prep_tgr_data() filters population, param, and assessor, and handles Date times", {
  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, assessors = c("BIRC", "INV"), seed = 10L)

  prep <- prep_tgr_data(
    adsl = syn$ADSL,
    adtr = syn$ADTR,
    arm_var = "TRT01A",
    population_var = "SAFFL",
    volume_var = "AVAL",
    time_var = "ADT",
    param_var = "PARAMCD",
    param_value = "TVOL",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC"
  )

  expect_equal(nrow(prep$subjects), sum(syn$ADSL$SAFFL == "Y"))
  expect_true(all(prep$data$ASSESSOR == "BIRC"))
  expect_true(all(prep$data$PARAMCD == "TVOL"))
  expect_equal(prep$meta$time_unit, "date")
  expect_equal(prep$meta$assessor_value, "BIRC")
})

test_that("prep_tgr_data() errors on duplicate times per subject and handles empty filters", {
  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 5L, assessors = c("BIRC", "INV"), seed = 11L)

  # Unfiltered dual assessors produce duplicate times per subject
  expect_error(
    prep_tgr_data(syn$ADSL, syn$ADTR, time_var = "ADY"),
    regexp = "Duplicate time values"
  )

  empty_prep <- prep_tgr_data(
    syn$ADSL,
    syn$ADTR,
    time_var = "ADY",
    assessor_var = "ASSESSOR",
    assessor_value = "NONEXISTENT"
  )
  expect_true(empty_prep$empty)
  expect_equal(nrow(empty_prep$data), 0L)
  expect_equal(nrow(empty_prep$subjects), nrow(syn$ADSL))
})
