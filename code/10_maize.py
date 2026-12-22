"""Kenyan maize traders (Bergquist and Dinerstein 2020, AER): what do a market's
price, total sales, number of traders and HHI say about Cournot?

Unit: market-week (their analysis sample). Inputs from the replication package
(data/Berquist and Dinerstein (2020)/temp): trader_analysis_data_trim.csv
(trader sales and prices) and mkt_week_derivatives.csv (their estimated slope of
inverse demand in each market-week). Individual sales are used only to build
the HHI and for the firm-level benchmark.

Cournot with constant marginal costs c_i implies P - c_i = B q_i, so traders'
costs differ exactly as their sales do: c_i - c_j = -B (q_i - q_j).  Costs are
not observed.  The test asks: if traders' marginal costs in a market-week lie
within a band of width w (at an unknown level), is any division of sales with
the observed total and HHI consistent with Cournot?

Writes results/maize.json and paper/figures/fig8_maize.pdf.
"""
import json, math, os, sys
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from geometry import box_max_squares, smallest_largest_share
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
PKG = os.path.join(ROOT, "data", "Berquist and Dinerstein (2020)", "temp")

t = pd.read_csv(os.path.join(PKG, "trader_analysis_data_trim.csv"))
d = pd.read_csv(os.path.join(PKG, "mkt_week_derivatives.csv"))
t = t.merge(d, on=["market_name", "week"])
rows = []
for (mk, wk), x in t.groupby(["market_name", "week"]):
    q = x.kgs_own_adj.values.astype(float)
    Q = q.sum(); s = q / Q
    rows.append(dict(market=mk, week=int(wk), P=float(x.weighted_price_jt.iloc[0]), Q=Q, n=len(q),
                     B=float(-x.invdQdp_int_sim.iloc[0]), H=float((s ** 2).sum()), smax=float(s.max()),
                     qrange=float(q.max() - q.min()), S1=int(x.S1.iloc[0]), S2=int(x.S2.iloc[0])))
m = pd.DataFrame(rows)
m["eta"] = m.P / (m.B * m.Q)
m.to_csv(os.path.join(ROOT, "data", "maize", "market_weeks.csv"), index=False)


def fits(Q, H, n, W):
    """Is there a division of Q among n traders with HHI H and all quantities
    within some interval of width W?  (The interval's position is free.)"""
    if W <= 0:
        return H <= 1.0 / n + 1e-12
    target = Q * Q * H
    lo_min, lo_max = max(0.0, Q / n - W), Q / n
    # the sum of squares is largest when traders sit at the two ends of the interval,
    # k at the top and n-k at the bottom, so those positions are checked exactly
    cands = [Q / n - k * W / n for k in range(n + 1)] + list(np.linspace(lo_min, lo_max, 201))
    for lo in cands:
        if lo < lo_min - 1e-12 or lo > lo_max + 1e-12:
            continue
        lo = max(lo, 0.0)
        if target <= box_max_squares(Q, n, lo, lo + W) + 1e-9 * Q * Q:
            return True
    return False


def min_width(Q, H, n):
    """Smallest W for which fits() holds (bisection)."""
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


k = m[m.n >= 2].copy()
k["gap_mkt"] = [r.B * min_width(r.Q, r.H, r.n) / r.P for r in k.itertuples()]   # smallest cost gap / price, market-level data
k["gap_firm"] = k.B * k.qrange / k.P                                             # actual implied cost gap / price
k["bound"] = [smallest_largest_share(h) for h in k.H]
assert (k.gap_mkt <= k.gap_firm * (1 + 1e-6) + 1e-9).all(), (k.gap_mkt - k.gap_firm).max()
k["gap_mkt_round"] = [r.B * min_width(r.Q, max(round(r.H, 2), 1.0 / r.n), r.n) / r.P for r in k.itertuples()]
k.to_csv(os.path.join(ROOT, "data", "maize", "market_weeks_tested.csv"), index=False)
WIDTHS = (0.0, 0.05, 0.075, 0.10, 0.15, 0.20, 0.25, 0.30, 0.50, 1.0)
out = dict(market_weeks=int(len(m)), markets=int(m.market.nunique()), one_trader=int((m.n == 1).sum()),
           tested=int(len(k)), n_median_all=float(m.n.median()), n_median_tested=float(k.n.median()),
           n_two=int((k.n == 2).sum()), H_median=float(k.H.median()), smax_median=float(k.smax.median()),
           price_mean=float(k.P.mean()), eta_median=float(k.eta.median()), eta_below_one=int((k.eta < 1).sum()),
           gap_mkt_quantiles={str(p): float(k.gap_mkt.quantile(p)) for p in (.1, .25, .5, .75, .9)},
           gap_firm_quantiles={str(p): float(k.gap_firm.quantile(p)) for p in (.1, .25, .5, .75, .9)},
           floor_zero_cost=dict(hhi=int((k.bound > k.eta).sum()), firm=int((k.smax > k.eta).sum())),
           by_width={str(w): dict(hhi=int((k.gap_mkt > w).sum()), firm=int((k.gap_firm > w).sum()),
                                  hhi_rounded=int((k.gap_mkt_round > w).sum()),
                                  false_rejections_rounded=int(((k.gap_mkt_round > w) & (k.gap_firm <= w)).sum()),
                                  no_hhi=0) for w in WIDTHS})
