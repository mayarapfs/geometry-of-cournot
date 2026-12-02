"""cournotsphere: testing Cournot competition with a market's price, total
sales, number of sellers, and Herfindahl index (HHI).

Implements the tests in "The Geometry of Cournot Competition".

Two tests are provided.

floor_test   needs the HHI, an upper bound on the absolute demand elasticity,
             and a floor on marginal cost relative to price (zero is allowed).
             It can only reject in one direction: some seller sells more than
             a Cournot best response (conduct more competitive than Cournot).

band_test    needs the price, total sales, the number of sellers, the HHI, the
             slope of demand (or its elasticity), and a band for marginal cost.
             It classifies a market as "fail", "certified", or "unresolved" at
             a stated tolerance, and for failures reports the direction.

min_cost_gap needs total sales, the number of sellers, the HHI, and the slope of
             demand. It returns the smallest difference in marginal cost between
             sellers that is consistent with Cournot when the level of costs is
             unknown. Cournot is rejected if sellers' costs are known to differ
             by less. A rejection of this kind has no direction.

Conventions: the HHI is on the 0-1 scale (divide a 0-10,000 HHI by 10,000);
the elasticity is entered as a positive number; marginal cost of seller i is
a_i + d*q_i with a_i in [cost_low, cost_high]; inverse demand has slope
-slope at the observed outcome and is treated as linear.
"""
import math

__all__ = ["smallest_largest_share", "largest_share_bound", "quantity_interval",
           "box_max_squares", "floor_test", "band_test", "min_cost_gap", "sphere_test"]

_EPS = 1e-9


def _check_hhi(hhi, n=None):
    if not (0.0 < hhi <= 1.0 + 1e-12):
        raise ValueError("hhi must be in (0, 1]; divide a 0-10,000 HHI by 10,000")
    if n is not None:
        if n < 2 or int(n) != n:
            raise ValueError("n must be an integer of at least 2")
        if hhi < 1.0 / n - 1e-9:
            raise ValueError("hhi cannot be below 1/n")


def smallest_largest_share(hhi):
    """Smallest share the largest seller can have given the HHI.

    With j = floor(1/H): (1 + sqrt(((j+1)H - 1)/j)) / (j+1). It does not
    depend on the number of sellers.
    """
    _check_hhi(hhi)
    j = max(int(math.floor(1.0 / hhi + 1e-12)), 1)
    if abs(1.0 / j - hhi) < 1e-12:
        return 1.0 / j
    return (1.0 + math.sqrt(max(((j + 1) * hhi - 1.0) / j, 0.0))) / (j + 1)


def largest_share_bound(hhi, n):
    """Largest share the largest seller can have given the HHI and n sellers."""
    _check_hhi(hhi, n)
    return (1.0 + math.sqrt(max((n - 1) * (n * hhi - 1.0), 0.0))) / n


def quantity_interval(quantity, hhi, n):
    """Smallest and largest quantity any one seller can have given total
    sales, the HHI, and the number of sellers."""
    _check_hhi(hhi, n)
    r = quantity * math.sqrt(max(hhi - 1.0 / n, 0.0) * (n - 1) / n)
    return max(0.0, quantity / n - r), min(quantity, quantity / n + r)


def box_max_squares(total, n, lo, hi):
    """Largest sum of squares of n numbers in [lo, hi] that add up to total."""
    w, r = hi - lo, total - n * lo
    if w <= 0:
        return n * lo * lo
    m = min(n, int(math.floor(r / w + 1e-12)))
    rest = max(r - m * w, 0.0) if m < n else 0.0
    return n * lo * lo + 2 * lo * r + m * w * w + rest * rest


def floor_test(hhi, elasticity, cost_ratio=0.0):
    """Cost-floor test of Cournot.

    Parameters
    ----------
    hhi : HHI of the sellers' quantity shares, 0-1 scale.
    elasticity : upper bound on the absolute price elasticity of market demand.
    cost_ratio : lower bound on marginal cost divided by price, in [0, 1).

    Returns a dict with
      bound                smallest share the largest seller can have
      required_elasticity  smallest elasticity consistent with Cournot,
                           bound / (1 - cost_ratio)
      reject               True if elasticity < required_elasticity
      direction            "more competitive" if rejected, else None
    """
    if not (0.0 <= cost_ratio < 1.0):
        raise ValueError("cost_ratio must be in [0, 1)")
    if elasticity <= 0:
        raise ValueError("elasticity must be entered as a positive number")
    bound = smallest_largest_share(hhi)
    req = bound / (1.0 - cost_ratio)
    reject = elasticity < req - _EPS
    return dict(bound=bound, required_elasticity=req, reject=reject,
                direction="more competitive" if reject else None)


