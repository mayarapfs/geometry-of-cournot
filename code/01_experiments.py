"""Market-level tests against the firm-level benchmark in three experiments.

Reads the original data files in ../data and writes ../results/experiments.json
and ../results/experiments_rounds.csv (one row per market-round).

Samples
  HNO2004  Huck, Normann and Oechssler (2004): n = 2,...,5; P = max(100-Q,0);
           marginal cost 1; quantities in [0,100] in steps of 0.01.
  AHOW2010 Apesteguia, Huck, Oechssler and Weidenholzer (2010): n = 3;
           P = max(120-Q,0); marginal cost 0; menu {20, 21, 21.5, ..., 40}.
  HNO2002  Huck, Normann and Oechssler (2002), treatment A: n = 4;
           P = max(100-Q,0); marginal cost 1; quantities in [0,100], step 0.01.
"""
import json
import math
from pathlib import Path
import numpy as np
import pandas as pd
from geometry import Market, box_max_squares

ROOT = Path(__file__).resolve().parents[1]
DATA, OUT = ROOT / "data", ROOT / "results"
OUT.mkdir(exist_ok=True)
TOL_SHARE = 0.05           # tolerance as a share of one-period Cournot profit


def samples():
    base = pd.read_csv(DATA / "hno2004_data_two_are_few.tab", sep="\t").dropna(how="all")
    grid = np.arange(10_001) / 100
    for n, block in base.groupby("TREATM"):
        n = int(n)
        block = block.sort_values(["GROUP", "PERIOD"])
        q = block[[f"Q{i+1}" for i in range(n)]].to_numpy(float)
        ids = [f"HNO2004-n{n}-g{int(g)}" for g in block["GROUP"]]
        yield dict(study="Baseline", n=n, q=q, market=ids,
                   period=block["PERIOD"].to_numpy(int),
                   mk=Market(A=100, c=1, k_lo=0, k_hi=100, menu=grid),
                   step=0.01, nash_profit=(99 / (n + 1)) ** 2)

    im = pd.read_stata(DATA / "ahow2010_data.dta").sort_values(["Group", "Period", "Subject"])
    q = im["ch"].to_numpy(float).reshape(-1, 3)
    first = im.iloc[::3]
    menu = np.r_[20, np.arange(42, 81) / 2]
    yield dict(study="Imitation", n=3, q=q,
               market=[f"AHOW2010-g{int(g)}" for g in first["Group"]],
               period=first["Period"].to_numpy(int),
               mk=Market(A=120, c=0, k_lo=20, k_hi=40, menu=menu),
               step=1.0, nash_profit=900.0)

    ad = pd.read_excel(DATA / "hno2002_data.xlsx", sheet_name="treatment A", header=1)
    rows, ids, per = [], [], []
    for g in range(1, 7):
        qq = ad[[f"q{g}{j}" for j in range(1, 5)]].to_numpy(float)
        rows.append(qq); ids += [f"HNO2002-g{g}"] * len(qq); per += list(range(1, len(qq) + 1))
    yield dict(study="Unrestricted adjustment", n=4, q=np.vstack(rows), market=ids,
               period=np.array(per), mk=Market(A=100, c=1, k_lo=0, k_hi=100, menu=grid),
               step=0.01, nash_profit=19.8 ** 2)


def classify(mk, Q, H, n, tol, allowance, use_H, H_lo=None, H_hi=None):
    """Return 'reject', 'certify' or 'unresolved' for one release.

    Rejection allows continuous hidden quantities and adds `allowance` to the
    tolerance so that a finite action menu cannot produce a false rejection.
    Certification uses continuous deviations, which weakly overstate gains.
    With a rounded HHI, H_lo and H_hi bound the values that round to it.
    """
    H_lo = H if H_lo is None else H_lo
    H_hi = H if H_hi is None else H_hi
    if not mk.compatible(Q, H_lo, n, tol + allowance, use_H):
        return "reject"
    if mk.upper_bound(Q, H_hi, n, use_H) <= tol:
        return "certify"
    return "unresolved"


def direction(mk, Q, H, n, tol, allowance):
    """Which deviation is forced in a rejected release?

    'cut'    : every compatible allocation has a firm that gains by cutting
    'expand' : every compatible allocation has a firm that gains by expanding
    """
    lo, hi = mk.own_range(Q, n)
    box = mk.interval(Q, n, tol + allowance)
    if box is None:
        # no quantity is within tolerance: sign of the incentive at any q
        x = np.linspace(lo, hi, 401)
        rivals = Q - x
        stat = np.clip((mk.A - mk.c - mk.B * rivals) / (2 * mk.B + mk.d), mk.k_lo, mk.k_hi)
        return "cut" if np.all(stat < x + 1e-9) else ("expand" if np.all(stat > x - 1e-9) else "either")
    l, u = box
    target = Q * Q * H
    # allocations in which no firm gains more than tol by cutting: q_i <= u
    no_cut = (n * lo <= Q + 1e-7 <= n * u + 2e-7) and target <= box_max_squares(Q, n, lo, u) + 1e-7
    # allocations in which no firm gains more than tol by expanding: q_i >= l
    no_exp = (n * l - 1e-7 <= Q <= n * hi + 1e-7) and target <= box_max_squares(Q, n, l, hi) + 1e-7
    if not no_cut and no_exp:
        return "cut"
    if not no_exp and no_cut:
        return "expand"
    if not no_cut and not no_exp:
        return "both"
    return "either"


