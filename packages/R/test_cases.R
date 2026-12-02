# Checks the R port against the Python results in packages/test_cases.csv.
# Run from the packages folder:  Rscript R/test_cases.R
args <- commandArgs(trailingOnly = TRUE)
csv <- if (length(args)) args[1] else "test_cases.csv"
if (!requireNamespace("cournotsphere", quietly = TRUE)) {
  source("R/cournotsphere/R/cournotsphere.R")
} else library(cournotsphere)
x <- read.csv(csv)
f <- floor_test(x$hhi, x$elasticity, x$cost_ratio)
b <- band_test(x$price, x$quantity, x$hhi, x$n, x$cost_low, x$cost_high, slope = x$slope,
               d = x$d, tol = x$tol)
b0 <- band_test(x$price, x$quantity, x$hhi, x$n, x$cost_low, x$cost_high, slope = x$slope,
                d = x$d, tol = x$tol, use_hhi = FALSE)
rc <- c(fail = 1, unresolved = 2, certified = 3)
dc <- c("more competitive" = 1, "less competitive" = 2, both = 3, undetermined = 4)
rel <- function(a, b) max(abs(a - b) / pmax(abs(b), 1e-8))
stopifnot(rel(f$bound, x$x_bound) < 1e-8, rel(f$required_elasticity, x$x_reqelast) < 1e-8,
          all(as.integer(f$reject) == x$x_reject),
          all(rc[b$result] == x$x_result), all(rc[b0$result] == x$x_result_nohhi),
          all(is.na(b$direction) == is.na(x$x_direction)),
          all(dc[b$direction[!is.na(b$direction)]] == x$x_direction[!is.na(x$x_direction)]),
          rel(b$min_gain, x$x_mingain) < 1e-6, rel(b$max_gain, x$x_maxgain) < 1e-6)
g <- min_cost_gap(x$quantity, x$hhi, x$n, x$slope, x$d)
stopifnot(rel(g$gap, x$x_gap) < 1e-6, rel(g$simple_bound, x$x_gapbound) < 1e-8)
cat("cournotsphere (R): all", nrow(x), "test cases match\n")
