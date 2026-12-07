# Inverse cost bounds: what must one believe for Cournot to be admissible?

Additional analysis for *The Geometry of Cournot Competition*, December 5, 2026. Not part of
the draft. Prepared by Claude from Mayara's request of December 5 (logged verbatim in
`1_requests_log_addendum_2026-12-05.md`).

The paper asks: given a bound on how much traders' marginal costs differ, is the observed
HHI consistent with Cournot? This folder turns the question around in three steps.

1. **Inverse bound.** For a given HHI, number of firms $n$ and demand elasticity $\eta$,
   what is the smallest bound on cross-firm cost differences at which Cournot is admissible?
2. **Without the HHI.** With only price, total sales, $n$ and the demand slope, what is the
   frontier of admissible HHIs (and of admissible conduct) as the cost bound varies, and how
   does a prior on average markups narrow it?
3. **Accounting markups.** How can accounting data on profitability be turned into a range
   for the sales-weighted *marginal* markup, which then enters step 2?

Each step is applied to the Kenyan maize market-weeks of Section 8.

## Status of each result

| Result | Status |
|---|---|
| Closed form for $\Delta(n,H)$ and its inverse $\bar H(n,\delta)$ (equations 2-3) | Derived here by solving the candidate configurations of Proposition 10 in closed form. Checked numerically: 3,300 grid points against the paper's algorithm (largest difference $7\times10^{-8}$, the bisection tolerance) and 1.6 million random share vectors with $n=3,\dots,6$ (no violation). **Not formalized in Lean.** |
| Conduct-HHI plane (equation 5) | Algebra of first-order conditions for two standard conduct families. Assumes constant marginal costs. Not in Lean. |
| Accounting map (equation 6) | An identity once one assumes $MC_i=\gamma_i\,AVC_i$ at the observed output. The assumption, not the algebra, carries the content. |
| Maize numbers | Computed from `data/maize/market_weeks.csv`; the HHI-based rejection counts reproduce the paper's maize rejection table (Section 8) exactly (497, 370, 275, 156, 66). |

## 1. The smallest cost bound that admits Cournot

Under Cournot with constant marginal costs, firm $i$'s Lerner index is $s_i/\eta$, so the
gap between two firms' marginal costs, as a share of price, is $(s_i-s_j)/\eta$. A bound
$\omega$ on cost differences (share of price) is therefore the same object as a bound on the
cross-firm spread of Lerner indexes. Cournot is admissible at bound $\omega$ if and only if
some share vector on the HHI sphere has spread at most $\eta\,\omega$. The smallest bound is

$$\omega^*(n,H,\eta)=\frac{\Delta(n,H)}{\eta},\qquad
\Delta(n,H)=\min_{s\in\mathcal S_{n,H}}\Big(\max_i s_i-\min_i s_i\Big). \tag{1}$$

**Closed form.** Proposition 10 shows the extreme divisions put $k$ firms at the top of the
interval and $n-k$ at the bottom, or put the bottom at zero. Solving each case,

$$\Delta(n,H)=\min\Big\{\,\underline s(H),\ \min_{k:\,k\delta_k\le1}\delta_k\Big\},\qquad
\delta_k=\sqrt{\frac{nH-1}{k(n-k)}}, \tag{2}$$

where $\underline s(H)$ is the paper's smallest-largest-share function (Proposition 3). When
$H\le 1/\lfloor n/2\rfloor$ the minimizer is $k=\lfloor n/2\rfloor$, which gives
$\Delta=\sqrt{(nH-1)/(\lfloor n/2\rfloor\lceil n/2\rceil)}$. For even $n$ this equals
$2\,\mathrm{sd}(s)$, so $\omega^*$ is twice the cross-firm standard deviation of Cournot
Lerner indexes. The inverse, the largest HHI admissible when costs differ by at most
$\omega$, is

$$\bar H(n,\delta)=\max\Big\{\,m\delta^2+(1-m\delta)^2,\ \max_{k:\,k\delta\le1}\Big(\tfrac1n+\tfrac{k(n-k)}{n}\delta^2\Big)\Big\},\quad
\delta=\eta\,\omega,\ m=\lfloor1/\delta\rfloor. \tag{3}$$

