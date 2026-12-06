# Thin launcher for the synthetic tm.tgr example application

if (requireNamespace("pkgload", quietly = TRUE) && file.exists("DESCRIPTION")) {
  pkgload::load_all(".", quiet = TRUE)
} else {
  library(tm.tgr)
}

source(file.path("inst", "examples", "app.R"), local = TRUE)$value
