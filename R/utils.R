DAYS_PER_MONTH <- 30.4375

`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

is_nonempty_string <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
}

assert_required_cols <- function(df, cols, df_name = deparse(substitute(df))) {
  checkmate::assert_data_frame(df, .var.name = df_name)
  missing_cols <- setdiff(cols, names(df))
  if (length(missing_cols) > 0L) {
    stop(
      sprintf(
        "`%s` is missing required column(s): %s.",
        df_name,
        paste(missing_cols, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  invisible(TRUE)
}

col_or <- function(df, col, default) {
  if (col %in% names(df)) {
    return(df[[col]])
  }
  if (length(default) == nrow(df)) {
    default
  } else {
    rep(default, length.out = nrow(df))
  }
}

to_date <- function(x) {
  if (inherits(x, "Date")) {
    return(x)
  }
  if (inherits(x, "POSIXt")) {
    return(as.Date(x))
  }
  if (is.factor(x)) {
    x <- as.character(x)
  }
  if (is.character(x)) {
    parsed <- suppressWarnings(as.Date(x))
    return(parsed)
  }
  stop("Cannot coerce time column to Date.", call. = FALSE)
}

as_arm_factor <- function(x, orig = NULL) {
  if (is.factor(orig)) {
    lvls <- levels(orig)
    present <- unique(as.character(x[!is.na(x)]))
    keep_lvls <- c(lvls[lvls %in% present], setdiff(present, lvls))
    return(factor(as.character(x), levels = keep_lvls))
  }
  if (is.factor(x)) {
    return(droplevels(x))
  }
  chr <- as.character(x)
  lvls <- sort(unique(chr[!is.na(chr)]))
  factor(chr, levels = lvls)
}