The first term applies only when $m+1\le n$; $\bar H$ is capped at 1.

**Table 1.** $\omega^*$ in percent of price at $\eta=2.5$ (blank: $H<1/n$). Divide by
$\eta/2.5$ for another elasticity. Source: `results/table_min_cost_bound_eta2.5.csv`.

| $n$ | H=0.15 | 0.20 | 0.25 | 0.30 | 0.40 | 0.50 | 0.60 | 0.80 |
|---|---|---|---|---|---|---|---|---|
| 2 | | | | | | 0.0 | 17.9 | 31.0 |
| 3 | | | | | 12.6 | 20.0 | 25.3 | 33.5 |
| 4 | | | 0.0 | 8.9 | 15.5 | 20.0 | 27.3 | 34.3 |
| 5 | | 0.0 | 8.2 | 11.5 | 16.3 | 20.0 | 28.3 | 34.6 |
| 6 | | 6.0 | 9.4 | 11.9 | 16.7 | 20.0 | 28.8 | 34.9 |
| 8 | 4.5 | 7.7 | 10.0 | 12.2 | 17.1 | 20.0 | 28.9 | 35.1 |
| 10 | 5.7 | 8.0 | 10.0 | 12.3 | 17.3 | 20.0 | 28.9 | 35.3 |

**Figure 1** (`figures/fig_ib1_min_cost_bound`) plots $\omega^*$ against the HHI for
$n=2,3,4,6,10$ at $\eta=2.5$. The top axis converts the HHI into the sales-weighted Lerner
index that Cournot implies, $H/\eta$ (the Cowling-Waterson identity of Section 3). The
curves rise steeply where the HHI crosses $1/j$ for an integer $j$, as $\underline s(H)$
does; every curve with $n\ge3$ passes through 20% at $H=0.5$ and all reach 40% at $H=1$.

**Without the elasticity.** If the HHI and a sales-weighted average Lerner index $\bar L$
are known but $\eta$ is not, Cournot implies $\eta=H/\bar L$, so
$\omega^*=\bar L\,\Delta(n,H)/H$. The ratio $\Delta/H$ is close to one over much of the
range (0.97 at $n=4$, $H=0.4$; 1.00 at $H=0.5$ for every $n\ge3$; `results/inverse_bounds.json`,
key `ratio_Delta_over_H`). In that range the cost bound needed is about the average markup
itself.

### Maize, with the HHI

`figures/fig_ib4_maize`, panel (a), plots $\omega^*$ for each of the 592 market-weeks by
number of traders. Quantiles (percent of price):

| | p10 | p25 | p50 | p75 | p90 |
|---|---|---|---|---|---|
| $\omega^*$ from $(P,Q,n,H,B)$ | 3.6 | 6.9 | 14.2 | 26.5 | 53.8 |
| $2\,\mathrm{sd}(s)/\eta$ (even-$n$ formula applied to all) | 3.4 | 6.8 | 13.5 | 25.3 | 48.8 |
| Cost gap implied by traders' sales | 4.3 | 8.9 | 16.9 | 31.5 | 58.6 |

The first and third rows match Section 8 of the paper.

## 2. Without the HHI: frontiers from sales and the number of firms

With price, total sales, $n$ and the demand slope (hence $\eta$), the HHI is unknown but
lies in $[1/n,1]$. Two objects summarize what a cost bound allows.

**The HHI ceiling.** At bound $\omega$, Cournot admits exactly the HHIs up to
$\bar H(n,\eta\omega)$ of equation (3). Releasing the HHI later is then a one-line
comparison. For the maize market-weeks (each with its own $n$ and $\eta$):

| Cost bound | Median $\bar H$ | Market-weeks where every HHI is admissible | Observed HHI above $\bar H$ |
|---|---|---|---|
| 5% | 0.33 | 6 | 497 |
| 10% | 0.37 | 16 | 370 |
| 15% | 0.49 | 68 | 275 |
| 25% | 0.58 | 157 | 156 |
| 50% | 1.00 | 368 | 66 |

The last column equals the paper's rejection counts, as it must. Adding the zero cost floor
of Proposition 6 lowers the median ceiling by less than 0.003 (`Hmax_with_zero_cost_floor`
in the json). `figures/fig_ib4_maize`, panel (b), plots the observed HHI against the
ceiling at 15%.

