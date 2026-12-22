"""Tests for cournotsphere.differentiated: the paper's worked examples, and brute force."""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "src"))
from cournotsphere.differentiated import (  # noqa: E402
    group_params, group_hhi_bounds, group_test, polytope_hhi_bounds, min_cost_range,
    revenue_share_test, min_share_spread, max_hhi_given_spread, conduct_index,
    payroll_group_bounds, max_wedge_gap, coordination_weight_bounds)

FOUR_M = [[4, 1, .5, .5], [1, 4, .5, .5], [.5, .5, 4, 1], [.5, .5, 1, 4]]


def close(a, b, tol=1e-9):
    return abs(a - b) <= tol


# ------------------------------------------------------------ worked examples in the paper
def test_four_brands():
    t, A = group_params(2.70, 0.5, 0.5, 1.0, 1.0, 1.0)
    assert close(t, 3) and close(A, 1.2)
    G = [(2, t, .5, A)] * 2
    assert close(group_hhi_bounds(G, [.5, .5])["upper"], 0.267778, 1e-6)      # Table: equal pair totals
    assert close(group_hhi_bounds(G, [.59, .41])["upper"], 0.290278, 1e-6)    # one pair sells 59%
    r = group_hhi_bounds(G)
    assert close(r["upper"], 133 / 450) and close(r["capacity"][0], 0.6)      # no pair totals
    assert group_test(0.30, G)["reject"] and not group_test(0.29, G)["reject"]
    p = polytope_hhi_bounds(FOUR_M, [1.7] * 4)
    assert close(p["upper"], 133 / 450) and close(p["lower"], 0.25) and p["positive"]
    assert close(min_cost_range(0.29, 1.0, FOUR_M)["range"], 0.60)           # $0.60 cost range


def test_too_equal():
    # one of three products capped at 0.10: closest point to equality (0.10, 0.45, 0.45)
    M = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    p = polytope_hhi_bounds(M, [0.10, 1.0, 1.0])
    assert close(p["lower"], 0.415)


def test_ces_example():
    r = revenue_share_test(0.30, 4, sigma=5, epsilon=1, cost_ratio=0.56)
    assert close(r["cap"], 0.30) and close(r["ceiling"], 0.28) and r["reject"]


def test_payroll_examples():
    r = payroll_group_bounds(0.29, [.5, .5], [2, 2], a=.2, b=.8)
    assert close(r["wedge"][0][1], 0.464)
    assert not payroll_group_bounds(0.29, [.5, .5], [2, 2], .2, .8, [(0.48, 0.48), None])["feasible"]
    lo, hi = coordination_weight_bounds(0.48, 0.29, [.5, .5], [2, 2], .2, .8)
    assert close(lo, 2 / 17) and close(hi, 0.40)
    for H in [0.26, 0.30, 0.375, 0.45, 0.49]:                                  # tent: 2b min{H-1/4, 1/2-H}
        assert close(max_wedge_gap(H, [.5, .5], [2, 2], b=.8), 1.6 * min(H - .25, .5 - H))


# ------------------------------------------------------------------------- brute force
def _random_shares(n, rng):
    x = [rng.random() ** rng.choice([1, 2, 4]) for _ in range(n)]
    s = sum(x)
    return [v / s for v in x]


def test_min_share_spread_brute():
    rng = random.Random(1)
    for _ in range(20000):
        n = rng.randint(2, 7)
        s = _random_shares(n, rng)
        H = sum(v * v for v in s)
        assert max(s) - min(s) >= min_share_spread(H, n) - 1e-9
        assert H <= max_hhi_given_spread(n, max(s) - min(s)) + 1e-9


def test_groups_brute():
    rng = random.Random(2)
    for _ in range(300):
        K = rng.randint(2, 3)
        G = [(rng.randint(1, 3), rng.uniform(1, 4), rng.uniform(0, 1.5), rng.uniform(.5, 2)) for _ in range(K)]
        unk = group_hhi_bounds(G)
        if not unk["feasible"]:
            continue
        for _ in range(200):
            n = sum(g[0] for g in G)
            s = _random_shares(n, rng)
            S, k0, ok = [], 0, True
            for (nk, t, h, A) in G:
                Sk = sum(s[k0:k0 + nk])
                ok &= all(t * v + h * Sk <= A + 1e-12 for v in s[k0:k0 + nk])
                S.append(Sk)
                k0 += nk
            if not ok:
                continue
            H = sum(v * v for v in s)
            kn = group_hhi_bounds(G, S)
            assert kn["lower"] - 1e-9 <= H <= kn["upper"] + 1e-9
            assert unk["lower"] - 1e-9 <= H <= unk["upper"] + 1e-9


def test_polytope_matches_groups():
    rng = random.Random(3)
    for _ in range(40):
        n1, n2 = rng.randint(1, 3), rng.randint(1, 3)
        g, h, d, floor = rng.uniform(.2, 1), rng.uniform(0, 1), rng.uniform(.2, 1), 1.0
        a = floor + g + rng.uniform(.3, 2)
        t, A = group_params(a, g, h, d, floor, 1.0)
        G = [(n1, t, h, A), (n2, t, h, A)]
        r = group_hhi_bounds(G)
        if not r["feasible"]:
            continue
        n = n1 + n2
        grp = [0] * n1 + [1] * n2
        # M = B + diag(B) with B_ij = g + h [same group] + d [i = j] (eq. M), b = (a - floor)/Q
        M = [[(g + h if grp[i] == grp[j] else g) + ((g + h + 2 * d) if i == j else 0) for j in range(n)] for i in range(n)]
        p = polytope_hhi_bounds(M, [a - floor] * n)
        assert close(p["upper"], r["upper"], 1e-7), (p, r)


def test_payroll_brute():
    rng = random.Random(4)
    for _ in range(3000):
        counts = [rng.randint(1, 4) for _ in range(3)]
        s = _random_shares(sum(counts), rng)
        q, J, k0 = [], [], 0
        for c in counts:
            part = s[k0:k0 + c]
            q.append(sum(part))
            J.append(sum(v * v for v in part))
            k0 += c
        H = sum(J)
        r = payroll_group_bounds(H, q, counts, a=.3, b=.7)
        assert r["feasible"]
        for g in range(3):
            assert r["J"][g][0] - 1e-9 <= J[g] <= r["J"][g][1] + 1e-9
        gap = .7 * (J[0] / q[0] - J[1] / q[1])
        assert gap <= max_wedge_gap(H, q, counts, b=.7) + 1e-9


def test_conduct_index_brute():
    rng = random.Random(5)
    for _ in range(3000):
        n = rng.randint(2, 6)
        s = _random_shares(n, rng)
        psi, y = rng.uniform(.2, 2), rng.uniform(0, 1)
        mu = [1 + psi * (v + y * (1 - v)) for v in s]
        H = sum(v * v for v in s)
        if H > 1 - 1e-6:
            continue
        r = conduct_index(H, sum(v * m for v, m in zip(s, mu)), psi, n=n)
        assert close(r["y"], y, 1e-8)
        assert max(mu) - min(mu) >= r["min_spread"] - 1e-9
        # differentiated Cournot with a = psi*y gives the same markdowns
        a = r["a"]
        assert all(close(1 + a + (psi - a) * v, m, 1e-9) for v, m in zip(s, mu))


if __name__ == "__main__":
    for name, f in list(globals().items()):
        if name.startswith("test_"):
            f()
            print("ok", name)
