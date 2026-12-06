build_tgr_picks_list <- function(
  adsl_name,
  adtr_name,
  arm_var,
  volume_var,
  time_var,
  population_var = NULL,
  param_var = NULL,
  param_value = NULL,
  assessor_var = NULL,
  assessor_value = NULL
) {
  Filter(
    Negate(is.null),
    list(
      arm = as_var_pick(arm_var, dataname = adsl_name, allow_clear = FALSE, var_name = "arm_var"),
      volume = as_var_pick(volume_var, dataname = adtr_name, allow_clear = FALSE, var_name = "volume_var"),
      time = as_var_pick(time_var, dataname = adtr_name, allow_clear = FALSE, var_name = "time_var"),
      population = as_var_pick(population_var, dataname = adsl_name, allow_clear = TRUE, var_name = "population_var"),
      param = as_filter_pick(param_var, val = param_value, dataname = adtr_name, allow_clear = TRUE, var_name = "param_var"),
      assessor = as_filter_pick(assessor_var, val = assessor_value, dataname = adtr_name, allow_clear = TRUE, var_name = "assessor_var")
    )
  )
}

build_tgr_code_text <- function(
  kind = c("plot", "table"),
  adsl_name,
  adtr_name,
  arm_var,
  volume_var,
  time_var,
  population_var = NULL,
  param_var = NULL,
  param_value = NULL,
  assessor_var = NULL,
  assessor_value = NULL,
  period_months = 6,
  conf_level = 0.95
) {
  kind <- match.arg(kind)

  fmt_arg <- function(name, val) {
    if (is.null(val)) {
      return(NULL)
    }
    sprintf("  %s = %s", name, deparse(val, width.cutoff = 500L))
  }

  prep_args <- Filter(
    Negate(is.null),
    list(
      sprintf("  adsl = %s", adsl_name),
      sprintf("  adtr = %s", adtr_name),
      fmt_arg("arm_var", arm_var),
      fmt_arg("volume_var", volume_var),
      fmt_arg("time_var", time_var),
      fmt_arg("population_var", population_var),
      fmt_arg("param_var", param_var),
      fmt_arg("param_value", param_value),
      fmt_arg("assessor_var", assessor_var),
      fmt_arg("assessor_value", assessor_value)
    )
  )

  tail_lines <- if (identical(kind, "plot")) {
    c(
      "",
      "tgr_plot <- plot_tgr_interactive(prep)",
      "tgr_plot",
      "",
      "# Static ggplot2 figure for scripts or reports:",
      "# plot_tgr(prep)"
    )
  } else {
    c(
      "",
      sprintf("subject_tgr <- estimate_subject_tgr(prep, period_months = %s)", format(period_months, trim = TRUE)),
      sprintf(
        "arm_summary <- summarize_arm_tgr(subject_tgr, conf_level = %s, period_months = %s)",
        format(conf_level, trim = TRUE),
        format(period_months, trim = TRUE)
      ),
      "",
      "tgr_table <- build_tgr_table(arm_summary)",
      "tgr_table"
    )
  }

  paste(
    c(
      "library(tm.tgr)",
      "",
      "prep <- prep_tgr_data(",
      paste(prep_args, collapse = ",\n"),
      ")",
      tail_lines
    ),
    collapse = "\n"
  )
}

pick_block_ui <- function(ns, id, label, pick_obj) {
  if (is.null(pick_obj)) {
    return(NULL)
  }
  shiny::div(
    class = "mb-2",
    shiny::tags$label(label, class = "control-label"),
    tgr_pick_ui(ns = ns, input_id = id, pick_obj = pick_obj)
  )
}

