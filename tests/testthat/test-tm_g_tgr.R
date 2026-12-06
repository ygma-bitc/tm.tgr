test_that("make_synthetic_tgr_data() returns generic synthetic ADSL and ADTR", {
  two <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, seed = 1L)
  multi <- make_synthetic_tgr_data(design = "multi_arm", n_per_arm = 5L, seed = 1L)

  expect_named(two, c("ADSL", "ADTR"))
  expect_equal(levels(two$ADSL$TRT01A), c("Placebo", "Investigational"))
  expect_equal(levels(multi$ADSL$TRT01A), c("Arm A", "Arm B", "Arm C"))
  expect_true(all(c("USUBJID", "PARAMCD", "ASSESSOR", "ABLFL", "ADY", "ADT", "AVAL") %in% names(two$ADTR)))
  expect_true(all(c("BIRC", "INV") %in% two$ADTR$ASSESSOR))
  expect_true(all(two$ADTR$AVAL > 0))
})

test_that("clipped teal.picks badge hides dataset prefix while keeping tooltip and funnel", {
  skip_if_not_installed("teal.data")

  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 4L, seed = 3L)
  td <- teal.data::teal_data(ADSL = syn$ADSL, ADTR = syn$ADTR)

  p_arm <- as_var_pick("TRT01A", dataname = "ADSL", allow_clear = FALSE)
  r_arm <- teal.picks::resolver(p_arm, td)
  badge_arm <- format_clipped_badge(r_arm)
  html_arm <- as.character(badge_arm)
  expect_match(html_arm, "TRT01A", fixed = TRUE)
  expect_match(html_arm, "title=\"datasets: ADSL", fixed = TRUE)
  expect_false(grepl(">ADSL", html_arm, fixed = TRUE))

  p_asr <- as_filter_pick("ASSESSOR", val = "BIRC", dataname = "ADTR", allow_clear = TRUE)
  r_asr <- teal.picks::resolver(p_asr, td)
  badge_asr <- format_clipped_badge(r_asr)
  html_asr <- as.character(badge_asr)
  expect_match(html_asr, "ASSESSOR", fixed = TRUE)
  expect_match(html_asr, "<svg", fixed = TRUE)
  expect_false(grepl(">ADTR", html_asr, fixed = TRUE))
})

test_that("tm_g_tgr() returns a teal_module from character specs and teal.picks specs", {
  mod <- expect_silent(
    tm_g_tgr(
      label = "TGR Plot Smoke",
      arm_var = "TRT01A",
      population_var = c("ITTFL", "SAFFL"),
      volume_var = "AVAL",
      time_var = c("ADY", "ADT"),
      param_var = "PARAMCD",
      param_value = "TVOL",
      assessor_var = "ASSESSOR",
      assessor_value = "BIRC"
    )
  )

  expect_s3_class(mod, "teal_module")
  expect_equal(mod$label, "TGR Plot Smoke")
  expect_true(all(c("ADSL", "ADTR") %in% mod$datanames))

  p_arm <- teal.picks::picks(
    teal.picks::datasets(choices = "ADSL", selected = "ADSL", fixed = TRUE),
    teal.picks::variables(choices = "TRT01A", selected = "TRT01A", multiple = FALSE)
  )
  mod_picks <- expect_silent(
    tm_g_tgr(
      arm_var = p_arm,
      volume_var = "AVAL",
      time_var = "ADY"
    )
  )
  expect_s3_class(mod_picks, "teal_module")
})

test_that("tm_g_tgr() server computes interactive plotly, static ggplot, and R code", {
  skip_if_not_installed("teal.data")

  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 10L, seed = 42L)
  td <- teal.data::teal_data(ADSL = syn$ADSL, ADTR = syn$ADTR)

  mod <- tm_g_tgr(
    arm_var = "TRT01A",
    population_var = c("ITTFL", "SAFFL"),
    volume_var = "AVAL",
    time_var = "ADY",
    param_var = "PARAMCD",
    param_value = "TVOL",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC"
  )

  shiny::testServer(
    app = mod$server,
    args = c(
      list(id = "tgr_plot_test", data = shiny::reactive(td)),
      mod$server_args
    ),
    expr = {
      session$flushReact()

      res <- session$returned
      expect_s3_class(res$prepped_data(), "tgr_prep")
      expect_s3_class(res$plot(), "ggplot")
      expect_s3_class(res$plotly(), "plotly")
      expect_null(res$table)

      code <- res$source_code()
      expect_match(code, "prep_tgr_data")
      expect_match(code, "plot_tgr_interactive")
      expect_match(code, "assessor_value = \"BIRC\"")
      expect_false(grepl("build_tgr_table", code, fixed = TRUE))
    }
  )
})
