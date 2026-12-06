test_that("standardize_adsl() requires USUBJID and maps alternate arm columns", {
  expect_error(
    standardize_adsl(data.frame(ARM = "A")),
    regexp = "USUBJID"
  )

  raw_arm <- data.frame(
    USUBJID = c("S1", "S1", "S2"),
    ARM = c("Placebo", "Placebo", "Active"),
    stringsAsFactors = FALSE
  )
  std_arm <- standardize_adsl(raw_arm)
  expect_equal(nrow(std_arm), 2L)
  expect_equal(std_arm$USUBJID, c("S1", "S2"))
  expect_equal(std_arm$TRT01A, c("Placebo", "Active"))
  expect_equal(std_arm$SAFFL, c("Y", "Y"))
  expect_equal(std_arm$ITTFL, c("Y", "Y"))

  raw_trtp <- data.frame(
    USUBJID = c("S1", "S2"),
    TRT01P = c("Arm 1", "Arm 2"),
    stringsAsFactors = FALSE
  )
  std_trtp <- standardize_adsl(raw_trtp)
  expect_equal(std_trtp$TRT01A, c("Arm 1", "Arm 2"))
})

test_that("standardize_adtr() maps volume column and requires USUBJID, volume, and time", {
  expect_error(
    standardize_adtr(data.frame(AVAL = 10, ADY = 1)),
    regexp = "USUBJID"
  )
  expect_error(
    standardize_adtr(data.frame(USUBJID = "S1", ADY = 1)),
    regexp = "volume column"
  )
  expect_error(
    standardize_adtr(data.frame(USUBJID = "S1", AVAL = 10)),
    regexp = "time column"
  )

  raw_vol <- data.frame(
    USUBJID = c("S1", "S1"),
    VOL3D = c(10.5, 12.0),
    SCAN_DAY = c(1, 91),
    stringsAsFactors = FALSE
  )
  std_vol <- standardize_adtr(raw_vol, volume_var = "VOL3D", time_var = "SCAN_DAY")
  expect_equal(std_vol$VOLUME, c(10.5, 12.0))
  expect_type(std_vol$USUBJID, "character")
})
