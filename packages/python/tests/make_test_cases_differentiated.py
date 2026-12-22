"""Writes packages/test_cases_differentiated.csv: 300 markets computed in Python, used to
check the R and Stata ports. Run from the packages folder."""
import csv, os, random, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "src"))
from cournotsphere.differentiated import min_share_spread, conduct_index, revenue_share_test

rng = random.Random(20261221)
rows = []
for i in range(300):
    n = rng.randint(2, 12)
    H = 1 / n + (1 - 1 / n) * rng.random() ** 2 * 0.98
    psi = rng.uniform(0.2, 2.0)
    mm = 1 + psi * (H + rng.uniform(-0.1, 1.1) * (1 - H))
    ab = rng.uniform(0, 1)
    sg, ep = rng.uniform(1.5, 10), rng.uniform(0.2, 1.4)
    if 1 / ep <= 1 / sg:
        ep = 0.9 / (1 / sg + 0.05)
    cr = rng.uniform(0, 0.8)
    c = conduct_index(H, mm, psi, n=n, a_bound=ab)
    r = revenue_share_test(H, n, sg, ep, cr)
    rows.append(dict(id=i + 1, hhi=H, n=n, mean_markdown=mm, psi=psi, a_bound=ab, sigma=sg,
                     epsilon=ep, cost_ratio=cr, x_spread=min_share_spread(H, n), x_y=c["y"],
                     x_a=c["a"], x_minspread=c["min_spread"], x_above=int(c["a_above_bound"]),
                     x_cap=r["cap"], x_ceiling="" if r["ceiling"] is None else r["ceiling"],
                     x_reject=int(r["reject"])))
with open("test_cases_differentiated.csv", "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]))
    w.writeheader(); w.writerows(rows)
print(len(rows), "cases written")
