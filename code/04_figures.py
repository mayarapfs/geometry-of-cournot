"""Figures for the paper.  Reads ../results and writes ../paper/figures/*.pdf."""
import json
import math
from pathlib import Path
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
from geometry import Market, smallest_largest_share, largest_share_bound

ROOT = Path(__file__).resolve().parents[1]
RES, FIG = ROOT / "results", ROOT / "paper" / "figures"
FIG.mkdir(parents=True, exist_ok=True)

BLUE, ORANGE = "#2a78d6", "#eb6834"
INK, MUTED, GRID = "#1a1a1a", "#6b6b6b", "#d9d9d9"
plt.rcParams.update({
    "font.family": "STIXGeneral", "mathtext.fontset": "stix", "font.size": 11,
    "axes.edgecolor": MUTED, "axes.linewidth": 0.6, "axes.labelcolor": INK,
    "xtick.color": MUTED, "ytick.color": MUTED, "xtick.labelcolor": INK, "ytick.labelcolor": INK,
    "axes.spines.top": False, "axes.spines.right": False, "pdf.fonttype": 42,
    "legend.frameon": False,
})

E1 = np.array([-1, 1, 0]) / math.sqrt(2)
E2 = np.array([-1, -1, 2]) / math.sqrt(6)


def plane(s):
    s = np.atleast_2d(s)
    return s @ E1, s @ E2


def circle3(H, total=1.0, m=721):
    """Points with sum = total and HHI = H for three firms (in the plane)."""
    r = total * math.sqrt(H - 1 / 3)
    a = np.linspace(0, 2 * math.pi, m)
    pts = total / 3 + r * (np.outer(np.cos(a), E1) + np.outer(np.sin(a), E2))
    return pts


def fig_two_firms():
    fig, ax = plt.subplots(figsize=(4.3, 4.3))
    a = np.linspace(0, math.pi / 2, 300)
    for H, ls in ((0.5, ":"), (0.625, "-")):
        r = math.sqrt(H)
        ax.plot(r * np.cos(a), r * np.sin(a), color=BLUE, lw=1.6, ls=ls)
    ax.plot([0, 1], [1, 0], color=INK, lw=1.4)
    ax.plot([0.75, 0.25], [0.25, 0.75], "o", color=ORANGE, ms=7, zorder=5, mec="white", mew=1.2)
    ax.plot([0.5], [0.5], "o", color=MUTED, ms=6, zorder=5, mec="white", mew=1.2)
    ax.annotate("(0.75, 0.25)", (0.75, 0.25), xytext=(0.79, 0.29), color=INK, fontsize=10)
    ax.annotate("(0.25, 0.75)", (0.25, 0.75), xytext=(0.29, 0.79), color=INK, fontsize=10)
    ax.annotate("equal shares", (0.5, 0.5), xytext=(0.20, 0.36), color=MUTED, fontsize=10,
                arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.6))
    ax.text(0.04, 0.985, r"$s_1+s_2=1$", color=INK, fontsize=10, va="bottom")
    ax.text(0.815, 0.025, r"$H=0.625$", color=INK, fontsize=10)
    ax.text(0.69, 0.025, r"$H=0.5$", color=INK, fontsize=10, ha="right")
    ax.set_xlim(0, 1.05); ax.set_ylim(0, 1.05); ax.set_aspect("equal")
    ax.set_xlabel(r"Share of firm 1, $s_1$"); ax.set_ylabel(r"Share of firm 2, $s_2$")
    ax.set_xticks([0, 0.25, 0.5, 0.75, 1]); ax.set_yticks([0, 0.25, 0.5, 0.75, 1])
    fig.tight_layout(); fig.savefig(FIG / "fig1_two_firms.pdf"); plt.close(fig)


def draw_simplex(ax, labels=True):
    V = np.eye(3)
    x, y = plane(np.vstack([V, V[:1]]))
    ax.plot(x, y, color=INK, lw=1.2)
    if labels:
        for i, (dx, dy) in enumerate(((-0.02, -0.06), (0.02, -0.06), (0, 0.035))):
            px, py = plane(V[i])
            ax.text(px[0] + dx, py[0] + dy, rf"$s_{i+1}=1$", ha="center", va="center", fontsize=10)
    ax.set_aspect("equal"); ax.axis("off")


