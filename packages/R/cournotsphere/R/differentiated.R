# Differentiated products and labor markets. Same calculations and conventions as the
# Python module cournotsphere.differentiated; see its docstrings and the package README.

.cap_ceiling <- function(b) {
  if (b >= 1) return(1)
  m <- floor(1 / b + 1e-12)
  m * b^2 + (1 - m * b)^2
}

group_params <- function(intercept, g, h, d, cost_floor, quantity) {
  if (quantity <= 0) stop("quantity must be positive")
  c(t = g + h + 2 * d, A = (intercept - g * quantity - cost_floor) / quantity)
}

.group_f <- function(S, n, t, h, A) {
  if (S <= 1e-10) return(0)
  b <- (A - h * S) / t
  if (b <= 0) return(NaN)
  j <- min(n, floor(S / b + 1e-12))
  rest <- if (j < n) S - j * b else 0
  j * b^2 + max(rest, 0)^2
}

# groups: data frame or matrix with columns n, t, h, A (one row per group)
group_hhi_bounds <- function(groups, shares = NULL) {
  G <- as.data.frame(groups)
  names(G) <- c("n", "t", "h", "A")
  if (any(G$n < 1 | G$n != round(G$n) | G$t <= 0 | G$h < 0 | G$A <= 0))
    stop("each group needs integer n>=1, t>0, h>=0, A>0")
  U <- G$n * G$A / (G$t + G$n * G$h)
  K <- nrow(G)
  f <- function(S) sum(vapply(seq_len(K), function(k)
    .group_f(S[k], G$n[k], G$t[k], G$h[k], G$A[k]), 0))
  if (!is.null(shares)) {
    if (abs(sum(shares) - 1) > 1e-8 || min(shares) < 0)
      stop("group shares must be nonnegative and sum to one")
    if (any(shares > U + 1e-12))
      return(list(lower = NA, upper = NA, feasible = FALSE, capacity = U))
    return(list(lower = sum(shares^2 / G$n), upper = f(shares), feasible = TRUE, capacity = U))
  }
  if (sum(U) < 1 - 1e-12) return(list(lower = NA, upper = NA, feasible = FALSE, capacity = U))
  z <- uniroot(function(z) sum(pmin(U, G$n * z)) - 1, c(0, 1), tol = 1e-14)$root
  Sst <- pmin(U, G$n * z)
  lower <- sum(Sst^2 / G$n)
  knots <- lapply(seq_len(K), function(k) (0:G$n[k]) * G$A[k] / (G$t[k] + (0:G$n[k]) * G$h[k]))
  upper <- -1
  for (r in seq_len(K)) {
    others <- setdiff(seq_len(K), r)
    grid <- as.matrix(expand.grid(knots[others]))
    for (i in seq_len(nrow(grid))) {
      Sr <- 1 - sum(grid[i, ])
      if (Sr < -1e-12 || Sr > U[r] + 1e-12) next
      S <- numeric(K); S[others] <- grid[i, ]; S[r] <- max(Sr, 0)
      upper <- max(upper, f(S))
    }
  }
  list(lower = lower, upper = upper, feasible = TRUE, capacity = U)
}

group_test <- function(hhi, groups, shares = NULL) {
  r <- group_hhi_bounds(groups, shares)
  if (!r$feasible) return(c(r, reject = TRUE, reason = "group totals exceed capacity"))
  hi <- hhi > r$upper + 1e-12
  rej <- hi || hhi < r$lower - 1e-12
  c(r, reject = rej, reason = if (hi) "HHI too high" else if (rej) "HHI too low" else "")
}

polytope_hhi_bounds <- function(M, b, max_n = 8) {
  M <- as.matrix(M); n <- nrow(M)
  if (n > max_n) stop("polytope_hhi_bounds enumerates; n is limited to max_n")
  R <- rbind(M, -diag(n)); cc <- c(b, rep(0, n))
  feas <- function(s) all(R %*% s <= cc + 1e-9)
  sol <- function(A, y) tryCatch(solve(A, y), error = function(e) NULL)
  V <- list()
  for (act in combn(2 * n, n - 1, simplify = FALSE)) {
    s <- sol(rbind(rep(1, n), R[act, , drop = FALSE]), c(1, cc[act]))
    if (!is.null(s) && feas(s)) V[[length(V) + 1]] <- s
  }
  if (!length(V)) return(list(lower = NA, upper = NA, nonempty = FALSE, positive = FALSE))
  upper <- max(vapply(V, function(s) sum(s^2), 0))
  positive <- all(Reduce(`|`, lapply(V, function(s) s > 1e-9)))
  u <- rep(1 / n, n); best <- Inf
  for (k in 0:(n - 1)) {
    sets <- if (k == 0) list(integer(0)) else combn(2 * n, k, simplify = FALSE)
    for (act in sets) {
      Gm <- rbind(rep(1, n), R[act, , drop = FALSE]); h <- c(1, cc[act])
      lam <- sol(Gm %*% t(Gm), h - Gm %*% u)
      if (is.null(lam)) next
      s <- as.vector(u + t(Gm) %*% lam)
      if (feas(s)) best <- min(best, sum(s^2))
    }
  }
  list(lower = best, upper = upper, nonempty = TRUE, positive = positive)
}

