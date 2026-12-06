test_that("tm_t_tgr() returns a teal_module with ADSL and ADTR datanames", {
  mod <- expect_silent(
    tm_t_tgr(
      label = "TGR Table Smoke",
      arm_var = "TRT01A",
      population_var = c("ITTFL", "SAFFL"),
      volume_var = "AVAL",
      time_var = c("ADY", "ADT"),
      param_var = "PARAMCD",
      param_value = "TVOL",
      assessor_var = "ASSESSOR",
      assessor_value = "BIRC",
      period_months = 6
    )
  )

  expect_s3_class(mod, "teal_module")
  expect_equal(mod$label, "TGR Table Smoke")
  expect_true(all(c("ADSL", "ADTR") %in% mod$datanames))
})

test_that("tm_t_tgr() server computes arm TGR table and reproducible R code on synthetic teal_data", {
  skip_if_not_installed("teal.data")

  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, seed = 42L)
  td <- teal.data::teal_data(ADSL = syn$ADSL, ADTR = syn$ADTR)

  mod <- tm_t_tgr(
    arm_var = "TRT01A",
    population_var = c("ITTFL", "SAFFL"),
    volume_var = "AVAL",
    time_var = "ADY",
    param_var = "PARAMCD",
    param_value = "TVOL",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC",
    period_months = 6
  )

  shiny::testServer(
    app = mod$server,
    args = c(
      list(id = "tgr_table_test", data = shiny::reactive(td)),
      mod$server_args
    ),
    expr = {
      session$setInputs(period_months = 6)
      session$flushReact()

      res <- session$returned
      expect_s3_class(res$prepped_data(), "tgr_prep")
      expect_s3_class(res$subject_tgr(), "tgr_subject")
      expect_s3_class(res$arm_summary(), "tgr_arm_summary")
      expect_s4_class(res$table(), "VTableTree")
      expect_null(res$plot)

      code <- res$source_code()
      expect_match(code, "prep_tgr_data")
      expect_match(code, "estimate_subject_tgr")
      expect_match(code, "build_tgr_table")
      expect_match(code, "assessor_value = \"BIRC\"")
      expect_false(grepl("plot_tgr", code, fixed = TRUE))
    }
  )
})