**The conduct-HHI plane.** To ask which *conduct* is admissible rather than only whether
Cournot is, I use a conduct index $y\in[-1,1]$ that joins two standard families at Cournot:

$$P-c_i=\begin{cases}(1+y)\,B\,q_i & y\in[-1,0]\quad(\text{conjectural; }y=-1\text{ price taking})\\
B\,(q_i+y\,Q_{-i}) & y\in[0,1]\quad(\text{profit weights; }y=1\text{ joint profit maximization})\end{cases} \tag{4}$$

The second family is the scale of Bergquist and Dinerstein. In both, cost gaps scale with
$1-|y|$, and the sales-weighted Lerner index is

$$\frac{c_{\max}-c_{\min}}{P}\ \ge\ (1-|y|)\,\frac{\Delta(n,H)}{\eta},\qquad
\bar L=\begin{cases}(1+y)H/\eta & y\le0\\ \big(y+(1-y)H\big)/\eta & y\ge0.\end{cases} \tag{5}$$

**Figure 2** (`figures/fig_ib2_conduct_plane`, $n=4$, $\eta=2.5$) shades in red the
(HHI, conduct) pairs that need more cost dispersion than 10%, 15% and 25% of price. The
dashed blue lines are iso-average-markup lines. Each shaded region is a band around the
Cournot line: a cost bound alone rejects Cournot in both directions, which is the paper's
statement that the dispersion test has no direction. A markup line cuts the band on one side
only, so a prior on the average markup restores a direction. (The markup lines have a kink
where they cross $y=0$, because the two families in (4) differ in how they add margin.)

Ranges of admissible conduct when only $n=4$, $\eta=2.47$ (the maize median) and an average
markup band are known, with costs within 15% of price (`conduct_range_n4_median_eta` in
the json; the 10% and 25% bounds are there too):

| Average Lerner band | Admissible conduct $y$ | Cournot admissible? | HHIs at which it is |
|---|---|---|---|
| 5% to 10% | $-0.88$ to $-0.01$ | No | |
| 10% to 15% | $-0.75$ to $0.16$ | Yes | 0.25 to 0.37 |
| 15% to 20% | $-0.25$ to $0.33$ | Yes | 0.37 to 0.39 |
| 20% to 30% | $0.12$ to $0.66$ | No | |
| 30% to 40% | $0.42$ to $0.99$ | No | |

Under Cournot the average Lerner index can only lie between $1/(n\eta)$ (equal shares) and
$\bar H(n,\eta\omega)/\eta$. In the maize data the medians of these two ends are 9.4% and
15.2% at a 15% cost bound. For comparison, the medians of $H/\eta$ (Cournot at the observed
HHI), $1/\eta$ (joint profit maximization) and $(1.07-0.07H)/\eta$ (the authors' conduct
estimate) are 15.8%, 40.4% and 42.2%.

**Markdowns.** The same algebra applies to buyers of a homogeneous input (the paper's
Appendix on buyers): replace the demand elasticity with the supply elasticity facing the
buyers, price with the input price, and cost differences with differences in marginal
revenue products. A prior on typical markdowns plays the role of $\bar L$.

## 3. From accounting profitability to marginal markups

Accounting data report average, not marginal, costs. Write firm $i$'s costs as
$C_i(q)=F_i+V_i(q)$, with $v_i=V_i/R_i$ the ratio of variable cost to revenue and
$\gamma_i=d\ln V_i/d\ln q$ the output elasticity of variable cost at the observed output.
Then $MC_i=\gamma_i\,AVC_i$ and

$$L_i=1-\gamma_i v_i,\qquad
\bar L=\sum_i s_iL_i=1-\gamma\,\frac{\sum_iV_i}{\sum_iR_i}\quad\text{if }\gamma_i=\gamma. \tag{6}$$

So an industry-level ratio of variable costs to sales, which is what aggregate accounting
or census data provide, is enough once $\gamma$ is bounded. $\gamma>1$ when variable costs
are convex (a concave production function in variable inputs, so marginal cost is above
average variable cost); $\gamma<1$ with increasing returns. With Cobb-Douglas variable
inputs and returns to scale $\rho$, $\gamma=1/\rho$. If only the operating margin
$\pi/R$ is observed, $v=1-\pi/R-f$ with $f=F/R$ the fixed-cost share, and

