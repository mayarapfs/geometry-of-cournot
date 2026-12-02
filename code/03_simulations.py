"""Rejection rates of Cournot when the conduct that generates sales is known.

Design A (common costs).  Four firms, P = A - Q, cost c q + d q^2/2 with
c = 1, d = 0.5, A = 6.5, so each Cournot firm sells one unit at P = 2.5.
Conduct theta solves P - c = (d + theta) q_i.  Sales are measured with
multiplicative lognormal error (mean one, log s.d. sigma) and price with
additive normal error (s.d. sigma).  Total sales and HHI are computed from
the noisy firm records.

Design B (unequal costs).  Same demand and d; cost intercepts
(0.7, 0.9, 1.1, 1.3), so Cournot sales are (1.2, 1.0667, 0.9333, 0.8) at
P = 2.5.  Alternatives keep the true price and total: the same quantities
assigned to firms in reverse order, and the Cournot deviations from equal
sales scaled by 0.5 or 1.5.  Additive normal errors with s.d. 0.12.

Every test is calibrated to reject 5 percent of 9,999 Cournot draws and is
evaluated on 10,000 fresh draws.  Writes ../results/simulations.json.
"""
import json
from pathlib import Path
import numpy as np

OUT = Path(__file__).resolve().parents[1] / "results"
N, A, C, D = 4, 6.5, 1.0, 0.5
K = 1.0 + D
N_CAL, N_EVAL = 9_999, 10_000


def box_max(total, n, lo, hi):
    w = hi - lo
    r = total - n * lo
    m = np.clip(np.floor(r / np.maximum(w, 1e-300) + 1e-12), 0, n)
    rest = np.maximum(r - m * w, 0.0)
    return n * lo * lo + 2 * lo * r + m * w * w + rest * rest


def min_max_residual(P, Q, H, n=N):
    """Smallest value of max_i |P - C - K q_i| over nonnegative allocations
    with total Q and HHI H (vectorised bisection on the half-width)."""
    x = (P - C) / K
    target = Q * Q * H
    lo_w = np.abs(x - Q / n)                    # needed for adding up
    hi_w = np.abs(x) + Q + 1.0
    for _ in range(60):
        w = 0.5 * (lo_w + hi_w)
        l, u = np.maximum(x - w, 0.0), x + w
        ok = (n * l <= Q + 1e-12) & (Q <= n * u + 1e-12) & (target <= box_max(Q, n, l, u) + 1e-12)
        hi_w = np.where(ok, w, hi_w)
        lo_w = np.where(ok, lo_w, w)
    return K * hi_w


# ----------------------------------------------------------------- design A
def draw_A(q, sigma, m, rng):
    P = A - q.sum()
    qt = q * np.exp(sigma * rng.standard_normal((m, N)) - sigma ** 2 / 2)
    Pt = P + sigma * rng.standard_normal(m)
    return Pt, qt


def stats_A(Pt, qt, cov_inv=None, cs=None):
    Q = qt.sum(axis=1)
    H = (qt ** 2).sum(axis=1) / Q ** 2
    e = Pt[:, None] - C - K * qt
    Hr = np.round(H / 0.01) * 0.01
    out = {
        "firm": np.abs(e).max(axis=1),
        "PQ": np.abs(Pt - C - K * Q / N),
        "PQH": min_max_residual(Pt, Q, H),
        "PQHr": min_max_residual(Pt, Q, np.maximum(1 / N, Hr - 0.005)),
    }
    if cov_inv is not None:
        out["wald_firm"] = np.einsum("ij,jk,ik->i", e, cov_inv, e)
        v_mean, v_dev = cs
        # the same quadratic form under an exchangeable covariance needs only
        # the mean residual (from P, Q) and the squared dispersion (from Q, H)
        out["wald_PQH"] = N * (Pt - C - K * Q / N) ** 2 / v_mean + K ** 2 * Q ** 2 * (H - 1 / N) / v_dev
    return out, e


