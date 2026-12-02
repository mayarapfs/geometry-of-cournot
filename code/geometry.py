"""Core calculations for "The Geometry of Cournot Competition".

Everything here concerns one homogeneous-good market with linear inverse
demand P(Q) = max(A - B Q, 0), common marginal cost c + d q, and feasible
quantities in [k_lo, k_hi].  A "release" is (Q, H, n): total sales, the HHI
of quantity shares on the 0-1 scale, and the number of firms.

Functions
---------
smallest_largest_share(H)      least possible largest share given HHI
largest_share_bound(H, n)      greatest possible largest share given HHI, n
box_max_squares(total, n, lo, hi)
                               largest sum of squares in [lo, hi]^n at a sum
Market(...)                    deviation gains, tolerance interval,
                               sharp lower and upper bounds, classification
"""
from dataclasses import dataclass
import math
import numpy as np

EPS = 1e-9


def smallest_largest_share(H):
    """Least value of max_i s_i over share vectors with sum of squares H."""
    j = math.floor(1.0 / H + 1e-12)
    j = max(j, 1)
    if j >= 1 and abs(1.0 / j - H) < 1e-12:
        return 1.0 / j
    return (1.0 + math.sqrt(max(((j + 1) * H - 1.0) / j, 0.0))) / (j + 1)


def largest_share_bound(H, n):
    """Greatest value of max_i s_i over n-firm share vectors with HHI H."""
    return (1.0 + math.sqrt(max((n - 1) * (n * H - 1.0), 0.0))) / n


def box_max_squares(total, n, lo, hi):
    """Max of sum q_i^2 over q in [lo, hi]^n with sum q_i = total."""
    w = hi - lo
    r = total - n * lo
    if w <= 0:
        return n * lo * lo
    m = min(n, int(math.floor(r / w + 1e-12)))
    rest = max(r - m * w, 0.0)
    return n * lo * lo + 2 * lo * r + m * w * w + rest * rest


