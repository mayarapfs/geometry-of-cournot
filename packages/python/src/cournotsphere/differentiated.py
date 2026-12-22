"""Tests of Cournot competition with differentiated products and differentiated jobs.

Implements the differentiated-product and labor-market results in "The Geometry of
Cournot Competition" (differentiated-products version). Pure Python, no dependencies.

Products and groups of close substitutes (linear demand)
    group_params             t_k and A_k of a group from its demand slopes and cost floor
    group_hhi_bounds         sharp interval of HHIs consistent with Cournot, with group
                             totals observed or unobserved
    group_test               reject / pass from the market HHI and group information

Any linear substitution pattern and common ownership (small markets)
    polytope_hhi_bounds      sharp HHI interval {s in simplex : M s <= b}, by enumeration
    min_cost_range           smallest cross-product marginal-cost range Cournot requires

Revenue shares under CES demand
    revenue_share_test       owner-level revenue HHI against a floor on cost/price

Labor markets (payroll shares, markdowns)
    min_share_spread         Delta(n, H): smallest spread of shares on the HHI sphere
    conduct_index            market conduct index from the HHI and the mean markdown, its
                             reading as differentiated Cournot hiring, and the smallest
                             markdown spread Cournot hiring allows
    payroll_group_bounds     sharp bounds on group wedges from group payroll totals,
                             employer counts and the market payroll HHI
    max_wedge_gap            largest signed difference between two groups' wedges
    coordination_weight_bounds  weight on other members' wage bills that reconciles a
                             measured group wedge

Conventions: shares and HHIs on the 0-1 scale. A markdown is MRPL/wage (at least 1);
a wedge is markdown minus one. Bounds are stated in the closure of the simplex: an
endpoint may require some firm to have a zero share.
"""
import itertools
import math

__all__ = ["group_params", "group_hhi_bounds", "group_test",
           "polytope_hhi_bounds", "min_cost_range",
           "revenue_share_test",
           "min_share_spread", "max_hhi_given_spread", "conduct_index",
           "payroll_group_bounds", "max_wedge_gap", "coordination_weight_bounds"]

_EPS = 1e-10


# --------------------------------------------------------------------------- helpers
def _cap_ceiling(b):
    """Largest sum of squares of shares summing to one, each at most b (Prop. 'cap')."""
    if b >= 1.0:
        return 1.0
    m = int(math.floor(1.0 / b + 1e-12))
    return m * b * b + (1.0 - m * b) ** 2


def _solve(A, y):
    """Solve A x = y by Gaussian elimination with partial pivoting; None if singular."""
    n = len(A)
    M = [list(map(float, A[i])) + [float(y[i])] for i in range(n)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(M[r][c]))
        if abs(M[p][c]) < 1e-12:
            return None
        M[c], M[p] = M[p], M[c]
        for r in range(n):
            if r != c:
                f = M[r][c] / M[c][c]
                if f:
                    for k in range(c, n + 1):
                        M[r][k] -= f * M[c][k]
    return [M[i][n] / M[i][i] for i in range(n)]


def _matvec(M, x):
    return [sum(M[i][j] * x[j] for j in range(len(x))) for i in range(len(M))]


def _inverse(M):
    n = len(M)
    cols = []
    for j in range(n):
        e = [1.0 if i == j else 0.0 for i in range(n)]
        x = _solve(M, e)
        if x is None:
            return None
        cols.append(x)
    return [[cols[j][i] for j in range(n)] for i in range(n)]


# ------------------------------------------------------- groups of close substitutes
def group_params(intercept, g, h, d, cost_floor, quantity):
    """t_k and A_k for a group whose products face p_i = a_k - g Q - h_k Q_k - d_k q_i.

    Returns (t, A) with t = g + h + 2 d and A = (a - g Q - cost_floor) / Q, so that a
    member's marginal revenue covers the floor iff t s_i + h S_k <= A (eq. groupcap).
    """
    if quantity <= 0:
        raise ValueError("quantity must be positive")
    return g + h + 2.0 * d, (intercept - g * quantity - cost_floor) / quantity


