"""Inverse cost bounds: what cost dispersion must one believe for Cournot to be admissible?

Part 1 (theory tables and figures, no data):
  - omega*(n, H, eta) = Delta(n, H)/eta, tabulated and plotted (fig_ib1_min_cost_bound)
  - the conduct-HHI plane with iso-markup lines for a market with only n, eta and
    a cost bound (fig_ib2_conduct_plane)
  - the accounting map from variable-cost ratios to marginal markups (fig_ib3_accounting)
Part 2 (Kenyan maize, market_weeks.csv from the paper's data/maize folder):
  - required cost bound per market-week with the HHI (reproduces the paper's numbers)
  - with only P, Q, n and the demand slope: the largest admissible HHI and the band of
    average markups Cournot can produce, by cost bound
Usage: python 01_inverse_bounds.py [path to market_weeks.csv]
(default: the paper's data/maize/market_weeks.csv, three folders up)
"""
import json, math, os, sys
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ib_core import lerner_y, Delta, omega_star, H_max, H_max_cost, avg_lerner, accounting_lerner, smallest_largest_share
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, "..", "results"); FIG = os.path.join(HERE, "..", "figures")
os.makedirs(RES, exist_ok=True); os.makedirs(FIG, exist_ok=True)
plt.rcParams.update({"font.family": "STIXGeneral", "mathtext.fontset": "stix", "font.size": 10,
                     "axes.spines.top": False, "axes.spines.right": False, "svg.fonttype": "none"})
BLUE, ORANGE, GREEN, GREY, PURPLE, RED = "#2a78d6", "#eb6834", "#2e9e6b", "#6b7280", "#7c4dbd", "#c0392b"
out = {}

def save(fig, name):
    fig.savefig(os.path.join(FIG, name + ".png"), dpi=150)
    fig.savefig(os.path.join(FIG, name + ".pdf"))
    plt.close(fig)

# ------------------------------------------------------------------ Part 1
ETA = 2.5
tab = []
for n in (2, 3, 4, 5, 6, 8, 10):
    row = {"n": n}
    for H in (0.15, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.8):
        row[f"H={H}"] = None if H < 1 / n else round(100 * omega_star(n, H, ETA), 1)
    tab.append(row)
pd.DataFrame(tab).to_csv(os.path.join(RES, "table_min_cost_bound_eta2.5.csv"), index=False)
out["table_min_cost_bound_eta2.5_percent_of_price"] = tab
# which closed-form regime is active
reg = {}
for n in range(2, 11):
    Hs = np.linspace(1 / n + 1e-3, 0.999, 400)
    reg[n] = float(np.mean([abs(Delta(n, h) - smallest_largest_share(h)) < 1e-12 for h in Hs]))
out["share_of_H_grid_where_bottom_firms_at_zero"] = reg

fig, ax = plt.subplots(figsize=(6.4, 4.0))
Hs = np.linspace(0.0, 1.0, 801)
cols = {2: GREY, 3: PURPLE, 4: BLUE, 6: GREEN, 10: ORANGE}
for n, c in cols.items():
    x = Hs[Hs >= 1 / n]
    ax.plot(x, [100 * omega_star(n, h, ETA) for h in x], color=c, lw=2 if n == 4 else 1.4)
    ax.text(1 / n - 0.006, 1.0, f"$n={n}$", color=c, ha="right", va="bottom", fontsize=8.5)
x4 = Hs[Hs >= 0.25]
ax.fill_between(x4, [100 * omega_star(4, h, ETA) for h in x4], 45, color=BLUE, alpha=0.08, lw=0)
ax.text(0.33, 36, "Cournot admissible\n($n=4$)", color=BLUE, ha="center", va="center")
ax.text(0.62, 6, "Cournot rejected\n($n=4$)", color=GREY, ha="center", va="center")
ax.axhline(15, color=GREY, lw=0.7, ls=":")
ax.text(0.01, 15.7, "15% bound", color=GREY, fontsize=8)
ax.set_xlim(0, 1); ax.set_ylim(0, 45)
ax.set_xlabel("HHI")
ax.set_ylabel("Smallest bound on cost differences that\nadmits Cournot (percent of price)")
top = ax.secondary_xaxis("top", functions=(lambda h: 100 * h / ETA, lambda L: L * ETA / 100))
top.set_xlabel("Sales-weighted Lerner index under Cournot, $H/\\eta$ (percent)")
ax.grid(axis="y", color="#e5e7eb", lw=0.6); ax.set_axisbelow(True)
fig.tight_layout(); save(fig, "fig_ib1_min_cost_bound")