@dataclass
class Market:
    A: float
    B: float = 1.0
    c: float = 0.0
    d: float = 0.0
    k_lo: float = 0.0
    k_hi: float = np.inf
    menu: np.ndarray = None      # optional finite action menu (sorted)

    # ---- payoffs -------------------------------------------------------
    def price(self, Q):
        return np.maximum(self.A - self.B * Q, 0.0)

    def profit(self, y, rivals):
        return y * self.price(rivals + y) - self.c * y - 0.5 * self.d * y * y

    def best_profit_continuous(self, rivals):
        """Best deviation profit over the interval [k_lo, k_hi]."""
        rivals = np.asarray(rivals, float)
        kink = (self.A - self.B * rivals) / self.B          # price hits zero
        stat = (self.A - self.c - self.B * rivals) / (2 * self.B + self.d)
        cands = [np.full_like(rivals, self.k_lo),
                 np.full_like(rivals, min(self.k_hi, 1e12)),
                 np.clip(stat, self.k_lo, self.k_hi),
                 np.clip(kink, self.k_lo, self.k_hi)]
        return np.max([self.profit(y, rivals) for y in cands], axis=0)

    def best_profit_menu(self, rivals):
        """Best deviation profit over the finite menu (exact)."""
        rivals = np.asarray(rivals, float)
        menu = self.menu
        stat = (self.A - self.c - self.B * rivals) / (2 * self.B + self.d)
        kink = (self.A - self.B * rivals) / self.B
        best = np.full(rivals.shape, -np.inf)
        for target in (stat, kink):
            idx = np.searchsorted(menu, target)
            for off in (-1, 0, 1):
                y = menu[np.clip(idx + off, 0, len(menu) - 1)]
                best = np.maximum(best, self.profit(y, rivals))
        for y in (menu[0], menu[-1]):
            best = np.maximum(best, self.profit(y, rivals))
        return best

    def gains(self, q, menu=True):
        """Each firm's largest unilateral profit gain. q has shape (..., n)."""
        q = np.asarray(q, float)
        rivals = q.sum(axis=-1, keepdims=True) - q
        if menu and self.menu is not None:
            best = self.best_profit_menu(rivals)
        else:
            best = self.best_profit_continuous(rivals)
        return best - self.profit(q, rivals)

    def phi(self, q, Q):
        """Continuous-deviation gain of a firm selling q when the total is Q."""
        q = np.asarray(q, float)
        rivals = Q - q
        return self.best_profit_continuous(rivals) - self.profit(q, rivals)

    def _phi(self, q, Q):
        """Scalar version of phi in plain floats (fast)."""
        A, B, c, d = self.A, self.B, self.c, self.d
        riv = Q - q

        def pi(y):
            p = A - B * (riv + y)
            return y * (p if p > 0 else 0.0) - c * y - 0.5 * d * y * y
        khi = min(self.k_hi, 1e12)
        stat = min(max((A - c - B * riv) / (2 * B + d), self.k_lo), khi)
        kink = min(max((A - B * riv) / B, self.k_lo), khi)
        return max(pi(self.k_lo), pi(khi), pi(stat), pi(kink)) - pi(q)

    # ---- tolerance interval -------------------------------------------
    def own_range(self, Q, n):
        lo = max(self.k_lo, Q - (n - 1) * self.k_hi)
        hi = min(self.k_hi, Q - (n - 1) * self.k_lo)
        return lo, max(lo, hi)

    def _argmin(self, Q, n):
        """Minimiser of the convex function q -> phi(q, Q) on the own range."""
        key = (Q, n)
        cache = self.__dict__.setdefault("_cache", {})
        if key not in cache:
            a, b = self.own_range(Q, n)
            g = 0.3819660112501051
            for _ in range(90):
                m1, m2 = a + g * (b - a), b - g * (b - a)
                if self._phi(m1, Q) <= self._phi(m2, Q):
                    b = m2
                else:
                    a = m1
            xm = 0.5 * (a + b)
            cache[key] = (xm, self._phi(xm, Q))
        return cache[key]

    def interval(self, Q, n, tol):
        """{q in own range : phi(q, Q) <= tol}; phi is convex in q."""
        lo, hi = self.own_range(Q, n)
        xm, fm = self._argmin(Q, n)
        if fm > tol:
            return None

        def root(x_out, x_in):
            if self._phi(x_out, Q) <= tol:
                return x_out
            for _ in range(70):
                mid = 0.5 * (x_out + x_in)
                if self._phi(mid, Q) > tol:
                    x_out = mid
                else:
                    x_in = mid
            return x_in
        return root(lo, xm), root(hi, xm)

    # ---- sharp bounds from the release --------------------------------
    def compatible(self, Q, H, n, tol, use_H=True):
        """Is there q with every gain <= tol that fits the release?"""
        box = self.interval(Q, n, tol)
        if box is None:
            return False
        l, u = box
        if not (n * l - 1e-7 <= Q <= n * u + 1e-7):
            return False
        if not use_H:
            return True
        return Q * Q * H <= box_max_squares(Q, n, l, u) + 1e-7

    def lower_bound(self, Q, H, n, use_H=True, hi=None):
        """Smallest possible value of the largest gain (bisection on tol)."""
        a = 0.0
        lo_, hi_ = self.own_range(Q, n)
        b = hi if hi is not None else max(self._phi(lo_, Q), self._phi(hi_, Q), 1e-6) + 1.0
        if self.compatible(Q, H, n, a, use_H):
            return 0.0
        for _ in range(50):
            m = 0.5 * (a + b)
            if self.compatible(Q, H, n, m, use_H):
                b = m
            else:
                a = m
        return b

    def extreme_quantities(self, Q, H, n, use_H=True):
        """Smallest and largest quantity any firm can have given the release."""
        lo, hi = self.own_range(Q, n)
        if not use_H:
            return lo, hi
        r = Q * math.sqrt(max(H - 1.0 / n, 0.0)) * math.sqrt((n - 1) / n)
        return max(lo, Q / n - r), min(hi, Q / n + r)

    def upper_bound(self, Q, H, n, use_H=True):
        """Largest possible value of the largest gain."""
        qm, qp = self.extreme_quantities(Q, H, n, use_H)
        return max(self._phi(qm, Q), self._phi(qp, Q))