def _group_f(S, n, t, h, A):
    """Largest within-group sum of squares at group share S (eq. packing)."""
    if S <= _EPS:
        return 0.0
    b = (A - h * S) / t
    if b <= 0:
        return float("nan")
    j = min(n, int(math.floor(S / b + 1e-12)))
    rest = S - j * b if j < n else 0.0
    return j * b * b + max(rest, 0.0) ** 2


def group_hhi_bounds(groups, shares=None):
    """Sharp interval of quantity HHIs consistent with Cournot for products in groups.

    groups : list of (n_k, t_k, h_k, A_k), one per group (see group_params).
    shares : optional list of group totals S_k summing to one (Prop. 'Observed group
             totals'); if omitted, totals are unobserved (Prop. 'Unobserved group totals').

    Returns dict(lower, upper, feasible, capacity) where capacity[k] = U_k, the largest
    total group k can have under Cournot. feasible is False when group totals alone (or
    the capacities, if totals are unobserved) rule Cournot out; bounds are then None.
    """
    G = [tuple(map(float, g)) for g in groups]
    for n, t, h, A in G:
        if n < 1 or int(n) != n or t <= 0 or h < 0 or A <= 0:
            raise ValueError("each group needs integer n>=1, t>0, h>=0, A>0")
    U = [n * A / (t + n * h) for n, t, h, A in G]
    if shares is not None:
        if abs(sum(shares) - 1.0) > 1e-8 or min(shares) < 0:
            raise ValueError("group shares must be nonnegative and sum to one")
        if any(S > u + 1e-12 for S, u in zip(shares, U)):
            return dict(lower=None, upper=None, feasible=False, capacity=U)
        lo = sum(S * S / g[0] for S, g in zip(shares, G))
        hi = sum(_group_f(S, *g) for S, g in zip(shares, G))
        return dict(lower=lo, upper=hi, feasible=True, capacity=U)
    if sum(U) < 1.0 - 1e-12:
        return dict(lower=None, upper=None, feasible=False, capacity=U)
    # least concentrated: S_k = min(U_k, n_k z), z chosen so the totals add to one
    lo_z, hi_z = 0.0, 1.0
    for _ in range(200):
        z = 0.5 * (lo_z + hi_z)
        if sum(min(u, g[0] * z) for u, g in zip(U, G)) < 1.0:
            lo_z = z
        else:
            hi_z = z
    S_star = [min(u, g[0] * hi_z) for u, g in zip(U, G)]
    lower = sum(S * S / g[0] for S, g in zip(S_star, G))
    # most concentrated: all but one group at a breakpoint, the remaining group absorbs
    knots = [[j * A / (t + j * h) for j in range(int(n) + 1)] for n, t, h, A in G]
    K, upper = len(G), -1.0
    for r in range(K):
        others = [k for k in range(K) if k != r]
        for pick in itertools.product(*[knots[k] for k in others]):
            S_r = 1.0 - sum(pick)
            if S_r < -1e-12 or S_r > U[r] + 1e-12:
                continue
            S = [0.0] * K
            for k, v in zip(others, pick):
                S[k] = v
            S[r] = max(S_r, 0.0)
            val = sum(_group_f(S[k], *G[k]) for k in range(K))
            upper = max(upper, val)
    return dict(lower=lower, upper=upper, feasible=True, capacity=U)


def group_test(hhi, groups, shares=None):
    """Reject Cournot if the market HHI lies outside group_hhi_bounds (closed interval)."""
    r = group_hhi_bounds(groups, shares)
    if not r["feasible"]:
        r.update(reject=True, reason="group totals exceed capacity")
        return r
    rej = hhi < r["lower"] - 1e-12 or hhi > r["upper"] + 1e-12
    r.update(reject=rej, reason=("HHI too high" if hhi > r["upper"] + 1e-12 else
                                 "HHI too low" if rej else ""))
    return r