def design_A(sigma, rng):
    q_c = np.full(N, (A - C) / (N + D + 1.0))
    cases = {"Cournot": q_c}
    for name, th in (("Price taking", 0.0), ("Joint profit maximization", float(N)),
                     ("Common theta = 0.8", 0.8), ("Common theta = 1.2", 1.2)):
        cases[name] = np.full(N, (A - C) / (N + D + th))
    cases["Unequal sales, same P and Q"] = np.array([0.9, 0.9, 1.1, 1.1])
    Pt, qt = draw_A(q_c, sigma, N_CAL, rng)
    _, e = stats_A(Pt, qt)
    cov_inv = np.linalg.inv(np.cov(e.T))
    ebar = e.mean(axis=1)
    cs = (N * ebar.var(), ((e - ebar[:, None]) ** 2).sum(axis=1).mean() / (N - 1))
    cal, _ = stats_A(Pt, qt, cov_inv, cs)
    crit = {k: np.quantile(v, 0.95) for k, v in cal.items()}
    res = {}
    for name, q in cases.items():
        st, _ = stats_A(*draw_A(q, sigma, N_EVAL, rng), cov_inv, cs)
        res[name] = {k: round(100 * float((st[k] > crit[k]).mean()), 1) for k in st}
    return res


# ----------------------------------------------------------------- design B
COSTS = np.array([0.7, 0.9, 1.1, 1.3])
SIG_B = 0.12


def draw_B(q, T, m, rng):
    P = A - q.sum()
    qt = q + SIG_B * rng.standard_normal((m, T, N))
    Pt = P + SIG_B * rng.standard_normal((m, T))
    return Pt, qt


def stats_B(Pt, qt):
    Q = qt.sum(axis=2)
    disp = ((qt - Q[..., None] / N) ** 2).sum(axis=2)       # = Q^2 (H - 1/n)
    m1 = (Pt - COSTS.mean() - K * Q / N).mean(axis=1)       # mean residual
    m2 = disp.mean(axis=1)                                  # mean squared dispersion
    e = (Pt[..., None] - COSTS - K * qt).mean(axis=1)       # firm residuals
    return m1, m2, e


def design_B(T, rng):
    q_c = (2.5 - COSTS) / K
    dev = q_c - q_c.mean()
    cases = {"Cournot": q_c,
             "Same quantities, different firms": q_c[::-1].copy(),
             "Less dispersion in sales": q_c.mean() + 0.5 * dev,
             "More dispersion in sales": q_c.mean() + 1.5 * dev}
    m1, m2, e = stats_B(*draw_B(q_c, T, N_CAL, rng))
    mu = np.array([m1.mean(), m2.mean()])
    S_inv = np.linalg.inv(np.cov(np.vstack([m1, m2])))
    e_mu, e_inv = e.mean(axis=0), np.linalg.inv(np.cov(e.T))

    def tests(m1, m2, e):
        z = np.vstack([m1, m2]).T - mu
        ee = e - e_mu
        return {"firm": np.einsum("ij,jk,ik->i", ee, e_inv, ee),
                "PQ": (m1 - mu[0]) ** 2,
                "PQH": np.einsum("ij,jk,ik->i", z, S_inv, z)}
    cal = tests(m1, m2, e)
    crit = {k: np.quantile(v, 0.95) for k, v in cal.items()}
    res = {}
    for name, q in cases.items():
        st = tests(*stats_B(*draw_B(q, T, N_EVAL, rng)))
        res[name] = {k: round(100 * float((st[k] > crit[k]).mean()), 1) for k in st}
    return res


def main():
    rng = np.random.default_rng(20261122)
    res = {"A_sigma_0.05": design_A(0.05, rng), "A_sigma_0.20": design_A(0.20, rng),
           "B_T1": design_B(1, rng), "B_T16": design_B(16, rng)}
    (OUT / "simulations.json").write_text(json.dumps(res, indent=1))
    for k, v in res.items():
        print(k)
        for name, r in v.items():
            print(f"   {name:36s}", r)


if __name__ == "__main__":
    main()
