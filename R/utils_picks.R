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

pick_slot_label <- function(slot) {
  if (is.null(slot) || length(slot$selected) == 0L) {
    return("~")
  }
  sel <- as.character(slot$selected)
  sel <- sel[!is.na(sel) & nzchar(sel)]
  if (length(sel) > 0L) paste(sel, collapse = ", ") else "~"
}

funnel_icon_svg <- function() {
  shiny::HTML(
    paste0(
      '<svg xmlns="http://www.w3.org/2000/svg" width="1em" height="1em" ',
      'fill="currentColor" viewBox="0 0 16 16" style="vertical-align:-0.125em;margin-left:0.25em;">',
      '<path d="M1.5 1.5A.5.5 0 0 1 2 1h12a.5.5 0 0 1 .5.5v2a.5.5 0 0 1-.128.334L10 8.692V13.5a.5.5 0 0 1-.342.474l-3 1A.5.5 0 0 1 6 14.5V8.692L1.628 3.834A.5.5 0 0 1 1.5 3.5zm1 .5v1.308l4.372 4.858A.5.5 0 0 1 7 8.5v5.306l2-.666V8.5a.5.5 0 0 1 .128-.334L13.5 3.308V2z"/>',
      "</svg>"
    )
  )
}

# Mirrors forked teal.picks `clip_fixed = TRUE` (fix/dataset-prefix-only-summary):
# hides fixed dataset prefix from the collapsed badge while keeping datasets/variables
# in the hover tooltip and retaining the funnel indicator when values are filtered.
format_clipped_badge <- function(resolved) {
  dataset_txt <- pick_slot_label(resolved$datasets)
  variable_txt <- pick_slot_label(resolved$variables)
  tooltip <- sprintf("datasets: %s\nvariables: %s", dataset_txt, variable_txt)

  val_slot <- resolved$values
  show_funnel <- !is.null(val_slot) && !setequal(val_slot$choices, val_slot$selected)

  content <- if (show_funnel) {
    shiny::tagList(variable_txt, funnel_icon_svg())
  } else {
    variable_txt
  }

  shiny::tags$span(title = tooltip, content)
}

tgr_pick_ui <- function(ns, input_id, pick_obj) {
  if (picks_supports_clip_fixed()) {
    return(teal.picks::picks_ui(id = ns(input_id), picks = pick_obj))
  }

  fixed <- all(vapply(pick_obj, teal.picks::is_pick_fixed, logical(1L)))
  label_id <- ns(paste0(input_id, "_badge"))
  badge_fn <- utils::getFromNamespace(
    if (isTRUE(fixed)) "badge_fixed" else "badge_dropdown",
    "teal.picks"
  )

  teal.picks::picks_ui(
    id = ns(input_id),
    picks = pick_obj,
    container = function(content, id, label) {
      badge_fn(
        id = id,
        label = shiny::uiOutput(label_id, inline = TRUE),
        content = content
      )
    }
  )
}

tgr_picks_srv <- function(picks_list, data, output) {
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

  selectors <- teal.picks::picks_srv(
    id = "",
    picks = picks_list,
    data = data
  )

  for (nm in names(picks_list)) {
    local({
      pick_name <- nm
      output[[paste0(pick_name, "_badge")]] <- shiny::renderUI({
        format_clipped_badge(selectors[[pick_name]]())
      })
    })
  }

  selectors
}