# ------------------------------------------------- any substitution pattern (small n)
def polytope_hhi_bounds(M, b, max_n=8):
    """Sharp HHI interval over P = {s >= 0, sum s = 1, M s <= b} (Prop. 'intersection test').

    M : n x n matrix with M = B + Omega o B' (eq. M); b = (a - cost_floor) / Q.
    Enumerates vertices (upper endpoint) and active sets (lower endpoint), so it is
    exact but exponential in n; n is limited to max_n.
    Returns dict(lower, upper, nonempty, positive) where positive says whether P holds a
    strictly positive share vector (required for n active products).
    """
    n = len(M)
    if n > max_n:
        raise ValueError("polytope_hhi_bounds enumerates; n must be at most %d" % max_n)
    rows = [(list(map(float, M[i])), float(b[i])) for i in range(n)]
    rows += [([-1.0 if j == i else 0.0 for j in range(n)], 0.0) for i in range(n)]
    one = [1.0] * n

    def feasible(s):
        return all(sum(r[j] * s[j] for j in range(n)) <= c + 1e-9 for r, c in rows)

    verts = []
    for act in itertools.combinations(range(2 * n), n - 1):
        A = [one] + [rows[k][0] for k in act]
        y = [1.0] + [rows[k][1] for k in act]
        s = _solve(A, y)
        if s is not None and feasible(s):
            verts.append(s)
    if not verts:
        return dict(lower=None, upper=None, nonempty=False, positive=False)
    upper = max(sum(x * x for x in s) for s in verts)
    positive = all(any(s[i] > 1e-9 for s in verts) for i in range(n))
    u = [1.0 / n] * n
    best = None
    for k in range(0, n):
        for act in itertools.combinations(range(2 * n), k):
            G = [one] + [rows[j][0] for j in act]
            h = [1.0] + [rows[j][1] for j in act]
            GG = [[sum(a * c for a, c in zip(G[p], G[q])) for q in range(len(G))] for p in range(len(G))]
            rhs = [h[p] - sum(G[p][j] * u[j] for j in range(n)) for p in range(len(G))]
            lam = _solve(GG, rhs)
            if lam is None:
                continue
            s = [u[j] + sum(G[p][j] * lam[p] for p in range(len(G))) for j in range(n)]
            if feasible(s):
                d2 = sum(x * x for x in s)
                if best is None or d2 < best:
                    best = d2
    return dict(lower=best, upper=upper, nonempty=True, positive=positive)


def min_cost_range(hhi, quantity, M):
    """Smallest range of marginal costs across products that Cournot requires (Prop.
    'smallest cost range'): Q sqrt(H - 1/n) / max_J ||M^{-1} P 1_J||.

    Assumes a common demand intercept and equal row and column sums of M. Enumerates
    the 2^n - 2 proper subsets J, so n is limited to 16. Equality (not just a bound)
    holds for H < 1/(n-1).
    """
    n = len(M)
    if n > 16:
        raise ValueError("n must be at most 16")
    rs = [sum(r) for r in M]
    cs = [sum(M[i][j] for i in range(n)) for j in range(n)]
    if max(rs) - min(rs) > 1e-9 or max(cs) - min(cs) > 1e-9 or abs(rs[0] - cs[0]) > 1e-9:
        raise ValueError("M must have equal row and column sums")
    if hhi < 1.0 / n - 1e-12:
        raise ValueError("hhi cannot be below 1/n")
    Mi = _inverse(M)
    if Mi is None:
        raise ValueError("M must be invertible")
    L, Jbest = 0.0, None
    for mask in range(1, 2 ** n - 1):
        z = [1.0 if mask >> i & 1 else 0.0 for i in range(n)]
        zbar = sum(z) / n
        v = _matvec(Mi, [x - zbar for x in z])
        nv = math.sqrt(sum(x * x for x in v))
        if nv > L + 1e-14:
            L, Jbest = nv, [i for i in range(n) if z[i]]
    rng = quantity * math.sqrt(max(hhi - 1.0 / n, 0.0)) / L
    return dict(range=rng, L=L, high_cost=Jbest, exact=hhi < 1.0 / (n - 1))