def fig_three_firms():
    BLUE, ORANGE = "#195a86", "#c85a2b"   # palette of the maize and coal figures
    fig, axes = plt.subplots(1, 2, figsize=(8.6, 4.0))
    ax = axes[0]
    draw_simplex(ax)
    for H, lab in ((0.36, "0.36"), (0.5, "0.50"), (0.62, "0.62")):
        pts = circle3(H)
        ok = (pts >= -1e-9).all(axis=1)
        x, y = plane(pts)
        x, y = np.where(ok, x, np.nan), np.where(ok, y, np.nan)
        ax.plot(x, y, color=BLUE, lw=1.5)
        r = math.sqrt(H - 1 / 3)
        ax.text(0, r + 0.012, rf"$H={lab}$", color=INK, fontsize=9, ha="center", va="bottom")
    px, py = plane(np.full(3, 1 / 3))
    ax.plot(px, py, "o", color=MUTED, ms=4)
    ax.set_title("A. HHI level sets are circles in the share simplex", fontsize=11, loc="left")

    ax = axes[1]
    draw_simplex(ax)
    cap = np.array([[0.4, 0.4, 0.2], [0.4, 0.2, 0.4], [0.2, 0.4, 0.4]])
    x, y = plane(cap)
    ax.add_patch(Polygon(np.c_[x, y], closed=True, fc=ORANGE, ec="none", alpha=0.25))
    ax.add_patch(Polygon(np.c_[x, y], closed=True, fill=False, ec=ORANGE, lw=1.5))
    for H, ls, lab in ((0.345, "--", "0.345"), (0.38, "-", "0.38")):
        x, y = plane(circle3(H))
        ax.plot(x, y, color=BLUE, lw=1.5, ls=ls)
        r = math.sqrt(H - 1 / 3)
        if lab == "0.38":
            ax.text(0, r + 0.012, rf"$H={lab}$", color=INK, fontsize=9, ha="center", va="bottom")
        else:
            ax.annotate(rf"$H={lab}$", (r * 0.92, -r * 0.39), xytext=(0.36, -0.20), fontsize=9, color=INK,
                        arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.6), ha="left", va="center")
    ax.annotate("Cournot possible:\nno share above 0.4", (0.03, 0.03), xytext=(0.47, 0.12), fontsize=9, color=INK,
                arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.6), ha="left", va="center")
    ax.set_title("B. Testing Cournot: HHI circle vs. share-cap region", fontsize=11, loc="left")
    fig.tight_layout()
    fig.savefig(FIG / "fig2_three_firms.pdf")
    plt.close(fig)


def fig_largest_share():
    fig, ax = plt.subplots(figsize=(6.2, 4.2))
    H = np.linspace(0.02, 1, 800)
    ax.plot(H, [smallest_largest_share(h) for h in H], color=BLUE, lw=2, zorder=4)
    ax.plot(H, H, color=MUTED, lw=1, ls=":")
    ax.plot([], [], color=BLUE, lw=2, label=r"Smallest possible, $\underline{s}(H)$")
    for n, ls in ((3, "-"), (5, "--"), (20, "-.")):
        hh = H[H >= 1 / n]
        ax.plot(hh, [largest_share_bound(h, n) for h in hh], color=ORANGE, lw=1.5, ls=ls,
                label=rf"Largest possible, $n={n}$")
    ax.plot([], [], color=MUTED, lw=1, ls=":", label="45-degree line")
    ax.legend(loc="lower right", fontsize=9.5)
    ax.set_xlabel("HHI"); ax.set_ylabel("Share of the largest firm")
    ax.set_xlim(0, 1); ax.set_ylim(0, 1.02)
    ax.grid(color=GRID, lw=0.5)
    fig.tight_layout(); fig.savefig(FIG / "fig3_largest_share.pdf"); plt.close(fig)