for lab, sub in (("control", k[(k.S1 == 0) & (k.S2 == 0)]), ("cost_shock", k[k.S1 == 1]), ("entry", k[k.S2 == 1])):
    out["by_arm_" + lab] = dict(n=int(len(sub)), hhi_15=int((sub.gap_mkt > .15).sum()), firm_15=int((sub.gap_firm > .15).sum()))
out["by_n"] = {str(int(n)): dict(n=int(len(s)), hhi_15=int((s.gap_mkt > .15).sum()), firm_15=int((s.gap_firm > .15).sum()))
               for n, s in k.groupby(k.n.clip(upper=7))}
mk = (k.gap_mkt > .15).groupby(k.market).mean()
out["markets_tested"] = int(len(mk)); out["markets_any_15"] = int((mk > 0).sum()); out["markets_half_15"] = int((mk >= .5).sum())
# marginal costs implied by the authors' first-order condition, c_i = P + subsidy - B(q_i + omega Q_-i),
# at their conduct estimate and at Cournot (omega = 0): how much do they differ within a market-week?
omega_hat = float(pd.read_csv(os.path.join(PKG, "general_supply_estimates.csv")).omega_hat.iloc[0])
t["nn"] = t.groupby(["market_name", "week"]).trader_id.transform("size")
out["implied_costs"] = {}
for lab, om in (("authors_conduct", omega_hat), ("cournot", 0.0)):
    t["c"] = t.p_cost_adj_jt + t.invdQdp_int_sim * (t.kgs_own_adj + om * t.kgs_other_adj)
    kk = t[t.nn >= 2]
    gg = kk.groupby(["market_name", "week"])
    rng = (gg.c.max() - gg.c.min()) / gg.weighted_price_jt.first()
    out["implied_costs"][lab] = dict(omega=om, sd_all=float(t.c.std()), sd_within_market_week=float((kk.c - gg.c.transform("mean")).std()),
                                     median_range_over_price=float(rng.median()))
json.dump(out, open(os.path.join(ROOT, "results", "maize.json"), "w"), indent=1)
print(json.dumps(out, indent=1))

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams.update({"font.family": "STIXGeneral", "mathtext.fontset": "stix", "font.size": 10,
                     "axes.spines.top": False, "axes.spines.right": False})
BLUE, ORANGE, GREY = "#195a86", "#c85a2b", "#6b7280"
ws = np.linspace(0, 0.5, 201)
fig, ax = plt.subplots(figsize=(6.4, 3.5))
ax.axvline(15, color="#888888", lw=0.8, ls=":")
ax.text(14.3, 15, "Experimental subsidy\n(15% of price)", color="#555555",
        fontsize=8.5, ha="right", va="center")
ax.plot(100 * ws, [100 * (k.gap_firm > w).mean() for w in ws], color=ORANGE, lw=1.8,
        label="Trader-level test (individual sales observed)")
ax.plot(100 * ws, [100 * (k.gap_mkt > w).mean() for w in ws], color=BLUE, lw=1.8,
        label="Geometric test (market-level HHI and aggregates)")
ax.plot(100 * ws, 0 * ws, color=GREY, lw=1.5, ls="--",
        label="Market-level aggregates without HHI")
p_firm_15 = 100 * (k.gap_firm > 0.15).mean()
p_mkt_15 = 100 * (k.gap_mkt > 0.15).mean()
ax.plot([15], [p_firm_15], "o", color=ORANGE, ms=4.5)
ax.plot([15], [p_mkt_15], "o", color=BLUE, ms=4.5)
ax.text(15.6, p_firm_15 + 1.0, f"{p_firm_15:.0f}%", color=ORANGE, fontsize=8.5, ha="left", va="bottom")
ax.text(14.4, p_mkt_15 - 1.5, f"{p_mkt_15:.0f}%", color=BLUE, fontsize=8.5, ha="right", va="top")
ax.set_xlabel("Assumed bound on cross-trader marginal cost differences (percent of price)")
ax.set_ylabel("Market-weeks rejecting Cournot (percent)")
ax.set_xlim(0, 50); ax.set_ylim(-3, 103)
ax.set_xticks([0, 10, 15, 20, 30, 40, 50])
ax.grid(axis="y", color="#e5e7eb", lw=0.6); ax.set_axisbelow(True)
ax.legend(loc="upper right", fontsize=8.5, frameon=False)
fig.tight_layout()
os.makedirs(os.path.join(ROOT, "paper", "figures"), exist_ok=True)
fig.savefig(os.path.join(ROOT, "paper", "figures", "fig8_maize.pdf"))
fig.savefig(os.path.join(ROOT, "results", "fig8_maize.png"), dpi=110)
