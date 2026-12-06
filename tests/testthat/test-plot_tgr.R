test_that("plot_tgr() returns a ggplot for multi-visit, single-visit, and empty inputs", {
  fx <- make_exact_loglinear_fixture()
  prep <- prep_tgr_data(
    fx$ADSL,
    fx$ADTR,
    time_var = "TIME_MONTHS",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC"
  )

  p <- expect_silent(plot_tgr(prep))
  expect_s3_class(p, "ggplot")
  expect_no_warning(ggplot2::ggplot_build(p))

  # Single-observation subject only -> point layer, no line warning
  one_pt <- prep$data[prep$data$USUBJID == "S3", , drop = FALSE]
  p_single <- expect_silent(plot_tgr(one_pt))
  expect_s3_class(p_single, "ggplot")
  expect_no_warning(ggplot2::ggplot_build(p_single))

  # Empty filtered data
  empty_prep <- prep_tgr_data(
    fx$ADSL,
    fx$ADTR,
    time_var = "TIME_MONTHS",
    assessor_var = "ASSESSOR",
    assessor_value = "NONE"
  )
  p_empty <- expect_silent(plot_tgr(empty_prep))
  expect_s3_class(p_empty, "ggplot")
  expect_no_warning(ggplot2::ggplot_build(p_empty))
})

test_that("plot_tgr_interactive() returns a plotly widget with visit hovertext", {
  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 6L, seed = 7L)
  prep <- prep_tgr_data(
    syn$ADSL,
    syn$ADTR,
    time_var = "ADY",
    param_var = "PARAMCD",
    param_value = "TVOL",
    assessor_var = "ASSESSOR",
    assessor_value = "BIRC"
  )

  w <- expect_silent(plot_tgr_interactive(prep))
  expect_s3_class(w, "plotly")
  expect_s3_class(w, "htmlwidget")

  built <- plotly::plotly_build(w)
  marker_traces <- Filter(function(tr) identical(tr$mode, "markers"), built$x$data)
  expect_true(length(marker_traces) == 2L)

  hover_all <- unlist(lapply(marker_traces, `[[`, "text"), use.names = FALSE)
  expect_true(length(hover_all) == nrow(prep$data))
  expect_true(all(grepl("<b>Subject:</b>", hover_all, fixed = TRUE)))
  expect_true(all(grepl("<b>Visit:</b>", hover_all, fixed = TRUE)))
  expect_true(all(grepl("<b>Study Day:</b>", hover_all, fixed = TRUE)))
  expect_true(all(grepl("<b>Volume:</b>", hover_all, fixed = TRUE)))
  expect_true(all(grepl("<b>Assessor:</b> BIRC", hover_all, fixed = TRUE)))

  # Empty filtered data still returns a valid plotly object
  empty_prep <- prep_tgr_data(
    syn$ADSL,
    syn$ADTR,
    time_var = "ADY",
    assessor_var = "ASSESSOR",
    assessor_value = "NONE"
  )
  w_empty <- expect_silent(plot_tgr_interactive(empty_prep))
  expect_s3_class(w_empty, "plotly")
})

test_that("plot_tgr_interactive() resolves role-mapped assessor and parameter columns from prep$meta", {
  syn <- make_synthetic_tgr_data(design = "two_arm", n_per_arm = 4L, seed = 8L)
  adtr_custom <- syn$ADTR
  names(adtr_custom)[names(adtr_custom) == "ASSESSOR"] <- "RATER"
  names(adtr_custom)[names(adtr_custom) == "PARAMCD"] <- "MEASURE"
  adtr_custom$MEASURE <- "VOL3D"

  prep <- prep_tgr_data(
    syn$ADSL,
    adtr_custom,
    time_var = "ADY",
    param_var = "MEASURE",
    param_value = "VOL3D",
    assessor_var = "RATER",
    assessor_value = "INV"
  )

  w <- expect_silent(plot_tgr_interactive(prep))
  built <- plotly::plotly_build(w)
  marker_traces <- Filter(function(tr) identical(tr$mode, "markers"), built$x$data)
  hover_all <- unlist(lapply(marker_traces, `[[`, "text"), use.names = FALSE)

  expect_true(all(grepl("<b>Assessor:</b> INV", hover_all, fixed = TRUE)))
  expect_true(all(grepl("<b>Parameter:</b> VOL3D", hover_all, fixed = TRUE)))
})
