# cournotsphere: tests of Cournot competition from market-level data.
# Conventions: HHI on the 0-1 scale; elasticity positive; marginal cost of
# seller i is a_i + d*q_i with a_i in [cost_low, cost_high].

.eps <- 1e-9

.check_hhi <- function(hhi, n = NULL) {
  if (any(is.na(hhi)) || any(hhi <= 0 | hhi > 1 + 1e-12))
    stop("hhi must be in (0, 1]; divide a 0-10,000 HHI by 10,000")
  if (!is.null(n)) {
    if (any(n < 2 | n != round(n))) stop("n must be an integer of at least 2")
    if (any(hhi < 1 / n - 1e-9)) stop("hhi cannot be below 1/n")
  }
  invisible(TRUE)
}

smallest_largest_share <- function(hhi) {
  .check_hhi(hhi)
  j <- pmax(floor(1 / hhi + 1e-12), 1)
  out <- (1 + sqrt(pmax(((j + 1) * hhi - 1) / j, 0))) / (j + 1)
  exact <- abs(1 / j - hhi) < 1e-12
  out[exact] <- 1 / j[exact]
  out
}

largest_share_bound <- function(hhi, n) {
  .check_hhi(hhi, n)
  (1 + sqrt(pmax((n - 1) * (n * hhi - 1), 0))) / n
}

quantity_interval <- function(quantity, hhi, n) {
  .check_hhi(hhi, n)
  r <- quantity * sqrt(pmax(hhi - 1 / n, 0) * (n - 1) / n)
  data.frame(q_min = pmax(0, quantity / n - r), q_max = pmin(quantity, quantity / n + r))
}

box_max_squares <- function(total, n, lo, hi) {
  w <- hi - lo
  r <- total - n * lo
  if (w <= 0) return(n * lo * lo)
  m <- min(n, floor(r / w + 1e-12))
  rest <- if (m < n) max(r - m * w, 0) else 0
  n * lo * lo + 2 * lo * r + m * w * w + rest * rest
}

floor_test <- function(hhi, elasticity, cost_ratio = 0) {
  if (any(cost_ratio < 0 | cost_ratio >= 1)) stop("cost_ratio must be in [0, 1)")
  if (any(elasticity <= 0)) stop("elasticity must be entered as a positive number")
  bound <- smallest_largest_share(hhi)
  req <- bound / (1 - cost_ratio)
  reject <- elasticity < req - .eps
  data.frame(bound = bound, required_elasticity = req, reject = reject,
             direction = ifelse(reject, "more competitive", NA_character_),
             stringsAsFactors = FALSE)
}

.limits <- function(P, B, d, c_lo, c_hi, tol) {
  k <- 2 * (2 * B + d)
  s <- sqrt(k * tol)
  ell <- max(0, (P - c_hi - s) / (B + d))
  if (P >= c_lo) {
    u <- (P - c_lo + s) / (B + d)
  } else {
    x <- c_lo - P
    qs <- x / B
    if (tol <= x * qs + 0.5 * d * qs * qs) {
      u <- if (d == 0) tol / x else (-x + sqrt(x * x + 2 * d * tol)) / d
    } else {
      u <- (P - c_lo + s) / (B + d)
    }
  }
  c(ell, u)
}

.gain <- function(q, P, B, d, c_lo, c_hi) {
  k <- 2 * (2 * B + d)
  x <- P - c_hi - (B + d) * q
  if (x > 0) return(x * x / k)
  y <- (B + d) * q - (P - c_lo)
  if (y <= 0) return(0)
  if (P < c_lo && q < (c_lo - P) / B) return((c_lo - P) * q + 0.5 * d * q * q)
  y * y / k
}

.compatible <- function(P, Q, H, n, B, d, c_lo, c_hi, tol, use_hhi) {
  lu <- .limits(P, B, d, c_lo, c_hi, tol)
  ell <- lu[1]; u <- lu[2]
  e <- .eps * max(Q, 1)
  if (u < ell || n * ell > Q + e || Q > n * u + e) return(FALSE)
  if (!use_hhi) return(TRUE)
  Q * Q * H <= box_max_squares(Q, n, ell, u) + .eps * max(Q * Q, 1)
}