def _limits(P, B, d, c_lo, c_hi, tol):
    """Quantities below ell gain more than tol by selling more at every cost in
    the band; quantities above u gain more than tol by selling less."""
    k = 2.0 * (2.0 * B + d)
    s = math.sqrt(k * tol)
    ell = max(0.0, (P - c_hi - s) / (B + d))
    if P >= c_lo:
        u = (P - c_lo + s) / (B + d)
    else:                                   # price below the lowest cost
        x = c_lo - P
        qs = x / B                          # beyond qs the best response is positive
        if tol <= x * qs + 0.5 * d * qs * qs:
            u = tol / x if d == 0 else (-x + math.sqrt(x * x + 2 * d * tol)) / d
        else:
            u = (P - c_lo + s) / (B + d)
    return ell, u


def _gain(q, P, B, d, c_lo, c_hi):
    """Smallest deviation gain, over costs in the band, of a seller with quantity q."""
    k = 2.0 * (2.0 * B + d)
    x = P - c_hi - (B + d) * q
    if x > 0:
        return x * x / k
    y = (B + d) * q - (P - c_lo)
    if y <= 0:
        return 0.0
    if P < c_lo and q < (c_lo - P) / B:
        return (c_lo - P) * q + 0.5 * d * q * q
    return y * y / k


def _compatible(P, Q, H, n, B, d, c_lo, c_hi, tol, use_hhi):
    ell, u = _limits(P, B, d, c_lo, c_hi, tol)
    e = _EPS * max(Q, 1.0)
    if u < ell or n * ell > Q + e or Q > n * u + e:
        return False
    if not use_hhi:
        return True
    return Q * Q * H <= box_max_squares(Q, n, ell, u) + _EPS * max(Q * Q, 1.0)


def band_test(price, quantity, hhi, n, cost_low, cost_high, slope=None,
              elasticity=None, d=0.0, tol=0.0, use_hhi=True):
    """Test of (approximate) Cournot from market-level data.

    Parameters
    ----------
    price, quantity : market price and total sales of the n sellers.
    hhi : HHI of the sellers' quantity shares, 0-1 scale.
    n : number of sellers.
    cost_low, cost_high : band for the intercept of marginal cost; seller i has
        marginal cost a_i + d*q_i with a_i in [cost_low, cost_high].
    slope : absolute slope of inverse demand, -dP/dQ. Alternatively give
        elasticity, the absolute price elasticity, and slope is set to
        price / (elasticity * quantity).
    d : slope of marginal cost (default 0).
    tol : tolerance, in profit units: the largest gain from a unilateral
        change of quantity that is still counted as Cournot behaviour.
    use_hhi : if False, the HHI is ignored (the test with price, total sales
        and n only), for comparison.

    Returns a dict with
      result      "fail": at every division of sales consistent with the data
                  some seller gains more than tol; "certified": at every
                  division no seller does; "unresolved" otherwise
      direction   for failures: "more competitive" (at every division some
                  seller would gain by selling less), "less competitive" (at
                  every division some seller would gain by selling more),
                  "both", or "undetermined"; None otherwise
      min_gain    smallest possible value of the largest gain
      max_gain    largest possible value of the largest gain
      lower, upper  quantities below `lower` or above `upper` gain more than tol
      q_min, q_max  range of any one seller's quantity implied by the data
    """
    P, Q, H = float(price), float(quantity), float(hhi)
    _check_hhi(H, n)
    n = int(n)
    if (slope is None) == (elasticity is None):
        raise ValueError("give exactly one of slope and elasticity")
    B = float(slope) if slope is not None else P / (float(elasticity) * Q)
    if B <= 0 or d < 0 or Q <= 0 or tol < 0:
        raise ValueError("slope and quantity must be positive; d and tol non-negative")
    if cost_high < cost_low:
        raise ValueError("cost_high must be at least cost_low")
    a = (P, B, d, cost_low, cost_high)
    q_min, q_max = quantity_interval(Q, H, n) if use_hhi else (0.0, Q)
    max_gain = max(_gain(q_min, *a), _gain(q_max, *a))
    if _compatible(P, Q, H, n, B, d, cost_low, cost_high, 0.0, use_hhi):
        min_gain = 0.0
    else:
        lo_, hi_ = 0.0, max_gain
        for _ in range(100):
            mid = 0.5 * (lo_ + hi_)
            if _compatible(P, Q, H, n, B, d, cost_low, cost_high, mid, use_hhi):
                hi_ = mid
            else:
                lo_ = mid
        min_gain = hi_
    ell, u = _limits(P, B, d, cost_low, cost_high, tol)
    fail = not _compatible(P, Q, H, n, B, d, cost_low, cost_high, tol, use_hhi)
    e = _EPS * max(Q, 1.0)
    certified = (not fail) and q_min >= ell - e and q_max <= u + e
    direction = None
    if fail:
        e2 = _EPS * max(Q * Q, 1.0)
        target = Q * Q * H
        # is there a division with every seller at or above ell / at or below u?
        ok_low = n * ell <= Q + e and (not use_hhi or target <= box_max_squares(
            Q, n, ell, max(Q - (n - 1) * ell, ell)) + e2)
        ok_high = Q <= n * u + e and (not use_hhi or target <= box_max_squares(
            Q, n, 0.0, min(u, Q)) + e2)
        direction = ("less competitive" if (not ok_low and ok_high) else
                     "more competitive" if (not ok_high and ok_low) else
                     "both" if (not ok_low and not ok_high) else "undetermined")
    return dict(result="fail" if fail else "certified" if certified else "unresolved",
                direction=direction, min_gain=min_gain, max_gain=max_gain,
                lower=ell, upper=u, q_min=q_min, q_max=q_max)


