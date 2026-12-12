muffle_picks_delayed <- function(expr) {
  withCallingHandlers(
    expr,
    picks_delayed = function(w) invokeRestart("muffleWarning"),
    pick_delayed = function(w) invokeRestart("muffleWarning")
  )
}

picks_supports_clip_fixed <- function() {
  "clip_fixed" %in% names(formals(teal.picks::picks_srv))
}

fixed_dataset_pick <- function(dataname) {
  teal.picks::datasets(
    choices = dataname,
    selected = dataname,
    fixed = TRUE
  )
}

as_var_pick <- function(x, dataname, allow_clear = FALSE, var_name = deparse(substitute(x))) {
  if (is.null(x)) {
    return(NULL)
  }
  if (inherits(x, "picks") || inherits(x, "pick")) {
    out <- muffle_picks_delayed(
      teal.picks::ensure_picks_datasets(datasets = fixed_dataset_pick(dataname), x = x)
    )
    teal.picks::assert_picks(out, datasets = TRUE, variables = TRUE, .var.name = var_name)
    return(out)
  }
  checkmate::assert_character(x, min.len = 1L, any.missing = FALSE, min.chars = 1L, .var.name = var_name)
  choices <- unname(x)
  muffle_picks_delayed(
    teal.picks::picks(
      fixed_dataset_pick(dataname),
      teal.picks::variables(
        choices = choices,
        selected = choices[[1L]],
        multiple = FALSE,
        fixed = (length(choices) == 1L && !isTRUE(allow_clear)),
        `allow-clear` = isTRUE(allow_clear)
      )
    )
  )
}

as_filter_pick <- function(
  var,
  val = NULL,
  dataname,
  allow_clear = TRUE,
  var_name = deparse(substitute(var))
) {
  if (is.null(var)) {
    return(NULL)
  }
  if (inherits(var, "picks") || inherits(var, "pick")) {
    out <- muffle_picks_delayed(
      teal.picks::ensure_picks_datasets(datasets = fixed_dataset_pick(dataname), x = var)
    )
    teal.picks::assert_picks(out, datasets = TRUE, variables = TRUE, .var.name = var_name)
    return(out)
  }
  checkmate::assert_character(var, min.len = 1L, any.missing = FALSE, min.chars = 1L, .var.name = var_name)
  checkmate::assert_string(val, min.chars = 1L, null.ok = TRUE)

  var_choices <- unname(var)
  val_selected <- if (is_nonempty_string(val)) val else NULL

  muffle_picks_delayed(
    teal.picks::picks(
      fixed_dataset_pick(dataname),
      teal.picks::variables(
        choices = var_choices,
        selected = var_choices[[1L]],
        multiple = FALSE,
        fixed = (length(var_choices) == 1L)
      ),
      teal.picks::values(
        choices = function(x) !is.na(x),
        selected = val_selected,
        multiple = FALSE,
        `allow-clear` = isTRUE(allow_clear)
      )
    )
  )
}

extract_pick_var <- function(resolved) {
  if (is.null(resolved) || is.null(resolved$variables)) {
    return(NULL)
  }
  sel <- resolved$variables$selected
  if (length(sel) >= 1L && is_nonempty_string(as.character(sel[[1L]]))) {
    as.character(sel[[1L]])
  } else {
    NULL
  }
}

extract_pick_val <- function(resolved) {
  if (is.null(resolved) || is.null(resolved$values)) {
    return(NULL)
  }
  sel <- resolved$values$selected
  if (length(sel) >= 1L && is_nonempty_string(as.character(sel[[1L]]))) {
    as.character(sel[[1L]])
  } else {
    NULL
  }
}

collect_picks_datanames <- function(adsl_name, adtr_name, picks_list) {
  non_null <- Filter(Negate(is.null), picks_list)
  extra <- if (length(non_null) > 0L) {
    tryCatch(
      do.call(teal.picks::picks_datanames, unname(non_null)),
      error = function(e) character(0)
    )
  } else {
    character(0)
  }
  unique(c(adsl_name, adtr_name, extra))
}

tgr_pick_ui <- function(ns, input_id, pick_obj) {
  teal.picks::picks_ui(id = ns(input_id), picks = pick_obj)
}

tgr_picks_srv <- function(picks_list, data) {
  if (picks_supports_clip_fixed()) {
    return(
      teal.picks::picks_srv(
        id = "",
        picks = picks_list,
        data = data,
        clip_fixed = TRUE
      )
    )
  }
  teal.picks::picks_srv(
    id = "",
    picks = picks_list,
    data = data
  )
}
