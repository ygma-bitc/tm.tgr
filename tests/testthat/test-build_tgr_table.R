test_that("build_tgr_table() returns a VTableTree with arm columns and honest footnotes", {
  fx <- make_exact_loglinear_fixture()
  prep <- prep_tgr_data(
    fx$ADSL,
    fx$ADTR,
    time_var = "TIME_MONTHS",
    param_var = "PARAMCD",
    param_value = "TVOL",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC"
  )
  subj <- estimate_subject_tgr(prep, period_months = 6)
  arm_sum <- summarize_arm_tgr(subj)
  tbl <- build_tgr_table(arm_sum)

  expect_s4_class(tbl, "VTableTree")
  expect_equal(names(tbl), c("Arm A", "Arm B"))

  txt <- paste(capture.output(print(tbl)), collapse = "\n")
  expect_match(txt, "Subjects in population \\(N\\)")
  expect_match(txt, "Analyzable for TGR \\(n\\)")
  expect_match(txt, "Mean TGR \\(% per 6 months\\)")
  expect_match(txt, "95% CI \\(t-interval\\)")
  expect_match(txt, "Assessor filter: BIRC")
  expect_match(txt, "not a longitudinal linear mixed-effects model")
  expect_match(txt, "not a validated clinical surrogate")
})

test_that("build_tgr_table() handles empty arm summary without error", {
  empty_sum <- summarize_arm_tgr(
    data.frame(
      USUBJID = character(0),
      TRT01A = factor(character(0)),
      analyzable = logical(0),
      tgr_pct = numeric(0),
      stringsAsFactors = FALSE
    )
  )
  tbl <- build_tgr_table(empty_sum)
  expect_s4_class(tbl, "VTableTree")
  txt <- paste(capture.output(print(tbl)), collapse = "\n")
  expect_match(txt, "No analyzable data available")
})
