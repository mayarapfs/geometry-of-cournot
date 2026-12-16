"""Sampling uncertainty in the general-demand slopes (Bergquist and Dinerstein 2020).

The authors' replication package contains 1,000 bootstrap draws of the general demand
parameters (delta, mu, sigma) but not the market-week slopes implied by each draw (their
MATLAB step B4_demand_derivatives.m writes those on a cluster). This script re-implements
that step in Python (D3/B4 logic: simulate reservation prices a_j from a normal truncated
at each transaction price, b_j = (a_j - p_j)/q_j^delta, resample a and b, add up
transaction-level derivatives until total market sales are reached, average 1/(dQ/dP) over
simulations) and evaluates it at the point estimates and at a random subset of bootstrap
draws, using common random numbers so that each draw's slope is expressed as a ratio to the
point-estimate slope. The ratio rescales the authors' published slope in
mkt_week_derivatives.csv; because the required cost gap is linear in the slope, the
market-level rejection decision at bound w becomes gap_mkt * ratio > w.

Differences from the authors' bootstrap: only parameter uncertainty is propagated (the
resampled market-week data of B1 are not in the package), 10 simulations per draw instead
of 100, and 300 of the 1,000 draws. Validation: at the point estimates with 100
simulations, the re-implementation has correlation 0.998 with the published slopes
(median ratio 0.98).

Reads data/maize/market_weeks_tested.csv (written by 10_maize.py). Writes
results/maize_general_slope_uncertainty.json.
"""
import json, math, os
import numpy as np, pandas as pd
from statistics import NormalDist

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BD = os.path.join(ROOT, "data", "Berquist and Dinerstein (2020)", "temp")
tr = pd.read_csv(os.path.join(BD, "transaction_analysis_data.csv"))
mk = pd.read_csv(os.path.join(BD, "market_analysis_data_trim.csv"))
pt = pd.read_csv(os.path.join(BD, "general_demand_estimates.csv"))
bs = pd.read_csv(os.path.join(BD, "bootstrap", "demand_est", "general_demand_bootstrap_estimates.csv"))

amt = tr.amt_kg_trim.values.astype(float); pr = tr.price_per_kg_trim.values.astype(float)
P = mk.weighted_price_jt.values.astype(float); TQ = mk.total_kgs_mkt.values.astype(float)
erf = np.vectorize(math.erf); ppf = np.vectorize(NormalDist().inv_cdf)


def sim_a(mu, sigma, rng):
    z = (pr - mu) / sigma
    F = 0.5 * (1 + erf(z / np.sqrt(2)))
    p = np.clip(F + rng.random(len(pr)) * (1 - F), 1e-12, 1 - 1e-12)
    return mu + sigma * ppf(p)


def deriv(delta, mu, sigma, seed, numS=10, chunk=60):
    rng = np.random.default_rng(seed)
    a = sim_a(mu, sigma, rng); b = (a - pr) / amt ** delta
    out = np.zeros((len(P), numS))
    for s in range(numS):
        ar = a[rng.integers(0, len(a), len(a))]; br = b[rng.integers(0, len(b), len(b))]
        for i0 in range(0, len(P), chunk):
            gap = ar[None, :] - P[i0:i0 + chunk, None]; pos = gap > 0
            g = np.where(pos, gap, 1.0)
            with np.errstate(all="ignore"):
                q = np.where(pos, (g / br[None, :]) ** (1 / delta), 0.0)
                dq = np.where(pos, (-1 / delta) * q / g, 0.0)
            cq = np.cumsum(q, 1); cd = np.cumsum(dq, 1)
            for j, tq in enumerate(TQ[i0:i0 + chunk]):
                if not np.isfinite(cq[j, -1]) or cq[j, -1] <= 0:   # degenerate draw: no demand
                    out[i0 + j, s] = np.nan; continue
                k = int(tq // cq[j, -1]); rem = tq - k * cq[j, -1]
                idx = min(np.searchsorted(cq[j], rem), cq.shape[1] - 1)
                pq = cq[j, idx - 1] if idx > 0 else 0.0; pd_ = cd[j, idx - 1] if idx > 0 else 0.0
                part = pd_ + (dq[j, idx] * (rem - pq) / q[j, idx] if q[j, idx] > 0 else 0.0)
                out[i0 + j, s] = k * cd[j, -1] + part
    return np.nanmean(1 / out, 1)


if __name__ == "__main__":
    NB, NS = 300, 10
    draws = bs.sample(NB, random_state=20261216).reset_index(drop=True)
    base = deriv(*pt.iloc[0].values, seed=7, numS=NS)
    ratios = np.array([deriv(*draws.iloc[b].values, seed=7, numS=NS) / base for b in range(NB)])
    r = pd.DataFrame(ratios.T); r["market"] = mk.market_name.values; r["week"] = mk.week.values
    k = pd.read_csv(os.path.join(ROOT, "data", "maize", "market_weeks_tested.csv"))
    k = k.merge(r, on=["market", "week"])
    R = k[list(range(NB))].values; g = k.gap_mkt.values; gf = k.gap_firm.values
    out = {}
    for w in (0.10, 0.15, 0.25, 0.50):
        rej = (g[:, None] * R > w).sum(0); rejf = (gf[:, None] * R > w).sum(0)
        out[str(w)] = dict(point=int((g > w).sum()), p5=float(np.percentile(rej, 5)), med=float(np.median(rej)),
                           p95=float(np.percentile(rej, 95)),
                           at_mw_p5_slope=int((g * np.percentile(R, 5, axis=1) > w).sum()),
                           at_mw_p95_slope=int((g * np.percentile(R, 95, axis=1) > w).sum()),
                           firm_p5=float(np.percentile(rejf, 5)), firm_med=float(np.median(rejf)),
                           firm_p95=float(np.percentile(rejf, 95)))
    out["median_slope_ratio_median_market_week"] = float(np.median(np.median(R, 1)))
    json.dump(out, open(os.path.join(ROOT, "results", "maize_general_slope_uncertainty.json"), "w"), indent=1)
    print(json.dumps(out, indent=1))