min_cost_range <- function(hhi, quantity, M) {
  M <- as.matrix(M); n <- nrow(M)
  if (n > 16) stop("n must be at most 16")
  rs <- rowSums(M); cs <- colSums(M)
  if (diff(range(rs)) > 1e-9 || diff(range(cs)) > 1e-9 || abs(rs[1] - cs[1]) > 1e-9)
    stop("M must have equal row and column sums")
  Mi <- solve(M); L <- 0; J <- NULL
  for (mask in 1:(2^n - 2)) {
    z <- as.numeric(bitwAnd(mask, 2^(0:(n - 1))) > 0)
    v <- sqrt(sum((Mi %*% (z - mean(z)))^2))
    if (v > L + 1e-14) { L <- v; J <- which(z == 1) }
  }
  list(range = quantity * sqrt(max(hhi - 1 / n, 0)) / L, L = L, high_cost = J,
       exact = hhi < 1 / (n - 1))
}

revenue_share_test <- function(revenue_hhi, n_owners, sigma, epsilon, cost_ratio) {
  alpha <- 1 / sigma; beta <- 1 / epsilon - 1 / sigma
  if (beta <= 0) return(list(cap = NA, ceiling = NA, reject = FALSE))
  bR <- (1 - cost_ratio - alpha) / beta
  if (bR < 1 / n_owners - 1e-12) return(list(cap = bR, ceiling = NA, reject = TRUE))
  ce <- .cap_ceiling(min(1, bR))
  list(cap = bR, ceiling = ce, reject = revenue_hhi > ce + 1e-12)
}

min_share_spread <- function(hhi, n) {
  j <- max(floor(1 / hhi + 1e-12), 1)
  smin <- if (abs(1 / j - hhi) < 1e-12) 1 / j else (1 + sqrt(max(((j + 1) * hhi - 1) / j, 0))) / (j + 1)
  k <- 1:(n - 1)
  dk <- sqrt(max(n * hhi - 1, 0) / (k * (n - k)))
  min(c(smin, dk[k * dk <= 1 + 1e-12]))
}

conduct_index <- function(hhi, mean_markdown, psi, n = NULL, a_bound = NULL) {
  y <- (mean_markdown - 1 - psi * hhi) / (psi * (1 - hhi))
  out <- list(y = y, a = psi * y, cournot_mean = 1 + psi * hhi, joint_mean = 1 + psi,
              differentiated_cournot_possible = y >= 0 && y <= 1)
  if (!is.null(n)) out$min_spread <- max(1 - y, 0) * psi * min_share_spread(hhi, n)
  if (!is.null(a_bound)) out$a_above_bound <- psi * y > a_bound
  out
}

payroll_group_bounds <- function(hhi, totals, counts, a, b, wedge_ranges = NULL) {
  q <- totals; lo <- q^2 / counts; hi <- q^2
  if (!is.null(wedge_ranges)) for (g in seq_along(q)) {
    w <- wedge_ranges[[g]]
    if (is.null(w)) next
    lo[g] <- max(lo[g], q[g] * (w[1] - a) / b); hi[g] <- min(hi[g], q[g] * (w[2] - a) / b)
    if (lo[g] > hi[g] + 1e-12) return(list(feasible = FALSE))
  }
  if (hhi < sum(lo) - 1e-12 || hhi > sum(hi) + 1e-12) return(list(feasible = FALSE))
  jl <- pmax(lo, hhi - (sum(hi) - hi)); jh <- pmin(hi, hhi - (sum(lo) - lo))
  list(feasible = TRUE, J = cbind(jl, jh), wedge = cbind(a + b * jl / q, a + b * jh / q))
}

max_wedge_gap <- function(hhi, totals, counts, b, group_a = 1, group_b = 2) {
  q <- totals; L <- q^2 / counts; D <- q^2 - L; E <- hhi - sum(L)
  DA <- D[group_a]; DO <- sum(D) - DA - D[group_b]
  b * (q[group_a] / counts[group_a] - q[group_b] / counts[group_b] +
       min(E, DA) / q[group_a] - max(0, E - DA - DO) / q[group_b])
}