def main():
    rows = []
    for s in samples():
        mk, n = s["mk"], s["n"]
        tol = TOL_SHARE * s["nash_profit"]
        allowance = (2 * mk.B + mk.d) * s["step"] ** 2 / 8
        firm_gain = mk.gains(s["q"], menu=True).max(axis=1)
        for q, g, mid, per in zip(s["q"], firm_gain, s["market"], s["period"]):
            Q = float(q.sum())
            H = float(q @ q) / Q ** 2 if Q > 0 else 1.0 / n
            row = dict(study=s["study"], n=n, market=mid, period=int(per), Q=Q, H=H,
                       P=float(mk.price(Q)), nash_profit=s["nash_profit"],
                       firm_gain=float(g), firm_fail=bool(g > tol + 1e-8))
            if Q <= 0:           # nobody sells: only the firm count is informative
                row.update(PQ="reject" if row["firm_fail"] else "unresolved",
                           PQH="reject" if row["firm_fail"] else "unresolved")
            else:
                row["PQ"] = classify(mk, Q, H, n, tol, allowance, use_H=False)
                row["PQH"] = classify(mk, Q, H, n, tol, allowance, use_H=True)
                for pts in (1, 100, 1000):
                    step = pts / 10_000
                    Hr = round(H / step) * step
                    row[f"PQH_r{pts}"] = classify(
                        mk, Q, H, n, tol, allowance, True,
                        H_lo=max(1 / n, Hr - step / 2), H_hi=min(1.0, Hr + step / 2))
                row["RL_PQ"] = mk.lower_bound(Q, H, n, use_H=False)
                row["RL_PQH"] = mk.lower_bound(Q, H, n, use_H=True)
                row["RU_PQ"] = mk.upper_bound(Q, H, n, use_H=False)
                row["RU_PQH"] = mk.upper_bound(Q, H, n, use_H=True)
                row["direction"] = (direction(mk, Q, H, n, tol, allowance)
                                    if row["PQH"] == "reject" else "")
                for share in (0.0, 0.01, 0.10, 0.25):
                    t = share * s["nash_profit"]
                    tag = f"{share:.2f}"
                    row[f"firm_fail_{tag}"] = bool(g > t + 1e-8)
                    row[f"PQ_reject_{tag}"] = not mk.compatible(Q, H, n, t + allowance, False)
                    row[f"PQH_reject_{tag}"] = not mk.compatible(Q, H, n, t + allowance, True)
            rows.append(row)
    df = pd.DataFrame(rows)
    df.to_csv(OUT / "experiments_rounds.csv", index=False)

    # logical checks: the market test can never reject a firm-level pass,
    # nor certify a firm-level failure; bounds must bracket the actual gain
    for col in ("PQ", "PQH", "PQH_r1", "PQH_r100", "PQH_r1000"):
        assert not ((df[col] == "reject") & ~df["firm_fail"]).any(), col
        assert not ((df[col] == "certify") & df["firm_fail"]).any(), col
    ok = df["Q"] > 0
    assert (df.loc[ok, "RL_PQH"] >= df.loc[ok, "RL_PQ"] - 1e-6).all()
    assert (df.loc[ok, "RU_PQH"] <= df.loc[ok, "RU_PQ"] + 1e-6).all()
    assert (df.loc[ok, "firm_gain"] <= df.loc[ok, "RU_PQH"] + 1e-6).all()

    def block(d):
        out = dict(obs=len(d), markets=d["market"].nunique(),
                   firm_fail=int(d["firm_fail"].sum()), firm_pass=int((~d["firm_fail"]).sum()))
        for col in ("PQ", "PQH", "PQH_r1", "PQH_r100", "PQH_r1000"):
            rej, cer, unr = (d[col] == "reject"), (d[col] == "certify"), (d[col] == "unresolved")
            out[col] = dict(
                reject=int(rej.sum()), certify=int(cer.sum()), unresolved=int(unr.sum()),
                missed=int((d["firm_fail"] & ~rej).sum()),
                false_reject=int((~d["firm_fail"] & rej).sum()),
                unresolved_firm_pass=int((unr & ~d["firm_fail"]).sum()))
        for tag in ("0.00", "0.01", "0.10", "0.25"):
            out[f"tol_{tag}"] = dict(firm_fail=int(d[f"firm_fail_{tag}"].sum()),
                                     PQ_reject=int(d[f"PQ_reject_{tag}"].sum()),
                                     PQH_reject=int(d[f"PQH_reject_{tag}"].sum()))
        out["direction"] = d.loc[d["PQH"] == "reject", "direction"].value_counts().to_dict()
        return out

    res = {name: block(d) for name, d in df.groupby("study", sort=False)}
    res["All"] = block(df)
    res["by_n_baseline"] = {int(n): block(d) for n, d in df[df.study == "Baseline"].groupby("n")}
    # second half of each market only
    half = df[df["period"] > df.groupby("market")["period"].transform("max") / 2]
    res["second_half"] = block(half)
    (OUT / "experiments.json").write_text(json.dumps(res, indent=1))
    for k in ("Baseline", "Imitation", "Unrestricted adjustment", "All", "second_half"):
        r = res[k]
        print(k, r["obs"], "firm fail", r["firm_fail"], "| PQ", r["PQ"], "| PQH", r["PQH"])
        print("   r100", r["PQH_r100"], "dir", r["direction"])
        print("   tol", {t: r[f"tol_{t}"] for t in ("0.00", "0.01", "0.10", "0.25")})


if __name__ == "__main__":
    main()