def _fits_width(Q, H, n, W):
    """Is there a division of Q among n sellers with HHI H whose quantities all
    lie in some interval of width W?"""
    e2 = 1e-12 * max(Q * Q, 1.0)
    if W <= 0:
        return H <= 1.0 / n + 1e-12
    lo_min, lo_max = max(0.0, Q / n - W), Q / n
    cands = [lo_min, lo_max] + [Q / n - k * W / n for k in range(n + 1)]
    for lo in cands:
        if lo_min - 1e-12 <= lo <= lo_max + 1e-12:
            lo = max(lo, 0.0)
            if Q * Q * H <= box_max_squares(Q, n, lo, lo + W) + e2:
                return True
    return False


def min_cost_gap(quantity, hhi, n, slope, d=0.0):
    """Smallest difference in marginal cost between sellers consistent with Cournot.

    Under Cournot with marginal costs a_i + d*q_i, costs differ across sellers
    as sales do: a_i - a_j = -(slope + d)(q_i - q_j). Given total sales, the
    HHI and the number of sellers, this returns the smallest value of
    max a_i - min a_i over all divisions of sales consistent with the data.
    Cournot is rejected if costs are known to differ by less. The level of
    costs and the price are not needed. Without the HHI the answer is zero.

    Returns a dict with
      gap          the smallest cost difference (same units as the price)
      simple_bound the closed-form lower bound 2(slope+d)Q sqrt((H-1/n)/n)
      width        gap / (slope + d), the corresponding range of quantities
    """
    Q, H = float(quantity), float(hhi)
    _check_hhi(H, n)
    n = int(n)
    if slope <= 0 or d < 0 or Q <= 0:
        raise ValueError("slope and quantity must be positive; d non-negative")
    k = slope + d
    simple = 2.0 * k * Q * math.sqrt(max(H - 1.0 / n, 0.0) / n)
    if _fits_width(Q, H, n, 0.0):
        W = 0.0
    else:
        a, b = 0.0, Q
        for _ in range(100):
            mid = 0.5 * (a + b)
            if _fits_width(Q, H, n, mid):
                b = mid
            else:
                a = mid
        W = b
    return dict(gap=k * W, simple_bound=simple, width=W)


def sphere_test(data, hhi, price=None, quantity=None, n=None, cost_low=None,
                cost_high=None, slope=None, elasticity=None, cost_ratio=0.0,
                d=0.0, tol=0.0):
    """Run the tests on every row of a pandas DataFrame.

    Each argument after `data` is a column name or a number. If price,
    quantity, n, cost_low and cost_high are all given, band_test is run (with
    and without the HHI); if elasticity is given, floor_test is also run.
    Returns a copy of `data` with the results appended in columns prefixed
    "cs_". Rows with missing inputs get missing results.
    """
    import pandas as pd

    def col(x):
        if x is None:
            return None
        return data[x] if isinstance(x, str) else pd.Series(x, index=data.index)

    v = {k: col(x) for k, x in dict(hhi=hhi, price=price, quantity=quantity, n=n,
         cost_low=cost_low, cost_high=cost_high, slope=slope, elasticity=elasticity,
         cost_ratio=cost_ratio, d=d, tol=tol).items()}
    band = all(v[k] is not None for k in ("price", "quantity", "n", "cost_low", "cost_high")) \
        and (v["slope"] is not None or v["elasticity"] is not None)
    out = data.copy()
    rows = []
    for i in data.index:
        g = {k: (None if s is None else s[i]) for k, s in v.items()}
        r = {}
        try:
            if g["elasticity"] is not None and not pd.isna(g["elasticity"]):
                f = floor_test(g["hhi"], g["elasticity"], g["cost_ratio"])
                r.update(cs_bound=f["bound"], cs_required_elasticity=f["required_elasticity"],
                         cs_floor_reject=f["reject"])
            if band:
                kw = dict(slope=g["slope"]) if v["slope"] is not None else dict(elasticity=g["elasticity"])
                b = band_test(g["price"], g["quantity"], g["hhi"], g["n"], g["cost_low"],
                              g["cost_high"], d=g["d"], tol=g["tol"], **kw)
                b0 = band_test(g["price"], g["quantity"], g["hhi"], g["n"], g["cost_low"],
                               g["cost_high"], d=g["d"], tol=g["tol"], use_hhi=False, **kw)
                r.update(cs_result=b["result"], cs_direction=b["direction"],
                         cs_min_gain=b["min_gain"], cs_max_gain=b["max_gain"],
                         cs_result_nohhi=b0["result"])
        except (ValueError, TypeError):
            r = {}
        rows.append(r)
    return out.join(pd.DataFrame(rows, index=data.index))