# conduct plane, n=4, eta=2.5.  Conduct index y in [-1, 1]:
#   y in [-1, 0]: conjectural family, P - c_i = (1+y) B q_i   (y=-1 price taking, y=0 Cournot)
#   y in [0, 1]:  profit-weight family, P - c_i = B (q_i + y Q_-i)  (y=1 joint profit max)
# Needed cost spread / P = (1-|y|) Delta(n,H)/eta;  sales-weighted Lerner = lerner_y(H, y).
n, eta = 4, ETA
Hg = np.linspace(1 / n, 1, 601); yg = np.linspace(-1, 1, 801)
HH, YY = np.meshgrid(Hg, yg)
Dg = np.array([Delta(n, h) for h in Hg])[None, :] * np.ones_like(YY)
need = (1 - np.abs(YY)) * Dg / eta
L = lerner_y(HH, YY, eta)
fig, ax = plt.subplots(figsize=(6.4, 4.4))
for bound, alpha in ((0.25, 0.10), (0.15, 0.10), (0.10, 0.10)):
    ax.contourf(HH, YY, (need > bound).astype(float), levels=[0.5, 1.5], colors=[RED], alpha=alpha)
cs = ax.contour(HH, YY, need, levels=[0.10, 0.15, 0.25], colors=[RED], linewidths=0.9)
ax.clabel(cs, fmt=lambda v: f"cost {100*v:.0f}%", fontsize=8, manual=[(0.85, 0.72), (0.85, 0.55), (0.85, 0.30)])
cl = ax.contour(HH, YY, L, levels=[0.05, 0.10, 0.15, 0.20, 0.30], colors=[BLUE], linewidths=0.9, linestyles="--")
ax.clabel(cl, fmt=lambda v: f"markup {100*v:.0f}%", fontsize=8,
          manual=[(0.33, -0.68), (0.30, -0.25), (0.30, 0.0), (0.30, 0.25), (0.45, 0.55)])
ax.axhline(0, color="black", lw=1.0)
for yv, lab in ((-1, "Price taking"), (0, "Cournot"), (1, "Joint profit maximization")):
    ax.text(0.995, yv + (0.04 if yv < 1 else -0.04), lab, ha="right", va="bottom" if yv < 1 else "top", fontsize=8.5)
ax.set_xlabel("HHI (not observed)"); ax.set_ylabel("Conduct")
ax.set_yticks([-1, -0.5, 0, 0.5, 1]); ax.set_xlim(0.25, 1); ax.set_ylim(-1, 1)
fig.tight_layout(); save(fig, "fig_ib2_conduct_plane")

# accounting map
v = np.linspace(0.5, 1.0, 201)
fig, ax = plt.subplots(figsize=(6.4, 4.0))
for g, c in ((0.8, GREEN), (0.9, PURPLE), (1.0, "black"), (1.1, BLUE), (1.25, ORANGE)):
    ax.plot(100 * (1 - v), 100 * accounting_lerner(v, g), color=c, lw=1.6 if g == 1 else 1.1)
    ax.text(50.5, 100 * accounting_lerner(0.5, g), f"$\\gamma={g}$", color=c, va="center", fontsize=9)
