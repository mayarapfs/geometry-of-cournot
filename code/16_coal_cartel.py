"""Coal cartel application: Cournot tests in Belgian coal labor markets, 1845-1913.

Data: replication package of Delabastita and Rubens, "Colluding against Workers"
(JPE 2025), Harvard Dataverse doi:10.7910/DVN/FG1JSE, copied to
data/delabastita_rubens_2025/.

Inputs
  data/temp/tempap.dta      main-run file saved by dr_main.do (markdowns md_bb1 from the
                            GMM production function with free returns to scale; shares
                            semp_dq4; market dq4id x yr; Psi = bw_iv_dq4 = 1.009)
  data/temp/bsestimates.dta 200 bootstrap draws of the production function (bl, bm)

Model (Delabastita and Rubens, eqs. 7, 10, 12)
  markdown mu_i = MRPL_i / W = 1 + Psi * kappa_i,
  Cournot with homogeneous employers: kappa_i = s_i; full collusion: kappa_i = 1.
  Conduct family: kappa_i = s_i + y (1 - s_i), y in [0, 1].
  Differentiated employers (nested CES, Cournot): mu_i = 1 + a + (Psi - a) s_i with
  a = within-market inverse supply elasticity. This is the same family with a = Psi * y.

Market-level statistics (no firm identities)
  n, H (employment shares), employment-weighted mean markdown mubar. Because
  mu_i = (bl/bm) (WM_i / WL_i) and wages are equal within a market, mubar equals
  (bl/bm) x market materials bill / market payroll up to within-market wage differences.

Tests per market-year with n >= 2 and markdowns for every active mine
  level:  mubar = 1 + Psi (y + (1 - y) H)          -> y_M  (Cournot: y = 0)
  spread: max mu - min mu >= (1 - y) Psi Delta(n, H) (Proposition inverse)
  differentiated Cournot: a_M = Psi y_M must not exceed an outside bound on a.

Outputs: results/coal_*.{json,tex,csv}, paper/figures/fig_coal.pdf
"""
from pathlib import Path
import json
import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "delabastita_rubens_2025" / "data" / "temp"
OUT = ROOT / "results"
FIG = ROOT / "paper" / "figures"
OUT.mkdir(exist_ok=True)
FIG.mkdir(exist_ok=True)

PSI = 1.009          # Table 1, Panel C (IV), Delabastita and Rubens
PSI_SE = 0.265
BL, BM = 0.699, 0.222  # Table 1, Panel A, GMM free returns to scale
# Outside bound on the within-market inverse supply elasticity a: Table C.10, firm-level
# regression of log wage on log employment with market-by-year fixed effects:
# -0.043 (SE 0.109); one-sided 95% upper bound.
A_HAT, A_SE = -0.043, 0.109
A_BOUND = A_HAT + 1.645 * A_SE
CARTEL_YEAR = 1897
RNG = np.random.default_rng(20261221)


# ---------------------------------------------------------------------------------------
# Share geometry (Propositions largest and inverse of the paper)
# ---------------------------------------------------------------------------------------
def smin(h):
    h = np.asarray(h, float)
    k = np.floor(1 / h + 1e-12)
    return (1 + np.sqrt(np.maximum(0, ((k + 1) * h - 1) / k))) / (k + 1)


def smax(h, n):
    h, n = np.asarray(h, float), np.asarray(n, float)
    return (1 + np.sqrt(np.maximum(0, (n - 1) * (n * h - 1)))) / n


def delta(n, h):
    """Smallest spread max s - min s over nonnegative shares with n firms and HHI h."""
    n = int(n)
    best = float(smin(h))
    for k in range(1, n):
        dk = np.sqrt(max(0.0, (n * h - 1)) / (k * (n - k)))
        if k * dk <= 1 + 1e-12:
            best = min(best, dk)
    return best


def check_delta():
    """Brute-force check of delta() on random share vectors (smallest spread is a lower bound)."""
    worst = 0.0
    for n in range(2, 8):
        x = RNG.dirichlet(np.ones(n) * 0.7, size=20000)
        h = (x ** 2).sum(1)
        sp = x.max(1) - x.min(1)
        d = np.array([delta(n, hh) for hh in h])
        worst = max(worst, float((d - sp).max()))
    return worst


# ---------------------------------------------------------------------------------------
# Data
# ---------------------------------------------------------------------------------------
def load():
    cols = ["mineid", "yr", "dq4id", "emp", "semp_dq4", "md_bb1", "dcar", "wl", "wm"]
    df = pd.read_stata(DATA / "tempap.dta", columns=cols, convert_categoricals=False)
    df = df.dropna(subset=["dq4id", "emp"])
    df = df[df.emp > 0].copy()
    df["yr"] = df.yr.astype(int)
    df["s"] = df.emp / df.groupby(["dq4id", "yr"]).emp.transform("sum")
    assert np.allclose(df.s, df.semp_dq4)
    return df


