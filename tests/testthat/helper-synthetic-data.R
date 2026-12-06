# Deterministic synthetic fixtures shared across tm.tgr tests

make_exact_loglinear_fixture <- function() {
  # Exact subject TGR_6 values:
  # S1 (Arm A): +20% per 6 months -> beta = log(1.20) / 6
  # S2 (Arm A): +10% per 6 months -> beta = log(1.10) / 6
  # S3 (Arm A): only 1 visit (excluded from mean, counted in N)
  # S4 (Arm B): -15% per 6 months -> beta = log(0.85) / 6
  # S5 (Arm B): -5%  per 6 months -> beta = log(0.95) / 6
  # S6 (Arm B): 1 positive + 1 zero + 1 negative volume (excluded from mean, counted in N)
  adsl <- data.frame(
    USUBJID = c("S1", "S2", "S3", "S4", "S5", "S6"),
    TRT01A = factor(c("Arm A", "Arm A", "Arm A", "Arm B", "Arm B", "Arm B"), levels = c("Arm A", "Arm B")),
    ITTFL = rep("Y", 6L),
    SAFFL = c("Y", "Y", "Y", "Y", "Y", "N"),
    stringsAsFactors = FALSE
  )

  t_grid <- c(0, 3, 6, 9)
  mk_subj <- function(id, tgr6, v0 = 10) {
    beta <- log1p(tgr6 / 100) / 6
    data.frame(
      USUBJID = id,
      PARAMCD = "TVOL",
      ASSESSOR = "BIRC",
      ABLFL = ifelse(t_grid == 0, "Y", ""),
      TIME_MONTHS = t_grid,
      AVAL = v0 * exp(beta * t_grid),
      stringsAsFactors = FALSE
    )
  }

  s3 <- data.frame(
    USUBJID = "S3",
    PARAMCD = "TVOL",
    ASSESSOR = "BIRC",
    ABLFL = "Y",
    TIME_MONTHS = 0,
    AVAL = 12,
    stringsAsFactors = FALSE
  )

  s6 <- data.frame(
    USUBJID = "S6",
    PARAMCD = "TVOL",
    ASSESSOR = "BIRC",
    ABLFL = c("Y", "", ""),
    TIME_MONTHS = c(0, 3, 6),
    AVAL = c(15, 0, -2),
    stringsAsFactors = FALSE
  )

  adtr <- rbind(
    mk_subj("S1", 20, v0 = 10),
    mk_subj("S2", 10, v0 = 20),
    s3,
    mk_subj("S4", -15, v0 = 25),
    mk_subj("S5", -5, v0 = 15),
    s6
  )
  rownames(adtr) <- NULL

  list(ADSL = adsl, ADTR = adtr)
}