lo, hi15 = 1 / (n * eta), H_max_cost(n, eta, 0.15) / eta
ax.axhspan(100 * lo, 100 * hi15, color=BLUE, alpha=0.12, lw=0)
ax.text(30, 100 * lo - 1.0, "Cournot band: $n=4$, $\\eta=2.5$, costs within 15% of price", color=BLUE, va="top", fontsize=8.5)
ax.axhline(100 / eta, color=GREY, lw=0.8, ls="--")
ax.text(2, 100 / eta + 1.5, "Monopoly or joint profit maximization, $1/\\eta$", color=GREY, fontsize=8.5)
ax.set_xlim(0, 56); ax.set_ylim(-15, 60)
ax.set_xlabel("Accounting margin over variable cost, $1-v$ (percent of revenue)")
ax.set_ylabel("Sales-weighted marginal Lerner index\n$1-\\gamma v$ (percent)")
ax.axhline(0, color="black", lw=0.5)
ax.grid(axis="y", color="#e5e7eb", lw=0.6); ax.set_axisbelow(True)
fig.tight_layout(); save(fig, "fig_ib3_accounting")
out["accounting_band_n4_eta2.5_15pct"] = dict(lerner_low=lo, lerner_high=hi15, monopoly=1 / eta)

# ------------------------------------------------------------------ Part 2: maize
m = pd.read_csv(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "..", "data", "maize", "market_weeks.csv"))
k = m[m.n >= 2].copy().reset_index(drop=True)
k["sd_share"] = np.sqrt((k.H - 1 / k.n) / k.n)
k["omega_star"] = [omega_star(int(r.n), r.H, r.eta) for r in k.itertuples()]
k["omega_two_sd"] = 2 * k.sd_share / k.eta
k["omega_firm"] = k.B * k.qrange / k.P
assert (k.omega_star <= k.omega_firm + 1e-9).all()
q = lambda s: {str(p): round(float(s.quantile(p)), 4) for p in (.1, .25, .5, .75, .9)}
out["maize_required_bound_with_hhi"] = dict(market_weeks=len(k), omega_star=q(k.omega_star),
                                           two_sd_over_eta=q(k.omega_two_sd), with_traders_sales=q(k.omega_firm))
BOUNDS = (0.05, 0.10, 0.15, 0.25, 0.50)
rows = {}
for b in BOUNDS:
    hm = np.array([H_max(int(r.n), r.eta * b) for r in k.itertuples()])
    hm0 = np.array([H_max_cost(int(r.n), r.eta, b, floor_share=0.0) for r in k.itertuples()])
    rows[str(b)] = dict(
        rejections_with_hhi=int((k.H > hm + 1e-12).sum()),
        Hmax_quantiles=q(pd.Series(hm)),
        Hmax_with_zero_cost_floor_quantiles=q(pd.Series(hm0)),
        any_hhi_admissible=int((hm >= 1 - 1e-12).sum()),
        cournot_lerner_band_median=[round(float(np.median(1 / (k.n * k.eta))), 4), round(float(np.median(np.minimum(hm, 1) / k.eta)), 4)])
    k[f"Hmax_{b}"] = hm
out["maize_without_hhi"] = rows
k["lerner_cournot"] = k.H / k.eta
k["lerner_jpm"] = 1 / k.eta
out["maize_markups"] = dict(cournot_H_over_eta=q(k.lerner_cournot), joint_profit_max_1_over_eta=q(k.lerner_jpm),
                            lowest_cournot_1_over_n_eta=q(1 / (k.n * k.eta)))
# conduct range in the median-like market for an accounting markup band (y index above)
n, eta = 4, float(k.eta.median())
res = {}
Hgrid = np.linspace(1 / n, 1, 1501); ygrid = np.linspace(-1, 1, 2001)
HH2, YY2 = np.meshgrid(Hgrid, ygrid)
D2 = np.array([Delta(n, h) for h in Hgrid])[None, :]
need2 = (1 - np.abs(YY2)) * D2 / eta; L2 = lerner_y(HH2, YY2, eta)
for (Llo, Lhi) in ((0.05, 0.10), (0.10, 0.15), (0.15, 0.20), (0.20, 0.30), (0.30, 0.40)):
    for b in (0.10, 0.15, 0.25):
        ok = (L2 >= Llo) & (L2 <= Lhi) & (need2 <= b + 1e-12)
        ys = YY2[ok]
        ok0 = ok & (np.abs(YY2) < 1e-9)
        res[f"L in [{Llo},{Lhi}], bound {b}"] = dict(
            conduct_range=None if ys.size == 0 else [round(float(ys.min()), 3), round(float(ys.max()), 3)],
            cournot_admissible=bool(ok0.any()),
            cournot_HHI_range=None if not ok0.any() else [round(float(HH2[ok0].min()), 3), round(float(HH2[ok0].max()), 3)])
