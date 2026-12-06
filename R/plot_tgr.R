escape_html <- function(x) {
  x <- as.character(x)
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

tgr_arm_palette <- function(arms) {
  base_cols <- c("#E64B35", "#00A087", "#3C5488", "#F39B7F", "#8491B4", "#91D1C2")
  n <- length(arms)
  if (n == 0L) {
    return(character(0))
  }
  cols <- rep_len(base_cols, n)
  stats::setNames(cols, arms)
}

prep_tgr_plot_data <- function(prep, title = NULL, subtitle = NULL) {
  prep <- normalize_tgr_input(prep)
  checkmate::assert_string(title, null.ok = TRUE)
  checkmate::assert_string(subtitle, null.ok = TRUE)

  meta <- prep$meta %||% list()
  resolved_title <- title %||% "Volumetric Tumor Trajectories"
  resolved_subtitle <- subtitle
  if (is.null(resolved_subtitle)) {
    bits <- character(0)
    if (is_nonempty_string(meta$param_value)) {
      bits <- c(bits, paste0("Parameter: ", meta$param_value))
    }
    if (is_nonempty_string(meta$assessor_value)) {
      bits <- c(bits, paste0("Assessor: ", meta$assessor_value))
    }
    if (length(bits) > 0L) {
      resolved_subtitle <- paste(bits, collapse = " | ")
    }
  }

  df <- prep$data
  keep <- is.finite(df$TIME_MONTHS) & is.finite(df$VOLUME) & !is.na(df$TRT01A)
  plot_df <- df[keep, , drop = FALSE]

  if (nrow(plot_df) > 0L) {
    plot_df <- plot_df[order(plot_df$TRT01A, plot_df$USUBJID, plot_df$TIME_MONTHS), , drop = FALSE]
    rownames(plot_df) <- NULL
    counts <- table(plot_df$USUBJID)
    multi_ids <- names(counts)[counts >= 2L]
    line_df <- plot_df[plot_df$USUBJID %in% multi_ids, , drop = FALSE]
  } else {
    line_df <- plot_df
  }

  list(
    plot_df = plot_df,
    line_df = line_df,
    title = resolved_title,
    subtitle = resolved_subtitle,
    meta = meta
  )
}

tgr_hover_text <- function(df, meta = list()) {
  n <- nrow(df)
  if (n == 0L) {
    return(character(0))
  }

  has_col <- function(nm) nm %in% names(df)
  has_avisit <- has_col("AVISIT")
  has_adt <- has_col("ADT")
  has_ady <- has_col("ADY")
  has_avalu <- has_col("AVALU")
  has_bl <- has_col("BASELINE_VOLUME")
  assessor_col <- if (is_nonempty_string(meta$assessor_var) && has_col(meta$assessor_var)) {
    meta$assessor_var
  } else {
    NULL
  }
  param_col <- if (is_nonempty_string(meta$param_var) && has_col(meta$param_var)) {
    meta$param_var
  } else {
    NULL
  }

  vapply(seq_len(n), function(i) {
    unit_suffix <- ""
    if (has_avalu) {
      u <- as.character(df$AVALU[[i]])
      if (!is.na(u) && nzchar(u)) {
        unit_suffix <- paste0(" ", escape_html(u))
      }
    }

    lines <- c(
      sprintf("<b>Subject:</b> %s", escape_html(df$USUBJID[[i]])),
      sprintf("<b>Arm:</b> %s", escape_html(df$TRT01A[[i]]))
    )

    if (has_avisit) {
      vis <- as.character(df$AVISIT[[i]])
      if (!is.na(vis) && nzchar(vis)) {
        lines <- c(lines, sprintf("<b>Visit:</b> %s", escape_html(vis)))
      }
    }

    if (has_adt && !is.na(df$ADT[[i]])) {
      lines <- c(lines, sprintf("<b>Assessment Date:</b> %s", escape_html(format(df$ADT[[i]]))))
    }

    if (has_ady && is.finite(df$ADY[[i]])) {
      lines <- c(lines, sprintf("<b>Study Day:</b> %s", format(df$ADY[[i]], trim = TRUE)))
    }

    lines <- c(
      lines,
      sprintf("<b>Time from baseline:</b> %.2f months", df$TIME_MONTHS[[i]]),
      sprintf("<b>Volume:</b> %.2f%s", df$VOLUME[[i]], unit_suffix)
    )

    if (has_bl && is.finite(df$BASELINE_VOLUME[[i]])) {
      bl <- df$BASELINE_VOLUME[[i]]
      if (bl > 0) {
        pct_chg <- (df$VOLUME[[i]] - bl) / bl * 100
        lines <- c(
          lines,
          sprintf("<b>Baseline volume:</b> %.2f%s (%+.1f%%)", bl, unit_suffix, pct_chg)
        )
      } else {
        lines <- c(lines, sprintf("<b>Baseline volume:</b> %.2f%s", bl, unit_suffix))
      }
    }

    if (!is.null(assessor_col)) {
      asr <- as.character(df[[assessor_col]][[i]])
      if (!is.na(asr) && nzchar(asr)) {
        lines <- c(lines, sprintf("<b>Assessor:</b> %s", escape_html(asr)))
      }
    }

    if (!is.null(param_col)) {
      prm <- as.character(df[[param_col]][[i]])
      if (!is.na(prm) && nzchar(prm)) {
        lines <- c(lines, sprintf("<b>Parameter:</b> %s", escape_html(prm)))
      }
    }

    paste(lines, collapse = "<br>")
  }, character(1L))
}

insert_subject_breaks <- function(df) {
  split_dfs <- split(df, df$USUBJID, drop = TRUE)
  na_row <- df[1L, , drop = FALSE]
  na_row$TIME_MONTHS <- NA_real_
  na_row$VOLUME <- NA_real_

  out <- vector("list", length(split_dfs) * 2L - 1L)
  for (i in seq_along(split_dfs)) {
    out[[2L * i - 1L]] <- split_dfs[[i]]
    if (i < length(split_dfs)) {
      out[[2L * i]] <- na_row
    }
  }
  do.call(rbind, out)
}

#' Plot subject-level volumetric tumor trajectories
#'
#' Creates a static `ggplot2` spaghetti plot of raw tumor `VOLUME` against
#' `TIME_MONTHS` from subject baseline, colored by treatment arm (`TRT01A`).
#' Subjects with two or more finite volume records are drawn as polylines with
#' points; subjects with a single finite record are drawn as points only. Can be
#' called directly without Shiny. Use [plot_tgr_interactive()] for an
#' interactive `plotly` version with point-level visit hover details.
#'
#' @param prep (`tgr_prep` or `data.frame`) Prepared volumetric dataset from
#'   [prep_tgr_data()] (or a `data.frame` with `USUBJID`, `TRT01A`, `VOLUME`,
#'   and `TIME_MONTHS`).
#' @param title (`character(1)` or `NULL`) Plot title. Defaults to
#'   `"Volumetric Tumor Trajectories"`.
#' @param subtitle (`character(1)` or `NULL`) Optional plot subtitle. When
#'   `NULL`, summarizes active parameter/assessor filters if present in
#'   `prep$meta`.
#' @param x_label (`character(1)`) X-axis label. Defaults to
#'   `"Time from baseline (months)"`.
#' @param y_label (`character(1)`) Y-axis label. Defaults to `"Tumor volume"`.
#'
#' @return A `ggplot2::ggplot` object.
#' @importFrom ggplot2 .data
#' @seealso [plot_tgr_interactive()]
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
#' plot_tgr(prep)
plot_tgr <- function(
  prep,
  title = NULL,
  subtitle = NULL,
  x_label = "Time from baseline (months)",
  y_label = "Tumor volume"
) {
  checkmate::assert_string(x_label)
  checkmate::assert_string(y_label)

  pd <- prep_tgr_plot_data(prep, title = title, subtitle = subtitle)
  plot_df <- pd$plot_df
  line_df <- pd$line_df

  if (nrow(plot_df) == 0L) {
    return(
      ggplot2::ggplot() +
        ggplot2::annotate(
          "text",
          x = 0,
          y = 0,
          label = "No volumetric observations available after filtering.",
          size = 4.2
        ) +
        ggplot2::theme_void() +
        ggplot2::labs(title = pd$title, subtitle = pd$subtitle)
    )
  }

  arms <- levels(as_arm_factor(plot_df$TRT01A, orig = plot_df$TRT01A))
  palette <- tgr_arm_palette(arms)

  p <- ggplot2::ggplot(
    plot_df,
    ggplot2::aes(
      x = .data$TIME_MONTHS,
      y = .data$VOLUME,
      group = .data$USUBJID,
      colour = .data$TRT01A
    )
  )

  if (nrow(line_df) > 0L) {
    p <- p + ggplot2::geom_line(data = line_df, alpha = 0.65, linewidth = 0.6)
  }

  p +
    ggplot2::geom_point(size = 1.6, alpha = 0.85) +
    ggplot2::scale_colour_manual(values = palette) +
    ggplot2::labs(
      title = pd$title,
      subtitle = pd$subtitle,
      x = x_label,
      y = y_label,
      colour = "Arm"
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(legend.position = "bottom")
}

#' Interactive plotly volumetric tumor trajectories with hover details
#'
#' Creates an interactive `plotly::plot_ly()` spaghetti plot sharing the same
#' data preparation, layout, and arm color palette as [plot_tgr()]. Hovering
#' over any scatter point displays subject identifier, treatment arm, visit
#' name, assessment date / study day, time from baseline, tumor volume, baseline
#' volume (% change), and role-mapped assessor and parameter values (resolved
#' from `prep$meta`) when available.
#'
#' @inheritParams plot_tgr
#'
#' @return A `plotly` (`htmlwidget`) object.
#' @seealso [plot_tgr()]
#' @export
#'
#' @examples
#' syn <- make_synthetic_tgr_data(n_per_arm = 8L, seed = 1L)
#' prep <- prep_tgr_data(syn$ADSL, syn$ADTR, assessor_var = "ASSESSOR", assessor_value = "BIRC")
#' plot_tgr_interactive(prep)
plot_tgr_interactive <- function(
  prep,
  title = NULL,
  subtitle = NULL,
  x_label = "Time from baseline (months)",
  y_label = "Tumor volume"
) {
  checkmate::assert_string(x_label)
  checkmate::assert_string(y_label)

  pd <- prep_tgr_plot_data(prep, title = title, subtitle = subtitle)
  plot_df <- pd$plot_df
  line_df <- pd$line_df

  title_html <- if (is_nonempty_string(pd$subtitle)) {
    paste0(
      escape_html(pd$title),
      "<br><sup>",
      escape_html(pd$subtitle),
      "</sup>"
    )
  } else {
    escape_html(pd$title)
  }

  if (nrow(plot_df) == 0L) {
    return(
      plotly::layout(
        plotly::plot_ly(),
        title = list(text = title_html),
        xaxis = list(visible = FALSE),
        yaxis = list(visible = FALSE),
        annotations = list(
          list(
            text = "No volumetric observations available after filtering.",
            x = 0.5,
            y = 0.5,
            xref = "paper",
            yref = "paper",
            showarrow = FALSE,
            font = list(size = 14)
          )
        )
      )
    )
  }

  plot_df$hover_text <- tgr_hover_text(plot_df, meta = pd$meta)
  arm_fac <- as_arm_factor(plot_df$TRT01A, orig = plot_df$TRT01A)
  arms <- levels(arm_fac)
  palette <- tgr_arm_palette(arms)

  p <- plotly::plot_ly()

  for (arm in arms) {
    col <- palette[[arm]]

    arm_lines <- line_df[as.character(line_df$TRT01A) == arm, , drop = FALSE]
    if (nrow(arm_lines) > 0L) {
      seg_df <- insert_subject_breaks(arm_lines)
      p <- plotly::add_trace(
        p,
        x = seg_df$TIME_MONTHS,
        y = seg_df$VOLUME,
        type = "scatter",
        mode = "lines",
        line = list(color = col, width = 1.5),
        opacity = 0.6,
        legendgroup = arm,
        name = arm,
        showlegend = FALSE,
        hoverinfo = "skip"
      )
    }

    arm_pts <- plot_df[as.character(plot_df$TRT01A) == arm, , drop = FALSE]
    p <- plotly::add_trace(
      p,
      x = arm_pts$TIME_MONTHS,
      y = arm_pts$VOLUME,
      type = "scatter",
      mode = "markers",
      marker = list(color = col, size = 6.5, opacity = 0.9),
      text = arm_pts$hover_text,
      hoverinfo = "text",
      legendgroup = arm,
      name = arm,
      showlegend = TRUE
    )
  }

  plotly::layout(
    p,
    title = list(text = title_html, x = 0.02, xanchor = "left"),
    xaxis = list(title = x_label, zeroline = TRUE, zerolinecolor = "#DDDDDD"),
    yaxis = list(title = y_label, zeroline = TRUE, zerolinecolor = "#DDDDDD"),
    legend = list(orientation = "h", x = 0.5, xanchor = "center", y = -0.18, title = list(text = "Arm")),
    hovermode = "closest",
    margin = list(t = 70, b = 80)
  )
}