def market_panel(df):
    g = df.groupby(["dq4id", "yr"])
    m = g.agg(n=("s", "size"), H=("s", lambda x: float((x ** 2).sum())),
              ncar=("dcar", lambda x: float((x == 1).sum())),
              nmd=("md_bb1", lambda x: int(x.notna().sum()))).reset_index()
    m["full"] = m.nmd == m.n
    m["post"] = m.yr >= CARTEL_YEAR
    m["cartel"] = np.select([m.post & (m.ncar == m.n), m.post & (m.ncar > 0)],
                            ["all members", "mixed"], "none")
    m.loc[~m.post, "cartel"] = "before 1897"
    full = df[df.groupby(["dq4id", "yr"]).md_bb1.transform(lambda x: x.notna().all())]
    agg = full.groupby(["dq4id", "yr"]).apply(
        lambda x: pd.Series({"mubar": np.average(x.md_bb1, weights=x.emp),
                             "mumax": x.md_bb1.max(), "mumin": x.md_bb1.min(),
                             "mu_top": x.md_bb1.iloc[int(np.argmax(x.s.values))]}),
        include_groups=False).reset_index()
    m = m.merge(agg, how="left", on=["dq4id", "yr"])
    m["Delta"] = [delta(n, h) if n >= 2 else 0.0 for n, h in zip(m.n, m.H)]
    m["smin"] = smin(m.H)
    m["smax"] = smax(m.H, m.n)
    return m


def tests(m, k=1.0, psi=PSI):
    """Market-level statistics at a markdown scale factor k and supply parameter psi."""
    mubar = k * m.mubar
    spread = k * (m.mumax - m.mumin)
    one_minus_h = (1 - m.H).where(m.H < 1 - 1e-12)
    y = (mubar - 1 - psi * m.H) / (psi * one_minus_h)
    a = psi * y
    req = psi * m.Delta
    return pd.DataFrame({"y": y, "a": a, "mubar": mubar, "cournot": 1 + psi * m.H,
                         "spread": spread, "req": req,
                         "spread_rej": spread < req})


def bootstrap(m):
    bs = pd.read_stata(DATA / "bsestimates.dta", columns=["_bl_bb11", "_bm_bb11"]).dropna()
    ratio = (bs._bl_bb11 / bs._bm_bb11).values / (BL / BM)
    psis = np.clip(RNG.normal(PSI, PSI_SE, size=len(ratio)), 0.05, None)
    ys, aa, sp = [], [], []
    for k, p in zip(ratio, psis):
        t = tests(m, k, p)
        ys.append(t.y.values)
        aa.append(t.a.values)
        sp.append(t.spread_rej.values)
    ys, aa, sp = np.array(ys), np.array(aa), np.array(sp)
    return {"y_lo": np.nanpercentile(ys, 5, axis=0), "y_hi": np.nanpercentile(ys, 95, axis=0),
            "a_lo": np.nanpercentile(aa, 5, axis=0),
            "spread_rej_share": sp.mean(axis=0), "ratio": ratio, "psis": psis, "ys": ys}


