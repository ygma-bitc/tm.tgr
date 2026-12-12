# Changelog

## tm.tgr 0.1.0

- Initial release of `teal` modules and reusable builders for
  exploratory volumetric tumor growth rate (TGR).
- Role-based data standardization
  ([`standardize_adsl()`](https://ygma-bitc.github.io/tm.tgr/reference/standardize_adsl.md),
  [`standardize_adtr()`](https://ygma-bitc.github.io/tm.tgr/reference/standardize_adtr.md))
  and preparation
  ([`prep_tgr_data()`](https://ygma-bitc.github.io/tm.tgr/reference/prep_tgr_data.md)).
- Exploratory volumetric TGR estimator
  ([`estimate_subject_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/estimate_subject_tgr.md),
  [`summarize_arm_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/summarize_arm_tgr.md))
  using subject-level OLS on `log(VOLUME) ~ TIME_MONTHS` and arm-level
  arithmetic means with t confidence intervals.
- Non-Shiny output builders:
  [`build_tgr_table()`](https://ygma-bitc.github.io/tm.tgr/reference/build_tgr_table.md),
  [`default_tgr_footnotes()`](https://ygma-bitc.github.io/tm.tgr/reference/default_tgr_footnotes.md),
  static
  [`plot_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr.md)
  (`ggplot2`), and interactive
  [`plot_tgr_interactive()`](https://ygma-bitc.github.io/tm.tgr/reference/plot_tgr_interactive.md)
  ([`plotly::plot_ly()`](https://rdrr.io/pkg/plotly/man/plot_ly.html)
  with point-level visit hover details resolved from role-mapped
  metadata).
- [`make_synthetic_tgr_data()`](https://ygma-bitc.github.io/tm.tgr/reference/make_synthetic_tgr_data.md)
  for synthetic-only tests and examples.
- Dual `teal` modules
  [`tm_g_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_g_tgr.md)
  (interactive
  [`plotly::plot_ly()`](https://rdrr.io/pkg/plotly/man/plot_ly.html)
  volumetric trajectory plot) and
  [`tm_t_tgr()`](https://ygma-bitc.github.io/tm.tgr/reference/tm_t_tgr.md)
  (arm-level `rtables` TGR summary table) backed by a shared internal
  factory, public `teal.picks` encodings (passing `clip_fixed = TRUE`
  automatically when supported), and reproducible `Show R code` output,
  plus an example Shiny app under `inst/examples/app.R`.