.band_one <- function(P, Q, H, n, c_lo, c_hi, B, d, tol, use_hhi) {
  if (B <= 0 || d < 0 || Q <= 0 || tol < 0)
    stop("slope and quantity must be positive; d and tol non-negative")
  if (c_hi < c_lo) stop("cost_high must be at least cost_low")
  if (use_hhi) {
    r <- Q * sqrt(max(H - 1 / n, 0) * (n - 1) / n)
    q_min <- max(0, Q / n - r); q_max <- min(Q, Q / n + r)
  } else {
    q_min <- 0; q_max <- Q
  }
  max_gain <- max(.gain(q_min, P, B, d, c_lo, c_hi), .gain(q_max, P, B, d, c_lo, c_hi))
  if (.compatible(P, Q, H, n, B, d, c_lo, c_hi, 0, use_hhi)) {
    min_gain <- 0
  } else {
    lo <- 0; hi <- max_gain
    for (i in 1:100) {
      mid <- 0.5 * (lo + hi)
      if (.compatible(P, Q, H, n, B, d, c_lo, c_hi, mid, use_hhi)) hi <- mid else lo <- mid
    }
    min_gain <- hi
  }
  lu <- .limits(P, B, d, c_lo, c_hi, tol)
  ell <- lu[1]; u <- lu[2]
  fail <- !.compatible(P, Q, H, n, B, d, c_lo, c_hi, tol, use_hhi)
  e <- .eps * max(Q, 1)
  certified <- !fail && q_min >= ell - e && q_max <= u + e
  direction <- NA_character_
  if (fail) {
    e2 <- .eps * max(Q * Q, 1)
    target <- Q * Q * H
    ok_low <- n * ell <= Q + e && (!use_hhi ||
      target <= box_max_squares(Q, n, ell, max(Q - (n - 1) * ell, ell)) + e2)
    ok_high <- Q <= n * u + e && (!use_hhi ||
      target <= box_max_squares(Q, n, 0, min(u, Q)) + e2)
    direction <- if (!ok_low && ok_high) "less competitive"
                 else if (!ok_high && ok_low) "more competitive"
                 else if (!ok_low && !ok_high) "both" else "undetermined"
  }
  data.frame(result = if (fail) "fail" else if (certified) "certified" else "unresolved",
             direction = direction, min_gain = min_gain, max_gain = max_gain,
             lower = ell, upper = u, q_min = q_min, q_max = q_max,
             stringsAsFactors = FALSE)
}

band_test <- function(price, quantity, hhi, n, cost_low, cost_high, slope = NULL,
                      elasticity = NULL, d = 0, tol = 0, use_hhi = TRUE) {
  if (is.null(slope) == is.null(elasticity)) stop("give exactly one of slope and elasticity")
  .check_hhi(hhi, n)
  if (is.null(slope)) slope <- price / (elasticity * quantity)
  a <- data.frame(P = price, Q = quantity, H = hhi, n = n, c_lo = cost_low,
                  c_hi = cost_high, B = slope, d = d, tol = tol)
  out <- lapply(seq_len(nrow(a)), function(i)
    .band_one(a$P[i], a$Q[i], a$H[i], a$n[i], a$c_lo[i], a$c_hi[i], a$B[i], a$d[i],
              a$tol[i], use_hhi))
  do.call(rbind, out)
}

.fits_width <- function(Q, H, n, W) {
  e2 <- 1e-12 * max(Q * Q, 1)
  if (W <= 0) return(H <= 1 / n + 1e-12)
  lo_min <- max(0, Q / n - W); lo_max <- Q / n
  cands <- c(lo_min, lo_max, Q / n - (0:n) * W / n)
  for (lo in cands) {
    if (lo >= lo_min - 1e-12 && lo <= lo_max + 1e-12) {
      lo <- max(lo, 0)
      if (Q * Q * H <= box_max_squares(Q, n, lo, lo + W) + e2) return(TRUE)
    }
  }
  FALSE
}

.gap_one <- function(Q, H, n, B, d) {
  if (B <= 0 || d < 0 || Q <= 0) stop("slope and quantity must be positive; d non-negative")
  k <- B + d
  simple <- 2 * k * Q * sqrt(max(H - 1 / n, 0) / n)
  if (.fits_width(Q, H, n, 0)) {
    W <- 0
  } else {
    a <- 0; b <- Q
    for (i in 1:100) {
      mid <- 0.5 * (a + b)
      if (.fits_width(Q, H, n, mid)) b <- mid else a <- mid
    }
    W <- b
  }
  data.frame(gap = k * W, simple_bound = simple, width = W)
}

min_cost_gap <- function(quantity, hhi, n, slope, d = 0) {
  .check_hhi(hhi, n)
  a <- data.frame(Q = quantity, H = hhi, n = n, B = slope, d = d)
  do.call(rbind, lapply(seq_len(nrow(a)), function(i)
    .gap_one(a$Q[i], a$H[i], a$n[i], a$B[i], a$d[i])))
}