# ---------------------------------------------------------------- CES revenue shares
def revenue_share_test(revenue_hhi, n_owners, sigma, epsilon, cost_ratio):
    """Revenue-share test under CES demand (Prop. 'A revenue-share test').

    sigma   : elasticity of substitution across varieties (> 1)
    epsilon : elasticity of demand for the composite good (> 0), with 1/epsilon > 1/sigma
    cost_ratio : floor on marginal cost / price for every product (mu)

    Each owner's markup is alpha + beta R_i with alpha = 1/sigma and
    beta = 1/epsilon - 1/sigma, so a cost floor caps every owner's revenue share at
    b_R = (1 - mu - alpha) / beta. Cournot requires H_R <= F(min(1, b_R)).
    """
    alpha, beta = 1.0 / sigma, 1.0 / epsilon - 1.0 / sigma
    if sigma <= 1 or epsilon <= 0:
        raise ValueError("sigma must exceed 1 and epsilon must be positive")
    if beta <= 0:
        return dict(cap=None, ceiling=None, reject=False,
                    note="beta <= 0: every markup equals alpha and the HHI has no content")
    bR = (1.0 - cost_ratio - alpha) / beta
    if bR < 1.0 / n_owners - 1e-12:
        return dict(cap=bR, ceiling=None, reject=True, note="cap below 1/N: no allocation fits")
    ceil = _cap_ceiling(min(1.0, bR))
    return dict(cap=bR, ceiling=ceil, reject=revenue_hhi > ceil + 1e-12, note="")


# ----------------------------------------------------------- spreads and labor markets
def min_share_spread(hhi, n):
    """Delta(n, H): smallest max_i s_i - min_i s_i over shares with HHI H (Prop. 'inverse')."""
    if n < 2 or int(n) != n:
        raise ValueError("n must be an integer of at least 2")
    if hhi < 1.0 / n - 1e-12 or hhi > 1.0 + 1e-12:
        raise ValueError("hhi must be in [1/n, 1]")
    j = max(int(math.floor(1.0 / hhi + 1e-12)), 1)
    smin = 1.0 / j if abs(1.0 / j - hhi) < 1e-12 else \
        (1.0 + math.sqrt(max(((j + 1) * hhi - 1.0) / j, 0.0))) / (j + 1)
    best = smin
    for k in range(1, n):
        dk = math.sqrt(max(n * hhi - 1.0, 0.0) / (k * (n - k)))
        if k * dk <= 1.0 + 1e-12:
            best = min(best, dk)
    return best


def max_hhi_given_spread(n, spread):
    """Largest HHI among shares whose max-min spread is at most `spread` (eq. Hbar)."""
    if spread <= 0:
        return 1.0 / n
    m = int(math.floor(1.0 / spread + 1e-12))
    vals = [1.0 / n + k * (n - k) / n * spread * spread
            for k in range(0, n + 1) if k * spread <= 1.0 + 1e-12]
    if m + 1 <= n:
        vals.append(m * spread * spread + (1.0 - m * spread) ** 2)
    return min(1.0, max(vals))


def conduct_index(hhi, mean_markdown, psi, n=None, a_bound=None):
    """Market conduct index from the payroll (or employment) HHI and the mean markdown.

    With market inverse supply elasticity psi, employers that place weight y on rivals'
    wage bills have markdowns 1 + psi (s_i + y (1 - s_i)) (eq. coalfoc); y = 0 is Cournot
    hiring and y = 1 joint hiring. The share-weighted mean markdown then identifies

        y = (mean_markdown - 1 - psi H) / (psi (1 - H)).

    Cournot hiring by differentiated employers with within-market inverse elasticity a
    gives the same markdowns at y = a / psi (Prop. 'Differentiated Cournot hiring and
    partial collusion'), so a = psi y is the substitution that reading would require.

    Returns y, a, the Cournot mean markdown 1 + psi H, and, when n is given, the smallest
    markdown spread (largest minus smallest) that the model allows, (1 - y) psi Delta(n, H).
    If a_bound is given, also whether the required a exceeds it.
    """
    if not (0 < hhi < 1):
        raise ValueError("hhi must be in (0, 1); with one employer conduct is not identified")
    y = (mean_markdown - 1.0 - psi * hhi) / (psi * (1.0 - hhi))
    out = dict(y=y, a=psi * y, cournot_mean=1.0 + psi * hhi, joint_mean=1.0 + psi,
               differentiated_cournot_possible=0.0 <= y <= 1.0)
    if n is not None:
        out["min_spread"] = max(1.0 - y, 0.0) * psi * min_share_spread(hhi, n)
    if a_bound is not None:
        out["a_above_bound"] = psi * y > a_bound
    return out


