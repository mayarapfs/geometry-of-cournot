"""Robustness of the maize application (Appendix A.2).  Run after 10_maize.py.

1. Sampling uncertainty over markets: block bootstrap of markets for the share of
   market-weeks rejected.
2. Demand: the authors' simple specification P = a - kappa Q^delta, whose slope at the
   observed outcome is delta (a - P) / Q, with their 1,000 bootstrap draws of (delta, a).
3. Persistence: are the same traders large from one week to the next?
Writes results/maize_robustness.json.
"""
import json, os, sys
import numpy as np, pandas as pd
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
PKG = os.path.join(ROOT, "data", "Berquist and Dinerstein (2020)", "temp")
k = pd.read_csv(os.path.join(ROOT, "data", "maize", "market_weeks_tested.csv"))
rng = np.random.default_rng(20261123)
out = {}

# 1. block bootstrap over markets
mk = k.market.unique()
groups = {m: k[k.market == m] for m in mk}
out["bootstrap_markets"] = {}
for w in (0.10, 0.15, 0.25):
    draws = []
    for _ in range(2000):
        s = pd.concat([groups[m] for m in rng.choice(mk, len(mk))])
        draws.append([(s.gap_mkt > w).mean(), (s.gap_firm > w).mean(), (s.gap_mkt > w).sum() / max((s.gap_firm > w).sum(), 1)])
    d = np.array(draws)
    out["bootstrap_markets"][str(w)] = dict(share_hhi=float((k.gap_mkt > w).mean()), ci_hhi=[float(x) for x in np.percentile(d[:, 0], [2.5, 97.5])],
                                            share_firm=float((k.gap_firm > w).mean()), ci_firm=[float(x) for x in np.percentile(d[:, 1], [2.5, 97.5])],
                                            detected=float((k.gap_mkt > w).sum() / (k.gap_firm > w).sum()), ci_detected=[float(x) for x in np.percentile(d[:, 2], [2.5, 97.5])])
med = k.groupby("market").gap_mkt.median()
out["markets_median_gap_above_15"] = int((med > .15).sum()); out["markets"] = int(len(med))

# 2. simple demand specification
sd = pd.read_csv(os.path.join(PKG, "simple_demand_estimates.csv")).iloc[0]
boot = pd.read_csv(os.path.join(PKG, "simple_demand_bootstrap.csv"), header=None, names=["delta", "a"])
ratio = k.gap_mkt * k.P / k.B          # smallest range of quantities, W: gap = B W / P
ratio_f = k.gap_firm * k.P / k.B
def gaps(delta, a):
    B = delta * np.maximum(a - k.P, 0) / k.Q
    return B * ratio / k.P, B * ratio_f / k.P, B
gm, gf, Bs = gaps(sd.delta, sd.a)
out["simple_demand"] = dict(delta=float(sd.delta), a=float(sd.a), elasticity_median=float((k.P / (Bs * k.Q)).median()),
                            median_gap=float(gm.median()),
                            by_width={str(w): dict(hhi=int((gm > w).sum()), firm=int((gf > w).sum())) for w in (0.15, 0.25, 0.5, 1.0)})
G = np.array([gaps(r.delta, r.a)[0].values for r in boot.itertuples()])       # draws x market-weeks
lo = np.percentile(G, 5, axis=0)                                               # 5th percentile of the required gap
out["simple_demand"]["by_width_5th_percentile"] = {str(w): int((lo > w).sum()) for w in (0.15, 0.25, 0.5, 1.0)}
out["simple_demand"]["bootstrap_draws"] = int(len(boot))
out["general_vs_simple_slope_ratio_median"] = float((Bs / k.B).median())

# 3. persistence of traders' shares
t = pd.read_csv(os.path.join(PKG, "trader_analysis_data_trim.csv"))
t["share"] = t.kgs_own_adj / t.groupby(["market_name", "week"]).kgs_own_adj.transform("sum")
t["n"] = t.groupby(["market_name", "week"]).trader_id.transform("size")
t = t[t.n >= 2].sort_values(["market_name", "trader_id", "week"])
t["rel"] = t.share * t.n                       # share relative to the equal share
weeks = sorted(t.week.unique()); nxt = {w: weeks[i + 1] for i, w in enumerate(weeks[:-1])}
a = t[["market_name", "trader_id", "week", "rel"]].copy(); a["week_next"] = a.week.map(nxt)
nx = t[["market_name", "trader_id", "week", "rel"]].rename(columns={"week": "week_next", "rel": "rel_next"})
b = a.merge(nx, on=["market_name", "trader_id", "week_next"])
out["persistence"] = dict(pairs=int(len(b)), corr_relative_share=float(np.corrcoef(b.rel, b.rel_next)[0, 1]),
                          corr_log=float(np.corrcoef(np.log(b.rel), np.log(b.rel_next))[0, 1]),
                          trader_weeks=int(len(t)), traders=int(t.trader_id.nunique()))
json.dump(out, open(os.path.join(ROOT, "results", "maize_robustness.json"), "w"), indent=1)
print(json.dumps(out, indent=1))
