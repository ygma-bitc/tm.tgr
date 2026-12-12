## Test environments

* local macOS (aarch64-apple-darwin23), R 4.6.2 (2026-10-29), `R CMD check --as-cran`
* local Ubuntu 24.04.5 LTS (x86_64-pc-linux-gnu), R 4.6.2 (2026-10-29), `R CMD check --as-cran`

## R CMD check results

There was 1 NOTE:

* checking CRAN incoming feasibility ... NOTE

  Maintainer: Yaoguang Ma <ygma0929@gmail.com>

  New submission

  This is the first submission of tm.tgr.

There were no ERRORs or WARNINGs.

## Comments

The package name prefix `tm` means teal module (`tm_g_*`, `tm_t_*`). It is not an extension of the text-mining package tm.