def _payroll_inputs(hhi, totals, counts):
    q = [float(x) for x in totals]
    if abs(sum(q) - 1.0) > 1e-8 or min(q) <= 0:
        raise ValueError("group payroll totals must be positive and sum to one")
    L = [qi * qi / c for qi, c in zip(q, counts)]
    U = [qi * qi for qi in q]
    return q, L, U


def payroll_group_bounds(hhi, totals, counts, a, b, wedge_ranges=None):
    """Sharp bounds on each group's payroll-weighted wedge under independent hiring
    (Prop. 'Dividing the squared radius').

    totals : group payroll shares q_g (sum to one; include a residual group)
    counts : employers per group N_g
    a, b   : labor supply parameters, wedge m_i = a + b s_i
    wedge_ranges : optional list of (low, high) or None per group, from outside evidence

    Returns dict(feasible, J=[(lo, hi)], wedge=[(lo, hi)]); infeasible means the data
    reject independent hiring under the maintained labor supply system.
    """
    q, L, U = _payroll_inputs(hhi, totals, counts)
    lo, hi = list(L), list(U)
    if wedge_ranges is not None:
        for g, rng in enumerate(wedge_ranges):
            if rng is None:
                continue
            l2, h2 = q[g] * (rng[0] - a) / b, q[g] * (rng[1] - a) / b
            lo[g], hi[g] = max(lo[g], l2), min(hi[g], h2)
            if lo[g] > hi[g] + 1e-12:
                return dict(feasible=False, J=None, wedge=None)
    if not (sum(lo) - 1e-12 <= hhi <= sum(hi) + 1e-12):
        return dict(feasible=False, J=None, wedge=None)
    J = []
    for g in range(len(q)):
        jl = max(lo[g], hhi - (sum(hi) - hi[g]))
        jh = min(hi[g], hhi - (sum(lo) - lo[g]))
        J.append((jl, jh))
    W = [(a + b * jl / q[g], a + b * jh / q[g]) for g, (jl, jh) in enumerate(J)]
    return dict(feasible=True, J=J, wedge=W)


def max_wedge_gap(hhi, totals, counts, b, group_a=0, group_b=1):
    """Largest signed difference m_A - m_B between two groups' wedges (Cor. 'Bounds on
    cross-group wedge differences'); swap the groups for the opposite bound."""
    q, L, U = _payroll_inputs(hhi, totals, counts)
    E = hhi - sum(L)
    D = [u - l for u, l in zip(U, L)]
    if E < -1e-12 or E > sum(D) + 1e-12:
        raise ValueError("hhi is outside the range the group totals and counts allow")
    DA, DB = D[group_a], D[group_b]
    DO = sum(D) - DA - DB
    qa, qb = q[group_a], q[group_b]
    return b * (qa / counts[group_a] - qb / counts[group_b]
                + min(E, DA) / qa - max(0.0, E - DA - DO) / qb)


def coordination_weight_bounds(wedge, hhi, totals, counts, a, b, group=0):
    """Weights tau on other members' wage bills consistent with group `group`'s measured
    payroll-weighted wedge (eq. joint), given the market payroll HHI and group totals.
    Returns (tau_low, tau_high) inside [0, 1], or None if no weight fits."""
    r = payroll_group_bounds(hhi, totals, counts, a, b)
    if not r["feasible"]:
        return None
    jl, jh = r["J"][group]
    q2 = totals[group] ** 2
    T = totals[group] * (wedge - a) / b
    lo, hi = 0.0, 1.0
    # (1 - tau) jl + tau q2 <= T  and  T <= (1 - tau) jh + tau q2
    if q2 - jl > 1e-14:
        hi = min(hi, (T - jl) / (q2 - jl))
    elif T < jl - 1e-12:
        return None
    if q2 - jh > 1e-14:
        lo = max(lo, (T - jh) / (q2 - jh))
    elif T > jh + 1e-12:
        return None
    if lo > hi + 1e-12:
        return None
    return (max(lo, 0.0), min(hi, 1.0))