out["conduct_range_n4_median_eta"] = dict(eta=eta, index="-1 price taking, 0 Cournot, 1 joint profit maximization", ranges=res)
cols = ["market", "week", "n", "P", "Q", "B", "eta", "H", "omega_star", "omega_two_sd", "omega_firm",
        "lerner_cournot", "lerner_jpm"] + [f"Hmax_{b}" for b in BOUNDS]
k[cols].round(6).to_csv(os.path.join(RES, "maize_inverse_bounds.csv"), index=False)

# maize figure: (a) required bound with the HHI by traders; (b) HHI ceiling from P, Q, n, slope alone
fig, (ax, bx) = plt.subplots(1, 2, figsize=(9.6, 3.9))
ns = sorted(k.n.clip(upper=7).unique())
for i, nn in enumerate(ns):
    sub = k[k.n.clip(upper=7) == nn]
    ax.scatter(np.full(len(sub), i) + np.random.default_rng(int(nn)).uniform(-0.18, 0.18, len(sub)),
               100 * sub.omega_star, s=6, color=BLUE, alpha=0.45, lw=0)
    ax.plot([i - 0.3, i + 0.3], [100 * sub.omega_star.median()] * 2, color="black", lw=1.5)
ax.axhline(15, color=GREY, lw=0.7, ls=":")
ax.set_xticks(range(len(ns))); ax.set_xticklabels([str(x) if x < 7 else "7+" for x in ns])
ax.set_xlabel("Traders in the market-week"); ax.set_ylabel("Smallest cost bound admitting\nCournot (percent of price)")
ax.set_ylim(0, 100); ax.set_title("(a) With the HHI", fontsize=10)
rej = k.H > k["Hmax_0.15"] + 1e-12
bx.scatter(k["Hmax_0.15"][~rej], k.H[~rej], s=7, color=BLUE, alpha=0.5, lw=0, label="Admissible")
bx.scatter(k["Hmax_0.15"][rej], k.H[rej], s=7, color=RED, alpha=0.5, lw=0, label="Rejected")
bx.plot([0, 1], [0, 1], color=GREY, lw=0.8)
bx.set_xlim(0, 1.02); bx.set_ylim(0, 1.02)
bx.set_xlabel("Largest admissible HHI at a 15% bound\n(from price, sales, traders and demand slope)")
bx.set_ylabel("Observed HHI"); bx.set_title("(b) HHI ceiling without the HHI", fontsize=10)
bx.legend(frameon=False, loc="upper left", fontsize=8.5)
fig.tight_layout(); save(fig, "fig_ib4_maize")

# accounting worked example: operating margin, fixed-cost share range, gamma range
ex = {}
for pi in (0.05, 0.10, 0.20):
    for (flo, fhi) in ((0.0, 0.05), (0.0, 0.10)):
        for (glo, ghi) in ((0.95, 1.05), (0.9, 1.1), (0.8, 1.25)):
            lo_ = 1 - ghi * (1 - pi - flo); hi_ = 1 - glo * (1 - pi - fhi)
            ex[f"pi={pi}, f in [{flo},{fhi}], gamma in [{glo},{ghi}]"] = [round(lo_, 3), round(hi_, 3)]
out["accounting_examples_lerner_range"] = ex
# Bergquist-Dinerstein conduct estimate (1.07 on their scale, as reported in the paper's Section 8)
wbd = 1.07
out["maize_markups"]["authors_conduct_1.07"] = q((wbd + (1 - wbd) * k.H) / k.eta)
# Cournot with HHI and average markup but no elasticity: eta = H / Lbar, omega* = Delta * Lbar / H
out["ratio_Delta_over_H"] = {str(n): {str(H): round(Delta(n, H) / H, 3) for H in (0.3, 0.4, 0.5, 0.6, 0.8) if H >= 1 / n}
                             for n in (3, 4, 5, 6, 8)}
json.dump(out, open(os.path.join(RES, "inverse_bounds.json"), "w"), indent=1)
print(json.dumps(out, indent=1))