ui_tgr_module <- function(
  id,
  kind = c("plot", "table"),
  picks_list,
  period_months = 6,
  pre_output = NULL,
  post_output = NULL
) {
  kind <- match.arg(kind)
  ns <- shiny::NS(id)

  output_ui <- if (identical(kind, "plot")) {
    plotly::plotlyOutput(ns("plot_out"), height = "560px")
  } else {
    teal.widgets::table_with_settings_ui(ns("table_out"))
  }

  period_ui <- if (identical(kind, "table")) {
    shiny::numericInput(
      inputId = ns("period_months"),
      label = "Reporting period (months)",
      value = period_months,
      min = 1,
      max = 60,
      step = 1
    )
  } else {
    NULL
  }

  teal.widgets::standard_layout(
    output = output_ui,
    encoding = shiny::tags$div(
      shiny::tags$label("Encodings", class = "text-primary"),
      pick_block_ui(ns, "arm", "Treatment arm", picks_list$arm),
      pick_block_ui(ns, "volume", "Tumor volume", picks_list$volume),
      pick_block_ui(ns, "time", "Time variable", picks_list$time),
      pick_block_ui(ns, "population", "Population flag (optional)", picks_list$population),
      pick_block_ui(ns, "param", "Volume parameter (optional)", picks_list$param),
      pick_block_ui(ns, "assessor", "Assessor (optional)", picks_list$assessor),
      period_ui,
      teal.widgets::verbatim_popup_ui(
        id = ns("rcode"),
        button_label = "Show R code"
      )
    ),
    pre_output = pre_output,
    post_output = post_output
  )
}

srv_tgr_module <- function(
  id,
  data,
  kind = c("plot", "table"),
  adsl_name,
  adtr_name,
  picks_list,
  period_months = 6,
  conf_level = 0.95
) {
  kind <- match.arg(kind)

  shiny::moduleServer(id, function(input, output, session) {
    selectors <- tgr_picks_srv(
      picks_list = picks_list,
      data = data,
      output = output
    )

    iv <- NULL
    if (identical(kind, "table")) {
      iv <- shinyvalidate::InputValidator$new()
      iv$add_rule("period_months", shinyvalidate::sv_required())
      iv$add_rule("period_months", function(val) {
        if (!is.numeric(val) || length(val) != 1L || !is.finite(val) || val <= 0) {
          "Reporting period must be a positive number."
        }
      })
      iv$enable()
    }

    period_r <- shiny::reactive({
      val <- input$period_months
      if (is.null(val)) period_months else as.numeric(val)
    })

    datasets_r <- shiny::reactive({
      req_data <- data()
      shiny::validate(
        shiny::need(adsl_name %in% names(req_data), sprintf("Dataset '%s' is missing.", adsl_name)),
        shiny::need(adtr_name %in% names(req_data), sprintf("Dataset '%s' is missing.", adtr_name))
      )
      list(
        adsl = req_data[[adsl_name]],
        adtr = req_data[[adtr_name]]
      )
    })

    selected_r <- shiny::reactive({
      arm_v <- extract_pick_var(selectors$arm())
      vol_v <- extract_pick_var(selectors$volume())
      time_v <- extract_pick_var(selectors$time())

      pop_v <- if (!is.null(selectors$population)) extract_pick_var(selectors$population()) else NULL
      param_v <- if (!is.null(selectors$param)) extract_pick_var(selectors$param()) else NULL
      param_val <- if (!is.null(selectors$param)) extract_pick_val(selectors$param()) else NULL
      assessor_v <- if (!is.null(selectors$assessor)) extract_pick_var(selectors$assessor()) else NULL
      assessor_val <- if (!is.null(selectors$assessor)) extract_pick_val(selectors$assessor()) else NULL

      list(
        arm_var = arm_v,
        volume_var = vol_v,
        time_var = time_v,
        population_var = pop_v,
        param_var = param_v,
        param_value = param_val,
        assessor_var = assessor_v,
        assessor_value = assessor_val
      )
    })

    prepped_r <- shiny::reactive({
      if (!is.null(iv)) {
        teal::validate_inputs(iv)
      }
      ds <- datasets_r()
      sel <- selected_r()

      shiny::validate(
        shiny::need(is_nonempty_string(sel$arm_var), "Select a treatment arm variable."),
        shiny::need(is_nonempty_string(sel$volume_var), "Select a numeric tumor volume variable."),
        shiny::need(is_nonempty_string(sel$time_var), "Select a time variable.")
      )

      tryCatch(
        prep_tgr_data(
          adsl = ds$adsl,
          adtr = ds$adtr,
          arm_var = sel$arm_var,
          volume_var = sel$volume_var,
          time_var = sel$time_var,
          population_var = sel$population_var,
          param_var = sel$param_var,
          param_value = sel$param_value,
          assessor_var = sel$assessor_var,
          assessor_value = sel$assessor_value
        ),
        error = function(e) {
          shiny::validate(shiny::need(FALSE, conditionMessage(e)))
        }
      )
    })

    source_code_r <- shiny::reactive({
      sel <- selected_r()
      build_tgr_code_text(
        kind = kind,
        adsl_name = adsl_name,
        adtr_name = adtr_name,
        arm_var = sel$arm_var,
        volume_var = sel$volume_var,
        time_var = sel$time_var,
        population_var = sel$population_var,
        param_var = sel$param_var,
        param_value = sel$param_value,
        assessor_var = sel$assessor_var,
        assessor_value = sel$assessor_value,
        period_months = if (identical(kind, "table")) period_r() else period_months,
        conf_level = conf_level
      )
    })

    rcode_title <- if (identical(kind, "plot")) {
      "Volumetric Tumor Trajectories - R Code"
    } else {
      "Volumetric TGR Summary Table - R Code"
    }

    teal.widgets::verbatim_popup_srv(
      id = "rcode",
      verbatim_content = source_code_r,
      title = rcode_title
    )

    if (identical(kind, "plot")) {
      plot_r <- shiny::reactive({
        plot_tgr(prepped_r())
      })

      plotly_r <- shiny::reactive({
        plot_tgr_interactive(prepped_r())
      })

      output$plot_out <- plotly::renderPlotly({
        plotly_r()
      })

      return(list(
        prepped_data = prepped_r,
        plot = plot_r,
        plotly = plotly_r,
        source_code = source_code_r
      ))
    }

    subject_tgr_r <- shiny::reactive({
      estimate_subject_tgr(prepped_r(), period_months = period_r())
    })

    arm_summary_r <- shiny::reactive({
      summarize_arm_tgr(subject_tgr_r(), conf_level = conf_level, period_months = period_r())
    })

    table_r <- shiny::reactive({
      build_tgr_table(arm_summary_r())
    })

    teal.widgets::table_with_settings_srv(
      id = "table_out",
      table_r = table_r
    )

    list(
      prepped_data = prepped_r,
      subject_tgr = subject_tgr_r,
      arm_summary = arm_summary_r,
      table = table_r,
      source_code = source_code_r
    )
  })
}