def fig_lab_geometry(df):
    row = df[(df.study == "Baseline") & (df.market == "HNO2004-n3-g6") & (df.period == 2)].iloc[0]
    raw = pd.read_csv(ROOT / "data" / "hno2004_data_two_are_few.tab", sep="\t").dropna(how="all")
    q = raw[(raw.TREATM == 3) & (raw.GROUP == 6) & (raw.PERIOD == 2)][["Q1", "Q2", "Q3"]].to_numpy(float)[0]
    mk = Market(A=100, c=1, k_lo=0, k_hi=100)
    Q, H = row.Q, row.H
    tol = 0.05 * row.nash_profit
    l, u = mk.interval(Q, 3, tol)
    fig, ax = plt.subplots(figsize=(4.8, 4.4))
    # polygon: {q : sum = Q, l <= q_i <= u}
    verts = []
    for i in range(3):
        for j in range(3):
            if i == j:
                continue
            k = 3 - i - j
            for a in (l, u):
                for b in (l, u):
                    c = Q - a - b
                    if l - 1e-9 <= c <= u + 1e-9:
                        v = np.zeros(3); v[i], v[j], v[k] = a, b, c
                        verts.append(v)
    verts = np.unique(np.round(np.array(verts), 8), axis=0)
    x, y = plane(verts - Q / 3)
    order = np.argsort(np.arctan2(y, x))
    ax.add_patch(Polygon(np.c_[x[order], y[order]], closed=True, fc=ORANGE, ec=ORANGE, alpha=0.30, lw=1))
    x, y = plane(circle3(H, Q) - Q / 3)
    ax.plot(x, y, color=BLUE, lw=1.6)
    x, y = plane(q - Q / 3)
    ax.plot(x, y, "o", color=INK, ms=6, mec="white", mew=1, zorder=5)
    ax.annotate(f"actual sales\n({q[0]:g}, {q[1]:g}, {q[2]:g})", (x[0], y[0]), xytext=(x[0] + 3.2, y[0] + 2.2),
                fontsize=9, color=INK, arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.6))
    ax.plot([0], [0], "o", color=MUTED, ms=4)
    ax.text(0, -1.7, "equal sales", color=MUTED, fontsize=9, ha="center", va="top")
    ax.text(0, 3.2, "gain within\ntolerance", color=INK, fontsize=9, ha="center", va="center")
    r = Q * math.sqrt(H - 1 / 3)
    ax.text(-r * 0.74 - 0.5, -r * 0.74 - 0.5, "total sales and\nHHI as observed", color=BLUE, fontsize=9, ha="right", va="top")
    lim = r * 1.45
    ax.set_xlim(-lim * 1.25, lim * 1.1); ax.set_ylim(-lim, lim); ax.set_aspect("equal"); ax.axis("off")
    fig.tight_layout(); fig.savefig(FIG / "fig4_lab_geometry.pdf"); plt.close(fig)
    return dict(Q=float(Q), H=float(H), q=q.tolist(), l=float(l), u=float(u), tol=float(tol),
                RL_PQ=float(row.RL_PQ), RL_PQH=float(row.RL_PQH), firm_gain=float(row.firm_gain),
                nash_profit=float(row.nash_profit), nash_total=99 * 3 / 4)


def fig_tolerance(res):
    a = res["All"]
    tols = [0, 1, 5, 10, 25]
    keys = ["tol_0.00", "tol_0.01", None, "tol_0.10", "tol_0.25"]
    pq, pqh = [], []
    for k in keys:
        if k is None:
            pq.append(a["PQ"]["reject"] / a["firm_fail"]); pqh.append(a["PQH"]["reject"] / a["firm_fail"])
        else:
            pq.append(a[k]["PQ_reject"] / a[k]["firm_fail"]); pqh.append(a[k]["PQH_reject"] / a[k]["firm_fail"])
    fig, ax = plt.subplots(figsize=(5.8, 3.9))
    xs = range(len(tols))
    ax.plot(xs, 100 * np.array(pqh), "-o", color=BLUE, lw=2, ms=7, mec="white", mew=1.2)
    ax.plot(xs, 100 * np.array(pq), "--s", color=ORANGE, lw=2, ms=7, mec="white", mew=1.2)
    ax.text(4.08, 100 * pqh[-1], "price, total sales,\nand HHI", color=INK, fontsize=9.5, va="center")
    ax.text(4.08, 100 * pq[-1], "price and\ntotal sales", color=INK, fontsize=9.5, va="center")
    ax.set_xticks(list(xs)); ax.set_xticklabels([f"{t}" for t in tols])
    ax.set_xlim(-0.2, 5.3); ax.set_ylim(50, 102)
    ax.set_xlabel("Tolerance (percent of one-period Cournot profit)")
    ax.set_ylabel("Firm-level failures detected (percent)")
    ax.grid(axis="y", color=GRID, lw=0.5)
    fig.tight_layout(); fig.savefig(FIG / "fig5_tolerance.pdf"); plt.close(fig)
    return dict(tolerance=tols, PQ=[round(100 * v, 1) for v in pq], PQH=[round(100 * v, 1) for v in pqh])


def main():
    df = pd.read_csv(RES / "experiments_rounds.csv")
    res = json.loads((RES / "experiments.json").read_text())
    fig_two_firms(); fig_three_firms(); fig_largest_share()
    ex = fig_lab_geometry(df)
    tol = fig_tolerance(res)
    (RES / "figure_numbers.json").write_text(json.dumps(dict(example=ex, tolerance=tol), indent=1))
    print(json.dumps(dict(example=ex, tolerance=tol), indent=1))


if __name__ == "__main__":
    main()
