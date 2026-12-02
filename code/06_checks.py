"""Numerical checks of statements in the paper that are not formalized in Lean.
Writes ../results/checks.json."""
import importlib
import json
import math
from pathlib import Path
import numpy as np
from geometry import smallest_largest_share, largest_share_bound

exp = importlib.import_module("01_experiments")
OUT = Path(__file__).resolve().parents[1] / "results"
res = {}

# 1. Attainment of G_L and G_U: scan the circle of divisions for every
#    three-firm outcome and compare the extremes of the largest gain.
a = np.linspace(0, 2 * math.pi, 100_001)
E1 = np.array([-1, 1, 0]) / math.sqrt(2)
E2 = np.array([-1, -1, 2]) / math.sqrt(6)
gap_u = gap_l = 0.0
n_checked = 0
for s in exp.samples():
    if s["n"] != 3:
        continue
    mk = s["mk"]
    for q in s["q"]:
        Q = q.sum(); H = q @ q / Q ** 2; R = Q * math.sqrt(max(H - 1 / 3, 0))
        pts = Q / 3 + R * (np.outer(np.cos(a), E1) + np.outer(np.sin(a), E2))
        ok = ((pts >= mk.k_lo - 1e-9) & (pts <= mk.k_hi + 1e-9)).all(axis=1)
        if ok.sum() < 50:
            continue
        g = mk.gains(np.clip(pts[ok], mk.k_lo, mk.k_hi), menu=False).max(axis=1)
        GU, GL = mk.upper_bound(Q, H, 3), mk.lower_bound(Q, H, 3)
        assert g.max() <= GU + 1e-6 and g.min() >= GL - 1e-6
        gap_u = max(gap_u, (GU - g.max()) / max(GU, 1.0))
        gap_l = max(gap_l, (g.min() - GL) / max(GL, 1.0))
        n_checked += 1
res["bounds_attained_three_firms"] = dict(outcomes=n_checked, max_rel_gap_upper=gap_u, max_rel_gap_lower=gap_l)

# 2. Smallest and largest possible largest share against random share vectors.
rng = np.random.default_rng(7)
viol = 0
for n in (3, 4, 6, 10):
    sh = rng.dirichlet(np.full(n, 0.7), size=200_000)
    H = (sh ** 2).sum(axis=1)
    lo = np.array([smallest_largest_share(h) for h in H[:20_000]])
    hi = np.array([largest_share_bound(h, n) for h in H[:20_000]])
    mx = sh[:20_000].max(axis=1)
    viol += int(((mx < lo - 1e-9) | (mx > hi + 1e-9)).sum())
res["largest_share_bounds_violations"] = viol

# 3. Four-firm example of the reference probability under a share cap.
n, H, cap = 4, 0.30, 0.40
U = largest_share_bound(H, n)
z = rng.standard_normal((2_000_000, n)); z -= z.mean(axis=1, keepdims=True)
z /= np.linalg.norm(z, axis=1, keepdims=True)
sh = 1 / n + math.sqrt(H - 1 / n) * z
res["cap_example"] = dict(smin=smallest_largest_share(H), smax=U,
                          simulated=float((sh.max(axis=1) <= cap).mean()),
                          formula=1 - n * (U - cap) / (2 * (U - 1 / n)),
                          all_shares_positive=bool(sh.min() > 0))

# 4. Policy example.
R0, R1 = 4 * math.sqrt(0.3125 - 0.25), 10 * math.sqrt(0.29 - 0.25)
R0r, R1r = 4 * math.sqrt(0.315 - 0.25), 10 * math.sqrt(0.285 - 0.25)
res["policy_example"] = dict(R0=R0, R1=R1, rms=(R1 - R0) / 2, rms_rounded=(R1r - R0r) / 2)

# 5. Three-firm numbers used in the text.
res["three_firm_example"] = dict(smin_038=smallest_largest_share(0.38),
                                 smax_038_n3=largest_share_bound(0.38, 3),
                                 cap_04_max_hhi=2 * 0.4 ** 2 + 0.2 ** 2)

# 6. Convexity of the deviation gain in own quantity at a fixed total, including
#    the regions where the price is zero or the best response is to sell nothing.
from geometry import Market
rng6 = np.random.default_rng(11)
worst = 0.0
for _ in range(2000):
    A = rng6.uniform(5, 200); B = rng6.uniform(0.1, 5); c = rng6.uniform(0, 1.2 * A); d = rng6.uniform(0, 3)
    K = rng6.uniform(0.2, 3) * A / B
    mk6 = Market(A=A, B=B, c=c, d=d, k_lo=0.0, k_hi=K)
    Q = rng6.uniform(0.05, 1.6) * A / B
    grid = np.linspace(0, min(Q, K), 401)
    f = np.array([mk6._phi(float(x), Q) for x in grid])
    second = f[2:] - 2 * f[1:-1] + f[:-2]
    worst = min(worst, float(second.min() / max(1.0, np.abs(f).max())))
assert worst > -1e-9
res["gain_convex_in_own_quantity"] = dict(markets=2000, grid_points=401, most_negative_second_difference_rel=worst)

# 7. Equality case of smin(H) >= H: equality exactly when 1/H is an integer.
hs = np.linspace(0.02, 1.0, 9801)
gap7 = np.array([smallest_largest_share(h) - h for h in hs])
at_int = max(abs(smallest_largest_share(1 / j) - 1 / j) for j in range(1, 51))
is_int = np.isclose(np.round(1 / hs), 1 / hs, atol=1e-9)
assert gap7.min() > -1e-12 and at_int < 1e-12 and gap7[~is_int].min() > 0
res["smin_equality_case"] = dict(min_gap=float(gap7.min()), max_abs_gap_at_integer_inverse=float(at_int),
                                 min_gap_elsewhere=float(gap7[~is_int].min()))
(OUT / "checks.json").write_text(json.dumps(res, indent=1))
print(json.dumps(res, indent=1))
