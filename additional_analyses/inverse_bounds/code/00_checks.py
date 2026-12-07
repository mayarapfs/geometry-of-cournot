"""Checks of the closed forms in ib_core.py against the paper's algorithm and brute force."""
import itertools, json, math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ib_core import Delta, H_max, min_width, fits

out = {}
# 1. Delta(n,H) vs the paper's min_width on a grid
worst = 0.0; cnt = 0
for n in range(2, 13):
    for H in np.linspace(1.0 / n + 1e-4, 0.999, 300):
        a = Delta(n, H); b = min_width(1.0, H, n)
        worst = max(worst, abs(a - b)); cnt += 1
out["delta_vs_paper_algorithm"] = dict(cases=cnt, max_abs_diff=worst)

# 2. H_max is the inverse of Delta
worst = 0.0
for n in range(2, 13):
    for d in np.linspace(0.001, 1.0, 300):
        h = H_max(n, d)
        if h < 1 - 1e-9:
            worst = max(worst, abs(Delta(n, h) - d))
out["hmax_inverse"] = worst

# 3. brute force for n = 3..6: random share vectors, check spread >= Delta(n,H)
rng = np.random.default_rng(0)
viol = 0; tight = []
for n in range(3, 7):
    s = rng.dirichlet(np.full(n, 0.6), size=400000)
    H = (s ** 2).sum(1); spread = s.max(1) - s.min(1)
    D = np.array([Delta(n, h) for h in H])
    viol += int((spread < D - 1e-9).sum())
    tight.append(float(np.min(spread - D)))
out["brute_force"] = dict(draws=1600000, violations=viol, min_slack_by_n=tight)
print(json.dumps(out, indent=1))
os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results"), exist_ok=True)
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results", "checks.json"), "w"), indent=1)
