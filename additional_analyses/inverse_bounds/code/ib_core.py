"""Inverse cost bounds for the Cournot test ("The Geometry of Cournot Competition").

Shares s (sum 1, HHI H), n firms, absolute demand elasticity eta.  Under Cournot with
constant marginal costs, firm i's Lerner index is s_i/eta, so the gap between two firms'
marginal costs, as a share of price, is (s_i - s_j)/eta.

Delta(n, H)   smallest possible spread max_i s_i - min_i s_i among n-firm share vectors
              with HHI H (zero shares allowed, as in the paper's code/10_maize.py).
omega_star    smallest bound on cross-firm marginal-cost differences (share of price)
              at which Cournot is admissible: Delta(n, H) / eta.
H_max         largest HHI admissible under Cournot when costs differ by at most omega.

box_max_squares, smallest_largest_share, fits and min_width are copied from the paper's
code/geometry.py and code/10_maize.py (Proposition 10's exact algorithm) and are used to
check the closed forms.
"""
import math
import numpy as np


# ---------------- copied from the paper's code (reference algorithm) ----------------
def smallest_largest_share(H):
    j = max(math.floor(1.0 / H + 1e-12), 1)
    if abs(1.0 / j - H) < 1e-12:
        return 1.0 / j
    return (1.0 + math.sqrt(max(((j + 1) * H - 1.0) / j, 0.0))) / (j + 1)


def box_max_squares(total, n, lo, hi):
    w = hi - lo
    r = total - n * lo
    if w <= 0:
        return n * lo * lo
    m = min(n, int(math.floor(r / w + 1e-12)))
    rest = max(r - m * w, 0.0)
    return n * lo * lo + 2 * lo * r + m * w * w + rest * rest


def fits(Q, H, n, W):
    if W <= 0:
        return H <= 1.0 / n + 1e-12
    target = Q * Q * H
    lo_min, lo_max = max(0.0, Q / n - W), Q / n
    cands = [Q / n - k * W / n for k in range(n + 1)] + list(np.linspace(lo_min, lo_max, 201))
    for lo in cands:
        if lo < lo_min - 1e-12 or lo > lo_max + 1e-12:
            continue
        lo = max(lo, 0.0)
        if target <= box_max_squares(Q, n, lo, lo + W) + 1e-9 * Q * Q:
            return True
    return False


def min_width(Q, H, n):
    a, b = 0.0, Q
    if fits(Q, H, n, 0.0):
        return 0.0
    for _ in range(60):
        mid = 0.5 * (a + b)
        if fits(Q, H, n, mid):
            b = mid
        else:
            a = mid
    return b


# ---------------- new: closed forms ----------------
def Delta(n, H):
    """Smallest share spread on the HHI sphere.  Closed form: either k firms tied at the
    top and n-k tied at the bottom of an interval of width delta_k (all shares positive),
    or the bottom firms at zero, in which case the spread is the largest share and its
    least value is s_min(H) (Proposition 3).  Checked against the paper's algorithm."""
    if H <= 1.0 / n + 1e-15:
        return 0.0
    cands = [smallest_largest_share(H)]
    for k in range(1, n):
        d = math.sqrt((n * H - 1.0) / (k * (n - k)))
        if k * d <= 1.0 + 1e-12:              # bottom share (1 - k d)/n is nonnegative
            cands.append(d)
    return min(cands)


def omega_star(n, H, eta):
    return Delta(n, H) / eta


def H_max(n, delta):
    """Largest HHI with all n shares inside an interval of width delta (zero allowed):
    the inverse of Delta(n, .)."""
    if delta <= 0:
        return 1.0 / n
    if delta >= 1.0:
        return 1.0
    m = math.floor(1.0 / delta + 1e-12)
    cands = [m * delta ** 2 + (1 - m * delta) ** 2 if m + 1 <= n else 1.0 / n]
    for k in range(1, n):
        if k * delta <= 1.0 + 1e-12:
            cands.append(1.0 / n + k * (n - k) * delta ** 2 / n)
    return max(cands)


def H_max_cost(n, eta, omega, floor_share=None):
    """Largest Cournot-admissible HHI for a cost-dispersion bound omega (share of price).
    If floor_share is given (cost floor as share of price, e.g. 0), the cost-floor test
    of Proposition 6 (largest share <= eta(1 - floor)) is imposed as well."""
    h = H_max(n, eta * omega)
    if floor_share is not None:
        cap = eta * (1 - floor_share)
        if cap < 1:
            m = math.floor(1.0 / cap + 1e-12)
            h = min(h, m * cap ** 2 + (1 - m * cap) ** 2) if cap >= 1.0 / n else 0.0
    return h


# ---------------- conduct and markups ----------------
# Profit-weight conduct (Bergquist-Dinerstein's scale): w=0 Cournot, w=1 joint profit
# maximisation.  FOC: P - c_i = B (q_i + w Q_-i)  =>  L_i = (w + (1-w) s_i)/eta,
# cost gaps / P = (1-w)(s_i - s_j)/eta, sales-weighted Lerner = (w + (1-w) H)/eta.
def avg_lerner(H, eta, w=0.0):
    return (w + (1 - w) * H) / eta


def accounting_lerner(v, gamma):
    """Sales-weighted marginal Lerner from the industry ratio v = variable cost / revenue,
    when every firm's variable cost has output elasticity gamma (MC = gamma * AVC)."""
    return 1.0 - gamma * v


def lerner_y(H, y, eta):
    """Sales-weighted Lerner index on a conduct index y in [-1, 1]: y<=0 is the
    conjectural family P - c_i = (1+y) B q_i (y=-1 price taking); y>=0 the profit-weight
    family P - c_i = B(q_i + y Q_-i) (y=1 joint profit maximisation)."""
    H = np.asarray(H, float); y = np.asarray(y, float)
    return np.where(y < 0, (1 + y) * H, y + (1 - y) * H) / eta
