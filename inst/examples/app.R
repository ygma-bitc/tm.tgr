# Synthetic-only example teal application for tm.tgr

suppressPackageStartupMessages({
  library(shiny)
  library(teal)
  library(teal.data)
  library(tm.tgr)
})

syn <- make_synthetic_tgr_data(
  design = "two_arm",
  n_per_arm = 20L,
  assessors = c("BIRC", "INV"),
  seed = 20261206L
)

app_data <- teal.data::teal_data(
  ADSL = syn$ADSL,
  ADTR = syn$ADTR,
  code = c(
    "library(tm.tgr)",
    "syn <- make_synthetic_tgr_data(design = 'two_arm', n_per_arm = 20L, assessors = c('BIRC', 'INV'), seed = 20261206L)",
    "ADSL <- syn$ADSL",
    "ADTR <- syn$ADTR"
  )
)

common_args <- list(
  adsl_name = "ADSL",
  adtr_name = "ADTR",
  arm_var = "TRT01A",
  population_var = c("ITTFL", "SAFFL"),
  volume_var = "AVAL",
  time_var = c("ADY", "ADT"),
  param_var = "PARAMCD",
  param_value = "TVOL",
  assessor_var = "ASSESSOR",
  assessor_value = "BIRC"
)

app <- teal::init(
  data = app_data,
  modules = teal::modules(
    do.call(tm_g_tgr, c(list(label = "Tumor growth trajectories"), common_args)),
    do.call(tm_t_tgr, c(list(label = "Tumor growth rate table", period_months = 6), common_args))
  )
)

shiny::shinyApp(ui = app$ui, server = app$server)
