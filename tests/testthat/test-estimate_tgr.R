test_that("estimate_subject_tgr() recovers known log-linear TGR_6 and excludes non-positive or <2 obs", {
  fx <- make_exact_loglinear_fixture()
  prep <- prep_tgr_data(fx$ADSL, fx$ADTR, time_var = "TIME_MONTHS")
  subj <- estimate_subject_tgr(prep, period_months = 6)

  expect_s3_class(subj, "tgr_subject")
  expect_equal(nrow(subj), 6L)

  by_id <- stats::setNames(subj$tgr_pct, subj$USUBJID)
  anl_id <- stats::setNames(subj$analyzable, subj$USUBJID)

  expect_equal(unname(by_id["S1"]), 20, tolerance = 1e-8)
  expect_equal(unname(by_id["S2"]), 10, tolerance = 1e-8)
  expect_equal(unname(by_id["S4"]), -15, tolerance = 1e-8)
  expect_equal(unname(by_id["S5"]), -5, tolerance = 1e-8)

  # S3 (1 visit) and S6 (only 1 positive volume after dropping <= 0) excluded from TGR
  expect_false(unname(anl_id["S3"]))
  expect_false(unname(anl_id["S6"]))
  expect_true(is.na(by_id["S3"]))
  expect_true(is.na(by_id["S6"]))

  # Custom horizon (12 months): 1.2^2 - 1 = 44%
  subj12 <- estimate_subject_tgr(prep, period_months = 12)
  expect_equal(subj12$tgr_pct[subj12$USUBJID == "S1"], 44, tolerance = 1e-8)
})

test_that("summarize_arm_tgr() counts N vs n_analyzable and matches stats::t.test CI", {
  fx <- make_exact_loglinear_fixture()
  prep <- prep_tgr_data(fx$ADSL, fx$ADTR, time_var = "TIME_MONTHS")
  subj <- estimate_subject_tgr(prep, period_months = 6)
  arm_sum <- summarize_arm_tgr(subj, conf_level = 0.95)

  expect_s3_class(arm_sum, "tgr_arm_summary")
  expect_equal(as.character(arm_sum$TRT01A), c("Arm A", "Arm B"))
  expect_equal(arm_sum$n_pop, c(3L, 3L))
  expect_equal(arm_sum$n_analyzable, c(2L, 2L))
  expect_equal(arm_sum$mean_tgr, c(15, -10), tolerance = 1e-8)

  ci_a <- stats::t.test(c(20, 10), conf.level = 0.95)$conf.int
  expect_equal(arm_sum$ci_lower[[1L]], ci_a[[1L]], tolerance = 1e-8)
  expect_equal(arm_sum$ci_upper[[1L]], ci_a[[2L]], tolerance = 1e-8)

  # Single-arm dataset works cleanly
  one_arm <- subj[subj$TRT01A == "Arm A", , drop = FALSE]
  one_arm$TRT01A <- droplevels(one_arm$TRT01A)
  one_sum <- summarize_arm_tgr(one_arm)
  expect_equal(nrow(one_sum), 1L)
  expect_equal(one_sum$n_pop, 3L)
  expect_equal(one_sum$n_analyzable, 2L)
})