$$\bar L\in\big[\,1-\gamma_{hi}(1-\pi/R-f_{lo}),\ 1-\gamma_{lo}(1-\pi/R-f_{hi})\,\big]. \tag{7}$$

**Figure 3** (`figures/fig_ib3_accounting`) plots $1-\gamma v$ against the accounting
margin $1-v$ for $\gamma$ from 0.8 to 1.25, with the Cournot band for $n=4$, $\eta=2.5$ and
a 15% cost bound (10.0% to 15.6%) and the monopoly level $1/\eta=40\%$.

Worked ranges for $\bar L$ from equation (7) (`accounting_examples_lerner_range`):

| Operating margin | Fixed-cost share | $\gamma$ | $\bar L$ |
|---|---|---|---|
| 10% | 0 to 10% | 0.95 to 1.05 | 5.5% to 24.0% |
| 10% | 0 to 10% | 0.90 to 1.10 | 1.0% to 28.0% |
| 20% | 0 to 5% | 0.95 to 1.05 | 16.0% to 28.8% |
| 20% | 0 to 10% | 0.80 to 1.25 | 0.0% to 44.0% |

The width of the range comes mostly from $\gamma$: each 0.1 of uncertainty in $\gamma$
moves $\bar L$ by about $0.1\,v$, that is, 8 to 9 points when variable costs are 80-90% of
revenue. The fixed-cost share moves it point for point.

Assumptions this step rests on, stated plainly:
- which accounting costs are variable at the margin (labor and capital are often
  quasi-fixed);
- a common $\gamma$, or a bounded range of $\gamma_i$, across firms;
- accounting costs measuring economic costs (no imputed owner labor, depreciation at
  replacement cost);
- for the maize application, no accounting data were used. The replication package has
  no trader cost records, so the markup bands above are what such data would need to show,
  not what they show.

## 4. What the three steps give together

For a market with sales, $n$ and an elasticity, but no HHI: equation (7) turns accounting
data into a band for $\bar L$; equation (5) turns that band and a cost bound into a range
of admissible conduct and HHIs (Figure 2); equation (3) gives the HHI ceiling to check
against a released HHI. With the HHI, equation (1) gives the cost bound one must believe.

## Possible additions

- **Concentration ratios instead of the HHI.** Statistical agencies often publish CR4 or
  CR8 rather than the HHI. A concentration ratio and $n$ bound the HHI to an interval, and
  the frontier of equation (3) can be evaluated on that interval.
- **Within-industry markup dispersion as the cost bound.** Since $\omega$ is a bound on the
  spread of firms' Lerner indexes, firm-level markup estimates (production-function or
  accounting) within a narrow industry give a direct empirical prior for it.
- **Uncertainty in $\eta$.** $\omega^*$ scales with $1/\eta$, so a confidence interval for
  the elasticity maps into an interval for the required bound with no further computation.
- **Lean.** Equations (2)-(3) follow from Proposition 10's characterization and could be
  added next to its theorems.

## Files

| Path | Contents |
|---|---|
| `code/ib_core.py` | $\Delta$, $\omega^*$, $\bar H$, conduct and accounting functions; the paper's reference algorithm copied from `code/geometry.py` and `code/10_maize.py` |
| `code/00_checks.py` | Checks of equations (2)-(3) → `results/checks.json` |
| `code/01_inverse_bounds.py` | Tables, figures and maize numbers → `results/`, `figures/` |
| `results/inverse_bounds.json` | All numbers quoted above |
| `results/table_min_cost_bound_eta2.5.csv` | Table 1 |
| `results/maize_inverse_bounds.csv` | Per market-week $\omega^*$, HHI ceilings and markups (written by the script) |

To rebuild (Python 3 with numpy, pandas, matplotlib), from this folder:

    python3 code/00_checks.py
    python3 code/01_inverse_bounds.py      # reads ../../data/maize/market_weeks.csv

The figures (PDF and PNG) and `results/maize_inverse_bounds.csv` are written by the second
command; they were not uploaded with this folder because the tool used to save it can
only write text files.
