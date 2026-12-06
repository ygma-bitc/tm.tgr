# tm.tgr 0.0.0.9000

* Initial v1 development scaffold for `tm.tgr`.
* Added role-based data standardization (`standardize_adsl()`, `standardize_adtr()`) and preparation (`prep_tgr_data()`).
* Added v1 exploratory volumetric TGR estimator (`estimate_subject_tgr()`, `summarize_arm_tgr()`) using subject-level OLS on `log(VOLUME) ~ TIME_MONTHS` and arm-level arithmetic means with t confidence intervals.
* Added non-Shiny output builders: `build_tgr_table()`, `default_tgr_footnotes()`, static `plot_tgr()` (`ggplot2`), and interactive `plot_tgr_interactive()` (`plotly::plot_ly()` with point-level visit hover details resolved from role-mapped metadata).
* Added `make_synthetic_tgr_data()` for synthetic-only tests and examples.
* Added dual `teal` modules `tm_g_tgr()` (interactive `plotly::plot_ly()` volumetric trajectory plot) and `tm_t_tgr()` (arm-level `rtables` TGR summary table) backed by a shared internal factory, `teal.picks` encodings with dataset-prefix-free collapsed badges (`clip_fixed` / `tm.ttni`-style badge wrapper), and reproducible `Show R code` output, plus an example Shiny app under `inst/examples/app.R`.
