# Checks the R port of the differentiated tests against Python.
# Run from the packages folder:  Rscript R/test_cases_differentiated.R
if (!requireNamespace("cournotsphere", quietly = TRUE)) {
  source("R/cournotsphere/R/cournotsphere.R"); source("R/cournotsphere/R/differentiated.R")
} else library(cournotsphere)
x <- read.csv("test_cases_differentiated.csv")
rel <- function(a, b) max(abs(a - b) / pmax(abs(b), 1e-8))
for (i in seq_len(nrow(x))) {
  r <- x[i, ]
  c <- conduct_index(r$hhi, r$mean_markdown, r$psi, n = r$n, a_bound = r$a_bound)
  v <- revenue_share_test(r$hhi, r$n, r$sigma, r$epsilon, r$cost_ratio)
  stopifnot(rel(min_share_spread(r$hhi, r$n), r$x_spread) < 1e-8,
            rel(c$y, r$x_y) < 1e-8, rel(c$min_spread, r$x_minspread) < 1e-8,
            as.integer(c$a_above_bound) == r$x_above,
            rel(v$cap, r$x_cap) < 1e-8, as.integer(v$reject) == r$x_reject,
            is.na(v$ceiling) == is.na(r$x_ceiling))
}
G <- data.frame(n = c(2, 2), t = c(3, 3), h = c(.5, .5), A = c(1.2, 1.2))
M <- matrix(c(4, 1, .5, .5, 1, 4, .5, .5, .5, .5, 4, 1, .5, .5, 1, 4), 4)
stopifnot(rel(group_hhi_bounds(G)$upper, 133 / 450) < 1e-9,
          rel(group_hhi_bounds(G, c(.59, .41))$upper, 0.29027777777777775) < 1e-9,
          rel(polytope_hhi_bounds(M, rep(1.7, 4))$upper, 133 / 450) < 1e-9,
          rel(min_cost_range(.29, 1, M)$range, .6) < 1e-9,
          rel(max_wedge_gap(.29, c(.5, .5), c(2, 2), .8), .064) < 1e-9)
cat("cournotsphere differentiated (R): all", nrow(x), "test cases and the four-brand example match\n")