# ---------------------------------------------------------------------------------------
def main():
    df = load()
    m = market_panel(df)
    t = tests(m)
    m = pd.concat([m, t.drop(columns=["mubar"])], axis=1)
    b = bootstrap(m)
    m["y_lo"], m["y_hi"], m["a_lo"] = b["y_lo"], b["y_hi"], b["a_lo"]
    m["rej_cournot"] = m.y_lo > 0          # 90% interval above Cournot
    m["rej_collusion"] = m.y_hi < 1        # 90% interval below full collusion
    m["rej_diff"] = m.a_lo > A_BOUND       # required a above outside bound, 90% interval
    m["spread_rej_robust"] = b["spread_rej_share"] >= 0.95

    s = m[(m.n >= 2) & m.full].copy()
    groups = {"Before 1897": s[~s.post], "1897--1913": s[s.post],
              "\\quad all in cartel": s[s.cartel == "all members"],
              "\\quad mixed": s[s.cartel == "mixed"],
              "\\quad no member": s[s.cartel == "none"]}

    rows = []
    for name, x in groups.items():
        rows.append({"group": name, "N": len(x), "medH": x.H.median(), "medn": x.n.median(),
                     "cournot": x.cournot.median(), "mubar": x.mubar.median(),
                     "y": x.y.median(), "y_pos": 100 * (x.y > 0).mean(),
                     "y_gt1": 100 * (x.y > 1).mean(),
                     "rej_c": 100 * x.rej_cournot.mean(), "rej_j": 100 * x.rej_collusion.mean(),
                     "req": x.req.median(), "spread": x.spread.median(),
                     "spread_rej": 100 * x.spread_rej.mean(),
                     "a": x.a.median(), "a_gt": 100 * (x.a > A_BOUND).mean(),
                     "rej_d": 100 * x.rej_diff.mean()})
    tab = pd.DataFrame(rows)

    # yearly medians: market level (y) versus firm level (kappa of Delabastita and Rubens)
    df2 = df.merge(m[["dq4id", "yr", "n", "full"]], on=["dq4id", "yr"])
    df2 = df2[(df2.n >= 2) & df2.full]
    df2["kappa"] = (df2.md_bb1 - 1 - PSI * df2.s) / (PSI * (1 - df2.s))
    yr_firm = df2.groupby("yr").kappa.median()
    ys = b["ys"]
    sel = ((m.n >= 2) & m.full).values
    yr_idx = m.yr.values
    years = sorted(set(yr_idx[sel]))
    yr_mkt = pd.Series({yy: np.nanmedian(m.y.values[sel & (yr_idx == yy)]) for yy in years})
    yr_se = pd.Series({yy: np.nanstd([np.nanmedian(r[sel & (yr_idx == yy)]) for r in ys]) for yy in years})
    # the authors' block-bootstrap SD of the median conduct index (0.642, 200 draws)
    # two-sided 95% band (1.96) and the 5-95% band of Delabastita and Rubens
    # Appendix Fig. D.12 (1.65); their main Fig. 4b plots a 10-90% band
    SEM_DR = 0.642
    yr = pd.DataFrame({"mkt": yr_mkt, "mkt_se": yr_se, "firm": yr_firm.reindex(years)})
    yr["mkt_lo"] = yr.mkt - 1.96 * yr.mkt_se
    yr["mkt_lo_dr"] = yr.mkt - 1.96 * SEM_DR
    yr["firm_lo"] = yr.firm - 1.96 * SEM_DR
    yr["mkt_lo_dr10"] = yr.mkt - 1.65 * SEM_DR
    yr["firm_lo10"] = yr.firm - 1.65 * SEM_DR
    yr.to_csv(OUT / "coal_years.csv")
    def count(col, lo, hi):
        x = yr[(yr.index >= lo) & (yr.index <= hi)]
        return int((x[col] > 0).sum()), int(len(x))
    yrc = {f"{c}_{lo}": count(c, lo, hi)
           for c in ["mkt_lo", "mkt_lo_dr", "firm_lo", "mkt_lo_dr10", "firm_lo10"]
           for lo, hi in [(1845, 1896), (1897, 1900), (1901, 1913)]}

    # figure: both series connected symmetrically; 95% confidence band ordered last in legend
    fig, ax = plt.subplots(figsize=(7.2, 3.6))
    ax.fill_between(yr.index, yr.mkt - 1.96 * SEM_DR, yr.mkt + 1.96 * SEM_DR,
                    color="#9ecae1", alpha=0.55, zorder=1)
    l1, = ax.plot(yr.index, yr.mkt, "o-", color="#08519c", ms=3, lw=1.0, zorder=3,
                  label="Geometric test (market-level HHI and average markdown)")
    l2, = ax.plot(yr.index, yr.firm, "s-", color="#cb181d", ms=3, lw=0.8, mfc="white", zorder=4,
                  label="Mine-level conduct index (Delabastita and Rubens 2025)")
    band_patch = matplotlib.patches.Patch(facecolor="#9ecae1", alpha=0.55,
                                          edgecolor="#5b9bd5", lw=0.6,
                                          label="95% confidence band (geometric test)")
    ax.axhline(0, color="k", lw=0.6)
    ax.axhline(1, color="k", lw=0.6, ls=":")
    ax.axvline(CARTEL_YEAR, color="gray", lw=0.8, ls="--")
    ax.set_ylim(-1.4, 3.7)
    ax.set_xlabel("Year")
    ax.set_ylabel("Conduct (0 Cournot, 1 joint hiring)")
    ax.legend(handles=[l1, l2, band_patch], fontsize=7.5, loc="upper left", frameon=False)
    fig.tight_layout()
    fig.savefig(FIG / "fig_coal.pdf")
    plt.close(fig)

    def pooled(mask):
        vals = [np.nanmedian(r[sel & mask]) for r in ys]
        return float(np.nanmedian(m.y.values[sel & mask])), float(np.nanpercentile(vals, 5)), float(np.nanpercentile(vals, 95))
    # which bootstrap input drives the band: SD of the 1901-1913 median conduct index
    late = sel & (m.yr.values >= 1901)
    def sd_median(vary_k, vary_psi):
        out = []
        for k, p in zip(b["ratio"], b["psis"]):
            t_ = tests(m, k if vary_k else 1.0, p if vary_psi else PSI)
            out.append(np.nanmedian(t_.y.values[late]))
        return float(np.nanstd(out))
    sd_parts = {"both": sd_median(True, True), "prod": sd_median(True, False), "psi": sd_median(False, True)}
    pre = pooled((m.yr.values < CARTEL_YEAR))
    post = pooled((m.yr.values >= 1901))

    lines = []
    for r in rows:
        lines.append(f"{r['group']} & {r['N']:,} & {r['medH']:.2f} & {r['cournot']:.2f} & {r['mubar']:.2f} & "
                     f"{r['y']:.2f} & {r['y_pos']:.0f} & {r['y_gt1']:.0f} & {r['req']:.2f} & {r['spread']:.2f} & "
                     f"{r['spread_rej']:.0f} & {r['a_gt']:.0f}\\\\")
    (OUT / "coal_table.tex").write_text("\n".join(lines) + "\n\\bottomrule\n")

    allm = m[m.full]
    mac = {
        "COmines": df.mineid.nunique(), "COmunis": int(df.dq4id.nunique()),
        "COmy": len(m), "COmyfull": int(m.full.sum()),
        "COsingle": f"{100 * (allm.n == 1).mean():.1f}",
        "COtest": len(s), "COpre": int((~s.post).sum()), "COpost": int(s.post.sum()),
        "COpsi": f"{PSI:.3f}", "COpsise": f"{PSI_SE:.3f}",
        "CObound": f"{A_BOUND:.2f}", "COetabound": f"{1 / A_BOUND:.1f}",
        "COypre": f"{pre[0]:.2f}", "COyprelo": f"{pre[1]:.2f}", "COyprehi": f"{pre[2]:.2f}",
        "COypost": f"{post[0]:.2f}", "COypostlo": f"{post[1]:.2f}", "COyposthi": f"{post[2]:.2f}",
        "COratiolo": f"{np.percentile(b['ratio'], 5):.2f}", "COratiohi": f"{np.percentile(b['ratio'], 95):.2f}",
        "COrejCmkt": f"{100 * s.rej_cournot.mean():.1f}",
        "COetaPre": f"{1 / rows[0]['a']:.1f}",
        "COsdBoth": f"{sd_parts['both']:.2f}", "COsdProd": f"{sd_parts['prod']:.2f}", "COsdPsi": f"{sd_parts['psi']:.2f}",
    }
    for c, short in [("mkt_lo", "M"), ("mkt_lo_dr", "MD"), ("firm_lo", "F")]:
        for lo, tag in [(1845, "a"), (1897, "b"), (1901, "c")]:
            k_, n_ = yrc[f"{c}_{lo}"]
            mac[f"COyr{short}{tag}"] = str(k_)
            mac[f"COyrN{tag}"] = str(n_)
    for c, short in [("mkt_lo_dr10", "MD"), ("firm_lo10", "F")]:
        for lo, tag in [(1845, "a"), (1897, "b"), (1901, "c")]:
            k_, _ = yrc[f"{c}_{lo}"]
            mac[f"COyr{short}{tag}Ten"] = str(k_)
    for i, key in enumerate(["Pre", "Post", "All", "Mix", "None"]):
        r = rows[i]
        for f_, k_ in [("y", "y"), ("a", "a"), ("req", "req"), ("spread", "sp"), ("cournot", "cour"), ("mubar", "mubar"), ("medH", "H")]:
            mac[f"CO{k_}{key}"] = f"{r[f_]:.2f}"
        for f_, k_ in [("y_pos", "ypos"), ("y_gt1", "ygt"), ("spread_rej", "spr"), ("a_gt", "agt")]:
            mac[f"CO{k_}{key}"] = f"{r[f_]:.0f}"
    tex = "\n".join(f"\\newcommand{{\\{k}}}{{{v if isinstance(v, str) else f'{v:,}'}}}" for k, v in mac.items())
    (OUT / "coal_numbers.tex").write_text(tex + "\n")

    checks = {"delta_lower_bound_violation": check_delta(),
              "level_identity_check": float(np.nanmax(np.abs(
                  (s.mubar - 1 - PSI * s.H) / (PSI * (1 - s.H)) - s.y)))}
    out = {"macros": mac, "table": rows, "checks": checks, "year_counts": yrc,
           "pooled_y": {"pre1897": pre, "1901_1913": post},
           "A_BOUND": A_BOUND, "n_boot": int(len(b["ratio"]))}
    (OUT / "coal_results.json").write_text(json.dumps(out, indent=1, default=float))
    m.to_csv(OUT / "coal_markets.csv", index=False)
    print(tab.round(3).to_string())
    print(json.dumps(mac, indent=0))
    print(checks)


if __name__ == "__main__":
    main()
