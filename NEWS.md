# tm.tgr 0.1.0

* Initial release of `teal` modules and reusable builders for exploratory volumetric tumor growth rate (TGR).
* Role-based data standardization (`standardize_adsl()`, `standardize_adtr()`) and preparation (`prep_tgr_data()`).
* Exploratory volumetric TGR estimator (`estimate_subject_tgr()`, `summarize_arm_tgr()`) using subject-level OLS on `log(VOLUME) ~ TIME_MONTHS` and arm-level arithmetic means with t confidence intervals.
* Non-Shiny output builders: `build_tgr_table()`, `default_tgr_footnotes()`, static `plot_tgr()` (`ggplot2`), and interactive `plot_tgr_interactive()` (`plotly::plot_ly()` with point-level visit hover details resolved from role-mapped metadata).
* `make_synthetic_tgr_data()` for synthetic-only tests and examples.
* Dual `teal` modules `tm_g_tgr()` (interactive `plotly::plot_ly()` volumetric trajectory plot) and `tm_t_tgr()` (arm-level `rtables` TGR summary table) backed by a shared internal factory, public `teal.picks` encodings (passing `clip_fixed = TRUE` automatically when supported), and reproducible `Show R code` output, plus an example Shiny app under `inst/examples/app.R`.
