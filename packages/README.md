# cournotsphere

Software for the tests in "The Geometry of Cournot Competition": does a market's price,
total sales, number of sellers, and Herfindahl index (HHI) fit Cournot competition?

| Folder | Language | Install |
|---|---|---|
| `python/` | Python 3.8+ (no dependencies; pandas optional) | `pip install ./python` |
| `R/cournotsphere/` | R (base only) | `install.packages("R/cournotsphere", repos = NULL, type = "source")` |
| `stata/` | Stata 14+ | copy `cournotsphere.ado` and `cournotsphere.sthlp` to your PERSONAL ado folder, or `adopath + "…/packages/stata"` |

The three implement the same calculations with the same conventions. Tests for homogeneous goods
are described first; the differentiated-products and labor-market tests are at the end.

**Cost-floor test** (`floor_test`; Stata `cournotsphere floor`). Inputs: the HHI, an upper
bound on the absolute demand elasticity, and optionally a floor on marginal cost as a
fraction of price. Cournot is rejected if the elasticity is below
`smallest_largest_share(HHI) / (1 - cost_ratio)`. A rejection is always in the more
competitive direction: some seller sells more than a Cournot best response. The test
cannot detect collusion.

**Band test** (`band_test`; Stata `cournotsphere band`). Inputs: price, total sales, number
of sellers, HHI, the slope of inverse demand (or the elasticity), a band for marginal
cost, and a tolerance in profit units. Output: `fail`, `certified`, or `unresolved`; for
failures the direction (`more competitive`, `less competitive`, `both`, `undetermined`);
and the smallest and largest possible value of the largest deviation gain.

Conventions: HHI on the 0-1 scale; elasticity entered as a positive number; seller i has
marginal cost a_i + d q_i with a_i in [cost_low, cost_high]; demand is treated as linear
at the observed outcome; sellers are not capacity constrained (with binding capacity, the
gains from selling more are overstated).

**Smallest cost difference** (`min_cost_gap`; Stata `cournotsphere gap`). For markets
where the level of costs is unknown. Inputs: total sales, number of sellers, HHI, and the
slope of inverse demand. Output: the smallest difference in marginal cost between sellers
that is consistent with Cournot. Cournot is rejected if costs are known to differ by less.
A rejection of this kind has no direction. This is the version used for the Kenyan maize
markets in the paper.

## Differentiated products and labor markets

For the differentiated-products version of the paper. Python: module
`cournotsphere.differentiated` (`python/README.md`). R: the same function names. Stata:
`cournotdiff` with subcommands `conduct`, `spread`, `revenue` and `groups` (`help cournotdiff`).

| Function | What it does | Python | R | Stata |
|---|---|---|---|---|
| `group_hhi_bounds`, `group_test` | Sharp HHI interval for products in groups of close substitutes, with group totals observed or not | yes | yes | `groups` |
| `polytope_hhi_bounds` | Sharp HHI interval for any linear substitution pattern and ownership (up to 8 products) | yes | yes | no |
| `min_cost_range` | Smallest marginal-cost range across products that Cournot requires | yes | yes | no |
| `revenue_share_test` | Owner revenue-share HHI under CES demand against a cost floor | yes | yes | `revenue` |
| `min_share_spread` | Smallest spread of shares given the HHI and n | yes | yes | `spread` |
| `conduct_index` | Labor-market conduct index from the HHI and the mean markdown; the differentiated-Cournot reading; the smallest markdown spread | yes | yes | `conduct` |
| `payroll_group_bounds`, `max_wedge_gap` | Bounds on group wedges from group payroll totals | yes | yes | no |
| `coordination_weight_bounds` | Weight on other members' wage bills that reconciles a measured group wedge | yes | no | no |

The Stata version was run: `stata/cournotdiff_test.do` reproduces 300 markets computed in
Python (`test_cases_differentiated.csv`, written by `python/tests/make_test_cases_differentiated.py`)
and the four-brand example. **The R version has not been executed**;
`R/test_cases_differentiated.R` makes the same comparison.

## Status

`test_cases.csv` holds 300 markets with the Python results. The Python package passes its
own tests against brute force (`python python/tests/test_core.py`,
`python python/tests/test_differentiated.py`). The Stata code was run with Stata MP on
December 21, 2026: both check scripts below reproduce the Python results. The R code is a
line-by-line port that has not been executed, since R was not available; run its check
scripts before relying on it.

- R: `Rscript R/test_cases.R` and `Rscript R/test_cases_differentiated.R`
- Stata: `do stata/cournotsphere_test.do` and `do stata/cournotdiff_test.do`

The name `cournotsphere` is provisional.
