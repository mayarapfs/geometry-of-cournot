"""India's July 2009 cut in the customs duty on phosphate rock (5 to 2 percent).

Under Cournot with constant marginal costs and a duty common to all origins,
a seller's first-order condition is P - (1+t) a_i = B q_i, so the vector of
sales in deviation from their mean scales with the tariff factor (1+t) when
pre-duty costs and the demand slope are unchanged.  The program compares the
dispersion radius R of the origins that ship to India in every year before
and after the cut, and across pairs of years without a comparable change.

Writes ../results/policy.json and ../results/india_duty_cut.pdf.  (This calculation
is reported only in a footnote of the paper.)
"""
import json
import math
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
DATA, OUT, FIG = ROOT / "data", ROOT / "results", ROOT / "paper" / "figures"
ETA = 0.97                     # import demand elasticity (Kee, Nicita and Olarreaga)
T0, T1 = 0.05, 0.02            # basic customs duty before and after 7 July 2009

d = pd.concat([pd.read_csv(DATA / "india_phosphate_wits_historical_2006_2009.csv"),
               pd.read_csv(DATA / "india_phosphate_wits_annual.csv")])
d = d[~d.origin.str.contains("World")]
g = d.groupby(["year", "origin"], as_index=False).agg(q=("quantity", "sum"), v=("value_usd_thousands", "sum"))
g["q"] /= 1e9                                           # million tonnes
W = g.pivot(index="origin", columns="year", values="q").fillna(0.0)
V = g.pivot(index="origin", columns="year", values="v").fillna(0.0)
years = list(W.columns)
total = W.sum()
price = V.sum() / total / 1e3                           # USD per tonne (unit value)
S = list(W.index[(W > 0).all(axis=1)])                  # origins shipping every year
n = len(S)


def centered(y):
    q = W.loc[S, y].to_numpy()
    return q - q.mean()


def radius(y):
    return float(np.linalg.norm(centered(y)))


def pair(y0, y1):
    v0, v1 = centered(y0), centered(y1)
    R0, R1 = np.linalg.norm(v0), np.linalg.norm(v1)
    B0, B1 = price[y0] / (ETA * total[y0]), price[y1] / (ETA * total[y1])
    return dict(y0=int(y0), y1=int(y1), R0=float(R0), R1=float(R1), log_change=float(math.log(R1 / R0)),
                cosine=float(v0 @ v1 / (R0 * R1)),
                bound_from_hhi=float(abs(R1 - R0)), matched_change=float(np.linalg.norm(v1 - v0)),
                cost_sd0=float(B0 * R0 / math.sqrt(n)), cost_sd1=float(B1 * R1 / math.sqrt(n)),
                required_cost_change_rms=float(abs(B1 * R1 - B0 * R0) / math.sqrt(n)))


series = [dict(year=int(y), total=float(total[y]), price=float(price[y]),
               share_continuing=float(W.loc[S, y].sum() / total[y]),
               hhi_continuing=float((W.loc[S, y] ** 2).sum() / W.loc[S, y].sum() ** 2),
               R=radius(y), shares={o: float(W.loc[o, y] / total[y]) for o in S}) for y in years]
event = pair(2008, 2010)
predicted = math.log((1 + T1) / (1 + T0))
two_year = [pair(y, y + 2) for y in years if y + 2 in years]
one_year = [pair(y, y + 1) for y in years if y + 1 in years]
placebo2 = [p for p in two_year if p["y0"] >= 2010]      # no pair spans the 2009 cut
placebo1 = [p for p in one_year if p["y0"] >= 2010]
lc2 = np.array([p["log_change"] for p in placebo2])
lc1 = np.array([p["log_change"] for p in placebo1])
res = dict(continuing_origins=S, eta=ETA, predicted_log_change=predicted,
           predicted_ratio=(1 + T1) / (1 + T0), event=event, event_ratio=math.exp(event["log_change"]),
           placebo_two_year=dict(n=len(lc2), sd=float(lc2.std(ddof=1)), mean_abs=float(np.abs(lc2).mean()),
                                 median_abs=float(np.median(np.abs(lc2))), min=float(lc2.min()), max=float(lc2.max()),
                                 n_larger_than_event=int((np.abs(lc2) > abs(event["log_change"])).sum())),
           placebo_one_year=dict(n=len(lc1), sd=float(lc1.std(ddof=1)), median_abs=float(np.median(np.abs(lc1)))),
           series=series, two_year=two_year)
(OUT / "policy.json").write_text(json.dumps(res, indent=1))

BLUE, ORANGE, INK, MUTED, GRID = "#2a78d6", "#eb6834", "#1a1a1a", "#6b6b6b", "#d9d9d9"
plt.rcParams.update({"font.family": "STIXGeneral", "mathtext.fontset": "stix", "font.size": 11,
                     "axes.edgecolor": MUTED, "axes.linewidth": 0.6, "axes.spines.top": False,
                     "axes.spines.right": False, "pdf.fonttype": 42})
fig, ax = plt.subplots(figsize=(6.4, 3.8))
R = [s["R"] for s in series]
ax.plot(years, R, "-o", color=BLUE, lw=1.8, ms=5, mec="white", mew=1)
ax.axvline(2009.5, color=MUTED, lw=1, ls=":")
ax.text(2009.7, max(R) * 0.98, "duty cut from\n5 to 2 percent", fontsize=9.5, color=INK, va="top")
ax.plot([2010], [radius(2008) * (1 + T1) / (1 + T0)], "D", color=ORANGE, ms=7, mec="white", mew=1, zorder=5)
ax.annotate("predicted for 2010\nfrom 2008", (2010, radius(2008) * (1 + T1) / (1 + T0)), xytext=(2011.3, 1.15),
            fontsize=9.5, color=INK, arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.6))
ax.set_ylim(0.8, max(R) * 1.05); ax.set_xticks(range(2006, 2026, 2))
ax.set_ylabel("Dispersion radius of sales (million tonnes)")
ax.grid(axis="y", color=GRID, lw=0.5)
fig.tight_layout(); fig.savefig(OUT / "india_duty_cut.pdf"); plt.close(fig)
print(json.dumps({k: v for k, v in res.items() if k not in ("series", "two_year")}, indent=1))