new_tgr_module <- function(
  kind = c("plot", "table"),
  label,
  adsl_name,
  adtr_name,
  arm_var,
  population_var = NULL,
  volume_var,
  time_var,
  param_var = NULL,
  param_value = NULL,
  assessor_var = NULL,
  assessor_value = NULL,
  period_months = 6,
  conf_level = 0.95,
  pre_output = NULL,
  post_output = NULL
) {
  kind <- match.arg(kind)
  checkmate::assert_string(label, min.chars = 1L)
  checkmate::assert_string(adsl_name, min.chars = 1L)
  checkmate::assert_string(adtr_name, min.chars = 1L)
  checkmate::assert_number(period_months, lower = .Machine$double.eps, finite = TRUE)
  checkmate::assert_number(conf_level, lower = .Machine$double.eps, upper = 1 - .Machine$double.eps, finite = TRUE)

  picks_list <- build_tgr_picks_list(
    adsl_name = adsl_name,
    adtr_name = adtr_name,
    arm_var = arm_var,
    volume_var = volume_var,
    time_var = time_var,
    population_var = population_var,
    param_var = param_var,
    param_value = param_value,
    assessor_var = assessor_var,
    assessor_value = assessor_value
  )

  datanames <- collect_picks_datanames(adsl_name, adtr_name, picks_list)

  teal::module(
    label = label,
    ui = ui_tgr_module,
    server = srv_tgr_module,
    ui_args = list(
      kind = kind,
      picks_list = picks_list,
      period_months = period_months,
      pre_output = pre_output,
      post_output = post_output
    ),
    server_args = list(
      kind = kind,
      adsl_name = adsl_name,
      adtr_name = adtr_name,
      picks_list = picks_list,
      period_months = period_months,
      conf_level = conf_level
    ),
    datanames = datanames
  )
}
